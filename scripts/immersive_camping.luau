-- Immersive Camping: a camp beside your camper that you extend piece by piece and arrange; doors that open, beds, sleep that
-- saves; a dealer; campers and caravans that stay where you left them.
-- VISE 0.9 (Luau), GTA VI 1.0.2.1. Takes the place of the Working Campers mod: never run both.
-- No key of its own is ever read: it asks for the game's use action, with the game's own button prompt, so it follows the
-- player's bindings. Doors open and close only by holding the game's get in action (the use action may lie on the same key
-- as jumping); a tap of it stays the game's. The menu is outside at the camper's back. Menus, the diary and the catalogue
-- are its own window (camp_life_window); the camp is arranged from above (camp_life_build).
--
-- Campers, snacks, guns, clothes and camps are kept in the story save, so they go back with it, like the money.
-- Paint and parts of the kept campers are in vise.storage: they are too long for the save.

local GameUI = require("game_ui")
local Prompt = require("prompt_helpers")
local Furniture = require("camp_life_furniture")
local GUNS = require("camp_life_weapons")
local Company: any = nil -- adopted animals and visitors; made below
local Sport: any = nil -- yoga mat and diving gear; made below
local Places: any = nil -- camp sites and fine places; made below
local Diary: any, Trailer: any, Templates: any, Voice: any, Window: any, Build: any, Rods: any, Gear: any = nil, nil, nil, nil, nil, nil, nil, nil -- made below
local Stock: any, Bed: any = nil, nil -- the game's own bed and wardrobe; made below
local Inside = require("camp_life_inside")
local Pack = require("camp_life_pack")
local FURN, CAMPS, EXT = Furniture.FURN, Furniture.CAMPS, Furniture.EXT
-- The yoga mat (MAT) belonged to the decoration (DECO) until the workout corner came. Whoever bought the decoration before
-- that keeps it; a decoration bought later is marked in the save.
local MAT, DECO, WORKOUT, NO_MAT = 60, 12, 14, 2 ^ 40

local BLOB = "Camp Life"
local tr = require("camp_life_text")
local BANK, POCKET = 0x545AA73A, 0x96F2DE61 -- the bank account (as Real Garages VI uses it) and the money on you
local SAFEHOUSE_STYLE = 0xFA79D23F
local DEALER = { x = -4043.7, y = -3123.8, z = 7.5, r = 60, ask = 12 } -- Paradise RV Park
local VOYAGER = "0x2D3AD15FD56BCBC0" -- the caravan -- vise-validate: model-hash
local CAMPERS = { -- the order is stored in saves
	{ model = "0x21D5061307A28EDC", name = "Osprey Journey '78", price = 14000 }, -- vise-validate: model-hash
	{ model = "0x071F190F26C024CC", name = "Willard Moocher '83", price = 19000 }, -- vise-validate: model-hash
	{ model = VOYAGER, name = "Voyager Wohnanhänger", price = 26000 },
	{ model = "0x2559BA9E0E35B891", name = "Willard Trotter '95", price = 38000 }, -- vise-validate: model-hash
}
local SNACK_MAX, SNACK_PRICE, SNACK_HEAL, SLEEP_HOURS = 10, 10, 0.35, 8
local GUN_MAX, OUTFIT_MAX, ITEM_MAX = 10, 5, 64
local ROD = 0xCCCA787D -- the fishing rod
local NEAR_M, SPAWN_M, LEAVE_CAMP_M, CAMP_BACK_M = 10.0, 110.0, 150.0, 70.0

local NONE = string.rep("\0", 16)
local function log(s: string) vise.log("[camp-life] " .. s) end
if not vise.native.available() then log("no game here") return end
-- An old copy left under another name would answer every button a second time. A name belongs to one script: whoever has it goes on.
if not pcall(vise.exports.provide, "camp_life.mine", function(): boolean return false end) then log("another copy of this mod runs already, this one stays out") return end

local function N(name: string, sig: string, ...: any): ...any return vise.native.call(name, sig, ...) end
-- A native that may fail: its first result, or nil.
local function try(name: string, sig: string, ...: any): any
	local ok, r = pcall(vise.native.call, name, sig, ...)
	if ok then return r end
	return nil
end
local Look = require("camp_life_look")({ try = try }) -- paint and parts
-- Said in the game's own subtitle line, never in a box; only what you can't see for yourself.
local function tell(text: string, seconds: number?)
	log(text)
	pcall(vise.subtitle.show, tr(text), (seconds or 5) * 1000)
end

-- ---- the world --------------------------------------------------------------------------------------------------

