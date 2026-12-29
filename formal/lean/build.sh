#!/bin/bash
# build.sh [FOLDER] : makes the .olean files of the certifier, and the prover as machine code (libLume.so), in FOLDER (here when none is given).
# Needs Lean 4.14.0 and nothing else: LEAN_BIN is the folder with `lean` and `leanc`; when it is not set, the one of `lean` on the PATH.
# About 20 to 40 minutes, and 8 GB of memory. The .olean, .c, .o and .so files are made, not kept: they do not go in the repository.
set -e; cd "$(dirname "$0")"; O=${1:-.}; mkdir -p "$O"; B=${LEAN_BIN:-$(dirname "$(readlink -f "$(command -v lean)")")}
"$B/lean" --version | grep -q 'version 4.14.0' || { echo "Lean 4.14.0 is needed"; exit 1; }
ulimit -s 1000000 2>/dev/null || ulimit -s unlimited; export LEAN_PATH="$O"
for m in LumeLang LumeCert LumeAsm LumeSource LumeFollow LumeData; do echo "$m"; "$B/lean" --tstack=500000 -o "$O/$m.olean" -c "$O/$m.c" $m.lean; done
for m in LumeLang LumeCert LumeAsm LumeSource LumeFollow LumeData; do o=-O1; case $m in LumeFollow|LumeData) o=-O0;; esac; "$B/leanc" -c -fPIC $o -DLEAN_EXPORTING -o "$O/$m.o" "$O/$m.c"; done
"$B/leanc" -shared -o "$O/libLume.so" "$O"/Lume{Lang,Cert,Asm,Source,Follow,Data}.o
printf 'import LumeData\nopen LumeData in\n#lume_data\n' > "$O/Run.lean"; echo BUILT
