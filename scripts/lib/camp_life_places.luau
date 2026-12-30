-- Immersive Camping: camp sites and fine places. Nothing on the map is changed: these are places the game has.
-- Positions: "GTA VI Landmarks Data" (CC BY 4.0) by gtadb.org and contributors, https://map.gtadb.org, by way of Kerosene's
-- locations.txt; picked, renamed and given a size here. They are approximate, so the circles are wide.
-- x, y, how far around it counts; site: camping is allowed, no ranger. The order is stored in saves: only add at the end.
local PLACES = {
	{ "Paradise RV Park", -4043.7, -3123.8, 200, site = true },
	{ "Sunrise RV Park", -3476.7, -4496.5, 180, site = true },
	{ "Mount Kalaga Nationalpark", -3233.6, 6844.6, 250, site = true },
	{ "Switchback Point", -2800, 6150, 120, site = true },
	{ "Kalaga-Hütten", -3715, 7040, 180, site = true },
	{ "Tallaloko Lakeside", -2022.9, 7286.0, 200, site = true },
	{ "The Captain's Cabins", -2154.3, -5267.1, 100, site = true },
	{ "Richard Barebone State Park", -99.8, 5941.3, 450, site = true },
	{ "Lake Leonida", -1975.2, 4731.9, 900 }, { "Lake Tallaloko", -1718.3, 7122.4, 500 },
	{ "Kalaga-Stausee", -2902.0, 6720.9, 400 }, { "Manifest-Stausee", -4577.5, 5826.2, 400 },
	{ "Wasserfall", -2838.3, 5997.7, 100 }, { "Cottonmouth Lake", -3480.2, -4788.0, 300 },
	{ "Lake Bonner", 47.6, 3511.9, 350 }, { "Gipfel des Mount Kalaga", -3430.5, 6370.6, 300 },
	{ "Stone Hills Turm", -4251.4, 6544.3, 220 }, { "Moreau Turm", -3792.2, 7781.7, 220 },
	{ "Buckskin Swamp", -3845.4, 1432.1, 400 }, { "Big Pine Creek", -4573.7, -2161.8, 300 },
	{ "Turkey Creek", -2971.6, -3748.0, 300 }, { "Strand der Permit Keys", -5909.9, -6169.3, 250 },
	{ "Abismo Key", -4904.5, -7184.4, 250 }, { "Leuchtturm im Norden", -3988.3, 8616.2, 250 },
	{ "Höhle bei Emerald Springs", -4529.2, 2691.2, 200 }, { "Tortoise Lake", -6508.3, 341.0, 250 },
	{ "Manifest Creek", -5478.7, 4875.9, 300 },
}
-- Things that stand on a camp site of the game. Two different ones close by and it is taken for one.
local SIGNS = { "prop_am_camping_tent_s_01a", "prop_am_camping_tent_l_01b", "prop_am_firepit_01a", "prop_am_firepit_03a",
	"prop_am_firepit_06a", "prop_am_table_picnic_01a", "prop_am_camping_stove_01a", "prop_am_chair_camping_01a" }
