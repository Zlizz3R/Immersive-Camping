//! Immersive Camping on PengVIn. The mod itself is `../scripts`, run by VISE, and `../plugin/besitz.cpp`, built into this library;
//! here are the settings and how the player gets to them.

mod menu;
mod page;
mod settings;
mod vise;

use std::ffi::c_void;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicU32, Ordering};
use std::sync::{Mutex, MutexGuard, OnceLock, PoisonError};

use menu::Menu;
use page::{Nav, Page};
use pengvin_mod::config::ConfigId;
use pengvin_mod::input as inp;
use pengvin_mod::overlay::Overlay;
use pengvin_mod::{Host, LogLevel, NativeMod, declare_mod};
use settings::*;

/// The title build the plugin's addresses belong to (1.0.2.1).
const BUILD: u32 = 1_794_606_036;
/// The title's pause state: 0 = running, 1 = pause menu or phone.
const PAUSED: usize = 0x0744_6278;
/// PengVIn's page counts as left once it was not seen for this many ticks: now and then its list is
/// caught half built.
const LEFT: u32 = 5;

unsafe extern "C" {
    // port.cpp
    fn camp_set_host(host: *const c_void);
    fn camp_options_changed();
}

/// The settings as the scripts hear them, for `camp_options`.
static OPTIONS: Mutex<String> = Mutex::new(String::new());

/// port.cpp asks for this on the scripts' thread. Returns the length, written only if there is room.
#[unsafe(no_mangle)]
extern "C" fn camp_options(out: *mut u8, room: usize) -> usize {
    let text = lock(&OPTIONS);
    if text.len() <= room {
        // SAFETY: port.cpp's own buffer of `room` bytes.
        unsafe { out.copy_from_nonoverlapping(text.as_ptr(), text.len()) };
    }
    text.len()
}

fn tell_scripts(s: &Settings) {
    *lock(&OPTIONS) = s.json();
    // SAFETY: only sets an atomic flag.
    unsafe { camp_options_changed() };
}

struct Camping {
    host: Host,
    settings: Mutex<Settings>,
    /// The settings that are on PengVIn's page, by the id it gave them.
    shown: Mutex<Vec<(ConfigId, usize)>>,
    /// All ids on that page, buttons included, so it can be recognised.
    ids: Mutex<Vec<ConfigId>>,
    /// Where PengVIn keeps what its menu shows, if this build is known.
    menu: Option<Menu>,
    /// PengVIn's page has every setting this time, and there is no window.
    compatible: OnceLock<bool>,
    page: Mutex<Page>,
    /// Ticks since PengVIn's page was last seen.
    away: AtomicU32,
    /// The player closed the window while still on the mod's page.
    dismissed: AtomicBool,
    failed: AtomicBool,
}

/// So 0.1 does not become 0.10000000149.
fn wide(v: f32) -> f64 {
    (f64::from(v) * 1000.0).round() / 1000.0
}

fn lock<T>(m: &Mutex<T>) -> MutexGuard<'_, T> {
    m.lock().unwrap_or_else(PoisonError::into_inner)
}

impl Camping {
    fn log(&self, level: LogLevel, msg: &str) {
        self.host.log(level, &format!("[Immersive Camping] {msg}"));
    }

    fn set(&self) -> Settings {
        *lock(&self.settings)
    }

    fn save(&self) {
        let on_page = self.compatible.get() == Some(&true);
        if let Err(why) = self.set().save(Path::new(self.host.data_dir()), on_page) {
            self.log(LogLevel::Warn, &format!("can't save the settings: {why}"));
        }
    }

    fn edit(&self, edit: impl FnOnce(&mut Settings)) {
        let (old, new) = {
            let mut s = lock(&self.settings);
            let old = *s;
            edit(&mut s);
            (old, *s)
        };
        if new == old {
            return;
        }
        if new.on(MENU) != old.on(MENU) {
            self.host.toast("Settings menu changes the next time the game starts.", 6_000);
        }
        for i in (0..FIELDS.len()).filter(|i| new.get(*i) != old.get(*i)) {
            self.show_in_config(i);
        }
        self.save();
        tell_scripts(&new);
    }

    /// Puts a setting on PengVIn's own page and notes its id. PengVIn resets it to what is
    /// registered here, so that is always the default; what was saved follows once all are there.
    fn register_field(&self, i: usize) -> Result<ConfigId, String> {
        let user = std::ptr::from_ref(self) as usize;
        let c = self.host.config();
        let first = Settings::default().get(i);
        let Field { key, label, help, .. } = FIELDS[i];
        let id = match FIELDS[i].kind {
            Kind::Bool => c.register_bool(key, label, help, first != 0.0, Some(on_bool), user),
            Kind::Choice(names) => c.register_choice(key, label, help, names, first as u32, Some(on_choice), user),
            // never as a whole number: PengVIn shows 30 of 10 to 40 as "21 / 31"
            Kind::Num(lo, hi, step, unit) => {
                let mut label = label.to_owned();
                if !label.contains('%') {
                    label += &format!(" ({})", unit.trim());
                }
                c.register_float(key, &label, help, wide(first), wide(lo), wide(hi), wide(step), Some(on_float), user)
            }
        };
        let id = id.ok_or_else(|| format!("failed to register '{key}'"))?;
        lock(&self.shown).push((id, i));
        lock(&self.ids).push(id);
        Ok(id)
    }

