<!-- {% raw %} -->
# Referencia da Lume (factual; a versao e a que `lume --version` mostra)

Esta e a referencia do que funciona hoje. Ela nao tem roteiro nem material de visao: isso esta em
`lume manual --pt visao` e nos outros capitulos, que misturam os dois. Cada exemplo abaixo e executado por
`tests/docs/ref_examples_gate.src` (na bateria de testes) com a toolchain instalada; o bloco embaixo de cada exemplo
e a saida exata dele.

Estados: **estavel** = Linux x86-64 e Windows x64, mesmo comportamento; **linux** / **windows** = so naquela
plataforma; **testado** = funciona, a API ainda pode mudar (um modulo marcado estavel mantem as suas funcoes e o que respondem: uma mudanca e escrita antes em docs/what-may-break.md); **privilegiado** = precisa de root (Linux) ou de
processo elevado (Windows); **kernel** = so dentro de um kernel `@freestanding` (secao 7a).

Todo builtin que um programa pode chamar esta aqui (a tabela `compiler/stage1/builtins_table.src`, coluna doc, e
conferida com este arquivo pelo gate de builtins); rotinas do runtime que nenhum programa chama e nomes que so o
compilador produz ficam de fora.

## 1. Programas e comandos

Um programa e um arquivo `.src`. As linhas `print` de topo rodam em ordem. `lume run f.src [args]` compila e roda,
`lume build f.src -o saida` grava um executavel nativo (`saida.exe` no Windows; um nome em `.exe` e compilado para Windows em qualquer sistema), `lume test f.src` roda cada
`fn test_*()` que devolve um valor verdade, `lume check f.src` checa os tipos sem rodar, `lume fmt f.src` formata
no lugar (`--check`, `--stdout`), `lume manual [capitulo]` mostra o manual (`--pt` em portugues). `lume run --profile f.src` mostra por funcao o
tempo proprio e total, chamadas e alocacoes, e o tempo do GC, no stderr ao terminar (funcoes expandidas no chamador
contam nele; `LUME_FL=off` as mantem; um laco de cauda e uma chamada); com `--flame=f.svg` ou `--flame-memory=f.svg` antes do fonte, desenha onde foi o tempo ou a memoria. `lume debug [--commands ARQ] [-x CMD]... f.src`
roda no depurador: pontos de parada numa funcao ou ARQUIVO:LINHA, `step` / `next` / `finish` / `continue` de linha
em linha, `bt` com a linha e os argumentos de cada quadro, `args`, `locals`, `print NOME` (`NOME.campo`, `NOME[0]`), `inside NOME`, `list`, `frame N`, `up`, `down`, `mark`
(fecha uma resposta), `output ARQ` (escreve em ARQ, anexando), e parada
num erro em tempo de execucao; comandos de texto, saida no stderr (uma IA o conduz com `-x`). `lume debug --dap`
serve o mesmo depurador pelo Debug Adapter Protocol no stdin / stdout (Content-Length ou um JSON por linha): launch,
pontos de parada por linha ou funcao, stackTrace, scopes, variables, evaluate, continue, next, stepIn, stepOut; eventos
stopped (breakpoint, step, exception num erro em tempo de execucao), output, exited, terminated.

`lume verify [--jobs=N] a.src b.src ...` roda check, test, prove, a checagem de formato e certify em muitos arquivos com N processos
(padrao 2); uma pasta na lista vale por todo `.src` e `.lume` dentro dela, como em `lume check --changed` (`lume verify .`);
o resultado de cada arquivo fica em cache pelo SHA-256 do pacote inteiro e das ferramentas, entao depois de
uma mudanca so o modulo alterado e os arquivos que o importam rodam de novo. Os testes de um modulo importado rodam uma
vez, com o proprio arquivo: ficam fora dos arquivos que o importam quando o modulo esta na lista (ou e da biblioteca,
que ja vem testada); um modulo fora da lista e testado com o arquivo que o usa. Cada linha mostra o tempo de cada etapa
(`ok   a.src  (check 0.030 s, test 0.124 s, prove 0.014 s, fmt 0.017 s, certify 0.027 s)`), entao uma etapa lenta
aparece; um arquivo sem contratos nao tem o que certificar e passa nessa etapa (o certificado dele nao tem linhas e diz `no row`).

Pacotes: `lume pkg publish [dir] --store=DIR` roda as verificacoes do proprio pacote (`lume test` em todo arquivo com
`fn test_`, `lume prove` em todo arquivo com contratos; um pacote com dependencias e verificado junto delas,
resolvidas no mesmo store) e guarda NOME/VERSAO imutavel com o SHA-256. `lume pkg add NOME@REQ` grava
`nome = "REQ"` em `[dependencies]` (REQ: `1.2.3`, `^1.2`, `~1.2.3`, `>=1.2`, `<2`, uma lista com virgulas como
`>=1.2, <2`, ou `*`). `lume pkg install --store=DIR` resolve o manifesto e as dependencias de cada pacote (a versao
que o `lume.lock` cita enquanto ela ainda serve, senao a maior versao do store que atende todos os requisitos; um
conflito cita cada requisito e quem o fez), confere cada copia com o hash publicado e com o hash do `lume.lock`, roda
os testes e as provas de cada pacote e so quando tudo passa preenche `lume_modules/` e grava versoes e hashes no
`lume.lock`. Uma instalacao recusada nao muda nada; `--allow-failing` instala mesmo assim, com um aviso. `--update`
ignora o lock e pega as versoes mais novas; `--locked` recusa qualquer mudanca no lock (CI).
`lume pkg resolve [dir] --store=DIR` mostra as versoes que o install pegaria e nao muda nada. `use NOME` encontra um
pacote instalado, tambem de dentro de outro. O store tambem pode ser dado por `LUME_PKG_STORE`.

Registros remotos: `--registry=https://host/caminho` (ou `[registry] url = "..."` no `lume.toml`, ou
`LUME_PKG_REGISTRY`) indica um registro com indice: o `lume-index.toml` na raiz tem uma tabela `[[package]]` por versao
(`name`, `version`, `archive`, o `sha256` do arquivo, o `hash` dos arquivos do pacote, `deps = ["util ^1.0"]`). O
indice e os arquivos vem pelo `std/http` (HTTPS: TLS 1.3, certificado conferido com as raizes do sistema e o nome do
host; `http://` simples so para esta maquina, salvo `--allow-http`); um caminho de diretorio funciona igual, sem rede.
Cada arquivo (um `.tar.gz` ustar que o `tar` tambem le, so com `lume.toml` e arquivos `NOME.src`) e conferido com o
SHA-256 do indice ANTES de qualquer extracao, guardado no cache (`--cache=DIR`, `LUME_PKG_CACHE`, padrao
`~/.lume/pkg-cache`) e entao preparado, testado, provado e instalado como um pacote do store; o `lume.lock` registra a
URL e o SHA-256 de cada arquivo, e uma versao publicada cujo arquivo mudou e recusada. `--registry=git+URL` le um
registro com indice guardado num repositorio git e fixa o commit no `lume.lock`. Uma dependencia
`nome = { git = "URL", rev = "REV" }` (gravada por `lume pkg add NOME --git=URL [--rev=REV]`) vem pelo `git` do
sistema (iniciado direto, sem shell) e fica fixada no commit no `lume.lock` ate um `--update`. Com `lume.lock` e cache
completos, `--offline` instala sem rede. `lume pkg publish [dir] --registry=DIR` roda as verificacoes do pacote, grava
`DIR/NOME/NOME-VERSAO.tar.gz` e acrescenta a versao em `DIR/lume-index.toml`; sirva DIR com qualquer servidor web
estatico, ou faca commit dele num repositorio git.

Pacotes assinados: `lume pkg keygen [ARQ]` cria uma chave de assinatura Ed25519 (padrao `~/.lume/pkg-signing.key`, lida
so por voce; nunca e substituida) e mostra a chave publica; `lume pkg pubkey [ARQ]` mostra de novo. O `publish
--registry=DIR` passa a assinar a versao (`--key=ARQ`, `LUME_PKG_KEY` ou o arquivo padrao quando existe): nome, versao,
SHA-256 do arquivo, hash dos fontes e dependencias. O `install` recusa assinatura que nao confere. O `lume.lock` guarda
a chave, e uma versao nova com outra chave, ou sem nenhuma, e recusada, a menos que voce passe `--trust-new-keys`.
Para decidir desde a primeira instalacao, escreva a chave no `lume.toml`: `[trust]` e `base = "CHAVE"` (varias com
virgulas). Sem `[trust]`, a primeira instalacao acredita no indice. Um store local (`--store=`) nao e assinado.

Exemplos oficiais: `examples/topics/*.src` (um arquivo por assunto, cada um rodado por `lume test`) e
`examples/diagnostics/` (para um codigo de diagnostico, `CODIGO_nome.bad` o mostra e `CODIGO_nome.fixed.src` e o
programa corrigido); `tests/docs/examples_gate.src` roda todos a cada versao.

```lume
fn square(x) = x * x
print square(7)
```
```output
49
```

## 2. Sintaxe

- `fn nome(a, b) = expr`, `pub fn` (exportada), `priv fn` (privada do modulo), `const NOME: T = expr`,
  `type T = A(x) | B(x, y)`, `use modulo`, `use modulo as apelido`, `use modulo (nome, nome)`, `use std/NOME` (sempre o NOME da biblioteca padrao, mesmo que o projeto tenha um NOME.src), `## comentario` (ate o fim da linha).
- Expressoes: `let x = e in corpo`, `if c then a else b`, `match v` com um `Padrao => expr` por linha,
  `fn(x) => expr` (closure; captura variaveis), `{a: 1, b: 2}` (registro), `r.a` (campo), `{ r with a: 3 }`
  (copia com um campo trocado), `[1, 2, 3]` (lista), `Cons(h, t)` / `Nil`.
- Inteiros tem 64 bits; um overflow para o programa (exit 3). `/` trunca em direcao a zero, `%` tem o sinal do
  operando da esquerda. `*` `/` `%` ligam mais forte que `+` `-`. Comparacoes e `and` / `or` / `not` dao
  booleanos, impressos como `true` / `false`. Uma funcao cuja resposta e uma comparacao responde um bool, com `-> bool` escrito
  ou nao, com nome ou sem, e tambem uma funcao recebida como `v: fn(int) -> bool`: aritmetica sobre ela (`fn small(q: int) = q < 3`, depois `small(2) + 1`) e `[T0001]`; escreva
  `if small(2) then 1 else 0`.
  Um nome do nivel de cima guarda o tipo do seu valor como um nome dentro de uma funcao: `let b = small(1)` e depois `b + 1`, no nivel de
  cima ou numa funcao, tambem e `[T0001]`.
  O que uma funcao da e conhecido pelo tipo de resultado escrito para ela, qualquer que seja o tipo: uma lista, um registro, um enum, uma
  tupla, um nome de tipo, uma funcao. Vale para a funcao recebida como parametro (`v: fn(int) -> [int]`: `v(1) + 1` e `[T0001]`), tambem
  parametro de uma funcao sem nome, de uma funcao dentro de outra e de um metodo; para a funcao num campo de um registro
  (`type Box = {f: fn(int) -> bool}`, `(b.f)(1)`); para um nome cujo `let` escreve o tipo ou o liga a uma funcao do programa, a uma
  funcao escrita no lugar ou a uma chamada que responde uma; e para o que uma funcao responde (`fn mk() -> fn(int) -> bool`: `(mk())(1)`, e
  `v: fn(int) -> fn(int) -> bool`: `(v(1))(2)`, sao bools). Onde nenhum tipo de resultado esta escrito (`v`, `v: fn(int)`, um parametro de
  tipo como em `fn(int) -> T`, uma funcao tirada de uma lista ou de um mapa) o valor e `any`: e usado como vem e conferido quando o programa roda.
  Uma tupla nao e numero, nem texto, nem bool, nem lista (`[T0001]`), e um nome ligado a uma chamada guarda a lista ou a tupla que o tipo
  do resultado diz: depois de `let (a, b) = f()` com `f() -> (int, str)`, `a` e um int e `b` um str.
- Strings sao bytes (UTF-8): `count` conta bytes, `+` junta duas strings e nada converte sozinho (`str(x)` faz uma
  string, `toint(s)` le um numero).

```lume
type Shape = Circle(r) | Rect(w, h)
fn area(s) = match s
    Circle(r)  => 3 * r * r
    Rect(w, h) => w * h
print area(Circle(2))
print area(Rect(3, 4))
let p = {x: 1, y: 2}
print p.x + p.y
let q = { p with y: 10 }
print q.y
print 7 / 2
print 0 - 7 / 2
print 7 % 3
```
```output
12
12
3
10
3
-3
1
```

## 2a. Comandos, sequencias, erros como valores, tamanhos declarados, traits

Desde a 2026.51.18. Estas formas valem em todo sistema que o compilador nativo alcanca.

| Forma | O que e |
|---|---|
| `var n = 0`, `n += 1`, `while c`, `loop`, `for x in xs`, `for i in 0..n step 2`, `break`, `continue`, `return` | comandos em um bloco escrito por recuo; o `for` percorre uma faixa, lista, texto, mapa ou conjunto |
| `outer: for ..` com `break outer`, `break v`, `for .. else` | um laco com nome, um laco que da um valor, e o que ele da quando nenhum `break` rodou |
| `[f(x) for x in xs if c]`, `{k: v for ..}` | uma lista ou um mapa feito de outro |
| `xs[a..b]`, `xs[a..=b]`, `xs[-1]` | um pedaco de lista ou texto; indice negativo conta do fim |
| `x in xs`, `a ** b`, `0 < x < 10` | pertence, potencia, comparacoes em cadeia (cada valor e calculado uma vez) |
| `\|x\| x * 2`, `xs.each \|x\| ..`, uma `fn` dentro de outra | closures e funcoes internas |
| `fn f(x, by = 2)`, `f(by: 5, x: 1)`, `fn g(xs: ...int)`, `g(...list)` | valores padrao, argumentos por nome, qualquer numero de argumentos |
| `Some(n) if n > 5`, `1 \| 2`, `[a, b, ..]`, `{x, y}`, `all @ [a, ..]`, `1..9`, `'a'..='z'` | padroes do `match` |
| `T ! E`, `type E = error ..`, `fail E1`, `f()?`, `f() catch v` | erros como valores: `Ok(v)` ou `Err(e)` |
| `T?`, `a?.b`, `a ?? b`, `guard let x = e else ..` | um valor que pode faltar: `Some(v)` ou `None` |
| `u8` `u16` `u32` `u64` `u128` `usize` `i8` `i16` `i32` `i64` `i128` `f32` | numeros de tamanho declarado, conferidos onde chegam: `let`, campos, argumentos, resultados, os itens de uma lista, opcao, mapa ou conjunto. Outro valor e [T0608]. O que `+`, `-` e `*` dao tambem tem de caber: `u8` 200 + 100 para o programa |
| `e as T`, `e as? T`, `e as! T` | para numero, `str`, `bool`, tipo de faixa ou `distinct`: para quando nao cabe, da uma opcao, corta os bits |
| `type Age = int in 0..=150`, `qty: int in 1..5`, `kind: str in ["a", "b"]`, `x: int where x > 0` | tipos de faixa e de condicao |
| `type Uid = distinct int` | outro tipo sobre a mesma palavra: `Uid(7)`, `u.raw()`; nao se mistura com `int` ([T0604]) |
| `type Hour = mod 24` | numeros que dao a volta: `Hour(23) + Hour(5)` e `Hour(4)` |
| `[T; n]`, `[v; n]`, `fn dot[n: int](a: [int; n], b: [int; n])` | lista de n elementos, lista preenchida com v, um tamanho com nome |
| `prop name: T = e`, ou `get = e` e `set(v) requires c = self.f = v` | propriedade de um registro: lida e escrita como um campo |
| `@derive(Show, Eq, Ord, Hash, Clone, Default, Serde)` | as funcoes de sempre, escritas pelo compilador |
| `@derive(Serde)` | `v.to_json()`, `T.from_json(texto)`, `v.to_value()`, `T.from_value(j)` e, para um tipo de campos simples, `T.from_row(nomes, celulas)`. Ler da `T ! str`, e o erro diz o lugar: `$.lines[2].price: a number is wanted, not a text`. Um `T?` pode faltar ou ser `null`, um campo com valor padrao pode faltar, um decimal guarda os digitos. `impl Serde for T` escreve uma forma propria |
| `type Order = schema "shop.sql"`, `schema "shop.sql#orders"` | o tipo que um arquivo descreve: uma tabela SQL, uma mensagem de Protocol Buffers, um JSON Schema ou um exemplo em JSON, um CSV com cabecalho. O caminho parte da pasta do fonte; o nome depois de `#` escolhe um entre varios. O arquivo e lido quando o programa e compilado, e um arquivo que nao serve e [R0211] |
| `decimal`, `decimal(12, 2)` | um numero guardado digito por digito, como tipo de campo, parametro ou resultado: digitos alem do declarado sao recusados, nunca arredondados |
| `texto.find(parte)`, `xs.find(f)` | o lugar de um texto dentro de outro, ou o primeiro item que f aceita: `Some(v)` ou `None` |
| `f64[m/s]`, `int[px]`, `unit px`, `unit knot = km/h` | unidades de medida: as do SI e seus multiplos usuais ja existem, as outras se declaram. `*` e `/` fazem a unidade do resultado; `+`, `-` e comparacoes pedem a mesma ([T0610]). `x as f64` tira a unidade; nada dela resta quando o programa roda |
| `fn sq[u: unit](x: f64[u]) -> f64[u^2]` | uma funcao para qualquer unidade |
| `using h = open(p)`, `using h = e with f` | fecha h no fim do bloco, seja qual for a saida (`return`, `fail`, `break`), o ultimo primeiro: pelo `drop` do tipo, por um metodo ou funcao `close`, ou por `f(h)`. Um tipo que nada fecha e [T0611] |
| `impl Drop for T` com `fn drop(self)` | um valor de T e liberado uma vez, quando a variavel, o registro, a lista, o mapa ou a opcao que o guarda acaba ou recebe outro valor; primeiro o seu `drop`, depois o que ele guarda. O que e respondido, guardado ou dado a um parametro `own` muda de dono e e liberado la; qualquer outro parametro so le |
| `-> T ! str`, `fail "text"` | um erro que e so um texto (ou um `int`) |
| `trait T`, `impl T for X`, `impl X`, `trait B: A`, `const N: T`, `type U`, `Self.U` | metodos, com corpo proprio quando o `impl` nao da um; constantes e tipos de um trait; um trait que pede outro |
| `impl Add for X` (`Sub` `Mul` `Div` `Rem` `Neg` `RAdd` `RSub` `RMul` `RDiv` `Eq` `Ord` `Index` `Show`) | os operadores, `x[i]`, e como `print` e `str` escrevem o valor |
| `fn f[T: Ord + Show](a: T)` | funcao generica; os limites sao conferidos onde ela e chamada |
| `r.f(x)` | a funcao f do programa ou da biblioteca chamada com r na frente, `f(r, x)`. Quando r e um registro e o campo f guarda uma funcao, e ela que e chamada, com x: `ctx.record(1, 2)` e `(ctx.record)(1, 2)`. O tipo de r decide na compilacao; quando o tipo nao e conhecido e ha outra f visivel, o valor decide quando o programa roda |
| `r"a\n"`, `'a'`, `{x:.2}` | texto cru, um caractere, um valor escrito com duas casas |
| `"a {x} b"`, `"a ${x} b"` | o mesmo texto: as duas formas sao regra, `{x}` e a usual. O que esta nas chaves e um furo quando comeca por letra, algarismo, `(` ou `[` logo depois da chave e pode ser uma expressao: `{x + 1}`, `{r.name}`, `{x:>5}`. `{}`, `{ x }`, `{-x}` e `{"a":1}` sao texto |
| `"{{x}}"`, `"\{x\}"`, `"\${x}"` | as proprias chaves: `{x}`, `{x}` e `${x}`. Use `\{` para uma chave sozinha e `{{` .. `}}` aos pares |
| `"${secret:"` | texto, pois nenhuma chave o fecha; `"${secret:X}"` e um furo e pede um nome `secret` ([R0200]). Escreva `"$\{secret:X}"`, ou texto cru |
| `r"${secret:X} {a} \n"` | texto cru: sem furos e sem escapes, para SQL, JSON, expressoes regulares e os formatos de outros programas. Nele nao ha como escrever `"`; `""".."""` aceita aspas e varias linhas, mas os furos dele sao furos |
| `let r = 1..5`, `1..=5`, `1..10 step 3`, `5..` | uma faixa e um valor: `r.len()`, `3 in r`, `r.to_list()`, `r.map(..)`; e escrita com o fim de fora, `1..=5` como `1..6`. A sem fim vai em `for`, `take`, `zip` e parecidos |
| `Point(x, y: 0)`, `Rect(h: 2, ..)`, `6.. => e` | partes de um registro ou variante pelo nome, e uma faixa sem fim, em um padrao |
| `for own x in xs` | cada item pertence a sua volta |
| `list[T]` | o mesmo tipo que `[T]` |
| `re"(?<year>\d{4})-(?<month>\d\d)"` | uma expressao regular conferida na compilacao ([P0005] diz a coluna). `r.find(s)` da `Some(m)` com `m.text`, `m.start`, `m.stop` e um campo por grupo com nome (`T?` quando o grupo pode faltar); `r.find_all(s)`, `r.is_match(s)`, `r.full(s)`, `r.split(s)`, `r.replace(s, "$<year>")`. Tambem e um padrao de `match`, com os grupos como nomes. O tempo cresce com o texto, nunca de forma explosiva |
| `macro unless(cond, body)` com `quote` | uma forma nova da linguagem: `$nome` poe o argumento no lugar, `body` recebe o bloco recuado da chamada e os nomes que a macro cria sao so dela. Um erro nela e [P0006]. `lume expand app.src` mostra o programa que sobra |
| `when target.os == "windows"` .. `elif` .. `else` | escolha feita na compilacao, no nivel de cima, numa funcao ou como valor (`when c then a else b`): o ramo nao escolhido nem e lido. Conhece `target.os`, `target.arch`, `target.bits` e as constantes do programa |
| `comptime` e um bloco | constantes, funcoes e `assert` calculados na compilacao; o programa leva so os valores. `comptime (expr)` e `let x = comptime` com um bloco sao o mesmo num lugar so |
| `fn vec[T, n: usize]() -> [T; n]`, `vec[int, 3]()` | um valor entre colchetes, conhecido na compilacao. Sem colchetes ele vem do argumento: `fn dot[n: usize](a: [int; n], b: [int; n])` recusa listas de tamanhos diferentes |
| `rule path(x, z) when EDGE(x, y), path(y, z)` | com `use std/rules`: as regras de um nome sao uma funcao que da todas as respostas, `path()`. Condicoes: outra regra, uma lista do programa, um registro por nome (`people(name: n, age: a)`), `_`, `not p(x)`, `a > 50`, `let d = a + b`. Um nome que o programa nao tem e um parametro: `reach(start: [1])` ([P0007]) |
| `run "ls -la" \| lines \| filter it.ends_with(".src")` | com `use std/sh`: programas e etapas numa expressao. `\| run ".."` liga dois programas por um pipe do sistema; `< caminho`, `<<< texto`, `> caminho`, `>> caminho`; um furo e um argumento, tenha o que tiver, e nenhum shell le o texto. Etapas: `lines`, `text`, `ok`, `code`, `save caminho`, `append caminho` e toda funcao de listas; `it` e o valor. Um programa que falha para este, ou e um erro com `catch` e `?` ([P0008]) |
| `rc(v)`, `arc(v)`, `r.downgrade()` | um valor com varios donos: a conta sobe quando o nome e dado a outro nome, a uma lista ou a um registro, e desce onde um nome acaba; o ultimo solta o valor (`impl Drop`). `r.strong_count()`, `r.get()`, `r.drop()`; `w.upgrade(other)` de um `weak`. Campos, metodos, indices e lacos usam o valor de dentro |
| `cell(v)` | um lugar cujo valor muda: `c.get()`, `c.set(v)`; tipo `cell[T]` |
| `mutex(v)`, `rwlock(v)`, `atomic(n)` | com `use std/sync`: `using g = m.lock()` e entao `g.get()`, `g.set(v)`; `m.with(f)`, `m.update(f)`; `l.read()`, `l.write()`; `n.add(1)`, `n.cas(old, new)`, `n.load()`. Tipos `mutex[T]`, `rwlock[T]`, `atomic[int]` |
| `shared_words(n)` | n inteiros que varios processos mudam juntos, cada operacao de uma vez: `load store add sub swap cas max min wait len`. Crie antes de iniciar os processos |
| `shared_box(bytes, v)` | qualquer valor sob uma trava, entre processos: `load`, `store`, `update(f)`, `with(f)`, `lost()`. Um processo que termina com ela deixa o ultimo valor inteiro e o proximo continua |
| `weak` (`r.downgrade()`) | uma referencia fraca nunca mantem o valor vivo: quando o ultimo dono e solto com drop, ou quando nenhum rc ou arc e mais alcancavel e houve uma coleta, `w.upgrade(d)` responde `d`, e continua assim |
| `b: &buf`, `b: &mut buf`, `&b`, `&mut b`, `own b` | um buffer tem um nome que o altera ou qualquer numero de nomes que o leem, em codigo com e sem anotacoes: [O0011] dado duas vezes a uma chamada que o altera, [O0013] usado depois de alterado por outro nome, [O0014] alterado atraves de `&`, [O0001] usado depois de `own`. Copie dados simples com `buf_slice(b, 0, buf_len(b))`, ou use um so nome |
| `(unsafe f(..))`, `/ {unsafe}`, `unsafe fn` | obrigatorio para tudo que le ou escreve em um endereco, chama o sistema ou chama uma funcao de C ([E0201], na chamada). `lume fix --unsafe ARQ` escreve a palavra, `lume audit unsafe ARQ` lista essas linhas. Em um kernel, variaveis `@mmio` e `@port` nao precisam dele; um lugar fora da variavel para com [T0608] |
| `/ {global}` | o efeito de uma funcao que le ou muda estado do nivel de cima (uma `cell`, um `signal`, um buffer ou uma arena num `let`, ou um registro, lista ou closure que guarde um deles), tambem atraves do que ela chama. E inferido quando nao ha linha de efeitos; `/ pure`, ou uma linha sem ele, e [E0200]; `shard`, `par for` e `kernel fn` o recusam. Um `var` do nivel de cima atribuido numa funcao e [R0209]. Cada processo tem a sua copia do estado |
| `with alloc = a in corpo` | com `use std/arena`: o que o corpo cria pertence a arena `a` ate o corpo terminar; o resultado do corpo e a saida dele e continua valido, o resto e liberado e zerado na hora. Um valor criado no corpo e guardado em celula ou global mais antigo que o corpo e [O0020]; o que sai por um caminho que o texto nao mostra (valor de funcao, metodo, mapa, array, canal) e ainda e alcancado continua vivo. Os bytes pedidos pelo corpo contam na capacidade (saida 12 acima dela). Um valor que nao e uma arena viva para com 'invalid arena handle' |
| `let secret_k = ..`, `buf_wipe(b)`, `(unsafe text_wipe(s))` | chaves: um texto ou buffer novo com nome `secret_` e zerado no fim do escopo quando nada mais o tem; a pilha e os registradores sao zerados depois de cada builtin `crypto_` e da funcao mais externa que lida com um segredo. `buf_wipe(b)` zera os bytes de b e responde b; `text_wipe(s)` responde 1 quando os bytes do texto foram zerados onde estao (todo outro nome do mesmo texto ve os zeros), 0 para um literal do programa ou um texto de ate 7 bytes. `stack_copies(b)` (std/arena) conta o que sobrou na pilha |
| `secret[T]` (T: `buf`, `str`, `int`) | um valor que nao vaza por acidente: `secret_seal(v)` copia v para memoria travada, `secret_take(b)` tambem zera o buffer b. Nao pode ser impresso, posto em texto, comparado com `==`, usado em calculo, em `if` / `match` / indice, nem guardado onde o tipo nao e `secret[T]` ([C0013]). `secret_len(s)`, `secret_eq(a, b)` (tempo constante, 1 ou 0), `secret_live(s)` (1 ate ser zerado) o leem; `(unsafe secret_reveal(s))` da os bytes no lugar, ainda sob as regras de tempo constante [C0009], e `(unsafe secret_declassify(s))` um valor comum. E zerado por `secret_wipe(s)`, no fim do escopo que o criou, quando o ultimo nome some, e antes do tratador de uma falha pega por `try`; `secrets_live()` conta os vivos. `LUME_WIPE=off` na compilacao desliga so a limpeza do fim do escopo. Um valor de tipo desconhecido so e barrado na execucao; um `secret[int]` e um texto de ate 7 bytes sao palavras comuns da maquina depois de revelados |
| `resource type`, `using x = e`, `drop(x)`, `defer` | um valor de um tipo de recurso tem de ser liberado em todo caminho ([O0004]). `using x = e` libera no fim do bloco, `drop(x)` na hora, `defer f(own x)` em toda saida; `defer drop(x)` libera uma vez. `pub resource type` e aceito. Tipos de recurso da biblioteca: `Arena` (`using a = arena_new(n)`, `arena_destroy(own a)`), as guardas de std/sync (`using g = m.lock()`), `LaneSlot` de std/lane. Um tipo de recurso sem `impl Drop`, num programa que captura falhas, mantido sobre codigo que pode falhar e [O0004]. Arquivos, sockets, conexoes e bancos de dados nao sao tipos de recurso |
| `defer`, `errdefer`, `using`, `drop` sob um `try` | quando um `try` pega uma falha, as limpezas de cada bloco entre os dois rodam, da ultima para a primeira, uma vez cada; uma limpeza que falha nao impede as outras. Quando ninguem pega a falha, a mensagem dela sai, as limpezas rodam do mesmo modo e o programa termina com status 3 (nao em falta de memoria, estouro de pilha nao pego, falha de memoria ou `os_exit`, nem num kernel) |
| `spawn(e)`, `shard i in a..b => e` | num `scope`, `spawn(e)` e uma tarefa, esperada onde o valor e usado; `shard i in a..b => e` e a soma de e para a <= i < b, em processos |
| `law l(x: int) requires R = B` | uma lei assume os seus `requires` e os `where` dos parametros na prova. `ensures`, `terminates` e `where` do resultado sao recusados numa lei, e `requires` numa lei temporal ([P0002]) |
| `@tested(test_nome)` | acima de uma `law`, numa linha propria: a lei e declarada e o teste a executa, para o que passa do que o provador acompanha. O que o provador deixa em aberto dela tem no certificado o estado `tested`, nao `proven`: `proven_count` nao a conta, `tested_laws` e o selo a citam, e o certificado vale. Uma lei que o provador refuta continua recusada. Sem funcao com esse nome: [V0025]; com um certificado que chama de `tested` uma lei sem essa marca na fonte: [K0029]. |
| `@stack_bound(N)` | a funcao, com tudo o que chama, precisa de no maximo N bytes de pilha, ou o build falha com o numero ([E0211]). A funcao e `@no_alloc` tambem, e tudo o que ela chama ([E0210]). x86-64 Linux, Windows, macOS e kernels; [E0212] nos outros alvos e com `--protect`. Sinais, interrupcoes e o caminho de um programa que esta terminando (a mensagem, as limpezas) nao entram na conta |
| `http.Failed(..)`, `sh.ShError.Failed(..)`, `use m (Failed)` | um construtor pertence ao modulo que o declara: dois modulos podem declarar um mesmo nome, e dentro de cada um o nome simples e o seu. Um uso que ve dois e nao escolhe e [W0003]. A impressao, as mensagens e o JSON mostram o nome como foi escrito |
| `query t where a > 1 order by b desc select (a, sum(c) as total) limit 10` | com `use std/data`: sobre uma lista, um `table[T]` ou uma tabela de um banco, as mesmas palavras: `join u on ..`, `left join`, `where`, `group by`, `having`, `order by`, `select`, `distinct`, `limit`, `offset`. Um nome e uma coluna da linha, conferida com o tipo; `t.a` diz de quem ([P0009], [T0612]). O resultado e uma lista |
| `table[T]()`, `index t by a, b`, `unique index t by a`, `persist table[T] t at "caminho" key a` | com `use std/data`: uma tabela com tipo, seus indices, e uma tabela num arquivo cujas mudancas acontecem inteiras ou nao acontecem. `table[T].in_db(pgsql_source(db), "nome")` e uma tabela do PostgreSQL, SQLite (`sqlite_source`) ou DuckDB (`duckdb_source`): um `query` sobre ela roda la |
| `let i = index t by city, balance desc` | um indice como valor: as linhas nessa ordem, tambem depois de uma mudanca em `t`. `i.seek(chave)` (Some(linha) ou None), `i.seek_soft(chave)` (a primeira que nao vem antes), `i.range(de, ate)`, `i.rows()`, `for row in i`; a chave de varias colunas e `(a, b)`, e so as primeiras tambem servem de chave. `i.cursor()`: `top`, `bottom`, `skip(n)`, `seek`, `row`, `pos`, `eof`, `bof`, `refresh` |
| `relation placed_by: Order.customer_id -> Customer.id` | dois tipos ligados pelas colunas, `Filho.(a, b) -> Pai.(c, d)` para varias: `query orders join customers on placed_by`, `placed_by.parent(order, customers)`, `.children(customer, orders)`, `.orphans(orders, customers)`. As colunas e os tipos sao conferidos ([T0612]) |
| `report nome(params)` e, embaixo, `of linhas`, `title`, `page n`, `group chave` (com `header`, `footer` e outros grupos dentro), `column e as "T" width n right sum`, `footer` | com `use std/report`: uma funcao que responde um Report: `.text()`, `.pages()`, `.html()`, `.csv()`, `.write(caminho)`. Um nome e uma coluna das linhas, conferida ([T0612]); sum, count, avg, min, max, first e last perguntam sobre o grupo. Um numero largo demais para a coluna sai como `***`, nunca cortado |
| `form nome for T` e, embaixo, `title`, `field f as "Rotulo" readonly required width n long hidden choose lista check cond else "motivo"`, `check cond else "motivo"` | com `use std/ui`: `nome.view(linha)`, `.html(linha, action:, errors:, hidden:)`, `.read(enviado, onto: linha)` (`T ! [FormError]`: o que nao aparece, ou e readonly, nunca vem do que foi enviado), `.ask(linha)` no terminal |
| `2026-12-20d`, `14:30t`, `1.5h`, `250ms` | com `use std/date`: um dia, uma hora do dia e uma duracao, conferidos quando o programa e compilado. `d + 3d`, `d2 - d1`, `d + 14:30t`; os tipos sao `date`, `time`, `datetime` e `duration` |
| `let (a, (b, c)) = p`, `for (k, (v, w)) in xs`, `fn((x, y), z) => ..` | um par dentro de um par, desfeito onde recebe nome |
| `pvec[1, 2]`, `pmap{"a": 1}`, `pset{1, 2}`, `atom(v)` | com `use std/persistent`: colecoes que nunca mudam (`v.push(x)`, `m.set(k, x)` dao uma nova), e um lugar que guarda um valor: `a.get()`, `a.set(v)`, `a.swap(f)`, `a.cas(old, new)`, `a.watch(f)` |
| `impl Iter for T` (`fn next(mut self) -> X?`), `impl IntoIter for T` (`fn iter(self)`) | `for x in value` e `[f(x) for x in value]` sobre um tipo do programa |
| `a / b` de decimais | exato quando termina em 18 digitos; se nao, 6 casas a mais que o operando mais fino, arredondado ao par: `1.0 / 3.0` e `0.3333333` |
| `fn power(comptime n: int, x: int)` | um parametro que o compilador conhece: uma copia da funcao para cada valor, com os `if` e `match` sobre ele ja resolvidos. `comptime T: type` recebe um tipo |
| `f[int]`, `T.default()`, `T.zero()` | a funcao de um so tipo como valor; a funcao que um trait da ao tipo do parametro |
| `fn big[T](a: T, b: T) -> T where T: Ord + Show` | os limites de um parametro de tipo depois do resultado |
| `type Ids = [u64]`, `type Table[T] = map[str, T]`, `const Word: type = u32`, `fn Pair(comptime T: type) -> type = ..` | outro nome para um tipo |
| `embed "logo.png"` | os bytes de um arquivo da pasta da fonte, lidos na compilacao (um buffer). Mudar o arquivo refaz o programa; [C0271] quando falta ou esta fora da pasta |
| `t.0`, `t.1`, `t[0]` | as partes de uma tupla; um lugar que ela nao tem para o programa, como numa lista |
| `fn area(w: int, h: int = w)` | um valor padrao pode usar os parametros antes dele |
| `?`, `_` | um buraco: o programa nao compila, e a mensagem diz o tipo esperado ([A0001]) |
| `a +% b`, `a +\| b`, `a +? b` (e `-`, `*`) | corta os bits, para no limite do tamanho, ou da uma opcao; `@overflow(wrap)` antes de uma funcao faz os operadores simples dela cortarem |
| `type Pair[A, B] = {a: A, b: B}`, `Pair[int, str]` | um tipo com varios parametros |
| `fn evens(n: int) -> gen[int]` com `yield i` dentro | um gerador: o corpo continua do `yield` cada vez que se pede um valor. Vai em `for`, `map`, `filter`, `zip`, `take(n)`, `find`, `to_list()`; `g.next()` da `Some(v)` ou `None`, e `g.send(v)` faz de v o valor do `yield` em que parou |
| `lazy e`, `force(z)`, `z.force()` | um valor calculado na primeira vez que se pede, e guardado |
| `scope s` com `s.spawn f(x)` ou `s.spawn` e um bloco | tarefas que se revezam num processo, sem trava e sem corrida de dados; o escopo termina quando todas terminam. `h.await` e o resultado, `h.cancel()` a encerra, `sleep(ms)` deixa as outras andarem |
| `let (tx, rx) = chan[int](capacity: 16)`, `let c = chan[int]()` | um canal, pelas duas pontas ou como um valor so (tambem num campo do tipo `chan[int]`). `tx.send(v)` espera enquanto ele esta cheio, `rx.recv()` da `Some(v)`, ou `None` depois de `tx.close()`; `for v in rx` segue ate ele ser fechado |
| `select` com `v = rx.recv() => e`, `tx.send(v) => e`, `x = h.await => e`, `after(ms) => e`, `else => e` | o primeiro que pode andar; com `else` nao espera |
| `250.ms`, `1.s`, `5.min`, `2.h` | um tempo com a unidade: um numero de milissegundos |
| `par for i in 0..n`, `xs.par_map(f)`, `xs.par_filter(f)`, `xs.par_reduce(v, f)` | as voltas divididas entre os processadores, com a resposta do laco comum: `out[i] = v`, `sum += v`, `best = max(best, v)` e `out.push(v)` voltam na ordem das voltas. Uma volta que le o que outra muda e erro |
| `effect Ask {fn ask() -> int}`, `handle f() with` e `ask() => resume(4)` | um efeito e quem o responde: `resume(v)` continua da chamada com v, uma vez, varias, ou nenhuma (entao o braco e o valor do `handle` inteiro); `return v => e` trabalha sobre o resultado. `with handler Ask {fn ask() -> int = 4} in e` e a forma curta para uma resposta sem `resume` |
| `todo`, `todo "por que"` | uma parte por escrever: o programa compila com um aviso que diz o tipo ([W0100]), e para quando chega ali |