-- What finding places brings, told when you get there.
local REWARDS = {
	[5] = "Fünf Plätze! Zwei Trophäen liegen jetzt bei „Möbel dazustellen“.",
	[20] = "Zwanzig Plätze! Erweiterungen kosten dich 20 % weniger, und mit dem Ranger kann man reden.",
	[27] = "Alle Plätze entdeckt! Die goldene Reisetrophäe wartet auf dich.",
}
local OWN_MAX, AROUND, SAME_M = 10, 45, 150
local TIP_M, TIP_OF = 250, 7 -- a recommended place is at least that far away, and one of that many

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = { places = PLACES }
	local dist, tell, show, log = api.dist, api.tell, api.show, api.log
	local look: any = nil -- the parked camper being looked around: { h, x, y, i, seen, site }
	local told: any = nil -- where the last word about a site was said
	local stood: string? = nil -- the camper of the camp that was counted
	local map_t = 0

	local function found(i: number): boolean return api.st().found[i] == true end
	-- The place around x, y: the one you are deepest in.
	local function place_at(x: number, y: number): number?
		local best, best_d = nil, 1
		for i, p in PLACES do
			local d = dist(x, y, 0, p[2], p[3], 0) / p[4]
			if d < best_d then best, best_d = i, d end
		end
		return best
	end
	local function own_at(x: number, y: number): number?
		for i, o in api.st().own_places do if dist(x, y, 0, o.x, o.y, 0) < SAME_M then return i end end
		return nil
	end
	local function own_name(i: number): string
		local o = api.st().own_places[i]
		return string.format(tr(if o.site then "Campingplatz %d" else "Mein Platz %d"), i)
	end
	local function count(): number
		local n = 0
		for i in PLACES do if found(i) then n += 1 end end
		return n
	end
	M.count, M.rewards, M.own_name = count, REWARDS, own_name
	-- The nearest place you have not found: its number, and the way to it is set.
	function M.tip(): boolean
		local px, py = api.pos(api.me())
		local best, best_d = nil, math.huge
		for i, p in PLACES do
			local d = dist(px, py, 0, p[2], p[3], 0)
			if not found(i) and d < best_d then best, best_d = i, d end
		end
		if not best then return false end
		M.go(best)
		return true
	end
	-- What somebody else recommends: one of the nearest you have not found, but never the one you are at, and not one of those
	-- named lately (told, the last one at its end). The way to it is set. When you know them all: false, and one of those you know.
	function M.recommend(told: { number }?): (boolean, number?)
		local px, py = api.pos(api.me())
		local lately = told or {}
		local function some(known: boolean): number?
			local all = {}
			for i, p in PLACES do
				local d = dist(px, py, 0, p[2], p[3], 0)
				if found(i) == known and d > math.max(p[4], TIP_M) then table.insert(all, { i = i, d = d }) end
			end
			table.sort(all, function(a, b) return a.d < b.d end)
			for _, but in { lately, { lately[#lately] }, {} } do -- the others first; none twice in a row as long as there are two
				local can = {}
				for _, e in all do if #can < TIP_OF and not table.find(but, e.i) then table.insert(can, e.i) end end
				if #can > 0 then return can[math.random(#can)] end
			end
			return nil
		end
		local i = some(false)
		if not i then return false, some(true) end
		M.go(i)
		return true, i
	end
	function M.here(): number? local x, y = api.pos(api.me()) return place_at(x, y) end
	-- Camping is allowed here: a known site, or one that looks like it.
	function M.allowed(x: number, y: number): boolean -- the same for any place, by what is known
		local p, o = place_at(x, y), own_at(x, y)
		if p and (PLACES[p] :: any).site then return true end
		return o ~= nil and api.st().own_places[o].site == true
	end
	function M.site(): boolean
		local x, y = api.pos(api.me())
		if M.allowed(x, y) then return true end
		return look ~= nil and look.site == true and dist(x, y, 0, look.x, look.y, 0) < SAME_M
	end
	local function add_own(x: number, y: number, site: boolean): boolean
		local list = api.st().own_places
		if #list >= OWN_MAX then return false end
		table.insert(list, { x = math.round(x), y = math.round(y), site = site })
		if api.keep() then return true end
		table.remove(list)
		return false
	end

	local function look_around(v: string)
		local x, y, z = api.pos(v)
		if not look or look.h ~= v or dist(x, y, 0, look.x, look.y, 0) > 5 then look = { h = v, x = x, y = y, i = 0, seen = 0, site = false } end
		local l = look
		if l.i < #SIGNS then -- one kind each time; before a camp of ours stands
			l.i += 1
			local o = api.try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", x, y, z, AROUND, vise.mm3_64(SIGNS[l.i]), 0, false)
			if api.exists(o) then l.seen += 1 end
			if l.seen >= 2 and not l.site then l.site = true log(string.format("looks like a camp site: %.0f %.0f", x, y)) end
			return
		end
		if told and dist(x, y, 0, told[1], told[2], 0) < 300 then return end
		local p = place_at(x, y)
		if p and (PLACES[p] :: any).site then api.quiet("Campingplatz: " .. PLACES[p][1] .. ". Hier darfst du campen.")
		elseif l.site then api.quiet("Das ist ein Campingplatz. Hier darfst du campen.")
		elseif p and not found(p) then api.quiet("Schöner Platz für ein Camp: " .. PLACES[p][1] .. ".")
		else return end
		told = { x, y }
	end
	local function count_camp(c: any)
		stood = c.camper
		local p = place_at(c.x, c.y)
		if p then
			if found(p) then return end
			api.st().found[p] = true
			if not api.keep() then api.st().found[p] = nil return end
			local n = count()
			api.quiet(string.format("Neuer Platz entdeckt: %s (%d von %d).", PLACES[p][1], n, #PLACES), 7)
			api.diary.found(p)
			if REWARDS[n] then api.quiet(REWARDS[n]) end -- it is in the diary
		elseif look and look.site and dist(c.x, c.y, 0, look.x, look.y, 0) < 10 and not own_at(c.x, c.y) then
			if add_own(c.x, c.y, true) then api.quiet("Campingplatz auf der Karte gemerkt.") end
		end
		map_t = 0
	end
	local function to_map()
		for i, p in PLACES do api.mark("place" .. i, found(i), p[2], p[3], 20, p[1]) end
		local own = api.st().own_places
		for i = 1, OWN_MAX do
			local o = own[i]
			api.mark("own" .. i, o ~= nil, if o then o.x else 0, if o then o.y else 0, 20, if o then own_name(i) else "")
		end
	end
	function M.tick(dt: number)
		local c = api.camp()
		if c then
			if stood ~= c.camper then count_camp(c) end
		else
			stood = nil
			local v = api.parked()
			if v and api.no_camp() then look_around(v) end
		end
		map_t -= dt
		if map_t <= 0 then map_t = 5 to_map() end
	end

	local function waypoint(name: string, x: number, y: number)
		api.try("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", x, y, 0, 0)
		local px, py = api.pos(api.me())
		api.quiet(string.format("%s: %.1f km entfernt. Das Ziel ist auf der Karte gesetzt.", name, dist(px, py, 0, x, y, 0) / 1000), 6)
	end
	M.goal = waypoint
	function M.go(i: number) waypoint(PLACES[i][1], PLACES[i][2], PLACES[i][3]) end
	function M.title(): string return string.format(tr("Campingplätze (%d von %d)"), count(), #PLACES) end
	-- The map on the table: where you are, every place you found and your own ones, with a pin each. What is chosen is shown beside it.
	local function forget(o: any)
		local at = table.find(api.st().own_places, o)
		if at then table.remove(api.st().own_places, at) api.keep() map_t = 0 api.quiet("Platz vergessen.", 3) end
	end
	local function note_here()
		local nx, ny = api.pos(api.me())
		if #api.st().own_places >= OWN_MAX then tell(string.format(tr("Mehr als %d eigene Plätze gehen nicht."), OWN_MAX)) return end
		if add_own(nx, ny, false) then map_t = 0 api.quiet("Platz gemerkt. Er ist auf der Karte.") end
	end
	function M.sketch(i: number): any -- its drawing, as in the diary: six to a sheet
		local k = (i - 1) % 6
		return { string.format("camp_life_skizzen_%d.jpg", (i - 1) // 6 + 1), k % 2 * 0.5, k // 2 / 3, k % 2 * 0.5 + 0.5, k // 2 / 3 + 1 / 3 }
	end
	function M.menu()
		local x, y = api.pos(api.me())
		local new = not place_at(x, y) and not own_at(x, y)
		local here = place_at(x, y)
		local items: { any } = { { name = if new then "Diesen Platz merken" else "Dein Standort", x = x, y = y, kind = "here", verb = if new then "Merken" else nil, fn = if new then note_here else nil,
			title = "Dein Standort", words = if here and found(here) then tr(PLACES[here][1]) .. "." elseif new then "Gefällt es dir hier? Dann merk dir den Platz, und er bekommt eine Nadel auf der Karte." else "Diesen Platz kennst du schon.", sketch = if here and found(here) then M.sketch(here) else nil } }
		for i, p in PLACES do
			if found(i) then
				local nights = if api.diary then api.diary.nights(i) else 0
				table.insert(items, { name = p[1], x = p[2], y = p[3], kind = if p.site then "site" else "wild", verb = "Ziel setzen", fn = function() waypoint(p[1], p[2], p[3]) end, sketch = M.sketch(i), stamp = if p.site then "platz" else "fremd",
					words = if api.diary then api.diary.about(i) else "", nights = nights, far = dist(x, y, 0, p[2], p[3], 0) })
			end
		end
		for i, o in api.st().own_places do
			table.insert(items, { name = own_name(i), x = o.x, y = o.y, kind = "own", verb = "Ziel setzen", fn = function() waypoint(own_name(i), o.x, o.y) end, far = dist(x, y, 0, o.x, o.y, 0),
				words = "Diesen Platz hast du selbst gefunden und gemerkt.", forget = function() forget(o) end })
		end
		local view: any
		local function more()
			local rows: { any } = {}
			if count() < #PLACES then table.insert(rows, { "Nächsten unentdeckten suchen", function() M.tip() end }) end
			local one = view.items[view.i]
			if one and one.forget then table.insert(rows, { string.format(tr("%s vergessen"), one.name), one.forget }) end
			table.insert(rows, { "Zurück", function() end })
			show(rows, "Karte", M.title(), "karte")
		end
		view = api.window.grid({ look = "karte", title = "Karte", note = M.title(), items = items, i = 1, more = more })
	end
	function M.clear() look, told, stood, map_t = nil, nil, nil, 0 end
	function M.encode(s: any): string
		local bits, own = 0, {}
		for i in PLACES do if s.found[i] then bits += 2 ^ (i - 1) end end
		for _, o in s.own_places do table.insert(own, string.format("%d,%d,%d", o.x, o.y, if o.site then 1 else 0)) end
		return string.format("%d/%s", bits, table.concat(own, ":"))
	end
	function M.decode(text: string, s: any)
		local f = string.split(text, "/")
		local bits = tonumber(f[1]) or 0
		for i in PLACES do if bits // 2 ^ (i - 1) % 2 == 1 then s.found[i] = true end end
		if f[2] and f[2] ~= "" then for _, t in string.split(f[2], ":") do
			local p = string.split(t, ",")
			local x, y = tonumber(p[1]), tonumber(p[2])
			if x and y and #s.own_places < OWN_MAX then table.insert(s.own_places, { x = x, y = y, site = p[3] == "1" }) end
		end end
	end
	return M
end
