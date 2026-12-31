//! Every setting: its name, its range and its default. They are kept in `<data dir>/settings.toml`;
//! only the first is PengVIn's to remember.

use std::path::Path;

#[derive(Clone, Copy)]
pub enum Kind {
    Bool,
    Choice(&'static [&'static str]),
    /// Lowest, highest, step, unit.
    Num(f32, f32, f32, &'static str),
}

pub struct Field {
    pub key: &'static str,
    pub label: &'static str,
    pub help: &'static str,
    pub kind: Kind,
    default: f32,
}

pub const MENU: usize = 0;
pub const WORKSHOP: usize = 1;
pub const VISITORS: usize = 2;
pub const OFTEN: usize = 3;
pub const CAMPERS: usize = 4;
pub const ANIMALS: usize = 5;
pub const PASSERS: usize = 6;
pub const RANGERS: usize = 7;
pub const VOICES: usize = 8;
pub const VOLUME: usize = 9;

/// In the order of the Compatible page. From `workshop` on the keys are also the names in
/// `scripts/lib/camp_life_options.luau`.
#[rustfmt::skip]
pub static FIELDS: [Field; 10] = [
    Field { key: "settings_menu", label: "Settings menu", help: "Dynamic shows only the settings that apply, in this window. Compatible puts every setting on the PengVIn page. A change applies the next time the game starts.", kind: Kind::Choice(&["Dynamic", "Compatible"]), default: 0.0 },
    Field { key: "workshop", label: "Workshop", help: "Tune your camper at the tool chest of your camp. Off: you can't order it in the catalog and its tools are not in the camp. What is fitted to your campers stays on them, and a workshop you bought is still yours when you switch it on again.", kind: Kind::Bool, default: 1.0 },
    Field { key: "visitors", label: "Visitors", help: "Somebody comes by at your camp now and then. Off: nobody does.", kind: Kind::Bool, default: 1.0 },
    Field { key: "often", label: "How often they come", help: "1x is about every five minutes.", kind: Kind::Num(0.25, 3.0, 0.25, "x"), default: 1.0 },
    Field { key: "campers", label: "Other campers", help: "They talk to you, and some want to stay. The sign on your camper keeps them away too.", kind: Kind::Bool, default: 1.0 },
    Field { key: "animals", label: "Animals", help: "Strays and wild animals. The ones that live with you are not touched by this.", kind: Kind::Bool, default: 1.0 },
    Field { key: "passers", label: "Passers-by in the city", help: "Not all of them are happy about your camp.", kind: Kind::Bool, default: 1.0 },
    Field { key: "rangers", label: "Rangers and police", help: "They come when you camp where you should not.", kind: Kind::Bool, default: 1.0 },
    Field { key: "voices", label: "Voices", help: "Visitors speak. Off: you read what they say.", kind: Kind::Bool, default: 1.0 },
    Field { key: "volume", label: "Voice volume", help: "100% is what the mod was made with.", kind: Kind::Num(10.0, 200.0, 10.0, "%"), default: 100.0 },
];

/// Whether a setting does anything now; the others are not in the window.
pub fn applies(s: &Settings, i: usize) -> bool {
    match i {
        OFTEN | CAMPERS | ANIMALS | PASSERS | RANGERS => s.on(VISITORS),
        VOLUME => s.on(VOICES),
        _ => true,
    }
}

/// A line of our own file: PengVIn's page had every setting when it was written.
const ON_PAGE: &str = "on_pengvins_page = 1";

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Settings([f32; FIELDS.len()]);

impl Default for Settings {
    fn default() -> Self {
        Self(std::array::from_fn(|i| FIELDS[i].default))
    }
}

impl Settings {
    pub fn get(&self, i: usize) -> f32 {
        self.0[i]
    }

    pub fn on(&self, i: usize) -> bool {
        self.0[i] != 0.0
    }

    /// Takes any number, but never leaves the range.
    pub fn put(&mut self, i: usize, v: f32) {
        if !v.is_finite() {
            return;
        }
        self.0[i] = match FIELDS[i].kind {
            Kind::Bool => f32::from(u8::from(v != 0.0)),
            Kind::Choice(names) => v.round().clamp(0.0, (names.len() - 1) as f32),
            Kind::Num(lo, hi, ..) => v.clamp(lo, hi),
        };
    }

    /// One step up or down; a switch turns, a choice goes round.
    pub fn nudge(&mut self, i: usize, by: f32) {
        let v = match FIELDS[i].kind {
            Kind::Bool => 1.0 - self.0[i],
            Kind::Choice(names) => (self.0[i] + by).rem_euclid(names.len() as f32),
            Kind::Num(_, _, step, _) => ((self.0[i] / step).round() + by) * step,
        };
        self.put(i, v);
    }

    pub fn show(&self, i: usize) -> String {
        match FIELDS[i].kind {
            Kind::Bool => if self.on(i) { "On" } else { "Off" }.to_owned(),
            Kind::Choice(names) => names[(self.0[i] as usize).min(names.len() - 1)].to_owned(),
            Kind::Num(_, _, _, unit) => format!("{}{unit}", (self.0[i] * 100.0).round() / 100.0),
        }
    }

