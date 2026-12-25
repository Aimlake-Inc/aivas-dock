//! How other AIVAS Dock processes talk to the running dock.

use windows::{
    Win32::{
        Foundation::{LPARAM, WPARAM},
        UI::WindowsAndMessaging::{
            FindWindowW, PostMessageW, RegisterWindowMessageW, SPI_SETDESKWALLPAPER,
            WM_SETTINGCHANGE,
        },
    },
    core::{PCWSTR, w},
};

pub const DOCK_WINDOW_CLASS: PCWSTR = w!("AivasDockWindow");
/// Name of the registered window message meaning "the configuration file changed".
pub const CONFIG_CHANGED: PCWSTR = w!("AIVAS Dock.ConfigChanged");
/// A direct selection in Settings requests a finite preview after reloading.
pub const PREVIEW_MASCOT: usize = 1;
/// `true` if a dock is running in this session.
#[must_use]
pub fn is_running() -> bool {
    // SAFETY: Read-only window lookup.
    unsafe { FindWindowW(DOCK_WINDOW_CLASS, None).is_ok() }
}

/// Tells the dock, if it is running, to reload its configuration. The message triggers an immediate reload.
pub fn notify_config_changed() {
    notify_config_changed_with_preview(false);
}

/// Like `notify_config_changed`, with an explicit selection preview. No
/// character or pointer crosses processes; the saved config stays authoritative.
pub fn notify_config_changed_with_preview(preview_mascot: bool) {
    // SAFETY: Looks up a window and posts a message without associated data.
    unsafe {
        if let Ok(dock) = FindWindowW(DOCK_WINDOW_CLASS, None) {
            let message = RegisterWindowMessageW(CONFIG_CHANGED);
            let _ = PostMessageW(
                Some(dock),
                message,
                WPARAM(if preview_mascot { PREVIEW_MASCOT } else { 0 }),
                LPARAM(0),
            );
        }
    }
}

/// Refreshes AIVAS Dock's backdrop after a successful wallpaper change. Posting
/// only to our window neither waits for nor wakes unrelated applications.
pub fn notify_wallpaper_changed() {
    // SAFETY: No pointers or borrowed data cross the process boundary.
    unsafe {
        if let Ok(dock) = FindWindowW(DOCK_WINDOW_CLASS, None) {
            let _ = PostMessageW(
                Some(dock),
                WM_SETTINGCHANGE,
                WPARAM(SPI_SETDESKWALLPAPER.0 as usize),
                LPARAM(0),
            );
        }
    }
}

/// Settings calls this on a blocking worker, after releasing the file lock.
/// A queued message alone does not guarantee the dock was free to apply it.
pub fn apply_and_confirm(preview: bool) -> bool {
    use windows::Win32::UI::WindowsAndMessaging::{
        SendMessageTimeoutW, SMTO_ABORTIFHUNG, SMTO_ERRORONEXIT,
    };
    // SAFETY: Registered messages carry only an integer. The result pointer
    // is local and valid throughout the bounded call.
    unsafe {
        let message = RegisterWindowMessageW(CONFIG_CHANGED);
        if message == 0 { return false; }
        for delay in [0, 50, 150] {
            std::thread::sleep(std::time::Duration::from_millis(delay));
            if let Ok(dock) = FindWindowW(DOCK_WINDOW_CLASS, None) {
                let mut reply = 0;
                let sent = SendMessageTimeoutW(
                    dock, message, WPARAM(if preview { PREVIEW_MASCOT } else { 0 }),
                    LPARAM(0), SMTO_ABORTIFHUNG | SMTO_ERRORONEXIT, 750, Some(&mut reply),
                );
                if sent.0 != 0 && reply == 1 { return true; }
            }
        }
    }
    // Also let a temporarily busy dock consume a normal queued event.
    notify_config_changed_with_preview(preview);
    false
}
