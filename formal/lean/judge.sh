#!/bin/bash
# judge.sh APP.src APP.s [f,g,..] [SECONDS] : the machine code of a program, or of some of its functions, held against its source. After build.sh.
# APP.src is the one text of all its modules (`.bundled.src`), APP.s what `lumec` made of that text. Exit 0 only when every function asked for is proven.
# LUME_LIB=library_1.3.src gives the text of the library, for functions that use it; LUME_NUMBERS=1 asks only for values that are numbers where no type is written.
# A large program asked for whole takes hours: name the functions.
[ $# -ge 2 ] || { sed -n 2,6p "$0"; exit 2; }
H="$(cd "$(dirname "$0")" && pwd)"; O=${LUME_BUILT:-$H}; B=${LEAN_BIN:-$(dirname "$(readlink -f "$(command -v lean)")")}
ulimit -s 1000000 2>/dev/null || ulimit -s unlimited
export LUME_SRC="$1" LUME_ASM="$2" LUME_SECONDS="${4:-120}" LEAN_PATH="$O" LUME_LIB="${LUME_LIB:-$H/library_1.3.src}"; [ -n "$3" ] && export LUME_ONLY="$3"
exec "$B/lean" --tstack=500000 -Dinterpreter.prefer_native=true --load-dynlib="$O/libLume.so" "$O/Run.lean"