    /// What the scripts are told: switches as true and false, the volume as a share.
    pub fn json(&self) -> String {
        let one = |i: usize| match FIELDS[i].kind {
            Kind::Bool => self.on(i).to_string(),
            _ if i == VOLUME => (self.0[i] / 100.0).to_string(),
            _ => self.0[i].to_string(),
        };
        let all: Vec<String> = (WORKSHOP..FIELDS.len()).map(|i| format!("\"{}\":{}", FIELDS[i].key, one(i))).collect();
        format!("{{{}}}", all.join(","))
    }

    /// Our own file, with what PengVIn's page had if every setting was on it.
    pub fn load(data: &Path) -> Self {
        let Ok(text) = std::fs::read_to_string(data.join("settings.toml")) else { return Self::default() };
        let s = Self::default().with(&text);
        if !text.lines().any(|l| l == ON_PAGE) {
            return s;
        }
        let page = data.parent().and_then(Path::parent).zip(data.file_name());
        let page = page.map(|(p, id)| p.join("config").join(id).with_extension("toml"));
        s.with(&page.and_then(|p| std::fs::read_to_string(p).ok()).unwrap_or_default())
    }

    /// `on_page`: PengVIn's page has every setting now. Written beside it first, so a crash never
    /// leaves half a file.
    pub fn save(&self, data: &Path, on_page: bool) -> std::io::Result<()> {
        std::fs::create_dir_all(data)?;
        let new = data.join("settings.toml.new");
        std::fs::write(&new, self.text() + if on_page { ON_PAGE } else { "" })?;
        std::fs::rename(new, data.join("settings.toml"))
    }

    fn text(&self) -> String {
        FIELDS.iter().zip(self.0).map(|(f, v)| format!("{} = {v}\n", f.key)).collect()
    }

    /// The settings with the values a file has for them.
    fn with(self, text: &str) -> Self {
        let mut s = self;
        for line in text.lines() {
            let Some((key, value)) = line.split_once('=') else { continue };
            let v = match value.trim() {
                "true" => 1.0,
                "false" => 0.0,
                number => number.parse().unwrap_or(f32::NAN),
            };
            if let Some(i) = FIELDS.iter().position(|f| f.key == key.trim()) {
                s.put(i, v);
            }
        }
        s
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_saved_file_reads_back_the_same() {
        let mut s = Settings::default();
        for (i, f) in FIELDS.iter().enumerate() {
            s.nudge(i, 1.0);
            assert_eq!(FIELDS.iter().filter(|g| g.key == f.key).count(), 1, "{}", f.key);
        }
        assert_ne!(s, Settings::default());
        assert_eq!(Settings::default().with(&s.text()), s);
        assert_eq!(Settings::default().with("often = nonsense\nvolume = 9999\nother = 3\n").get(VOLUME), 200.0);
    }

    #[test]
    fn steps_stay_round_and_in_range() {
        let mut s = Settings::default();
        s.nudge(OFTEN, 1.0);
        assert_eq!(s.show(OFTEN), "1.25x");
        for _ in 0..99 {
            s.nudge(OFTEN, -1.0);
        }
        assert_eq!(s.show(OFTEN), "0.25x");
        assert_eq!(s.show(VOLUME), "100%");
    }

    #[test]
    fn the_page_counts_only_when_it_had_everything() {
        let dir = std::env::temp_dir().join(format!("camp-settings-{}", std::process::id()));
        let data = dir.join("data").join("immersive-camping");
        std::fs::create_dir_all(dir.join("config")).unwrap();
        std::fs::write(dir.join("config/immersive-camping.toml"), "workshop = false\nvolume = 50.0\n").unwrap();
        assert_eq!(Settings::load(&data), Settings::default());
        Settings::default().save(&data, false).unwrap();
        assert_eq!(Settings::load(&data), Settings::default());
        Settings::default().save(&data, true).unwrap();
        let s = Settings::load(&data);
        assert!(!s.on(WORKSHOP) && s.get(VOLUME) == 50.0);
        std::fs::remove_dir_all(dir).unwrap();
    }

    /// The scripts take only what they know, by name and kind.
    #[test]
    fn the_scripts_know_every_name() {
        let lua = include_str!("../../scripts/lib/camp_life_options.luau");
        let s = Settings::default();
        assert_eq!(s.json(), "{\"workshop\":true,\"visitors\":true,\"often\":1,\"campers\":true,\"animals\":true,\"passers\":true,\"rangers\":true,\"voices\":true,\"volume\":1}");
        for f in &FIELDS[WORKSHOP..] {
            let kind = if matches!(f.kind, Kind::Bool) { "true" } else { "1" };
            assert!(lua.contains(&format!("\t{} = {kind},", f.key)), "{} is not in camp_life_options.luau", f.key);
        }
    }
}