Valores `bool` sao escritos `true` e `false`, tambem dentro de uma lista ou registro e onde nenhum tipo e declarado; `str(b)` continua `1` ou `0`.
`char` e um tipo proprio: `'a'` e escrito `a`, `'a'..='e'` e uma faixa de caracteres, `97 as char` e `c as int` vao de um ao outro (um numero que nao
e caractere para o programa). Ao lado de um operador, ou onde se pede um `int`, um caractere e o seu numero: `ord_at(s, 0) == 'a'`, `c - '0'`, `let n: int = 'a'`.
Um numero com ponto, `1.5`, e um `f64` onde se pede `f64` e um decimal nos outros lugares.

```lume
type Age = int in 0..=150
type Uid = distinct int
type Trouble = error
    Empty
    TooBig(int)

@derive(Show, Eq, Ord)
type Point = {x: int, y: int = 3}

impl Add for Point
    fn add(self, o: Point) -> Point = Point(self.x + o.x, self.y + o.y)

fn half(n: int) -> int ! Trouble =
    if n == 0
        fail Empty
    if n > 100
        fail TooBig(n)
    n / 2

fn quarter(n: int) -> int ! Trouble = half(half(n)?)

fn total(xs: ...int) -> int =
    var sum = 0
    for x in xs
        if x < 0
            continue
        sum += x
    sum

print [x * x for x in 1..=5 if x % 2 == 1]
print "lume"[1..3]
print [1, 2, 3][-1]
print total(1, 2, -5, 3)
print quarter(40)
print quarter(500)
print quarter(0) catch 0
print Point(1) + Point(x: 2, y: 4)
print Point(1) < Point(2)
print Uid(7).raw() + 1
print 300 as? u8
print 300 as! u8
print 3.9 as int
print "{3.14159:.2}"
let r = for x in [3, 8, 12]
    if x > 5
        break x
else
    0
print r
print match [1, 2, 3]
    [] => "empty"
    [a, ..] if a > 0 => "starts with {a}"
    _ => "other"
```
```output
[1, 9, 25]
um
3
6
Ok(10)
Err(TooBig(500))
0
Point(x: 3, y: 7)
true
8
None
44
3
3.14
8
starts with 1
```

Geradores, tarefas e tratadores valem em programas nativos; `--target wasm32-web-dom` os recusa pelo nome ([T0902]).

```lume
effect Ask {fn ask() -> int}
fn twice() -> int / {Ask} = ask() * 10 + ask()
fn squares() -> gen[int] =
    var i = 1
    loop
        yield i * i
        i += 1
fn both() -> int =
    let (tx, rx) = chan[int](capacity: 2)
    var sum = 0
    scope s
        s.spawn
            for x in squares().take(4)
                tx.send(x)
            tx.close()
        for v in rx
            sum += v
    sum
let r = handle twice() with
    ask() => resume(4)
    return v => "got {v}"
print r
print both()
print squares().take(3)
```
```output
got 44
30
[1, 4, 9]
```

## 3. Erros em tempo de execucao

O programa para com exit 3 e uma linha no stderr em: overflow de inteiro, divisao por zero, indice fora de uma
lista ou buffer, campo que o registro nao tem, valor do tipo errado para a operacao, `match` sem braco. O
`lume test` mostra essa parada como teste que falhou e segue com os outros. Depois da mensagem vem as chamadas
que levaram ate ali, da mais interna para fora, uma linha `  at NOME (arquivo.src:LINHA)` cada (uma funcao expandida
no chamador e uma chamada de cauda nao deixam linha; `LUME_FL=off` mantem as funcoes pequenas como chamadas).

```lume
print 9223372036854775807 + 1
```
```output
exit 3
stderr: lume: integer overflow
```

## 3a. Codigos de diagnostico

Todo diagnostico traz um codigo entre colchetes (`[T0604]`) ou, em JSON (`lume agent check`), o campo `"code"`.
"compilador" = `lume build / run / test / check`; "analisador" = `lume check` e `lume agent check`. Um codigo com
exemplo tem em `examples/diagnostics/` o programa que o produz (`.bad`) e o corrigido (`.fixed.src`), conferidos
pelo gate dos exemplos a cada versao.

| Codigo | Significado | Quem informa | Exemplo |
|---|---|---|---|
| `A0001` | um buraco, `?` ou `_`: a mensagem diz o tipo esperado e pode propor um candidato | analisador | `A0001_typed_hole` |
| `W0100` | aviso: um `todo` ainda por escrever, com o tipo esperado | analisador | `W0100_todo` |
| `A0002` | `total fn` cuja recursao nao se prova decrescente | analisador | `A0002_not_terminating` |
| `A0003` | valor de uma funcao `extern "c"` ou de `llm fn` chega sem verificacao ao resultado de `pub fn` ou a um destino confiavel (`let n = f(x) in verify(n, n >= 0)`, ou um `if` sobre ele) | analisador | `A0003_unverified_ai_value` |
| `A0004` | patch semantico de AST com funcao inexistente ou expressao malformada | lume agent patch | - |
| `C0001` | interno: construcao sem traducao (chamada por valor dentro de contrato) | compilador | - |
| `C0002` | nome sem valor onde o codigo e gerado: o nome de um tipo escrito onde se espera um valor (`print int`) | compilador | `C0002_type_name_as_value` |
| `C0009` | desvio ou match sobre valor secreto (vazamento por tempo) | analisador | `C0009_secret_branch` |
| `C0010` | codigo emitido de funcao `@secret` desvia, divide ou le fora do seu quadro | ltv (lume tv) | - |
| `C0011` | o que um kernel de tempo constante (`@secret` + `@no_alloc`) nao traduz sem desvios | compilador | `C0011_secret_kernel_shift` |
| `C0012` | deslocamento literal fora de 0..63 | compilador | `C0012_shift_count_literal` |
| `C0013` | um `secret[T]` impresso, posto em texto, comparado com `==`, usado em calculo, em `if` / `match` / indice, ou guardado onde o tipo nao e `secret[T]` | compilador | `C0013_secret_printed`, `C0013_secret_compared`, `C0013_secret_branch` |
| `C0014` | `--check-passes`: o resultado de um passo do otimizador e recusado pelo seu verificador (`--on-refused keep` mantem a forma anterior ao passo) | compilador | - |
| `C0271` | `comptime embed`: caminho invalido, vazio, com `..` ou inexistente | compilador | - |
| `C0430` | capsula aberta sem a permissao, ou adulterada | lume capsule | - |
| `C1001` | erro na avaliacao comptime (overflow, `unquote` fora de `quote`...) | compilador | `C1001_comptime_overflow` |
| `D0002` | duas funcoes com o mesmo nome | compilador | `D0002_duplicate_function` |
| `D0003` | dois tipos com o mesmo nome | compilador | `D0003_duplicate_type` |
| `D0004` | literal de registro com um campo repetido | compilador | `D0004_field_given_twice` |
| `D0273` | `comptime table_schema(T)` de tipo que nao e registro suportado | compilador | `D0273_table_schema_of_int` |
| `D0405` | simbolo ou endereco ausente do `.lsym` | lume symbolize | - |
| `E0001` | interno: erro do compilador que o analisador nao classificou | analisador | - |
| `E0002` | interno: uma analise parou (reporte com o programa) | analisador | - |
| `E0200` | efeito que a assinatura nao declara (`/ pure`, kernel, ISR, shard, capacidade), inclusive o estado do nivel de cima (`global`) | compilador | `E0200_effect_of_pure_fn`, `E0200_state_of_the_top_level` |
| `E0201` | memoria num endereco, o sistema ou uma funcao de C usados fora de `unsafe` | compilador | `E0201_address_without_unsafe` |
| `E0210` | codigo `@no_alloc` que pode alocar (int sem limite, chamada que aloca), ou registro, tupla ou lista fixa do quadro usado como valor inteiro; `bit_and(x, MASCARA)` e uma leitura de 8, 16 ou 32 bits tem faixa conhecida | compilador | `E0210_no_alloc_unbounded` |
| `E0211` | a funcao precisa de mais pilha que o seu `@stack_bound(N)`, ou a pilha dela nao pode ser medida, como numa funcao recursiva em AArch64 ou RISC-V (a mensagem traz o numero medido) | lume build (lstack, lstackw) | - |
| `E0212` | `@stack_bound` onde o build nao tem codigo que consiga medir (alvo que nao e x86-64, AArch64 nem RISC-V; `--protect`), ou numa funcao para a qual nao pode ser medido | compilador, driver | - |
| `E0220` | um pacote em `lume_modules` usa `unsafe`, assembly, funcao de C, memoria compartilhada, memoria num endereco, o sistema ou codigo estrangeiro que o `[permissions]` do lume.toml do projeto nao concede; ou uma linha de `[permissions]` nao pode ser lida | lume build, check, test, pkg install (driver) | - |
| `E0221` | `lume build --profile release` (ou `ship`) de um programa que usa um modulo de pesquisa: o programa nao fica la | lume build (driver) | tire o `use`; `lume manual ai <modulo>` diz ate onde se pode confiar em cada modulo |
| `E0231` | `delivery = "2026.52.9"` em `[check]` no `lume.toml` do projeto, e a Lume que roda o comando e outra entrega (`lume --version` diz qual). O projeto e construido com uma entrega so: um kernel e seus programas feitos por duas nao combinam | lume check / build / run / test (driver) | `lume +2026.52.9 <comando>` quando essa versao esta guardada (`lume channel list`), ou instale-a, ou mude a linha; `LUME_DELIVERY=warn` segue com um aviso. O valor e a versao, ou os 8 primeiros digitos ou mais do hash do DELIVERY.txt |
| `E0232` | o `lume.toml` do projeto tem um erro: falta `name` ou `version`, uma edicao que nao e conhecida, uma palavra que a chave nao aceita. A mensagem diz qual | todo comando que le o projeto (lmod) | - |
| `E0305` | valor usado depois de movido por `chan_send_linear` (imediatos copiados ficam) | compilador | `E0305_linear_used_after_send` |
| `E0306` | locks fora da ordem, lock retido no retorno, ou ciclo de espera entre atores | compilador | `E0306_lock_never_released` |
| `I0002` | funcao exportada para WASM fora do fragmento escalar i64 | analisador | - |
| `I0003` | declaracao C nao suportada ou repetida no cabecalho | lume adapt | - |
| `I0004` | funcao exportada para C (`pub extern "c" fn`) com mais de 6 parametros | compilador | - |
| `I0275` | recusa de interoperabilidade do alvo | ltarget | - |
| `K0005` | escrita fisica na faixa de texto/rodata do kernel [32768..458751] | analisador | `K0005_write_into_kernel_text` |
| `K0006` | recursao mutua em kernel freestanding | analisador | `K0006_kernel_mutual_recursion` |
| `K0007` | builtin so de kernel (I/O de porta, MSRs, cli / sti / hlt, CR3, invlpg, IDT, interrupcoes, boot de AP, troca de tarefa, `vga_*`) num programa hospedado | compilador | `K0007_kernel_builtin_in_hosted` |
| `K0010` | certificado de outra fonte (hash diferente) | lcert | - |
| `K0011` | obrigacao da fonte sem entrada no certificado | lcert | - |
| `K0012` | entrada do certificado sem obrigacao na fonte | lcert | - |
| `K0013` | termo do certificado nao e a obrigacao da fonte | lcert | - |
| `K0014` | declaracao ou expressao fora do fragmento certificavel | lcert | - |
| `K0015` | fonte ilegivel como um todo | lcert | - |
| `K0016` | tipo de obrigacao fora do fragmento | lcert | - |
| `K0017` | declaracao ou entrada de certificado repetida | lcert | - |
| `K0023` | contrato cujo `requires` nunca vale, contrato cujo termo nao afirma o `ensures` em nenhum caminho (a funcao nunca retorna), ou lei que supoe o que nunca vale, dado como provado por um certificado; uma linha `refused_empty`. Sem o fonte, uma lei cujo termo comeca por um teste que nunca vale nao e recusada: o selo e `checked, not verified` e o `--check-source` decide | lcert | - |
| `K0018` | o certificado nao lista uma funcao de C, ou uma chamada de codigo de fora, que o codigo sob as suas obrigacoes chama | lcert | - |
| `K0019` | o certificado esconde um `unsafe` que o fonte tem | lcert | - |
| `K0020` | o certificado esconde um builtin que o codigo sob as suas obrigacoes chama | lcert | - |
| `K0021` | o certificado esconde uma obrigacao que foi suposta ou deixada para a execucao | lcert | - |
| `K0022` | o certificado tem duas listas `assumed`, ou a contagem nao e o numero de entradas | lcert | - |
| `K0025` | certificado da forma antiga, cujo hash nao cobre a lista `assumed`: gere de novo com `lume certify` | lcert | - |
| `K0026` | o certificado lista um builtin que a tabela nao tem, ou diz dele outra coisa | lcert | - |
| `K0027` | o compilador poe uma chamada no programa e o certificado nao a lista | lcert | - |
| `K0028` | uma funcao que o kernel alcanca chama algo do sistema operacional (arquivos, processos, rede, argumentos do programa); o `lume check` diz, com a funcao | compilador | `K0028_system_call_in_a_kernel` |
| `K0029` | o certificado diz que um teste verifica uma lei, e a fonte nao tem `@tested(..)` com esse teste acima dela | lcert | - |
| `K0024` | um certificado cita, em `uses`, uma lei ou um contrato que nao esta provado antes da linha que o usa | lcert | - |
| `K0400` | corpo de kernel GPU fora de aritmetica escalar, let e if | lume agent kernel | `K0400_kernel_outside_fragment` |
| `L0001` | string nao terminada | compilador | `L0001_unterminated_string` |
| `L0002` | outro erro lexico (escape desconhecido, caractere invalido) | compilador | `L0002_bad_escape` |
| `L0003` | numero malformado (digito colado a nome, base invalida, `_` no fim) | compilador | `L0003_digit_glued_to_name` |
| `L0004` | comentario de bloco `#[` nao fechado | compilador | `L0004_unterminated_block_comment` |
| `L0010` | simbolo definido duas vezes no assembly | lasm | - |
| `M1001` | payload nao e ASCII imprimivel | lume mesh | - |
| `M1002` | campo do payload ausente, repetido ou desconhecido | lume mesh | - |
| `M1003` | operacao de transacao desconhecida | lume mesh | - |
| `M1004` | construcao fora do fragmento do protocolo semantico | lume mesh | - |
| `M2001` | compilador recusou o AST canonico sem diagnostico | lume mesh | - |
| `M2002` | funcao ou assinatura repetida, orfa ou ambigua | lume mesh | - |
| `M2003` | alvo semantico nao suportado | lume mesh | - |
| `M2004` | capacidades fora do conjunto negociado | lume mesh | - |
| `M2005` | pedido alem dos limites negociados | lume mesh | - |
| `M3001` | aceitacao `prove` com obrigacao nao provada | lume mesh | - |
| `M3002` | alvo do contrato ausente ou ambiguo | lume mesh | - |
| `M3003` | substituicao de contrato inexistente | lume mesh | - |
| `M3004` | indice de linhagem inexistente | lume mesh | - |
| `N0400` | `grad` / `jvp` / `vjp` de funcao fora do fragmento diferenciavel | compilador | `N0400_autodiff_division` |
| `O0001` | uso de valor movido | compilador | `O0001_use_after_move` |
| `O0002` | mover de um parametro emprestado | compilador | `O0002_move_from_borrowed` |
| `O0004` | recurso nunca liberado, devolvido ou repassado: tambem o dado a um parametro que so olha, movido para `_`, posto em rc, arc, cell, signal ou numa lista entregue, ou um parametro `own` nao liberado em algum caminho. Arenas, as guardas de std/sync e os lugares de uma lane sao recursos. Tambem um tipo de recurso sem `impl Drop` mantido sobre codigo que pode falhar, num programa que captura falhas | compilador | `O0004_resource_dropped` |
| `O0010` | ligacao imutavel emprestada como `mut` | compilador | `O0010_immutable_to_mut` |
| `O0011` | valor emprestado `mut` e lido na mesma chamada; um buffer dado duas vezes a uma chamada que o altera, ou alterado por uma tarefa ou um `par for` enquanto algo o usa; dois elementos escolhidos quando o programa roda, escritos sem nome numa chamada ou num registro que altera um enquanto usa o outro | compilador | `O0011_conflicting_borrows` |
| `O0012` | parametro `own` recebeu argumento sem `own` | compilador | `O0012_missing_own` |
| `O0013` | mover ou mutar com emprestimo ativo; um buffer usado depois de alterado por outro nome, inclusive por `buf_addr(b)`; um ciclo de funcoes cujos buffers nao se resolvem em 200 rodadas | compilador | `O0013_move_while_borrowed` |
| `O0014` | um buffer que so pode ser lido (`&`) e alterado | compilador | `O0014_write_through_shared` |
| `O0020` | emprestimo de local escapa da funcao, tambem por uma funcao auxiliar, um construtor ou um conteiner (rc, arc, cell, signal, valor do nivel de cima, canal); um valor de uma arena que sai da regiao (referencia devolvida ou usada depois do fim da arena, arena encerrada sob uma referencia guardada, valor de um corpo `with alloc` guardado em celula ou global mais antigo) | compilador | `O0020_borrow_escapes`, `O0020_arena_reference_escapes`, `O0020_with_alloc_value_stored` |
| `O0021` | `pub fn` devolve emprestimo sem `from PARAM` | compilador | `O0021_borrow_without_origin` |
| `O0030` | alocacao em codigo `@freestanding` sem `with alloc` | compilador | - |
| `P0001` | delimitador ainda aberto no fim do arquivo | compilador | `P0001_unclosed_at_end` |
| `P0002` | outro erro de sintaxe | compilador | `P0002_parse_error` |
| `P0004` | `@derive` de um nome que nao pode ser derivado | compilador | - |
| `P0003` | duas instrucoes ou funcoes na mesma linha | compilador | `P0003_two_functions` |
| `P0004` | atributo desconhecido (erro em `@no_alloc`, `@secret`...) | compilador | `P0004_unknown_attribute` |
| `P0005` | expressao regular que nao se le (parentese aberto, repeticao de nada, grupo repetido) | compilador | `P0005_regular_expression` |
| `P0006` | `macro`, `when` ou `comptime` mal escrito, ou com um valor que so existe quando o programa roda | compilador | `P0006_macro_argument` |
| `P0007` | uma `rule` mal escrita: um nome que nada liga, um `not` que passa pela propria regra, ou regras de um nome com tamanhos diferentes | compilador | `P0007_rule` |
| `P0008` | um pipeline `run ".." \| ..` mal escrito: texto sem programa, um programa depois de uma etapa sobre valores, uma etapa sem nome, ou sem `use std/sh` | compilador | `P0008_pipeline` |
| `P0009` | um `query`, `table[T]`, `index` ou `persist` mal escrito: uma clausula repetida ou vazia, um item de `select` sem nome, ou sem `use std/data` | compilador | `P0009_query` |
| `PC0002` | entrada do cache de provas recusada (versao, esquema ou digest) | lproof_cache | - |
| `PC0003` | binario do provador ausente para as obrigacoes nao cacheadas | lproof_cache | - |
| `PC0005` | falhas de cache onde todas deviam acertar | lproof_cache | - |
| `R0001` | artefato do componente ausente ou vazio | lume registry | - |
| `R0002` | o kernel de prova independente recusou o certificado | lume registry | - |
| `R0003` | toolchain do registro incompleta | lume registry | - |
| `R0004` | alvo diferente de x86_64-linux-elf | lume registry | - |
| `R0005` | outro erro do registro (a mensagem diz qual) | lume registry | - |
| `R0200` | chamada a funcao inexistente | compilador | `R0200_undefined_function` |
| `R0201` | funcao com prefixo do runtime no nome, ou com o nome de uma rotina interna ligada | compilador | `R0201_builtin_clash` |
| `R0202` | builtin chamado com numero errado de argumentos | compilador | `R0202_builtin_arguments` |
| `R0203` | chamada a rotina interna do runtime | compilador | `R0203_internal_routine` |
| `R0204` | `f[...]` sobre uma funcao | compilador | `R0204_index_a_function` |
| `R0205` | local com nome de builtin e chamado (a chamada vai ao builtin) | compilador | `R0205_local_named_like_builtin` |
| `R0206` | nome com inicial maiuscula num padrao e lido como variavel (e construtor: o braco nunca roda) | compilador | `R0206_capitalized_pattern_name` |
| `R0207` | `buf_addr(f(...))`: endereco de um buffer que nada segura (o coletor pode libera-lo) | compilador | `R0207_address_of_unnamed_buffer` |
| `R0208` | nome de um modulo importado com lista, `use m (a, b)`, que nao esta na lista (ou nome listado que o modulo nao define) | bundler | `R0208_unlisted_import` |
| `R0209` | um nome que esconderia uma variavel que o bloco muda, ou um nome que nao pode mudar ali (um `var` do nivel de cima atribuido numa funcao: use uma `cell`, ou um parametro e um resultado) | compilador | `R0209_hides_a_variable`, `R0209_var_of_the_top_level` |
| `R0210` | um argumento ou uma parte por um nome que nao existe, dado duas vezes, ou antes de um por posicao | compilador | `R0210_no_such_parameter` |
| `R0211` | `type T = schema "arquivo"` com um arquivo que falta, nao serve ou tem mais de um tipo | driver | `R0211_schema_file` |
| `R0300` | `lume agent` (e a sessao interativa) perguntado sobre um arquivo que usa um modulo que nao foi achado: nao ha programa sobre o qual responder | lume agent | `R0300_agent_module_not_found` |
| `S0001` | spawn fora de scope, ou capturando valor nao Send ou `var` (um rc numa tarefa, tambem dentro de um registro, lista ou closure: use arc) | compilador | `S0001_spawn_captures_var` |
| `T0001` | erro de tipo (argumento, ramo ou retorno de outro tipo); `lume check` diz o mesmo erro de um argumento como `T2001` | compilador | `T0001_type_error` |
| `T0300` | formas de tensor que nao concordam | compilador | `T0300_tensor_shape` |
| `T0400` | impl sem um metodo do trait | compilador | `T0400_impl_missing_method` |
| `T0401` | metodo chamado em tipo sem impl | compilador | `T0401_method_without_impl` |
| `T0404` | dois impls de um metodo para tipos que sao o mesmo valor quando o programa roda (`distinct`, `mod N`, a base deles): um valor `dyn` nao seria distinguido | compilador | `T0404_dyn_same_value` |
| `T0402` | metodo do impl que nao esta no trait | compilador | `T0402_method_not_in_trait` |
| `T0403` | metodo do impl com tipos diferentes do trait | compilador | `T0403_method_parameter_type` |
| `T0500` | funcao generica de let usada em tipo incompativel | compilador | `T0500_polymorphic_let_misuse` |
| `T0601` | condicao de `if` que nao e bool | compilador | `T0601_int_condition` |
| `T0602` | bool devolvido onde se declarou int, ou o contrario | compilador | `T0602_bool_returned_as_int` |
| `T0603` | argumento de tipo diferente do declarado no parametro | compilador | `T0603_argument_type` |
| `T0604` | `+` (e `and`/`or`) entre tipos diferentes: `+` nunca converte; tambem uma chamada que da um texto ou uma lista a um parametro que a funcao sempre usa em conta (`fn half(x) = x / 2` e `half("ten")`) | compilador | `T0604_plus_never_converts` |
| `T0605` | let anotado com um tipo recebe outro | compilador | `T0605_let_annotation` |
| `T0606` | ramos de `if` / `match` de tipos diferentes | compilador | `T0606_branch_types` |
| `T0607` | `requires` / `ensures` / law que nao e bool | compilador | `T0607_clause_not_bool` |
| `T0608` | valor fora do tipo declarado: `u8`, `i16`, um tipo de faixa, `[T; n]` | compilador, ou o programa ao rodar | - |
| `T0609` | `as` para um tipo sem conversao | compilador | `T0609_as_into_record` |
| `T0610` | unidade de medida nao declarada, ou duas unidades diferentes numa soma, comparacao, argumento ou resultado | compilador | `T0610_units_added` |
| `T0611` | `using` com um valor que nada fecha | compilador | `T0611_using_without_close` |
| `T0612` | um `query` com uma coluna que as linhas nao tem, que duas tabelas tem, ou que tambem e um nome do programa; ou que soma onde se olha uma linha so | compilador | `T0612_query_column` |
| `T0613` | funcao declarada `-> never` cujo ultimo comando pode voltar | compilador | `T0613_never_comes_back` |
| `T0614` | variavel criada `undefined` que pode ser lida antes de ter valor | compilador | `T0614_undefined_read` |
| `T0615` | campo lido de um valor que e `Some(..)`, `None`, `Ok(..)` ou `Err(..)` | compilador | `T0615_field_of_an_option` |
| `T0616` | os parametros de um tipo diferem: uma lista ou um registro escrito onde se quer outro tipo, um `Bx[str]` onde se quer `Bx[int]`, uma funcao de textos onde se quer `fn(int) -> int`, um resultado dentro de um tipo generico | compilador | `T0616_type_parameter` |
| `T0900` | construcao fora do fragmento do alvo escolhido | ltarget | - |
| `T0901` | fonte fora do fragmento de kernel para alvo bare-metal; em `aarch64-linux-elf`: o que este alvo nao tem (bibliotecas compartilhadas, `--link`, `--protect`, `-g`, `--tv`) | ltarget, lume_driver | - |
| `T0902` | o front end lumec recusou a fonte (o diagnostico segue); em `wasm32-web-dom`: o programa precisa do que uma pagina nao tem (processos, sockets do sistema, hardware) | ltarget, lwasm | - |
| `T0903` | lumec ausente | ltarget | - |
| `T1001` | construtor que nenhum tipo declara, num programa que declara um tipo proprio | compilador | `T1001_unknown_constructor` |
| `T1002` | match sem uma variante, ou construtor com aridade errada | compilador | `T1002_match_missing_variant` |
| `T1003` | tipo de registro nao declarado, ou campo que ele nao tem | analisador | `T1003_unknown_record_field` |
| `T2001` | tipo do argumento difere do parametro (inclui moedas de money); `lume build` e `lume run` dizem o mesmo erro como `T0001` | analisador | `T2001_money_currency` |
| `T2002` | funcao devolve tipo diferente do declarado | analisador | `T2002_return_type` |
| `T2101` | leitura de campo que o registro nao tem | compilador | `T2101_missing_field` |
| `T3001` | parametro `comptime T: type` recebeu um valor (aviso) | analisador | `T3001_comptime_needs_type` |
| `V0001` | contrato refutado, com contraexemplo | prove | `V0001_contract_refuted` |
| `V0002` | acima do orcamento `@bound(cycles: N)` | analisador | `V0002_wcet_budget` |
| `V0003` | obrigacao mais fraca que na versao base | lume proof-diff | - |
| `V0004` | contratos entre modulos ou leis relacionais que nao compoem | analisador | - |
| `V0005` | lei temporal (`always`, `eventually`, `until`, `leads_to`) refutada | prove | `V0005_temporal_law_refuted` |
| `V0006` | contrato cujo `requires` nunca vale (nenhuma chamada o cumpre), contrato de uma funcao em que nenhum caminho retorna (todo caminho para ou chama a propria funcao), ou lei cujo antecedente nunca vale: nao prova nada e e recusado; as linhas de terminacao e de orcamento de ciclos dessa funcao tambem dizem `refused_empty`. Um metodo de um `impl` e nomeado `op (impl P for T)` | prove, check, certify, verify | `V0006_empty_contract` |
| `V0020` | `@model`: nao e `fn f(x: T) -> V` sobre um tipo do programa, ou segundo modelo do mesmo tipo | compilador | - |
| `V0021` | modelo com efeito ou que le estado | compilador | - |
| `V0022` | modelo cujo termino nao e mostrado | compilador | - |
| `V0023` | modelo chamado por codigo que roda (so contratos, leis, modelos e testes o chamam) | compilador | - |
| `V0024` | `model(e)` de um tipo sem modelo | compilador | - |
| `V0025` | `@tested(test_nome)` que nao esta acima de uma lei, ou o programa nao tem a funcao `test_nome` | compilador | `V0025_tested_law` |
| `W0001` | credencial literal na fonte (`sk-`, `ghp_`, `AKIA`, PEM) | compilador | `W0001_hardcoded_secret` |
| `W0002` | segredo literal achado pela varredura de protecao | lume protect | - |
| `W0003` | um nome (funcao, construtor) que dois modulos importados definem usado sem escolher um | compilador (erro) | `W0003_duplicate_name` |
| `W0004` | f64 e int misturados numa expressao | compilador (aviso) | `W0004_f64_int_mix` |
| `W0005` | chamada a funcao marcada `## Deprecated:` em outro modulo | compilador (aviso) | - |
| `W0006` | um `}}` num texto que nao fecha nada (escreva um `}` so): recusado, pois o que ele escreve depende do resto do texto (`LUME_W0006=warn` volta a ser aviso); ou um modulo que existe como `NOME.lume` e como `NOME.src`: vale o `.lume` | driver (recusa; o segundo caso e aviso) | `W0006_brace_that_closes_nothing` |
| `W0007` | com `lume check --undecided`: a conferencia nao soube o tipo de um valor que vai para um tipo declarado, e um valor errado ali so aparece quando o programa roda | driver (aviso) | - |
| `W0022` | com `lume check --no-any`: uma funcao publica cuja assinatura diz `any`, ou nao diz o tipo de um parametro ou do resultado; basta um comentario acima dela com o motivo e a palavra `any` | driver (aviso) | - |
| `W0008` | um `ensures` que vale seja o que for que a funcao devolva (`result == result`, `1 == 1`): nao diz nada, e um contrato feito so dessas clausulas tem o estado `vacuous`, nao `proven`. Uma lei verdadeira pela forma (`true`, `x == x`) ou por casos dos proprios testes (`x >= 0 or x < 0`, `not (a < b and b <= a)`) e `vacuous` do mesmo jeito; uma lei que precisa de um fato da aritmetica (`x * x >= 0`, `a + b == b + a`) ou fala de uma funcao e uma lei | prove, check (aviso) | `W0008_ensures_says_nothing` |
| `W0009` | um contrato que fala de arquivos (`fs_read_file(p)`, `fs_path_exists(p)`) e nao e acompanhado, com o motivo: uma clausula chama outra funcao (`count(fs_read_file(p))`), o corpo chama uma que pode mudar qualquer arquivo (`fs_append_sync`), um arquivo e nomeado por uma expressao. O contrato fica `runtime_checked`: o programa o confere quando roda | prove, check (aviso) | `W0009_files_not_followed` |
| `W0010` | uma funcao joga fora a resposta de uma chamada que muda algo la fora (`let z = fs_write_sync(..) in "salvo"`) e nenhum teste que chega a ela olha o que ela fez: o teste passa quando nada aconteceu. Leia o arquivo, olhe o status do processo, faca a funcao responder o que a chamada responde, ou de a ela um `ensures`. Os testes rodam do mesmo jeito; `LUME_W0010=off` silencia | test, verify (aviso) | `W0010_test_looks_at_nothing` |
| `W0011` | um numero feito de bits (`f64_from_bits`, `buf_f32_get`) e comparado e ninguem perguntou `is_nan`: com um NaN ali a comparacao responde falso, e um limite nunca e passado. `LUME_W0011=off` silencia |
| `W0012` | `s.spawn(fn() => work())`: a tarefa responde uma funcao que ninguem chama, entao `work` nunca roda. Escreva `s.spawn(work())`, ou as linhas embaixo de `s.spawn`. `LUME_W0012=off` silencia |
| `W0013` | `xs.push(4)` como comando sobre um parametro, um `let` ou o valor de um modulo: a chamada responde uma lista nova, ninguem a pega e `xs` fica como estava. Use `var`, ou pegue a resposta: `let more = xs.push(4)`. O mesmo para `append`, `insert`, `remove`, `add` e `extend` da biblioteca, nunca para uma funcao do programa. `LUME_W0013=off` silencia |
| `W0014` | um `match` com os bracos de um `enum` sobre um valor que pode ser um registro de outro tipo, porque nada diz o tipo dele: escreva o tipo do parametro. `LUME_W0014=off` silencia | compilador (aviso) | `W0014_match_over_no_type` |
| `W0015` | `{k: 1}` onde `k` e um valor do lugar: faz um registro com um campo chamado `k`. Para um mapa com o valor de `k` como chave escreva `{(k): 1}`. `LUME_W0015=off` silencia | compilador (aviso) | `W0015_field_named_as_a_value` |
| `W0016` | um laco de um kernel cria um valor (registro, texto, variante) a cada volta: um kernel nao tem coletor, entao o heap enche. Ponha o laco em `mem.within`, use `mem.turns`, ou trabalhe num buffer criado uma vez. `LUME_W0016=off` silencia | compilador (aviso) | `W0016_kernel_loop_that_allocates` |
| `W0017` | um modulo de pesquisa (`ai_runtime`, `capsule`, `lconcurrency`, os motores `lume_*`) num programa que o `lume build` faz: pesquisa e demonstracao, nao e para um produto. `lume build --profile release` e `--profile ship` recusam com [E0221]. `LUME_W0017=off` silencia | build |
| `W0021` | um modulo citado por `use` foi achado na pasta acima da que tem `lume.toml`, fora do projeto. Um modulo e procurado, nesta ordem, em: a pasta do arquivo que o cita, a pasta atual, a pasta acima do arquivo, a pasta acima da atual, depois a biblioteca da Lume (`use std/NAME` vai direto a biblioteca). | driver |
| `T0617` | `[check] typed = "public"` (ou `"all"`) do `lume.toml` do projeto: uma funcao do projeto tem um parametro sem tipo escrito, ou `any` em um parametro ou no resultado. `public` deixa de fora as funcoes `priv` e os testes; a biblioteca e os pacotes nao sao olhados. Na mesma secao `braces = "warn"` faz o `W0006` ser aviso (sozinho ele recusa o programa; `"off"` nao diz nada). | driver |
| `T0618` | um campo de um `@region(n) type` comeca dentro do campo anterior, ou termina depois dos `n` bytes da regiao. A mensagem diz o campo, o lugar dele e onde o anterior termina | compilador | escreva os campos na ordem dos lugares; cada `at` fica no fim do campo anterior ou depois, e o ultimo termina no tamanho ou antes |
| `T0619` | um tipo escrito nos parametros ou no resultado de uma funcao, ou (com letra maiuscula) num caso de um `enum`, que nao foi declarado no programa nem num modulo que o arquivo usa. A mensagem da o nome mais proximo | compilador | corrija o nome, declare o tipo, ou acrescente o `use` do modulo dele |
| `W0018` | `toint` recebe um valor que com certeza e int, f64, decimal ou bool: ele le um int de um str, entao o programa para nessa chamada. `f64_int(x)` da a parte inteira de um f64. `LUME_W0018=off` silencia | compilador (aviso) | `W0018_toint_of_a_number` |
| `W0023` | um decimal escrito com 16 digitos ou mais e fator de um produto (`x * 0.7071067811865476`). Um numero com ponto e um decimal, o produto de decimais e exato, e com mais de 18 digitos o programa para. Um numero de ponto flutuante tem expoente, `0.7071067811865476e0`. `LUME_W0023=off` silencia | compilador (aviso) | `W0023_long_decimal_in_a_product` |
| `W0020` | uma linha de `[permissions]` concede um tipo que o pacote nao usa | driver (aviso) | - |
| `W0064` | programa sem a partida hospedada (imagem de kernel) para Windows | lumec --win64 | - |
| `W0065` | programa sem a partida hospedada (imagem de kernel) para macOS | lumec --darwin | - |

