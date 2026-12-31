//! Offers the plugins and the scripts to VISE, which is a PengVIn mod of its own. The two talk over PengVIn's events: VISE says
//! "vise:ready" when it is there, and takes the same offer more than once without harm.

use std::ffi::c_void;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::path::Path;
use std::sync::OnceLock;

use pengvin_mod::events::{EVENT_EXCLUDE_SELF, Events};
use pengvin_mod::{Host, Utf8};

type Init = unsafe extern "C" fn(*const c_void, *mut c_void) -> i32;
type Shutdown = unsafe extern "C" fn(*const c_void);

unsafe extern "C" {
    // ../../plugin/besitz.cpp
    fn vise_plugin_init(host: *const c_void, info: *mut c_void) -> i32;
    fn vise_plugin_shutdown(host: *const c_void);
    // port.cpp
    fn camp_options_init(host: *const c_void, info: *mut c_void) -> i32;
    fn camp_options_shutdown(host: *const c_void);
}

static HOST: OnceLock<Host> = OnceLock::new();

/// A text in JSON.
fn quoted(text: &str) -> String {
    let mut out = String::from("\"");
    for c in text.chars() {
        match c {
            '"' | '\\' => out.extend(['\\', c]),
            c if c < ' ' => out += &format!("\\u{:04x}", c as u32),
            c => out.push(c),
        }
    }
    out + "\""
}

fn plugin(events: &Events, dir: &str, name: &str, init: Init, shutdown: Shutdown) {
    let offer = format!(
        "{{\"name\":{},\"dir\":{},\"init\":\"{:#x}\",\"shutdown\":\"{:#x}\"}}",
        quoted(name),
        quoted(dir),
        init as usize,
        shutdown as usize
    );
    events.emit("vise:register_plugin", &offer, EVENT_EXCLUDE_SELF);
}

fn offer(host: Host) {
    let (events, dir) = (host.events(), host.mod_dir());
    plugin(&events, dir, "Immersive Camping settings", camp_options_init, camp_options_shutdown);
    plugin(&events, dir, "Immersive Camping", vise_plugin_init, vise_plugin_shutdown);
    let scripts = Path::new(dir).join("scripts");
    let scripts = format!("{{\"name\":\"Immersive Camping\",\"dir\":{}}}", quoted(&scripts.to_string_lossy()));
    events.emit("vise:register_scripts", &scripts, EVENT_EXCLUDE_SELF);
}

unsafe extern "C" fn on_ready(_: usize, _: Utf8, _: Utf8) {
    _ = catch_unwind(AssertUnwindSafe(|| HOST.get().copied().map(offer)));
}

pub fn attach(host: Host) -> Result<(), String> {
    if HOST.set(host).is_ok() && host.events().subscribe("vise:ready", on_ready, 0).is_none() {
        return Err("PengVIn's events are not there".to_owned());
    }
    offer(host);
    Ok(())
}

#[cfg(test)]
mod tests {
    #[test]
    fn a_path_survives_json() {
        assert_eq!(super::quoted("/a \"b\"\\c\n"), "\"/a \\\"b\\\"\\\\c\\u000a\"");
    }
}
