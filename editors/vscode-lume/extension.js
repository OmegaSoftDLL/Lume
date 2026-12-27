// The VS Code side of `lume lsp --stdio` (language), `lume debug --dap` (debugger) and the commands of the palette.
"use strict";

const vscode = require("vscode");
const cp = require("child_process");
const path = require("path");
const os = require("os");
const fs = require("fs");

let statusBarItem = null;
let outputChannel = null;
let lspProcess = null;

function resolveLumeBinary() {
  const chosen = vscode.workspace.getConfiguration("lume").get("path");
  if (chosen) return chosen;
  const home = os.homedir();
  if (process.platform === "win32") {
    const native = "C:\\Lume\\bin\\lume.exe";
    if (fs.existsSync(native)) return native;
    return path.join(home, ".lume", "bin", "lume.cmd");
  }
  return path.join(home, ".lume", "bin", "lume");
}

function getActiveLumeFile() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || !editor.document) {
    vscode.window.showWarningMessage("Lume: Open a .src or .lume file first.");
    return null;
  }
  const fsPath = editor.document.uri.fsPath;
  if (!fsPath.endsWith(".src") && !fsPath.endsWith(".lume")) {
    vscode.window.showWarningMessage("Lume: Active file is not a .src or .lume program.");
    return null;
  }
  return fsPath;
}

function runLumeSubcommand(subcommand, filePath, onJsonResult) {
  const lumeBin = resolveLumeBinary();
  if (!outputChannel) {
    outputChannel = vscode.window.createOutputChannel("Lume Sovereign Toolchain");
  }
  outputChannel.appendLine(`[Lume] Running: ${lumeBin} ${subcommand} "${filePath}"`);
  cp.execFile(
    lumeBin,
    [subcommand, filePath],
    { shell: process.platform === "win32", maxBuffer: 8 * 1024 * 1024 },
    (err, stdout, stderr) => {
      if (stderr && stderr.trim().length > 0) {
        outputChannel.appendLine(stderr.trim());
      }
      if (stdout && stdout.trim().length > 0) {
        outputChannel.appendLine(stdout.trim());
      }
      if (err) {
        if (statusBarItem) {
          statusBarItem.text = "$(warning) Lume: Unverified";
        }
        vscode.window.showErrorMessage(`Lume ${subcommand} failed: ${err.message}`);
        return;
      }
      if (onJsonResult) {
        try {
          const parsed = JSON.parse(stdout.trim());
          onJsonResult(parsed);
        } catch (_parseErr) {
          vscode.window.showInformationMessage(`Lume ${subcommand} completed.`);
        }
      } else {
        vscode.window.showInformationMessage(`Lume ${subcommand}: ${stdout.trim().split(/\r?\n/)[0] || "OK"}`);
      }
    }
  );
}

// The language server is `lume lsp --stdio`; this is its client: messages with Content-Length over the pipes of the process.
// Every answer shown in the editor comes from the server.
const selector = [{ language: "lume", scheme: "file" }];
let diagnostics = null;
let nextId = 1;
let waiting = new Map();
let ready = null;
let stopped = false;
let restarts = 0;

function send(message) {
  if (!lspProcess || !lspProcess.stdin.writable) return;
  const body = Buffer.from(JSON.stringify(Object.assign({ jsonrpc: "2.0" }, message)), "utf8");
  lspProcess.stdin.write(`Content-Length: ${body.length}\r\n\r\n`);
  lspProcess.stdin.write(body);
}

function sendRequest(method, params) {
  return new Promise((resolve, reject) => {
    const id = nextId++;
    waiting.set(id, { resolve, reject });
    send({ id, method, params });
  });
}

async function ask(method, params) {
  if (!ready) return null;
  await ready;
  return sendRequest(method, params);
}

const toRange = (r) => new vscode.Range(r.start.line, r.start.character, r.end.line, r.end.character);
const fromRange = (r) => ({
  start: { line: r.start.line, character: r.start.character },
  end: { line: r.end.line, character: r.end.character }
});
const toLocation = (l) => new vscode.Location(vscode.Uri.parse(l.uri), toRange(l.range));
const docId = (d) => ({ uri: d.uri.toString() });
const at = (d, p) => ({ textDocument: docId(d), position: { line: p.line, character: p.character } });
const toEdits = (edits) => edits.map((e) => new vscode.TextEdit(toRange(e.range), e.newText));