## 4. Builtins basicos (estavel)

| Builtin | Resposta | Com argumento errado |
| --- | --- | --- |
| `count(s)` | bytes de uma string, ou elementos de uma lista | para num valor sem tamanho |
| `at(s, i)` | o byte em i como string de um byte | `""` quando i esta fora |
| `slice(s, a, b)` | bytes a..b-1, limitados a string | — |
| `ord_at(s, i)` | o byte em i como int (0..255) | para quando i esta fora |
| `chr(n)` | a string de um byte n (0..255) | para fora de 0..255 |
| `str(v)` | o texto de um valor | — |
| `toint(s)` | o inteiro que os digitos do comeco de s escrevem | `0` quando s nao comeca com um inteiro, e `12` para `12x`: para um texto que vem de fora escreva `s.parse_int()`, que responde `Some(n)`, ou `None` quando s nao e exatamente um inteiro |
| `print v` / `emit(s)` / `flush()` | escrevem no stdout | — |
| `ord(s)` | o primeiro byte de s como int (0..255); `0` para `""` | para com um valor que nao e string |
| `utf8_chr(n)` | os bytes UTF-8 (1 a 4) do ponto de codigo n | n <= 0, um surrogate (U+D800..U+DFFF) ou n > U+10FFFF: escreve `lume: utf8_chr requires a non-zero Unicode scalar <= U+10FFFF` no **stdout** e sai com 3 (sem pilha de chamadas, nao e capturado por um try) |
| `slicen(s, x, a, b)` | `slice(s, a, b)`; x nao e usado (qualquer valor) | como `slice` |
| `lidx(v, i)` | `v[i]`: o item i de uma lista, ou o byte i de uma string como string de um byte | para com indice fora (`list index out of bounds`), indice que nao e int, ou valor que nao se indexa |
| `printval(v)` | escreve o texto de v (como `print`) e uma quebra de linha no stdout | a resposta dele nao e um valor Lume: chame so pelo efeito, nunca use o que ele responde |

```lume
print count("héllo")
print slice("abcdef", 1, 4)
print ord_at("A", 0)
print chr(66)
print str(42) + "!"
print toint("123") + 1
print bit_and(12, 10)
print bit_shl(1, 4)
print at("ab", 5) == ""
print toint("abc")
print slice("abc", 2, 9)
print count([1, 2, 3])
```
```output
6
bcd
65
B
42!
124
8
16
true
0
c
3
```

Operacoes de bits (estavel; ints sao de 64 bits em complemento de dois):

| Builtin | Resposta |
| --- | --- |
| `bit_and(a, b)` / `bit_or(a, b)` / `bit_xor(a, b)` | o e / ou / ou exclusivo bit a bit |
| `bit_not(a)` | o complemento bit a bit, `-a - 1` |
| `bit_shl(a, k)` | a deslocado k casas para a esquerda; os bits que saem da palavra de 64 bits se perdem (sem parada por estouro) |
| `bit_shr(a, k)` | a deslocado k casas para a direita, aritmetico (o sinal fica: `bit_shr(-16, 2)` e -4) |

Uma contagem de deslocamento fora de 0..63 para o programa (`lume: shift count outside 0..63`, saida 3); uma
literal e recusada na compilacao ([C0012]).

Falhar e capturar (estavel): `ctfail(s)` falha com a mensagem s do proprio programa. Fora de um try, s vai para o
stderr como esta (sem quebra de linha acrescentada, sem pilha de chamadas) e o programa sai com 3.
`(unsafe __lume_try_begin())` abre um try e responde 0; quando um erro em tempo de execucao ou um `ctfail` acontece antes do
`__lume_try_end()` correspondente, o controle volta para aquela chamada, que entao responde
1, e `__lume_try_msg()` da a mensagem (o s do `ctfail` como esta, o texto de um erro do runtime com a quebra de
linha dele, `""` quando nada falhou ainda; ela nao e limpa depois). `__lume_try_end()` fecha o try mais interno e
responde 0 (tambem sem try aberto). No maximo 16 trys abertos ao mesmo tempo; o 17o para o programa. `lume test`
roda cada teste dentro de um try assim.

```lume
fn risky(x) = if x > 3 then ctfail("too big") else x * 2
fn guarded(x) = if (unsafe __lume_try_begin()) == 0 then (let r = risky(x) in let e = __lume_try_end() in str(r)) else "failed: " + __lume_try_msg()
print guarded(2)
print guarded(5)
print ord("A")
print utf8_chr(233)
print lidx([10, 20, 30], 1)
print bit_not(5)
print bit_shr(0 - 16, 2)
```
```output
4
failed: too big
65
é
20
-6
-4
```

## 5. Buffers de bytes (estavel)

`buf_new(n)` (n bytes zerados), `buf_len(b)`, `buf_get(b, i)` (0..255), `buf_set(b, i, v)` (devolve b),
`buf_get_u64le(b, off)` / `buf_set_u64le(b, off, v)` (8 bytes little-endian em off como inteiro de 64 bits com sinal),
`buf_copy(dst, d_off, src, s_off, n)` (src um buffer ou uma string: um quadro que chega como string vai para um
buffer que ja existe, sem criar outro), `buf_slice(b, off, n)`, `buf_from_str(s)`, `buf_to_str(b, off, n)`,
`buf_addr(b)` (endereco do byte 0, para chamadas de sistema). Indice fora do buffer ou valor fora de 0..255 para o
programa. `buf_shared(n)` e um buffer em memoria compartilhada com os processos que `os_fork` criar depois (o que
um escreve, todos leem). Com `use par`: `par_pool(n, fn(k, job) => ...)` cria n processos trabalhadores uma vez,
`par_run(pool, job)` roda a funcao em todos ao mesmo tempo e devolve a soma das respostas (as escritas deles nos
buffers compartilhados ficam visiveis), `par_slice(k, n, total)` e o primeiro item do trabalhador k, `par_queue()` /
`par_reset(q)` / `par_take(q)` entregam numeros de item um a um a quem pedir (nucleos mais rapidos pegam mais),
`par_close(pool)`
os encerra.

```lume
let b = buf_new(4)
let s = buf_set(b, 0, 255)
print buf_len(b)
print buf_get(b, 0)
print buf_get(b, 1)
```
```output
4
255
0
```

Pintura (pixels BGRA, 4 bytes cada; cada uma responde os pixels percorridos, ou -1 para argumento errado):
`buf_bgra_fill(dst, doff, n, color, rows, stride)` escreve uma cor sobre n pixels de cada uma de `rows` linhas;
`buf_bgra_cover(dst, doff, mask, moff, n, color, rows, dstride, mstride)` aplica uma cor atraves de uma mascara de um byte
por pixel; `buf_bgra_over(dst, doff, src, soff, n, opacity)` aplica n pixels de src sobre dst. std/uiraster pinta com elas.

Video e codec (estavel; os argumentos sao buffers, deslocamentos em bytes e strides; cada um devolve -1 com
argumento errado): `buf_bgra_to_i420`, `buf_i420_to_bgra`, `buf_bgra_to_i420_rows(src, stride, w, h, dst, r0, r1)` (so as
linhas r0 .. r1 - 1, r0 par, escritas onde a conversao inteira as poe: cada trabalhador de um pool converte a sua faixa
num unico buffer I420 compartilhado), `buf_sad16x16 / buf_sad8x8 / buf_sad4x4 (a, ai, sa, b, bi, sb)` e
`buf_satd4x4 / buf_satd16x16 (iguais)` (SSE2), `buf_h264_fdct4x4 / buf_h264_idct4x4 (src, si, dst, di)` (blocos int16),
`buf_h264_quant4x4 (src, si, qp, intra, dst, di)` (devolve os niveis nao nulos), `buf_h264_dequant4x4 (src, si, qp,
dst, di)`, `buf_h264_sub4x4 (a, ai, sa, pred, pi, dst)`, `buf_h264_recon4x4 (pred, pi, res, ri, dst, di)`,
`buf_h264_intra4x4 / buf_h264_intra16x16 (frame, fi, fs, modo, disponivel, dst)` (bits de disponivel: 1 esquerda, 2 topo,
4 topo-direita, 8 topo-esquerda). Com `use h264`: `buf_h264_cavlc4x4 (coef, ci, nc, maxc, out, pos)` codifica
um bloco de maxc (16, 15 ou 4) coeficientes int16 em ordem zigzag com CAVLC (nC -1: DC de croma) em out a partir do
bit pos e devolve {pos, total} (a nova posicao de bit, -1 com argumento errado ou buffer cheio, e o TotalCoeff).
`buf_h264_mb_i4 (src, si, ss, rec, ri, cfg)` codifica um macrobloco Intra4x4 inteiro numa chamada: para cada um
dos 16 blocos (ordem luma4x4BlkIdx) as 9 predicoes que os vizinhos permitem, custo SATD + lambda x (1 no modo
previsto, senao 4); a mais barata e transformada, quantizada e reconstruida em rec. cfg (pelo menos 592 bytes,
int32 little endian) traz rs, qp, lambda, os vizinhos do macrobloco (1 esquerda, 2 topo, 4 topo-direita, 8
topo-esquerda) e os modos vizinhos (bytes 16..23, 255 = nenhum); devolve os modos (32..47), niveis nao nulos
(48..63), os niveis em zigzag prontos para o CAVLC (64 + 32 x bloco) e os codigos de modo (576..591, 255 =
previsto). Responde o custo total ou -1. Mesmo resultado dos builtins de bloco; um quadro luma 1080p leva cerca
de 120 ms (conteudo de tela) a 230 ms (texturizado).
`buf_h264_mb_p (src, si, ss, ref, rec, cfg)` codifica um macrobloco inter 16x16 inteiro com um vetor de movimento:
a predicao em quarto de amostra a partir de ref (como `buf_h264_luma_mc`, nos bytes 640..895 de cfg), depois cada
bloco 4x4 e subtraido, transformado, quantizado com o arredondamento inter e reconstruido em rec (ref e rec: plano
luma no offset 0, linhas a rs bytes). cfg (pelo menos 896 bytes, int32): rs, qp, largura e altura da imagem, x e y
do macrobloco, mvx e mvy (quartos de amostra, com sinal); sai a contagem de niveis nao nulos por bloco (32..47),
os niveis em zigzag (64 + 32 x bloco) e o coded_block_pattern luma (int32 em 576). Responde o total de niveis nao
nulos (0: candidato a P_Skip) ou -1. Mesmo resultado de `buf_h264_luma_mc` com os builtins de bloco; cerca de 8 us
por macrobloco.
`buf_h264_mb_pc (src, si, ss, ref, rec, cfg)` codifica um plano de croma (8x8) de um macrobloco inter com o vetor
luma: predicao em oitavo de amostra (como `buf_h264_chroma_mc`, em cfg 256..319), os 4 blocos transformados, os
coeficientes DC pela Hadamard 2x2 e a quantizacao de DC de croma, os AC pela 4x4, e a reconstrucao em rec; qPc vem
de QPY + chroma_qp_index_offset (tabela 8-15). cfg (512 bytes): rs, QPY, offset, largura, altura do plano, x, y do
bloco, mvx, mvy; sai contagens AC (40..43), contagem DC (44), os 4 niveis DC (48..55), os niveis em zigzag por bloco
(64 + 32 x bloco, posicao DC 0: CAVLC a partir de + 2 com maxc 15) e a parte do cbp do plano (200: 0, 1 DC, 2 AC).
Cerca de 4 us por plano e macrobloco.
`buf_h264_me16 (src, si, ss, ref, cfg)` acha o vetor de um macrobloco 16x16: (0, 0) e o vetor previsto, um losango
pequeno sobre SAD + lambda x bits do vetor dentro do alcance, depois (nivel 1 / 2) os 8 vizinhos de meia e de quarto
de amostra pelo SATD da predicao interpolada. cfg (1088 bytes): rs, largura, altura, x, y do macrobloco, previsto
pmx, pmy (quartos de amostra), alcance, lambda, nivel; sai mvx, mvy (40, 44), o custo (48) e a predicao do vetor
(640..895). Cerca de 1 us por macrobloco em amostras inteiras com o vetor previsto certo, 2 us com quarto.
`buf_h264_mb_i16 (src, si, ss, rec, ri, cfg)` codifica um macrobloco Intra16x16 inteiro: o modo (vertical,
horizontal, DC, plano, conforme os vizinhos) de menor SATD; sem o flag de so decidir, os 16 blocos sao
transformados, os coeficientes DC passam pela Hadamard 4x4 e pela quantizacao de DC luma, os AC pela 4x4, e a
decodificacao de 8.5.10 vai para rec. cfg (896 bytes): rs, qp, flags (1 = so decidir: responde o custo e nao mexe
em rec, para comparar antes com `buf_h264_mb_i4`), vizinhos (1 esquerda, 2 topo, 8 topo-esquerda); sai o modo (16),
contagem DC (20), os 16 niveis DC em zigzag (24..55), contagens AC por bloco (64..79), niveis em zigzag por bloco
(96 + 32 x bloco, CAVLC a partir de + 2, maxc 15), cbp (608: 0 ou 15) e a predicao (640..895). Responde o SATD.
`buf_h264_mb_ic (srcu, srcv, recu, recv, cfg)` codifica a croma intra de um macrobloco: o intra_chroma_pred_mode
(0 DC com as regras por bloco de 8.3.4, 1 horizontal, 2 vertical, 3 plano) de menor SATD sobre Cb e Cr juntos,
depois os dois planos como `buf_h264_mb_pc` faz mas com o arredondamento intra (salvo so decidir). cfg (1344 bytes):
rs, ss, QPY, offset de croma, si, ri (os dois planos), vizinhos (1 esquerda, 2 topo, 8 topo-esquerda), flags (1 so
decidir); sai o modo (32) e o custo (36), as saidas de Cb em 512 + os offsets de `buf_h264_mb_pc` (predicao
768..831), as de Cr em 1024 + os mesmos (predicao 1280..1343). Responde o custo.
`buf_h264_cavlc_luma (lev, ctx, out, pos)` / `buf_h264_cavlc_chroma (lev, ctx, out, pos)` gravam o residuo de um
macrobloco inteiro com CAVLC, a partir dos niveis como os builtins de macrobloco deixam: o nC de cada bloco por
9.2.1 (dentro do macrobloco pelos blocos ja gravados, nas bordas pelo TotalCoeff dos macroblocos vizinhos em ctx,
255 = indisponivel), a ordem e o coded_block_pattern de 7.3.5.3. ctx luma (64 bytes): modo (0: 16 blocos de 16, 1:
Intra16x16 DC depois 15 AC por bloco), cbp (4), offset do bloco 0 (8), offset do DC (12), TotalCoeff da esquerda
(16..19) e do topo (20..23); sai o TotalCoeff de cada bloco (32..47). ctx croma: cbp (0..2), bases de saida de Cb e
Cr (4, 8), TotalCoeff da esquerda (16..19: Cb 2, Cr 2) e do topo (20..23); sai o TotalCoeff AC (32..39). Respondem
a nova posicao de bit ou -1.
A metade do decodificador. `buf_h264_ue (bits, pos)` le um codigo Exp-Golomb numa posicao de bit: novapos * 2^32 + valor
(de se(v), um valor impar v e (v + 1) / 2 e um par e -(v / 2)); posicoes abaixo de 2^30. `buf_h264_cavlc_read (bits, pos, nc,
maxc, lev, li)` le um bloco de residuo (maxc 16, 15 ou 4 niveis, int16 em ordem zigzag em lev + li; nc -1 para o DC de
croma, nc + 4096 para os niveis longos dos perfis High): novapos * 32 + TotalCoeff. `buf_h264_cavlc_luma_read (bits, ctx, lev,
pos)` / `buf_h264_cavlc_chroma_read (bits, ctx, lev, pos)` leem o residuo de um macrobloco inteiro, com ctx e niveis como
nos dois gravadores acima (modo ou cbp + 4096 para High; um bloco de TotalCoeff 0 deixa os seus niveis como estavam): a
nova posicao de bit. Uma entrada que nenhum codificador grava, ou que acaba antes, responde -1 e nada fora de lev muda.
Depois o residuo e somado no lugar, num plano que ja tem a predicao: `buf_h264_add_luma (lev, ctx, plane, di, stride)`
(QP'Y no byte 28 de ctx), `buf_h264_add_chroma (lev, ctx, u, v, di, stride)` (QP'c de Cb no byte 28, de Cr no 29),
`buf_h264_add4x4 (lev, li, qp, plane, di, stride)` para um bloco, e `buf_h264_rec_i4 (lev, ctx, plane, di, stride)`, que
prediz e reconstroi os 16 blocos de um macrobloco Intra4x4 (os modos nos bytes 48..63, na ordem dos blocos, os
vizinhos no byte 30: 1 esquerda, 2 topo, 4 topo-direita, 8 topo-esquerda). Respondem 0, ou -1 para o que nao pode estar certo: a fatia deve ser recusada, pois falta esse residuo na imagem.
`buf_h264_deblock_mb (y, u, v, cfg)` filtra (deblocking) um macrobloco inteiro no lugar (8.7, macroblocos de quadro
4:2:0), como um decodificador faz quando ele e tudo antes dele em ordem raster estao reconstruidos: bordas verticais
de luma da esquerda para a direita, horizontais de cima para baixo, depois Cb e Cr. bS por segmento de 4 amostras
(8.7.2.1): 4 numa borda de macrobloco com macrobloco intra de um dos lados, 3 dentro de um macrobloco intra, 2 quando
o bloco 4x4 de p0 ou de q0 tem coeficientes, 1 quando as imagens de referencia diferem ou um componente do vetor
difere em 4 quartos de amostra ou mais, senao 0; as bordas de croma usam o bS das bordas 0 e 2 de luma. alpha / beta
/ tC0 das tabelas 8-16 / 8-17 com indexA / indexB = qPav + FilterOffsetA / B (qPav: o QPY dentro, a media
arredondada dos dois macroblocos na borda esquerda / de cima; croma igual com o QPc da tabela 8-15). Bordas na borda
da imagem ficam de fora, bordas de fatia tambem com disable_deblocking_filter_idc 2, tudo com idc 1. y, u, v guardam
os tres planos. cfg (ao menos 400 bytes, int32 little endian): offset de luma da imagem (0), passo de luma (4),
offset de Cb (8), offset de Cr (12), passo de croma (16), mbx (20), mby (24), largura (28) e altura (32) em
macroblocos, idc (36), FilterOffsetA (40) e FilterOffsetB (44) (com sinal: slice_alpha_c0 / beta_offset_div2 x 2),
chroma_qp_index_offset (48, com sinal), flags (52: 1 o macrobloco da esquerda, 2 o de cima esta em outra fatia);
depois 112 bytes para este macrobloco (64), o da esquerda (176) e o de cima (288): intra (int32, nao zero = intra),
QPY (int32 em 4), flags de coeficientes (bytes 8..23), identidades das imagens de referencia (bytes 24..39, p. ex.
ref_idx numa fatia P), vetores (int16 mvx, mvy em 40 + 4 x bloco, quartos de amostra), tudo por bloco 4x4 na ordem
luma4x4BlkIdx (a ordem das contagens de `buf_h264_mb_p`). Responde 0, ou -1 com argumento errado. Toda borda
roda em SSE2 (16 linhas de uma vez, o filtro forte tambem); cerca de 1,7 us por macrobloco em conteudo 1080p, inter
ou intra (h264_dbkmb_ok.src o compara com o procedimento da norma escrito em Lume comum).

Formas empacotadas por tras de `use h264` (estavel; no maximo seis argumentos cada, entao o modulo empacota os
inteiros; um programa pode chama-las direto; cada uma responde -1 com argumento errado): `buf_h264_lmc6(ref, dst, a,
b, g, q)` / `buf_h264_cmc6(ref, dst, a, b, g, q)` sao a compensacao de movimento de luma (quarto de amostra) / croma
(oitavo de amostra) com a = ri x 65536 + rs, b = di x 65536 + ds, g = rw + rh x 2^16 + w x 2^32 + h x 2^40 e q = (qx +
2^29) + (qy + 2^29) x 2^30 (qx, qy: a posicao em quartos ou oitavos de amostra); 0 no sucesso.
`buf_h264_dbk5(buf, q0, a, b, cp)` filtra uma borda: a = across + 2^24 + (along + 2^24) x 2^25, b = lines + 256
(croma) + alpha x 65536 + beta x 2^24, cp os valores bS (4 bits por segmento, no bit 4k) e tC0 (8 bits por segmento,
no bit 16 + 8k); 0 no sucesso. `buf_h264_cavlc6(coef, ci, nc, maxc, out, pos)` codifica um bloco como a funcao CAVLC
do modulo e responde pos x 32 + total (a nova posicao em bits e o TotalCoeff), ou -1.

Escrita de bits (estavel; bit mais significativo primeiro): `buf_bits_write(b, pos, v, n)` grava os n bits baixos de
v (1..32) no bit pos e devolve pos + n, `buf_bits_read(b, pos, n)` os le, `buf_bits_ue(b, pos, v)` / `buf_bits_se(b,
pos, v)` gravam codigos Exp-Golomb e devolvem a nova pos; cada um devolve -1 com argumento errado.