    /// What PengVIn's page has for a setting.
    fn in_config(&self, id: ConfigId, i: usize) -> f32 {
        let c = self.host.config();
        match FIELDS[i].kind {
            Kind::Bool => f32::from(u8::from(c.get_bool(id))),
            Kind::Choice(_) => c.get_choice(id) as f32,
            Kind::Num(..) => c.get_float(id) as f32,
        }
    }

    /// Makes PengVIn's page say what the setting is now, if it's on there.
    fn show_in_config(&self, i: usize) {
        let Some(id) = lock(&self.shown).iter().find(|(_, f)| *f == i).map(|(id, _)| *id) else { return };
        let now = self.set().get(i);
        if (self.in_config(id, i) - now).abs() <= 1e-4 {
            return;
        }
        let c = self.host.config();
        _ = match FIELDS[i].kind {
            Kind::Bool => c.set_bool(id, now != 0.0),
            Kind::Choice(_) => c.set_choice(id, now as u32),
            Kind::Num(..) => c.set_float(id, wide(now)),
        };
    }

    /// PengVIn's page changed a setting. What it has now counts, not what it had when it queued this:
    /// two changes in one tick would otherwise undo each other for ever.
    fn config_changed(&self, id: ConfigId) {
        let i = lock(&self.shown).iter().find(|(o, _)| *o == id).map(|(_, i)| *i);
        if let Some(i) = i {
            let now = self.in_config(id, i);
            self.edit(|s| s.put(i, now));
        }
    }

    /// The game's own pause state, where this title build is known.
    fn paused(&self) -> Option<bool> {
        let mut state = [0u8; 1];
        let base = self.host.title_base();
        let known = base != 0 && self.host.title_timestamp() == BUILD;
        (known && self.host.memory().read(base + PAUSED, &mut state)).then_some(state[0] == 1)
    }

    /// Whether PengVIn is showing this mod's settings page. On a build that isn't known the answer is
    /// always no.
    fn on_our_page(&self) -> bool {
        self.paused() != Some(false) && self.menu.as_ref().is_some_and(|m| m.shows(&self.host, &lock(&self.ids)))
    }

    fn open_page(&self, by_hand: bool) {
        self.dismissed.store(false, Ordering::Relaxed);
        self.away.store(0, Ordering::Relaxed);
        lock(&self.page).show(by_hand);
        self.host.input().focus(true);
    }

    /// The button is on PengVIn's page. If that page isn't recognised even now, it never will be, and
    /// the window stays open until the player closes it.
    fn button(&self) {
        self.open_page(!self.on_our_page());
    }

    fn close_page(&self) {
        let mut page = lock(&self.page);
        if page.open {
            page.hide();
            self.host.input().focus(false);
        }
    }

    fn page_input(&self) {
        if self.compatible.get() != Some(&false) {
            return;
        }
        let input = self.host.input();
        let pads: Vec<inp::Pad> = (0..8).filter_map(|slot| input.pad_state(slot)).collect();
        if lock(&self.page).closing {
            if pads.iter().any(|pad| pad.buttons != 0) {
                input.block_title(inp::BLOCK_ALL_PAD);
            } else {
                lock(&self.page).closing = false;
            }
        }
        let here = self.on_our_page();
        let away = if here { 0 } else { self.away.load(Ordering::Relaxed).saturating_add(1) };
        self.away.store(away, Ordering::Relaxed);
        let left = away >= LEFT;
        if left {
            self.dismissed.store(false, Ordering::Relaxed);
        }
        let (open, by_hand) = {
            let page = lock(&self.page);
            (page.open, page.by_hand)
        };
        if open {
            if if by_hand { self.paused() == Some(false) } else { left } {
                self.close_page();
                return;
            }
        } else if here && !self.dismissed.load(Ordering::Relaxed) {
            self.open_page(false);
        } else {
            return;
        }
        input.block_title(inp::BLOCK_KEYBOARD | inp::BLOCK_ALL_PAD | inp::BLOCK_MOUSE);
        let held = input.is_key_down(inp::VK_DELETE)
            || input.is_key_down(inp::VK_Y)
            || pads.iter().any(|pad| pad.buttons & inp::PAD_Y != 0);
        self.with_page(|page, s| match page.pad(&pads, s) {
            Nav::Stay => page.restore_hold(held),
            nav => nav,
        });
    }

