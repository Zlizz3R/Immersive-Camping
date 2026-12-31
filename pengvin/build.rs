//! Compiles the plugin (../plugin/besitz.cpp, the same source as besitz.asi) into the library.

use std::path::PathBuf;

fn main() {
    for path in ["src/port.cpp", "../plugin/besitz.cpp", "../plugin/port.h", "vendor/vise", "vendor/pengvin-mod/include"] {
        println!("cargo::rerun-if-changed={path}");
    }
    let root = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR"));
    let top = root.parent().expect("the repository");
    cc::Build::new()
        .cpp(true)
        .std("c++20")
        .files(["src/port.cpp", "../plugin/besitz.cpp"])
        .includes(["vendor/vise", "vendor/pengvin-mod/include"])
        .flag("-fvisibility=hidden")
        .flag("-fno-gnu-unique")
        .flag("-fno-omit-frame-pointer")
        .flag("-Wall")
        .flag("-Wextra")
        .flag(format!("-ffile-prefix-map={}=.", top.display()))
        .compile("camp_plugin");
    println!("cargo::rustc-cdylib-link-arg=-Wl,-z,defs");
}
