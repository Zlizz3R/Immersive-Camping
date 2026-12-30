-- Immersive Camping: what the workshop of the camp offers (camp_life_tuning). The numbers of the game's parts, their colours and the parts a
-- camper leaves the factory with are in camp_life_tuning_data, made by tools/entwurf/werkstatt/daten.py from what was measured in the game.
-- A group: { key, name, kind, ... }
--   kind "part": slots, and D.LISTS[list] with what goes into them, one after the other
--   kind "set": nothing of the game, only a number that is kept; names, prices, and adds = how much stronger the engine gets
--   kind "mount": a place on the camper (camp_life_mounts)
--   kind "kit": many of the others at once, one of kits: { name, price, words, { [key] = the how manyth } }
-- keeps: bought once, it stays yours and may be fitted again for nothing. look: where the camera looks at. lifts: the camper has to settle.
-- only: the models that take it. loose: the choices are numbered, their name is a kind of colour or just the number.
local D = require("camp_life_tuning_data")
local M: any = {}
local TROTTER, MOOCHER, JOURNEY, VOYAGER = "0x2559BA9E0E35B891", "0x071F190F26C024CC", "0x21D5061307A28EDC", "0x2D3AD15FD56BCBC0" -- vise-validate: model-hash
local HOMES = { TROTTER, MOOCHER, JOURNEY }
M.MODELS = { TROTTER, MOOCHER, JOURNEY, VOYAGER }

M.POWER = {
	{ key = "engine", adds = { 0.12, 0.25, 0.42, 0.62 } },
	{ key = "charge", adds = { 0.22, 0.32 } },
	{ key = "gear", adds = { 0.05, 0.10, 0.16 } },
}
local function adds(key: string): any for _, p in M.POWER do if p.key == key then return p.adds end end return nil end
local function step(n: number, word: string): { string } local out = {} for i = 1, n do table.insert(out, word .. " " .. i) end return out end

