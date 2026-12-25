fn main() {
    // One resource set for both modes, including the dock's PerMonitorV2 DPI
    // settings and Common Controls v6 dependency for Windows shell extensions.
    let windows = tauri_build::WindowsAttributes::new()
        .app_manifest(include_str!("dock.manifest"));
    tauri_build::try_build(tauri_build::Attributes::new().windows_attributes(windows))
        .expect("build AIVAS Dock resources");
}