## 5a. Ponto flutuante (estavel)

`f64` e um double IEEE 754: `f64(x)` cria um a partir de inteiro, decimal, outro f64 ou texto (`f64("1e-9")`,
`f64("inf")`, `f64("nan")`); `+ - * /` e `< > <= >=` funcionam sobre ele (um operando inteiro ou decimal e
convertido), `==` compara por valor. `print` / `str` dao o texto mais curto que volta ao mesmo double. Funcoes:
`f64_sqrt`, `f64_abs`, `f64_floor`, `f64_ceil`, `f64_round` (meio para longe de zero), `f64_int` (em direcao a zero,
para int), `f64_sin`, `f64_cos`, `f64_tan`, `f64_atan2(y, x)`, `f64_exp`, `f64_log`, `f64_log10`, `f64_pow(x, y)`,
`f64_is_nan`, `f64_str(x, casas)`, `f64_bits` / `f64_from_bits`. Um literal com ponto (`1.5`) e um decimal exato, nao
f64: escreva `f64(1.5)` ou `f64("1.5")`. **Comparar com NaN responde falso**: veja abaixo. Um parametro declarado `x: f64` converte o que recebe com `f64(x)` na entrada, entao um literal
decimal funciona ali: `fn hyp(a: f64, b: f64) -> f64 = sqrt(a * a + b * b)` e `hyp(3.0, 4.0)`. `use math` da `sqrt exp
log log10 pow sin cos tan atan2 floor ceil round abs_f fmin fmax tofloat is_nan is_inf`, `f32(x)` (precisao simples
mais proxima, empate para o par) e `buf_f32_get(b, off)` / `buf_f32_set(b, off, x)` (4 bytes, little endian). O
`lume check` avisa [W0004] onde um int encontra um f64 (convertido em execucao); o `lume prove` marca um contrato
com f64 como `runtime_checked` com o motivo (o provador de inteiros nao decide ponto flutuante).

```lume
fn hypot(a, b) = f64_sqrt(a * a + b * b)
print hypot(f64(3), f64(4))
print hypot(f64(3), f64(4)) == f64(5)
print f64(1) / f64(3)
print f64_str(f64("2.5"), 2)
print f64_is_nan(f64("nan"))
print f64_int(f64_floor(f64("-2.5")))
print f64_pow(f64(2), f64(10))
```
```output
5.0
true
0.3333333333333333
2.50
1
-3
1024.0
```

**Numeros de fora.** `f64(texto)` e `toint(texto)` param o programa quando o texto nao e numero. Para um texto que vem de um arquivo, de um
banco ou da rede use `parse_f64(texto) -> f64?` e `parse_int(texto) -> int?` de std/math: `Some(x)`, ou `None` quando nao e numero.
`NaN`, `Infinity`, `-Infinity`, `inf` sao lidos em maiusculas ou minusculas (o PostgreSQL escreve assim). Um numero feito de bits
(`f64_from_bits`, `buf_f32_get`) tambem pode ser NaN. Cada um de `< > <= >= ==` com um NaN responde falso e `!=` responde verdadeiro, como diz
a IEEE 754, e o programa continua (ele parava ate a 2026.51.33). Entao `if x > limite then alarme()` nao da alarme com um NaN: pergunte antes
com `is_nan(x)`. O check e o build avisam, [W0011], onde um numero feito de bits e comparado e ninguem perguntou. Ordenar uma lista que tem um
NaN nao tem uma ordem para manter.
```lume
use std/math

fn level(text: str) -> str = match parse_f64(text)
    Some(x) => if is_nan(x) then "no reading" else if x > f64(10) then "high" else "fine"
    None    => "not a number: " + text
print level("12.5")
print level("NaN")
print level("abc")
print greater(f64("nan"), f64(1))
```
```output
high
no reading
not a number: abc
false
```


## 5b. Vetores de bits, tempo constante e SIMD

Vetores de bits do tamanho de um byte (estavel; a aritmetica de bytes que o `lume certify` modela; qualquer
argumento int):

| Builtin | Resposta |
| --- | --- |
| `bv_u8(a)` | `a` mascarado para 8 bits (0..255; `bv_u8(-1)` e 255) |
| `bv_not_u8(a)` | o complemento dos 8 bits baixos (0..255) |
| `bv_add_u8(a, b)` / `bv_sub_u8(a, b)` / `bv_mul_u8(a, b)` | a soma / diferenca / produto modulo 256 (0..255) |
| `bv_and(a, b)` / `bv_or(a, b)` / `bv_xor(a, b)` | como `bit_and` / `bit_or` / `bit_xor` (64 bits, sem mascara) |
| `bv_shl(a, k)` / `bv_shr(a, k)` | como `bit_shl` / `bit_shr` (64 bits, a mesma verificacao 0..63 da contagem) |

Tempo constante (estavel): `ct_eq(a, b)` responde 1 quando a == b, senao 0, e `ct_select(m, a, b)` responde, bit a
bit, o bit de a onde m tem 1 e o bit de b onde m tem 0 (`ct_select(-1, a, b)` e a, `ct_select(0, a, b)` e b); os dois
sao calculados sem desvio sobre os argumentos. Dentro de um kernel de tempo constante (`@secret` e `@no_alloc`) eles,
os `bit_*` e `bv_and` / `bv_or` / `bv_xor` / `bv_shl` / `bv_shr` viram codigo em linha reta (contagens de
deslocamento precisam ser literais: 0..62 para `bit_shr`, 0..61 para `bit_shl`); qualquer outra coisa ali e [C0011].

Sondas SIMD (testado; instrucoes AVX2, entao num processador sem AVX2 o programa cai com instrucao ilegal):
`simd_add4_i64(a, b)` poe a e b nas quatro faixas de 64 bits de dois vetores, soma faixa a faixa e responde a soma
das quatro faixas, `4 * (a + b)`, dando a volta em 64 bits (`simd_add4_i64(9223372036854775807, 0)` e -4);
`simd_sub4_i64(a, b)` responde `4 * (a - b)` do mesmo jeito; `simd_xor4_i64(a, b)` responde `bit_xor(a, b)` (faixa 0).

```lume
print ct_eq(5, 5)
print ct_select(12, 10, 5)
print bv_add_u8(200, 100)
print bv_u8(0 - 1)
print simd_add4_i64(1, 2)
```
```output
1
9
44
255
12
```

## 6. Arquivos e sistema operacional (estavel)

| Builtin | Resposta |
| --- | --- |
| `fs_read_file(p)` | o conteudo, `""` quando nao da para ler |
| `fs_write_sync(p, s)` / `fs_append_sync(p, s)` | 1, ou 0 na falha |
| `fs_path_exists(p)` / `fs_remove(p)` / `fs_mkdir(p)` / `fs_copy(a, b)` | 1, ou 0 |
| `os_getenv(nome)` | o valor, `""` quando nao existe |
| `os_platform()` | `"linux"` ou `"windows"` |
| `os_arg_count()` / `os_arg_at(i)` | os argumentos do programa |
| `os_monotonic_ns()` | relogio monotonico em nanossegundos |
| `os_exit(codigo)` | encerra o programa |

```lume
print fs_write_sync("ref_probe.txt", "hi")
print fs_read_file("ref_probe.txt")
print fs_remove("ref_probe.txt")
print fs_path_exists("ref_probe.txt")
print fs_read_file("no_such_file.txt") == ""
print os_getenv("LUME_SURELY_UNSET_VAR") == ""
```
```output
1
hi
1
0
true
true
```

