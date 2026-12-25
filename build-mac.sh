#!/bin/bash
set -eu
export PATH="${LLVM_MINGW:?Set LLVM_MINGW to the LLVM MinGW directory}/bin:$PATH"
export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER="$PWD/llvm-link.sh"
export CC_x86_64_pc_windows_gnu=x86_64-w64-mingw32-clang AR_x86_64_pc_windows_gnu=llvm-ar
export CXX_x86_64_pc_windows_gnu=x86_64-w64-mingw32-clang++
export RC=x86_64-w64-mingw32-windres WINDRES=x86_64-w64-mingw32-windres
export CARGO_PROFILE_RELEASE_LTO=false CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16
cargo build --offline --locked --release --target x86_64-pc-windows-gnu -p muelle -p muelle-settings -p muelle-hook