M.CATS = {
	{ name = "Pro-Tuning", look = "all", groups = {
		{ key = "kit", name = "Komplett-Kits", kind = "kit", kits = D.KITS, none = "Kein Kit", lifts = true },
		{ key = "ride", name = "Höher- und Tieferlegung", kind = "part", list = "ride", prices = D.RIDE_PRICES, keeps = true, none = "Serienhöhe", lifts = true, note = "Von tiefergelegt bis Monstertruck. Ein aufgebautes Camp richtet sich beim nächsten Aufbauen nach der neuen Höhe." },
	} },
	{ name = "Design", look = "side", groups = {
		{ key = "paint", name = "Lackierung", kind = "part", list = "paint", price = 400, none = "–", also = 0x805D8F10 }, -- a paint is seen only without a foil
		{ key = "foil", name = "Folie: einfarbig", kind = "part", list = "foil", price = 700, none = "–" },
		{ key = "fade", name = "Folie: Farbverlauf", kind = "part", list = "fade", price = 1100, none = "–" },
		{ key = "camo", name = "Folie: Tarnmuster", kind = "part", list = "camo", price = 950, none = "–" },
		{ key = "animal", name = "Folie: Tiermuster", kind = "part", list = "animal", price = 1200, none = "–" },
		{ key = "art", name = "Folie: Kunst", kind = "part", list = "art", price = 1500, none = "–" },
		{ key = "graphic", name = "Folie: Grafik", kind = "part", list = "graphic", price = 1200, none = "–" },
		{ key = "pearl", name = "Farbwechsel-Effekt", kind = "part", list = "pearl", price = 900, none = "Ohne" },
	} },
	{ name = "Karosserie", look = "front", groups = D.BODY },
	{ name = "Leistung", look = "rear", groups = {
		{ key = "engine", name = "Komplettmotor", kind = "set", names = step(4, "Motor, Stufe"), prices = { 900, 1800, 3600, 7200 }, adds = adds("engine"), only = HOMES, keeps = true },
		{ key = "charge", name = "Motoraufladung", kind = "set", names = { "Kompressor", "Turbo" }, prices = { 4800, 5400 }, adds = adds("charge"), only = HOMES, keeps = true },
		{ key = "gear", name = "Getriebe", kind = "set", names = step(3, "Getriebe, Stufe"), prices = { 600, 1500, 3700 }, adds = adds("gear"), only = HOMES, keeps = true },
		{ key = "nitro", name = "Boost", kind = "part", list = "nitro", price = 5000, keeps = true, none = "Ohne", only = HOMES },
		{ key = "smoke", name = "Abgaseffekte", kind = "set", names = { "Rolling Coal", "Rolling Coal XXL", "Auspuffflammen" }, prices = { 2050, 3900, 2600 }, only = HOMES, keeps = true, none = "Ohne", note = "Schwarzer Qualm, sobald du aufs Gas gehst. Kommt aus den LKW-Rohren, wenn welche dran sind." },
	} },
	{ name = "Räder", look = "wheels", groups = {
		{ key = "wheelkit", name = "Rad-Kits", kind = "kit", kits = D.WHEELKITS, none = "Kein Kit", lifts = true },
		{ key = "tyre", name = "Reifenart", kind = "part", list = "tyre", price = 860, keeps = true, none = "Normale Reifen" },
		{ key = "size", name = "Reifenradius", kind = "part", list = "size", prices = D.SIZE_PRICES, keeps = true, none = "Serie", lifts = true },
		{ key = "rim", name = "Felgenart", kind = "part", list = "rim", price = 535, keeps = true, none = "Werksfelgen", only = { TROTTER, MOOCHER } },
		{ key = "rim_small", name = "Felgenart", kind = "part", list = "rim_small", price = 535, keeps = true, none = "Werksfelgen", only = { JOURNEY, VOYAGER } },
		{ key = "rim_paint", name = "Felgenfarben", kind = "part", list = "rim_paint", price = 225, none = "Werksfarbe" },
		{ key = "brake", name = "Bremssattel", kind = "part", list = "brake", price = 225, none = "Werksfarbe" },
	} },
	{ name = "Innenraum", look = "front", groups = {
		{ key = "inside", name = "Farbe", kind = "part", list = "inside", price = 600, none = "Werksfarbe", only = HOMES },
	} },
	{ name = "Dach", look = "roof", groups = {
		{ key = "roof_front", name = "Dach vorn", kind = "mount", place = "roof_front", none = "Leer" },
		{ key = "roof_mid", name = "Dach Mitte", kind = "mount", place = "roof_mid", none = "Leer" },
		{ key = "roof_side", name = "Dach Seite", kind = "mount", place = "roof_side", none = "Leer" },
		{ key = "roof_rear", name = "Dach hinten", kind = "mount", place = "roof_rear", none = "Leer" },
		{ key = "roof_edge", name = "Dachkante", kind = "mount", place = "roof_edge", none = "Leer", look = "side" },
	} },
	{ name = "Anbauten", look = "rear", groups = {
		{ key = "rear_wall", name = "Heckwand", kind = "mount", place = "rear_wall", none = "Leer" },
		{ key = "rear_low", name = "Heckablage", kind = "mount", place = "rear_low", none = "Leer" },
		{ key = "pipes", name = "LKW-Rohre", kind = "mount", place = "pipes", none = "Serie", only = HOMES },
		{ key = "hook", name = "Kupplung und Zieranhänger", kind = "mount", place = "hook", none = "Ohne", note = "An der Anhängerkupplung hängt dein Wohnanhänger, sobald du rückwärts an seine Deichsel fährst." },
		{ key = "flag", name = "Flagge", kind = "mount", place = "flag", none = "Ohne" },
		{ key = "nose", look = "front", name = "Front", kind = "mount", place = "nose", none = "Leer" },
		{ key = "bull", look = "front", name = "Bullenfänger", kind = "mount", place = "bull", none = "Ohne", only = HOMES },
		{ key = "snorkel", look = "front", name = "Schnorchel", kind = "mount", place = "snorkel", none = "Ohne", only = HOMES },
		{ key = "ladder", look = "side", name = "Leiter zum Dach", kind = "mount", place = "ladder", none = "Ohne" },
	} },
}
-- The kits: what a workshop would do in one go. The things in them are the choices of the other pages.
M.KITS = D.KITS

local function hex(text: string, at: number): number return tonumber(string.sub(text, at, at + 7), 16) :: number end
function M.count(g: any): number
	if g.kind == "kit" then return #g.kits end
	if g.kind == "set" then return #g.names end
	return #D.LISTS[g.list].parts // (#D.LISTS[g.list].slots * 8)
end
function M.slots(g: any): { number }?
	if g.kind ~= "part" then return nil end
	local s = D.LISTS[g.list].slots
	return if g.also then { s[1], g.also } else s
end
function M.parts(g: any, i: number): { number }
	local l = D.LISTS[g.list]
	local out, n = {}, #l.slots
	for k = 1, n do table.insert(out, hex(l.parts, ((i - 1) * n + k - 1) * 8 + 1)) end
	return out
end
-- Its slots and, behind them, those the game changes along with them: they have to go back with it.
function M.all(g: any): { number }?
	local s = M.slots(g)
	if not s then return nil end
	s = table.clone(s)
	for _, w in D.WITH[g.list] or {} do if not table.find(s, w) then table.insert(s, w) end end
	return s
end
-- What suspension, tyres and their size do to the handling; with: the how manyth of each group.
function M.effect(by: any, with: any): { road: number, wild: number }
	local road, wild = 0, 0
	local ride = if by.ride and (with.ride or 0) > 0 then D.RIDE_CM[with.ride] else 0
	local size = if by.size and (with.size or 0) > 0 then D.SIZE_CM[with.size] else 0
	road -= ride * 0.035
	wild += ride * 0.07 + math.min(size, 40) * 0.06
	road -= math.max(0, size) * 0.03
	local t = with.tyre or 0
	if t > 0 then road -= 0.2 * t wild += ({ 0.6, 1.1, 1.8, 2.3, 1.6 })[t] or 0 end
	return { road = math.clamp(road, -2.6, 2), wild = math.clamp(wild, -2, 6.6) }