    fn with_page(&self, f: impl FnOnce(&mut Page, &mut Settings) -> Nav) {
        let old = self.set();
        let mut s = old;
        let nav = f(&mut lock(&self.page), &mut s);
        match nav {
            Nav::Stay if s == old => {}
            Nav::Stay => self.edit(|now| *now = s),
            Nav::Close => {
                self.dismissed.store(true, Ordering::Relaxed);
                self.close_page();
                lock(&self.page).closing = true;
            }
            Nav::Restore => {
                self.edit(|now| *now = Settings::default());
                self.host.toast("Immersive Camping settings are back to the defaults.", 6_000);
            }
        }
    }
}

impl NativeMod for Camping {
    const HAS_OVERLAY: bool = true;
    const HAS_KEY_LISTENER: bool = true;
    const HAS_GAMEPAD_LISTENER: bool = true;
    const HAS_MOUSE_LISTENER: bool = true;

    fn init(host: Host) -> Result<Self, String> {
        if host.title_timestamp() != BUILD {
            return Err("only for version 1.0.2.1 of the title".to_owned());
        }
        // SAFETY: PengVIn's table lives as long as the process.
        unsafe { camp_set_host(std::ptr::from_ref(host.raw()).cast()) };
        Ok(Self {
            host,
            settings: Mutex::new(Settings::load(Path::new(host.data_dir()))),
            shown: Mutex::default(),
            ids: Mutex::default(),
            menu: Menu::find(),
            compatible: OnceLock::new(),
            page: Mutex::default(),
            away: AtomicU32::new(0),
            dismissed: AtomicBool::new(false),
            failed: AtomicBool::new(false),
        })
    }

    fn register(&self, host: Host) -> Result<(), String> {
        // this one is PengVIn's to remember; the rest is in our own file
        let id = self.register_field(MENU)?;
        let now = self.in_config(id, MENU);
        lock(&self.settings).put(MENU, now);
        if *self.compatible.get_or_init(|| self.set().on(MENU)) {
            for i in MENU + 1..FIELDS.len() {
                self.register_field(i)?;
            }
            // all of them first: PengVIn saves only what is registered by then
            for i in MENU + 1..FIELDS.len() {
                self.show_in_config(i);
            }
        } else {
            let help = "Opens the settings. Up and down move, left and right change a value, Enter or A turns a switch. Hold Y or Delete for the defaults. Esc or B closes.";
            let user = std::ptr::from_ref(self) as usize;
            let id = host.config().register_button("settings", "Settings", help, on_settings, user);
            lock(&self.ids).push(id.ok_or("failed to register 'settings'")?);
            if self.menu.is_none() {
                self.log(LogLevel::Info, "this PengVIn build's settings page isn't known: the Settings button on it opens the menu");
            }
        }
        self.save();
        tell_scripts(&self.set());
        vise::attach(host)
    }

    fn tick(&self, _frame: u32, _dt: f64, _player_ready: bool) {
        if !self.failed.load(Ordering::Acquire) && catch_unwind(AssertUnwindSafe(|| self.page_input())).is_err() {
            self.failed.store(true, Ordering::Release);
            self.close_page();
            self.log(LogLevel::Error, "the settings stopped after an internal error");
        }
    }

    fn overlay(&self, surface: &Overlay) {
        lock(&self.page).draw(surface, &self.set());
    }

    fn on_key(&self, vk: u8, down: bool, repeats: u16, _modifiers: u8) -> bool {
        let open = lock(&self.page).open;
        if open && down && (repeats == 0 || page::repeats(vk)) {
            self.with_page(|page, s| page.key(vk, s));
        }
        open
    }

    fn on_gamepad(&self, _slot: u32, _connected: bool, pad: &mut inp::Pad) -> u32 {
        let page = lock(&self.page);
        if page.open || page.closing {
            *pad = inp::Pad::default();
        }
        0
    }

    fn on_mouse(&self, _buttons: u8, _dx: i32, _dy: i32, _wheel: i32) -> bool {
        lock(&self.page).open
    }
}

fn with(user: usize, f: impl FnOnce(&Camping)) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        if user != 0 {
            // SAFETY: `user` is the mod's stable address, valid until shutdown completes.
            f(unsafe { &*(user as *const Camping) });
        }
    }));
}
unsafe extern "C" fn on_bool(user: usize, id: ConfigId, _: bool) {
    with(user, |m| m.config_changed(id));
}
unsafe extern "C" fn on_choice(user: usize, id: ConfigId, _: u32) {
    with(user, |m| m.config_changed(id));
}
unsafe extern "C" fn on_float(user: usize, id: ConfigId, _: f64) {
    with(user, |m| m.config_changed(id));
}
unsafe extern "C" fn on_settings(user: usize, _id: ConfigId) {
    with(user, Camping::button);
}

declare_mod!(Camping);