local function exists(h: any): boolean
	return type(h) == "string" and h ~= NONE and vise.native.handle_valid(h) and try("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end
local function me(): string return N("PLAYER::PLAYER_PED_ID", "->h") end
local function pos(h: string): (number, number, number) return N("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true) end
local function heading(h: string): number return N("ENTITY::GET_ENTITY_HEADING", "h->f32", h) end
local function speed(h: string): number return try("ENTITY::GET_ENTITY_SPEED", "h->f32", h) or 0 end
-- One spelling for every model: 0x and capitals.
local function plain(model: string): string return "0x" .. string.upper(string.sub(model, 3)) end
local function model_of(h: string): string return plain(N("ENTITY::GET_ENTITY_MODEL", "h->u64", h)) end
local function dist(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2 + (az - bz) ^ 2)
end
local function at_offset(h: string, x: number, y: number, z: number): (number, number, number)
	return N("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h, x, y, z)
end
local function ground_z(x: number, y: number, z: number): number?
	local out, normal = buffer.create(16), buffer.create(16)
	if try("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", x, y, z + 2.0, out, normal) ~= true then return nil end
	local g = buffer.readf32(out, 0)
	return if g == g and g > -200 and g < 4000 then g else nil
end
local function info(model: string): any
	for _, c in CAMPERS do if c.model == plain(model) then return c end end
	return nil
end
local function vehicle_at(x: number, y: number, z: number, r: number, model: string): string?
	for _, flags in { 70, 0 } do -- 70 finds the ones a script made
		local v = try("VEHICLE::GET_CLOSEST_VEHICLE", "v3,f32,u64,i32->h", x, y, z, r, model, flags)
		if exists(v) and model_of(v) == plain(model) then return v end
	end
	return nil
end
local function on_mission(): boolean return try("VISE::_IS_MISSION_ACTIVE", "->b") == true end
local function wanted(): boolean return (try("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", me()) or 0) > 0 end
local function current_vehicle(): string?
	local p = me()
	if try("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", p, false, false, false) ~= true then return nil end
	local v = try("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", p, false)
	return if exists(v) then v else nil
end

-- ---- money ------------------------------------------------------------------------------------------------------

-- The account in the BugMe app, and what you have on you. Early in the story the game keeps both small: at most $15.000 on the
-- account and $20.000 on you, and what is above that it takes away. So dear things are paid from both, and money only goes where
-- it stays.
local BANK_FULL, POCKET_FULL = 15000, 20000
local function purse(which: number, by: number): number
	local r = try("VISE::_ADD_CASH", "u32,i64->i64", which, by)
	return if type(r) == "number" then r else -1
end
-- What there is to spend; -1: no answer. What you have on you is only looked at when the account alone is too little for `need`.
local function bank(need: number?): number
	local b = purse(BANK, 0)
	return if b < 0 or b >= (need or 0) then b else b + math.max(0, purse(POCKET, 0))
end
local function pay(amount: number): boolean
	local before = purse(BANK, 0)
	if before < 0 then tell("Das Konto ist gerade nicht erreichbar.") return false end
	local cash = math.max(0, amount - before) -- so much of it is paid from what you have on you
	local pocket = if cash > 0 then math.max(0, purse(POCKET, 0)) else 0
	if pocket < cash then tell(string.format(tr("Dafür fehlen dir $%d."), cash - pocket)) return false end
	local part = amount - cash
	local after = if part > 0 then purse(BANK, -part) else before
	local ok = after == before - part
	if ok and cash > 0 and purse(POCKET, -cash) ~= pocket - cash then
		ok = false
		purse(BANK, part) -- back again
	end
	if not ok then
		log(string.format("payment of %d not confirmed: %s -> %s", amount, tostring(before), tostring(after)))
		tell("Die Bank hat die Zahlung nicht bestätigt.")
		return false
	end
	log(string.format("paid %d, %d left%s", amount, after, if cash > 0 then string.format(", %d of it in cash", cash) else ""))
	return true
end
-- Money for you: on the account, then in the pocket. Answers what found no room in either.
local function give(amount: number): number
	local b = purse(BANK, 0)
	if b < 0 then return amount end
	local part = if b > BANK_FULL then amount else math.min(amount, BANK_FULL - b) -- more on it already: the story has moved on
	if part > 0 and purse(BANK, part) == b + part then amount -= part end
	if amount > 0 then
		local p = math.max(0, purse(POCKET, 0))
		local rest = math.clamp(POCKET_FULL - p, 0, amount)
		if rest > 0 and purse(POCKET, rest) == p + rest then amount -= rest end
	end
	return amount
end

-- ---- what is kept in the save -------------------------------------------------------------------------------------

-- Kept campers: the ones you bought and the last ones you used, for motorhomes and for caravans. The first four are where
-- they always were in the save, the next (up to MAIN) follow at its end, the rest is in the save entry of camp_life_garage.
local SLOTS = { "own", "rv", "ownvan", "van", "rv2", "rv3", "van2", "van3", "rv4", "rv5", "rv6", "rv7", "rv8",
	"own2", "own3", "own4", "own5", "own6", "ownvan2", "ownvan3" }
local FIRST, MAIN = 4, 13
local LAST_RVS, LAST_VANS = { "rv", "rv2", "rv3", "rv4", "rv5", "rv6", "rv7", "rv8" }, { "van", "van2", "van3" }
local RVS_KEPT = 3 -- all eight with Persistence Grand Theft, which leaves campers to this mod
local function is_van(name: string): boolean return string.find(name, "van", 1, true) ~= nil end
local function is_own(name: string): boolean return string.sub(name, 1, 3) == "own" end
local company_api: any = { late = {}, clips = require("camp_life_clips"), options = require("camp_life_options"), version = "1.1.0" } -- what the other modules get
local gen: number? = nil
local function empty_slot(): any return { model = "", x = 0, y = 0, z = 0, h = 0, trailer = "", lost = 0, camp = 0, used = 0 } end
local function fresh(): any
	local s: any = { snacks = 6, guns = {}, outfits = {}, layouts = {}, ext = {}, off = {}, pets = {}, found = {}, own_places = {}, trailer = nil, names = {}, favs = {}, credit = 0, free = { day = 0, used = 0 },
		diary = { nights = 0, km = 0, visits = 0, at = {}, log = {} } }
	for _, n in SLOTS do s[n] = empty_slot() end
	return s
end
local st = fresh()

-- A kept camper as text, and back; nil when it can't be read.
company_api.slot_text = function(v: any): string
	return if v.model == "" then "" else string.format("%s,%.2f,%.2f,%.2f,%.3f,%s,%d,%d,%d%s",
		v.model, v.x, v.y, v.z, v.h, v.trailer, v.lost, v.camp, v.used, -- its camp is on the left; the game's number of a registered one
		if v.reg then string.format(",%d,%08X", if v.left then 1 else 0, v.reg) elseif v.left then ",1" else "")
end
company_api.slot_read = function(f: { string }): any
	local v: any = { model = f[1], x = tonumber(f[2]), y = tonumber(f[3]), z = tonumber(f[4]), h = tonumber(f[5]),
		trailer = f[6], lost = tonumber(f[7]), camp = tonumber(f[8]), used = tonumber(f[9] or "") or 0, left = f[10] == "1", reg = tonumber(f[11] or "", 16) }
	return if v.x and v.y and v.z and v.h and v.lost and v.camp and info(v.model) then v else nil
end
local function encode(s: any, tight: boolean?): string
	local slot = company_api.slot_text
	local out = { "7", tostring(s.snacks) }
	local guns = {}
	for _, k in s.guns do table.insert(guns, string.format("%08X", k)) end
	table.insert(out, table.concat(guns, ","))
	for i = 1, FIRST do table.insert(out, slot(s[SLOTS[i]])) end
	for _, c in CAMPERS do
		table.insert(out, if s.layouts[c.model] then Pack.write(s.layouts[c.model], tight) else "")
	end
	local outfits = {}
	for _, o in s.outfits do table.insert(outfits, o.who .. "," .. table.concat(o.kits, ",")) end
	table.insert(out, table.concat(outfits, ":"))
	local bought = 0 -- the extensions, one bit each; they count for every camper
	local off = 0 -- and, behind a stroke, the ones switched off in the catalogue
	for i in EXT do if s.ext[i] then bought += 2 ^ (i - 1) if s.off[i] then off += 2 ^ (i - 1) end end end
	if s.ext[DECO] and not s.mat then bought += NO_MAT end
	table.insert(out, string.format("%d", bought) .. (if off > 0 then string.format("/%d", off) else ""))
	table.insert(out, Company.encode(s.pets))
	table.insert(out, Places.encode(s))
	table.insert(out, Trailer.encode(s.trailer))
	table.insert(out, Diary.encode(s))
	local more = {}
	for i = FIRST + 1, MAIN do if s[SLOTS[i]].model ~= "" then table.insert(more, SLOTS[i] .. "," .. slot(s[SLOTS[i]])) end end
	table.insert(out, table.concat(more, ":"))
	return table.concat(out, ";")
end
-- Where the diary and the bowl stood in the first standard camps. One saved with both still there was never arranged: it was
-- saved by the old menu, which always took its first row, and gets the new standard.
local OLD = { ["0x2559BA9E0E35B891"] = { 5.0, -5.45, 5.6, 2.0 }, ["0x071F190F26C024CC"] = { 5.6, -4.3, 6.0, 1.4 }, -- vise-validate: model-hash
	["0x21D5061307A28EDC"] = { 6.4, -5.2, 6.6, 0.2 }, [VOYAGER] = { 5.2, -3.75, 7.2, -2.8 } } -- vise-validate: model-hash
local function never_arranged(model: string, list: { any }): boolean
	local o, n = OLD[model], 0
	for _, e in list do
		if e[1] == 66 and dist(e[2], e[3], 0, o[1], o[2], 0) < 0.1 or e[1] == 73 and dist(e[2], e[3], 0, o[3], o[4], 0) < 0.1 then n += 1 end
	end
	return n == 2
end
local function decode(text: string): any
	local p = string.split(text, ";")
	if #p == 9 and p[1] == "1" then -- the first version knew one bought camper
		local s = fresh()
		s.snacks = tonumber(p[7]) or 6
		local v: any = { model = p[2], x = tonumber(p[3]), y = tonumber(p[4]), z = tonumber(p[5]), h = tonumber(p[6]),
			trailer = p[8], lost = tonumber(p[9]), camp = 0, used = 0 }
		if v.x and v.y and v.z and v.h and v.lost and info(v.model) then s.own = v end
		return s
	end
	local outfits_at = 3 + FIRST + #CAMPERS + 1
	if not (p[1] == "2" and #p == outfits_at or p[1] == "3" and #p == outfits_at + 1 or p[1] == "4" and #p == outfits_at + 2
		or p[1] == "5" and #p == outfits_at + 3 or p[1] == "6" and #p == outfits_at + 5
		or p[1] == "7" and #p == outfits_at + 6) then return nil end
	local s = fresh()
	local both = string.split(p[outfits_at + 1] or "", "/")
	local bought, off = tonumber(both[1]) or 0, tonumber(both[2] or "") or 0 -- the second version had none
	for i in EXT do
		if bought // 2 ^ (i - 1) % 2 == 1 then s.ext[i] = true end
		if off // 2 ^ (i - 1) % 2 == 1 then s.off[i] = true end
	end
	s.mat = s.ext[DECO] == true and bought // NO_MAT % 2 == 0
	s.snacks = tonumber(p[2]) or 0
	s.pets = Company.decode(p[outfits_at + 2] or "")
	Places.decode(p[outfits_at + 3] or "", s)
	s.trailer = Trailer.decode(p[outfits_at + 4] or "")
	Diary.decode(p[outfits_at + 5] or "", s)
	if p[3] ~= "" then for _, k in string.split(p[3], ",") do
		local n = tonumber(k, 16)
		if n then table.insert(s.guns, n) end
	end end
	local function slot(name: string, f: { string }): boolean
		local v = company_api.slot_read(f)
		if v then s[name] = v end
		return v ~= nil
	end
	for i = 1, FIRST do if p[3 + i] ~= "" and not slot(SLOTS[i], string.split(p[3 + i], ",")) then return nil end end
	local more = p[outfits_at + 6] or ""
	if more ~= "" then for _, one in string.split(more, ":") do
		local f = string.split(one, ",")
		local name = table.remove(f, 1) :: string
		if table.find(SLOTS, name) then slot(name, f) end
	end end
	for i, c in CAMPERS do
		local t = p[3 + FIRST + i]
		if t ~= "" then
			local list: any = {}
			if string.find(t, "^[=*]") then
				list = Pack.read(t, FURN)
				if not list then return nil end
			elseif t ~= "-" then for _, it in string.split(t, ":") do
				local f = {}
				for _, n in string.split(it, ",") do table.insert(f, tonumber(n)) end
				if #f ~= 5 then return nil end
				if FURN[f[1]] then table.insert(list, { f[1], f[2] / 100, f[3] / 100, f[4] / 100, f[5] / 100 }) end
			end end
			if (tonumber(p[1]) :: number) < 6 then -- older camps get the diary and the string light too
				for _, d in CAMPS[c.model] do
					local new: any = FURN[d[1]]
					if d[1] < 66 or new.ext then continue end
					local up = d[5] or 0
					if up > 0 and not new.wall then -- on its table, if that still stands there
						up = 0
						for _, t in list do
							local top = (FURN[t[1]] :: any).top
							if top and dist(t[2], t[3], 0, d[2], d[3], 0) < 0.5 then up = top end
						end
					end
					table.insert(list, { d[1], d[2], d[3], if type(d[4]) == "table" then 0 else d[4], up })
				end
			end
			for k, e in list do -- the awning of the camps before version 21 hung on the wall; a parasol stands
				if e[1] == 58 and e[5] > 0 then for _, d in CAMPS[c.model] do if d[1] == 58 then list[k] = { 58, d[2], d[3], 0, 0 } end end end
			end
			if p[1] ~= "7" and never_arranged(c.model, list) then log("the old standard camp of " .. c.name .. " gives way to the new one")
			else s.layouts[c.model] = list end
		end
	end
	if p[outfits_at] ~= "" then for _, o in string.split(p[outfits_at], ":") do
		local f = string.split(o, ",")
		local who = table.remove(f, 1)
		if #f > 0 then table.insert(s.outfits, { who = who, kits = f }) end
	end end
	return s
end
local function keep(): boolean
	if not gen then return false end
	company_api.garage.keep(gen)
	local text = encode(st)
	if #text > 4090 then text = encode(st, true) end
	if #text > 4090 then tell("Der Speicherplatz der Mod ist voll. Lösch ein Outfit oder Möbel.") return false end -- VISE takes 4096
	local ok, why = company_api.saves.set(BLOB, gen, text)
	if not ok then log("not kept: " .. tostring(why)) end
	return ok == true
end

-- back: it was already yours when this game was loaded; dress: seconds until its paint and parts are looked at once more;
-- clean: the game does not take it for stolen around here
type Live = { h: string?, wreck: number, note: number, tries: number, couple: number, back: boolean?, dress: number?, clean: boolean?, shop: boolean?, seek: number?, met: boolean?, double: boolean?, settle: number? }
local live: { [string]: Live } = {} -- the kept campers in the world
local function forget() for _, n in SLOTS do live[n] = { h = nil, wreck = 0, note = 0, tries = 0, couple = 0 } end end
forget()
local last: string? = nil -- the camper you sat in last
local nearby: string? = nil -- a camper beside you, also one you never sat in
local busy = false -- lying down, or getting up from the wheel
local camp: any = nil -- { camper, x, y, z, h, list, i, t, left, m, quick }; quick: it was there before the load
local job: any = nil -- the vehicle being made
local save_in: number? = nil
local leaving: { { h: string, n: number } } = {} -- objects to delete again

local function slot_of(h: string?): string?
	if h then for _, n in SLOTS do if live[n].h == h then return n end end end
	return nil
end
local function look_read(h: string): string?
	local parts = Look.read(h)
	return if #parts > 0 then Look.pack(parts) else nil
end
local function look_keep(name: string, h: string)
	local look = look_read(h)
	if look then vise.storage.set("look_" .. name, { model = st[name].model, look = look }) end
end
company_api.look_apply = function(h: string, look: string)
	local parts = Look.unpack(look)
	if not parts then return end
	local right, wrong = Look.put(h, parts)
	log(string.format("paint and parts on the trailer: %d of %d, %d wrong", right, #parts, wrong))
end
local function look_put(name: string, h: string)
	local l = vise.storage.get("look_" .. name)
	if type(l) ~= "table" or l.model ~= st[name].model or l.look == look_read(h) then return end
	local parts = Look.unpack(l.look)
	if not parts then return end
	local right, wrong = Look.put(h, parts)
	log(string.format("paint and parts of %s: %d of %d, %d wrong", name, right, #parts, wrong))
end
-- You have got out and it stands where it always does: was it in a workshop meanwhile?
company_api.look_again = function(name: string, h: string)
	if company_api.tuning.on() then return end -- what is only tried on in the workshop is not yours yet
	local l, look = vise.storage.get("look_" .. name), look_read(h)
	if look and not (type(l) == "table" and l.model == st[name].model and l.look == look) then look_keep(name, h) log("new paint or parts on " .. name) end
end
local function note(name: string, h: string)
	local s = st[name]
	s.x, s.y, s.z = pos(h)
	s.h = heading(h)
	look_keep(name, h)
	keep()
end
local function newest(): number
	local n = 0
	for _, name in SLOTS do n = math.max(n, st[name].used) end
	return n
end
-- One registered at Pay 'n' Spray belongs to the game: after a load, or when Scooter Bros brings it, the game makes it, and this mod must
-- not make a second one. It is known by its number, and what you have fitted, its name and its camp are hung on it again.
-- But after a load the game puts you and it at some road, far from where it stood, and clears it away when you go. So at its camp the mod
-- lets one stand in for it, the same to look at; when the real one comes there it takes that place, and when you drive the real one off,
-- the camp stays behind and the stand-in goes.
company_api.link = function(name: string, h: string)
	local old = live[name]
	if old.double and old.h and old.h ~= h and exists(old.h) then
		company_api.camp_goes_to(old.h, h)
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", old.h, true, true)
		try("VEHICLE::DELETE_VEHICLE", "buf->", buffer.fromstring(old.h))
	end
	live[name] = { h = h, wreck = 0, note = 0, tries = 0, couple = 0, back = true, dress = 1.5, met = true }
end
company_api.same = function(name: string, h: string)
	local s = st[name]
	local x, y, z = pos(h)
	if dist(x, y, z, s.x, s.y, s.z) > 3 then
		if live[name].h then company_api.pack_if(live[name].h) end
		s.camp = 0
	end
	s.x, s.y, s.z, s.h = x, y, z, heading(h)
	company_api.link(name, h)
	keep()
	log(name .. " is the registered one")
end
company_api.place = function(name: string, h: string)
	local s = st[name]
	try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, s.x, s.y, s.z + 0.2, false, false, false, 0.0)
	try("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, s.h)
	try("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", h, true, 0, true)
end
company_api.seek = function(name: string, dt: number)
	local s, l = st[name], live[name]
	l.seek = (l.seek or 0) - dt
	if l.seek > 0 or on_mission() then return end
	l.seek = 2
	local px, py, pz = pos(me())
	local v: string? = nil
	for _, o in { { 0, 0 }, { 45, 0 }, { -45, 0 }, { 0, 45 }, { 0, -45 } } do
		local one = vehicle_at(px + o[1], py + o[2], pz, 40, s.model)
		if one and not slot_of(one) and Look.papers(one) == s.reg then v = one break end
	end
	if v then
		local x, y, z = pos(v)
		local off = dist(x, y, z, s.x, s.y, s.z)
		local two = l.double and l.h and exists(l.h) -- the stand-in stands there: close by, the two have pushed each other
		if s.camp ~= 1 or off <= 3 and not two or v == current_vehicle() then company_api.same(name, v)
		elseif off < SPAWN_M then
			company_api.link(name, v) -- first the stand-in goes, else they push each other out of the camp
			company_api.place(name, v)
			live[name].settle = 0.6 -- the stand-in may be there a moment longer
			log(name .. " is back at its camp")
		elseif l.met then company_api.same(name, v) end
	elseif l.double and l.h and Look.papers(l.h) == s.reg then l.double, l.met = nil, true -- it was the real one, the game had not said so yet
	elseif s.camp == 1 and not l.h and not l.met and not job and dist(px, py, pz, s.x, s.y, s.z) < SPAWN_M then
		l.tries += 1
		if l.tries >= 3 and l.tries < 8 then -- the game had its time
			l.double = true
			local there = vehicle_at(s.x, s.y, s.z, 5.0, s.model) -- after this mod was loaded anew the stand-in is still there
			if there and not slot_of(there) then l.h, l.back = there, true else company_api.put_back(name) end
		end
	end
end
-- To the game a stand-in is a stranger's camper: Pay 'n' Spray would buy it, and the real one would still be yours. So the plugin besitz
-- is told which ones they are, and the gate stays shut for them.
company_api.hex = function(h: string): string
	local o = {}
	for i = 1, #h do o[i] = string.format("%02X", string.byte(h, i)) end
	return table.concat(o)
end
company_api.strangers = function(dt: number)
	company_api.kept_out = math.max((company_api.kept_out or 0) - dt, 0) -- so long the gate says it only once
	local o = {}
	for _, n in SLOTS do
		local l = live[n]
		if l.double and l.h then
			local id = company_api.hex(l.h)
			table.insert(o, id)
			if company_api.stood_in ~= id then company_api.stood_in = id vise.storage.set("stand_in", { slot = n, id = id }) end
		end
	end
	local q = table.concat(o, " ")
	company_api.told_in = (company_api.told_in or 0) - dt
	if q == company_api.told and (q == "" or company_api.told_in > 0) then return end
	company_api.told, company_api.told_in = q, 10
	pcall(vise.events.emit, "camp_life:stay_out", { q = q })
end
vise.events.on("camp_life:kept_out", function()
	if (company_api.kept_out or 0) > 0 then return end
	company_api.kept_out = 60
	tell("Die Werkstatt nimmt nur deinen registrierten Camper. Scooter Bros. bringt ihn dir.", 6)
end)
-- A place of its own that is free, for one you bought or registered; nil: none.
company_api.own_place = function(van: boolean): string?
	for _, n in SLOTS do if is_own(n) and is_van(n) == van and st[n].model == "" then return n end end
	return nil
end
-- From now on this camper stays where it is left: the game may not clear it, and it is put back after a load.
local function adopt(h: string, bought: boolean?): string?
	local have = slot_of(h)
	if have then return have end
	if not gen or on_mission() then return nil end
	local papers = Look.papers(h)
	if papers then for _, n in SLOTS do if st[n].reg == papers then company_api.same(n, h) return n end end end
	local model = model_of(h)
	-- Right after a load we may not have looked yet: one of a kept kind, where a kept one was left, is that one and no new one.
	-- Else it would take the place of another camper of yours, and be made once more where it already stands.
	local x, y, z = pos(h)
	local known, known_d = nil, 6
	for _, n in SLOTS do
		local s = st[n]
		if s.model ~= "" and plain(s.model) == model and s.lost ~= 1 and not (s.reg and (papers or s.camp ~= 1)) and not exists(live[n].h) then
			local d = dist(x, y, z, s.x, s.y, s.z)
			if d < known_d then known, known_d = n, d end
		end
	end
	local one = vise.storage.get("stand_in") -- this mod was loaded anew while you were on the road with a stand-in
	if not known and not papers and type(one) == "table" and one.id == company_api.hex(h) then
		local s = st[one.slot]
		if s and s.reg and plain(s.model) == model and not exists(live[one.slot].h) then known = one.slot end
	end
	if known then
		live[known].h, live[known].back = h, true
		live[known].double = st[known].reg ~= nil or nil -- at the camp of a registered one, and not registered: its stand-in
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
		log(known .. " is the one you are in")
		return known
	end
	if company_api.gt_keeps(h) then return nil end -- another mod's camper takes the place of none of yours
	local van = model == VOYAGER
	local name = ""
	if bought or papers then name = company_api.own_place(van) or "" end -- a place of its own; for a bought one there is one, the garage looked
	if name == "" then
		if bought then return nil end
		-- a free place, else that of the one you have not used for longest; the one with a camp goes last
		local list, best = if van then LAST_VANS else LAST_RVS, math.huge
		for i, n in list do
			if not van and i > RVS_KEPT and not company_api.gt() then break end
			local s = st[n]
			local worth = if s.model == "" then i - 100 else s.used + (if s.camp == 1 or s.reg then 1e6 else 0)
			if worth < best then name, best = n, worth end
		end
		if st[name].model ~= "" then log("no longer kept: " .. (info(st[name].model) :: any).name .. " (" .. name .. ")") end
	end
	local old = live[name].h
	if old and exists(old) and not st[name].reg then try("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(old)) end
	company_api.fitted(name)
	st[name] = empty_slot()
	st[name].model, st[name].reg = (info(model) :: any).model, papers
	st[name].used = newest() + 1
	st.names[name] = nil
	live[name] = { h = h, wreck = 0, note = 0, tries = 0, couple = 0 }
	try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
	note(name, h)
	log(name .. " is now " .. (info(model) :: any).name)
	return name
end

-- ---- making a vehicle ---------------------------------------------------------------------------------------------

-- still: may it appear there now? Asked right before it does, because you may have turned round; done(nil, true) when not.
local function make(model: string, x: number, y: number, z: number, h: number, done: (string?, boolean?) -> (), still: (() -> boolean)?)
	job = { model = model, x = x, y = y, z = z, h = h, done = done, still = still, t = 0, asked = false }
end
local function tick_job(dt: number)
	local j = job
	if not j then return end
	j.t += dt
	if not j.asked then
		if j.t > 10 then job = nil; log("the model did not load: " .. j.model); j.done(nil) return end
		try("STREAMING::REQUEST_MODEL", "u64->", j.model)
		if try("STREAMING::HAS_MODEL_LOADED", "u64->b", j.model) ~= true then return end
		if j.still and not j.still() then job = nil; j.done(nil, true) return end
		j.before = vehicle_at(j.x, j.y, j.z, 6.0, j.model) -- what stands there already is not the new one
		-- in a huge jam Persistence Grand Theft lets no more cars into the world: this one it does
		if vise.exports.has("persistence_gt_jam.room") then pcall(vise.exports.call, "persistence_gt_jam.room") end
		local r = try("VISE::_CREATE_VEHICLE", "u64,v3,f32->i32", j.model, j.x, j.y, j.z + 0.8, j.h)
		if r == 1 then j.asked, j.t = true, 0 end
		return
	end
	local v = vehicle_at(j.x, j.y, j.z, 6.0, j.model)
	if v and v ~= j.before then
		job = nil
		try("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", j.model)
		try("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", v, true, 0, true)
		j.done(v)
	elseif j.t > 6 then
		job = nil
		log("the vehicle did not arrive: " .. j.model)
		j.done(nil)
	end
end
-- ---- the camp -----------------------------------------------------------------------------------------------------

local ZERO64 = "0x0000000000000000"
-- How big a piece of furniture is, from its own middle: x, y, z of one corner, then of the other.
local sizes: { [number]: { number } } = {}
local function size_of(f: number): (number, number, number, number, number, number)
	local s = sizes[f]
	if not s then
		local lo, hi = buffer.create(16), buffer.create(16)
		local ok = pcall(N, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", vise.mm3_64(FURN[f][1]), lo, hi)
		s = { buffer.readf32(lo, 0), buffer.readf32(lo, 4), buffer.readf32(lo, 8), buffer.readf32(hi, 0), buffer.readf32(hi, 4), buffer.readf32(hi, 8) }
		if not ok or s[4] - s[1] < 0.02 then return -0.3, -0.3, 0, 0.3, 0.3, 0.5 end -- its model is not there yet
		sizes[f] = s
	end
	return s[1], s[2], s[3], s[4], s[5], s[6]
end
-- Nothing of the world or a tree between two places; or whatever else is asked for.
local function clear_line(ax: number, ay: number, az: number, bx: number, by: number, bz: number, what_for: number?): boolean
	local h = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", ax, ay, az, bx, by, bz, what_for or 1 + 256, NONE, 4)
	if type(h) ~= "number" or h == 0 then return true end
	local hit, at, normal, what = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
	local state = try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, at, normal, what, false)
	return state ~= 2 or buffer.readi32(hit, 0) == 0
end
-- What stands below a place, no deeper than to: its height, or nil. skip: a thing that does not count.
local function below(x: number, y: number, from: number, to: number, skip: string?): number?
	local h = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", x, y, from, x, y, to, 1 + 2 + 16, skip or NONE, 4)
	if type(h) ~= "number" or h == 0 then return nil end
	local hit, at, normal, what = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
	local state = try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, at, normal, what, false)
	return if state == 2 and buffer.readi32(hit, 0) ~= 0 then buffer.readf32(at, 8) else nil
end
-- What the use action does where you stand: { k, text, fn, id, world }; id: the game's prompt, world: it hangs at the thing
-- itself, as on a trunk, else it is in the corner of the screen. door: the same for the door of the camper, which has a sign
-- of its own, for the get in action.
local action: any, door: any = nil, nil
local function no_action()
	if action and action.id then if action.world then pcall(Prompt.remove, action.id) else pcall(vise.gameui.prompt_hide, action.id) end end
	action = nil
end
local function no_door()
	if door then Window.sign(nil) end
	door = nil
end
local function drop(h: string)
	try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
	try("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h)) -- it takes a pointer to the handle
end
local function take_away(item: any)
	if item.obj then
		if item.rods then Rods.clear(item) end
		drop(item.obj)
		table.insert(leaving, { h = item.obj, n = 0 })
		item.obj = nil
	end
end
-- stays: it comes back when you do; otherwise it is gone until you build it again.
local function pack_up(why: string, stays: boolean?)
	local c = camp
	if not c then return end
	local n = 0
	Gear.clear()
	for _, item in c.list do
		if item.obj then n += 1 elseif item.asked then table.insert(company_api.late, { item = item, t = 0 }) end
		take_away(item)
	end
	log(string.format("camp packed up (%s), %d things", why, n))
	local name = slot_of(c.camper)
	camp = nil
	no_action()
	no_door()
	if Build then Build.tick(0) end -- it lets you go
	if Company then Company.dissolve() end -- the animals go like the furniture
	if name and not stays and st[name].camp == 1 then st[name].camp = 0; keep() end
end
-- The extension a thing belongs to: the mat to the decoration only as long as you have it from there and have no workout corner;
-- with the corner it comes and goes, also when that is switched off (the user's wish).
local function ext_of(f: number): number?
	if f == MAT and st.mat and not st.ext[WORKOUT] then return DECO end
	return (FURN[f] :: any).ext
end
local function owned(f: number): boolean
	local d: any, ext = FURN[f], ext_of(f)
	return not d.gone and (ext == nil or st.ext[ext] == true and not st.off[ext] and not company_api.options.hides(ext)) and (d.places == nil or Places.count() >= d.places)
end
company_api.has_mat = function(list: { any }, key: any): boolean -- one is enough, wherever you have it from
	for _, e in list do if e[key] == MAT then return true end end
	return false
end
-- What an extension brings you, for the catalogue and for arranging.
company_api.things_of = function(i: number): { number }
	local has = table.clone(EXT[i].has)
	if i == DECO and ext_of(MAT) == DECO then table.insert(has, MAT) end
	return has
end
local function turn_of(e: any): number
	local turn = e[4]
	return if type(turn) == "table" then math.atan2(turn[1] - e[2], -(turn[2] - e[3])) else turn -- its -Y toward that point
end
-- What stands in a camp now: your own or the standard one, without what you have not bought yet.
local function plan_of(model: string): { any }
	local full, plan = Templates.now(model) or st.layouts[model] or CAMPS[model], {}
	for _, e in full do
		if not owned(e[1]) then continue end
		local up = e[5] or 0
		if up > 0 and not (FURN[e[1]] :: any).wall then -- its table is still missing: it goes on the ground
			for _, t in full do
				if (FURN[t[1]] :: any).top and not owned(t[1]) and dist(e[2], e[3], 0, t[2], t[3], 0) < 0.7 then up = 0 end
			end
		end
		local f = e[1]
		if (FURN[f] :: any).role == "sign" then f = if vise.storage.get("no_visits") then 77 else 76 end
		table.insert(plan, { f, e[2], e[3], turn_of(e), up })
	end
	return plan
end
-- A camp may stand on either side of the camper. All places are kept as if it were on the right; on the left it is the mirror
-- image of that, so one arrangement does for both. c.m is 1 on the right and -1 on the left.
-- How far from its middle the camper's side is there; nil where there is none, for example above the bonnet.
local function side_at(c: any, y: number, up: number): number?
	local key = string.format("%.1f %.2f", y, up)
	if c.side[key] then return c.side[key] or nil end
	local ax, ay = at_offset(c.camper, 3.5 * c.m, y, 0)
	local bx, by = at_offset(c.camper, 0, y, 0)
	local h = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", ax, ay, c.floor + up, bx, by, c.floor + up, 2, NONE, 4)
	if type(h) ~= "number" or h == 0 then return nil end
	local hit, at, normal, what = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
	local state = try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, at, normal, what, false)
	if state ~= 2 or buffer.readi32(hit, 0) == 0 or buffer.readstring(what, 0, 16) ~= c.camper then return nil end
	local x = N("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", c.camper, buffer.readf32(at, 0), buffer.readf32(at, 4), buffer.readf32(at, 8))
	x *= c.m
	if x < 0.7 or x > 2.5 then return nil end
	c.side[key] = x
	return x
end
-- A thing for the wall: as high as it may hang, lower until the camper's side is behind all of it, and is flat there: above a
-- window or under the roof something may stick out, and it would hang in front of that. Where the side ends it moves along.
local function on_wall(c: any, e: any): any
	local span = (FURN[e[1]] :: any).span or { 0, 0 }
	local top = e[5] or 0
	if top < 0.5 then top = 1.7 end -- it stood on the ground in an older camp
	if company_api.open_beside(c, e[3] + (span[1] + span[2]) / 2) then -- an open door is in the way of measuring, and it would hang on that
		local wx, wy = at_offset(c.camper, e[2] * c.m, e[3] + (if c.left then span[1] + span[2] else 0), 0)
		return { f = e[1], x = wx, y = wy, z = c.floor + top, h = c.h + c.m * turn_of(e), up = top }
	end
	local function try_at(y: number, flat: boolean): (number?, number?)
		local body = side_at(c, y + (span[1] + span[2]) / 2, 1.3)
		for lower = 0, 1.05, 0.15 do
			local far, near, whole = 0, 9, true
			for _, along in { span[1], (span[1] + span[2]) / 2, span[2] } do
				local s = side_at(c, y + along, top - lower)
				if not s then whole = false break end
				far, near = math.max(far, s), math.min(near, s)
			end
			if whole and (not flat or far - near < 0.05 and (body == nil or far - body < 0.06)) then return far + 0.02, top - lower end
		end
		return nil
	end
	local x, y, up = nil, e[3], top
	for _, flat in { true, false } do
		for _, by in { 0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1, -1 } do
			local tx, tup = try_at(e[3] + by, flat)
			if tx and tup then x, y, up = tx, e[3] + by, tup break end
		end
		if x then break end
	end
	-- on the left it reaches the other way from its own place, so that begins at the other end
	local wx, wy = at_offset(c.camper, (x or e[2]) * c.m, y + (if c.left then span[1] + span[2] else 0), 0)
	return { f = e[1], x = wx, y = wy, z = c.floor + up, h = c.h + c.m * turn_of(e), up = up }
end
-- Where a thing of the camp belongs in the world; nil where the ground is not level with the camper's.
local function place(c: any, e: any): any
	if (FURN[e[1]] :: any).wall then return on_wall(c, e) end
	local x, y, z = at_offset(c.camper, e[2] * c.m, e[3], 0)
	local g = ground_z(x, y, z)
	if not g or math.abs(g - c.floor) > 0.9 then return nil end
	local turn = c.m * turn_of(e)
	-- the game's own prompt at it would hang between it and the camper: half a turn, which nobody sees on a thing with two equal sides
	if (FURN[e[1]] :: any).words == "left" and math.abs(e[2]) < 2.6 and c.m * math.cos(turn) > 0.3 then turn += math.pi end
	return { f = e[1], x = x, y = y, z = g + (e[5] or 0), h = c.h + turn, up = e[5] or 0 }
end
-- The other way round: where a thing stands and how it is turned, as if the camp were on the right.
local function frame_of(c: any, item: any): (number, number, number)
	local x, y = N("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", c.camper, item.x, item.y, item.z)
	local span = if c.left then (FURN[item.f] :: any).span else nil
	return x * c.m, y - (if span then span[1] + span[2] else 0), (c.m * (item.h - c.h) + math.pi) % (2 * math.pi) - math.pi
end
-- left: the side; when it is not said, the one this camper's camp was on the last time.
local function set_up(camper: string, quiet: boolean?, left: boolean?): boolean
	local x, y, z = pos(camper)
	if left == nil then
		local s = slot_of(camper)
		left = s ~= nil and st[s].left == true
	end
	local m = if left then -1 else 1
	local dx, dy, dz = at_offset(camper, 2.6 * m, -1.0, 0)
	local floor = ground_z(dx, dy, dz)
	if not floor or try("ENTITY::IS_ENTITY_IN_WATER", "h->b", camper) == true then
		if not quiet then tell("Hier ist kein guter Platz für ein Camp.") end
		return false
	end
	local model = (info(model_of(camper)) :: any).model
	local plan = plan_of(model)
	local c: any = { camper = camper, model = model, x = x, y = y, z = z, h = heading(camper), floor = floor, list = {}, side = {}, i = 1, t = 0, left = left == true, m = m, quick = quiet == true }
	for _, e in plan do
		local item = place(c, e)
		if item then table.insert(c.list, item) end
	end
	if #c.list < #plan / 2 then
		if not quiet then tell(if left then "Links neben dem Camper ist nicht genug ebener Platz. Versuch die andere Seite." else "Rechts neben dem Camper ist nicht genug ebener Platz. Versuch die andere Seite.") end
		return false
	end
	camp = c
	local name = adopt(camper)
	if name and (st[name].camp ~= 1 or (st[name].left == true) ~= c.left) then st[name].camp, st[name].left = 1, c.left; keep() end
	return true
end
-- Puts a thing down for good.
local function settle(item: any)
	local h = item.obj
	try("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, item.h)
	if item.up > 0 then
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, item.x, item.y, item.z, false, false, false, 0.0)
	else
		try("OBJECT::PLACE_OBJECT_ON_GROUND_PROPERLY", "h,b,b->b", h, true, false)
		-- the ground is for the game also a table that stands there: a pavilion bought after the table stood on top of it
		local _, _, low = size_of(item.f)
		local _, _, z = pos(h)
		if math.abs(z + low - item.z) > 0.35 then
			try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, item.x, item.y, item.z - low, false, false, false, 0.0)
			try("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, item.h)
		end
	end
	try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
end
local function mine(o: string): boolean
	for _, item in camp.list do if item.obj == o then return true end end
	for _, e in leaving do if e.h == o then return true end end
	return false
end
local function tick_camp(dt: number)
	for i = #leaving, 1, -1 do -- the game may need to be asked more than once
		local e = leaving[i]
		e.n += dt
		if not exists(e.h) or e.n > 5 then table.remove(leaving, i) elseif e.n > 1 then drop(e.h) end
	end
	for i = #company_api.late, 1, -1 do -- asked for, and then the camp was packed up
		local e = company_api.late[i]
		e.t += dt
		local h = company_api.arrived(e.item)
		if h then drop(h) end
		if h or e.t > 5 then table.remove(company_api.late, i) end
	end
	local c = camp
	if not c then return end
	if not exists(c.camper) then pack_up("the camper is gone", true) return end
	local x, y, z = pos(c.camper)
	local who = slot_of(c.camper)
	local settling = who and live[who].settle and c.camper ~= current_vehicle() -- the real one takes the stand-in's place just now
	if dist(x, y, z, c.x, c.y, c.z) > 1.5 and not settling then pack_up("driven off") return end
	local px, py, pz = pos(me())
	if dist(px, py, pz, c.x, c.y, c.z) > LEAVE_CAMP_M then pack_up("you left", true) return end
	if c.quick and not c.ready then -- after a load it is there before you see it: the next ones are asked for ahead of their turn
		for k = c.i, math.min(c.i + 11, #c.list) do
			local e = c.list[k]
			if not (e.asked or e.unwanted or company_api.ask_for(e)) then break end
		end
	end
	for n = 1, if c.quick then 12 else 1 do
		if not company_api.next_thing(c, if n == 1 then dt else 0) then break end
	end
end
-- The models of a camp's things: asked for while its camper is still on the way, given back once the camp stands.
company_api.models = function(list: { any }, native: string)
	local seen = {}
	for _, e in list do
		local f = e.f or e[1]
		if not seen[f] then seen[f] = true try(native, "u64->", vise.mm3_64(FURN[f][1])) end
	end
end
company_api.ask_for = function(item: any): boolean
	local sx, sy, sz = item.x, item.y, item.z - (item.low or 0) -- it may be moved before it is there
	if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", vise.mm3_64(FURN[item.f][1]), sx, sy, sz, false) ~= 1 then return false end
	item.asked, item.sx, item.sy, item.sz = true, sx, sy, sz
	return true
end
-- What the game made there and nobody has yet.
company_api.arrived = function(item: any): string?
	for _, mission in { true, false } do
		local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", item.sx, item.sy, item.sz, 0.9, vise.mm3_64(FURN[item.f][1]), 0, mission)
		if exists(o) and not (camp and mine(o)) and not company_api.mounts.mine(o) then return o end
	end
	return nil
end
-- The camp is built one thing after the other. True when this one is done with.
company_api.next_thing = function(c: any, dt: number): boolean
	local item = c.list[c.i]
	if not item then
		if not c.ready then
			log(string.format("camp ready, %d things", #c.list))
			if c.quick then company_api.models(c.list, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED") end
		elseif c.more then log(string.format("%d things in the camp now", #c.list)) end
		c.ready, c.more = true, nil
		return false
	end
	if item.unwanted and not item.asked then table.remove(c.list, c.i) return true end
	c.t += dt
	if not item.asked then
		if company_api.ask_for(item) then c.t = 0
		elseif c.t > 4 then
			log("the game did not take " .. FURN[item.f][1])
			table.remove(c.list, c.i)
			c.t = 0
		end
		return false
	end
	local h = company_api.arrived(item)
	if h then
		item.obj = h
		if item.unwanted then take_away(item) table.remove(c.list, c.i)
		else
			if item.coming then Build.arrived(item) else settle(item) end
			c.i += 1
		end
	elseif c.t > 5 then
		log("did not appear: " .. FURN[item.f][1])
		table.remove(c.list, c.i)
	else
		return false
	end
	c.t = 0
	return true
end

-- ---- arranging the camp ---------------------------------------------------------------------------------------------

-- rows: { words, what it does, true when it can't be chosen }. title: what stands above them; else what you chose to get here.
local function show(rows: { any }, title: string?, note: string?, look: string?, about: any?) Window.list(rows, title, note, look, about) end
-- The camp as it stands, for saving; nil while it is still being built. What is switched off keeps its place, here or in the settings.
local function layout_now(): any
	local c = camp
	if not c or c.list[c.i] then return nil end
	local list = {}
	for _, item in c.list do
		local ox, oy, turn = frame_of(c, item)
		table.insert(list, { item.f, ox, oy, turn, item.up })
	end
	for _, e in Templates.now(c.model) or st.layouts[c.model] or CAMPS[c.model] do
		local ext = ext_of(e[1])
		if ext and st.ext[ext] and (st.off[ext] or company_api.options.hides(ext)) and #list < ITEM_MAX then table.insert(list, { e[1], e[2], e[3], turn_of(e), e[5] or 0 }) end
	end
	return list
end
local function keep_standard(model: string): (any) -> boolean
	return function(list: any): boolean
		local before = st.layouts[model]
		st.layouts[model] = list
		if keep() then return true end
		st.layouts[model] = before
		return false
	end
end

-- The nth free place on the ground near a place in the camp: clear of the furniture, of roofs and of the camper.
local function free_spot(x: number, y: number, nth: number): (number, number, number)
	local c = camp
	local floor = if c then c.floor else select(3, pos(me())) - 1
	local s, k = if c then math.sin(c.h) else 0, if c then math.cos(c.h) else 1
	local function free(tx: number, ty: number): boolean
		if not c then return true end
		local dx, dy = tx - c.x, ty - c.y
		local back, front = company_api.length(c.camper)
		local px, py = k * dx + s * dy, k * dy - s * dx
		if px < 2.1 and px > -2.1 and py > back - 0.6 and py < front + 0.6 then return false end
		for _, item in c.list do
			if (FURN[item.f] :: any).wall or item.up > 0.2 then continue end
			local x1, y1, _, x2, y2 = size_of(item.f)
			local is, ik = math.sin(item.h), math.cos(item.h)
			local ix, iy = tx - item.x, ty - item.y
			local lx, ly = ik * ix + is * iy, ik * iy - is * ix
			if lx > x1 - 0.45 and lx < x2 + 0.45 and ly > y1 - 0.45 and ly < y2 + 0.45 then return false end
		end
		return true
	end
	for _, d in { 0.8, 1.4, 2.0, 2.7, 3.5, 4.5, 6 } do
		for turn = 0, 7 do
			local tx, ty = x + math.cos(turn * math.pi / 4) * d, y + math.sin(turn * math.pi / 4) * d
			local g = if free(tx, ty) then ground_z(tx, ty, floor + 0.6) else nil
			if g and math.abs(g - floor) < 0.7 then
				nth -= 1
				if nth <= 0 then return tx, ty, g end
			end
		end
	end
	return x + 0.9 * nth, y + 0.9, floor
end
-- ---- extensions -----------------------------------------------------------------------------------------------------

local function extend(model: string, list: { any }, i: number)
	for _, d in CAMPS[model] do
		if ext_of(d[1]) == i and #list < ITEM_MAX and not (d[1] == MAT and company_api.has_mat(list, 1)) then
			table.insert(list, { d[1], d[2], d[3], turn_of(d), d[5] or 0 })
			local top = (FURN[d[1]] :: any).top
			if top then -- what lay on the ground there goes on the table
				for _, o in list do
					if o[1] ~= d[1] and not (FURN[o[1]] :: any).top and (o[5] or 0) == 0 and dist(o[2], o[3], 0, d[2], d[3], 0) < 0.5 then o[5] = top end
				end
			end
		end
	end
end
local function price_of(e: any): number return if Places.count() >= 20 then math.floor(e.price * 0.8) else e.price end
-- Only what belongs to that extension comes into the camp that stands, or goes out of it; the rest stays as it is.
local function bring(i: number)
	local c = camp
	if not c then return end
	local new, by_ext = {}, function(list: { any }) local out = {} for _, e in list do if ext_of(e[1]) == i then table.insert(out, e) end end return out end
	new = by_ext(plan_of(c.model))
	if #new == 0 then for _, e in by_ext(CAMPS[c.model]) do table.insert(new, { e[1], e[2], e[3], turn_of(e), e[5] or 0 }) end end
	for _, e in new do
		local item = if #c.list < ITEM_MAX and not (e[1] == MAT and company_api.has_mat(c.list, "f")) then place(c, e) else nil
		if not item then continue end
		table.insert(c.list, item)
		c.more = true
		local top = (FURN[e[1]] :: any).top
		if top then for _, o in c.list do -- what lay on the ground there goes on the table
			if o.obj and o.up == 0 and not (FURN[o.f] :: any).top and dist(o.x, o.y, 0, item.x, item.y, 0) < 0.5 then
				o.up = top
				o.z += top
				settle(o)
			end
		end end
	end
end
local function put_off(i: number)
	local c = camp
	if not c then return end
	for k = #c.list, 1, -1 do
		local item = c.list[k]
		if ext_of(item.f) ~= i then continue end
		if item.asked and not item.obj then item.unwanted = true continue end -- it goes as soon as it comes
		take_away(item)
		table.remove(c.list, k)
		if k < c.i then c.i -= 1 end
		local top = (FURN[item.f] :: any).top
		if top then for _, o in c.list do -- what lay on it comes down
			if o.obj and o.up > 0 and not (FURN[o.f] :: any).wall and dist(o.x, o.y, 0, item.x, item.y, 0) < 0.9 then
				o.z -= o.up
				o.up = 0
				settle(o)
			end
		end end
	end
end
local function switch(i: number)
	if not st.ext[i] then return end
	st.off[i] = if st.off[i] then nil else true
	if not keep() then st.off[i] = if st.off[i] then nil else true return end
	log(EXT[i].name .. (if st.off[i] then " switched off" else " switched on"))
	if st.off[i] then put_off(i) else bring(i) end
end
-- Switched in the settings while a camp stands: its things go or come like in the catalogue, once no window is open.
company_api.follow_options = function()
	local on = company_api.options.now.workshop
	if company_api.workshop_was == nil then company_api.workshop_was = on end
	if on == company_api.workshop_was or Window.is_open() then return end
	company_api.workshop_was = on
	log("workshop " .. (if on then "on" else "off") .. " in the settings")
	for i in EXT do if i == 15 and st.ext[i] and not st.off[i] then if on then bring(i) else put_off(i) end end end
end
local function buy_ext(i: number)
	local e = { name = EXT[i].name, price = price_of(EXT[i]) }
	if st.ext[i] then return end
	if not gen then tell("Der Spielstand wird noch gelesen. Gleich noch einmal versuchen.") return end
	company_api.saves.tell()
	if bank(e.price) < e.price then tell(string.format(tr("Dafür fehlt Geld ($%d)."), e.price)) return end
	-- written down first, paid second: it is taken back when the payment fails
	local before = encode(st)
	st.ext[i], st.off[i] = true, nil
	for model, list in st.layouts do extend(model, list, i) end -- camps you arranged yourself get it at its usual place
	if not keep() then st = decode(before) return end
	if not pay(e.price) then st = decode(before) keep() return end
	for _, c in CAMPERS do Templates.each(c.model, function(list) extend(c.model, list, i) end) end
	log(e.name .. " gekauft. Gilt für alle deine Camper.")
	bring(i)
end
-- The catalogue on the table: a page for a newer version, if there is one, and one for each extension, ordered with its button and switched off and on again later. It
-- stays open at its page, and opens where you left it, also after a new start.
local function catalog(first: number?)
	local up = company_api.update
	if not first then up.look() end
	local book: any = { turned = false } -- the window, how many pages are in front of the extensions, and whether you have leafed
	local function pages(): { any }
		local list: { any } = {}
		local news = up.page(function() catalog(1) end)
		if news then table.insert(list, news) end
		book.front = #list
		for i, e in EXT do
			local names, seen = {}, {}
			for _, f in company_api.things_of(i) do if not seen[FURN[f][2]] and not (FURN[f] :: any).gone then seen[FURN[f][2]] = true table.insert(names, tr(FURN[f][2])) end end
			local has, head = tr("Dabei: ") .. table.concat(names, ", ") .. "." .. (if (e :: any).note then "\n\n" .. tr((e :: any).note) else ""), company_api.upper(tr(e.name))
			local page = #list + 1
			if company_api.options.hides(i) then table.insert(list, { head, has, tag = "In den Einstellungen ausgeschaltet", hidden = true } :: any)
			elseif st.ext[i] then
				local off = st.off[i] == true
				table.insert(list, { head, has, if off then "Aufstellen" else "Einpacken", function() Window.pages.sound("schalter") switch(i) catalog(page) end,
					tag = if off then "Ausgeschaltet" else "Gekauft und an", good = not off, owned = true } :: any)
			else table.insert(list, { head, has .. "\n\n" .. tr("Gilt für alle deine Camper."), "Kaufen", function() buy_ext(i) catalog(page) end, tag = string.format("$%d", price_of(e)) } :: any) end
		end
		return list
	end
	local list = pages()
	local left = tonumber(vise.storage.get("catalog_page")) or 1
	local i = first or if up.unseen() then 1 else left + book.front
	book.view = Window.book(list, false, i, function(n: number)
		book.turned = true
		if n > book.front then vise.storage.set("catalog_page", n - book.front) end
	end, "katalog", book.front)
	if i <= book.front then up.seen() end
	-- What GitHub says comes a moment later: the page slips in at the front, and the others move back by one.
	company_api.catalog_tick = function(dt: number)
		if not Window.shows(book.view) or not up.tick(dt) then return end
		local before, shown = book.front, book.view.i
		local fresh = pages()
		local to = shown + book.front - before
		if before == 0 and book.front > 0 and not book.turned and up.unseen() then to = 1 up.seen() end
		book.view.front = book.front
		Window.rewrite(book.view, fresh, to)
	end
end

-- ---- inside -------------------------------------------------------------------------------------------------------

local function heal(share: number)
	local p = me()
	local now = try("ENTITY::GET_ENTITY_HEALTH", "h->i32", p)
	local full = try("ENTITY::GET_ENTITY_MAX_HEALTH", "h,b->i32", p, false)
	if type(now) ~= "number" or type(full) ~= "number" or full <= 0 then log("health can't be read") return end
	local want = math.min(full, math.floor(now + full * share))
	if want > now then
		try("ENTITY::SET_ENTITY_HEALTH", "h,i32,u64,u64,b,b->", p, want, ZERO64, ZERO64, false, false)
	end
	if share >= 1 then try("PED::_RESTORE_PED_STAMINA", "h,f32->", p, 100.0) end
	log(string.format("health %d -> %d of %d", now, want, full))
end
local function eat()
	if st.snacks < 1 then tell("Keine Snacks mehr da.") return end
	st.snacks -= 1
	heal(SNACK_HEAL)
	keep()
	log(string.format("Das tat gut. Noch %d Snacks übrig.", st.snacks))
end
local function fill()
	local n = SNACK_MAX - st.snacks
	if n > 0 and pay(n * SNACK_PRICE) then
		st.snacks = SNACK_MAX
		keep()
		log(string.format("Vorräte aufgefüllt für $%d.", n * SNACK_PRICE))
	end
end
-- What the game says about how fit you are, for the log. It has no command that names tiredness: comparing these lines
-- before and after a night in a safehouse bed can show where it is.
local function condition(when: string)
	local p, out = me(), {}
	for _, q in { { "stamina", "PED::_GET_PED_STAMINA" }, { "of", "PED::_GET_PED_MAX_STAMINA" },
		{ "recharge", "PED::_GET_STAMINA_RECHARGE_MULTIPLIER" }, { "depletion", "PED::_GET_STAMINA_DEPLETION_MULTIPLIER" } } do
		local v = try(q[2], "h->f32", p)
		table.insert(out, q[1] .. " " .. (if type(v) == "number" then string.format("%.2f", v) else "?"))
	end
	local focus = try("PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER", "h,i32->f32", p, 0)
	table.insert(out, "focus " .. (if type(focus) == "number" then string.format("%.2f", focus) else "?"))
	log("condition " .. when .. ": " .. table.concat(out, ", "))
end
local function may_sleep(): boolean
	if on_mission() then tell("Während einer Mission geht das nicht.") return false end
	if wanted() then tell("Erst die Polizei abschütteln.") return false end
	return true
end
-- On to that time, never back.
local function wake(to: number, minute: number, tomorrow: boolean)
	condition("before sleep")
	-- SET_CLOCK_TIME keeps the date, so past midnight the day is moved on first
	if tomorrow then N("CLOCK::ADVANCE_CLOCK_TIME_TO", "i32,i32,i32->", 0, 0, 0) end
	N("CLOCK::SET_CLOCK_TIME", "i32,i32,i32,b->", to, minute, 0, true)
	heal(1)
	try("PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER", "h,i32,f32,b,b->", me(), 0, 100.0, true, false)
	condition("after sleep")
	Diary.night(Places.here())
	save_in = 3
	log("Ausgeschlafen: Gesundheit, Ausdauer und Fokus sind voll. Es wird gespeichert.")
end

local lying: any = nil -- { ped, v, bed }
local CLIP = "ambient@scenarios@lying@ground@sleep@pillow@%s_a@average@base"
local SCENARIO = 0xCFA764BC -- "lying ground sleep pillow"
local function put_at(ped: string, v: string, x: number, y: number, z: number, h: number)
	local wx, wy, wz = at_offset(v, x, y, z)
	try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, wx, wy, wz, false, false, false, 0.0)
	try("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, heading(v) + h)
end
-- Up again, whatever happened: it never leaves you held.
local function get_up()
	local l = lying
	lying, busy = nil, false
	if not l or not exists(l.ped) then return end
	company_api.clips.stop(l.ped)
	try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", l.ped, false, false)
	try("ENTITY::DETACH_ENTITY", "h,b,b->", l.ped, false, false)
	try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", l.ped, 0, 0, heading(l.ped), 2, true)
	if exists(l.v) then put_at(l.ped, l.v, l.bed.sx, l.bed.sy, l.bed.sz + 0.05, l.bed.sh) end
	try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", l.ped, true, true, false)
	try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", l.ped, false)
end
-- Fixed to the camper, the clip itself lies down: z is a person's middle above the mattress, as standing (0.97), your head is behind you.
local function fix_to(ped: string, v: string, b: any)
	local w = b.way or { b.x, b.y, b.z, b.h }
	try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", ped, v, 0, w[1], w[2], w[3], 0, 0, w[4], false, false, false, true, 2)
	if try("ENTITY::IS_ENTITY_ATTACHED", "h->b", ped) ~= true then
		log("not fixed to the bed")
		put_at(ped, v, w[1], w[2], w[3], w[4])
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
	end
end
local function lie_down(v: string, b: any)
	local ped = me()
	lying, busy = { ped = ped, v = v, bed = b }, true
	try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", ped, false, false, false) -- or the mattress pushes you off
	fix_to(ped, v, b)
	local dict = string.format(CLIP, if try("PED::IS_PED_MALE", "h->b", ped) == true then "male" else "female")
	local how = company_api.clips.play(ped, dict, "base", { loop = true, blend_in = 0.25, seated = true })
	if how == "unavailable" then
		try("TASK::TASK_START_SCENARIO_IN_PLACE_HASH", "h,u32,i32,b,u32,f32,b->", ped, SCENARIO, -1, true, 0, heading(ped), false)
		log("asleep by the scenario")
	else log("asleep by the clip: " .. how) end
end
-- As in a safehouse, with the game's own scene (camp_life_sleep). The old way, where that can't be had: eight hours, no questions
-- asked. bed: where you lie; without one the time just passes.
local function sleep(v: string?, bed: any, old_way: boolean?)
	if busy or not may_sleep() then return end
	local hour, minute = N("CLOCK::GET_CLOCK_HOURS", "->i32"), N("CLOCK::GET_CLOCK_MINUTES", "->i32")
	local to, tomorrow = (hour + SLEEP_HOURS) % 24, hour + SLEEP_HOURS >= 24
	if not (v and bed) then wake(to, minute, tomorrow) return end
	if not old_way and Bed.start(v, bed) then busy = true return end
	if bed.seat then wake(to, minute, tomorrow) return end -- asleep in the chair
	lie_down(v, bed)
	local l = lying
	vise.timer.after(3500, function()
		if lying ~= l then return end
		if may_sleep() then pcall(wake, to, minute, tomorrow) end
	end)
	vise.timer.after(6000, function() if lying == l then get_up() end end)
end
local function tick_save(dt: number)
	if not save_in then return end
	save_in -= dt
	if save_in > 0 then return end
	save_in = nil
	if on_mission() or wanted() then log("no save: mission or wanted") return end
	local r = try("MISC::_REQUEST_SCRIPT_SAVE", "->b")
	log("save asked for: " .. tostring(r))
	if r ~= true then tell("Das Spiel wollte gerade nicht speichern.") end
end
-- The clock also jumps when you sleep in a safehouse, or by another mod; at a camper that saves too.
local clock: number? = nil
local function watch_clock(at_camper: boolean)
	local t = N("CLOCK::GET_CLOCK_HOURS", "->i32") * 60 + N("CLOCK::GET_CLOCK_MINUTES", "->i32")
	if clock and not save_in and not busy then
		local jump = (t - clock) % 1440
		if jump > 90 and jump < 1350 then
			condition("after the clock jumped")
			if at_camper then save_in = 6 end
		end
	end
	clock = t
end

-- ---- guns -----------------------------------------------------------------------------------------------------------
-- The locker first writes a gun down and then takes it from you, and the other way round when you take it out: if
-- anything goes wrong in between, you have it twice, never not at all. Ammunition stays with you.

local gun_wait: any = nil
local function gun_name(key: number): string
	for _, g in GUNS do if g[1] == key then return g[2] end end
	return string.format("%08X", key)
end
local function carries(key: number): boolean return try("WEAPON::IS_PED_CARRYING_WEAPON", "h,u32->b", me(), key) == true end
local function gun_in(key: number)
	if gun_wait then return end
	if #st.guns >= GUN_MAX then tell("Der Waffenschrank ist voll.") return end
	local inv = try("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED", "h->i32", me())
	local guid = if inv then try("INVENTORY::_INVENTORY_FIND_GUID_FROM_ITEMID", "i32,u32->h", inv, key) else nil
	if type(guid) ~= "string" or guid == NONE then tell("Die Waffe lässt sich nicht ablegen.") return end
	table.insert(st.guns, key)
	if not keep() then table.remove(st.guns) return end
	try("WEAPON::_REMOVE_WEAPON_FROM_PED_BY_GUID", "h,buf,u32->i32", me(), buffer.fromstring(guid), vise.joaat("REMOVE_REASON_DEFAULT"))
	gun_wait = { key = key, into = true, t = 0 }
end
local function gun_out(i: number)
	if gun_wait then return end
	local key = st.guns[i]
	if carries(key) then tell("So eine hast du schon dabei.") return end
	-- 0: only where there is room, so it never pushes another gun out
	if try("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", me(), key, 1, 0) ~= 1 then
		tell("Das Spiel gibt sie gerade nicht heraus.") return
	end
	gun_wait = { key = key, into = false, t = 0 }
end
local function tick_guns(dt: number)
	local w = gun_wait
	if not w then return end
	w.t += dt
	if carries(w.key) ~= w.into then
		gun_wait = nil
		if not w.into then
			local i = table.find(st.guns, w.key)
			if i then table.remove(st.guns, i) end
			keep()
		end
		log(gun_name(w.key) .. (if w.into then " put in" else " taken out"))
		log(gun_name(w.key) .. (if w.into then " liegt im Schrank." else " genommen."))
	elseif w.t > 4 then
		gun_wait = nil
		log(gun_name(w.key) .. ": nothing happened")
		if w.into then
			local i = table.find(st.guns, w.key)
			if i then table.remove(st.guns, i) end
			keep()
			tell("Die Waffe lässt sich nicht ablegen.")
		else
			tell("Kein Platz am Körper. Leg zuerst eine Waffe ab.")
		end
	end
end
local function take_gun()
	local rows = {}
	for i, key in st.guns do table.insert(rows, { gun_name(key), function() gun_out(i) end }) end
	if #rows == 0 then tell("Der Waffenschrank ist leer.") else show(rows, "Waffe nehmen", nil, "koffer") end
end
local function guns_menu() -- only where the game's own can't be had
	show({
		{ "Waffe ablegen", function()
			local rows = {}
			for _, g in GUNS do
				if #rows < 11 and carries(g[1]) then table.insert(rows, { g[2], function()
					show({ { "Ablegen, Aufsätze gehen verloren", function() gun_in(g[1]) end }, { "Abbrechen", function() end } })
				end }) end
			end
			if #rows == 0 then tell("Du hast keine Waffe dabei, die hier hineinpasst.") else show(rows, "Waffe ablegen", nil, "koffer") end
		end },
		{ string.format(tr("Waffe nehmen (%d)"), #st.guns), take_gun },
	}, "Waffenschrank", nil, "koffer")
end

-- ---- clothes --------------------------------------------------------------------------------------------------------
-- An outfit is the list of worn pieces only. Body, head and hair are always today's, so a new haircut stays.

local BASE = "44E21C90" -- the usual state of a piece, left out in the save
local dressing: any = nil
-- The pieces in an outfit collection as "SSSSSSSSKKKKKKKK" (state, kit). all: body, head and hair too.
local function kits_of(coll: number, all: boolean): { string }?
	local out = buffer.create(64) -- the game writes 24 bytes
	if try("MISC::_GET_ELEMENTS_OF_OUTFIT", "i32,buf,i32->b", coll, out, if all then 1 else 0) ~= true then return nil end
	local at = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 4294967296
	local head = if at ~= 0 then vise.memory.read(at, 0x28) else nil
	if not head then return nil end
	local n = buffer.readu32(head, 0x08)
	if n < 1 or n > 100 then return nil end
	local data = vise.memory.read(at + 0x28, n * 8)
	if not data then return nil end
	local list = {}
	for i = 0, n - 1 do
		table.insert(list, string.format("%08X%08X", buffer.readu32(data, i * 8 + 4), buffer.readu32(data, i * 8)))
	end
	return list
end
local function release(coll: number) try("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", coll) end
-- What you wear: the clothes, and everything else (body, head, hair).
local function worn(): ({ string }?, { string }?)
	local coll = try("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
	if type(coll) ~= "number" then return nil, nil end
	local clothes, all = nil, nil
	if try("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", me(), coll) == true then
		clothes, all = kits_of(coll, false), kits_of(coll, true)
	end
	release(coll)
	if not clothes or not all then return nil, nil end
	local rest = {}
	for _, k in all do if not table.find(clothes, k) then table.insert(rest, k) end end
	return clothes, rest
end
local function outfit_keep()
	local clothes = worn()
	if not clothes then tell("Das Outfit lässt sich gerade nicht lesen.") return end
	local short = {}
	for _, k in clothes do table.insert(short, if string.sub(k, 1, 8) == BASE then string.sub(k, 9) else k) end
	table.insert(st.outfits, { who = model_of(me()), kits = short })
	if keep() then log("Outfit gemerkt.") else table.remove(st.outfits) end
end
local function outfit_wear(o: any, hold: boolean?) -- hold: only got ready, until the hold is taken off
	if dressing then return end
	local _, rest = worn()
	if not rest or #rest == 0 then tell("Umziehen geht gerade nicht.") return end
	local coll = try("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
	if type(coll) ~= "number" then tell("Umziehen geht gerade nicht.") return end
	for _, k in rest do try("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", coll, "0x" .. k) end
	local taken = 0
	for _, k in o.kits do
		if try("MISC::_INSERT_OUTFIT_COLLECTION_ITEM", "i32,u64->b", coll, "0x" .. (if #k == 8 then BASE .. k else k)) == true then taken += 1 end
	end
	if taken < #o.kits or try("VISE::_LOAD_OUTFIT_COLLECTION", "i32->b", coll) ~= true then
		release(coll)
		log(string.format("outfit not loaded, %d of %d pieces", taken, #o.kits))
		tell("Dieses Outfit hat das Spiel gerade nicht geladen.")
		return
	end
	dressing = { coll = coll, t = 0, hold = hold }
end
local function tick_dressing(dt: number)
	local d = dressing
	if not d then return end
	d.t += dt
	d.req = d.req or try("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION", "i32->h", d.coll)
	if d.req and try("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", d.req) == true then
		if d.hold then return end
		try("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", me(), d.req, false)
		log("Umgezogen.")
	elseif d.t < 5 then
		return
	else
		tell("Dieses Outfit hat das Spiel gerade nicht geladen.")
	end
	release(d.coll)
	dressing = nil
end
local function clothes_menu()
	local rows, who = {}, model_of(me())
	local mine_now = {}
	for i, o in st.outfits do if o.who == who then table.insert(mine_now, i) end end
	if #st.outfits < OUTFIT_MAX then table.insert(rows, { "Aktuelles Outfit merken", outfit_keep }) end
	for n, i in mine_now do table.insert(rows, { string.format(tr("Outfit %d anziehen"), n), function() outfit_wear(st.outfits[i]) end }) end
	if #mine_now > 0 then table.insert(rows, { "Outfit löschen", function()
		local del = {}
		for n, i in mine_now do table.insert(del, { string.format(tr("Outfit %d löschen"), n), function()
			table.remove(st.outfits, i)
			keep()
			log("Outfit gelöscht.")
		end }) end
		show(del, "Outfit löschen", nil, "spind")
	end }) end
	if #rows == 0 then tell("Alle Plätze sind mit Outfits der anderen Figur belegt.") else show(rows, "Kleidung", nil, "spind") end
end

-- The game's own wardrobe, as at a closet in a safehouse; our own outfits where that can't be had. You are shown at x, y, z,
-- looking to h.
local dressed_up = false
local function wardrobe(x: number, y: number, z: number, h: number)
	if on_mission() then tell("Während einer Mission geht das nicht.") return end
	if Stock.wardrobe(x, y, z, h, function() busy, dressed_up = false, false clothes_menu() end) then busy, dressed_up = true, true else clothes_menu() end
end
local function tick_wardrobe(dt: number)
	Stock.tick(dt)
	company_api.bell.tick(dt)
	company_api.meditate.tick(dt)
	company_api.safe("fridge", company_api.fridge.tick, dt)
	if dressed_up and not Stock.wardrobe_open() then busy, dressed_up = false, false end
end

-- ---- things in the camp you can use -----------------------------------------------------------------------------------

local function fridge_menu()
	local rows = { { string.format(tr("Snack essen (%d)"), st.snacks), eat } }
	if st.snacks < SNACK_MAX then
		table.insert(rows, { string.format(tr("Vorräte auffüllen $%d"), (SNACK_MAX - st.snacks) * SNACK_PRICE), fill })
	end
	show(rows, "Kühlbox", nil, "kuehl")
end
local function rod_menu()
	if carries(ROD) then tell("Deine Angel hast du schon dabei. Such dir Wasser.") return end
	local r = try("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", me(), ROD, 1, 0)
	log("fishing rod: " .. tostring(r))
	if r ~= 1 then tell("Das Spiel gibt die Angel gerade nicht heraus.") end
end
-- In a block of their own: a script may have 200 local names at the most, and this one is close to that.
local USE: any = nil
do
	local function shower(item: any)
		if camp and item and company_api.shower.start(item, camp) then log("showering") return end -- the scene
		local p = me() -- there is no room to stand: clean at once
		try("PED::CLEAR_PED_BLOOD_DAMAGE", "h->", p)
		try("PED::CLEAR_PED_ENV_DIRT", "h->", p)
		log("Frisch geduscht.")
	end
	-- Into the tent, to sit there or lie down. All in its own frame; its way out is toward its -Y. What goes on in there: camp_life_tent
	-- and camp_life_sleep; way: the old way of lying there, when the new one can't be.
	local function tent(item: any)
		if busy then return end
		if on_mission() then tell("Während einer Mission geht das nicht.") return end
		local bed = { way = { 0, 0.05, 0.97, 0 }, sx = 0, sy = -2.0, sz = 1.0, sh = math.pi, tent = true }
		if Bed.enter(item.obj, bed) then busy = true else sleep(item.obj, bed) end
	end
	-- Turned round, it says the opposite: other campers stay away. The ranger and the animals don't care.
	local function turn_sign(item: any)
		local c = camp
		if not c or c.list[c.i] then return end
		local off = not vise.storage.get("no_visits")
		vise.storage.set("no_visits", if off then true else nil)
		log("other campers " .. (if off then "stay away" else "are welcome"))
		take_away(item)
		table.remove(c.list, table.find(c.list, item) :: number)
		table.insert(c.list, { f = if off then 77 else 76, x = item.x, y = item.y, z = item.z, h = item.h, up = item.up })
		c.i = #c.list
	end
	local function closet(item: any) -- its doors open to its -Y; you stand in front of them with your back to it
		local x, y, z = company_api.front_of(item)
		x, y = x + math.sin(item.h) * 0.8, y - math.cos(item.h) * 0.8
		wardrobe(x, y, ground_z(x, y, z) or item.z, item.h + math.pi)
	end
	USE = { catalog = { "Campingkatalog ansehen", function() catalog() end }, map = { "Landkarte ansehen", function() Places.menu() end },
		bowl = { "Futternapf", function(item: any) Company.menu(item) end }, tent = { "Zelt betreten", tent }, sign = { "Schild umdrehen", turn_sign }, fridge = { "Vorräte", function(item: any) company_api.open_cooler(item) end }, guns = { "Waffenschrank", guns_menu }, clothes = { "Kleidung", closet },
		mat = { "Meditieren", function(item: any) if not company_api.meditate.start(item) then Sport.sit(item) end end },
		diary = { "Reisetagebuch lesen", function() Diary.open() end },
		workshop = { "Werkstatt", function() if camp then company_api.tuning.start(camp.camper) end end },
		fish = { "Angel nehmen", rod_menu }, shower = { "Duschen", shower },
		curls = { "Hanteltraining", function(item: any) if camp then company_api.curls.start(item, camp.list) end end } }
end

-- ---- trailer --------------------------------------------------------------------------------------------------------
-- Coupling is the game's own business. What hangs on a kept camper is remembered and hung on again after a load.

local function coupled(v: string): boolean return try("VEHICLE::IS_VEHICLE_ATTACHED_TO_TRAILER", "h->b", v) == true end
local function length(h: string): (number, number) -- how far it reaches behind and ahead of its middle
	local lo, hi = buffer.create(16), buffer.create(16)
	local ok = pcall(N, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", model_of(h), lo, hi)
	if not ok then return 0, 0 end
	return buffer.readf32(lo, 4), buffer.readf32(hi, 4)
end
-- Where its back wall really is, at the height of z: a ladder, a bumper or a spare wheel reach further, and words hung there
-- would float in the air. Measured once for each model; nil: nothing was hit, then the end of the model counts.
company_api.back_walls = {}
company_api.back_wall = function(v: string, back: number, z: number): number?
	local known = company_api.back_walls
	local model = model_of(v)
	if known[model] ~= nil then return known[model] or nil end
	local ax, ay = at_offset(v, 0, back - 0.8, 0)
	local bx, by = at_offset(v, 0, back + 2.0, 0)
	local h = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", ax, ay, z, bx, by, z, 2, NONE, 4)
	if type(h) ~= "number" or h == 0 then return nil end
	local hit, at, normal, what = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
	local state = try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, at, normal, what, false)
	if state ~= 2 then return nil end
	if buffer.readi32(hit, 0) == 0 then known[model] = false return nil end
	if buffer.readstring(what, 0, 16) ~= v then return nil end -- somebody stands in between: look again later
	local _, y = N("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", v, buffer.readf32(at, 0), buffer.readf32(at, 4), buffer.readf32(at, 8))
	known[model] = y
	log(string.format("back wall of %s: %.2f, the model ends at %.2f", model, y, back))
	return y
end
-- ---- the campers that stay --------------------------------------------------------------------------------------------

local function put_back(name: string)
	local s, l = st[name], live[name]
	l.tries += 1
	log("putting back " .. name)
	local things = if s.camp == 1 then plan_of((info(s.model) :: any).model) else {}
	company_api.models(things, "STREAMING::REQUEST_MODEL")
	make(s.model, s.x, s.y, s.z - 0.5, s.h, function(v: string?)
		if not v or st[name] ~= s then company_api.models(things, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED") return end
		l.h = v
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", v, true, true)
		look_put(name, v)
		l.back, l.dress = true, 1.5 -- right after it was made the game may still be fitting parts of its own
		if is_own(name) then try("VEHICLE::SET_VEHICLE_IS_STOLEN", "h,b->", v, false) end
		if s.trailer == "" then return end
		if s.trailer == VOYAGER or Trailer.is(s.trailer) then l.couple = 30 return end -- it comes on its own
		local x, y, z = at_offset(v, 0, -10.5, 0)
		make(s.trailer, x, y, z - 0.5, s.h, function(t: string?)
			if not t or not exists(v) then return end
			try("VEHICLE::ATTACH_VEHICLE_TO_TRAILER", "h,h,f32->", v, t, 8.0)
			log("trailer put back")
		end)
	end)
end
company_api.put_back = put_back
local function tick_kept(dt: number)
	if not gen then return end
	local px, py, pz = pos(me())
	company_api.strangers(dt)
	for _, name in SLOTS do
		local s, l = st[name], live[name]
		if s.model == "" then continue end
		if l.h and exists(l.h) then
			local h = l.h :: string
			local dead = try("ENTITY::IS_ENTITY_DEAD", "h->b", h) == true
			l.wreck = if dead then l.wreck + dt else 0
			if l.wreck > 3 then
				log(name .. " is a wreck")
				l.h, l.wreck = nil, 0
				try("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(h))
				if s.reg then s.camp = 0 -- Scooter Bros has it mended
				elseif is_own(name) then
					s.lost, s.camp = 1, 0
					tell("Dein Camper ist Schrott. Ersatz bestellst du in der App Immersive Camping.", 8)
				else
					st[name] = empty_slot()
				end
				keep()
				continue
			end
			if dead then continue end
			if l.double then company_api.seek(name, dt) if live[name] ~= l then continue end end
			if not s.reg then
				s.reg = Look.papers(h)
				if s.reg then
					log(string.format("%s is registered with the game, %08X", name, s.reg))
					local own = if is_own(name) then nil else company_api.own_place(is_van(name))
					if own then company_api.move_slot(name, own) else keep() end
					continue
				end
			end
			l.shop = company_api.in_shop(h) or l.shop and (try("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", h) or 0) ~= 0 -- you may be out before it is sold
			l.note += dt
			if not l.clean and (l.back or is_own(name)) then l.clean = Look.mine(h) end
			if l.dress then
				l.dress -= dt
				if l.dress <= 0 then l.dress = nil look_put(name, h) end
			end
			if l.settle then
				l.settle -= dt
				local x, y, z = pos(h)
				if h == current_vehicle() then l.settle = nil
				elseif l.settle <= 0 then
					l.settle = nil
					if dist(x, y, z, s.x, s.y, s.z) > 0.4 then company_api.place(name, h) end
				end
			end
			local x, y, z = pos(h)
			local still = speed(h) < 0.5
			if h == current_vehicle() then company_api.follow(name, h, x, y, z) end
			if l.note > 5 then
				l.note = 0
				if still and dist(x, y, z, s.x, s.y, s.z) > 2 then
					if not company_api.in_shop(h) then note(name, h) end
				elseif still and h == last and h ~= current_vehicle() then company_api.look_again(name, h) end
			end
			if l.couple > 0 then
				l.couple -= dt
				local vans = {}
				for _, n in SLOTS do if is_van(n) then table.insert(vans, live[n].h or NONE) end end
				for _, t in if s.trailer == VOYAGER then vans else { Trailer.handle() or NONE } do
					if t and exists(t) then
						local tx, ty, tz = pos(t)
						if dist(x, y, z, tx, ty, tz) < 16 then
							l.couple = 0
							try("VEHICLE::ATTACH_VEHICLE_TO_TRAILER", "h,h,f32->", h, t, 8.0)
							log("trailer coupled again")
							break
						end
					end
				end
			end
			if s.camp == 1 and not camp and still and not on_mission() and dist(px, py, pz, x, y, z) < CAMP_BACK_M then
				if not set_up(h, true) then s.camp = 0; keep() end
			end
			continue
		end
		if l.h and l.shop and not current_vehicle() and dist(px, py, pz, s.x, s.y, s.z) < 60 then -- gone while you sat in it in a workshop: sold
			log(name .. " was sold in the workshop")
			company_api.release(name)
			continue
		end
		l.h = nil
		if s.lost == 1 then continue end
		if s.reg then company_api.seek(name, dt) continue end
		if dist(px, py, pz, s.x, s.y, s.z) > SPAWN_M then l.tries = 0 continue end -- a new visit
		if job or l.tries >= 3 or on_mission() then continue end
		local there = vehicle_at(s.x, s.y, s.z, 5.0, s.model) -- the game kept it itself
		if there and not slot_of(there) then
			log(name .. " is where you left it")
			l.h, l.back = there, true
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", there, true, true)
			if s.trailer == VOYAGER or Trailer.is(s.trailer) and not coupled(there) then l.couple = 30 end
		else
			put_back(name)
		end
	end
end
-- At the wheel inside a building: a workshop. What you see there is only tried on, and the game saves when you buy something: noted then,
-- the camper would stand behind the closed gate after a load. So its place becomes the last one on your way that is clear of the building.
-- In a garage you get out, and from then on it is noted as anywhere else.
company_api.in_shop = function(h: string): boolean return h == current_vehicle() and (try("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", h) or 0) ~= 0 end
company_api.way = {} -- { h = the camper you drive, inside = already seen to, { x, y, z, heading }, ... } the newest last
company_api.follow = function(name: string, h: string, x: number, y: number, z: number)
	local w: any = company_api.way
	if w.h ~= h then w = { h = h } company_api.way = w end
	if not company_api.in_shop(h) then
		local e = w[#w]
		w.inside = nil
		if not e or dist(x, y, z, e[1], e[2], e[3]) > 2 then table.insert(w, { x, y, z, heading(h) }) end
		if #w > 12 then table.remove(w, 1) end
	elseif not w.inside then
		w.inside = true
		for i = #w, 1, -1 do
			local e = w[i]
			if dist(x, y, z, e[1], e[2], e[3]) > 12 then
				local s = st[name]
				s.x, s.y, s.z, s.h = e[1], e[2], e[3], e[4]
				keep()
				log(name .. " is inside, its place is before the gate")
				break
			end
		end
	end
end
-- The camper you drive and the caravan you tow are the ones that stay.
local function watch_vehicle()
	local v = current_vehicle()
	if not v then return end
	if info(model_of(v)) then last = v; adopt(v) end
	local slot = slot_of(v)
	if slot and st[slot].used < newest() then st[slot].used = newest() + 1 keep() end -- the one used last again
	if not coupled(v) then
		-- uncoupled the game's way: it is not hung on again after a load
		if slot and st[slot].trailer ~= "" and live[slot].couple <= 0 and speed(v) > 2 then st[slot].trailer = ""; keep() end
		return
	end
	local b = buffer.create(16)
	if try("VEHICLE::GET_VEHICLE_TRAILER_VEHICLE", "h,buf->b", v, b) ~= true then return end
	local t = buffer.tostring(b)
	if not exists(t) or company_api.gt_keeps(t) then return end
	if not info(model_of(t)) then
		if slot and st[slot].trailer ~= model_of(t) then st[slot].trailer = model_of(t); keep() end
		return
	end
	if slot_of(t) then return end
	local name = adopt(t)
	local mine_too = slot_of(v)
	if name and mine_too then st[mine_too].trailer = VOYAGER; keep() end
end

-- ---- map ------------------------------------------------------------------------------------------------------------

-- The game draws a marker into the world as well when you are close, so a house hung in front of the camper in every picture.
-- Beside it you need none: it goes when you come close and is back when you leave.
local MARK_OFF_M, MARK_ON_M = 45, 60
local blips: { [string]: { id: number, x: number, y: number } } = {}
local function mark(name: string, on: boolean, x: number, y: number, z: number, text: string, always: boolean?)
	local b = blips[name]
	if on and not always then
		local px, py = pos(me())
		on = dist(px, py, 0, x, y, 0) > (if b then MARK_OFF_M else MARK_ON_M)
	end
	if b and (not on or math.abs(b.x - x) + math.abs(b.y - y) > 15) then
		pcall(GameUI.remove_blip, b.id)
		blips[name], b = nil, nil
	end
	if on and not b then
		local ok, id, why = pcall(GameUI.blip, { coords = { x = x, y = y, z = z }, style = SAFEHOUSE_STYLE, text = tr(text) })
		if ok and type(id) == "number" then blips[name] = { id = id, x = x, y = y }
		elseif not blips.warned then log("no map marker: " .. tostring(if ok then why else id)); (blips :: any).warned = { id = 0, x = 0, y = 0 } end
	end
end

-- ---- menu -----------------------------------------------------------------------------------------------------------

local function near(h: string?, r: number): boolean
	if not (h and exists(h)) then return false end
	local px, py, pz = pos(me())
	local x, y, z = pos(h)
	return dist(px, py, pz, x, y, z) < r
end
local function away(h: string?): number -- how far it is from you
	if not (h and exists(h)) then return math.huge end
	local px, py, pz = pos(me())
	return dist(px, py, pz, pos(h))
end
-- How far it is to its body, not to its middle: with two of them side by side the middle of the wrong one can be closer.
company_api.gap = function(h: string): number
	local ok, x, y = pcall(N, "ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", h, pos(me()))
	local back, front = length(h)
	if not ok or type(x) ~= "number" or type(y) ~= "number" or back >= 0 then return away(h) end
	return dist(math.max(0, math.abs(x) - 1.1), math.max(0, back - y, y - front), 0, 0, 0, 0) + math.abs(x) * 0.01 -- inside of one: the one whose aisle you are in
end
local function here(): string? -- the camper you are in or at: the closest one, also beside another one's camp
	local v = current_vehicle()
	if v then return if info(model_of(v)) then v else nil end
	local best: string?, best_d = nil, math.huge
	local function look(h: string?)
		if h == best or away(h) >= NEAR_M then return end
		local d = company_api.gap(h :: string)
		if d < best_d then best, best_d = h, d end
	end
	if last and exists(last) and info(model_of(last)) then look(last) end
	for _, n in SLOTS do look(live[n].h) end
	look(nearby)
	return best or if camp and near(camp.camper, 17) then camp.camper else nil
end
-- Campers you never sat in: one model is asked for each time.
local look_i = 0
local function look_around()
	if current_vehicle() then nearby = nil return end
	if not near(nearby, NEAR_M) then nearby = nil end
	look_i = look_i % #CAMPERS + 1
	local x, y, z = pos(me())
	local h = vehicle_at(x, y, z, NEAR_M, CAMPERS[look_i].model)
	if h and away(h) < away(nearby) then nearby = h end
end
local function at_dealer(): boolean
	local x, y, z = pos(me())
	return dist(x, y, 0, DEALER.x, DEALER.y, 0) < DEALER.r and math.abs(z - DEALER.z) < 30
end
local function buy_menu() -- the dealer is the one in the app, here on his own ground
	if not gen then tell("Der Spielstand wird noch gelesen. Gleich noch einmal versuchen.") return end
	company_api.saves.tell()
	company_api.app.open("dealer")
end
local function bed_known(model: string): boolean return (vise.storage.get("bed_" .. model) or Inside.BEDS[model]) ~= nil end
local function camper_menu(v: string)
	local rows = {}
	if speed(v) > 0.5 then tell("Halte zuerst an.") return end
	local model = (info(model_of(v)) :: any).model
	local body = { company_api.length(v) }
	local standing = camp ~= nil and camp.camper == v
	local at_left = if standing then camp.m < 0 else vise.storage.get("camp_left_" .. model) == true
	if standing then
		table.insert(rows, { "Camp einrichten", function() Build.start() end })
		table.insert(rows, { "Layout wechseln", function()
			local c = camp
			Templates.choose(model, at_left, body, true, function() if camp == c then company_api.rebuild(c, "another setup") end end)
		end })
		table.insert(rows, { "Camp abbauen", function() pack_up("menu") end })
	end
	if not slot_of(v) then -- a caravan has no wheel to sit at: this keeps it, and so does having been inside
		local van = model_of(v) == VOYAGER
		table.insert(rows, { if van then "Wohnwagen behalten" else "Camper behalten", function()
			if exists(v) and adopt(v) then tell(if van then "Der Wohnwagen bleibt jetzt dein." else "Der Camper bleibt jetzt dein.")
			else tell("Das geht gerade nicht.") end
		end })
	end
	local here_slot = slot_of(v)
	if here_slot then -- the caravan on the hook
		local tow = company_api.tow
		if tow.on(here_slot) then table.insert(rows, { "Wohnanhänger abkuppeln", function() tow.stop("menu") tell("Wohnanhänger abgekuppelt.") end })
		elseif tow.near(here_slot) then table.insert(rows, { "Wohnanhänger ankuppeln", function() local van = tow.near(here_slot) if van then tow.start(here_slot, van) end end })
		elseif tow.lacks(here_slot) and company_api.options.now.workshop then table.insert(rows, { "Zum Ankuppeln fehlt die Anhängerkupplung (Camp-Werkstatt)", function() end, true }) end
	end
	if not bed_known(model_of(v)) then table.insert(rows, { "Schlafen", function() sleep(nil, nil) end }) end
	local m = company_api.garage.model(model)
	if standing then
		local f, place = company_api.garage.facts(model), Places.here()
		local about: any = { name = m.name, left = at_left, picture = { "camp_life_camps_" .. string.lower(m.short) .. ".jpg", 0.001, 0.001, 0.499, 0.249 }, lines = { { "Layout", tr(Templates.label(model)) } } }
		if f.length then table.insert(about.lines, { "Länge", string.format(if tr.german() then "%s m" else "%s m", (string.gsub(string.format("%.1f", f.length), "%.", if tr.german() then "," else "."))) }) end
		if f.seats then table.insert(about.lines, { "Sitzplätze", tostring(f.seats) }) end
		table.insert(about.lines, { "Teile im Camp", tostring(#camp.list) })
		if place then table.insert(about.lines, { "Standort", tr(Places.places[place][1]) }) end
		show(rows, "Inhalt", nil, "inhalt", about)
		return
	end
	-- No camp here: the manual opens at step one. There is one camp at a time; the side of the last time is the one shown first.
	local door_left = company_api.door_left(v)
	local function build(left: boolean)
		if not exists(v) or speed(v) > 0.5 then return end
		pack_up("another camp")
		if set_up(v, nil, left) then vise.storage.set("camp_left_" .. model, if left then true else nil) end
	end
	local items = {}
	for _, left in { true, false } do
		table.insert(items, { name = (if camp then tr("Camp hierher verlegen: ") else tr("Camp aufbauen: ")) .. (if left then tr("links") else tr("rechts")) .. (if door_left == left then tr(" (Türseite)") else ""), left = left, door = door_left == left, fn = function()
			if on_mission() then tell("Während einer Mission geht das nicht.") return end
			Templates.choose(model, left, body, false, function() build(left) end)
		end })
	end
	Window.grid({ look = "seite", title = "Camp aufbauen", model = string.lower(m.short), items = items, i = if at_left then 1 else 2, more = if #rows > 0 then function() show(rows, m.short, nil, "anleitung") end else nil })
end

-- ---- doors, beds and the wheel --------------------------------------------------------------------------------------

local function to_local(v: string, x: number, y: number, z: number): (number, number, number)
	return N("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", v, x, y, z)
end
local function bone_at(v: string, name: string): (number?, number?, number?)
	local b = try("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", v, vise.joaat(name))
	if type(b) ~= "number" or b < 0 then return nil end
	local ok, x, y, z = pcall(N, "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", v, b)
	if not ok then return nil end
	return to_local(v, x, y, z)
end
-- The way into the back, for someone at x, y: a rear side door, the one you stand closer to. A motorhome has none: there
-- it is the passenger side door nearest the middle, else the driver's side one, else the one at the back.
local function entry(v: string, px: number, py: number): any
	local all, only = {}, Inside.ENTRIES[model_of(v)]
	for _, d in Inside.DOORS do
		local x, y = bone_at(v, d.bone)
		if x and y and math.abs(x) < 4 and math.abs(y) < 8 then table.insert(all, { id = d.id, x = x, y = y, handle = d.handle }) end
	end
	local function nearest(ok: (any) -> boolean, far: (any) -> number): any
		local best, bd = nil, math.huge
		for _, d in all do if ok(d) and far(d) < bd then best, bd = d, far(d) end end
		return best
	end
	local function from_you(d: any): number return dist(px, py, 0, d.x, d.y, 0) end
	return (if only then nearest(function(d) return only[d.id] == true end, from_you) else nil)
		or nearest(function(d) return d.id == 1 or d.id == 3 end, from_you)
		or nearest(function(d) return d.x > 0.5 end, function(d) return math.abs(d.y) end)
		or nearest(function(d) return d.x < -0.5 end, function(d) return math.abs(d.y) end)
		or nearest(function(d) return d.id == 5 end, from_you)
end
company_api.door_left = function(v: string): boolean? -- is the way into the back on the left? nil: not known
	local d = entry(v, 0, 0)
	return if d and math.abs(d.x) > 0.5 then d.x < 0 else nil
end
local function door_open(v: string, id: number): boolean
	return (try("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", v, id) or 0) > 0.1
end
company_api.open_beside = function(c: any, y: number): boolean -- does a door stand open there, on the side of the camp
	for _, d in Inside.DOORS do
		if d.handle and door_open(c.camper, d.id) then
			local dx, dy = bone_at(c.camper, d.bone)
			if dx and dy and dx * c.m > 0 and y > dy - 1.6 and y < dy + 1.4 then return true end
		end
	end
	return false
end
local function use_door(v: string, id: number)
	if not exists(v) then return end
	local open = door_open(v, id)
	if open then try("VEHICLE::SET_VEHICLE_DOOR_SHUT", "h,i32,b->", v, id, false)
	else try("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", v, id, false, false) end
	log(string.format("door %d %s", id, if open then "shut" else "opened"))
	vise.timer.after(1200, function() if exists(v) then log(string.format("door %d stands at %.2f", id, try("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", v, id) or -1)) end end)
end

-- A bed or a place to get up that you showed the mod yourself comes before the built-in one.
local function bed_of(model: string): any return vise.storage.get("bed_" .. model) or Inside.BEDS[model] end
local function stand_of(model: string): any return vise.storage.get("stand_" .. model) or Inside.STAND[model] end
local function at_wheel(): string?
	local v = current_vehicle()
	return if v and info(model_of(v)) and stand_of(model_of(v)) and speed(v) < 0.5 and not on_mission()
		and try("PED::IS_PED_SITTING_IN_VEHICLE", "h,h->b", me(), v) == true
		and try("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", v, -1) == me() then v else nil
end
local EXIT = vise.joaat("INPUT_VEH_EXIT")
local function leave(v: string, how: number): boolean
	return (pcall(N, "TASK::TASK_LEAVE_VEHICLE", "h,h,i32,h,u64,i32->", me(), v, how, NONE, ZERO64, 0))
end
local function stand_up(v: string)
	if busy or not exists(v) or speed(v) > 0.5 then return end
	local ped, at = me(), stand_of(model_of(v))
	busy = true
	try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
	put_at(ped, v, at.x, at.y, at.z + 0.05, at.h)
	vise.timer.after(200, function()
		if current_vehicle() and exists(v) then leave(v, 16) end -- warped out first, then put inside
	end)
	vise.timer.after(1200, function()
		busy = false
		if not exists(v) or not exists(ped) then return end
		if current_vehicle() then log("still at the wheel") return end
		try("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", v, false, false, false)
		local x, y, z = to_local(v, pos(ped))
		if math.abs(x) > 1.3 or math.abs(y - at.y) > 2 then put_at(ped, v, at.x, at.y, at.z + 0.05, at.h) end
		log(string.format("up from the wheel, at %.2f %.2f %.2f", x, y, z))
	end)
end
-- ---- company --------------------------------------------------------------------------------------------------------

for k, v in {
	try = try, dist = dist, tell = tell, log = log, show = show, exists = exists, me = me, pos = pos, heading = heading,
	plain = plain, model_of = model_of, ground_z = ground_z, bank = bank, pay = pay, give = give, purse = function(): (number, number) return purse(BANK, 0), purse(POCKET, 0) end, keep = keep, heal = heal,
	-- beside the camper whose camp stands, x counts toward the camp: so the animals and the visitors go to the right side of it
	at_offset = function(h: string, x: number, y: number, z: number): (number, number, number)
		return at_offset(h, if camp and h == camp.camper then x * camp.m else x, y, z)
	end,
	on_mission = on_mission, wanted = wanted, pack_up = pack_up,
	st = function() return st end,
	busy = function() return busy or Window.is_open() end,
	quiet = log, look_read = look_read, look_apply = company_api.look_apply,
	tip = function(told: { number }?): (boolean, number?) return Places.recommend(told) end, go_place = function(i: number) Places.go(i) end,
	N = N, info = info, vehicle_at = vehicle_at, length = length, speed = speed, current_vehicle = current_vehicle, coupled = coupled,
	make = make, making = function(): boolean return job ~= nil end,
	count = function(): number return Places.count() end,

	hour = function() return N("CLOCK::GET_CLOCK_HOURS", "->i32") end,
	camp = function() return if camp and camp.ready then camp else nil end, -- once it stands
	driving = function()
		local v = current_vehicle()
		return v ~= nil and speed(v) > 2
	end,
	wild = function(): boolean return not Places.site() end, -- where camping is not allowed
	-- for arranging the camp
	furn = FURN, ext = EXT, item_max = ITEM_MAX, site = function(): any return camp end, fit = place, side = side_at, settle = settle, take_away = take_away,
	size_of = size_of, clear_line = clear_line, below = below, free_spot = free_spot, layout_now = layout_now, keep_standard = keep_standard, owned = owned,
	has_standard = function(model: string): boolean return st.layouts[model] ~= nil end, standard_of = function(model: string): any return st.layouts[model] end, size_of = size_of,
	rebuild = function(c: any, why: string)
		if camp ~= c then return end
		pack_up(why, true)
		set_up(c.camper, nil, c.left)
	end,
	parked = function(): string? -- the parked camper you look around in: the one you used last, else a kept one
		if camp or current_vehicle() then return nil end -- not at every red light
		local function ok(h: string?): boolean return h ~= nil and exists(h) and speed(h) < 0.5 and info(model_of(h)) ~= nil end
		if ok(last) then return last end
		for _, n in SLOTS do if ok(live[n].h) then return live[n].h end end
		return if ok(nearby) then nearby else nil
	end,
	no_camp = function(): boolean return camp == nil and #leaving == 0 end,
	mark = mark,
	upper = function(text: string): string -- string.upper leaves the umlauts
		return (string.gsub(string.gsub(string.gsub(string.upper((string.gsub(text, "ß", "ss"))), "ä", "Ä"), "ö", "Ö"), "ü", "Ü"))
	end,
} :: { [string]: any } do company_api[k] = v end
company_api.safe = function(name: string, fn: (...any) -> ...any, ...: any) -- one mistake must not stop the whole mod: VISE retires a tick that raises an error
	local ok, why = pcall(fn, ...)
	if not ok and not company_api.failed[name] then company_api.failed[name] = true log("ERROR in " .. name .. ": " .. tostring(why)) end
end
company_api.failed = {}
company_api.saves = require("camp_life_saves")({ log = log, tell = tell })
Window = require("camp_life_window")(company_api)
company_api.window = Window
Company = require("camp_life_company")(company_api)
Places = require("camp_life_places")(company_api)
company_api.places, company_api.kinds, company_api.names = Places.places, Company.kinds, Company.names
company_api.rewards = Places.rewards
company_api.name_of = Company.name_of
company_api.save_get, company_api.save_set = company_api.saves.get, company_api.saves.set
-- Out of your sight: behind the camera, or very far away. Measured wide enough for a 32:9 screen.
function company_api.unseen(x: number, y: number, z: number): boolean
	local ok, cx, cy = pcall(N, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
	local ok_r, _, _, h = pcall(N, "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
	if not (ok and ok_r) then return false end
	local dx, dy = x - cx, y - cy
	local d = math.sqrt(dx * dx + dy * dy)
	if d > 150 then return true end
	if d < 3 then return false end
	return (-math.sin(h) * dx + math.cos(h) * dy) / d < 0.17 -- more than 80 degrees off
end
-- A place around x, y on about the same ground, out of your sight; nil when there is none now.
function company_api.hidden_spot(x: number, y: number, z: number, from: number, to: number): (number?, number?, number?)
	for _ = 1, 14 do
		local a, d = math.random() * 2 * math.pi, from + math.random() * (to - from)
		local tx, ty = x + math.cos(a) * d, y + math.sin(a) * d
		if company_api.unseen(tx, ty, z) then
			local g = ground_z(tx, ty, z + d * 0.1)
			if g and math.abs(g - z) < 1.5 + d * 0.1 then return tx, ty, g end
		end
	end
	return nil
end
Voice = require("camp_life_voice")(company_api)
company_api.voice = Voice
Diary = require("camp_life_diary")(company_api)
company_api.diary = Diary
company_api.pet_list = function(): { any } return Company.list() end
company_api.rangers = require("camp_life_rangers")(company_api)
company_api.city = require("camp_life_city")(company_api)
Trailer = require("camp_life_trailer")(company_api)
Templates = require("camp_life_templates")(company_api)
company_api.templates = Templates
Build = require("camp_life_build")(company_api)
Rods = require("camp_life_rods")(company_api)
Gear = require("camp_life_gear")(company_api)
company_api.carries = carries
-- Deeper NPCs asks for the same buttons while somebody talks to you, and Persistence Grand Theft beside a car you just left.
company_api.others = function(): boolean
	for _, name in { "deeper_npcs.busy", "persistence_gt.busy" } do
		if vise.exports.has(name) then
			local ok, on = pcall(vise.exports.call, name)
			if ok and on == true then return true end
		end
	end
	return false
end
-- Persistence Grand Theft remembers cars and trailers too; each vehicle is kept by one mod only.
company_api.gt = function(): boolean return vise.exports.has("persistence_gt.trailers") end
company_api.gt_keeps = function(h: string): boolean
	if not vise.exports.has("persistence_gt.keeps") then return false end
	local ok, yes = pcall(vise.exports.call, "persistence_gt.keeps", h)
	return ok and yes == true
end
company_api.is_busy = function() return busy end
company_api.set_busy = function(on: boolean) busy = on end
Sport = require("camp_life_sport")(company_api)
company_api.heading, company_api.tr, company_api.big = heading, tr, company_api.upper
company_api.words = function(id: number, text: string): (boolean, string?) return Prompt.set_text(id, company_api.big(tr(text))) end
Stock = require("camp_life_stock")(company_api)
company_api.stock, company_api.may_sleep, company_api.wake = Stock, may_sleep, wake
company_api.marks = require("camp_life_points")({ try = try, log = log, dist = dist, words = company_api.words })
company_api.bells = function(): { string }
	local out = {}
	if camp then for _, item in camp.list do if item.obj and string.find(FURN[item.f][1], "weight_bell", 1, true) then table.insert(out, item.obj) end end end
	return out
end
company_api.bell = require("camp_life_bell")(company_api)
company_api.update = require("camp_life_update")(company_api, company_api.version)
company_api.lie = function(ped: string, v: string)
	log("to bed, the way of a safehouse")
	company_api.clothes = worn()
	try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", ped, false, false, false) -- or the camper's furniture throws you out
	try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", v, true) -- and you would push it away from the bed, metres at a time
end
-- The scene undresses you for the night and leaves it at that: what you wore is got ready while you wake up.
company_api.dress = function(hold: boolean)
	local before, now = company_api.clothes, worn()
	if not before or not now or dressing then return end
	local same = #before == #now
	for _, k in before do same = same and table.find(now, k) ~= nil end
	if not same then outfit_wear({ kits = before }, hold) end
end
company_api.up = function(ped: string, v: string, bed: any) -- beside the bed, whatever happened
	if exists(ped) and ped == me() then
		company_api.dress(false)
		if dressing then dressing.hold = false tick_dressing(0) end
	end
	company_api.clothes = nil
	if exists(v) and not bed.tent then try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", v, false) end -- a tent stays where it is
	busy = false
	if not exists(ped) or not exists(v) or ped ~= me() then
		try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", ped, true, true, false)
		return
	end
	if bed.seat then company_api.lounge.back(ped, v) else put_at(ped, v, bed.sx, bed.sy, bed.sz + 0.05, bed.sh) end
	try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", ped, true, true, false)
end
company_api.old_way = function(v: string, bed: any) busy = false sleep(v, bed, true) end
company_api.to_local = to_local
company_api.at_camper, company_api.camper_here = at_offset, here
company_api.drop_thing = function(h: string) take_away({ obj = h }) end
company_api.keep_camper = function(v: string) if not slot_of(v) then adopt(v) elseif st[slot_of(v) :: string].used < newest() then st[slot_of(v) :: string].used = newest() + 1 end end
company_api.rest = function(v: string, bed: any) sleep(v, bed) end
company_api.out_of = function(ped: string, v: string) pcall(N, "TASK::TASK_LEAVE_VEHICLE", "h,h,i32,h,u64,i32->", ped, v, 16, NONE, ZERO64, 0) end -- at once, without the way out
company_api.bed_of = function(v: string): any return Inside.BEDS[model_of(v)] end
company_api.wants_out = function(): boolean return try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, EXIT) == true end
-- "Back", as the game reads it (its menus, its scripts, its front end): also on a controller that VISE does not know, like a PlayStation one.
company_api.cancels = function(): boolean
	for _, a in { 0x308588E6, 0x22A3B800, 0x156F7119 } do if try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, a) == true then return true end end
	return false
end
company_api.snack_max = SNACK_MAX
company_api.lounge = require("camp_life_lounge")(company_api)
Bed = require("camp_life_sleep")(company_api)
-- The game's own scene on the yoga mat, and its own drinks out of the fridge that is built in.
company_api.sit, company_api.old_drinks, company_api.clear_line = Sport.sit, fridge_menu, clear_line
company_api.meditate, company_api.fridge = require("camp_life_meditate")(company_api), require("camp_life_fridge")(company_api)
company_api.open_fridge = function(v: string, s: any)
	company_api.fill_drinks = if st.snacks < SNACK_MAX then fill else nil
	if not company_api.fridge.start(v, s) then fridge_menu() end
end
-- A cooler is opened from above, a fridge from its front.
company_api.open_cooler = function(item: any)
	local x1, y1, _, x2, y2, z2 = size_of(item.f)
	local x, chest = (x1 + x2) / 2, z2 < 0.75
	company_api.open_fridge(item.obj, if chest then { dx = x, dy = (y1 + y2) / 2, dz = z2 + 0.12, at = { x, (y1 + y2) / 2, z2 - 0.12 } }
		else { dx = x, dy = y1 - 0.05, dz = z2 * 0.7, at = { x, y1 + 0.22, z2 * 0.7 } })
end
company_api.shower = require("camp_life_shower")(company_api)
company_api.curls = require("camp_life_curls")(company_api)
company_api.stop_all = function() Bed.stop() company_api.curls.stop() company_api.shower.stop() company_api.meditate.stop() company_api.fridge.stop() company_api.bell.put_back() end
-- The app on the phone: where camping is allowed, and where you have been.
company_api.places_at = Places
company_api.kept = function(): { any } -- the campers kept, each where it is now, also while you drive it
	local list = {}
	for _, n in SLOTS do
		local s = st[n]
		if gen and s.model ~= "" and s.lost ~= 1 then
			local h = live[n].h
			local x, y, z = s.x, s.y, s.z
			if h and exists(h) then x, y, z = pos(h) end
			table.insert(list, { slot = n, model = s.model, name = st.names[n] or "", x = x, y = y, z = z, used = s.used })
		end
	end
	table.sort(list, function(a, b) return a.used > b.used end)
	return list
end
company_api.may_open = function(): boolean return gen ~= nil and not busy and not dressing and try("ENTITY::IS_ENTITY_DEAD", "h->b", me()) ~= true end
company_api.phone_app = function(o: any): (number?, string?) return GameUI.phone.app(o) end
company_api.reviews = require("camp_life_reviews")(company_api) -- also says which animals live where
-- The campers bought, brought and sold (camp_life_garage), and what it needs to know of them.
company_api.campers, company_api.slots, company_api.standard, company_api.bed_known, company_api.here = CAMPERS, SLOTS, CAMPS, bed_known, here
company_api.more_slots = table.move(SLOTS, MAIN + 1, #SLOTS, 1, {})
company_api.live = function(name: string): Live return live[name] end
company_api.adopt = adopt
company_api.has_camp = function(h: string?): boolean return camp ~= nil and h ~= nil and camp.camper == h end
company_api.camp_goes_to = function(old: string, h: string) if camp and camp.camper == old then camp.camper = h end end -- another one in the very same place
company_api.pack_if = function(h: string) if company_api.has_camp(h) then pack_up("the camper goes") end end
company_api.stand = function(name: string, v: string) -- from now on this vehicle is the one of that slot
	local s = st[name]
	s.lost, s.trailer, s.camp = 0, "", 0
	live[name] = { h = v, wreck = 0, note = 0, tries = 0, couple = 0, back = true, dress = 1.5 }
	try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", v, true, true)
	look_put(name, v)
	if is_own(name) then try("VEHICLE::SET_VEHICLE_IS_STOLEN", "h,b->", v, false) end
	note(name, v)
end
company_api.release = function(name: string) -- not kept any more; if it stands there, the game clears it some time
	local h = live[name].h
	if h and exists(h) and not st[name].reg then try("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(h)) end
	st[name], st.names[name] = empty_slot(), nil
	live[name] = { h = nil, wreck = 0, note = 0, tries = 0, couple = 0 }
	vise.storage.set("look_" .. name, nil)
	company_api.fitted(name)
	keep()
end
company_api.move_slot = function(from: string, to: string)
	st[to], live[to], st.names[to] = st[from], live[from], st.names[from]
	st[from], st.names[from] = empty_slot(), nil
	live[from] = { h = nil, wreck = 0, note = 0, tries = 0, couple = 0 }
	vise.storage.set("look_" .. to, vise.storage.get("look_" .. from))
	vise.storage.set("look_" .. from, nil)
	company_api.fitted(from, to)
	local h = live[to].h
	if is_own(to) and h and exists(h) then try("VEHICLE::SET_VEHICLE_IS_STOLEN", "h,b->", h, false) end
	keep()
end
company_api.open_doors = function(v: string): number
	local n = 0
	for _, d in Inside.DOORS do if door_open(v, d.id) then n += 1 end end
	return n
end
-- Puts a kept camper somewhere else; z: the ground there.
company_api.bring = function(name: string, x: number, y: number, z: number, h: number): boolean
	local s, l = st[name], live[name]
	if not gen or not s or not l or s.model == "" or s.lost == 1 or s.reg or on_mission() then return false end -- a registered one: Scooter Bros
	local v = l.h
	if v and exists(v) then
		if v == current_vehicle() then return false end
		if camp and camp.camper == v then pack_up("the camper is brought to you") end
		for _, other in SLOTS do -- a caravan behind another camper is unhitched first
			local o = live[other].h
			if o and exists(o) and coupled(o) and (o == v or st[other].trailer == s.model) then
				try("VEHICLE::DETACH_VEHICLE_FROM_TRAILER", "h->", o)
				st[other].trailer = ""
			end
		end
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", v, x, y, z + 1.2, false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_HEADING", "h,f32->", v, h)
		try("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", v, true, 0, true)
	elseif job then return false
	else l.h, s.camp = nil, 0 end
	s.x, s.y, s.z, s.h = x, y, z + 0.5, h
	l.tries, l.note = 0, 0
	keep()
	log(name .. " is brought to you")
	return true
end
company_api.garage = require("camp_life_garage")(company_api)
company_api.look_keep, company_api.slot_of, company_api.day = look_keep, slot_of, function(): number return st.diary.nights + 1 end
company_api.mounts = require("camp_life_mounts")(company_api)
company_api.tuning = require("camp_life_tuning")(company_api)
company_api.tow = require("camp_life_tow")(company_api)
company_api.fitted = function(from: string, to: string?) -- what the workshop did to a camper goes with it to another slot, or away with it
	for _, m in { company_api.mounts, company_api.tuning } do if to then m.move(from, to) else m.forget(from) end end
	if company_api.tow.on(from) then company_api.tow.stop("the camper goes") end
	vise.storage.set("tow_" .. from, nil)
end
company_api.sky = require("camp_life_sky")(company_api)
company_api.check = require("camp_life_check")(company_api)
company_api.app = require("camp_life_app")(company_api)

-- ---- the use action --------------------------------------------------------------------------------------------------------
-- What it does where you stand. Asked four times a second; the game shows its prompt for as long as it is wanted.

local function chosen(_text: string): boolean return false end -- the tests choose by name here

local still: any = { x = 0, y = 0, t = 0, since = 0 } -- where you stand in the camper, for how many looks already, and for how many you are inside
-- How high the words go above a thing: just over its top, never above your head.
local tops: { [string]: number } = {}
local function top_of(h: string): number
	local m = model_of(h)
	if not tops[m] then
		local lo, hi = buffer.create(16), buffer.create(16)
		local ok = pcall(N, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", m, lo, hi)
		tops[m] = math.clamp(if ok then buffer.readf32(hi, 8) + 0.12 else 0.6, 0.25, 1.4)
	end
	return tops[m]
end
-- Where the words of a thing in the camp hang: over its middle, or at the front edge of what opens there. The middle is that of
-- the thing, not the point it hangs on: that of a chest is at its back.
local OPENS = { fridge = true, guns = true, clothes = true, fish = true }
local function front_of(item: any): (number, number, number)
	local x1, y1, _, x2, y2, z2 = size_of(item.f)
	local kind = FURN[item.f] :: any
	local lid = kind.lid -- a gun case on the ground: the words are on it, not at its edge
	local x, y = (x1 + x2) / 2, if OPENS[kind.role] and not lid then y1 - 0.05 else (y1 + y2) / 2
	local ox, oy, oz = pos(item.obj)
	local s, k = math.sin(item.h), math.cos(item.h)
	return ox + k * x - s * y, oy + s * x + k * y, oz + (if lid then lid + 0.05 else math.clamp(z2 + 0.12, 0.25, 1.4))
end
company_api.front_of = front_of
company_api.gear_free = function(): boolean -- the game's gear menu may be offered at the locker
	return not (busy or dressing or Window.is_open() or Sport.sitting() or company_api.others())
end
company_api.on_feet = function(): boolean return not (busy or dressing or Sport.sitting()) end
-- An offer: x, y, z is what the distance is taken to; its words hang at spot ({ x, y, z }), or on ent, up metres above it;
-- corner: there is no place for them.
local function find_wants(): { [string]: any }
	local w: { [string]: any } = {}
	if Sport.sitting() then
		w.mat = { on = true, corner = true, x = 0, y = 0, z = 0, text = "Aufstehen", fn = Sport.get_up }
		return w
	end
	if Window.is_open() or busy or dressing then return w end
	if company_api.others() then return w end
	if current_vehicle() then
		local v = at_wheel()
		if v then w.wheel = { on = true, corner = true, x = 0, y = 0, z = 0, text = "Aufstehen und drinnen bleiben", fn = function() stand_up(v) end }
		else
			local c = current_vehicle() :: string
			local text, fn = company_api.lounge.offer(c, Inside.BEDS[model_of(c)])
			if text then w.lounge = { on = true, corner = true, x = 0, y = 0, z = 0, text = text, fn = fn } end
		end
		return w
	end
	local px, py, pz = pos(me())
	local marks = company_api.marks.can()
	-- far: not in reach yet, only its ring is seen
	-- up: how far above the middle of ent the words hang; for a person that is the chest
	local function at(k: string, x: number, y: number, z: number, r: number, text: string, fn: () -> (), ent: string?, spot: any, up: number?)
		local d = dist(px, py, pz, x, y, z)
		local near = d < (if action and action.k == k then r + 0.4 else r)
		if near or marks and spot and not ent and d < 5 then
			w[k] = { x = x, y = y, z = z, text = text, fn = fn, ent = ent, up = up or 0.45, spot = spot, far = not near }
		end
	end
	local v = here()
	local standing = company_api.lounge.stands()
	if standing then company_api.lounge.wants(at, bed_of(model_of(standing))) return w end
	local inside = false
	if v and speed(v) < 0.5 then
		local model = model_of(v)
		local lx, ly, lz = to_local(v, px, py, pz)
		local back, front = length(v)
		if back >= 0 then back, front = -4, 4 end -- the game does not say
		inside = not company_api.lounge.has(v) and math.abs(lx) < 1.25 and ly > back + 0.2 and ly < front - 0.2 and lz > 0.2 and lz < 2
		if inside then -- having been in one counts like having driven it
			local slot = slot_of(v)
			if not slot then adopt(v) elseif st[slot].used < newest() then st[slot].used = newest() + 1 end
		end
		local d = entry(v, lx, ly)
		local lock = try("VEHICLE::GET_VEHICLE_DOOR_LOCK_STATUS", "h->i32", v) or 0
		if d and (inside or lock < 2 or v == last or slot_of(v)) then -- a locked one is broken into the game's way
			local hx, hy, hz = nil, nil, nil
			if d.handle then hx, hy, hz = bone_at(v, d.handle) end
			if not hx or math.abs(hx - d.x) > 2 or math.abs((hy :: number) - d.y) > 2 or door_open(v, d.id) then
				local h = Inside.HANDLE[model] or { 0.75, 0.7 }
				hx, hy, hz = d.x, d.y - h[1], h[2]
			end
			local x, y, z = at_offset(v, hx :: number, hy :: number, hz :: number)
			at("door", x, y, z, 1.7, if door_open(v, d.id) then "Tür schließen" else "Tür öffnen", function() use_door(v, d.id) end)
			if w.door then w.door.id = d.id end
			company_api.lounge.door(v, at)
		end
		local bed = bed_of(model)
		-- In the caravan the camera stays outside, and the game lets no point at a thing be used that the camera can't see. So there
		-- the words are on you, one at a time.
		local on_you = if bed and bed.narrow then me() else nil
		-- to bed once you stand still for a second: the use action may lie on the same key as jumping, with which you came in
		if not inside or dist(lx, ly, 0, still.x, still.y, 0) > 0.12 then still.x, still.y, still.t = lx, ly, 0 else still.t += 1 end
		still.since = if inside then still.since + 1 else 0
		-- a point at a thing has to be looked at: there a second inside is enough
		local settled = still.t >= 4 or marks and not on_you and still.since >= 4
		if inside and (settled or action and action.k == "bed") then
			if bed then
				local x, y, z = at_offset(v, bed.sx, bed.sy, bed.sz)
				local m = bed.at or { bed.x, bed.y, bed.z + 0.35 }
				at("bed", x, y, z, 1.3, "Ausruhen", function() sleep(v, bed) end, on_you, { at_offset(v, m[1], m[2], m[3]) })
			else -- its bed is not known yet: where you stand is written down, to build it in
				w.bed = { on = true, ent = me(), up = 0.3, x = 0, y = 0, z = 0, text = "Schlafen", fn = function()
					log(string.format("asleep in %s at %.2f %.2f %.2f, turned %.2f", model, lx, ly, lz, heading(me()) - heading(v)))
					sleep(nil, nil)
				end }
			end
		end
		local closet_at = Inside.CLOSETS[model]
		if inside and closet_at and (settled or action and action.k == "closet") then
			local s = closet_at
			local x, y, z = at_offset(v, s.x, s.y, lz)
			at("closet", x, y, z, 0.75, "Kleidung", function() wardrobe(x, y, z - 1.0, heading(v)) end, on_you, { at_offset(v, s.dx, s.dy, s.dz) })
		end
		local fridge_at = Inside.FRIDGES[model]
		if inside and fridge_at and (settled or action and action.k == "fridge") then
			local s = fridge_at
			local x, y, z = at_offset(v, s.x, s.y, lz)
			at("fridge", x, y, z, 0.7, "Getränke", function() company_api.open_fridge(v, s) end, on_you, { at_offset(v, s.dx, s.dy, s.dz) })
		end
		if not inside then
			local wall = if dist(lx, ly, 0, 0, back, 0) < 4 then company_api.back_wall(v, back, pz + 0.3) else company_api.back_walls[model] or nil
			local x, y = at_offset(v, 0, back - 0.35, 0)
			local wx, wy = at_offset(v, 0, (wall or back) - 0.05, 0) -- at its back wall
			at("menu", x, y, pz, 2.0, "Camper-Menü", function() if exists(v) then camper_menu(v) end end, nil, { wx, wy, pz + 0.3 })
		end
	end
	Company.wants(at)
	if inside then return w end
	if Company.calls() then -- a ranger or the police want an answer: only they and the door (it has another button)
		return { visit = w.visit, door = w.door }
	end
	if camp then
		for i, item in camp.list do
			local use = USE[(FURN[item.f] :: any).role or ""]
			if use and item.obj and exists(item.obj) then
				if use == USE.fish then -- the rods in it are the game's own
					local words, fn = Rods.offer(item)
					local x, y, z = front_of(item)
					if words then at("use" .. i, x, y, item.z + 0.9, 1.8, words, fn or rod_menu, nil, { x, y, z }) end
					continue
				end
				if use == USE.guns and Gear.has(item) then -- the game does it itself; what still lies in our own locker comes out
					if #st.guns > 0 then
						local x, y, z = front_of(item)
						at("use" .. i, x, y, item.z + 0.9, 1.8, string.format(tr("Waffe nehmen (%d)"), #st.guns), take_gun, nil, { x, y, z + 0.25 })
					end
					continue
				end
				-- what the game hands out at a thing by itself (an eCola at the cooler) is taken its way, without a menu of ours beside it
				if use == USE.fridge and (try("ENTITY::_GET_OBJECT_ITEM_HASH", "h->u32", item.obj) or 0) ~= 0 then continue end
				local text = if use == USE.sign then (if item.f == 77 then "Schild umdrehen: Besuch willkommen" else "Schild umdrehen: kein Besuch") elseif use == USE.fridge then "Getränke" else use[1]
				local x, y, z = front_of(item)
				at("use" .. i, x, y, item.z + 0.9, 1.8, text, function() (use[2] :: any)(item) end, nil, { x, y, z })
			end
		end
	end
	Trailer.wants(at)
	if not v and dist(px, py, 0, DEALER.x, DEALER.y, 0) < DEALER.ask and at_dealer() then
		w.dealer = { on = true, ent = me(), up = 0.3, x = 0, y = 0, z = 0, text = "Camper kaufen", fn = buy_menu }
	end
	return w
end
-- The door has the get in action. The game's prompts at a place are all for the use action, so this one is drawn.
local ENTER, HOLD_S = vise.joaat("INPUT_ENTER"), 0.6
local BIG = { ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü" }
local function big(text: string): string return (string.gsub(string.upper((string.gsub(text, "ß", "ss"))), "\xC3[\xA4\xB6\xBC]", BIG :: any)) end -- the font has no sharp s
-- Which key that is: whatever goes down together with the game's action, wherever you get in. It is only looked at, to draw it.
local KEYS = string.split("B C E F G H I J K L M N O P Q R T U V X Y Z 0 1 2 3 4 5 6 7 8 9", " ")
local pad_used = false
local function learn_key()
	local found, n = nil, 0
	for _, k in KEYS do if vise.input.is_down(k) then found, n = k, n + 1 end end
	if n == 1 then
		pad_used = false
		if vise.storage.get("enter_key") ~= found then
			vise.storage.set("enter_key", found)
			log("getting in is on the key " .. tostring(found))
		end
	elseif n == 0 then
		local any = false
		for _, k in { "W", "A", "S", "D", "SPACE", "SHIFT", "RETURN", "TAB" } do any = any or vise.input.is_down(k) end
		pad_used = not any
	end
end
local prompt_warned = false
local seen_door: { [number]: boolean } = {}
local function find_door(want: any)
	if not want then no_door() return end
	if want.id and not seen_door[want.id] then seen_door[want.id] = true log("at door " .. want.id) end
	door = want
	local key = if pad_used then "pad" else vise.storage.get("enter_key")
	Window.sign(want.x, want.y, want.z, big(tr(want.text)) .. (if key then "" else tr(" (EINSTEIGEN HALTEN)")), key)
end
-- The game's own prompt, at the thing it is about; in the corner when there is no place for it or the game won't.
local hinted: { [string]: boolean } = {}
local function show_prompt(n: any): boolean
	if not n.corner then
		local ok, id, why
		if n.ent and exists(n.ent) then ok, id, why = pcall(Prompt.on, n.ent, big(tr(n.text)), 0, 0, n.up or 0)
		else
			local s = n.spot or { n.x, n.y, n.z }
			ok, id, why = pcall(Prompt.at, s[1], s[2], s[3], big(tr(n.text)))
		end
		if ok and type(id) == "number" then
			n.id, n.world = id, true
			if not hinted[n.k] then
				hinted[n.k] = true
				log("prompt at the thing: " .. n.k .. (if why then ", " .. tostring(why) else ""))
			end
			return true
		end
		if not prompt_warned then log("no prompt at " .. n.k .. ": " .. tostring(if ok then why else id)) end
	end
	local ok, id, why = pcall(vise.gameui.prompt, tr(n.text))
	if ok and type(id) == "number" and id ~= 0 then n.id = id return true end
	if not prompt_warned then log("no prompt: " .. tostring(if ok then why else id)) end
	prompt_warned = true
	return false
end
local function find_action()
	local wants = find_wants()
	local px, py, pz = pos(me())
	local best: any, best_d = nil, math.huge
	local marks: any = nil
	if company_api.marks.can() then
		marks = {}
		for k, n in wants do if k ~= "door" and n.spot and not n.ent then marks[k] = n end end
		company_api.marks.set(marks)
	end
	for k, n in wants do -- the closest one; the one you have already stays a little
		if k == "door" or n.far then continue end
		local d = if n.on then 0 else dist(px, py, pz, n.x, n.y, n.z)
		if action and action.k == k then d -= 0.3 end
		if chosen(n.text) then d = -9 end
		if d < best_d then n.k = k best, best_d = n, d end
	end
	local at_door = wants.door
	if pad_used and at_door and best then -- on a pad both are the same button: only the closer one
		if dist(px, py, pz, at_door.x, at_door.y, at_door.z) < best_d then best = nil else at_door = nil end
	end
	find_door(at_door)
	if best and action and action.k == best.k and action.text == best.text and action.ent == best.ent then
		local a, b = action.spot, best.spot
		if not (a and b) or dist(a[1], a[2], a[3], b[1], b[2], b[3]) < 0.25 then
			action.fn = best.fn
			return
		end
	end
	no_action()
	if best and marks and marks[best.k] then
		best.marked = true -- the game shows it by itself
		action = best
	elseif best and show_prompt(best) then action = best end
end
local function used(): boolean
	local p = company_api.marks.pressed()
	if p then action = { k = p.k, text = p.text, fn = p.fn, marked = true } return true end
	if not action or action.marked then return false end
	if action.world then
		if not Prompt.exists(action.id) then no_action() return false end -- the game took it away: it is asked for again
		return Prompt.pressed(action.id)
	end
	local ok, down, why = pcall(vise.gameui.prompt_pressed, action.id)
	if ok and why then no_action() return false end
	return ok and down == true
end
-- Holding the game's get in (or get out) action opens and shuts the camper's door; where there is none it does what the use
-- action does. It is only looked at, never kept from the game: a tap works as always, and when it turns out to be a hold,
-- the getting in that has begun is called off.
local hold: any = { down = true, t = 0, act = nil, off = 0 }
local said_keys = false
-- Is the get in action held? Beside the camper the game now and then keeps it back; it is let through at a door. When the game
-- still says nothing, the key counts that went down with that action wherever you got in (it follows your bindings).
local function entering(): boolean
	if door then try("PAD::ENABLE_CONTROL_ACTION", "i32,u32->", 0, ENTER) end
	if try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, ENTER) == true then return true end
	if not door then return false end
	local v = try("PAD::GET_CONTROL_UNBOUND_NORMAL", "i32,u32->f32", 0, ENTER)
	if type(v) == "number" and v > 0.5 then return true end
	local key = vise.storage.get("enter_key")
	if type(key) == "string" and vise.input.is_down(key) then
		if not said_keys then said_keys = true log("the game keeps the get in action back at the door; its key " .. key .. " counts") end
		return true
	end
	return false
end
local function tick_hold(dt: number): boolean -- true on the tick it goes down
	local h = hold
	if h.off > 0 then
		h.off -= dt
		if try("PED::IS_PED_GETTING_INTO_A_VEHICLE", "h->b", me()) == true then
			try("TASK::CLEAR_PED_TASKS", "h,b,b->", me(), true, false)
		end
	end
	local enter = entering()
	local down = enter or try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, EXIT) == true
	local new = down and not h.down
	h.down = down
	if new then
		if enter then learn_key() end
		h.t, h.act = 0, door or action -- what was offered when it went down
	end
	if not down or Window.is_open() or busy then h.act = nil end
	if not h.act then Window.fill(0) return new end
	h.t += dt
	Window.fill(if h.act == door or h.act.k == nil then h.t / HOLD_S else 0)
	if h.t >= HOLD_S then
		local a = h.act
		h.act, h.off = nil, 1
		Window.fill(0)
		no_action()
		no_door()
		Window.called(a.text)
		company_api.safe("hold", a.fn)
	end
	return new
end

-- ---- every tick -------------------------------------------------------------------------------------------------------

local slow, asked = 0, 0
local function sync() -- another save loaded: its data counts, and nothing of the last one is ours any more
	company_api.saves.tick(0.5, BLOB)
	local g, text, why = company_api.saves.get(BLOB)
	if type(g) ~= "number" then gen = nil return end
	if g == gen then return end
	pack_up("a save was loaded", true)
	Window.close()
	if lying then get_up() end
	company_api.stop_all()
	company_api.tuning.stop()
	company_api.tow.clear()
	gen, last, job, save_in, clock, gun_wait = g, nil, nil, nil, nil, nil
	nearby, busy = nil, false
	forget()
	Company.clear()
	Places.clear()
	Sport.clear()
	Diary.clear()
	Voice.stop()
	Trailer.clear()
	st = fresh()
	if type(text) == "string" and text ~= "" then
		local s = decode(text)
		if s then st = s else log("the save's data can't be read") end
	elseif why == "not_read" then log("VISE could not read this save's data: nothing new is kept until the next load") end
	company_api.garage.load()
	local kept = {}
	for _, n in SLOTS do if st[n].model ~= "" then table.insert(kept, n) end end
	log(string.format("save %d: kept %s", g, if #kept == 0 then "none" else table.concat(kept, " ")))
	company_api.garage.refund()
	if not Stock.there() then log("plugins\\besitz.asi does not answer: sleeping and clothes the simple way") end
end

vise.on_tick(function(dt: number)
	if not exists(me()) then return end
	local safe = company_api.safe
	if lying and try("ENTITY::IS_ENTITY_DEAD", "h->b", lying.ped) == true then get_up() end
	safe("Bed.tick", Bed.tick, dt)
	safe("wardrobe", tick_wardrobe, dt)
	safe("menu", GameUI.update)
	safe("clips", company_api.clips.tick, dt)
	safe("lounge", company_api.lounge.tick, dt)
	safe("shower", company_api.shower.tick, dt)
	safe("curls", company_api.curls.tick, dt)
	safe("chair", company_api.lounge.chair, dt)
	safe("standing", company_api.lounge.standing, dt)
	safe("window", Window.tick, dt)
	if company_api.catalog_tick then safe("catalogue", company_api.catalog_tick, dt) end
	safe("app", company_api.app.tick, dt)
	safe("tick_job", tick_job, dt)
	safe("tick_camp", tick_camp, dt)
	safe("tick_save", tick_save, dt)
	safe("Build.tick", Build.tick, dt)
	safe("Company.fades", Company.fades, dt)
	safe("Rods.tick", Rods.tick, dt)
	safe("mounts", company_api.mounts.tick, dt)
	safe("workshop", company_api.tuning.tick, dt)
	safe("caravan", company_api.tow.tick, dt)
	safe("tick_guns", tick_guns, dt)
	safe("tick_dressing", tick_dressing, dt)
	safe("Voice.tick", Voice.tick, dt)
	slow += dt
	asked += dt
	if slow >= 0.5 then
		safe("sync", sync)
		safe("watch_vehicle", watch_vehicle)
		safe("tick_kept", tick_kept, slow)
		safe("Company.tick", Company.tick, slow)
		if gen then
			safe("Places.tick", Places.tick, slow)
			safe("Trailer.tick", Trailer.tick, slow)
			safe("Trailer.tick_load", Trailer.tick_load)
			safe("Diary.tick", Diary.tick)
			safe("garage", company_api.garage.tick, slow)
			local t = st.trailer
			mark("trailer", t ~= nil, if t then t.x else 0, if t then t.y else 0, if t then t.z else 0, "Anhänger")
		end
		safe("Sport.tick", Sport.tick, slow)
		safe("Gear.tick", Gear.tick)
		safe("look_around", look_around)
		safe("options", company_api.follow_options)
		slow = 0
		watch_clock(here() ~= nil)
		mark("dealer", gen ~= nil, DEALER.x, DEALER.y, DEALER.z, "Camper-Händler", true)
		for _, n in SLOTS do
			local s = st[n]
			mark(n, gen ~= nil and s.model ~= "" and s.lost == 0 and (not s.reg or s.camp == 1 and live[n].h == nil), s.x, s.y, s.z, if is_van(n) then "Wohnanhänger" else "Camper")
		end
	end
	if asked >= 0.25 then
		asked = 0
		safe("action", find_action)
	end
	if Window.is_open() then company_api.marks.clear() end
	if Window.is_open() and (action or door) then no_action() no_door() end -- nothing else while you read or choose
	tick_hold(dt)
	if not Window.is_open() and used() then
		local a = action
		if hold.act == a then hold.act = nil end -- a pad has one button for both
		no_action() -- once for each press; what comes next is asked for again
		company_api.marks.clear()
		Window.called(a.text)
		safe("use", a.fn)
	end
end)

vise.on_unload(function(reason: string)
	pcall(Window.pages.clear)
	if lying and reason ~= "shutdown" then get_up() end
	if reason ~= "shutdown" then company_api.stop_all() company_api.tuning.stop() company_api.tow.clear() company_api.mounts.clear() company_api.marks.clear() company_api.lounge.halt() company_api.lounge.clear() end
	pack_up("unload " .. tostring(reason), true)
	if reason ~= "shutdown" then Company.clear() Sport.clear() end
	no_action()
	no_door()
	Window.close()
	Diary.clear()
	Voice.stop()
	if dressing and reason ~= "shutdown" then release(dressing.coll) end
	pcall(GameUI.close_all)
end)
-- For Deeper NPCs: whom it leaves alone, and when this mod has something to offer right here.
pcall(vise.exports.provide, "camp_life.mine", function(h: string): boolean return Company.mine(h) end)
pcall(vise.exports.provide, "camp_life.keeps", function(h: string): boolean -- for Persistence Grand Theft: this one is ours
	return slot_of(h) ~= nil or Trailer.keeps(h)
end)
pcall(vise.exports.provide, "camp_life.camp", function(): any -- where the camp stands, for guests
	local c = company_api.camp()
	if not c then return nil end
	local x, y = at_offset(c.camper, 5.2 * c.m, 0.6, 0)
	return { x = x, y = y, z = c.floor }
end)
pcall(vise.exports.provide, "camp_life.busy", function(): boolean
	return busy or Window.is_open() or (Sport.sitting() and true or false) or action ~= nil
end)
pcall(vise.exports.provide, "camp_life.open", function(): boolean -- a menu, a book or the mat has the buttons
	return busy or Window.is_open() or (Sport.sitting() and true or false)
end)
-- For Persistence Grand Theft: the campers kept here are in its app too, and it can have them brought.
pcall(vise.exports.provide, "camp_life.campers", function(): { any } return company_api.kept() end)
pcall(vise.exports.provide, "camp_life.bring", function(name: string, x: number, y: number, z: number, h: number): boolean
	local o = company_api.garage.order()
	if o and o.slot == name then return false end -- our own driver has it already
	return company_api.bring(name, x, y, z, h)
end)
log("loaded, version 61, Immersive Camping 1.1.0")