end
-- The how manyth has this part in its first slot; 0 when it is none of them.
function M.find(g: any, part: number): number
	local l = D.LISTS[g.list]
	local text, wide = string.format("%08X", part), #l.slots * 8
	local at = 1
	while true do
		local k = string.find(l.parts, text, at, true)
		if not k then return 0 end
		if (k - 1) % wide == 0 then return (k - 1) // wide + 1 end
		at = k + 1
	end
end
-- Colours in families, dark to light in each, instead of one long row: { seq = the choices one after the other, at = { [choice] = place in seq }, of = { [choice] = family },
-- list = { { name, from, to, best = its most colourful one, rgb } } }; nil for what is no list of colours.
local FAMILIES = { { "Schwarz", "sa" }, { "Grau", "g" }, { "Weiß", "w" }, { "Beige", "c" }, { "Braun", "d" }, { "Gelb", "y" }, { "Orange", "o" }, { "Rot", "rk" }, { "Pink", "p" }, { "Violett", "v" }, { "Blau", "nbh" }, { "Türkis", "t" }, { "Grün", "umlq" } }
local sorted: { [string]: any } = {}
function M.rgb(g: any, i: number): { number }
	local l, c = D.LISTS[g.list], {}
	for p = 1, 5, 2 do table.insert(c, tonumber(string.sub(l.rgb, (i - 1) * 6 + p, (i - 1) * 6 + p + 1), 16)) end
	return c
end
function M.families(g: any): any
	if g.kind ~= "part" then return nil end
	local l = D.LISTS[g.list]
	if not l.words or not l.rgb then return nil end
	if sorted[g.list] then return sorted[g.list] end
	local out: any = { seq = {}, at = {}, of = {}, list = {} }
	for _, f in FAMILIES do
		local items: { any } = {}
		for i = 1, M.count(g) do
			if string.find(f[2], string.sub(l.words, i, i), 1, true) then
				local c = M.rgb(g, i)
				local high, low = math.max(c[1], c[2], c[3]), math.min(c[1], c[2], c[3])
				table.insert(items, { i, c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11, high - low, c })
			end
		end
		if #items > 0 then
			table.sort(items, function(a, b) return if a[2] == b[2] then a[1] < b[1] else a[2] < b[2] end)
			local best = items[math.ceil(#items / 2)] -- black, grey and white have none that stands out
			if #f[2] > 1 or not string.find("gw", f[2], 1, true) then for _, one in items do if one[3] > best[3] and f[1] ~= "Schwarz" then best = one end end end
			if f[1] == "Schwarz" then best = items[1] elseif f[1] == "Weiß" then best = items[#items] end
			table.insert(out.list, { name = f[1], from = #out.seq + 1, to = #out.seq + #items, best = best[1], rgb = best[4] })
			for _, one in items do table.insert(out.seq, one[1]) out.at[one[1]], out.of[one[1]] = #out.seq, #out.list end
		end
	end
	sorted[g.list] = out
	return out
end
function M.price(g: any, i: number): number
	if g.kind == "kit" then return g.kits[i].price end
	return if g.prices then g.prices[i] or 0 else g.price or 0
end
function M.name(g: any, i: number, tr: any): string
	if g.kind == "kit" then return tr(g.kits[i].name) end
	if g.names then return tr(g.names[i]) end
	local l = D.LISTS[g.list]
	if l.names then return tr(l.names[i]) end
	local f = M.families(g)
	if f then -- its family, and the how manyth it is in there
		local one = f.list[f.of[i]]
		return string.format("%s %d", tr(one.name), f.at[i] - one.from + 1)
	end
	return string.format("%s %d", tr(l.one or "Nummer"), i)
end
-- Up to nine colours of the same family, the chosen one in the middle as far as it goes; nil for what has no colours.
function M.swatches(g: any, i: number): any
	if g.kind ~= "part" then return nil end
	local l = D.LISTS[g.list]
	if not l.rgb then return nil end
	local f = M.families(g)
	if not f then return nil end
	local one = f.list[f.of[i] or 1] -- only its own family
	local n, k = one.to - one.from + 1, if i == 0 then 0 else f.at[i] - one.from + 1
	local first = math.clamp(k - 5, 0, math.max(0, n - 9))
	local list = {}
	for j = first + 1, math.min(n, first + 9) do table.insert(list, M.rgb(g, f.seq[one.from + j - 1])) end
	return { list = list, at = k - first, n = k, count = n, family = f.of[i] or 0, families = f.list }
end
return M