Diretorios, trechos, renomeacoes e modos (estavel salvo quando a linha diz outra coisa; um caminho e relativo ao
diretorio atual; no Windows `/` e `\` separam, e a resposta e a mesma do Linux salvo quando a linha diz):

| Builtin | Resposta | Plataformas |
| --- | --- | --- |
| `fs_current_dir()` | o diretorio atual absoluto, `""` quando nao da para ler | estavel; o Windows escreve como `/c/Users/...` (a letra do drive como primeiro componente, separador `/`) |
| `fs_chdir(p)` | 1, ou 0 (diretorio inexistente); os caminhos relativos seguintes e os programas iniciados depois usam o novo diretorio | estavel |
| `fs_read_dir(p)` | os nomes do diretorio, cada um seguido de `"\n"` (arquivos, subdiretorios e nomes ocultos; nunca `.` / `..`), `""` para diretorio vazio, caminho inexistente ou arquivo | estavel; ordem: no Linux a do proprio sistema de arquivos (sem ordenar), no Windows a do NTFS (ordenada) |
| `fs_rmdir(p)` | 1, ou 0 (inexistente, nao vazio, ou arquivo) | estavel |
| `fs_read_byte(p, off)` | o byte no deslocamento off (0..255), -1 quando off e negativo ou passa do fim, ou o arquivo nao pode ser lido (diretorio tambem) | estavel |
| `fs_read_range(p, off, n)` | ate n bytes a partir de off sem ler o arquivo inteiro; menos no fim do arquivo; `""` depois do fim, para n <= 0, off negativo ou arquivo ilegivel | estavel |
| `fs_files_equal(a, b)` | 1 quando os dois arquivos tem os mesmos bytes, 0 quando diferem (tamanho incluido), -1 quando um nao pode ser aberto ou lido (diretorio tambem) | estavel |
| `fs_truncate(p, tam)` | 1 depois de cortar o arquivo para tam bytes (um tamanho maior estende com bytes zero), 0 quando tam < 0 ou o arquivo nao existe (ele nao e criado) | estavel |
| `fs_rename(a, b)` | 1, ou 0 (a inexistente, ou entre volumes); um b existente e substituido | estavel |
| `fs_rename_noreplace(a, b)` | como `fs_rename`, mas 0 quando b ja existe (atomico; sistemas de arquivos Linux sem a opcao de nao substituir usam link + unlink, ou mkdir + rename para uma pasta, que recusam do mesmo jeito) | estavel |
| `fs_write_hex_file(p, hex)` | grava os bytes que o texto hex soletra (`0-9 a-f A-F`, quantidade par; `""` cria arquivo vazio), sincronizado no disco: 1, ou 0 para quantidade impar ou digito invalido (o arquivo entao nao e criado) ou gravacao que falha | estavel |
| `fs_mode(p)` | os bits de permissao (0..4095, ex. 420 = 0644, 493 = 0755), -1 quando o caminho nao pode ser lido | estavel; o Windows os deriva: 493 para diretorio, 420 para arquivo, 448 / 384 quando so o dono, SYSTEM e Administradores o alcancam, tambem quando isso vem da pasta em que esta, o atributo somente leitura tira os bits de escrita (arquivo nunca mostra bits de execucao) |
| `fs_chmod(p, modo)` | 1, ou 0 para modo fora de 0..4095 ou caminho inexistente | estavel; Windows: o bit de escrita do dono e o atributo somente leitura, um modo sem bits de grupo e outros deixa a DACL so do dono, um com eles restaura as entradas herdadas; bits de execucao nao tem significado |
| `fs_make_executable(p)` | `fs_chmod(p, 493)`: 1, ou 0 | estavel; no Windows a extensao decide o que executa, entao so tira a protecao de dono (`fs_mode` passa a responder 420) |

Arquivos so do dono (estavel; para segredos: no Linux modo 0600 / 0700 deste usuario, no Windows uma DACL protegida
que concede so ao usuario que executa):

| Builtin | Resposta |
| --- | --- |
| `fs_create_private(p, s)` | cria p com a string s, so do dono, sincronizado no disco: 1, ou 0 quando p ja existe ou nao pode ser gravado (um arquivo meio gravado e removido) |
| `fs_write_private(p, s)` | substitui p atomicamente por um arquivo so do dono com s (gravado em `p.~` + 16 digitos hex do id do processo ao lado, depois renomeado): 1, ou 0 |
| `fs_mkdir_private(p)` | um diretorio so do dono (0700); um diretorio existente passa a 0700: 1, ou 0 (arquivo, ou pai inexistente) |
| `fs_is_private(p)` | 1 quando este usuario e o dono de p e ninguem mais recebe nada, 0 quando nao, -1 quando p nao pode ser lido |

Chaveiro do sistema: `os_keychain_put(nome, segredo)` guarda segredo (ate 2560 bytes) em nome e responde 1, senao um
erro negativo; `os_keychain_get(nome)` responde `"+"` seguido do segredo (um segredo vazio e `"+"`), `""` so quando
a entrada nao existe, e `"-"` seguido do numero do erro em qualquer outra falha (um cofre bloqueado ou que recusa
nunca e lido como segredo ausente); `os_keychain_delete(nome)` responde 1 quando removeu, 0 quando a entrada nao
existia, senao um erro negativo; `os_keychain_available()` e 1 quando o cofre pode ser usado (0 numa sessao de logon
do Windows sem cofre, como a aberta por ssh: put responde -101312 nela). **windows**: o
Gerenciador de Credenciais (credencial generica que persiste para este usuario nesta maquina); uma falha Win32 e vira
-(100000 + e) (nome vazio da -100087) e um segredo acima de 2560 bytes -22. No Linux nao ha chaveiro do sistema:
`os_keychain_available()` e 0, put e delete respondem -38 e get `"-38"`; `use keychain` usa arquivos so do dono la.

Entrada padrao (estavel): `read()` e uma linha sem o `"\n"` (um `"\r"` antes dele fica), lida um byte por vez para
nao consumir nada depois da linha, `""` no fim da entrada (e tambem para uma linha vazia: teste o fim com
`io_read_byte()` ou `readall()`); `readall()` e todo o resto da entrada, `""` quando nao ha nada; `io_read_byte()` e o
proximo byte (0..255), -1 no fim da entrada. Os tres esperam enquanto a entrada e um terminal ou pipe ainda vazio.

```lume
print fs_write_hex_file("ref_a_hex.bin", "48690a")
print fs_read_range("ref_a_hex.bin", 0, 2)
print fs_read_byte("ref_a_hex.bin", 2)
print fs_truncate("ref_a_hex.bin", 1)
print fs_read_file("ref_a_hex.bin")
print fs_rename_noreplace("ref_a_hex.bin", "ref_a_hex2.bin")
print fs_files_equal("ref_a_hex2.bin", "ref_a_missing.bin")
print fs_remove("ref_a_hex2.bin")
```
```output
1
Hi
10
1
H
1
-1
1
```

```lume
print fs_mkdir("ref_a_dir")
print fs_write_sync("ref_a_dir/one.txt", "1")
print fs_read_dir("ref_a_dir")
print fs_rmdir("ref_a_dir")
print fs_remove("ref_a_dir/one.txt")
print fs_rmdir("ref_a_dir")
```
```output
1
1
one.txt

0
1
1
```

### Ambiente e informacoes do sistema (estavel)

| Builtin | Resposta | Plataformas |
| --- | --- | --- |
| `os_cpu_count()` | os processadores em que este processo pode rodar (a mascara de afinidade no Linux, NUMBER_OF_PROCESSORS no Windows), no minimo 1 | estavel |
| `os_fd_write(fd, s)` | escreve os bytes da string `s` no descritor de arquivo `fd` (2 e a saida de erro, 1 a saida padrao), depois de esvaziar o buffer de saida para manter a ordem; devolve a contagem de bytes. Uma escrita curta continua, `EINTR` repete, qualquer outra falha encerra o programa com saida 3 | estavel |
| `os_env_has(nome)` | 1 quando a variavel existe (tambem com valor `""`), senao 0; 0 para `""` | estavel; no Windows os nomes se comparam sem diferenca de caixa ASCII |
| `os_setenv(nome, valor)` | 1; 0 quando nome e `""` ou contem `=` (ou a memoria nao pode ser mapeada). A nova tabela passa a ser o ambiente deste processo (`os_getenv`, `os_env_has`) e todo filho iniciado depois a herda | estavel; veja a nota sobre caixa abaixo |
| `os_unsetenv(nome)` | 1, tambem quando a variavel nao existia; 0 quando nome e `""` ou contem `=` | estavel |
| `os_unix_time()` | segundos desde 1970-01-01 UTC (relogio de tempo real), 0 quando o relogio nao pode ser lido | estavel |
| `time_unix_ms()`, `time_unix_us()`, `time_unix_ns()` (`use std/time`) | a hora do dia desde 1970-01-01 UTC em milissegundos, microssegundos e nanossegundos, no Linux, no Windows (passos de 100 ns) e no macOS; acompanha as correcoes do relogio. `time_iso_ms()` e ela como `2026-12-23T01:10:57.123Z`, `time_iso_of_ms(ms)` escreve um momento dado. `time_ms()` e outro relogio: o que nunca volta, contado de um momento que o sistema escolhe, para medir quanto algo demorou | estavel |
| `os_local_offset()` | o deslocamento UTC atual da maquina em minutos (local = UTC + offset; ex. `-180` para UTC-03). Windows `GetTimeZoneInformation`; Linux o offset atual de `/etc/localtime` (TZif) | estavel |
| `os_uname_field(i)` | 0 sistema (`"Linux"`, `"Windows_NT"`), 1 nome da maquina, 2 release (a release do kernel; no Windows no estilo `"10.0.26200"`), 3 versao (o texto de build do kernel no Linux, `""` no Windows), 4 arquitetura (`"x86_64"`); `""` para i fora de 0..4 | estavel |
| `os_getpid()` | o id deste processo | estavel |
| `os_self_maxrss_kb()` | o pico de memoria residente deste processo ate agora, em KiB (getrusage no Linux, o pico do working set no Windows) | estavel |
| `os_dns_servers()` | uma linha `nameserver ENDERECO` por servidor DNS de cada adaptador de rede ativo (servidores IPv6 mantem o `%escopo`; um servidor listado por dois adaptadores aparece duas vezes); `""` quando nao ha nenhum | windows; no Linux responde sempre `""` (leia `/etc/resolv.conf`, como faz `use dns`) |

No Linux os nomes se comparam exatamente. No Windows `os_getenv` / `os_env_has` acham um nome em qualquer caixa
ASCII (`Path` e `PATH`), mas `os_setenv` e `os_unsetenv` so substituem ou removem a entrada escrita na mesma caixa:
depois de `os_setenv("LUME_X", "a")`, `os_setenv("lume_x", "b")` acrescenta uma segunda entrada e
`os_getenv("LUME_X")` continua respondendo `"a"`; use uma grafia so. Todos estes sao para programas hospedados; uma
imagem de kernel `@freestanding` nao tem nenhum deles.

### Processos (estavel)

O **status** de um filho e o status bruto de wait: codigo de saida x 256 numa saida normal (`os_exit(7)` da 1792), o
numero do sinal para um filho encerrado por sinal (9 depois de `os_kill(pid, 9)`, 15 depois de `os_kill(pid, 15)`),
ou -errno quando nao ha o que esperar (-10, ECHILD). Um filho que nao consegue iniciar (programa inexistente, arquivo
de saida que nao pode ser criado) sai com 127: status 32512. Os lancadores recebem `path` (um caminho, ou
um nome achado pelo PATH: veja abaixo) e `args`, uma lista de strings que viram argv 1, 2,
... (argv 0 e o path; no maximo 39 argumentos, os excedentes e tudo depois de um elemento que nao e string sao
descartados; uma string vazia vira um argumento vazio). O filho herda o ambiente como `os_setenv` o deixou, e o stdin
salvo indicacao contraria.

Como se nomeia um programa, para toda funcao daqui, `os_run_capture_limit` e `os_spawn_pipes` de std/process, `sprc_*` e
`hio_*` de std/hostio, em todos os sistemas:

- um nome com barra e um caminho (`build/tool`, `/usr/bin/env`; no Windows tambem `C:\x\tool.exe`, `C:/x/tool` e
  `/c/x/tool`, a forma que `os_arg_at(0)` e `fs_current_dir()` respondem);
- um nome puro (`git`) e procurado nas pastas do PATH na ordem delas, e na pasta atual so quando nenhuma o tem; uma
  entrada vazia do PATH e pulada;
- no Windows a terminacao pode faltar: em cada pasta `.exe`, `.com`, `.bat` e `.cmd` sao tentados nesta ordem (os tipos
  que o sistema inicia sozinho; um `.ps1` ou `.js` e argumento do programa dele). `npm` e `npm.cmd`;
- um `.bat` ou `.cmd` e lido pelo cmd.exe. Um argumento que o cmd.exe executaria ou mudaria (uma aspa, uma quebra de
  linha, `%NOME%`, ou um de `& | < > ^` numa palavra sem espacos) e recusado: status 32512 (127), e a saida de erro diz
  por que;
- nada com esse nome: status 32512 (127).

`hio_which(nome)` diz o caminho, `hio_native(caminho)` a forma que uma chamada do Windows aceita, `hio_cmdline(linha)` a
linha para o CreateProcessW; std/pty e std/evloop a usam, entao `pty_run("npm test", 80, 25)` funciona tambem.

| Builtin | Resposta | Plataformas |
| --- | --- | --- |
| `os_fork()` | 0 no filho, o id do filho no pai, -errno na falha. O filho e uma copia do processo (Windows: a camada copia o espaco de enderecos, o filho continua no mesmo ponto); buffers `buf_shared` continuam compartilhados. Pede `unsafe`: `(unsafe os_fork())`. O filho comeca sem as limpezas (`defer`, `Drop`) e sem os try que esperavam no pai, entao uma falha no filho termina o filho (status 3) e nao roda nada que o pai escreveu; termine o filho com `os_exit(..)`, nunca voltando | estavel |
| `os_exec(path, args)` | substitui o processo pelo programa e nao retorna; na falha responde -errno (-2: arquivo inexistente) e o processo continua | estavel |
| `os_run(path, args)` | executa o programa com o stdin, stdout e stderr deste processo, espera, responde o status dele (-errno quando nenhum filho pode ser criado) | estavel |
| `os_run_capture(path, args, out, err)` | como `os_run`, com o stdout gravado no arquivo out e o stderr no arquivo err (cada um criado ou truncado, modo 0644; o mesmo caminho para os dois da um arquivo com as duas saidas) | estavel |
| `os_run_capture_timeout(path, args, out, err, ms)` | como `os_run_capture`, mas depois de ms milissegundos o filho e todo o seu grupo de processos (ele ganha um proprio; no Windows um job) sao mortos: status 9 e `os_last_timed_out()` 1 | estavel |
| `os_run_input_capture_timeout(path, args, inp, out, err, ms)` | como `os_run_capture_timeout`, com o stdin lido do arquivo inp (inp inexistente: status 32512) | estavel |
| `os_spawn_capture(path, args, out, err)` | inicia o programa como `os_run_capture` e responde o id dele na hora, sem esperar (-errno na falha); recolha-o com `os_waitpid_status` | estavel |
| `os_waitpid(pid)` | espera aquele filho, responde pid (o status nao e guardado), ou -errno (-10 quando nao e filho ou ja foi recolhido) | estavel |
| `os_waitpid_status(pid)` | espera aquele filho, responde o status dele, ou -errno | estavel |
| `os_kill(pid, sig)` | envia o sinal: 0, ou -errno (-3, ESRCH: processo inexistente). O sinal 0 so verifica se o processo existe | estavel; no Windows qualquer sig diferente de 0 encerra o processo na hora (o pai dele le como aquele sinal); -1 (EPERM) quando ele e de outro usuario |
| `os_stop_catch()` | daqui em diante SIGTERM e SIGINT (Ctrl-C) nao terminam este programa; responde 1. No Windows: Ctrl-C, Ctrl-Break, o fim da janela, da sessao e do sistema (o Windows da alguns segundos). Um sinal ja ignorado (nohup) continua ignorado | testado |
| `os_stack_limit(bytes)` | daqui em diante as chamadas dentro de chamadas deste processo podem ocupar essa memoria (todo programa pode ocupar 4 GiB); alem dela o programa termina com `stack overflow`; 1 quando foi definido. Windows: 0, use `stack_limit` de `std/sysinfo`, que vale em todo sistema | testado |
| `os_stop_asked()` | 0, ou o sinal que pediu a este programa para parar (2 ou 15) depois de `os_stop_catch()`: termine quando o trabalho acabar | testado |
| `os_sleep_ms(ms)` | dorme ms milissegundos, responde 1 (`0` volta na hora) | estavel; um ms negativo dorme praticamente para sempre no Linux e volta na hora no Windows |
| `os_last_timed_out()` | 1 quando o ultimo `os_run_capture_timeout` / `os_run_input_capture_timeout` matou o filho, 0 quando ele terminou a tempo; os outros lancadores nao o alteram | estavel; leia logo depois da chamada (veja a nota abaixo) |
| `os_last_child_maxrss_kb()` | o pico de memoria residente, em KiB, do ultimo filho esperado por `os_run*`, `os_waitpid_status` (0 antes de qualquer um) | estavel; o Linux informa 0 para um filho pequeno (um programa Lume mediu 0, um filho Python de 50 MB 58468); o Windows informa o pico do working set do filho |

Pipes e memoria compartilhada (estavel): `os_pipe_new()` cria um pipe e responde `rfd * 10000 + wfd` (ponta de
leitura `p / 10000`, de escrita `p % 10000`; as duas pontas sao herdadas pelos filhos de `os_fork` e, no Windows,
pelos programas que eles executam). `os_pipe_write_int(fd, n)` escreve n como 8 bytes e responde 1 (tambem quando a
escrita falha). `os_pipe_read_int(fd)` le 8 bytes (uma leitura, bloqueando ate chegar dado) e responde o inteiro; no
fim do arquivo ou num erro responde o que estava no espaco de 8 bytes do runtime, entao envie antes uma contagem ou um
sentinela. `os_shm_map(n)` mapeia n bytes de memoria de leitura/escrita compartilhada com todo filho que `os_fork`
iniciar depois e responde o endereco (-22 para n = 0, -errno na falha); o endereco e para codigo `--raw` e chamadas de
sistema, `buf_shared(n)` e a mesma memoria como buffer. Nao existe em imagens de kernel `@freestanding`.

io_uring (testado): `os_io_uring_setup(entradas, flags)` responde um descritor de anel ou -errno (-22 para 0
entradas; -38 ou -1 onde o kernel desativa o io_uring); `os_io_uring_enter(fd, submeter, esperar)` submete ate
submeter entradas e, com esperar > 0, espera esse numero de conclusoes; responde quantas submeteu ou -errno (-9: nao e
um anel); `os_io_uring_register(fd, opcode, nargs)` passa um argumento nulo e responde o que o kernel responde (-14
para o opcode 0). Nenhum builtin mapeia os aneis, entao um programa Lume pode criar, entrar e fechar um anel
(`net_close(fd)`) mas nao preencher as filas: servem para sondar o kernel. Linux: as chamadas de sistema reais;
Windows: uma emulacao que valida o setup (1..32768 entradas) e responde como o Linux 6.18, em que enter nao submete
nada e, se pedido para esperar, bloqueia para sempre; macOS: -38 nas tres (o XNU nao tem io_uring, a resposta de um kernel que o desliga).

O runtime guarda o ultimo status de wait, `os_last_timed_out()` e os inteiros do pipe na area de rascunho de 32 bytes
que `print` usa para escrever numeros: imprimir um inteiro de 9 ou mais digitos, ou chamar `os_pipe_new()`, entre um
lancamento com timeout e `os_last_timed_out()` muda o que ele responde. De nome a resposta com `let` logo depois da
chamada.

```lume
print os_setenv("LUME_REF_VAR", "on")
print os_getenv("LUME_REF_VAR")
print os_env_has("LUME_REF_VAR")
print os_unsetenv("LUME_REF_VAR")
print os_env_has("LUME_REF_VAR")
let pid = (unsafe os_fork())
let w = if pid == 0 then os_exit(7) else 0
print os_waitpid_status(pid)
print os_run("/no/such/tool", Nil)
```
```output
1
on
1
1
0
1792
32512
```

```lume
let p = os_pipe_new()
let pid = (unsafe os_fork())
let w = if pid == 0 then os_exit(os_pipe_write_int(p % 10000, 42)) else 0
print os_pipe_read_int(p / 10000)
print os_waitpid_status(pid)
```
```output
42
256
```

Rede (estavel): `net_udp_bind_addr(ip, porta)` (socket, -1 na falha), `net_udp_send_to(fd, ip, porta, dados)` (um socket em `::` tambem envia para um endereco IPv4, em todo sistema)
(bytes enviados), `net_udp_recv_from(fd, max)` (o datagrama, `""` sem nada), `net_last_peer_ip()`,
`net_last_peer_port()`, `net_tcp_connect_addr(ip, porta)` (socket, -1 quando recusado), `net_close(fd)` (1 quando fechou o descritor, 0 quando fd nao e nenhum: um numero negativo, ou um ja fechado);
`use netctl` acrescenta timeouts e E/S nao bloqueante com epoll.

Sockets locais e epoll (estavel; programas hospedados no Linux e no Windows, onde a camada Win64 da aos sockets
Winsock os mesmos numeros e respostas; efeito `net`, epoll `io`). As formas que recebem so a porta usam 127.0.0.1;
a porta e usada modulo 65536, sem verificacao. Uma falha responde um numero negativo: -1 onde indicado, senao o erro
do sistema negado (`-9` descritor fechado, `-17` fd ja observado).

| Builtin | Resposta |
| --- | --- |
| `net_tcp_listen(porta)` | socket TCP escutando em 127.0.0.1:porta (reuso de endereco ligado, fila de 8), ou -1 (porta ocupada) |
| `net_tcp_listen_addr(ip, porta)` | o mesmo no endereco IPv4 (`"0.0.0.0"`, `"127.0.0.1"`) ou IPv6 (`"::1"`) ip, fila de 128; -1 com endereco malformado, porta fora de 0..65535 ou bind que falha (o socket e fechado) |
| `net_tcp_connect(porta)` | socket TCP conectado a 127.0.0.1:porta, ou -1 quando recusado |
| `net_tcp_accept(fd)` | o socket da proxima conexao no fd que escuta (espera uma), ou erro negativo (Linux `-9` com fd fechado, Windows `-88`) |
| `net_send_str(fd, s)` | escreve os bytes de s; responde quantos escreveu, ou erro negativo (`-9` fechado) |
| `net_recv_str(fd, max)` | uma leitura de no maximo 4095 bytes (max nao e usado: toda chamada le ate 4095); `""` no fim do fluxo ou num erro |
| `net_shutdown_write(fd)` | encerra o sentido de envio (o outro lado le fim de fluxo); responde sempre 1 |
| `net_udp_bind(porta)` | socket UDP ligado a 127.0.0.1:porta, ou -1; um segundo bind numa porta em uso funciona no Linux (reuso de endereco) e responde -1 no Windows |
| `net_udp_sendto(porta, s)` | envia s como um datagrama para 127.0.0.1:porta a partir de um socket novo, que depois fecha; responde os bytes enviados (mesmo sem receptor) |
| `epoll_create_fd()` | um descritor epoll novo (feche com `net_close`), ou erro negativo |
| `epoll_add_in(ep, fd, dado)` | observa a entrada de fd, por nivel; dado (qualquer int) e o que `epoll_wait_one` responde para ele; 0, ou erro negativo (`-17` ja observado, `-9` fd invalido) |
| `epoll_wait_one(ep, ms)` | espera ate ms milissegundos (-1 = sem limite, 0 = so consulta) e responde o dado de um fd pronto, 0 no timeout ou num erro (por isso use dado diferente de 0); fim de fluxo conta como pronto |

```lume
let l = net_tcp_listen(47540)
let c = net_tcp_connect(47540)
let a = net_tcp_accept(l)
print net_send_str(c, "ping")
let ep = epoll_create_fd()
print epoll_add_in(ep, a, 7)
print epoll_wait_one(ep, 1000)
print net_recv_str(a, 4096)
print net_shutdown_write(c)
print net_recv_str(a, 4096) == ""
print net_close(a) + net_close(c) + net_close(l) + net_close(ep)
print net_tcp_connect(47541)
```
```output
4
0
7
ping
1
true
4
-1
```

Primitivas de criptografia (estavel; as rotinas de volume de `lcrypto_tls`, ligadas ao programa so quando ele cita
uma delas; chaves, nonces e pontos sao strings de bytes, little endian como nas RFCs). Uma chave de tamanho errado,
uma saida que nao e buffer (`buf_new`) ou um intervalo fora dos dados para o programa com saida 3 e uma linha
`lume: crypto: ...`; X25519 e Ed25519 falham fechados.

| Builtin | Resposta |
| --- | --- |
| `crypto_x25519(k, u)` | X25519 da RFC 7748 (k ajustado, u a coordenada u de 32 bytes; tempo constante): 32 bytes; k ou u sem 32 bytes da 32 bytes zero. Chave publica: u = `chr(9)` + 31 bytes zero |
| `crypto_shake(taxa, dominio, dados, n)` | a esponja do Keccak (FIPS 202): n bytes para o texto dados. SHA3-256 e `crypto_shake(136, 6, dados, 32)`, SHAKE256 e `crypto_shake(136, 31, dados, n)`; std/hash os tem pelo nome |
| `crypto_mlkem(op, k, x)` | ML-KEM (FIPS 203), k 2, 3 ou 4: op 0 faz um par de d e z, op 1 encapsula, op 2 desencapsula; "" quando um tamanho ou uma chave e recusado. Use std/pq |
| `crypto_mldsa(op, p, x)` | ML-DSA (FIPS 204), p 44, 65 ou 87: op 0 faz um par de uma semente, op 1 assina os 64 bytes mu, op 2 confere ("1" ou ""). Use std/pq |
| `crypto_sha2(bits, dados)` | SHA-256, SHA-384 ou SHA-512 (FIPS 180-4) de um texto, pelo numero de bits: os bytes do resumo. std/hash os tem pelo nome |
| `crypto_slhdsa(op, p, x)` | SLH-DSA (FIPS 205), p 0 a 11 (SHA2-128s 128f 192s 192f 256s 256f, depois SHAKE): op 0 faz um par, op 1 assina, op 2 confere ("1" ou ""). Use std/pq |
| `crypto_ed25519_base(s)` | o ponto Ed25519 empacotado [s]B da RFC 8032 para o escalar s de 32 bytes little endian (tempo constante): 32 bytes; outro tamanho da 32 bytes zero |
| `crypto_ed25519_vpt(pk, k, s)` | o ponto empacotado [s]B + [k](-A), A o ponto empacotado em pk (tempo variavel: as entradas sao publicas); uma assinatura (R, S) e valida quando ele e igual a R. `""` quando pk nao e ponto ou um argumento nao tem 32 bytes |
| `crypto_bcrypt_eks(estado, chave, sal, rodadas)` | o preparo de chave do bcrypt (EksBlowfish) no buffer estado, que ela responde: 1042 palavras de 32 bits em lugares de 8 bytes (as 18 de P, depois as quatro caixas de 256), preenchidas por quem chama, e dois lugares de trabalho depois delas (8352 bytes); chave e sal sao buffers de 18 lugares com as palavras em roda; rodadas e quantas vezes o par de preparos simples roda depois do primeiro (2^custo). Um buffer curto demais para o programa. Quem usa e o `password_verify` de `std/password` |
| `crypto_chacha20_xor(saida, dados, chave, nonce, contador)` | ChaCha20 da RFC 8439 (chave de 32 bytes, nonce de 12, contador de bloco de 32 bits): escreve dados XOR o fluxo de chave nos bytes 0..count(dados)-1 do buffer saida (os seguintes ficam como estavam) e responde saida; para quando saida e menor que dados; dados e um texto ou um buffer de bytes, e pode ser o proprio saida |
| `crypto_aes_ctr(chave, bloco, dados)` | AES da FIPS 197 em modo contador (chave de 16 ou 32 bytes): dados XOR o fluxo de chave de bloco, bloco + 1, .., os ultimos 4 bytes do bloco sao o contador; com 16 bytes zero como dados, um bloco cifrado; "" para um tamanho errado (tempo constante) |
| `crypto_ghash(h, dados)` | os 16 bytes do GHASH (SP 800-38D) sobre dados, completados com zeros; h tem 16 bytes (tempo constante). O AES-GCM: `lcs_aes128_gcm_seal` / `_open` e `lcs_aes256_gcm_seal` / `_open` de `lcrypto_tls` |
| `crypto_modexp(b, e, m)` | `b^e mod m`, numeros em bytes com o mais significativo primeiro, a resposta do tamanho de m; "" quando m e par ou menor que 3 ou e e vazio (tempo constante: os tamanhos aparecem, os valores nao) |
| `crypto_mont_mul(saida, a, b, m, minv)` | o produto de Montgomery: `a * b / 2^(30 k) mod m` no buffer saida, que ele devolve; os numeros sao k limbos de 30 bits, 8 bytes cada, saida tem 2 limbos a mais, minv e -1 / m mod 2^30 (tempo constante). `bn_modexp` de `bignum` usa este |
| `crypto_p256_mul(k, q)` | k * Q na curva P-256 (tempo constante): o numero k de 32 bytes, o mais significativo primeiro, e um ponto de 64 bytes, x e y, ou "" para o ponto base; 64 bytes. `""` quando um tamanho esta errado ou q nao e ponto da curva; 64 bytes zero para o ponto no infinito |
| `crypto_p256_sign(d, k, e)` | ECDSA (FIPS 186-5): r e s em 64 bytes para o hash e, a chave d e o numero k, usado uma vez e secreto, ambos de 1 a n - 1 (tempo constante). `lcs_p256_sign` de `lcrypto_tls` confere a chave e escolhe k pela RFC 6979 |
| `crypto_p256_verify(q, e, rs)` | 1 quando os 64 bytes rs sao uma assinatura do hash e pela chave q (o seu ponto), senao 0 |
| `crypto_poly1305(chave, msg)` | a etiqueta Poly1305 de 16 bytes da RFC 8439 para a chave de uso unico de 32 bytes; msg e um texto ou um buffer de bytes |
| `crypto_sha256_blocks(estado, dados, de, ate)` | roda a compressao SHA-256 (FIPS 180-4) sobre os bytes de..ate-1 de dados, um numero inteiro de blocos de 64 bytes (de = ate nao faz nada), no buffer estado (pelo menos 32 bytes: as oito palavras H0..H7, cada uma um int de 32 bits little endian) no lugar, e responde estado; o preenchimento e o resumo final big endian ficam com quem chama (`lcrypto_tls` faz os dois); dados e um texto ou um buffer de bytes |
| `crypto_argon2id(senha, sal, m_kib, t, tam_tag)` | o hash de senha Argon2id resistente a memoria (RFC 9106, paralelismo 1, versao 0x13, sem segredo nem dados associados): deriva uma etiqueta de tam_tag bytes (4..1024) a partir das strings senha e sal usando m_kib KiB de memoria (>= 8) e t passagens (>= 1), e a responde como string; identico ao KDF ARGON2ID do OpenSSL |

```lume
fn hd(n) = slice("0123456789abcdef", n, n + 1)
fn hex(s, i) = if i >= count(s) then "" else hd(ord_at(s, i) / 16) + hd(ord_at(s, i) % 16) + hex(s, i + 1)
fn zeros(n) = if n == 0 then "" else chr(0) + zeros(n - 1)
let nine = chr(9) + zeros(31)
print hex(crypto_x25519(nine, nine), 0)
print hex(crypto_ed25519_base(chr(1) + zeros(31)), 0)
print count(crypto_poly1305(zeros(32), "msg"))
let out = crypto_chacha20_xor(buf_new(3), "abc", zeros(32), zeros(12), 0)
print hex(buf_to_str(out, 0, 3), 0)
```
```output
422c8e7a6227d7bca1350b3e2bb7279f7897b87bb6854b783c60e80311ae3079
5866666666666666666666666666666666666666666666666666666666666666
16
17da83
```
Formas de loopback e chamadas de sistema (as mesmas respostas no Linux e no Windows): `net_tcp_listen(porta)`,
`net_tcp_connect(porta)`, `net_udp_bind(porta)` (127.0.0.1; um socket, ou -1 quando a porta esta fora de 0..65535 ou
um passo falha, e entao o socket e fechado; uma porta UDP ja ligada e recusada), `net_udp_sendto(porta, dados)`
(bytes enviados, -1 com porta ou socket ruim), `net_recv_str(fd, max)` (no maximo `max` bytes, limitado a 1..65536;
`""` num erro ou no fim), `net_send_str(fd, dados)`, `net_tcp_accept(fd)` (um socket, ou menos o errno do Linux: -9
para descritor nao aberto, -88 para um que nao e socket), `net_shutdown_write(fd)` (1, ou -1). `epoll_create_fd()`,
`epoll_add_in(ep, fd, dado)` (0 ou menos o errno), `epoll_wait_one(ep, ms)` (o `dado` de um descritor pronto, -1
quando o timeout expira, -2 num erro; use dados nao negativos). `os_pipe_new()` (`rfd * 10000 + wfd`, ou -1 quando
pipe falha ou um descritor e 10000 ou mais), `os_pipe_write_int(wfd, n)` (1, ou -1 quando os 8 bytes nao sao
escritos), `os_pipe_read_int(rfd)` (o inteiro, ou -1 no fim dos dados ou num erro: envie -1 so como marca de parada).
`os_sleep_ms(ms)` (1; `ms` negativo ou zero volta na hora). `os_setenv(nome, valor)` / `os_unsetenv(nome)` acham a
entrada antiga como `os_getenv`: exatamente, e no Windows sem distinguir maiusculas ASCII. `printval(v)` imprime `v`
e uma quebra de linha e responde `v`. `utf8_chr(n)` com n <= 0, um surrogate ou n > 0x10FFFF e uma parada de
execucao (stderr, saida 3, capturavel). `mem_crc64(endereco, tamanho)` e o hash FNV-1a de 64 bits (base
14695981039346656037, primo 1099511628211, com wrap) como inteiro de 64 bits com sinal (um hash de 2^63 ou mais fica
negativo). `krn_slot_write(i, v)` / `krn_slot_read(i)`: tabela propria de 1024 posicoes (`i` modulo 1024; 0 numa
posicao nunca escrita). `simd_add4_i64(a, b)` / `simd_sub4_i64(a, b)`: quatro lanes iguais de 64 bits de `a + b` /
`a - b` somadas, isto e `4 * (a op b)` modulo 2^64 com sinal (SSE2, toda CPU x86-64); `simd_xor4_i64(a, b)` e uma
lane, `a xor b`. Builtins que exigem ring 0 (I/O de porta, MSRs, cli / sti / hlt, CR3,
invlpg, a IDT, interrupcoes, boot de AP, troca de tarefa, `vga_*`) sao recusados num programa hospedado com
[K0007].

## 7. Modulos da biblioteca padrao

| Modulo | O que oferece | Estado |
| --- | --- | --- |
| `h264` | `buf_h264_luma_mc(ref, ri, rs, rw, rh, x, y, mx, my, w, h, dst, di, ds)` (luma em 1/4 de amostra, 6 taps, 8.4.2.2.1), `buf_h264_chroma_mc(...)` (mesmos argumentos, croma bilinear em 1/8, 8.4.2.2.2), `buf_h264_deblock_edge(buf, q0, across, along, lines, bs, alpha, beta, tc0, chroma)` (8.7.2.3 / 8.7.2.4; bs e tc0 sao listas, um valor por 4 linhas de luma / 2 de croma); 0, ou -1 com argumento errado; coordenadas presas a figura | estavel |
| `hash` | `crc32`, `adler32`, `md5`, `sha1`, `sha224`, `sha256`, `sha384`, `sha512` (strings; `*_buf` para buffers), `hash_hex` / `hash_raw(nome, s)`, `hmac_md5` / `hmac_sha1` / `hmac_sha256` / `hmac_sha384` / `hmac_sha512(chave, msg)` e `hmac_hex` / `hmac_raw(nome, chave, msg)` (RFC 2104), `pbkdf2_sha256` / `pbkdf2_hex` (RFC 8018), `crc32c`, `fnv1a32`, `fnv1a64` (16 digitos hex), `hex32`; conferidos com os vetores da FIPS 180-4 e das RFC 4231 / 2202 / 2104 / 7914 / 6070. Resumos, HMAC e PBKDF2 levam o mesmo tempo para toda chave e todo texto de um comprimento: um parametro `secret_key` entra neles sob [C0009]; as somas de verificacao nao sao para segredos | estavel |
| `encoding` | `hex_encode` / `hex_decode`, `base64_encode` / `base64_decode` (RFC 4648 secao 4, preenchimento e bits finais estritos), `base64url_encode` / `base64url_decode` (secao 5, preenchimento opcional), `base64_decode_mime` (ignora espacos e quebras), `base32_encode` / `base32_encode_nopad` / `base32_decode` (secao 6; o decodificador aceita maiusculas e minusculas, preenchimento opcional); os decodificadores respondem `{ok, bytes}` | testado |
| `json` | o tipo `JsonValue` da nome a um valor; `json_parse(texto)` -> `{ok, value, err, pos, line, col}` (RFC 8259 estrita: gramatica dos numeros, todos os escapes, pares substitutos `\u`, substituto isolado e UTF-8 malformado recusados, profundidade 512), valores `{k, s, items, fields}` (numeros guardam o texto exato), `json_get` / `json_has` / `json_at` / `json_len` / `json_keys` / `json_pointer` (RFC 6901), `json_str` / `json_int` / `json_f64` / `json_bool` / `json_is_null`, construtores `jv_*`, `json_set` / `json_remove` / `json_push`, `json_write` / `json_write_ascii` / `json_pretty` / `json_quote` | testado |
| `csv` | `csv_parse(texto)` (RFC 4180: aspas, separadores e quebras de linha dentro de campos), `csv_format(linhas)`, `csv_parse_sep` / `csv_format_sep`, `csv_parse_checked` / `csv_parse_checked_sep` (estrita: `{ok, rows, err, line}` com aspas sem fechar ou texto depois da aspa de fechamento), `csv_field`, `csv_index` / `csv_get(cabecalho, linha, nome)` | estavel |
| `utf8` | `utf8_len`, `utf8_decode` / `utf8_encode` / `utf8_encode_cp`, `utf8_char`, `utf8_cp`, `utf8_slice`, `utf8_offset`, `utf8_next` / `utf8_fold` (percorre por ponto de codigo sem lista), `utf8_valid` / `utf8_check` (posicao do primeiro byte malformado) / `utf8_sanitize` (U+FFFD), `utf8_to_utf16` / `utf8_from_utf16`, `utf8_upper` / `utf8_lower` (ASCII, Latin-1, Latin Extended-A, grego, cirilico), `utf8_reverse` (strings sao bytes; estas contam caracteres) | estavel |
| `date`, `data` | os literais de tempo, e tabelas com `query` (secao 2a) | testado |
| `datetime` | `dt_from_unix`, `dt_to_unix`, `dt_iso`, `dt_parse_iso`, `dt_parse` (ISO 8601 / RFC 3339 nas formas estendida e basica, nanossegundos, o deslocamento escrito), `dt_format(t, desl, padrao)` (subconjunto do strftime), `dt_weekday`, `dt_yday`, `dt_iso_week`, `dt_add_days` / `dt_add_months`, `dt_offset(fuso, t)` / `dt_local` / `dt_iso_local` (deslocamentos fixos, horario de verao EUA / UE / Sydney) | estavel |
| `tz` | `tz_zone(spec)`: deslocamento fixo, regra TZ POSIX (`EST5EDT,M3.2.0,M11.1.0`, datas Jn / n / Mm.w.d) ou nome IANA lido do tzdata; `tz_load(nome)` (arquivos TZif, RFC 8536 versoes 1-4, a regra do rodape; `$TZDIR`, `/usr/share/zoneinfo`, ...), `tz_from_tzif(bytes, nome)`, `tz_offset`, `tz_abbr`, `tz_is_dst`, `tz_local`, `tz_iso`, `tz_from_local` (lacunas e sobreposicoes resolvidas) | testado; o Windows nao tem tzdata: la o `tz_load` precisa de `TZDIR` (deslocamentos fixos e regras POSIX funcionam em todo lugar) |
| `regex` | `re_match`, `re_search`, `re_find`, `re_find_all`, `re_find_all_groups`, `re_groups`, `re_named`, `re_group_names`, `re_replace` (`$1`), `re_split`, `re_check(p)` ("" ou a mensagem de um padrao que nao e um), `re_search_max(p, s, passos)` e suas irmas (`limit` verdadeiro: a busca foi deixada depois desses passos): classes (faixas entre comprimentos UTF-8 diferentes), `\d \w \s`, `\xHH`, ancoras, `\b \B`, grupos, grupos nomeados `(?<n>...)`, retrorreferencias `\1`..`\9`, lookahead `(?=...)` `(?!...)`, alternancia, quantificadores gulosos e preguicosos, `(?i)` (ASCII); sem lookbehind. Um lugar onde a busca falhou nao e tentado de novo, entao a busca nao dobra a cada letra (`(a+)+$` em 20000 letras: menos de um segundo); um padrao com retrorreferencia e casado do modo simples, e as irmas `_max` sao o seu limite | estavel `re_check` recusa uma repeticao cujo minimo esta acima do maximo (`a` com 2,1 entre chaves). |
| `deflate` | `inflate_buf` (recusa o que o zlib recusa), `deflate_level(b, off, n, level)` (o algoritmo e os parametros do zlib nos niveis 1-9: cadeias de hash, busca preguicosa a partir do nivel 4, um bloco a cada 16383 simbolos escrito no menor entre armazenado / Huffman fixo / Huffman dinamico; 0 = armazenado), `deflate_buf` (nivel 6), `zlib_decompress` / `zlib_compress` / `zlib_compress_level`, `gunzip` / `gzip` / `gzip_level`, `gunzip_str` / `gzip_str` (Adler-32 / CRC-32 conferidos); com limite para o tamanho descomprimido, `inflate_buf_max(b, off, n, max_out)`, `zlib_decompress_max(b, n, max_out)`, `gunzip_max(b, n, max_out)`, `gunzip_str_try(s, max_out)` -> `{ok, text, err}`: ok 0 e err "output larger than the limit" assim que a saida passaria de `max_out`, e nunca se aloca mais que `max_out` + 259 bytes para ela (use estas em dados que voce nao escreveu; `gunzip_str` e `gunzip_str_max` respondem o proprio texto e param o programa com dados ruins ou grandes demais); tamanhos a 0,1 % do zlib no mesmo nivel | estavel |
| `deflate` (conforme os dados chegam) | `inflate_stream(tipo)` (gzip, zlib ou so os blocos), `inflate_stream_step(z, dados, max_out)` -> `{z, out, k, err}` com k need, more, end ou error: um passo escreve no maximo `max_out` bytes e nao espera o fim de um bloco; `inflate_stream_done(z)` | testado |
| `depperm` | as permissoes de dependencias: o que o `[permissions]` do lume.toml do projeto concede a cada pacote em `lume_modules` e o que cada pacote usa ([E0220], [W0020]); o driver consulta em todo build, check e test, e `lume audit unsafe` lista | testado |
| `userpkg` | faz e confere a instalacao de quem escreve programas (`lume package user`, `lume self update --from <pacote>`), assinada ou nao (`delivery`): MANIFEST.sha256 e VERSION.sha256 sobre cada arquivo | testado |
| `uiaccent`, `uiemoji`, `dbus`, `uidraw_ime`, `uidraw_a11y` | partes da biblioteca de interface: a cor de destaque do sistema, emoji em cores de uma fonte do sistema, o protocolo D-Bus em Lume, entrada pelo IBus no X11, a arvore AT-SPI para leitores de tela | testado: as partes de Linux rodaram sob Xvfb e contra pares de teste apenas |
| `zstd` | `zstd_decompress(b, n)` -> `{ok, buf, n, err}` (RFC 8878: todo quadro, blocos crus / RLE / comprimidos, Huffman e FSE, offsets repetidos, quadros pulaveis e concatenados, tamanho do conteudo e checksum XXH64 conferidos; dicionarios recusados), `zstd_compress_level(b, n, level)` / `zstd_compress` (nivel 3: um quadro com o tamanho do conteudo e o checksum, blocos crus / RLE / comprimidos de ate 128 KiB; o `zstd -d` le), `zstd_decompress_str` / `zstd_compress_str`, `xxh64_buf` / `xxh64` -> `{hi, lo}`, `xxh64_hex` | estavel |
| `http` | `http_get`, `http_post`, `http_request(metodo, url, cabecalhos, corpo, ms)`, `http_header`: chunked, gzip, redirecionamentos, prazos; `https://` pelo `tls`. `http_request_policy(metodo, url, cabecalhos, corpo, http_policy(ms, max_bytes, transporte))` (uma politica com o campo `tls12: true` aceita tambem um servidor so com TLS 1.2): resposta maior que max_bytes e recusada na rede e depois do gzip; transporte `"https"` (todo salto, inclusive redirecionamentos), `"https+loopback"` ou `"any"`. Metodo, endereco ou cabecalho com fim de linha e recusado antes de enviar | estavel A politica `"https+public"` (`http_request_policy`, ou `transport` das opcoes) e `https` e, alem disso, so conecta a enderecos publicos: o nome e perguntado uma vez, todo endereco dele precisa ser publico (nada de loopback, privado, link-local, compartilhado, multicast ou faixa reservada, IPv4 ou IPv6, um IPv4 dentro de um IPv6 tambem), e o socket vai ao endereco que foi conferido, entao um nome que muda de resposta nao leva para dentro; um redirecionamento e conferido do mesmo jeito. Uma URL pode ter um endereco IPv6 entre colchetes, com ou sem porta. |
| `http` (resposta aos pedacos) | `http_open(metodo, url, cabecalhos, corpo, ms)` responde quando chegam os cabecalhos: `{ok, status, headers, why, err}`. `http_read(s, ms)` da o proximo pedaco: `{k, data, why, err}` com k `"data"`, `"none"` (nada chegou nesse tempo; ms 0 nao espera), `"end"` ou `"error"`. `http_close(s)` a qualquer momento. Com e sem TLS. Um fluxo usa HTTP/2 quando o servidor escolhe (ALPN; um fluxo por conexao, sem h2c, sem trailers) e abre corpos gzip e deflate conforme chegam (br e zstd sao recusados). `http_open_with(metodo, url, cabecalhos, corpo, o)` recebe as opcoes: comece de `http_options()`, cujos campos `protocols` (`"h2,http/1.1"`; `"http/1.1"` para o comportamento antigo) e `encoding` (`"gzip, deflate"`; `"identity"` para nenhum) sao novos. `http_protocol(s)` diz `"h2"` ou `"http/1.1"`. Em HTTP/2 os nomes dos cabecalhos vem em minusculas e nao ha frase de status. Um leitor lento segura o servidor: a memoria nao cresce. O inicio de uma resposta tem no maximo 262144 bytes, no maximo 5 redirecionamentos sao seguidos, o corpo nao tem limite. Numa tarefa da linguagem (`s.spawn`) `http_read`, `sse_next` e `net_wait` deixam as outras tarefas seguirem. Nao foi executado no macOS | testado |
| `sse` | um fluxo de eventos lido conforme chega (Server-Sent Events): `sse_open(metodo, url, cabecalhos, corpo, sse_options())`, `sse_next(s, ms)` -> `{k, event, data, id, err, why}` com k `"event"`, `"none"`, `"end"` ou `"error"` (ms 0: sem esperar, -1: o tempo que for), `sse_close(s)`. `again` em `sse_options()`: quantas vezes seguidas a conexao e refeita, com o cabecalho Last-Event-ID (deixe em 0 para um pedido que custa ou muda alguma coisa). Bytes de qualquer origem: `sse_new(max)` / `sse_in(p, bytes)`; JSON em linhas: `lines_new(max)` / `lines_in(q, bytes)`, `json_lines_in(q, bytes)`. Um evento, e uma linha, tem no maximo max bytes (1048576 em `sse_options()` e para max 0): um maior e k `"error"` com why `"limit"`. Testado contra servidores locais, sem provedor real; nao foi executado no macOS | testado |
| `evloop` | um laco so para um programa que faz muitas coisas ao mesmo tempo, numa espera so: `loop_new()`, depois as fontes, cada uma com `f(estado, evento) -> estado` e cada uma respondendo o seu numero: `loop_sse`, `loop_http`, `loop_child` / `loop_child_with`, `loop_pty`, `loop_every(l, ms, f)`, `loop_after`, `loop_lane`, `loop_window`, `loop_door`, `loop_listen`, `loop_conn`, `loop_fd`, `loop_aside`, `loop_post`. `loop_write(l, id, texto)`, `loop_shut`, `loop_cancel`, `loop_stop`, `loop_run(l, estado)` (responde o ultimo estado), `loop_close(l)`. Um evento e `{id, k, data, code, event, last, why, err, headers}`. Quando f falha o estado fica como estava, essa fonte e cancelada e as outras continuam (`loop_errors(l)`). Para um laco seu: `loop_turn(l, st, ms)`, `loop_due(l)`, `loop_handles(l)`. Trabalho pesado vai para `std/lane`, nunca em f. `loop_new()` inicia um ou dois processos auxiliares. Um fluxo pode ficar 262144 bytes a frente do programa, depois espera; uma volta da no maximo 16384 bytes de cada fonte. Nao foi executado no macOS | testado |
| `uikit` | telas nativas de desktop escritas em Lume: um estado, uma funcao que responde o proximo estado e uma funcao que o mostra como arvore; `uikit_run(titulo, w, h, init, update, view)` abre a janela (com `use std/uidraw`), e so o que mudou e refeito e desenhado de novo. Temas: `uiparts`, `uitext`, `uilist`, `uicode`, `uimd`, `uidiff`, `uiterm`, `uicanvas`, `uichart`, `uiboard`. Testes sem janela: `ui_test`, `ui_click_at`, `ui_keys`, `ui_said`; `ui_press`, `ui_keys` e `ui_type` tambem dirigem um app aberto com `ui_open` em uma janela real. `uimd` le links por referencia e notas de rodape; `uidiff` da a menor diferenca ate 4000 mudancas, as teclas n e p andam entre as mudancas; `uiterm` escreve na area de transferencia com OSC 52 (le so depois de `ui_term_clip_read`), refaz as linhas na nova largura e segue o tamanho da sua caixa (`ui_term_follow`); o texto marcado pode atravessar as linhas de uma lista longa; o tema padrao usa a cor de destaque do sistema (`ui_theme_accent`, `ui_system_accent` de std/uiaccent); `ui_source` sem handles e consultado a cada 16 ms, `ui_source_every` define o tempo | estavel: Windows e Linux (X11), os mesmos testes passam no macOS; um metodo de entrada real e um leitor de tela nao foram experimentados |
| `uicanvas` | um quadro de nos e ligacoes para a `uikit`: `ui_canvas(attrs, nos, ligacoes, opts)` com `ui_cnode(id, x, y, w, h, titulo)` e `ui_cedge(de, para, rotulo)`; selecao, arrasto, zoom, um mapa pequeno, as teclas | estavel |
| `uidraw` | as janelas de `uikit`: Direct2D, WARP ou GDI no Windows; X11 escrito em Lume no Linux (no Wayland via XWayland) e AppKit no macOS, os dois pintados por `uiraster`. No Linux e no macOS um desenho de tudo pinta so onde a lista difere da ultima. Emoji em cores de uma fonte do sistema (std/uiemoji: COLR versao 0, CBDT, sbix). No X11 as teclas vao primeiro ao IBus (`LUME_IME=off` desliga; std/uidraw_ime) e `a11y` publica a arvore via AT-SPI (std/uidraw_a11y sobre std/dbus); `drag_start` responde 0 no X11 e no macOS, `a11y` e `ime_at` respondem 0 no macOS; `theme()` responde accent 0 no Linux e no macOS | testado: nao executado num Mac; nenhum ibus-daemon, Fcitx ou Orca real foi usado |
| `sync` | travas, e memoria que os processos de um programa alteram juntos: `mutex(v)`, `rwlock(v)`, `atomic(n)`; `shared_words(n)` (numeros inteiros, cada operacao uma instrucao travada) e `shared_box(bytes, v)` (qualquer valor que um `par for` pode enviar, sob uma trava), feitos antes de os processos comecarem. Uma guarda (`m.lock()`, `l.read()`, `l.write()`) e um recurso: `using g = m.lock()` ou `drop(g)`, senao [O0004] | testado |
| `yaml` | `yaml_parse(texto)` -> `{ok, value, err}`, sendo value um valor de `json`: mapas e sequencias em bloco, fluxo `[a, b]` / `{a: b}`, escalares simples e entre aspas, escalares de bloco; ancoras, aliases, tags, chaves complexas e segundo documento sao recusados com o numero da linha | estavel |
| `failure` | uma falha pega sem terminar o programa: `failure_take(fn() => trabalho)` responde `{ok, value, err}` (err: a mensagem com que o trabalho parou), `failure_message(trabalho)`; o que o trabalho tinha aberto e fechado como em qualquer falha | tested |
| `mcp` | as ferramentas de um programa servidas pelo Model Context Protocol (JSON-RPC 2.0: `initialize`, `ping`, `tools/list`, `tools/call`, notificacoes): `mcp_tool(nome, descricao, esquema, run)`, `mcp_server(nome, versao, ferramentas)`, `mcp_serve_stdio(servidor)` (uma mensagem por linha na entrada e na saida padrao), `mcp_handle(servidor, texto)` (uma mensagem para a sua resposta), `mcp_http(servidor, corpo)` (`{status, content_type, body}` para uma rota do `httpd`); uma ferramenta que falha responde `isError` e o servidor continua | tested |
| `dbf` | Tabelas dBase, Clipper, Harbour e FoxPro (.dbf) com seus arquivos memo (.dbt do dBase III e IV, .fpt), lidas e gravadas em Lume, sem biblioteca de fora: `dbf_open(caminho)` -> um valor tabela `{ok, err, rows, fields, ...}` (cada campo `name, kind, size, dec`), `dbf_get(t, i, nome)` (C sem o preenchimento, N / F os digitos, L `"T"` / `"F"` / `""`, D `"AAAAMMDD"`, M o texto do memo, I um inteiro, Y quatro decimais), `dbf_get_int`, `dbf_row(t, i)`, `dbf_names(t)`, `dbf_has_field`, `dbf_deleted(t, i)`, `dbf_find(t, nome, valor, inicio)`; as mudancas devolvem um novo valor tabela: `dbf_new([dbf_col("NOME", "C", 20, 0), ...])` (tipos C N F L D M), `dbf_append(t, [valores como texto])`, `dbf_put(t, i, nome, texto)`, `dbf_delete`, `dbf_recall`, `dbf_pack`, `dbf_set_codepage(t, 850)`; `dbf_save(t, caminho)` -> `{ok, err}` grava a tabela e o memo com outro nome e renomeia por cima (um memo que ja esta ao lado da tabela mantem o nome; um novo e `.dbt` / `.fpt` em minusculas, o nome que o Harbour abre no Linux). Nada e arredondado ou cortado: texto maior que o campo, numero mais largo que o campo ou com mais decimais, data impossivel e arquivo danificado sao recusados com o motivo. Texto dos programas DOS e Windows: `dbf_to_utf8(texto, 437|850|1252)`, `dbf_from_utf8(texto, cp)` -> `{ok, err, text}`, `dbf_codepage(t)` | estavel |
| `bits` | as operacoes de palavra que os builtins `bit_` nao tem (`bit_shr` e aritmetico): `bits_shr_u(x, n)` desloca a direita abrindo zeros (n 0..63), `bits_rotl(x, n)` / `bits_rotr(x, n)` giram a palavra de 64 bits (qualquer n), `bits_shr_u32`, `bits_rotl32`, `bits_rotr32` trabalham nos 32 bits baixos; nada aloca |
| `confine` | um programa de fora com permissoes minimas, Linux, macOS e Windows: o programa numa caixa pode manter ali arquivos privados seus (std/persist, `fs_write_private`) e abri-los de novo; `confine_limits(limite_ms)`, `confine_run(prog, args, entrada, limites)`, `confine_run_in(caixa, ...)` com `confine_box()` / `confine_box_close(caixa)`, `confine_supported()` No Windows uma pasta de `write` (e de `read`) ganha uma linha so para o conteiner da caixa, retirada na proxima execucao da caixa que nao a cita, ou quando a caixa fecha; nada fica na pasta. O que `limites` da vale para uma execucao, em todo sistema (no Windows um programa iniciado com `confine_start` conserva o que a caixa tem ate `confine_stop`). |
| `appshare` | Windows: `app_share(pasta)` deixa todo conteiner de aplicativo ler e rodar o que esta numa pasta (a linha que `icacls PASTA /grant *S-1-15-2-1:(OI)(CI)RX` escreve), `app_shared(pasta)` diz se ela tem; o que um programa rodado pelo `confine` precisa de uma pasta de usuario. Linux e macOS: nada a fazer |
| `cmem` | a memoria que o C entrega a um callback Lume, Linux, Windows e macOS: `cmem_read(end, n)`, `cmem_write(end, buf)`, `cmem_u8` / `cmem_u32` / `cmem_i32` / `cmem_u64(end)`, `cmem_put_u8` / `cmem_put_u32` / `cmem_put_u64(end, v)`, `cmem_str(end, max)`, `cmem_put_str(end, s)`; endereco ilegivel responde 0 ou vazio |
| `acme` | Certificados da Let's Encrypt ou de outra autoridade ACME (RFC 8555, 9773), pedidos e renovados pelo proprio programa: `httpd_run({httpd_options("0.0.0.0", 443) with acme: [acme(nomes, email, pasta)]}, app)`; `acme_with({acme_options(nomes, email, pasta) with ..})` (url, kind `tls-alpn-01` `http-01` `dns-01`, dns, eab_kid, eab_key), `acme_http(a, token)`, `acme_renew(a)`, `acme_staging()`; docs/51-http-server.md | testado |
| `tlsd` | O lado servidor do TLS 1.3 como maquina de estados sem socket: `tlsd_key(cert, chave)`, `tlsd_new(chaves, protocolos)`, `tlsd_in(t, bytes)` -> `{t, out, data}`, `tlsd_out(t, dados)`, `tlsd_end(t)`; chaves EC P-256, RSA (assinaturas RSA-PSS, em tempo constante) ou ML-DSA 44 / 65 / 87; `tlsd_clients(t, raizes, exigido)` pede o certificado do cliente (`t.peer`), `tlsd_crls(t, listas)` o procura em listas de revogados, `tlsd_staple(k, der)` entrega com o certificado a resposta da autoridade (OCSP). O `httpd` usa; use-o para um protocolo seu | testado |
| `crl` | Listas de certificados revogados (CRL, RFC 5280): `crl_read(textos)` -> `{ok, err, lists}`, `crl_verify(cadeia, ancoras, host, agora, uso, listas)` -> "" ou o motivo, `crl_serial(der)`, `crl_count(l)`. A assinatura e as datas da lista sao conferidas; sem lista em dia da autoridade dele, o certificado e recusado. Nao ha: listas delta nem listas de uma parte dos certificados | testado |
| `ocsp` | A resposta de uma autoridade sobre um certificado (OCSP, RFC 6960), como um servidor TLS a traz: `ocsp_look(der, c, i, agora)` -> "" ou o motivo, `ocsp_until(der, c)`, `ocsp_must(c)`. Nao pergunta a uma autoridade pela rede | testado |
| `tls` | `tls_request(host, porta, dados, ms)`: cliente TLS 1.3 (TLS 1.2 so quando se pede, abaixo) (X25519MLKEM768, X25519 ou P-256, AES-128-GCM / ChaCha20-Poly1305; certificados assinados com ECDSA, RSA ou ML-DSA); o certificado do servidor e conferido contra as raizes do sistema (`SSL_CERT_FILE`, o pacote do Linux, os repositorios do Windows pelo `lchameleon`) e o nome do host. Uma conversa (SMTP, IMAP, qualquer protocolo em que os dois lados falam em turnos): `tls_open(host, porta, ms)` -> `{ok, err, conn}` (as mesmas checagens, nenhum dado enviado), `tls_send(conn, dados)` -> `{ok, err}`, `tls_recv(conn, n, ms)` -> `{ok, err, data, closed, timed_out}` (ate n bytes, esperando no maximo ms; `timed_out` 1 quando nada chegou, `closed` 1 quando o servidor encerrou), `tls_close(conn)` (close_notify, depois o socket); `tls_upgrade(fd, host, ms)` -> `{ok, err, conn}` faz o handshake sobre uma conexao TCP ja aberta (STARTTLS) e fica com a conexao. Servidor que pede certificado de cliente recebe um vazio, ou o de `tls_identity(cert, chave)` (textos PEM, EC P-256 ou RSA) dado a `tls_open_id(host, porta, ms, alpn, raizes, id)` / `tls_upgrade_id(fd, host, ms, alpn, raizes, id)` (raizes "": as do sistema); KeyUpdate e seguido. `tls_open_alpn(host, porta, ms, alpn)` / `tls_upgrade_alpn(fd, host, ms, alpn)` pedem um protocolo de aplicacao pelo nome ALPN (`"h2"` e HTTP/2) e falham se o servidor nao o nomear. Host escrito como endereco (`127.0.0.1`, `::1`) e conferido so contra os nomes iPAddress do certificado e nao leva nome de servidor no hello. `tls_open_with(host, porta, ms, opt)` / `tls_upgrade_with(fd, host, ms, opt)` recebem `{tls_options() with ..}`: `alpn`, `roots`, `id`, `crls: [texto de um arquivo PEM, ..]` (listas de certificados revogados: cada certificado abaixo da raiz passa a precisar de uma em dia, `crl`), `staple: "take"` ou `"demand"` (a resposta da autoridade que o servidor traz, `ocsp`) e `tls12: true` (aceita servidor que so tem TLS 1.2: ECDHE com AES-GCM ou ChaCha20-Poly1305 e extended_master_secret, nada mais antigo; desligado por padrao). `tls_peer(conn)` e o certificado do servidor (DER), `tls_peer_chain(conn)` tudo o que ele mandou, `tls_version(conn)` `"TLSv1.3"` ou `"TLSv1.2"` | estavel |
| `lane` | Trabalho em outros processadores: `lane_open({lane_options(tamanho) with out: n, workers: w}, fn(job, a, b) => int)`, `lane_slot(l)`, `lane_in(l, s)`, `lane_send(l, own s, job)`, `lane_next(l, ms)`, `lane_out(l, s)`, `lane_free(l, own s)`, `lane_busy`, `lane_close`; `lane_none(l)` e o lugar que nao guarda nada; um lugar (`LaneSlot`) e um recurso; `lane_all([fn() => texto])`; docs/57-work-on-several-processors.md | testado |
| `grpc` | gRPC, HTTP/2 e Protocol Buffers em Lume, sem biblioteca externa (`use std/grpc`). Cliente gRPC: `grpc_open(url, ms)` -> `{ok, err, conn}` (`https://host:porta` e TLS 1.3 com ALPN h2 e as raizes do sistema, `http://host:porta` e HTTP/2 sem TLS), `grpc_call(conn, caminho, mensagem, metadados, ms)` -> `{ok, err, conn, status, message, data, messages, headers, trailers}` (caminho `/pacote.Servico/Metodo`; metadados uma lista de `{k, v}`; `status` e o grpc-status, 0 = OK; `data` a primeira mensagem da resposta, `messages` todas: chamadas unarias e com fluxo do servidor), `grpc_call_many(conn, caminho, mensagens, metadados, ms)` (fluxo do cliente), `grpc_call_gzip` / `grpc_call_many_gzip` (o mesmo com cada mensagem do pedido comprimida, `grpc-encoding: gzip`), `grpc_close(conn)`. Toda chamada aceita respostas comprimidas (`gzip`, `deflate`) e as abre; uma mensagem nunca abre para mais de `grpc_max_message()` bytes (64 MiB), e mensagem que nao abre e status 13 daquela chamada. Use o `conn` de cada resposta na chamada seguinte. Cliente HTTP/2 (RFC 9113, HPACK com Huffman, CONTINUATION, controle de fluxo nos dois sentidos, uma requisicao por vez em cada conexao): `http2_open(url, ms)`, `http2_request(conn, metodo, caminho, cabecalhos, corpo, ms)` -> `{ok, err, conn, status, headers, data, trailers}`, `http2_header(resp, nome)`, `http2_close(conn)`. Formato de fio do Protocol Buffers: `pb_int`, `pb_bool`, `pb_sint` (zigzag), `pb_str`, `pb_bytes`, `pb_msg(campo, bytes)`, `pb_fixed32`, `pb_fixed64`, `pb_double` dao os bytes de um campo (uma mensagem e a concatenacao deles); `pb_decode(bytes)` -> `{ok, fields}` com `pb_get_int(fields, n, padrao)`, `pb_get_bytes(fields, n)`, `pb_get_all(fields, n)` (repetido), `pb_unzigzag(n)`. Os dois lados falam quando querem: `grpc_stream(conn, caminho, metadados, ms)` -> `st` (ms 0: sem limite), `grpc_stream_send(st, mensagem)` -> `{ok, err, st}`, `grpc_stream_recv(st, ms)` -> `{got, data, st}` (got 1 uma mensagem, 0 nenhuma em ms, -1 acabaram), `grpc_stream_shut(st)`, `grpc_stream_end(st)` (como `grpc_call`; devolve o `conn`), `grpc_stream_cancel(st)`, `grpc_stream_gzip`; use o `st` de cada resposta no passo seguinte. O servidor e `grpcd` | estavel |
| `grpcd` | Servidor gRPC sobre o `httpd` (`use std/grpcd`): `grpcd_routes(servicos)` da rotas para `httpd_app`; `grpcd_service(nome, metodos)`, `grpcd_unary(nome, f)`, `grpcd_server_stream(nome, f, next)`, `grpcd_stream(nome, {grpcd_handler() with msg: ..})` (start, msg, done, tick, drop), `grpcd_health(f)`; respostas `grpcd_ok`, `grpcd_fail(status, texto)`, `grpcd_say(st, mensagens)`, `grpcd_go(st)`, `grpcd_end(mensagens)`, `grpcd_in(resposta, ms)`, `grpcd_head`, `grpcd_trail`; docs/51-http-server.md | testado |
| `tlspki`, `bignum` | RSA (PKCS #1 v1.5, PSS), ECDSA P-256 / P-384, ML-DSA em certificados (RFC 9881), SHA-384 / SHA-512, parse X.509 e validacao de cadeia, PEM; inteiros de qualquer tamanho com `bn_modexp` de Montgomery | estavel |
| `testing` | `skip_test(motivo)` como resposta de um teste que nao pode rodar aqui (sem servidor, outro sistema): sai como `skip` com o motivo, e nao como `ok`; `skip_without(nome)` da o valor de uma variavel de ambiente, ou "" e o teste e pulado. `lume test --changed` pergunta de novo | estavel |
| `seq` | `seq_map`, `seq_filter`, `seq_fold`, `seq_loop(a, b, acc, f)` (laco sobre a..b-1 sem lista), `seq_while`, `seq_nth`, `seq_range`, `seq_concat` | estavel |
| `arena` | `heap_stats()`, `gc_collect()`, `gc_count()`, `gc_library()`, `arena_new / alloc / reset / destroy`. Uma arena e um recurso do tipo `Arena`: `using a = arena_new(n)`, `arena_destroy(own a)` ou `drop(a)`; `arena_handle(a)` da o numero, `(unsafe arena_adopt(h))` e `(unsafe arena_release(own a))` servem para um handle que pertence ao C. `gc_pause_limit(ms)` (0: coleta inteira; responde o limite anterior) faz o coletor trabalhar em pedacos de cerca desse tempo, como `LUME_GC_PAUSE_MS`; `gc_pause_longest()` e `gc_pause_total()` respondem nanossegundos, `gc_pause_count()` as pausas desde que o limite foi definido | estavel |
| `arena` (referencias) | `arena_take(a, n)` da uma referencia a n bytes zerados; `arena_u8(r, i)` .. `arena_i64`, `arena_put_u8(r, i, v)` .., `arena_put_buf`, `arena_get_buf`, `arena_put_text`, `arena_text`, `arena_fill`, `arena_sub(r, i, n)`: todo uso e verificado (status 12 depois de `arena_reset` ou `arena_destroy`, ou alem de uma ponta; o compilador recusa com [O0020] os usos depois do fim que o texto mostra); `arena_alive(r)` responde 1 ou 0. A chave de uma referencia e um selo que so a arena faz: um registro escrito a mao para com status 12. `arena_alloc` responde um endereco cru e e chamada dentro de `unsafe`. `arena_mark_secret(a)`, `heap_copies(b)`, `stack_copies(b)`. Uma arena congelada conta em `LUME_HEAP_CAP`, e `arena_freeze` responde 0 quando nao cabe | testado |
| `netctl`, `dns` | TCP com timeout, sockets nao bloqueantes, epoll, DNS; `net_peer_addr(fd)` (quem esta do outro lado), `net_files(n)` (lugar para n descritores: o macOS da 256 a um programa) | estavel |
| `rawnet` | Quadros Ethernet crus (camada 2) em uma interface escolhida, para GOOSE, Sampled Values, PTP: `rawnet_open(iface, ethertype, dst)` com filtro no kernel, `rawnet_read(h, ms)` com o instante de chegada (o relogio da placa no Linux quando ela tem um), `rawnet_send`, grupos multicast, uma etiqueta 802.1Q ou duas. Linux: exige CAP_NET_RAW. Windows: exige o driver Npcap ja instalado (a Lume nunca o instala; esse caminho ainda nao foi executado); a lista de interfaces nao exige nada. macOS: /dev/bpf, escrito e ainda nao executado | testado |
| `httpd` | Servidor de producao (HTTP/1.1, HTTP/2, TLS 1.3 com `tls: [httpd_cert(cadeia, chave)]` ou `httpd_cert_stapled(cadeia, chave, ocsp)`, `clients_crl` para os certificados revogados de clientes, HTTP/3 com `http3: 1`; `next: arquivo`: outro programa toma o lugar dele sem pausa): `httpd_run(options, app)`, `httpd_options(ip, port)`, `httpd_app(routes, uses)`, `httpd_route(method, pattern, f)`, `httpd_json_in(shape, f)`, `httpd_upload(method, pattern, max, f)`, `httpd_form_upload`, `httpd_stream`, `httpd_talk`, `httpd_param`, `httpd_int`, `httpd_query`, `httpd_form`, `httpd_header`, `httpd_peer`, `httpd_text`, `httpd_html`, `httpd_json`, `httpd_answer`, `httpd_redirect`, `httpd_with`, `httpd_health`, `httpd_ready`, `httpd_metrics`, `httpd_obs`; rotas WebSocket na mesma porta, sem e com TLS (RFC 6455; por HTTP/2 e HTTP/3 o endereco responde que precisa de HTTP/1.1): `httpd_websocket(pattern, h)` com `h` = `httpd_ws()` e seus membros `open`, `msg`, `tick`, `cast`, `close`, `max`, `idle`, `ping`, `queue`, `origins`; respostas `httpd_ws_says(estado, mensagens)`, `httpd_ws_text(s)`, `httpd_ws_binary(s)`, `httpd_ws_end(resposta, codigo, motivo)`, `httpd_ws_in(resposta, ms)`, `httpd_ws_join(resposta, canal)`, `httpd_ws_leave`, `httpd_ws_refuse(resposta_http)`, `httpd_ws_proto(resposta, nome)`; para as conexoes de todos os processos: `httpd_ws_hub(bytes)` na opcao `hub`, `httpd_ws_cast(hub, canal, mensagem)`, `httpd_ws_hearers(hub)`, `httpd_ws_lost(hub)`; opcao `backlog` (4096); docs/51-http-server.md | testado A descricao de um servico a partir das rotas (OpenAPI 3.0): `httpd_openapi(app, titulo, versao)` da o texto JSON; `httpd_json_route(metodo, padrao, forma, fn(q, v) => resposta)` e uma rota cujo corpo e o objeto JSON de `forma`, guardado como corpo do pedido na descricao; `httpd_described(rota, resumo, devolve)` acrescenta a linha que diz o que a rota faz e o que a resposta 200 devolve: as palavras de um objeto, uma forma com nome (`Gap`), uma lista (`[Gap]`, `[int]`) ou um tipo de conteudo (`text/csv`). `httpd_gives(rota, 201, "Made")` e outro status, `httpd_named(rota, "gap_add")` o nome da operacao, `httpd_hidden(rota)` deixa uma pagina de fora, `httpd_open(rota)` nao pede chave. `httpd_form_route(metodo, padrao, forma, fn(q, v) => resposta)` e uma rota cujo corpo e um formulario, conferido, com os membros em `v`; `httpd_json_route_of(formas, ..)` confere tambem as formas com nome dentro de um corpo JSON. `httpd_describe(app, {httpd_about(titulo, versao) with url: .., forms: [httpd_shape("Gap", "number:int title:str")], sign: "bearer"})` da a descricao com as formas com nome e como se assina. Tipos para escrever: `HttpdRequest`, `HttpdAnswer`, `HttpdFile`. |
| `serial` | portas seriais (RS-232, RS-485, adaptadores USB) com uma interface so: `serial_open(nome, linha)` responde uma porta `{ok, err, name, line, took}` (nome `COM3`, `/dev/ttyUSB0`, `/dev/cu.NOME`; a linha vem de `serial_line(baud, bits, paridade, parada, fluxo)`, `serial_8n1(baud)`, `serial_8e1(baud)`, `serial_8o1(baud)`: qualquer velocidade, 5 a 8 bits de dados, paridade none / even / odd / mark / space, 1 ou 2 bits de parada, fluxo none / rtscts / xonxoff; `port.line` e o que a porta informa depois de configurada e `port.took` e 1 quando essa e a linha pedida). `serial_read(porta, max, total_ms, gap_ms)` e `serial_read_frame(porta, max, first_ms, silence_us)` respondem `{n, data, err, gap_us}`; a segunda termina um quadro por um silencio em microssegundos, medido com o relogio monotonico (`serial_rtu_silence_us(linha)`: os 3,5 caracteres do Modbus RTU; o Windows mede um silencio abaixo de 30 ms consultando a porta repetidamente). `serial_write`, `serial_write_wait`, `serial_drain`, `serial_drain_wait`, `serial_flush`, `serial_flush_input`, `serial_flush_output`, `serial_available`, `serial_wait`, `serial_lines`, `serial_set_rts`, `serial_set_dtr`, `serial_break`, `serial_errors`, `serial_set_line`, `serial_get_line`, `serial_close`, `serial_ports()`. A porta e crua: um byte com paridade errada e entregue e contado. RS-485: `serial_rs485(porta, on, rts_send, before_ms, after_ms)` responde `{ok, how, err}`, how `driver` (TIOCSRS485 no Linux, o RTS toggle do DCB no Windows) ou `module` (o RTS e movido em volta de cada escrita, com um drain); `serial_rs485_state(porta)`. Num laco do `evloop`: `loop_fd(l, serial_fd(p), epoll_in(), f)` no Linux e no macOS, `loop_window(l, events, [serial_event(p)], f)` no Windows, onde o evento fica ligado enquanto ha bytes esperando. Nas tarefas da linguagem uma espera deixa as outras andarem. A ficha: `lume manual ai serial` | linux + windows + macos. Rodou em pseudo-terminais (Linux) e numa porta real quieta (Windows); nenhum dado passou ainda por uma porta real, e o macOS, escrito a partir dos cabecalhos do sistema, nao rodou num Mac |
| `tun` | interfaces TUN: `tun_open`, `tun_read`, `tun_write`, `tun_wait`, `tun_set_ipv4`, `tun_set_mtu`, `tun_set_up`, `tun_close`; rotas IPv4 `route_add`, `route_del`, `route_list` | linux + windows, privilegiado; no Windows o Wintun so entra pelo `lchameleon` |
| `lchameleon` | fronteiras externas: `chameleon_c_open(caminho)` (Windows: DLL assinada dentro de System32 / Program Files), `chameleon_c_sym`, `chameleon_c_call` (devolvem `unverified[int]`), `chameleon_c_call_sig(fp, sig, args)` (letras i w u d f v, um ponto antes dos argumentos variadicos, `{..}` uma struct por valor), `chameleon_door()`; porta isolada em qualquer sistema: `chameleon_run`, `chameleon_call` (python node javascript typescript dotnet java perl ruby php lua r go wasm), sessoes `chameleon_session_open(ling)` / `chameleon_session_call(s, alvo, funcao, args_json, limite_ms)` / `chameleon_session_close(s)`, compilacao de bibliotecas `chameleon_build(ling, fonte, saida, limite_ms)` (rust c cpp go java cobol fortran pascal zig nim d lume); `chameleon_verify_boundary` | `chameleon_c_*`: windows; porta isolada: linux e windows; guardas: estavel |
| `persist` | uma tabela que mora num arquivo: colunas com tipo, chave, mudancas que acontecem inteiras ou nao acontecem, varios programas sobre o mesmo arquivo, sem servidor: `persist_table(caminho, esquema, chaves)` -> `t`, um `PersistTable` (`t.ok`, `t.err`), `persist_set(t, linha)`, `persist_remove(t, chave)`, `persist_change(t, corpo)` com `persist_put` / `persist_del` / `persist_refuse` dentro, `persist_get(t, chave)` -> `{ok, row}`, `persist_rows(t)`, `persist_count`, `persist_refresh`, `persist_to_table(t)` (consultas de `table`), `persist_compact`, `persist_repair(caminho)`. docs/49 tem um exemplo ao lado do PostgreSQL | testado |
| `disktable` | uma tabela no disco com indice, sobre o mesmo arquivo de `persist`, para tabelas maiores que a memoria: abre na hora e le uma chave sem as outras; quem le nao espera quem grava; um indice perdido ou estragado e refeito: `disktable_open(caminho, esquema, chaves)` -> `t`, `disktable_get(t, chave)` -> `{ok, row, err}`, `disktable_next(t, chave, n)` e `disktable_from` (linhas na ordem da chave), `disktable_each(t, f)`, `disktable_count(t)`, `disktable_set(t, linha)`, `disktable_change(t, corpo)` com `disktable_put`, `disktable_del`, `disktable_refuse`; `disktable_hold(t)` mantem os arquivos abertos para muitas leituras, `disktable_release(t)` | testado |
| `tablenet` | uma tabela para programas em varias maquinas: uma maquina guarda o arquivo de `disktable` e o empresta, as outras sao conhecidas pela chave e nada viaja aberto: `tablenet_serve(opcoes, [tablenet_kind(nome, caminho, esquema, chaves)])`, `tablenet_there(nome, chave, [cells_at(host, porta, publica)])`, `tablenet_here(caminho, esquema, chaves)`; `tablenet_get`, `tablenet_next`, `tablenet_count`, `tablenet_change(t, corpo)` -> `{ok, err, known}` (o corpo roda de novo quando outro programa mudou o que ele leu; `known` 0: a conexao acabou antes da resposta); sobre `tablenet_shared()`: `tablenet_lock` / `tablenet_extend` / `tablenet_unlock` (um dono, um fim, um numero que cresce), `tablenet_push` / `tablenet_take` / `tablenet_done` (uma fila), `tablenet_keep` / `tablenet_kept` (valores com fim: sessoes), `tablenet_cell(kind, abrir)` (uma celula que segue do seu estado quando a maquina dela se perde). A maquina que guarda a tabela e uma so: enquanto esta desligada, ninguem le nem grava | testado |
| `pgschema` | migracoes de um banco PostgreSQL com volta que e testada, e as consultas de um programa conferidas contra o esquema (`lume db`): `pgschema_up(db, dir, limite)` (`pgschema_up_from(db, arquivos, limite)` para migracoes guardadas no programa como registros `{name, text}`) / `pgschema_down(db, dir, n)` / `pgschema_check(db, dir)` -> `{ok, done, err}`, `pgschema_status(db, dir)` -> `{ok, rows, err}`, `pgschema_queries(db, dir, fontes)` -> `{ok, checked, unchecked, problems, err}`, `pgschema_load(dir)` | testado |
| `webhook` | webhooks assinados, conferidos sobre os bytes exatos do corpo: `webhook_github(cabecalho, corpo, chaves)`, `webhook_stripe(cabecalho, corpo, chaves, agora, tolerancia)`, `webhook_standard(id, tempo, cabecalho, corpo, chaves, agora, tolerancia)` -> `{ok, err}` (varias chaves, para poder trocar uma; mensagens velhas ou do futuro sao recusadas), e `webhook_github_sign`, `webhook_stripe_sign`, `webhook_standard_sign` para as que o programa envia | testado |
| `s3` | armazenamento de objetos (AWS S3 e o que fala o protocolo dele): `s3_open(endereco, regiao, id, pass, token)`, `s3_put(c, chave, corpo, tipo)`, `s3_get`, `s3_head`, `s3_delete`, `s3_list(c, prefixo, depois)`, `s3_link(c, metodo, chave, segundos)` (um endereco para o navegador), `sigv4_headers` (a assinatura 4 da AWS para qualquer servico) | testado |
| `smtp` | envio de e-mail por TLS 1.3 (465) ou STARTTLS (587), com login, HTML, arquivos e texto em qualquer lingua: `smtp_server(host, porta, modo, usuario, pass)`, `mail_new(de, para, assunto, texto)`, `mail_html`, `mail_file`, `smtp_send(servidor, m)` -> `{ok, code, err, refused, id}` | testado |
| `pgtenant` | um banco PostgreSQL para muitos clientes, separados pelo servidor: `pgtenant_run(db, inquilino, corpo)` -> `{ok, out, err, code}` (uma transacao daquele inquilino), `pgtenant_sql(tabela, coluna, tipo, papel)` (o que a migracao de uma tabela diz), `pgtenant_check(db, coluna, comuns)` -> `{ok, tables, problems, notes, err}` (`lume db tenants`): ok 1 quando nada do que o papel alcanca contorna as politicas | testado |
| `pgsql` | PostgreSQL, o protocolo em Lume (sem libpq), em todos os sistemas: `pgsql_open(conninfo, ms)` -> `{ok, db, err}`, `pgsql_exec(db, sql)`, `pgsql_query(db, sql, params)` -> `{ok, cols, rows, changed, err, code}`, `pgsql_query_typed`, `pgsql_query_args` e `pgsql_prepared` (args `pgsql_null()` `pgsql_text` `pgsql_int` `pgsql_bool` `pgsql_bytes`), `pgsql_describe(db, sql)` (types and columns; nothing runs), `pgsql_each(db, sql, args, acc, f)`, `pgsql_many(db, sql, rows)`, `pgsql_copy_rows(db, table, cols, rows)`, `pgsql_copy_in` / `pgsql_copy_out`, `pgsql_tx(db, body)` e `pgsql_tx_level(db, level, tries, body)` -> `{ok, out, err, code}`, `pgsql_listen` / `pgsql_notify` / `pgsql_wait(db, ms)`, `pgsql_cancel`, `pgsql_pool(conninfo, size, ms)` e `pgsql_with(pool, f)`, `pgsql_reopen`, `pgsql_close`, `pgsql_bytea`, `pgsql_array`, `pgsql_ident`. Fora deste computador TLS 1.3 com o certificado e o nome do host conferidos diga o que disser o `sslmode`, menos `disable`; `sslrootcert=ARQUIVO` para uma autoridade privada; SCRAM-SHA-256 (preso a conexao TLS quando o servidor sabe), MD5 | testado |
| `mysql` | MySQL e MariaDB, o protocolo em Lume, em todos os sistemas: `mysql_open(endereco, ms)` -> `{ok, db, err}`, `mysql_query(db, sql, params)` com `?` -> `{ok, cols, rows, changed, id, err, code, num}`, `mysql_query_typed`, `mysql_query_args`, `mysql_prepared`, `mysql_each`, `mysql_many`, `mysql_exec`, `mysql_tx`, `mysql_tx_level`, `mysql_cancel`, `mysql_pool`, `mysql_with` (docs/49) |
| `pty` | pseudo-terminal: `pty_open`, `pty_spawn` / `pty_run`, `pty_write`, `pty_read`, `pty_read_wait`, `pty_resize`, `pty_close` | linux + macOS + windows |
| `qr` | QR codes, ISO/IEC 18004, versoes 1 a 40: `qr_encode(texto, nivel)` com o nivel `"L"`, `"M"`, `"Q"` ou `"H"` responde `{ok, err, version, level, mask, size, cells}` com a menor versao e a melhor mascara; um texto que nao cabe da `ok` false e `err` diz quanto cabe. `qr_encode_as(texto, nivel, versao, mascara)` fixa a versao (0 a menor) e a mascara (-1 a melhor). `qr_svg(q, px)` e a imagem com a margem clara, `qr_path(q)` o atributo `d` de um `<path>` num `viewBox` de `size + 8` (para std/web), `qr_rows(q)` as linhas como textos de 1 e 0, `qr_at(q, x, y)` um quadrado. Um so modo para o texto inteiro (digitos, maiusculas e sinais, ou bytes); UTF-8 sem marca ECI. Funciona com `--target wasm32-web-dom` | estavel |
| `winsys` | monitores, captura, entrada, janelas (proprias e de outros programas), janela transparente por cima da tela, controle de jogo (XInput), Windows Hello, registro, servicos, sessoes, named pipes. `win_com_start()` inicia o COM na thread na forma de uma thread so (1; 0 quando a thread ja era multithread; -1): todo modulo da biblioteca que precisa de COM inicia assim | estavel, windows |
| `audio` | audio PCM pelo WASAPI: `audio_capture_open(fonte, taxa, canais)` (fonte "loopback" = o que o computador esta tocando, "mic") -> `{ok, h, err}`, `audio_capture_read(h, quadros)` (nunca bloqueia), `audio_capture_read_wait(h, quadros, timeout_ms)`, `audio_capture_close(h)`; `audio_play_open(taxa, canais)`, `audio_play_write(h, pcm)` -> quadros, `audio_play_queued(h)`, `audio_play_close(h)`; `audio_set_mute(ligado)`, `audio_get_mute()`; amostras de 16 bits com sinal, entrelacadas, qualquer taxa e 1-8 canais (o Windows converte) | estavel, windows |
| `cabi` | porta ABI C em execucao no Linux e no macOS: `cabi_open(caminho)`, `cabi_open_pinned(caminho, sha256_hex)`, `cabi_open_pinned_set(pins)` com `cabi_pin(caminho, sha256_hex)` (uma biblioteca e as da pasta dela de que precisa), `cabi_sym(lib, nome)`, `cabi_call(fp, sig, args)` (letras i w u d f v, um ponto antes dos argumentos variadicos, `{..}` uma struct por valor), `cabi_prepare(sig)` / `cabi_invoke(cif, fp, args)`, `cabi_cstr(s)`, `cabi_str_at(end, max)`, `cabi_bytes_at(end, n)`, `cabi_last_error()`; qualquer .so pelo dlopen e pela libffi do sistema. Controle de jogo virtual no `winsys`: `xinput_virtual_open()` -> `{ok, h, err}`, `xinput_virtual_set(h, st)` (st como o `xinput_get_state` devolve), `xinput_virtual_close(h)`. |
| `sqlite` | o SQLite do sistema por uma porta do camaleao (`cabi_door()` / `chameleon_door()`): `sqlite_open(porta, caminho)` -> db, `sqlite_open_lib(porta, lib, caminho)`, `sqlite_exec(db, sql)`, `sqlite_query(db, sql, params)` -> cols e rows de textos (`?1 ?2` ligados cada um como o que e, veja `dbvalue`), `sqlite_query_typed` (celulas com tipo), `sqlite_changes`, `sqlite_last_id`, `sqlite_version`, `sqlite_close` | linux (libsqlite3.so.0), macOS (libsqlite3.dylib), windows (winsqlite3.dll) |
| `dbvalue` | o que um valor da Lume e para um banco, para os parametros de `sqlite`, `postgres`, `pgsql`, `mysql` e `duckdb`: `[18, "Ana", true, None]` vai como numero, texto, bool e NULL. Um int, um float, um decimal, um bool, um buffer (bytes), `None`, um `Date` / `Time` / `DateTime` (o texto dele, em UTC) e um texto; uma lista, um registro ou um decimal com mais digitos do que o banco guarda e recusado pelo seu lugar. Um numero escrito como texto continua texto, e no SQLite nenhum numero e maior que um texto: `n + 0 > ?1` com `"18"` e falso para todo n. `dv_of(v)` -> `{k, v, s}` e para quem escreve outra ligacao | testado |
| `cpython` | CPython dentro do processo por uma porta do camaleao: `python_open(porta)` / `python_open_pinned(porta, caminho, sha256_hex)`, `python_run`, `python_eval`, `python_import`, `python_attr`, `python_call(py, f, args)`, `python_call_method`, valores de entrada (`python_int float str bytes bool none list tuple`) e de saida (`python_to_int float str bytes`, `python_len`, `python_item`), `python_memoryview` e `python_dlpack` (sem copia sobre um buffer Lume), `python_error`, `python_free` | linux (libpython3.x), windows (python3NN.dll) |
| `jvm` | a JVM dentro do processo por uma porta do camaleao (JNI): `jvm_open(porta, opcoes)` -> vm (uma por processo; `jvm_lib_path(porta)` acha o JDK), `jvm_class(vm, "java/lang/Math")`, `jvm_call_static(vm, cls, nome, descritor, args)`, `jvm_call(vm, obj, nome, descritor, args)`, `jvm_new`, `jvm_string` / `jvm_to_string`, `jvm_bytes` / `jvm_to_bytes`, `jvm_array_len`, `jvm_array_item`, `jvm_direct_buffer(vm, buf)` (ByteBuffer sobre um buffer Lume, sem copia), `jvm_free`, `jvm_error(vm)` (a excecao Java como texto); double ou float sao os bits | estavel |
| `clr` | o .NET dentro do processo por uma porta do camaleao (o CoreCLR de um .NET 8 ou mais novo instalado, sem SDK): `clr_open(porta, opcoes)` -> {ok, clr, err} (um runtime por processo; `clr_lib_path(porta)` o acha, `clr_open_lib(porta, lib, raiz, opcoes)` recebe um fixado), `clr_type(c, "System.Math")`, `clr_load(c, caminho)` + `clr_type_in(c, assembly, nome)` para uma .dll em C#, F# ou VB, `clr_call_static(c, tipo, metodo, args)`, `clr_new(c, tipo, args)`, `clr_call(c, obj, metodo, args)`, `clr_get` / `clr_set` (e `_static`: propriedades e campos), entrada: `clr_int` `clr_long` `clr_double` `clr_bool` `clr_str` `clr_bytes` `clr_ptr` `clr_array`, saida: `clr_to_int` `clr_to_double` `clr_to_str` `clr_to_bytes`, `clr_free`, `clr_error(c)` (a excecao .NET como texto) | estavel |
| `embed` | Lume como linguagem de scripts de outro programa: `lsi_new`, `lsi_load`, `lsi_call`, funcoes do hospedeiro, limites de passos e memoria. `embed_c` e o mesmo para C: uma biblioteca com cabecalho (`lume_new`, `lume_load`, `lume_call`, `lume_fn`, ..). |
| `hotswap` | Funcoes de um programa em execucao trocadas por novas: `hsw_open`, `hsw_call`, `hsw_check` (olha o arquivo e pega o codigo novo), `hsw_back`, `hsw_close`. Mudanca dos tipos de uma funcao e recusada e a antiga continua. |
| `replay` | Um programa que volta no tempo: `rpl_load`, `rpl_step`, `rpl_run`, `rpl_goto`, `rpl_break`, `rpl_back_to_change` (`lume debug --replay`). |
| `napi` | Lume dentro de um processo Node.js: um addon nativo escrito em Lume (Node-API; sem C++, sem node-gyp). As funcoes `pub extern "c" fn nome(env: int, info: int) -> int` da biblioteca viram funcoes JavaScript: `unsafe node_open(porta, env)`, `node_export(n, exports, nomes)` em `napi_register_module_v1`, `node_args(n, info)` / `node_arg(args, i)`, entrada: `node_to_int` `node_to_double` `node_to_str` `node_to_bool` `node_to_bytes` `node_len` `node_item` `node_get` `node_type` `node_memory` (um Buffer no lugar), saida: `node_int` `node_double` `node_str` `node_bool` `node_bytes` `node_null` `node_undefined` `node_array` `node_object` `node_set`, `node_call(n, funcao, args)`, `node_throw(n, mensagem)`; compile com `-o x.so` / `-o x.dll` e de ao arquivo o nome `x.node` | estavel |
| `lbind` | os geradores de binding do `lume adapt`: `lbind_generate(eco, caminho, texto)` -> `{ok, module, count, skipped, err}`, `lbind_ecosystems()` | estavel |
| `ocimage` | uma imagem de container num tar so (OCI image layout e a forma do `docker save`), feita sem Docker: `oci_image({name, files, entry, env, ports, user})` -> `{ok, err, data, id}`, `oci_file(caminho, modo, dados)`, `oci_dir(caminho)`; os mesmos arquivos dao os mesmos bytes; `lume package docker` a usa | testado |
| `observe` | metricas para o Prometheus, traces e logs em JSON de um programa de um ou muitos processos: `obs_new(servico)`, `obs_count(o, nome, rotulos, n)`, `obs_gauge`, `obs_gauge_add`, `obs_time(o, nome, rotulos, us)`, `obs_help`, `obs_metrics(o)` (a pagina), `obs_log(o, nivel, mensagem, campos)`, `obs_hide(o, nomes)`, `obs_span(o, nome, campos, fn(o2) => v)`, `obs_trace(o, traceparent)`, `obs_header(o)`, `obs_flush(o)`; um campo ou rotulo e `obs_s(nome, texto)` ou `obs_n(nome, int)` | testado |
| `otlp` | `otlp(o)`: o `o` de `observe` manda traces, metricas e logs a um coletor OpenTelemetry (OTLP sobre HTTP, JSON), conforme as variaveis `OTEL_*`; sem elas nada e enviado | testado |
| `redact` | tira segredos de um texto antes de ele ir para o log: `redact(s)`, `redact_url(endereco)`, `redact_json(valor, nomes)`, `redact_name(k)`: pelo nome (password, token, api_key, cookie) e pela forma (Bearer, JWT, chaves de servicos conhecidos, chaves privadas PEM, cartoes) | testado |
| `cookie` | cookies, seguros por padrao: `cookie_set(nome, valor, opcoes)` (para o cabecalho Set-Cookie), `cookie_options()`, `cookie_clear`, `cookie_get(cabecalho, nome)` | testado |
| `session` | sessao em um cookie selado, ou em um armazenamento seu, que todo processo do servidor le: `session_new(nome, chaves)`, `session_start` (login), `session_get`, `session_put`, `session_keep`, `session_end`, `session_key()`, `session_keys(texto)`; `session_same_site(origens)` recusa o que paginas de outros sites enviam | testado |
| `jwt` | JSON Web Tokens: `jwt_verify(token, chaves, jwt_rules(emissor, destino))`, `jwt_issue(chave, iss, aud, sub, segundos, mais)`, `jwt_sign`, `jwt_new("ES256", kid)`, `jwt_hmac`, `jwt_jwks(texto, alg)`, `jwt_public(chaves)`; confere HS, RS, PS, ES256, ES384, EdDSA e ML-DSA-44 / 65 / 87, assina HS, ES256, EdDSA e ML-DSA | testado |
| `password` | senhas guardadas como hash Argon2id na forma PHC (19 MiB, 2 passagens, como a OWASP indica): `password_hash(senha)`, `password_hash_with(senha, m_kib, passagens)` para outros ajustes (ficam escritos no texto, e `password_needs_rehash_with` compara com eles), `password_verify(guardado, senha)` (comparacao de tempo constante; um texto que pede mais de 256 MiB ou 16 passagens e falso), `password_needs_rehash(guardado)`, `password_dummy()` para o tempo de um login sem tal usuario; conferido com o Node (OpenSSL). `password_verify` tambem le um hash bcrypt de outro sistema (`$2a$`, `$2b$`, `$2y$`; a senha e um byte zero, 72 bytes no maximo; os valores publicados nos testes) e `password_needs_rehash` responde verdadeiro para ele: no primeiro login certo guarde `password_hash(senha)` no lugar. Nenhum hash bcrypt e criado. Um bcrypt de custo 12 leva cerca de 0,35 s (as bibliotecas em C levam 0,25 s), cada custo a mais o dobro, e o custo esta escrito no texto guardado: `password_verify` recusa um custo acima de 16 (`password_bcrypt_cost()`, cerca de 6 s) sem calcular, `password_verify_max(guardado, senha, custo)` da outro limite (4 a 31) e `password_bcrypt_cost_of(guardado)` diz o custo de um hash (-1 quando nao e bcrypt), para separar um hash recusado de uma senha errada. O calculo e a rotina do runtime `crypto_bcrypt_eks`, escrita em Lume | testado |
| `totp` | os codigos de um segundo fator: `totp_key()`, `totp_code(chave, unix, passo, digitos)` (RFC 6238, SHA-1; `totp_code_by(hash, ..)` para sha256 e sha512), `totp_verify(chave, codigo, unix, passo, digitos, janela)` responde `{ok, count}` (guarde count e recuse um que nao seja maior que o ultimo: um codigo vale uma vez), `hotp_code(chave, contador, digitos)` (RFC 4226), `totp_uri(emissor, conta, chave, passo, digitos)` para o QR code. A chave sao bytes; `base32_encode_nopad` a mostra | estavel |
| `pq` | criptografia pos-quantica: `mlkem_keygen(bits)`, `mlkem_encaps(bits, ek)`, `mlkem_decaps(bits, dk, ct)` (ML-KEM, FIPS 203; bits 512, 768 ou 1024), `mldsa_keygen`, `mldsa_sign`, `mldsa_verify` (ML-DSA, FIPS 204), `slhdsa_keygen`, `slhdsa_sign`, `slhdsa_verify` (SLH-DSA, FIPS 205), `pq_kat()` (os vetores das normas, rodados nesta maquina) | estavel |
| `oauth` | a conta de uma pessoa num servico, para um programa no computador dela (OAuth 2.0): `oauth_app(nome, endereco_login, endereco_token, id, chave, pede)` ou `oauth_app_of(nome, emissor, ..)`, `oauth_login(a, quem, ms)` (navegador, PKCE, um endereco deste computador), `oauth_device` / `oauth_device_end` (um codigo digitado em outro lugar), `oauth_token(a, quem)` (do chaveiro, renovado quando acaba), `oauth_bearer(t)`, `oauth_forget` | estavel |
| `apibase` | o que `apiclient` e `webclient` tem em comum: o cliente, os enderecos e formularios, a leitura de uma resposta; nao envia nada | testado |
| `apiclient` | a base de um cliente de `lume new client`: `api_client(endereco)` (campo `tls12: true` para um servidor so com TLS 1.2), `api_bearer`, `api_basic`, `api_key`, `api_send(..) -> ApiAnswer ! ApiError`, `api_read(resposta, f)`, corpos multipart e de formulario (um formulario e um registro do cliente: os membros tem tipo), os tipos `ApiClient`, `ApiPair`, `ApiPart`, `ApiJson` | testado |
| `ocr` | o texto de uma imagem, lido pelo proprio Windows, sem chave e sem rede: `ocr_file(caminho, idioma)`, `ocr_pixels(b, w, h, idioma)` -> `{ok, err, text, lines, angle}` (uma linha tem palavras com o lugar delas), `ocr_languages()`, `ocr_max()`; `err` e "absent" no Linux e no macOS | estavel, windows |
| `oidc` | entrar com Google, Microsoft, Keycloak e outros (OpenID Connect) ou GitHub (OAuth 2.0): `oidc_new(sessao, emissor, id, chave, volta)`, `oauth_new`, `oidc_login`, `oidc_back`, `oidc_done`, `oidc_userinfo`, `oidc_refresh`, `oidc_client`, `oidc_bearer` (os tokens de uma API), `oidc_logout_url`; docs/52-login-and-sessions.md | testado |
| `xml` | XML de estranhos: `xml_parse(texto)` -> `{ok, err, line, col, root}` (namespaces, sem DTD nem entidades proprias, limites em `xml_parse_with(texto, {xml_limits() with ..})`), `xml_child(e, uri, nome)`, `xml_all`, `xml_deep`, `xml_text`, `xml_get(e, atributo)`; para escrever: `xml_el(nome, atributos, filhos)`, `xml_at`, `xml_t`, `xml_write`, `xml_write_doc`; `xml_c14n(e, opcoes)`: Canonical XML 1.0 e exclusiva; docs/65-xml-and-signatures.md | testado |
| `xmldsig` | assinaturas dentro do XML (XML-DSig, enveloped): `xmldsig_verify(doc, e, chaves)` -> `{ok, err, signed, id, ..}` (acredite em `signed`, lido de novo dos bytes assinados, e nao no documento), `xmldsig_keys(pem)`, `xmldsig_signer(chave, cert)`, `xmldsig_sign(texto, id, signer, depois)`; RSA e ECDSA com SHA-256 ou maior, SHA-1 recusado; docs/65-xml-and-signatures.md | testado |
| `xmlenc` | o que foi cifrado dentro do XML (XML Encryption 1.1, como no SAML): `xmlenc_open(e, chaves, assinado)` -> `{ok, err, text}`; AES-GCM com a chave por RSA-OAEP; AES-CBC so quando uma assinatura conferida o cobre (`assinado`), RSA PKCS #1 v1.5 recusado; uma so resposta para toda falha dos numeros; docs/65-xml-and-signatures.md | testado |
| `saml` | entrar com a empresa por SAML 2.0 (Entra ID, AD FS, Okta, Keycloak): `saml_provider(metadados, entidade, chaves)`, `saml_new(sessao, entidade, acs, provedor)`, `saml_login`, `saml_back`, `saml_done`, `saml_attr(r, nome)`, `saml_metadata_answer`, `saml_same_site`; `decrypt: [xmldsig_signer(chave, cert)]` abre assercoes cifradas; logout unico nos dois sentidos, por redirect e por POST, com `{o with signer: .., slo: endereco}`: `saml_who(r)` na sessao ao entrar, `saml_logout(o, q, who, to)`, `saml_slo(o, q)` para o que o provedor manda, `saml_end(o, r)`, `saml_slo_answer(o, r, feito)`, e `saml_ended(o, who)` a cada pedido; `saml_logout_why(o, who)` diz o que falta; docs/52-login-and-sessions.md | testado |
| `html` | paginas feitas por um servidor, como funcoes que respondem uma arvore: os nos de `web` e `h_tr`, `h_td`, `h_textarea`, `h_select`, `h_href`, `h_name` ..., `html_each(lista, f)`, `html_when`, `h_css`, `html_data(id, valor)`, `h_trusted(html)`, `html_head(titulo)`, `html_page(head, filhos)`, `html_text(no)`, `html_nonce()`, `html_csp(nonce)`; nenhum valor vira elemento, atributo ou programa; docs/53-html.md | estavel |
| `config` | as configuracoes de um programa, com tipos: `config_load(fontes, f)`, `config_try`; `config_text`, `config_int`, `config_port`, `config_bool`, `config_one`, `config_list`, `config_seconds`, `config_bytes`, `config_url`, `config_secret`, `config_json`, `config_as`, `config_maybe`; de `config_env(prefixo)`, `config_dir`, `config_file`, `config_file_if`, `config_dotenv`, `config_of`; tudo o que esta errado e dito de uma vez, um segredo nunca; docs/54-settings-and-secrets.md | testado |
| `vault` | HashiCorp Vault e OpenBao: `vault_open`, `vault_approle`, `vault_kubernetes`, `vault_login`, `vault_get`, `vault_put`, `vault_config`, `vault_read`, `vault_renew`, `vault_revoke`, `vault_token_renew`, `vault_encrypt`, `vault_decrypt` | testado |
| `kms` | AWS KMS e Secrets Manager: `aws_credentials(regiao)`, `kms_open`, `kms_encrypt`, `kms_decrypt`, `kms_data_key`, `kms_seal`, `kms_unseal`, `aws_secret`, `kms_config` | testado |
| `jobs` | tarefas duraveis, agendamentos e atores no PostgreSQL: `jobs_sql()`, `jobs_put(db, jobs_new(nome, corpo))`, `jobs_on(nome, f)`, `jobs_ok`, `jobs_fail(motivo)`, `jobs_stop(motivo)`, `jobs_once(db, j, corpo)`, `jobs_beat`, `jobs_at(nome, spec, fuso, corpo)`, `jobs_actor(tipo, f)`, `jobs_tell(db, tipo, chave, corpo)`, `jobs_state(s)`, `jobs_run(jobs_options(endereco), funcoes)`, `jobs_count`, `jobs_dead`, `jobs_again` | testado |
| `pgshare` | o que programas de varias maquinas compartilham, no PostgreSQL: `pgshare_sql()`; `pgshare_lock(db, nome, segundos)` (o numero `token` cresce a cada troca de dono), `pgshare_extend`, `pgshare_unlock`, `pgshare_alone(db, nome, corpo)`; `pgshare_get`, `pgshare_put`, `pgshare_del`, `pgshare_fetch(db, chave, segundos, f)` (feito uma vez), `pgshare_count(db, chave, soma, segundos)`; `pgshare_sessions(pool)`, um armazenamento para `session` | testado |
| `redis` | Redis e Valkey: `redis_open(endereco, ms)`, `redis_call`, `redis_many`, `redis_all` (uma transacao), `redis_script`, `redis_pool`; `redis_get`, `redis_put`, `redis_fetch`, `redis_count`, `redis_lock` (o numero `token` cresce), `redis_sessions`; `redis_publish`, `redis_subscribe`, `redis_wait` (docs/56) |
| `nats` | NATS: `nats_open`, `nats_publish`, `nats_subscribe`, `nats_wait`, `nats_request`, `nats_reply`; streams que ficam: `nats_stream`, `nats_put`, `nats_consumer`, `nats_take`, `nats_ack`, `nats_nak`, `nats_term` (docs/56) |
| `amqp` | RabbitMQ (AMQP 0-9-1): `amqp_open`, `amqp_queue`, `amqp_exchange`, `amqp_bind`, `amqp_publish` (ok quando ficou numa fila), `amqp_publish_many`, `amqp_consume`, `amqp_wait`, `amqp_take`, `amqp_ack`, `amqp_back`, `amqp_reject` (docs/56) |
| `kafka` | Kafka 2.4 ou mais novo: `kafka_open`, `kafka_topic`, `kafka_send`, `kafka_send_many`, `kafka_join`, `kafka_poll`, `kafka_commit`, `kafka_leave`, `kafka_read`, `kafka_ends`; le gzip, zstd, snappy e lz4 (docs/56) |
| `wasmrun` | WebAssembly 2.0 sem vetores, com chamadas em cauda e excecoes que nao levam valor, executado dentro do programa por uma maquina escrita em Lume: `wasm_load(bytes)` -> {ok, err, at, mod} (o modulo e conferido inteiro), `wasm_new(mod, imports, {wasm_limits() with fuel: .., ms: .., pages: .., table: .., depth: ..})` -> {ok, err, kind, inst}, `wasm_call(inst, "soma", [I32(2), I32(3)])` -> {ok, err, kind, code, used, vals, bits} (kind trap, host, exit, throw: a instancia pode ser chamada de novo; fuel, time: ela acabou), `wasm_call_bits`, `wasm_call_ref`; imports `wasm_import(modulo, nome, wasm_fn("ii:i", fn(m, vals) => [..]))`, `wasm_fn_bits`, `wasm_memory`, `wasm_table`, `wasm_global`, `wasm_export`; memoria `wasm_mem_get`, `wasm_mem_text`, `wasm_mem_put`, `wasm_mem_put_text`, `wasm_mem_u32`, `wasm_mem_set_u32`, `wasm_mem_set_u64`, `wasm_mem_size`; `wasm_global_get`, `wasm_global_set`, `wasm_table_size`, `wasm_exports(mod)`, `wasm_imports(mod)`, `wasm_store` e `wasm_new_in` (modulos ligados), `wasm_exit`, `wasm_charge`, `wasm_dead`; programas WASI preview 1, e os que a Lume monta com --target wasm32-web-dom, `wasi_run(mod, {wasi_options() with args: [..], stdin: ".."}, limites)` -> {ok, kind, code, err, out, errs, cut, used}, `wasi_new`, `wasi_imports`, `wasi_out`, `wasi_errs` (docs/66) | linux, windows, macos em x86-64 |
| `wire` | uma conexao para quem escreve o cliente de um protocolo: `wire_url`, `wire_open`, `wire_tls`, `wire_send`, `wire_read(w, n)`, `wire_line`, `wire_ready` |
| `cron` | os cinco campos do cron em um fuso horario: `cron_parse(texto)`, `cron_next(c, fuso, t)`, `cron_prev(c, fuso, t)` | testado |
| `cells` | um programa feito de celulas: `cells_kind(nome, init, take)`, `cells_reply(estado, resposta)`, `cells_open(cells_options(), kinds)`, `cells_ask(corpo, nome, mensagem, ms)` -> `{ok, v, err}`, `cells_call(corpo, kind, mensagem, ms)` (o check recusa uma mensagem que a celula nao aceita), `cells_send`, `cells_next`, `cells_forget`, `cells_look`, `cells_close`. Cada celula e um processo com o seu estado; a que termina e iniciada de novo pelo init, e quem esperava recebe o motivo. `takes`, `gives`: contratos das mensagens; `most`: o tempo de uma mensagem; `box: confine_limits(ms)`: a celula vive numa caixa que o sistema impoe, e o programa comeca com `cells_main(kinds)`. `cells_kind_with(nome, init, make)`: `make(0)` roda dentro da celula a cada inicio e responde o seu `take` (uma conexao ou um modulo carregado que vive ali) (docs/67) | testado |
| `cells` (troca, lugar) | `cells_replace(corpo, kind, cells_replace_options())` -> `{ok, err}` poe outra versao no lugar de uma celula enquanto as outras trabalham: recusada quando pede mais ou promete menos que a antiga (`cells_compare`, com exemplos; `lume prove --replace=OLD_TAKES,OLD_GIVES,NEW_TAKES,NEW_GIVES ARQUIVO` para todo valor), continua do estado da antiga (`moves` muda a forma dele), e nas primeiras `watch` mensagens a antiga volta quando a nova termina ou quebra um contrato. `far: cells_there(..)` poe a celula em outra maquina | testado |
| `cellnet` | celulas em outras maquinas, conhecidas pela chave: `cells_serve({cells_serve_options() with key: .., port: .., allow: [..]}, kinds)` empresta a maquina, `cells_there(chave, [cells_at(host, porta, publica)])` e o campo `far` de uma celula, `cells_find(ms)` ouve quem se anuncia na rede local. Quando a maquina some a celula comeca de novo, pelo init, no proximo lugar que responde | testado |
| `cellplug` | uma celula que e um plugin WebAssembly: `plug_cell(nome, wasm, plug_options())` (escrito com `plug`), `plug_text(nome, wasm, plug_options())` (um programa WASI de outra linguagem, com textos), `plug_look(wasm)` -> `""` ou por que nao pode ser, `plug_run(wasm, estado, mensagem, opcoes)` uma mensagem sem celula. Sem arquivo, sem rede, limites de trabalho, tempo e memoria por mensagem; o estado e dado e devolvido (docs/67) | testado |
| `plug` | o lado de dentro desse plugin: `plug_main(init, take)` com `plug_reply(estado, resposta)`, construido com `--target wasm32-web-dom` | testado |
| `membrane` | o que volta de outra linguagem ou maquina e conferido em cada chamada: `membrane(nome, porta, write, read)` com `takes` e `gives`, `membrane_call(m, a)` -> `R ! str`, `membrane_look`, `membrane_int` `membrane_text` `membrane_bool`; `graft(nome, antiga, nova)`, `graft_call`, `graft_look`, `graft_back`, `graft_save`, `graft_load`: a funcao de fora e a em Lume lado a lado ate concordarem | testado |
| `noise` | uma conexao entre dois programas que se conhecem pela chave (Noise_IK_25519_ChaChaPoly_SHA256): `noise_keys()`, `noise_public`, `noise_hex`, `noise_unhex`, `noise_connect(fd, chave, publica_deles, ms)`, `noise_accept(fd, chave, aceita, ms)`, `noise_send`, `noise_receive`, `noise_beat`, `noise_silent`, `noise_close` | testado |
| `lumewire` | um valor em bytes que outro programa le: `wire_bytes(v)` -> `{ok, b, err}`, `wire_value(b, limite)` -> `{ok, v, err}`; construtores e campos vao pelo nome, uma funcao nao e enviada | testado |
| `discover` | descobre o que uma coisa e e escreve o modulo que a usa, como `lume adapt COISA`: `discover(coisa, ms)` -> `{ok, kind, name, said, module, count, err}` | testado |
| `supervise` | processos iniciados de novo quando terminam: `supervise_run(supervise_options(), filhos)`, `supervise_child(nome, f)`, `supervise_alone()` | testado |
| `opus` | codec de audio Opus pelo camaleao (libopus, sem reimplementar): `opus_lib_open(caminho)` / `opus_lib_open_pinned(caminho, sha256_hex)` -> lib, `opus_encoder_open(lib, taxa, canais, tipo)` (tipo voip, audio, lowdelay), `opus_encoder_set(enc, o_que, valor)` (bitrate, complexity, fec, packet_loss, dtx, vbr), `opus_encode(enc, pcm, quadros)` -> pacote, `opus_decoder_open(lib, taxa, canais)`, `opus_decode(dec, pacote, max_quadros)` -> PCM, `opus_decode_lost`, `opus_decode_fec`, `opus_encoder_close`, `opus_decoder_close`; PCM 16 bits intercalado como em `audio`. Windows. |
| `web` | Aplicacoes numa pagina web, `--target wasm32-web-dom` (`lume manual --pt web`): `web_app(selector, init, update, view)`, `web_do(state, commands)`; nodes `h_*`, events `h_click` `h_submit` `h_input_to` `h_key_to` `h_on` `h_on_with` `h_on_keys` (impede a acao de costume so das teclas que nomeia), commands `web_after` `web_every` `web_frame` `web_get` `web_post_json` `web_fetch` `web_socket` `web_events` `web_listen` `web_go` `web_on_route` `web_store` `web_stored` `web_copy` `web_paste` `web_notify` `web_offline` `web_worker` `web_video` `web_passkey_create` `web_passkey_get` `web_ask`, components `web_field` `web_dialog` `web_tabs` `web_live`, `web_styled`, `web_page`, and the browser at once with `js_get` `js_set` `js_call` `js_new` | testado |
| `webtest` | Uma pagina de `std/web` em um teste, sem navegador: `web_test(init, update, view)`, `web_press(t, nome)`, `web_type(t, nome, texto)`, `web_check(t, nome, on)`, `web_key(t, nome, tecla)`, `web_fire(t, nome, evento, valores)`, `web_said(t)`, `web_shown(t)`, `web_there(t, nome)`, `web_state(t)`; o que o programa pede ao navegador: `web_asked(t)`, `web_told(t)`, `web_answer(t, nome, valores)`, `web_answer_fetch(t, status, corpo)`, `web_refuse(t, nome, tipo, mensagem)` | testado |
| `webclient` | a base de um cliente de `lume new client .. --target web`, em uma pagina: `api_ask(c, metodo, caminho, query, heads, kind, corpo, read, to)` da um comando para `web_do`; o cliente e suas partes sao os de `apiclient` (`api_client`, `api_bearer`, `api_part`); um endereco `""` e o servico de onde a pagina veio | testado |
| `webserve` | Servidor de arquivos, respostas e WebSockets so para este computador: `web_serve(port, dirs, tick, st)`, `web_serve_with(port, dirs, answer, tick, st)`, `web_serve_live(port, dirs, answer, sock, ms, tick, st)` (WebSockets), `web_header(head, name)` | testado |
| `websocket` | O protocolo WebSocket, RFC 6455, dos dois lados e para qualquer conexao: `websocket_reply(head)`, `websocket_new(max)` / `websocket_client(max)`, `websocket_feed(w, data)` -> `{w, events, bad}`, `websocket_frame(kind, data)`, `websocket_mask(kind, data, key)`, `websocket_request(host, path, key)`, `websocket_agrees(head, key)` | testado |
| `webauthn` | FIDO2 / WebAuthn: cliente pela webauthn.dll do Windows, `webauthn_make_credential(rp_id, rp_name, user_id, user_name, challenge)`, `webauthn_get_assertion(rp_id, challenge, allow_ids)` (chave de seguranca ou Windows Hello; as duas bloqueiam enquanto o dialogo esta aberto), `webauthn_api_version()`, `webauthn_platform_available()`; lado do servidor em Lume em qualquer sistema, `webauthn_verify_attestation(rp_id, challenge, origin, attestation_object, client_data_json)` (o que `web_passkey_create` entrega no campo `data`; a declaracao do fabricante da chave e nomeada, nao conferida), `webauthn_verify_registration` (so os dados do autenticador), `webauthn_verify_assertion(public_key, rp_id, challenge, origin, auth_data, client_data_json, signature)`, `webauthn_parse_auth_data`, `webauthn_client_data` (ES256) | cliente: windows; verificacao: todos |
| `webauthn_plugin` | Autenticador plugin de passkeys do Windows 11 (24H2 / 25H2, build .6725 ou mais novo): a maquina mostra um autenticador seu em todo dialogo WebAuthn e entrega cada pedido ao seu programa, de modo que a resposta pode vir de uma chave de seguranca em outro computador. O programa plugin (empacotado: MSIX ou pacote esparso que declara a classe como servidor COM; o Windows o inicia) chama `webauthn_plugin_serve(clsid, pipe_name, idle_ms)`; o agente pega cada pedido com `webauthn_plugin_next(pipe_name, sddl, timeout_ms)` (kind `make` / `get` / `cancel`, o pedido CTAP2 em CBOR, a transacao, a assinatura do Windows) e responde com `webauthn_plugin_reply(req, hr, response)`. Registro: `webauthn_plugin_supported()`, `webauthn_plugin_info(aaguid)`, `webauthn_plugin_register(clsid, name, rp_id, info)` (hr 0x80073D54 sem identidade de pacote), `webauthn_plugin_state(clsid)`, `webauthn_plugin_op_public_key(clsid)`, `webauthn_plugin_add_credential(...)`, `webauthn_plugin_remove(clsid)`, `webauthn_plugin_verify(op_public_key, request, signature)` (a assinatura que o Windows poe em cada pedido, chave ECDSA P-384 nas maquinas medidas). `webauthn_plugin_manifest(m)` escreve o manifesto do pacote (AppxManifest.xml: identidade, o executavel plugin como servidor COM da classe, um nome de comando que inicia o aplicativo com a identidade do pacote, exigida para registrar). O usuario liga o autenticador uma vez em Configuracoes > Contas > Chaves de acesso > Opcoes avancadas. Um executavel Lume que define `pub extern "c" fn` exporta essas funcoes (o programa acha o proprio callback com GetProcAddress): e assim que os metodos COM sao codigo Lume. |
| `cbor` | CBOR (RFC 8949): `cbor_decode(bytes)` -> {ok, v, next}, `cbor_encode(v)`, `cbor_get(v, nome)`, `cbor_get_int(v, n)`, `cbor_bytes(v)`, `cbor_text(v)`; valores `CbInt`, `CbBytes`, `CbText`, `CbArr`, `CbMap`, `CbBool`, `CbNull`. Nao aceita: fracoes, tags, tamanhos nao conhecidos antes | testado |
| `ctap` | Chaves de seguranca FIDO2 faladas diretamente, CTAP2 sobre USB HID, para um pedido pronto cujo client data ja vem em hash (um pedido que veio de outro computador): `ctap_devices()`, `ctap_open(path)`, `ctap_get_info(dev)`, `ctap_pin_retries(dev)`, `ctap_pin_token(dev, pin)` (protocolo de PIN um), `ctap_request(dev, "make" ou "get", request, token, timeout_ms)`, `ctap_cbor(dev, message, timeout_ms)`, `ctap_close(dev)`; o CBOR das mensagens e `std/cbor`, `ctap_aes256_cbc_encrypt` / `_decrypt`, `ctap_ecdh_x`. Linux: `/dev/hidraw*` (acesso ao no); Windows: hid.dll, e o Windows so deixa um processo elevado abrir uma chave FIDO. Ainda nao executado contra uma chave fisica. |
| `lcrypto_tls` | AES-GCM, ECDSA P-256, X25519, Ed25519, SHA-256 | estavel |
| `quantum` | Qubits com um so dono, e uma maquina exata que os roda neste computador (uma simulacao, no maximo 20 qubits; nenhum computador quantico e chamado): `quantum_new(seed)`, `q_new(m)` -> `Qubit`, um recurso: copiar ou usar depois de `q_measure(m, own q)` e [O0001], esquecer e [O0004]; portas `q_x` `q_y` `q_z` `q_h` `q_s` `q_sdg` `q_t` `q_tdg` `(m, q)`, `q_rx` `q_ry` `q_rz` `(m, q, angle)`, `q_cx` `q_cz` `q_swap` `(m, a, b)`, `q_ccx(m, a, b, c)`; `q_prob(m, q)`, `quantum_amplitude(m, k)`, `quantum_qasm(m)` (OpenQASM 3.0) | testado |

Um QR code. O segundo fator de uma conta, numa pagina feita pelo servidor:
```lume
use std/qr
use std/totp

let q = qr_encode(totp_uri("Lume SCADA", "ana@x.io", totp_key(), 30, 6), "M")
let svg = if q.ok then qr_svg(q, 4) else q.err
print slice(svg, 0, 64)
```
```output
<svg xmlns="http://www.w3.org/2000/svg" width="228" height="228"
```
Numa pagina de std/web a imagem e feita do seu caminho:
```lume
use std/qr
use std/web

fn code(q) =
    let w = str(q.size + 8) in
    h_el("svg", [h_attr("viewBox", "0 0 " + w + " " + w), h_attr("width", "232"), h_style("background:#fff")], [h_el("path", [h_attr("d", qr_path(q))], [])])
let q = qr_encode("https://lume.example", "M")
print slice(web_html(code(q)), 0, 61)
```
```output
<svg viewBox="0 0 33 33" width="232" style="background:#fff">
```
O fundo tem de ficar claro e os quadrados escuros, tambem num tema escuro. O QR code de um segundo fator e tao secreto quanto a chave: nao o escreva em log nem o guarde. Um texto com nome `secret_` e recusado por `qr_encode` ([C0009]): o que e desenhado e mostrado, entao de outro nome a ele.

```lume
use seq
print seq_loop(0, 5, 0, fn(i, acc) => acc + i)
print seq_map([1, 2, 3], fn(x) => x * 10)
print seq_fold([1, 2, 3], 0, fn(acc, x) => acc + x)
```
```output
10
[10, 20, 30]
6
```

## 7a. Builtins freestanding e de hardware

Estes builtins sao para kernels `@freestanding` (anel 0, iniciados pela imagem que o `lasm` escreve) e para codigo
de runtime e de biblioteca de baixo nivel. Todos tem o efeito `sys`, exceto `cpu_rdtsc` (`time`) e
`hw_scratch_addr`, `static_arena_addr`, `static_arena_cap` (puros). Argumentos inteiros sao palavras de maquina; um
endereco e um int comum (num programa hospedado, obtido com `buf_addr(b)`).
Os que leem ou escrevem em um endereco (`port_*`, `mmio_volatile_*`, `mem_copy`, `mem_set`, `mem_crc64`, `atomic_xadd64`,
`vga_puts`, `vga_fill_row`, `vga_scroll_up`) sao chamados dentro de `unsafe` ([E0201]). Um kernel usa as suas variaveis
`@mmio` e `@port` sem ele; um lugar fora da variavel para com [T0608].
Com `use std.mem`: `mem.turns(state, step)` e o laco de um kernel que nunca termina (`step(state)` responde `Some(next)` ou
`None`; o que uma volta criou e nao deixou no estado e devolvido); um heap de kernel cheio para o kernel com uma mensagem;
`unsafe mem.settle(v)` guarda so v; `mem.ring(n)` aceita de 1 a 8188 numeros.

Onde rodam: **kernel** = so dentro de um kernel `@freestanding`; num programa hospedado (Linux ou Windows) a
instrucao e privilegiada ou toca memoria fisica que o processo nao tem, e o programa para com
`lume: invalid memory access` e codigo de saida 139, igual nos dois sistemas. **estavel** = funciona tambem num
programa hospedado, igual no Linux e no Windows.

| Builtin | Resposta | Onde |
| --- | --- | --- |
| `cpu_rdtsc()` | o contador de time-stamp (64 bits, `rdtsc`) | estavel |
| `cpu_pause()` | 1, depois de uma dica de espera ativa (`pause`) | estavel |
| `cpu_mfence()` | 1, depois de uma barreira de memoria completa (`mfence`) | estavel |
| `cpu_cli()` / `cpu_sti()` | 1, depois de mascarar / habilitar interrupcoes | kernel |
| `cpu_hlt()` | 1, depois que o processador acorda do `hlt` com uma interrupcao | kernel |
| `cpu_rdmsr(msr)` | o registrador especifico de modelo msr, 64 bits | kernel |
| `cpu_wrmsr(msr, v)` | v, depois de grava-lo em msr (metade alta = v / 2^32) | kernel |
| `cpu_read_cr3()` | CR3 (a raiz das tabelas de pagina) | kernel |
| `cpu_write_cr3(v)` | v, depois de carrega-lo em CR3 (esvazia a TLB) | kernel |
| `cpu_invlpg(va)` | 1, depois de descartar a entrada da TLB da pagina em va | kernel |
| `cpu_idt_init()` | 1, depois de instalar as portas de interrupcao 14 (falta de pagina) e 32 (timer) e carregar a IDT | kernel |
| `cpu_trigger_irq32()` | a contagem de ticks do timer, depois de gerar a interrupcao 32 por software (`int $32`) | kernel |
| `cpu_wait_timer_irq()` | a contagem de ticks do timer, depois de `sti; hlt; cli` (espera uma interrupcao de hardware) | kernel |
| `cpu_irq32_count()` | a contagem de ticks do timer (0 ate a interrupcao 32 rodar) | estavel (0 fora de um kernel) |
| `cpu_pf14_count()` / `cpu_pf14_addr()` | faltas de pagina tratadas pelo vetor 14 / o ultimo endereco que faltou (CR2) | estavel (0 fora de um kernel) |
| `cpu_run_2tasks(v)` | 2031 + v: v passa por um anel com spinlock para uma segunda tarefa na pilha dela, que soma 31 e volta (duas trocas de contexto x 1000 + a resposta) | kernel |
| `cpu_smp_boot_ap(v)` | 1012 + 2 x v quando a CPU 1 inicia (INIT + SIPI pelo APIC local, trampolim de 16 para 64 bits em 0x7000; o AP calcula 2 x v + 12 sob um spinlock), 0 quando ela nao responde a tempo | kernel (`qemu -smp 2`) |
| `port_in8(porta)` / `port_in16(porta)` / `port_in32(porta)` | o byte / word / dword lido da porta de E/S | kernel |
| `port_out8(porta, v)` / `port_out16(porta, v)` / `port_out32(porta, v)` | v, depois de escrever os 8 / 16 / 32 bits baixos na porta | kernel |
| `mmio_volatile_read8(a)` / `mmio_volatile_read16(a)` / `mmio_volatile_read32(a)` / `mmio_volatile_read64(a)` | os 1 / 2 / 4 / 8 bytes no endereco a, little endian, sem sinal exceto a leitura de 64 bits; antes vem um `mfence` | estavel |
| `mmio_volatile_write8(a, v)` / `mmio_volatile_write16(a, v)` / `mmio_volatile_write32(a, v)` / `mmio_volatile_write64(a, v)` | v, depois de gravar os 1 / 2 / 4 / 8 bytes baixos em a, e entao `mfence`; um endereco em 32768..458751 (o texto do kernel) nao e escrito: um literal e o erro [K0005] dentro de uma funcao, um calculado e ignorado | estavel |
| `mem_set(a, byte, n)` | n, depois de escrever os 8 bits baixos de byte em n bytes a partir de a (nada quando n <= 0) | estavel |
| `mem_copy(dst, src, n)` | n, depois de copiar n bytes para frente, um por vez (nada quando n <= 0) | estavel |
| `mem_crc64(a, n)` | o hash FNV-1a de 64 bits dos n bytes em a, como int com sinal (nao e um CRC) | estavel |
| `atomic_xadd64(a, d)` | o valor antigo da palavra de 64 bits em a, depois de somar d a ela atomicamente (`lock xadd`) | estavel |
| `spinlock_acquire(a)` / `spinlock_release(a)` | 1, depois de pegar (laco de `xchg` com `pause`) / soltar (grava 0) a palavra de trava em a | estavel |
| `krn_slot_write(i, v)` / `krn_slot_read(i)` | v / o valor guardado no slot i mod 1024 (0 quando nunca escrito) de uma tabela que nao usa heap | estavel, veja a nota |
| `hw_scratch_addr()` | o endereco da area de rascunho de 8 KiB por tras dos slots | estavel |
| `static_arena_addr()` / `static_arena_cap()` | o endereco / o tamanho (65536) de uma area estatica zerada de 64 KiB | estavel |
| `vga_puts(linha, col, attr, s)` | 1, depois de escrever s com a cor attr na tela de texto 80x25 em 0xB8000 | kernel |
| `vga_fill_row(linha, attr, ch)` | 1, depois de preencher uma linha com o caractere ch | kernel |
| `vga_scroll_up(topo, fim, attr)` | 1, depois de subir uma linha as linhas topo+1..fim e limpar a linha fim | kernel |
| `vga_set_cursor(linha, col)` | 1, depois de mover o cursor de hardware (portas CRT 0x3D4 / 0x3D5) | kernel |
| `sys_call(nr, a1, a2, a3, a4, a5)` | a chamada de sistema nr com os numeros do Linux x86-64 (sexto argumento 0); a resposta crua, -errno na falha (-38 para um numero desconhecido); no Windows o runtime responde aos mesmos numeros; um argumento nao inteiro para (`lume: type error: this needs an integer`); em codigo de runtime `--raw` e um intrinseco sobre palavras cruas | estavel, nao num kernel |

Notas: os slots de `krn_slot_write` / `krn_slot_read` dividem a area de rascunho que o proprio runtime usa nos builtins de espera,
processos, rede e SIMD, entao num programa hospedado so os slots 160..1023 guardam o valor atraves dessas chamadas
(um slot baixo pode ser sobrescrito, e le-lo depois pode parar o programa). Portas de interrupcao, pilhas de tarefa
e a caixa de correio SMP ficam em enderecos fisicos baixos e fixos da imagem do kernel. A partida do kernel programa
a COM1 para o `print`, e um kernel termina pela porta isa-debug-exit 0xF4 e `cli; hlt`.

```lume
let b = buf_new(24)
let a = buf_addr(b)
print (unsafe mem_set(a, 65, 3))
print (unsafe mem_copy(a + 8, a, 3))
print buf_to_str(b, 8, 3)
print (unsafe atomic_xadd64(a + 16, 5))
print (unsafe atomic_xadd64(a + 16, 2))
print (unsafe mmio_volatile_read8(a + 16))
print krn_slot_write(1000, 42)
print krn_slot_read(1000)
print static_arena_cap()
```
```output
3
3
AAA
0
5
7
42
42
65536
```

## 8. Contratos

`requires` / `ensures` depois dos parametros; `lume prove` prova o que consegue, o resto e conferido em tempo de
execucao (a violacao para o programa, exit 3). `result` e o valor devolvido, `old(x)` o valor na entrada.

```lume
fn half(x) requires x >= 0 ensures result >= 0 = x / 2
print half(10)
```
```output
5
```

Contratos dos builtins: o provador sabe o que alguns builtins devolvem, quando o resultado da chamada tem nome num
`let` ou e o resultado da funcao: `buf_bits_write(b, p, v, n)` e `p + n` ou `-1`; `buf_get(b, i)` e 0..255 (um
indice fora do buffer para o programa); `buf_len(b)` e `count(s)` sao >= 0; `buf_sad*` / `buf_satd*` sao >= -1;
`buf_h264_quant4x4` e -1..16. Uma clausula que o provador prova nao pode ela mesma parar o programa: `p + n` pode
estourar, entao limite p e n no `requires`.

Uma lei pode ter `requires` e `where` nos parametros; sao assumidos na prova. So uma funcao que se mostra pura e matematica
numa prova: a chamada de uma funcao de estado, ou de uma que altera o seu buffer, e um valor novo em cada lugar em que e
escrita (`next() == next()` e `runtime_checked`), e `x - x == 0` sobre f64 nao e provado.

```lume
fn put3(b: buf, p: int, v: int) -> int
    requires p >= 0 and p <= 1000000000
    ensures result == p + 3 or result == 0 - 1
    = buf_bits_write(b, p, v, 3)
print put3(buf_new(4), 0, 5)
```
```output
3
```

## 9. Convencoes e nomes reservados

Palavras reservadas (completa; nenhuma nomeia variavel, parametro ou funcao, [P0002]): `if then else let in var mut match
not own with spawn do defer errdefer comptime quote splice scope shard fn`. Palavras como `type law effect handle and or
true false` tem significado onde a gramatica as espera e sao nomes comuns no resto. Nome com inicial
maiuscula e construtor. Os prefixos `__rt_` / `__lume_` nao podem nomear funcao ([R0201]); o nome de um builtin pode (passa a ser a sua funcao nesse arquivo e nos que dao `use` nele).
`ct_` no inicio do nome de uma funcao torna os parametros segredos ([C0009] num desvio sobre eles); parametros
`secret` / `secret_*` sao segredos em qualquer funcao. Funcoes `test_*` sao as que o `lume test` roda. Um
comentario `## Deprecated: <mensagem>` logo acima de uma funcao a marca: uma chamada de outro modulo avisa [W0005]
com a mensagem, e ela continua funcionando por pelo menos uma versao MINOR inteira (versoes, obsolescencia e a linha
de suporte longo: `docs/STABILITY.md`). `grad`,
`value_and_grad`, `jvp`, `vjp` sao operadores de autodiff. Um nome definido em dois modulos e usado sem qualificar onde ambos sao visiveis e um erro [W0003].

## 10. Limites conhecidos

Tamanhos medidos (Windows, 2026.52.9; um computador de escritorio):

- O tempo de compilar uma funcao cresce com o tamanho dela, seja o que for que ela tenha: 40 `match` com `?` nos ramos, 80 `?` um depois do outro, 32 numa so
  expressao, 64 lacos com `push` somam cada um uma parte de segundo (`tests/regress/lumeforge/many_tries.src` garante isso).
- Chamadas dentro de chamadas: 60 milhoes de niveis numa funcao de um numero (4 GiB de pilha para todo programa; `stack_limit` de std/sysinfo muda). Numa pagina do navegador, cerca de 8 000.
- `std/persist` guarda a tabela inteira na memoria. 100 000 linhas de 3 colunas: 2,3 s para gravar numa mudanca, 1,1 s para abrir, 103 MiB; uma chave e lida em
  14 us e a mudanca de uma linha leva 3 ms com um programa gravando, com 1 000 linhas e com 100 000. Para mais linhas do que isso use `std/disktable`:
  10 milhoes de linhas (um Mac com um i7-6820HQ, 164 MiB de memoria) abrem em 1 ms, uma chave e lida em 0,2 ms, a mudanca de uma linha leva 5 ms; grava-las levou 22 minutos, em mudancas de 100 000.
- Um decimal tem 18 digitos, um int 64 bits: alem disso o programa para ([W0023] para um decimal longo num produto).
- Um texto ou buffer pode ocupar toda a memoria que ha; `LUME_HEAP_CAP=2G` da um limite a um processo.

O que nao ha:

- O runtime tem uma thread so.
- Uma thread por vez executa codigo Lume. Um callback que C faz em outra thread roda enquanto a thread principal esta dentro de uma
  funcao de C ou numa chamada que espera; um laco que espera um callback chama `os_sleep_ms`. Um texto que uma funcao exportada
  devolve a C vale ate o C devolve-lo com `lume_text_free(p)` (toda biblioteca que devolve texto exporta essa funcao e `lume_texts_free()`; um chamador que nunca libera faz a biblioteca crescer). Uma falha apanhada por `try` pode
  sair de uma chamada de C; a limpeza do proprio C nao roda.
- A regra de um so dono que altera um buffer nao ve: dois lugares sem nome, ambos dentro de valores maiores, dados a uma funcao
  que altera um buffer no fundo de um parametro e usa outro no fundo de outro; uma funcao com mais de 12 partes. Dois buffers
  escolhidos quando o programa roda e guardados sob nomes sao comparados quando ele roda.
- O coletor le a pilha palavra por palavra (ainda sem mapas de pilha): uma palavra ali que parece um endereco mantem um objeto.
  O passo de uma coleta em pedacos que le as raizes nao e cortado, entao `LUME_GC_PAUSE_MS` pode ser ultrapassado.
- Arquivos, sockets, conexoes e bancos de dados sao numeros, nao recursos: um que nunca e fechado nao e acusado.
- A imagem UEFI de um kernel e iniciada pelo OVMF sob QEMU nos testes de Lume; hardware real e Secure Boot nao foram tentados.
- `lume build --incremental` constroi inteiro, e avisa, quando um modulo tem limpezas ou dois modulos tem valores de funcao.
- Nenhuma bateria rodou esta versao em nenhum sistema; cada texto acima diz onde os seus testes rodaram.
- `std/sse`, `std/evloop` e as respostas de `std/http` lidas aos pedacos nao foram executados no macOS.
- No maximo 6 parametros no codigo `--raw` do runtime; funcoes comuns aceitam qualquer numero.
- Listas e registros literais constantes (tambem os aninhados) sao dados estaticos compartilhados: nunca sao alterados (valores Lume sao
  imutaveis).
- O achatamento de registros inlineia funcoes pequenas; `LUME_FL=off` desliga (para medir alocacao ou ler o
  formato das chamadas no assembly).
- O macOS em Intel (x86_64) roda o toolchain nativo: programas, dylibs e objetos Mach-O, FFI C pelo dyld, Swift por
  um `.modulemap` gerado; o Apple Silicon (AArch64) cobre so o nucleo verificado (write / exit); `winsys` existe so
  no Windows. `lume build` assina o executavel macOS ad hoc (`codesign -s -`, identificador `lume`;
  `LUME_CODESIGN=0` o deixa sem assinatura) e `lume build -g` guarda nele DWARF v4 para lldb, atos e dwarfdump. Uma biblioteca
  (`-o libNOME.so`, um MH_DYLIB) tambem grava libNOME.h, libNOME.modulemap e libNOME.swift (`enum Lume`: uma static
  func por export C sobre Int / Double / Float / String) para `swiftc main.swift libNOME.swift -Xcc -fmodule-map-file=libNOME.modulemap -L .`.

## 11. Mudou nesta versao

Qual entrega uma instalacao e: `lume --version` mostra `lume 1.3.0 (edition 2026)` e, numa instalacao, uma segunda linha `delivery 2026.51.27 (41b4e212), channel daily` (a versao do deposito cujo DELIVERY.txt e este, o hash, os canais que a nomeiam; so o hash quando nenhuma versao e conhecida; sem segunda linha numa arvore de fontes). `lume version --json` da os campos `version`, `edition`, `delivery`, `release`, `release_from` (store ou docs), `channels`, `prefix`.
Esta e a 2026.51.28. `docs/what-may-break.md` lista toda mudanca que pode recusar ou mudar um programa que funcionava; o CHANGELOG.md lista o resto.
Mudou na 2026.51.29, um dono do buffer e emprestimos: um elemento de uma lista escrita no lugar e um nome do buffer (`[b]`, `([b])[0]`); um valor funcao chamado onde e escrito (`(fn(x) => ..)(b)`) e os bracos e a resposta de `with handler` sao seguidos como qualquer chamada; `r[i] = v` por um `borrow` ou um `&` de um buffer e [O0014]; um parametro `mut` empresta o argumento de forma mutavel, com ou sem `mut` na chamada, e dois `mut x` numa chamada sao vistos dentro de registros, construtores e listas ([O0011]); uma funcao que responde o seu parametro `mut` responde um emprestimo mutavel, e `x = v` enquanto um emprestimo de x ainda e usado e [O0013]. No nivel de cima `let c = b` e um segundo nome do buffer, como numa funcao ([O0013] quando c e usado depois de uma mudanca por b). Um valor funcao chamado pelo nome do seu `let` e julgado pelo que ele mesmo faz: outro do programa que guarda o argumento, ou um handler, nao torna mais `f(&b)` um [O0020].
Mudou na 2026.51.29, contratos: o contrato de uma funcao que so chama a si mesma e recusado ([V0006]); uma lei verdadeira por casos dos proprios testes e `vacuous` ([W0008]); as outras linhas de uma funcao recusada dizem `refused_empty`; um metodo de um `impl` e nomeado como foi escrito; o `lume verify-cert` sem o fonte recusa um contrato cujo termo nao afirma o `ensures` em nenhum caminho ([K0023]) e nao da `Lume Verified` a uma lei cujo termo comeca por um teste que nunca vale.
Entrou na 2026.51.27: o tipo `secret[T]` e seus nove builtins ([C0013]); arenas, guardas de lock e lugares de lane como recursos; a regra de regioes das arenas ([O0020]); coletas em pedacos (`LUME_GC_PAUSE_MS`, `gc_pause_limit`); `[permissions]` para o codigo nao seguro de uma dependencia ([E0220], [W0020]); verificacoes retiradas onde o nucleo de certificados as provou (`LUME_PF`, `--profile release|ship`); `@stack_bound` em AArch64 e RISC-V; registros e listas fixas no quadro de codigo `@no_alloc`; a imagem UEFI de um kernel (ainda nao iniciada por um firmware); `lume package user`, `lume self update --from <pacote>`; `lume verify <pasta>`; HTTP/2 e gzip / deflate nos fluxos, `inflate_stream`, `tls_alpn`; `win_com_start`; `buf_bgra_fill`, `buf_bgra_cover`, `buf_bgra_over`; `LUME_CHECK_KEEP`.
Mais da 2026.51.27 (nomes, recursos, provas, certificados, builds):
Nomes. Um nome que comeca com `__` e [P0002] em todo arquivo, fora os nomes que um modulo pode pedir ao compilador. `__lume_try_begin()`, `__lume_p_vpack`, `__lume_p_vunpack`, `__lume_p_cotop`, `os_fork()`, `cpu_cli`, `cpu_sti`, `cpu_hlt`, `cpu_read_cr3`, `cpu_trigger_irq32`, `cpu_wait_timer_irq` e `vga_set_cursor` pedem `unsafe` ([E0201]); `__lume_p_tbody(f)` e a forma segura de um try, e `lume fix --unsafe ARQUIVO` escreve a palavra. Uma funcao com o nome de um rotulo do runtime e [R0201] ja no `lume check`; `_start` so um kernel escreve.
Recursos. `drop(x)` de um tipo recurso sem `impl Drop` e [O0004], e um uso depois de `drop(x)` e [O0001]. Um parametro `own` que recebe um recurso tem tipo recurso. Um tipo registro escrito no parametro (`own r: {a: H, b: H}`) e seguido campo a campo. O que e lido por uma guarda, uma cell ou um campo de um recurso (`let v = g.get()`) e parte dele e vai junto; com um tipo simples escrito (`let v: int = g.get()`) e uma copia e continua valendo. Um recurso nunca e copiado nem guardado em rc, arc, cell, promise, lista, array ou mapa; um tipo com campo recurso e um tipo recurso. Um recurso so atravessa um canal com `ch.send(own h)` ([S0001]). Um emprestimo de um local e seguido por campos, padroes, indices, closures e handlers ([O0020]). O trabalhador de `lane_open`, `lane_all` e `par_pool` nao guarda rc, cell, signal nem endereco.
Enderecos e C. Um endereco e um numero: nao mantem o buffer vivo, e uma funcao nao pode responder nem guardar o endereco de um buffer que so ela segura ([R0207]): mantenha o buffer no mesmo registro. Um texto que uma funcao exportada devolve ao C continua valido ate `extern_text_free(addr)` ou `extern_texts_free()`; `extern_text_keep(s)` da esse endereco e `extern_texts_held()` conta quantos ha. Quem chama em C libera com `void lume_text_free(const char*)` (um texto) ou `void lume_texts_free(void)` (todos), que toda biblioteca que devolve texto exporta e o cabecalho C declara; um endereco que a biblioteca nao deu, ou ja liberado, e ignorado. Uma biblioteca cujos textos nunca sao liberados cresce a cada texto: acompanhe `extern_texts_held()`. Um endereco que passa por uma funcao de pura aritmetica (`fn off(p) = p + 4`) continua sendo um endereco, e uma funcao auxiliar que guarda o endereco do seu parametro numa celula, lista ou array e vista na chamada ([R0207]). O que vai para uma tarefa. O que um valor e (um rc, um recurso, um lugar deste processo) acompanha o valor pelas chamadas: por um parametro sem tipo, e para fora de uma funcao que o cria ou responde, por quantas chamadas houver no meio ([S0001]). Onde o compilador nao consegue acompanhar um valor ele recusa e diz o parametro cujo tipo deve ser escrito. Fork. `(unsafe os_fork())` faz uma copia do processo: o filho termina com `os_exit(..)` e nunca volta para o codigo do pai, cujas limpezas e recursos sao do pai; `lume fix --unsafe` escreve a palavra e diz a regra. `par for`, `shard`, std/lane, std/par, std/process, std/supervise e `httpd` nao precisam de `unsafe`.
Contratos. Um contrato cujo `requires` nunca vale, ou uma lei que supoe o que nunca vale, e recusado ([V0006]; [K0023] num certificado); um `ensures` que nao diz nada e o aviso [W0008]. Uma funcao com `requires` e sem `ensures` nao tem obrigacao propria. `@model` acima de `fn f(x: T) -> V` faz de f o valor matematico de T, e `model(x)` em `requires`, `ensures` e `law` e esse valor ([V0020] a [V0024]); o build nao gera codigo para um modelo. Em um `ensures`, `fs_read_file(p)` e o arquivo no retorno e `old(fs_read_file(p))` o arquivo na chamada (axiomas FS1 a FS8).
Provas. Uma lei provada, e o contrato provado de uma funcao, vira fato para as leis declaradas depois: declare o lema antes. O `lume certify` diz qual em `uses`, e o `lume verify-cert --check-source` refaz a prova ([K0024]); `LUME_LAW_USE=off` desliga. Uma `total fn` so e aceita quando toda chamada alcancavel e vista e termina ([A0002]); `@bound(cycles: N)` e recusado quando o custo nao tem limite, qualquer que seja o numero ([V0002]).
Certificados. O `lume certify` lista em que o resultado se apoia: `assumed` e `assumed_count` (funcoes de C, `unsafe`, builtins, obrigacoes nao provadas, orcamentos de ciclos), e o selo e `Lume Verified (N assumed: see assumed)` com a marca; `lume certify --assumed ARQUIVO` imprime a lista em texto e o `lume verify` imprime `[N assumed]`. O `lume verify-cert --check-source` recusa um certificado que esconde um deles ([K0018] a [K0022], [K0026], [K0027]). Desde 2026.51.29 a lista traz tambem o que o compilador insere sozinho (`by: expansion`), fica dentro do hash do certificado (`hash_version` 2; um certificado antigo e recusado, [K0025]: faca-o de novo) com a versao e a entrega da Lume, `--tv` traz os fatos do cheque de traducao, e `--outside` roda os juizes de formal/lean (Lean 4.14.0, achado por LUME_LEAN ou pelo PATH; sem ele a resposta diz `not run (no Lean)`, nunca aprovado).
Builds. Um build release diz em uma linha em quantos lugares o otimizador deixou uma forma mais lenta; `--report` lista cada funcao, o lugar, o passo e o motivo, e `--report-json` escreve o mesmo em JSON. `--check-passes` confere o resultado de cada passo com um verificador que nao usa o passo ([C0014]; `--on-refused keep`); custa 4 a 5 vezes o tempo de compilacao. `--target x86_64-uefi-pe` escreve a imagem UEFI de um kernel com um carregador escrito em Lume; o OVMF sob QEMU a inicia nos testes da Lume (`scripts/uefi_boot_selftest.src`); hardware real e Secure Boot nao foram tentados, e sob UEFI nao ha tela de texto em 0xB8000.
Textos e comandos. Um texto tem os escapes `\n \t \r \b \f \0 \xHH` e a barra invertida, as aspas, o cifrao e as chaves escapados; nao existe `\u`: escreva os bytes ou o proprio caractere; um escape errado e [L0002] com arquivo, linha e coluna, tanto no `lume check` e no `lume build` quanto no `lume fmt` (o fmt nao altera um arquivo assim). `lume run ARQUIVO [args] -- [args]`: depois de `--` toda palavra e do programa, e o proprio `--` nao e argumento. `lume debug ARQUIVO -- [args]` e igual. `lume test ARQUIVO... -- [args]` entrega as palavras a cada programa de teste da rodada (de `os_arg_at(1)` em diante), tambem com `--jobs`, `--together`, `--changed` e `--watch`; o driver nao le nenhuma delas. `lume debug --replay ARQUIVO -- [args]` entrega as palavras ao programa que e reexecutado, e um editor as entrega no campo `args` do pedido de launch (`lume debug --dap`). `lume pkg publish|install [dir] -- [args]` e `lume evolve apply|grow BUNDLE -- [args]` entregam as palavras ao `lume test` que iniciam para cada arquivo. `lume test ARQUIVO` do seu projeto roda os testes do ARQUIVO e dos seus modulos; os da biblioteca vem com a toolchain (`lume test <arquivo da biblioteca> --own`). O tipo de uma funcao aceita qualquer tipo no que ela recebe (`fn(list[int]) -> int`), e uma comparacao dentro de uma funcao sem nome e um bool.
Aberto na 2026.51.27: um emprestimo ou um recurso que passa por uma funcao que a regra nao ve (ledger 542); tautologias aritmeticas em lei contam como provadas (563); o HMAC e os hashes de std/hash nao sao de tempo constante na chave (571).
Mudou na 2026.51.27: `arena_destroy(own a)` e o tipo `Arena`; `lane_none(l)`; uma guarda de lock nao devolvida e [O0004]; buffers escolhidos quando o programa roda sao comparados na execucao ou recusados ([O0011], [O0013]); um numero dentro de lista, registro ou array nunca mantem memoria viva; `--target` decide o formato do arquivo em todo sistema; uma funcao com `requires` e sem `ensures` nao tem obrigacao; `lume test` de um kernel nao executa nada no host; std/vault guarda o token em um `secret[str]`.
Na 2026.51.26:
Entrou: blocos `unsafe` e `lume fix --unsafe`; o efeito `global`; `arena_take` e os leitores e escritores de arena; `with alloc = a in corpo`; `buf_wipe`, `text_wipe`; std/sharedmem (`shared_box`, `shared_words`); limpezas que rodam quando um `try` pega uma falha; `mem.turns` e `@stack_bound(N)` para kernels; `http_open` / `http_read`, std/sse, std/evloop; std/uikit, std/uidraw, std/uiraster; construtores que pertencem ao seu modulo (`modulo.Nome`); `MANIFEST.sha256` no pacote de um usuario.
Mudou: uma chamada que le ou escreve em um endereco, chama o sistema ou uma funcao de C e [E0201] fora de `unsafe`; um buffer tem um dono que o muda ([O0011], [O0013], [O0014]); uma funcao com linha de efeitos que toca estado do nivel de cima nomeia `global` ([E0200]); uma lei que toma uma funcao de estado por matematica e `runtime_checked`; `tls_close` zera a conexao; um array tem de 0 a 2^40 lugares.
Saiu na 2026.51.26: a imagem UEFI de um kernel (escrita de novo na 2026.51.27) e um kernel para maquina que nao e x86-64 sao recusados pelo nome (os arquivos gravados antes nao rodavam).

<!-- {% endraw %} -->