function toWorkspaceEdit(edit) {
  const out = new vscode.WorkspaceEdit();
  for (const uri of Object.keys(edit.changes)) out.set(vscode.Uri.parse(uri), toEdits(edit.changes[uri]));
  return out;
}

function onMessage(m) {
  if (m.method === "textDocument/publishDiagnostics") {
    diagnostics.set(vscode.Uri.parse(m.params.uri), m.params.diagnostics.map((d) => {
      const out = new vscode.Diagnostic(toRange(d.range), d.message, d.severity - 1);
      out.source = d.source;
      out.code = d.code;
      return out;
    }));
    return;
  }
  const w = waiting.get(m.id);
  if (!w) return;
  waiting.delete(m.id);
  if (m.error) w.reject(new Error(m.error.message));
  else w.resolve(m.result);
}

function readMessages(stream) {
  let held = Buffer.alloc(0);
  stream.on("data", (chunk) => {
    held = Buffer.concat([held, chunk]);
    for (;;) {
      const head = held.indexOf("\r\n\r\n");
      if (head < 0) return;
      const size = /Content-Length: *(\d+)/i.exec(held.toString("latin1", 0, head));
      const n = size ? Number(size[1]) : 0;
      if (held.length < head + 4 + n) return;
      const body = held.toString("utf8", head + 4, head + 4 + n);
      held = held.subarray(head + 4 + n);
      onMessage(JSON.parse(body));
    }
  });
}

const isLume = (d) => d.languageId === "lume" && d.uri.scheme === "file";
const opened = (d) => send({
  method: "textDocument/didOpen",
  params: { textDocument: { uri: d.uri.toString(), languageId: "lume", version: d.version, text: d.getText() } }
});

function startLsp() {
  if (lspProcess) return;
  const lumeBin = resolveLumeBinary();
  outputChannel.appendLine(`[Lume LSP] ${lumeBin} lsp --stdio`);
  const child = cp.spawn(lumeBin, ["lsp", "--stdio"], {
    shell: lumeBin.endsWith(".cmd"),
    cwd: vscode.workspace.workspaceFolders ? vscode.workspace.workspaceFolders[0].uri.fsPath : undefined,
    stdio: ["pipe", "pipe", "pipe"]
  });
  lspProcess = child;
  stopped = false;
  readMessages(child.stdout);
  child.stderr.on("data", (chunk) => outputChannel.appendLine(`[Lume LSP] ${String(chunk).trim()}`));
  child.stdin.on("error", () => {});
  child.on("error", (err) => outputChannel.appendLine(`[Lume LSP] ${err.message}`));
  child.on("close", (code) => {
    if (lspProcess !== child) return;
    outputChannel.appendLine(`[Lume LSP] ended with ${code}`);
    for (const w of waiting.values()) w.reject(new Error("the Lume language server ended"));
    waiting.clear();
    diagnostics.clear();
    lspProcess = null;
    ready = null;
    if (!stopped && restarts++ < 3) startLsp();
  });
  ready = sendRequest("initialize", {
    processId: process.pid,
    capabilities: {},
    workspaceFolders: (vscode.workspace.workspaceFolders || []).map((f) => ({ uri: f.uri.toString(), name: f.name }))
  }).then(() => {
    send({ method: "initialized", params: {} });
    vscode.workspace.textDocuments.filter(isLume).forEach(opened);
  });
  ready.catch(() => {});
}

function stopLsp() {
  stopped = true;
  if (!lspProcess) return;
  const child = lspProcess;
  send({ id: nextId++, method: "shutdown", params: null });
  send({ method: "exit", params: null });
  child.stdin.end();
}

