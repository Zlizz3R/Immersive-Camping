//! Whether PengVIn is showing this mod's settings page, so the window can open there by itself.
//! That page is the only place whose rows carry this mod's setting ids.
//!
//! PengVIn has no call for this, so its own variables are read, and another build may lay them out
//! differently. Then the page is simply not recognised, and the window opens with the button on it.

use std::fs::File;
use std::io::{Read, Seek, SeekFrom};

use pengvin_mod::Host;

/// PengVIn's Mods tab.
const TAB_MODS: u32 = 0x5056_1006;
/// Setting ids on a mod page are stored as this base plus the id.
const SID_BASE: u32 = 0x4000_0000;
/// One active row: item pointer, then the setting id, then the row kind.
const ROW: usize = 16;
const MAX_ROWS: usize = 512;
/// Larger name tables than this are refused (the nightly of 2026-12-30 has 81 MB).
const MAX_TABLE: u64 = 512 << 20;

/// Rust symbol names carry a code that changes with every PengVIn build, so only their ends are compared.
const SYMBOLS: [&[u8]; 3] = [
    b"_7pengvin12pengvin_menu4page19PENGVIN_PAGE_ACTIVE",
    b"_7pengvin12pengvin_menu4page13ACTIVE_TAB_ID",
    b"_7pengvin12pengvin_menu4page16ACTIVE_TAB_ITEMS",
];

/// Where those variables are.
pub struct Menu {
    pub page: usize,
    pub tab: usize,
    pub items: usize,
}

impl Menu {
    pub fn find() -> Option<Self> {
        let maps = std::fs::read_to_string("/proc/self/maps").ok()?;
        let (base, path) = pengvin_image(&maps)?;
        let at = symbols(&path)?;
        Some(Self { page: base.checked_add(at[0])?, tab: base.checked_add(at[1])?, items: base.checked_add(at[2])? })
    }

    /// Whether the Mods page is showing one of `ids`. A list that is being changed right now counts as no.
    pub fn shows(&self, host: &Host, ids: &[u32]) -> bool {
        let mem = host.memory();
        let mut page = [0u8; 1];
        let mut tab = [0u8; 4];
        if !mem.read(self.page, &mut page) || page[0] == 0 {
            return false;
        }
        if !mem.read(self.tab, &mut tab) || u32::from_le_bytes(tab) != TAB_MODS {
            return false;
        }
        // std Mutex (0 while nobody holds it), then the row list: capacity, pointer, length
        let head = || {
            let mut b = [0u8; 32];
            mem.read(self.items, &mut b).then(|| b.as_chunks::<8>().0.iter().map(|c| u64::from_le_bytes(*c) as usize).collect::<Vec<_>>())
        };
        let Some(before) = head() else { return false };
        let [lock, cap, ptr, len] = before[..] else { return false };
        if lock != 0 || ptr == 0 || len == 0 || len > cap || len > MAX_ROWS {
            return false;
        }
        let mut rows = vec![0u8; len * ROW];
        mem.read(ptr, &mut rows) && head() == Some(before) && rows_show_settings(&rows, ids)
    }
}

fn rows_show_settings(rows: &[u8], ids: &[u32]) -> bool {
    if !rows.len().is_multiple_of(ROW) {
        return false;
    }
    for row in rows.as_chunks::<ROW>().0 {
        let item = u64::from_le_bytes(row[0..8].try_into().unwrap());
        let sid = u32::from_le_bytes(row[8..12].try_into().unwrap());
        let kind = row[12];
        if item == 0 || kind > 3 || (sid != 0 && sid < SID_BASE) {
            return false;
        }
        if sid >= SID_BASE && ids.contains(&(sid - SID_BASE)) {
            return true;
        }
    }
    false
}

fn pengvin_image(maps: &str) -> Option<(usize, String)> {
    for line in maps.lines() {
        let mut parts = line.split_whitespace();
        let (Some(range), Some(_perms), Some(offset)) = (parts.next(), parts.next(), parts.next()) else {
            continue;
        };
        if offset != "00000000" {
            continue;
        }
        let (Some(_dev), Some(_inode), Some(path)) = (parts.next(), parts.next(), parts.next()) else {
            continue;
        };
        if path.ends_with("/pengvin") {
            let Some(start) = range.split('-').next().and_then(|s| usize::from_str_radix(s, 16).ok()) else {
                continue;
            };
            return Some((start, path.to_owned()));
        }
    }
    None
}

