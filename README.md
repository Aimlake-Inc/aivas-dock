<img src="assets/brand/aivas-dock.png" alt="AIVAS Dock" width="100">

# AIVAS Dock for Windows

[Download Windows x64 preview 0.1.53](https://github.com/Aimlake-Inc/aivas-dock/releases/download/v0.1.53/AIVAS-Dock-0.1.53-win64.zip) · [Product page](https://app.aimlake.com/free-tools/aivas-dock)

Group apps, preview windows, search with Win+S and customize the dock and menu bar on each display. Free to use without an account.

**Unsigned preview pending Windows testing.** Requires Windows 10 (1903+) or Windows 11 x64 and the Edge WebView2 Runtime for Settings. Extract the entire ZIP before opening AIVAS-Dock.exe. Choose Settings from the dock menu. Keep both support DLLs next to the single executable. The dock hides the taskbar while running. Quit from the menu to restore it. See [setup, privacy and recovery](START-HERE.txt).

The [public use license](LICENSE) covers Aimlake's original contributions. Muelle remains under its [MIT license](third-party/Muelle-MIT.txt).

Based on https://github.com/crafter-station/Muelle at f058a624f616638bbe1261de9f551bf812d78fe8.  Keep upstream package names for lockfile compatibility. Public binaries are renamed together by package.py. Settings runs via the same binary with `--settings`. The configuration paths, taskbar recovery messages, startup registration and hook must use the same product identity.

## Portable release build

From this directory on macOS with stable Rust, pnpm, Python 3, and LLVM MinGW 20261215:

    rustup target add x86_64-pc-windows-gnu
    cargo fetch --locked --target aarch64-apple-darwin --target x86_64-pc-windows-gnu
    (cd apps/settings && pnpm install --frozen-lockfile && pnpm test && pnpm run build)
    cargo test --locked -p muelle-core -p muelle-config
    LLVM_MINGW=/path/to/llvm-mingw bash build-mac.sh
    python3 package.py

Use only the portable packaging path. Upstream installer templates are retained for reference. Automatic updates are disabled pending an Aimlake signing key and feed. Never use upstream release metadata for this fork. AI usage is opt-in. The original wallpapers are fetched by pinned revision. The optional dictionary is separate.

Before stable distribution, sign the executables and DLL with Aimlake's approved signer, rebuild the ZIP and update the download checksum. Verify Windows 10 1903+ and 11 x64 on a clean standard account, including WebView2, multi-display scaling, app grouping and pinning, live previews, search, language, weather permissions, sleep/resume, fullscreen, startup, quitting, crash recovery and taskbar restoration. Compare with the pinned upstream version on the same machine.