function registerLanguage(context) {
  const L = vscode.languages;
  const told = (method, params) => { if (ready) ready.then(() => send({ method, params }), () => {}); };
  const symbol = (s) => {
    const out = new vscode.DocumentSymbol(s.name, s.detail || "", s.kind - 1, toRange(s.range), toRange(s.selectionRange));
    out.children = (s.children || []).map(symbol);
    return out;
  };
  const watcher = vscode.workspace.createFileSystemWatcher("**/*.{src,lume}");
  const moved = () => told("workspace/didChangeWatchedFiles", { changes: [] });
  watcher.onDidChange(moved);
  watcher.onDidCreate(moved);
  watcher.onDidDelete(moved);
  context.subscriptions.push(
    watcher,
    vscode.workspace.onDidOpenTextDocument((d) => { if (isLume(d) && ready) ready.then(() => opened(d), () => {}); }),
    vscode.workspace.onDidChangeTextDocument((e) => {
      if (!isLume(e.document) || e.contentChanges.length === 0) return;
      told("textDocument/didChange", {
        textDocument: { uri: e.document.uri.toString(), version: e.document.version },
        contentChanges: e.contentChanges.map((c) => ({ range: fromRange(c.range), text: c.text }))
      });
    }),
    vscode.workspace.onDidSaveTextDocument((d) => { if (isLume(d)) told("textDocument/didSave", { textDocument: docId(d) }); }),
    vscode.workspace.onDidCloseTextDocument((d) => { if (isLume(d)) told("textDocument/didClose", { textDocument: docId(d) }); }),
    L.registerHoverProvider(selector, {
      async provideHover(d, p) {
        const r = await ask("textDocument/hover", at(d, p));
        return r ? new vscode.Hover(new vscode.MarkdownString(r.contents.value), r.range && toRange(r.range)) : null;
      }
    }),
    L.registerDefinitionProvider(selector, {
      async provideDefinition(d, p) {
        const r = await ask("textDocument/definition", at(d, p));
        return r ? toLocation(r) : null;
      }
    }),
    L.registerReferenceProvider(selector, {
      async provideReferences(d, p, c) {
        const r = await ask("textDocument/references", Object.assign(at(d, p), { context: { includeDeclaration: c.includeDeclaration } }));
        return (r || []).map(toLocation);
      }
    }),
    L.registerDocumentHighlightProvider(selector, {
      async provideDocumentHighlights(d, p) {
        const r = await ask("textDocument/documentHighlight", at(d, p));
        return (r || []).map((h) => new vscode.DocumentHighlight(toRange(h.range)));
      }
    }),
    L.registerRenameProvider(selector, {
      async prepareRename(d, p) {
        const r = await ask("textDocument/prepareRename", at(d, p));
        if (!r) throw new Error("There is no name of yours here.");
        return { range: toRange(r.range), placeholder: r.placeholder };
      },
      async provideRenameEdits(d, p, newName) {
        const r = await ask("textDocument/rename", Object.assign(at(d, p), { newName }));
        return r ? toWorkspaceEdit(r) : null;
      }
    }),
    L.registerCompletionItemProvider(selector, {
      async provideCompletionItems(d, p) {
        const r = await ask("textDocument/completion", at(d, p));
        if (!r) return null;
        const line = d.lineAt(p.line).text.slice(0, p.character);
        const typed = /^use \S*$/.test(line) ? line.slice(4) : /[A-Za-z0-9_]*$/.exec(line)[0];
        const range = new vscode.Range(p.line, p.character - typed.length, p.line, p.character);
        return new vscode.CompletionList(r.items.map((i) => {
          const out = new vscode.CompletionItem(i.label, i.kind - 1);
          out.detail = i.detail;
          out.range = range;
          if (i.documentation) out.documentation = new vscode.MarkdownString(i.documentation.value);
          return out;
        }), r.isIncomplete);
      }
    }, ".", "/"),
    L.registerSignatureHelpProvider(selector, {
      async provideSignatureHelp(d, p) {
        const r = await ask("textDocument/signatureHelp", at(d, p));
        if (!r) return null;
        const out = new vscode.SignatureHelp();
        out.signatures = r.signatures.map((s) => {
          const one = new vscode.SignatureInformation(s.label, new vscode.MarkdownString(s.documentation));
          one.parameters = s.parameters.map((q) => new vscode.ParameterInformation(q.label));
          return one;
        });
        out.activeSignature = r.activeSignature;
        out.activeParameter = r.activeParameter;
        return out;
      }
    }, "(", ","),
    L.registerDocumentSymbolProvider(selector, {
      async provideDocumentSymbols(d) {
        return ((await ask("textDocument/documentSymbol", { textDocument: docId(d) })) || []).map(symbol);
      }
    }),
    L.registerWorkspaceSymbolProvider({
      async provideWorkspaceSymbols(query) {
        const r = await ask("workspace/symbol", { query });
        return (r || []).map((s) => new vscode.SymbolInformation(s.name, s.kind - 1, s.containerName, toLocation(s.location)));
      }
    }),
    L.registerFoldingRangeProvider(selector, {
      async provideFoldingRanges(d) {
        const r = await ask("textDocument/foldingRange", { textDocument: docId(d) });
        return (r || []).map((f) => new vscode.FoldingRange(f.startLine, f.endLine));
      }
    }),
    L.registerDocumentFormattingEditProvider(selector, {
      async provideDocumentFormattingEdits(d) {
        return toEdits((await ask("textDocument/formatting", { textDocument: docId(d), options: {} })) || []);
      }
    }),
    L.registerCodeActionsProvider(selector, {
      async provideCodeActions(d, range, context2) {
        const list = context2.diagnostics.filter((x) => x.source === "lume");
        const r = await ask("textDocument/codeAction", {
          textDocument: docId(d),
          range: fromRange(range),
          context: { diagnostics: list.map((x) => ({ range: fromRange(x.range), message: x.message, code: String(x.code) })) }
        });
        return (r || []).map((a) => {
          const out = new vscode.CodeAction(a.title, vscode.CodeActionKind.QuickFix);
          out.edit = toWorkspaceEdit(a.edit);
          out.diagnostics = list.filter((x) => a.diagnostics.some((y) => y.message === x.message));
          return out;
        });
      }
    }, { providedCodeActionKinds: [vscode.CodeActionKind.QuickFix] })
  );
}

