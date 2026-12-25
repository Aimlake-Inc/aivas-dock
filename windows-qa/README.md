# AIVAS Dock release checks

Pending Windows execution. Use clean test snapshots for Windows 10 22H2 and Windows 11 x64 with Explorer, WebView2, and a standard test account. Never run two taskbar replacements together. Compare with Muelle f058a624f616638bbe1261de9f551bf812d78fe8 on identical hardware. No production credentials. Respect Windows security warnings.

Run Compare-Docks.ps1 separately on each fresh snapshot with -Product AIVAS or -Product Muelle and -Folder pointing to the corresponding extracted application folder. Save each JSON result before rolling back. A successful smoke test checks window creation, responsiveness, exit and restoration only. It cannot certify rendering quality or all features.

For each OS, record observed outcomes for both apps, capture any differences and stop release on missing features or crashes.

- Five cold starts on the same hardware. Compare median launch times, idle working set, idle CPU and visible animation smoothness.
- App pin, group, reorder, unpin, file drop, jump list, restart and persistence. Test Unicode paths.
- Compare window previews, minimize and restore, Genie animation, full screen, desktop switch and sleep/resume.
- Verify left, right and bottom dock, glass, intelligent hiding and menu bar on two displays at 100% and 150% scaling.
- Check English and Bengali settings, Win+S search, temporary shelf, clock, media, weather with location denied and optional usage disabled.
- Test original taskbar visible and auto-hidden. Check normal quit, watchdog recovery after unexpected exit, manual restore and restart. Confirm startup and desktop settings restored on removal.
- AIVAS intentionally uses manual updates and opt-in usage. Check no upstream updater, profile migration or access to real accounts.
- Validate signature, Windows security scan and SHA-256 on the final exact ZIP. Recheck the staged download before publication.
