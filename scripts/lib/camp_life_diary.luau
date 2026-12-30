-- Immersive Camping: the travel diary. A book at the camp, with a page for every place you camped at. It writes itself; the
-- window it is read in is camp_life_window's.
local LOG_MAX = 14
-- What the book says about each place, in the order of camp_life_places.luau.
local ABOUT = {
	"Mariana County. Der Platz, an dem alles anfängt: Hier verkaufen sie die Camper.", "Mariana County. Ein Stellplatz für Wohnmobile.",
	"Lummox County. Der Nationalpark mit seinem Besucherzentrum.", "Lummox County. Eine Handvoll Hütten am Hang, darüber ein Aussichtsturm.",
	"Lummox County. Sechs Hütten, alle nach Bäumen benannt.", "Im Norden, am Lake Tallaloko. Ein kleines Ferienresort am Wasser.",
	"Key Lento. Hütten in den Keys.", "Lummox County, ganz im Osten. Ein State Park.",
	"Leonard County. Der große See, der dem Staat den Namen teilt. Angel nicht vergessen.", "Lummox County. Ein See im Norden. Angel nicht vergessen.",
	"Lummox County. Ein Stausee beim Mount Kalaga.", "Lummox County. Ein Stausee im Westen.",
	"Lummox County. Ein Wasserfall unterhalb vom Switchback Point.", "Mariana County. Ein See, benannt nach einer Giftschlange. Schuhe anlassen.",
	"Bei Waning Sands. Ein See im Osten.", "Lummox County. Der höchste Name in dieser Gegend.",
	"Lummox County. Ein Wachturm über den Wäldern.", "Bei Moreau. Ein Wachturm im Norden.",
	"Sumpfland. Lieber nicht direkt am Ufer schlafen.", "Mariana County. Ein Bach in der Wildnis.",
	"Mariana County. Ein Bach in der Wildnis.", "Ein Strand in den Keys, Mariana County.",
	"Abismo Key. Ganz im Süden, mit einer Bootsrampe.", "Lummox County. Ein Leuchtturm im hohen Norden.",
	"Emerald Springs. Quellen und eine Höhle.", "Bei Capri. Ein See nahe der Stadt.", "Kelly County. Ein Bach.",
}
local VISITS = { camper = 1, ranger = 2, animal = 3, stray = 4, passer = 5, cop = 6 }
local VISIT_WORDS = { "Ein anderer Camper kam vorbei.", "Ein Ranger hat den Platz kontrolliert.", "Tierbesuch", "Ein Streuner", "Ein Passant ist stehen geblieben.", "Die Polizei war am Camp." }

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local last: any = nil -- where the camper was, to count the way

	local function d(): any return api.st().diary end
	-- kinds: n night (place), p place found, v visit (who, animal), a animal taken in, c camper bought
	local function write(kind: string, a: number?, b: number?)
		local list = d().log
		table.insert(list, { day = d().nights + 1, kind = kind, a = a or 0, b = b or 0 })
		while #list > LOG_MAX do table.remove(list, 1) end
		api.keep()
	end
	-- For the phone app: what the book says about a place, and the nights spent there.
	function M.about(i: number): string return ABOUT[i] or "" end
	function M.nights(i: number): number return d().at[i] or 0 end
	function M.night(place: number?)
		if place then d().at[place] = (d().at[place] or 0) + 1 end
		write("n", place) -- the night still belongs to that day
		d().nights += 1
		api.keep()
	end
	function M.found(place: number) write("p", place) end
	function M.visit(kind: string, animal: number?)
		d().visits += 1
		write("v", VISITS[kind], animal)
	end
	function M.ranger(kind: string, no: number) write(kind, no) end -- r: one died
	function M.animal(kind: number, name: number) write("a", kind, name) end
	function M.bought() write("c") end
	function M.tick()
		local v = api.current_vehicle()
		if not v or not api.info(api.model_of(v)) then last = nil return end
		local x, y = api.pos(v)
		if last and last.h == v then
			local way = api.dist(x, y, 0, last.x, last.y, 0)
			if way < 60 then d().km += way / 1000 end -- a jump is not a drive
		end
		last = { h = v, x = x, y = y }
	end

	local function line(e: any): string
		local place = api.places[e.a]
		local text
		if e.kind == "n" then text = if place then string.format(tr("Nacht bei: %s."), tr(place[1])) else tr("Eine Nacht irgendwo in Leonida.")
		elseif e.kind == "p" then text = string.format(tr("Neuer Platz: %s."), if place then tr(place[1]) else "?")
		elseif e.kind == "v" then
			text = tr(VISIT_WORDS[e.a] or "Besuch am Camp.")
			if e.a == 2 and e.b > 0 then text = string.format(tr("Ranger %s war am Camp."), api.rangers.name(e.b)) end
			if e.a == 3 or e.a == 4 then text = text .. (if api.kinds[e.b] then ": " .. tr(api.kinds[e.b][2]) .. "." else ".") end
		elseif e.kind == "r" then text = string.format(tr("Ranger %s ist tot."), api.rangers.name(e.a))
		elseif e.kind == "a" then 
			local name = api.names[e.b] or tr("Ein Tier")
			if e.b == 0 then for _, p in api.st().pets do if p.kind == e.a and type(p.name) == "string" then name = p.name end end end
			text = string.format(tr("%s (%s) gehört jetzt dazu."), name, tr(if api.kinds[e.a] then api.kinds[e.a][2] else "Tier"))
		else text = tr("Einen eigenen Camper gekauft!") end
		return text
	end
	-- What happened last, the newest first: { day, words }. book: without the visits that have an entry of their own there (camp_life_deeds).
	function M.lines(book: boolean?): { any }
		local list = {}
		for i = #d().log, 1, -1 do
			local e = d().log[i]
			if not (book and e.kind == "v" and api.deeds and api.deeds.written(e.a, e.day)) then table.insert(list, { e.day, line(e) }) end
		end
		if api.pets then api.pets.lines(list) end -- what your animals did is kept with them
		return list
	end
	-- For the phone: the same thing more than once on a day is one line, and the campers of a day are called by their names.
	function M.short(): { any }
		local list, seen = {}, {}
		for _, l in M.lines() do
			local text = l[2]
			if text == tr(VISIT_WORDS[1]) and api.deeds then
				local names = api.deeds.names(l[1])
				if #names == 1 then text = string.format(tr("%s war am Camp."), names[1])
				elseif #names > 1 then text = string.format(tr("%s und %s waren am Camp."), table.concat(names, ", ", 1, #names - 1), names[#names]) end
			end
			local key = l[1] .. text
			if seen[key] then seen[key].n += 1 else
				seen[key] = { l[1], text, n = 1, named = text ~= l[2] }
				table.insert(list, seen[key])
			end
		end
		for _, l in list do if l.n > 1 and not l.named then l[2] ..= string.format(" (%d ×)", l.n) end end
		return list
	end
	-- The pages: the cover, what happened last, and one for every place you found.
	function M.pages(): { any }
		local s, pages = d(), {}
		local n = 0
		for i in api.places do if api.st().found[i] then n += 1 end end
		local pets = {}
		for _, p in api.st().pets do table.insert(pets, string.format("%s (%s)", api.name_of(p), tr(api.kinds[p.kind][2]))) end
		table.insert(pages, { "REISETAGEBUCH", string.format(
			tr("Tag %d der Reise.\n\nNächte im Camper: %d\nKilometer im Camper: %d\nEntdeckte Plätze: %d von %d\nBesuch am Camp: %d Mal\n\nMit dabei: %s"),
			s.nights + 1, s.nights, math.floor(s.km), n, #api.places, s.visits, if #pets > 0 then table.concat(pets, ", ") else tr("noch niemand")) })
		local lines = {}
		local all = M.lines(true)
		for _, l in all do -- the same thing more than once on a day is one line
			local before = lines[#lines]
			if before and before.day == l[1] and before.text == l[2] then before.n += 1 else table.insert(lines, { day = l[1], text = l[2], n = 1 }) end
		end
		for i, l in lines do lines[i] = string.format(tr("Tag %d: %s"), l.day, l.text) .. (if l.n > 1 then string.format(" (%d ×)", l.n) else "") end
		for from = 1, math.max(1, #lines), 10 do
			local part = {}
			for i = from, math.min(from + 9, #lines) do table.insert(part, lines[i]) end
			table.insert(pages, { "UNTERWEGS", if #part > 0 then table.concat(part, "\n\n") else tr("Noch steht hier nichts. Die Reise fängt gerade erst an.") })
		end
		for _, one in api.rangers.pages() do table.insert(pages, one) end
		if api.deeds then for _, one in api.deeds.pages() do table.insert(pages, one) end end
		local got = {}
		for _, k in { 5, 20, 27 } do if n >= k then table.insert(got, tr(api.rewards[k])) end end
		if #got > 0 then table.insert(pages, { "ERREICHT", table.concat(got, "\n\n") }) end
		for i, p in api.places do
			if api.st().found[i] then
				local nights = s.at[i] or 0
				table.insert(pages, { api.upper(tr(p[1])), string.format("%s\n\n%s\n%s", tr(ABOUT[i] or ""),
					tr(if p.site then "Campingplatz. Hier darf man offiziell stehen." else "Kein offizieller Platz. Der Ranger kommt manchmal vorbei."),
					if nights == 0 then tr("Hier war schon das Camp, aber noch keine Nacht.") elseif nights == 1 then tr("Eine Nacht verbracht.") else string.format(tr("%d Nächte verbracht."), nights)),
					"Ziel setzen", function() api.go_place(i) end, stamp = if p.site then "platz" else "fremd", art = if nights > 0 then "mond" else nil,
					sketch = { string.format("camp_life_skizzen_%d.jpg", (i - 1) // 6 + 1), (i - 1) % 6 % 2 * 0.5, (i - 1) % 6 // 2 / 3, (i - 1) % 6 % 2 * 0.5 + 0.5, (i - 1) % 6 // 2 / 3 + 1 / 3 }, title = p[1] })
			end
		end
		local own = #api.st().own_places
		if own > 0 then table.insert(pages, { "EIGENE PLÄTZE", string.format(tr("Selbst gefunden und gemerkt: %d. Sie sind auf der Karte."), own) }) end
		return pages
	end

	-- A page: { heading, words, what its button says, what it does }
	function M.open()
		api.log("the diary is opened")
		api.window.book(M.pages(), true, nil, nil, "buch")
	end
	function M.clear() last = nil end
	function M.encode(s: any): string
		local t = s.diary
		local at, log = {}, {}
		for i in api.places do if t.at[i] then table.insert(at, i .. "." .. t.at[i]) end end
		for _, e in t.log do table.insert(log, string.format("%d.%s.%d.%d", e.day, e.kind, e.a, e.b)) end
		return string.format("%d,%d,%d/%s/%s", t.nights, math.floor(t.km), t.visits, table.concat(at, ":"), table.concat(log, ":"))
	end
	function M.decode(text: string, s: any)
		local f = string.split(text, "/")
		if #f ~= 3 then return end
		local n = string.split(f[1], ",")
		local t = s.diary
		t.nights, t.km, t.visits = tonumber(n[1]) or 0, tonumber(n[2]) or 0, tonumber(n[3]) or 0
		if f[2] ~= "" then for _, e in string.split(f[2], ":") do
			local p = string.split(e, ".")
			local i, c = tonumber(p[1]), tonumber(p[2])
			if i and c then t.at[i] = c end
		end end
		if f[3] ~= "" then for _, e in string.split(f[3], ":") do
			local p = string.split(e, ".")
			local day, a, b = tonumber(p[1]), tonumber(p[3]), tonumber(p[4])
			if day and a and b and #t.log < LOG_MAX then table.insert(t.log, { day = day, kind = p[2], a = a, b = b }) end
		end end
	end
	return M
end