function activate(context) {
  outputChannel = vscode.window.createOutputChannel("Lume Sovereign Toolchain");
  statusBarItem = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Right, 100);
  statusBarItem.text = "$(verified) Lume Verified ✓";
  statusBarItem.tooltip = "Lume QF_LIA Theorem Prover & Standalone Certificate Kernel (lcert)";
  statusBarItem.command = "lume.certifyFile";
  statusBarItem.show();

  const proveCmd = vscode.commands.registerCommand("lume.proveFile", () => {
    const filePath = getActiveLumeFile();
    if (!filePath) return;
    runLumeSubcommand("prove", filePath, (res) => {
      const proven = res.proven_count !== undefined ? `${res.proven_count}/${res.total_obligations}` : "OK";
      statusBarItem.text = res.ok ? `$(verified) Lume Proven (${proven})` : "$(warning) Lume Unverified";
      vscode.window.showInformationMessage(`Lume Prove: ${proven} obligations proven.`);
    });
  });

  const certifyCmd = vscode.commands.registerCommand("lume.certifyFile", () => {
    const filePath = getActiveLumeFile();
    if (!filePath) return;
    runLumeSubcommand("certify", filePath, (res) => {
      const badge = res.badge || (res.ok ? "Lume Verified ✓" : "unverified");
      statusBarItem.text = res.ok ? `$(verified) ${badge} (${res.proven_count}/${res.total_obligations})` : "$(warning) Lume Unverified";
      vscode.window.showInformationMessage(`Lume Certificate: ${badge} (${res.proven_count}/${res.total_obligations} proven)`);
    });
  });

  const runCmd = vscode.commands.registerCommand("lume.runFile", () => {
    const filePath = getActiveLumeFile();
    if (!filePath) return;
    runLumeSubcommand("run", filePath, null);
  });

  const lspCmd = vscode.commands.registerCommand("lume.startLsp", () => {
    stopLsp();
    lspProcess = null;
    ready = null;
    waiting.clear();
    restarts = 0;
    startLsp();
  });

  // F5: the debugger is `lume debug --dap`; a .src file open in the editor needs no launch.json
  const debugAdapter = vscode.debug.registerDebugAdapterDescriptorFactory("lume", {
    createDebugAdapterDescriptor() {
      return new vscode.DebugAdapterExecutable(resolveLumeBinary(), ["debug", "--dap"]);
    }
  });
  const debugConfig = vscode.debug.registerDebugConfigurationProvider("lume", {
    resolveDebugConfiguration(_folder, config) {
      if (!config.type && !config.request && !config.name) {
        config.type = "lume";
        config.request = "launch";
        config.name = "Lume: debug this file";
      }
      if (!config.program) config.program = getActiveLumeFile();
      return config.program ? config : undefined;
    }
  });

  diagnostics = vscode.languages.createDiagnosticCollection("lume");
  context.subscriptions.push(diagnostics);
  registerLanguage(context);
  startLsp();

  context.subscriptions.push(debugAdapter, debugConfig, statusBarItem, outputChannel, proveCmd, certifyCmd, runCmd, lspCmd);
}

function deactivate() {
  stopLsp();
}

module.exports = {
  activate,
  deactivate
};
