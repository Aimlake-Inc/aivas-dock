#!/bin/bash
args=()
for arg in "$@"; do
 case "$arg" in
 -lgcc|-lgcc_eh|-nodefaultlibs) ;;
 *) args+=("$arg");;
 esac
done
exec x86_64-w64-mingw32-clang -static "${args[@]}"