fn symbols(path: &str) -> Option<[usize; 3]> {
    let mut file = File::open(path).ok()?;
    let mut ident = [0u8; 64];
    file.read_exact(&mut ident).ok()?;
    if &ident[..4] != b"\x7fELF" || ident[4] != 2 || ident[5] != 1 {
        return None;
    }
    let shoff = u64::from_le_bytes(ident[40..48].try_into().ok()?);
    let shentsize = u16::from_le_bytes(ident[58..60].try_into().ok()?) as u64;
    let shnum = u16::from_le_bytes(ident[60..62].try_into().ok()?) as u64;
    if shentsize < 64 || shnum == 0 || shnum > 256 {
        return None;
    }
    let mut sections = vec![0u8; (shentsize * shnum) as usize];
    file.seek(SeekFrom::Start(shoff)).ok()?;
    file.read_exact(&mut sections).ok()?;
    let mut symtab = None;
    for i in 0..shnum as usize {
        let sh = &sections[i * shentsize as usize..];
        let kind = u32::from_le_bytes(sh[4..8].try_into().ok()?);
        if kind == 2 {
            let offset = u64::from_le_bytes(sh[24..32].try_into().ok()?);
            let size = u64::from_le_bytes(sh[32..40].try_into().ok()?);
            let link = u32::from_le_bytes(sh[40..44].try_into().ok()?) as usize;
            symtab = Some((offset, size, link));
            break;
        }
    }
    let (sym_off, sym_size, str_index) = symtab?;
    if str_index >= shnum as usize || !(24..=MAX_TABLE).contains(&sym_size) {
        return None;
    }
    let str_sh = &sections[str_index * shentsize as usize..];
    let str_off = u64::from_le_bytes(str_sh[24..32].try_into().ok()?);
    let str_size = u64::from_le_bytes(str_sh[32..40].try_into().ok()?);
    if !(1..=MAX_TABLE).contains(&str_size) {
        return None;
    }
    let mut syms = vec![0u8; sym_size as usize];
    let mut strs = vec![0u8; str_size as usize];
    file.seek(SeekFrom::Start(sym_off)).ok()?;
    file.read_exact(&mut syms).ok()?;
    file.seek(SeekFrom::Start(str_off)).ok()?;
    file.read_exact(&mut strs).ok()?;
    let mut found = [0usize; 3];
    for sym in syms.as_chunks::<24>().0 {
        let name_off = u32::from_le_bytes(sym[0..4].try_into().ok()?) as usize;
        let value = u64::from_le_bytes(sym[8..16].try_into().ok()?);
        let Some(name) = strs.get(name_off..).filter(|_| value != 0) else { continue };
        // Only names of about the right length are looked at. The compiler may add an ending after a dot.
        let Some(end) = name.iter().take(128).position(|&b| b == 0 || b == b'.') else { continue };
        for (at, want) in found.iter_mut().zip(SYMBOLS) {
            if name[..end].ends_with(want) {
                *at = value as usize;
            }
        }
        if found.iter().all(|at| *at != 0) {
            return Some(found);
        }
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    fn row(item: u64, sid: u32, kind: u8) -> [u8; ROW] {
        let mut out = [0u8; ROW];
        out[0..8].copy_from_slice(&item.to_le_bytes());
        out[8..12].copy_from_slice(&sid.to_le_bytes());
        out[12] = kind;
        out
    }

    #[test]
    fn preview_rows_match_only_this_mods_settings() {
        let ours = [12, 13];
        let mut page = Vec::new();
        page.extend_from_slice(&row(0x1000, 0, 3));
        page.extend_from_slice(&row(0x2000, SID_BASE + 12, 2));
        assert!(rows_show_settings(&page, &ours));

        let mut other = Vec::new();
        other.extend_from_slice(&row(0x1000, 0, 3));
        other.extend_from_slice(&row(0x2000, SID_BASE + 4, 0));
        assert!(!rows_show_settings(&other, &ours));

        let mut root = Vec::new();
        root.extend_from_slice(&row(0x1000, 0, 3));
        assert!(!rows_show_settings(&root, &ours));
    }

    /// Run with PENGVIN_BIN=<path of a pengvin binary> to check a new build.
    #[test]
    fn pengvin_binary_still_names_the_mods_page() {
        let Ok(path) = std::env::var("PENGVIN_BIN") else { return };
        let [page, tab, items] = symbols(&path).expect("the page flag, the tab id and the rows");
        assert!(page != 0 && tab != page && items != tab);
    }
}
