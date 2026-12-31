# Immersive Camping for PengVIn

The same mod for PengVIn, the native Linux build. The scripts and `plugin/besitz.cpp` are the ones of the Windows version, there is no second copy of anything.

| | |
|---|---|
| `src/port.cpp` | builds `../plugin/besitz.cpp` for Linux; `../plugin/port.h` has the few lines that differ between the two systems |
| `src/vise.rs` | hands the plugin and the folder `scripts` to VISE |
| `src/settings.rs`, `page.rs`, `menu.rs` | the settings and their page |
| `vendor/` | the interfaces of PengVIn's mods and of VISE (both MIT) |
| `package.sh` | builds everything and makes the zip |

**How the settings reach the scripts:** `scripts/lib/camp_life_options.luau` asks with the event `camp_life:options`, the library answers with `camp_life:options_say`, and says it again when something is changed. On Windows nobody answers, and everything is as it always was.

**Build it:** `./package.sh` (Rust, a C++20 compiler and `zip`). The version is the one in `scripts/immersive_camping.luau`. Tests: `cargo test`.

**Releases:** `.github/workflows/pengvin.yml` builds the zip from the tag of every release you publish and adds it to the release, also when you made the release by hand. There is nothing to do for it. It can also be started by hand, for a release that is already there.

**Not in it:** the update page in the catalog (`plugin/update.cpp`). It would load the files of the Windows version.
