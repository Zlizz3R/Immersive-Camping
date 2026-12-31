-- Immersive Camping: how the menus look. Each is the thing it is about: the manual of the camper, the diary, the camping catalogue, the notice
-- board of the shelters, and sheets for the small lists: a locker, a cool box, a gun case, a map, an animal's card, a note pad.
-- The empty pages are pictures (made with _Werkzeug/menues), the words come from camp_life_ink. What is chosen, and what comes of
-- it, stays with camp_life_window; without the pictures that one draws its plain windows as before.
local KRAM = require("camp_life_kram")
local tr = require("camp_life_text")
local W, H = 1536, 960 -- a spread
local BW, BH = 560, 820 -- a sheet
local NAVY, BROWN, RUST, INK = { 29, 43, 58 }, { 66, 47, 32 }, { 150, 58, 34 }, { 34, 32, 28 }
local PALE, WHITE, SOFT = { 104, 112, 122 }, { 255, 255, 255 }, { 120, 96, 70 }
local TURN_S, OPEN_S = 0.34, 0.2
local ROWS, STEP = 9, 62 -- on a sheet
local LIST = "camp_life_kram.png"

-- How the lists are written on each sheet: { colour of the heading, of the small line, of a row, of one that can't be chosen, what lies under a row, under the chosen one, x of the rows }
local SHEETS: { [string]: any } = {
	anleitung = { NAVY, PALE, NAVY, { 160, 165, 172 }, "zeile", "balken", 56 },
	zettel = { NAVY, PALE, { 38, 58, 110 }, { 158, 162, 176 }, nil, "marker", 76, font = "hand" },
	spind = { { 240, 236, 220 }, { 206, 216, 206 }, INK, { 160, 156, 146 }, "schild", "schild_an", 45, hook = "buegel" },
	kuehl = { { 18, 72, 110 }, { 40, 96, 134 }, INK, { 150, 156, 160 }, "schild", "schild_an", 45 },
	koffer = { { 236, 236, 230 }, { 176, 182, 184 }, INK, { 160, 156, 146 }, "schild", "schild_an", 45 },
	karte = { { 34, 58, 40 }, { 74, 96, 70 }, INK, { 160, 156, 146 }, "schild", "schild_an", 45, hook = "nadel_rot" },
	pass = { WHITE, { 206, 230, 224 }, INK, { 160, 156, 146 }, "zeile", "schild_an", 45 },
}
-- The little drawing beside a heading of the diary.
local DOODLES: { [string]: string } = { ["REISETAGEBUCH"] = "camper", ["UNTERWEGS"] = "pfeil", ["DIE RANGER"] = "stern", ["BEGEGNUNGEN"] = "feuer", ["ANDENKEN"] = "becher", ["ERREICHT"] = "pokal", ["EIGENE PLÄTZE"] = "zelt" }

return function(api: any, Draw: any, hints: any, Input: any): any
	local M: any = { rows = ROWS }
	local Ink = require("camp_life_ink")(api, Draw)
	M.ink = Ink
	local function lang(): string return if tr.german() then "de" else "en" end -- asked each time: right at the start the game does not know it yet

	-- ---- tools -----------------------------------------------------------------------------------------------------------------------

	local function kram(name: string, x: number, y: number, w: number?, h: number?, alpha: number?): boolean
		local p, s = Ink.picture(LIST), KRAM[name]
		if p and s then Draw.image(p, x, y, w or s[5], h or s[6], if alpha then { 255, 255, 255, alpha } else nil, s) end
		return p ~= nil and s ~= nil
	end
	M.kram = kram
	local function right_edge(): number
		local wide = Draw.width()
		return if wide > 1920 then (wide + 1920) / 2 else wide
	end
	-- Words that stay as they are until key changes. While new ones are made the old ones are still shown. build(page) writes them.
	local function words(v: any, slot: string, key: string, w: number, h: number, build: (any) -> ()): any
		v.inks = v.inks or {}
		local e = v.inks[slot]
		if not e then e = {} v.inks[slot] = e end
		if e.page and e.page.gone then e.page, e.key = nil, if e.coming then e.key else nil end
		if e.coming and e.coming.gone then e.coming, e.key = nil, nil end
		if e.page and not e.coming and Ink.short(e.page) then e.key = nil end -- a part of it found no room: once more
		if e.key ~= key then
			if e.coming then e.coming:drop() end
			e.key = key
			e.coming = Ink.page(slot, w, h)
			build(e.coming)
			e.coming:done()
		end
		if e.coming and e.coming.ready then
			if e.page then e.page:drop() end
			e.page, e.coming = e.coming, nil
		end
		return e.page
	end
	local function show(page: any, x: number, y: number, alpha: number?) if page then page:draw(x, y, alpha) end end
	local function smooth(t: number): number t = math.clamp(t, 0, 1) return t * t * (3 - 2 * t) end
	-- The buttons under a spread, or under a sheet.
	local function buttons(list: { any }, right: number, y: number)
		local wide = 0
		for _, b in list do wide += Draw.measure(tr(b[2]), Draw.cap_size(13, "bold"), "bold") + (if b[1] == "tilt" then 176 else 110) end
		Draw.round_rect(right - wide, y - 13, wide + 24, 42, 12, { 16, 18, 24, 0.82 })
		hints(list, right, y, { 236, 236, 232, 1 })
	end
	local function spread(v: any): (number, number)
		local x, y = (Draw.width() - W) / 2, 44
		local t = smooth((v.t or 1) / OPEN_S)
		if v.fresh ~= false then
			Draw.set_alpha(t)
			y += (1 - t) * 46
		end
		Draw.rect(0, 0, Draw.width(), 1080, { 8, 9, 12, 0.46 })
		return x, y
	end
	-- A page that turns over the spread: by 1 from right to left, by -1 the other way. It hides that the words behind it change.
	local function leaf(v: any, x: number, y: number, color: any)
		if not v.flip then return end
		local t = v.flip.t / TURN_S
		if t >= 1 then v.flip = nil return end
		local half, edge = W / 2 - 14, 14
		local a = if t < 0.5 then 1 - t * 2 else t * 2 - 1 -- how much of the leaf is to be seen
		local on_right = (t < 0.5) == (v.flip.by > 0)
		local w = half * math.sin(a * math.pi / 2)
		local lx = if on_right then x + W / 2 else x + W / 2 - w
		local lift = (1 - a) * 16
		local fade = if t > 0.8 then (1 - t) / 0.2 else 1
		Draw.rect(lx, y + edge - lift, w, H - edge * 2 + lift, { color[1], color[2], color[3], fade })
		Draw.shape("fade_right", if on_right then lx else lx + w - math.min(w, 180), y + edge - lift, math.min(w, 180), H - edge * 2 + lift, { 40, 28, 12, 0.34 * fade }, if on_right then nil else 180)
		Draw.shape("fade_right", if on_right then lx + w else lx - 70, y + edge, 70, H - edge * 2, { 20, 12, 4, 0.36 * fade }, if on_right then nil else 180)
	end
	function M.flip(v: any, by: number) v.flip = { t = 0, by = by } M.sound("blatt") end
	function M.sound(name: string)
		if vise.audio and vise.audio.play then pcall(vise.audio.play, "lib/camp_life_ton_" .. name .. ".opus", { volume = 0.5 }) end
	end
	local function plain(text: string): string return tr(text) end

	-- ---- the sheets of the small lists ------------------------------------------------------------------------------------------------------

	function M.sheet(v: any): boolean
		local look = SHEETS[v.look] or SHEETS.zettel
		local back = Ink.picture("camp_life_blatt_" .. (if SHEETS[v.look] then v.look else "zettel") .. ".jpg")
		if not back then return false end
		local t = smooth((v.t or 1) / OPEN_S)
		local x, y = right_edge() - BW - 80 + (1 - t) * 60, (1080 - BH) / 2 - 14
		Draw.set_alpha(t)
		Draw.shadow(x, y + 8, BW, BH, 30, { 0, 0, 0, 0.55 })
		Draw.image(back, x, y, BW, BH)
		local all = #v.rows
		local n = math.min(all, ROWS)
		v.top = math.clamp(math.clamp(v.top or 1, v.i - n + 1, v.i), 1, math.max(1, all - n + 1))
		local rx = look[7]
		for k = v.top, v.top + n - 1 do
			local ry, on = y + 176 + (k - v.top) * STEP, k == v.i
			local under = if on then look[6] else look[5]
			if under then kram(under, x + rx, ry, 470, nil, if on and v.rows[k][3] then 0.45 else nil) end
			if look.hook then kram(look.hook, x + rx - (if look.hook == "buegel" then 38 else 14), ry - (if look.hook == "buegel" then 12 else 10)) end
		end
		if all > n then
			Draw.rect(x + BW - 24, y + 176, 5, n * STEP - 14, { 0, 0, 0, 0.22 })
			local len = (n * STEP - 14) * n / all
			Draw.rect(x + BW - 24, y + 176 + (n * STEP - 14 - len) * (v.top - 1) / (all - n), 5, len, { 240, 100, 30, 1 })
		end
		local key = v.top .. "|" .. tostring(v.title)
		for _, row in v.rows do key ..= row[1] .. (if row[3] then "-" else "") end
		show(words(v, "blatt", key, BW, BH, function(p: any)
			local high = if v.look == "zettel" then 84 else 58
			local title = plain(v.title)
			local font = if Ink.measure(title, "big") > BW - 100 then "bold" else "big"
			p:write(title, rx + (if v.look == "anleitung" or v.look == "zettel" then 0 else 4), high - (if v.look == "pass" then 18 else 0), if look.font then "title" else font, look[1], { max = BW - rx - 30 })
			if v.note then p:write(plain(v.note), rx + (if v.look == "anleitung" or v.look == "zettel" then 0 else 4), high + (if v.look == "pass" then 32 else 48), "small", look[2], { max = BW - rx - 40 }) end
			for k = v.top, v.top + n - 1 do
				local row = v.rows[k]
				local inner = rx + (if look.hook == "buegel" then 34 elseif look.hook then 28 elseif v.look == "zettel" then 10 else 20)
				p:write(plain(row[1]), inner, 176 + (k - v.top) * STEP + (if look.font then 12 else 16), look.font or "sans", if row[3] then look[4] else look[3], { max = 470 - (inner - rx) - 14 })
			end
		end), x, y)
		buttons({ { "accept", "Wählen" }, { "back", "Zurück" } }, x + BW - 24, y + BH + 28)
		Draw.set_alpha(1)
		return true
	end

	-- ---- the manual -----------------------------------------------------------------------------------------------------------------------------

	-- The things of a layout from above. list: { x, y, wide, deep, turned, kind }; the camper is at 0, its front is up. cx, cy: where 0, 0 is; s: units for a metre.
	local KIND: { [string]: any } = { fire = { 240, 100, 30, 1 }, tent = { 226, 150, 34, 1 }, roof = { 150, 196, 176, 0.85 }, seat = { 120, 134, 148, 1 }, thing = { 176, 186, 196, 1 }, green = { 120, 168, 96, 1 } }
	local function plan(list: { any }, x: number, y: number, w: number, h: number, left: boolean?, body: { number }, most: number?)
		if most and #list > most then -- a small one: only the biggest things
			list = table.clone(list)
			table.sort(list, function(a, b) return a[3] * a[4] > b[3] * b[4] end)
			for i = #list, most + 1, -1 do list[i] = nil end
		end
		local s = math.min(w / 17, h / 15.5)
		local cx, cy = x + (if left then w - 2.6 * s else 2.6 * s), y + h * 0.46
		local m = if left then -1 else 1
		for pass = 1, 2 do for _, e in list do
			if (e[6] == "roof") ~= (pass == 2) then continue end
			local px, py = cx + m * e[1] * s, cy - e[2] * s
			local ew, eh = math.max(4, e[3] * s), math.max(4, e[4] * s)
			-- a turned piece is drawn askew on a wide screen, so nothing is turned: a quarter turn changes the sides, what stands at a slant is round
			local slant = math.abs(math.sin(2 * e[5]))
			if math.abs(math.sin(e[5])) > 0.7 then ew, eh = eh, ew end
			local color = KIND[e[6]] or KIND.thing
			if e[6] == "fire" or slant > 0.35 and e[6] ~= "roof" and e[6] ~= "tent" then
				local d = if e[6] == "fire" then ew else (ew + eh) / 2
				Draw.shape("circle", px - d / 2, py - d / 2, d, d, color)
			else Draw.rect(px - ew / 2, py - eh / 2, ew, eh, color) end
		end end
		Draw.round_rect(cx - 1.25 * s, cy - body[2] * s, 2.5 * s, (body[2] - body[1]) * s, 7, { 29, 43, 58, 1 })
		Draw.round_rect(cx - 1.25 * s + 3, cy - body[2] * s + 3, 2.5 * s - 6, (body[2] - body[1]) * s - 6, 5, { 255, 255, 255, 1 })
		Draw.rect(cx - 0.9 * s, cy - body[2] * s + 0.5 * s, 1.8 * s, 0.5 * s, { 196, 218, 232, 1 })
	end
	-- Step one: on which side. items: { left = true or false, door = the door is there, fn }
	local function side(v: any): boolean
		local back = Ink.picture(string.format("camp_life_anl_seite_%s_%s.jpg", v.model, lang()))
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		local on = v.items[v.i]
		kram("kreis", x + (if on.left then 389 else 1147) - 280, y + 706)
		for _, one in v.items do if one.door then kram("fahne", x + (if one.left then 389 else 1147) - 105, y + 852) end end
		show(words(v, "seite", "1", W, H, function(p: any)
			for _, one in v.items do if one.door then p:write(plain("Türseite"), (if one.left then 389 else 1147) - 5, 870, "bold", WHITE, { align = "center" }) end end
		end), x, y)
		leaf(v, x, y, { 250, 247, 239 })
		buttons(if v.more then { { "alt", "Mehr" }, { "accept", "Weiter" }, { "back", "Zurück" } } else { { "accept", "Weiter" }, { "back", "Zurück" } }, x + W - 40, y + H + 26)
		return true
	end
	-- Step two: which layout. items: { name, words, picture = { file, u1, v1, u2, v2 } or nil, plan = fn() -> list, note, tag, missing = { names }, fn }
	local CELL_W, CELL_H, COLS, GRID_Y, GRID_STEP = 308, 154, 2, 188, 181
	local function photo(one: any, x: number, y: number, w: number, h: number, left: boolean?): boolean
		local p = if one.picture then Ink.picture(one.picture[1]) else nil
		if p then
			local q = one.picture
			Draw.image(p, x, y, w, h, nil, if left then { q[4], q[3], q[2], q[5] } else { q[2], q[3], q[4], q[5] })
		end
		return p ~= nil
	end
	local function layout(v: any): boolean
		local back = Ink.picture(string.format("camp_life_anl_layout_%s.jpg", lang()))
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		local rows = math.ceil(#v.items / COLS)
		local at = math.ceil(v.i / COLS)
		v.top = math.clamp(math.clamp(v.top or 1, at - 3, at), 1, math.max(1, rows - 3))
		for i = (v.top - 1) * COLS + 1, math.min(#v.items, (v.top + 3) * COLS) do
			local one = v.items[i]
			local gx, gy = x + 56 + (i - 1) % COLS * 334, y + GRID_Y + (math.ceil(i / COLS) - v.top) * GRID_STEP
			if not photo(one, gx, gy, CELL_W, CELL_H, v.left) then
				Draw.rect(gx, gy, CELL_W, CELL_H, { 226, 230, 226, 1 })
				if one.plan then one.drawn = one.drawn or one.plan() plan(one.drawn, gx + 40, gy + 6, CELL_W - 80, CELL_H - 12, v.left, v.body, 12) end
			end
			if i == v.i then
				Draw.frame(gx - 7, gy - 7, CELL_W + 14, CELL_H + 14, 7, { 240, 100, 30, 1 })
			else Draw.frame(gx - 2, gy - 2, CELL_W + 4, CELL_H + 4, 2, { 29, 43, 58, 0.8 }) end
		end
		if rows > 4 then
			Draw.rect(x + 712, y + GRID_Y, 5, 700, { 0, 0, 0, 0.16 })
			Draw.rect(x + 712, y + GRID_Y + 700 * (v.top - 1) / rows, 5, 700 * 4 / rows, { 240, 100, 30, 1 })
		end
		show(words(v, "namen", tostring(v.top), W / 2, H, function(p: any)
			for i = (v.top - 1) * COLS + 1, math.min(#v.items, (v.top + 3) * COLS) do
				p:write(plain(v.items[i].name), 58 + (i - 1) % COLS * 334, GRID_Y + (math.ceil(i / COLS) - v.top) * GRID_STEP + CELL_H + 9, "small", NAVY, { max = CELL_W - 6 })
			end
		end), x, y)
		local one = v.items[v.i]
		local rx = 822
		Draw.rect(x + rx - 10, y + 88, 672, 346, { 255, 255, 255, 1 })
		Draw.shadow(x + rx - 10, y + 92, 672, 346, 14, { 40, 34, 20, 0.35 })
		Draw.rect(x + rx - 10, y + 88, 672, 346, { 255, 255, 255, 1 })
		if not photo(one, x + rx, y + 98, 652, 326, v.left) then
			Draw.rect(x + rx, y + 98, 652, 326, { 232, 236, 230, 1 })
			if one.plan then one.drawn = one.drawn or one.plan() plan(one.drawn, x + rx + 90, y + 108, 470, 306, v.left, v.body) end
		elseif one.plan then
			one.drawn = one.drawn or one.plan()
			plan(one.drawn, x + rx + 392, y + 640, 250, 228, v.left, v.body)
		end
		if one.tag then kram("fahne", x + rx + 442, y + 456) end
		show(words(v, "wahl", v.i .. one.name, W, H, function(p: any)
			p:write(plain(one.name), rx, 460, "big", NAVY, { max = if one.tag then 430 else 640 })
			if one.tag then p:write(plain(one.tag), rx + 541, 474, "small", WHITE, { align = "center" }) end
			local py = p:block(plain(one.words or ""), rx, 520, 640, "sans", NAVY, 31, 4)
			if one.count then p:write(string.format(tr("%d Teile"), one.count), rx, py + 14, "bold", NAVY) py += 46 end
			if one.missing and #one.missing > 0 then
				p:write(plain("Fehlt dir noch aus dem Katalog:"), rx, py + 14, "small", { 200, 70, 20 })
				p:block(table.concat(one.missing, ", "), rx, py + 42, 360, "small", PALE, 25, 6)
			elseif one.missing then p:write(plain("Du hast alles dafür."), rx, py + 14, "small", { 63, 140, 80 }) end
			if one.picture and one.plan then p:write(plain("Grundriss"), rx + 517, 878, "small", PALE, { align = "center" }) end
		end), x, y)
		leaf(v, x, y, { 250, 247, 239 })
		buttons({ { "accept", if v.verb then v.verb else "Aufbauen" }, { "back", "Zurück" } }, x + W - 40, y + H + 26)
		return true
	end
	-- The contents: what can be done at the camper. v.about = { name, picture, lines = { { what, how much } } }
	local function contents(v: any): boolean
		local back = Ink.picture(string.format("camp_life_anl_inhalt_%s.jpg", lang()))
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		for k = 1, #v.rows do kram(if k == v.i then "balken" else "zeile", x + 62, y + 236 + (k - 1) * 66, 640, 54) end
		local a = v.about or {}
		Draw.shadow(x + 812, y + 100, 672, 346, 14, { 40, 34, 20, 0.35 })
		Draw.rect(x + 812, y + 96, 672, 346, { 255, 255, 255, 1 })
		if a.picture then photo(a, x + 822, y + 106, 652, 326, a.left) end
		local key = tostring(a.name)
		for _, r in v.rows do key ..= r[1] end
		for _, l in a.lines or {} do key ..= l[2] end
		show(words(v, "inhalt", key, W, H, function(p: any)
			for k, r in v.rows do
				p:write(plain(r[1]), 86, 252 + (k - 1) * 66, "bold", NAVY, { max = 540 })
				p:write(tostring(k * 2 + 2), 680, 252 + (k - 1) * 66, "bold", NAVY, { align = "right" })
			end
			if a.name then p:write(a.name, 822, 470, "big", NAVY, { max = 650 }) end
			for i, l in a.lines or {} do
				local ly = 540 + (i - 1) * 44
				p:write(plain(l[1]), 822, ly, "sans", PALE)
				p:write(l[2], 1472, ly, "bold", NAVY, { align = "right", max = 420 })
			end
		end), x, y)
		for i = 1, #(a.lines or {}) do Draw.rect(x + 822, y + 540 + i * 44 - 14, 650, 1.5, { 29, 43, 58, 0.28 }) end
		leaf(v, x, y, { 250, 247, 239 })
		buttons({ { "accept", "Wählen" }, { "back", "Zurück" } }, x + W - 40, y + H + 26)
		return true
	end

	-- ---- the map on the table --------------------------------------------------------------------------------------------------------------------------

	local WEST, EAST, NORTH, SOUTH = -10200, 3900, 9832, -8800 -- what the picture shows (_Werkzeug/menues/karte.py)
	local MAP_X, MAP_Y, MAP_W, MAP_H = 44, 32, 678, 896
	local PINS: { [string]: string } = { here = "nadel_blau", site = "nadel_gruen", wild = "nadel_rot", own = "nadel_gelb" }
	local function map(v: any): boolean
		local back = Ink.picture(string.format("camp_life_landkarte_%s.jpg", lang()))
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		local function at(e: any): (number, number) return x + MAP_X + (e.x - WEST) / (EAST - WEST) * MAP_W, y + MAP_Y + (NORTH - e.y) / (NORTH - SOUTH) * MAP_H end
		for i, e in v.items do if i ~= v.i then local px, py = at(e) kram(PINS[e.kind], px - 17, py - 33) end end
		local one = v.items[v.i]
		local px, py = at(one)
		local beat = 1 + math.sin(v.t * 5) * 0.12
		Draw.shape("ring", px - 24 * beat, py - 24 * beat, 48 * beat, 48 * beat, { 214, 60, 30, 0.9 })
		kram(PINS[one.kind], px - 25, py - 50, 50, 60)
		local rx = 812
		if one.sketch then
			local p = Ink.picture(one.sketch[1])
			Draw.shadow(x + rx, y + 196, 640, 400, 12, { 40, 28, 8, 0.4 })
			if p then Draw.image(p, x + rx, y + 192, 640, 400, nil, { one.sketch[2], one.sketch[3], one.sketch[4], one.sketch[5] }) end
			kram("band", x + rx + 245, y + 172)
		end
		if one.stamp then kram(one.stamp .. "_" .. lang(), x + rx + 290, y + 752, nil, nil, 0.9) end
		show(words(v, "karte", v.i .. one.name .. #v.items, W, H, function(p: any)
			local title = plain(one.title or one.name)
			p:write(title, rx, 100, if Ink.measure(title, "big") > 640 then "bold" else "big", { 60, 44, 28 }, { max = 650 })
			if one.far then p:write(string.format(tr("%s entfernt"), tr.far(one.far)), rx, 154, "small", { 120, 96, 66 }) else p:write(v.note, rx, 154, "small", { 120, 96, 66 }) end
			local ty = if one.sketch then 628 else 220
			ty = p:block(plain(one.words), rx, ty, 640, "sans", { 70, 54, 36 }, 32, 4)
			if one.nights and one.nights > 0 then p:write(if one.nights == 1 then plain("Eine Nacht verbracht.") else string.format(tr("%d Nächte verbracht."), one.nights), rx, ty + 10, "small", { 120, 96, 66 }) end
		end), x, y)
		local list: { any } = { { "back", "Zusammenfalten" } }
		if #v.items > 1 then table.insert(list, 1, { "turn", "Nächste Nadel" }) end
		if v.more then table.insert(list, 1, { "alt", "Mehr" }) end
		if one.verb then table.insert(list, 1, { "accept", one.verb }) end
		buttons(list, x + W - 40, y + H + 26)
		return true
	end

	-- ---- the diary -----------------------------------------------------------------------------------------------------------------------------------

	function M.diary(v: any): boolean
		local back = Ink.picture("camp_life_buch.jpg")
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		local first = v.i - (v.i - 1) % 2 -- the left page
		local half = { 78, 808 }
		local q = v.pages[v.i]
		if q and q.button then kram("marker", x + half[(v.i - 1) % 2 + 1] - 10, y + 78, math.min(620, Ink.measure(plain(q.title or q.head), "title") + 24), 44, 0.8) end
		for s = 0, 1 do
			local q = v.pages[first + s]
			if not q then continue end
			local px = x + half[s + 1]
			local sheet = if q.sketch then Ink.picture(q.sketch[1]) else nil
			if sheet then
				Draw.shadow(px + 20, y + 153, 610, 381, 9, { 60, 40, 12, 0.32 })
				Draw.image(sheet, px + 20, y + 150, 610, 381, nil, { q.sketch[2], q.sketch[3], q.sketch[4], q.sketch[5] })
				kram("band", px + 250, y + 132)
			end
			if q.stamp then kram(q.stamp .. "_" .. lang(), px + 250, y + 742, nil, nil, 0.92) end
			local d = q.art or DOODLES[q.head]
			local size = if d then KRAM["z_" .. d] else nil
			if d and q.sketch then kram("z_" .. d, px + 500, y + 800) elseif d and size then kram("z_" .. d, px + 530, y + 54, size[5] * 0.8, size[6] * 0.8) end -- on the line of the heading
		end
		show(words(v, "buch", first .. "|" .. #v.pages .. "|" .. (if v.pages[first] then v.pages[first].text else ""), W, H, function(p: any)
			for s = 0, 1 do
				local q = v.pages[first + s]
				if not q then continue end
				local px = half[s + 1]
				local head = q.title or q.head
				p:write(plain(head), px, 84, if Ink.measure(plain(head), "title") > 480 then "hand" else "title", RUST, { max = 620 })
				local top = if q.sketch then 557 else 149
				p:block(q.text, px, top, 610, "hand", BROWN, 34, if q.sketch then 9 else 21, nil, 34)
				p:write(tostring(first + s), px + (if s == 0 then 0 else 610), 902, "hand", SOFT, { align = if s == 0 then nil else "right" })
			end
		end), x, y)
		leaf(v, x, y, { 243, 231, 205 })
		if #v.pages > 1 then
			if first > 1 then Draw.shape("chevron_left", x - 46, y + H / 2 - 20, 40, 40, { 245, 232, 206, 0.9 }) end
			if first + 2 <= #v.pages then Draw.shape("chevron_right", x + W + 6, y + H / 2 - 20, 40, 40, { 245, 232, 206, 0.9 }) end
		end
		local list = { { "turn", "Blättern" }, { "back", "Zuklappen" } }
		if q and q.button then table.insert(list, 1, { "accept", q.button }) end
		buttons(list, x + W - 40, y + H + 26)
		return true
	end

	-- ---- the catalogue --------------------------------------------------------------------------------------------------------------------------------

	-- Its pages: set 1 is on the right of the first spread, then two to a spread, the even ones on the left. What is in front of them (a newer
	-- version of the mod) is a note stuck over the contents.
	local function where(n: number): (number, boolean) return n // 2 + 1, n % 2 == 0 end -- the spread, and is it on its left
	function M.same_spread(a: number, b: number): boolean return where(a) == where(b) end
	function M.catalogue(v: any): boolean
		local front = v.front or 0
		local n = v.i - front -- the set; below 1: the note
		local no = if n < 1 then 1 else (where(n))
		local back = Ink.picture(string.format("camp_life_kat_%d_%s.jpg", no, lang()))
		if not back then
			if v.last_back and Ink.count() > 0 then return true end
			return false
		end
		v.last_back = true
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		local sets = if no == 1 then { 1 } else { no * 2 - 2, no * 2 - 1 }
		local key = no .. "|" .. (if n < 1 then "note" else "")
		for _, s in sets do local q = v.pages[s + front] if q then key ..= tostring(q.tag) .. tostring(q.button) end end
		for _, s in sets do
			local q = v.pages[s + front]
			if not q then continue end
			local _, left = where(s)
			local px = x + (if left then 8 else 768)
			local on = s == n
			-- both pages always have their button, not only the one that is chosen; and without the picture of it a plain one
			if on then Draw.frame(px, y + 8, 760, 944, 5, { 245, 181, 46, 1 }) end
			if q.hidden then continue end -- not to be had: only its picture and a line that says so
			if q.owned then
				if not kram(if q.good then "schalter_an" else "schalter_aus", px + 44, y + 796) then
					Draw.round_rect(px + 44, y + 800, 112, 56, 28, if q.good then { 47, 122, 77, 1 } else { 150, 154, 160, 1 })
					Draw.shape("circle", px + (if q.good then 104 else 48), y + 804, 48, 48, { 255, 255, 255, 1 })
				end
			else kram("preis", px + 36, y + 734, 164, 164) end
			if not kram(if on then "knopf_an" elseif q.owned then "knopf_aus" else "knopf", px + 204, y + 788, 270, 87) then -- no wider, or it lies on the list beside it
				Draw.round_rect(px + 204, y + 796, 270, 66, 14, if on then { 226, 106, 40, 1 } elseif q.owned then { 120, 126, 134, 1 } else { 31, 109, 99, 1 })
			end
		end
		if n < 1 then
			local q = v.pages[v.i]
			Draw.shadow(x + 60, y + 176, 640, 690, 20, { 0, 0, 0, 0.4 })
			Draw.rect(x + 60, y + 170, 640, 690, { 255, 250, 232, 1 })
			Draw.rect(x + 60, y + 170, 640, 12, { 31, 109, 99, 1 })
			kram("band", x + 300, y + 150)
			kram("neu", x + 566, y + 128)
			key ..= q.text
		end
		local page = words(v, "katalog", key, W, H, function(p: any)
			for _, s in sets do
				local q = v.pages[s + front]
				if not q then continue end
				local _, left = where(s)
				local px = if left then 8 else 768
				if q.hidden then
					p:write(plain(q.tag), px + 48, 814, "bold", PALE)
				elseif q.owned then
					p:write(plain(if q.good then "Steht im Camp" else "Eingepackt"), px + 48, 770, "small", if q.good then { 47, 122, 77 } else PALE)
					p:write(plain(q.button), px + 339, 814, "bold", WHITE, { align = "center" })
				else
					p:write(q.tag, px + 118, 802, if #q.tag > 5 then "bold" else "big", INK, { align = "center" })
					p:write(plain(q.button), px + 339, 814, "bold", WHITE, { align = "center" })
				end
			end
			if n < 1 then
				local q = v.pages[v.i]
				p:write(plain(q.head), 96, 222, "big", { 31, 109, 99 }, { max = 480 })
				p:block(q.text, 96, 296, 568, "sans", INK, 33, 15)
				if q.tag then p:write(plain(q.tag), 96, 812, "bold", RUST, { max = 560 }) end
				p:write(plain("NEU"), 641, 194, "bold", WHITE, { align = "center" })
			end
		end)
		show(page, x, y)
		if api.window and (not page or not page.ready) then -- its words are still being made: what one has to know at once
			for _, s in sets do
				local q = v.pages[s + front]
				if not q then continue end
				local px = x + (if select(2, where(s)) then 8 else 768)
				if q.hidden then api.window.words(plain(q.tag), px + 48, y + 814, 17, { 104, 112, 122, 1 }, "bold") continue end
				api.window.words(plain(q.button), px + 339, y + 814, 17, { 255, 255, 255, 1 }, "bold", "center")
				if q.owned then api.window.words(plain(if q.good then "Steht im Camp" else "Eingepackt"), px + 48, y + 770, 13, if q.good then { 47, 122, 77, 1 } else { 104, 112, 122, 1 }, "bold")
				else api.window.words(q.tag, px + 118, y + 802, 17, { 34, 32, 28, 1 }, "bold", "center") end
			end
		end
		leaf(v, x, y, { 250, 247, 239 })
		if v.i > 1 then Draw.shape("chevron_left", x - 46, y + H / 2 - 20, 40, 40, { 245, 240, 230, 0.9 }) end
		if v.i < #v.pages then Draw.shape("chevron_right", x + W + 6, y + H / 2 - 20, 40, 40, { 245, 240, 230, 0.9 }) end
		local q = v.pages[v.i]
		local list = { { "turn", "Blättern" }, { "back", "Zuklappen" } }
		if q and q.button then table.insert(list, 1, { "accept", q.button }) end
		buttons(list, x + W - 40, y + H + 26)
		return true
	end

	-- ---- the shelters -----------------------------------------------------------------------------------------------------------------------------------

	M.board_rows = 11
	function M.board(v: any, rows: { any }, item: any, one: any, head: any): boolean
		local back = Ink.picture(string.format("camp_life_brett_%s.jpg", lang()))
		if not back then return false end
		local x, y = spread(v)
		Draw.image(back, x, y, W, H)
		for t in v.tabs do kram(if t == v.tab then "reiter_an" else "reiter", x + 80 + (t - 1) * 152, y + 176) end
		Draw.rect(x + 80, y + 218, 604, 4, { 245, 181, 46, 1 })
		local n = math.min(#rows, M.board_rows)
		v.top = math.clamp(math.clamp(v.top, v.i - n + 1, v.i), 1, math.max(1, #rows - n + 1))
		for k = v.top, v.top + n - 1 do if k == v.i then kram("schild_an", x + 80, y + 236 + (k - v.top) * 58, 604, 52) else Draw.rect(x + 84, y + 284 + (k - v.top) * 58, 592, 1.5, { 70, 55, 30, 0.22 }) end end
		if #rows > n then
			local h = n * 58 - 10
			Draw.rect(x + 690, y + 236, 5, h, { 0, 0, 0, 0.16 })
			Draw.rect(x + 690, y + 236 + (h - h * n / #rows) * (v.top - 1) / (#rows - n), 5, h * n / #rows, { 31, 109, 99, 1 })
		end
		local key = v.tab .. "|" .. v.top .. "|" .. #rows
		show(words(v, "liste", key, W / 2, H, function(p: any)
			for t, tab in v.tabs do p:write(plain(tab[1]), 80 + (t - 1) * 152 + 74, 191, "small", if t == v.tab then INK else { 92, 80, 60 }, { align = "center" }) end
			for k = v.top, v.top + n - 1 do
				local row = rows[k]
				local ry = 253 + (k - v.top) * 58
				local wide = p:write(row.one.called or plain(row.item[1]), 100, ry, "bold", INK, { max = 300 })
				if row.one.called then p:write(plain(row.item[1]), 664, ry + 3, "small", { 96, 82, 60 }, { align = "right", max = 540 - wide }) end
			end
		end), x, y)
		if one then
			local p = one.picture
			local sheet = if p then Ink.picture((string.gsub(p[1], "^lib/", ""))) else nil
			if sheet then Draw.image(sheet, x + 790, y + 68, 620, 310, nil, { p[2], p[3], p[4], p[5] }) elseif not p and head then head(x + 1100, y + 236, 200, item[2]) end
			show(words(v, "steckbrief", v.tab .. "|" .. v.i .. "|" .. tostring(one.called) .. one.text .. tostring(one.tag), W, H, function(q: any)
				q:write(one.called or plain(item[1]), 1100, 408, "title", BROWN, { align = "center", max = 600 })
				q:write(one.called or "-", 792, 540, "type", INK, { max = 620 })
				q:write(plain(one.what or item[1]) .. (if one.sex then ", " .. one.sex else ""), 792, 604, "type", INK, { max = 320 })
				q:write(one.years or "", 1130, 604, "type", INK, { max = 280 })
				q:write(one.place or "", 792, 668, "type", INK, { max = 326 })
				q:write(one.tag, 1130, 666, "bold", { 179, 38, 30 }, { max = 280 })
				q:block(one.text, 792, 744, 640, "type", INK, 30, 5)
			end), x, y)
			if one.again then kram("zurueck_" .. lang(), x + 1090, y + 470, nil, nil, 0.9) end
		end
		if v.stamp then
			v.stamp += 1 / 60
			local z = 1 + math.max(0, 0.2 - v.stamp) * 4
			local s = KRAM["vermittelt_" .. lang()]
			kram("vermittelt_" .. lang(), x + 1100 - s[5] * z * 0.65, y + 220 - s[6] * z * 0.65, s[5] * z * 1.3, s[6] * z * 1.3, math.min(1, v.stamp * 8))
		end
		local list = { { "back", "Zurück" } }
		if one then table.insert(list, 1, { "accept", v.button }) end
		if #v.tabs[v.tab].items > 1 then table.insert(list, 1, { "alt", "Nächste Art" }) end
		buttons(list, x + W - 40, y + H + 26)
		return true
	end

	-- ---- an animal's card, and the tag its name is stamped on --------------------------------------------------------------------------------------------

	function M.card(v: any): boolean
		local back = Ink.picture("camp_life_blatt_pass.jpg")
		if not back then return false end
		local t = smooth((v.t or 1) / OPEN_S)
		local x, y = right_edge() - BW - 80 + (1 - t) * 60, (1080 - BH) / 2 - 14
		local q = v.pages[v.i]
		Draw.set_alpha(t)
		Draw.shadow(x, y + 8, BW, BH, 30, { 0, 0, 0, 0.55 })
		Draw.image(back, x, y, BW, BH)
		local p = q.picture
		local sheet = if p then Ink.picture((string.gsub(p[1], "^lib/", ""))) else nil
		if sheet then
			Draw.rect(x + 40, y + 148, 480, 246, { 255, 255, 255, 1 })
			Draw.shadow(x + 40, y + 152, 480, 246, 10, { 0, 0, 0, 0.3 })
			Draw.rect(x + 40, y + 148, 480, 246, { 255, 255, 255, 1 })
			Draw.image(sheet, x + 46, y + 154, 468, 234, nil, { p[2], p[3], p[4], p[5] })
		end
		show(words(v, "blatt", "karte" .. q.text, BW, BH, function(w: any)
			w:write(q.head, 48, 44, "big", WHITE, { max = 460 })
			w:write(plain("Steckbrief"), 48, 94, "small", { 206, 230, 224 })
			w:block(q.text, 48, if p then 430 else 170, 464, "type", INK, 31, if p then 11 else 18)
		end), x, y)
		buttons({ { "back", "Zurück" } }, x + BW - 24, y + BH + 28)
		Draw.set_alpha(1)
		return true
	end
	function M.tag(v: any): boolean
		if not Ink.picture(LIST) then return false end
		local w, h = 700, 375
		local x, y = (Draw.width() - w) / 2, 330
		Draw.set_alpha(smooth((v.t or 1) / OPEN_S))
		kram("marke", x, y, w, h)
		local value = v.value
		show(words(v, "marke", v.title .. "|" .. value, 700, 375, function(p: any)
			p:write(plain(v.title), 350, 128, "small", { 96, 62, 10 }, { align = "center", max = 460 })
			p:write(value, 351, 191, "big", { 246, 222, 160 }, { align = "center", max = 560 })
			p:write(value, 350, 189, "big", { 74, 46, 6 }, { align = "center", max = 560 })
		end), x, y)
		if v.t % 1 < 0.6 then Draw.rect(x + 354 + math.min(280, Ink.measure(value, "big") / 2), y + 184, 3, 44, { 74, 46, 6, 1 }) end
		buttons({ { "accept", "Fertig" }, { "back", if Input.device() == "keyboard" then "Löschen" else "Zurück" } }, x + w - 60, y + h + 10)
		Draw.set_alpha(1)
		return true
	end

	-- ---- which one -----------------------------------------------------------------------------------------------------------------------------------------------

	-- Draws a view; false: it can't be had, and the plain window is drawn.
	function M.draw(v: any, more: any): boolean
		local ok = false
		if v.kind == "list" then ok = if v.look == "inhalt" then contents(v) else M.sheet(v)
		elseif v.kind == "grid" then ok = if v.look == "seite" then side(v) elseif v.look == "karte" then map(v) else layout(v)
		elseif v.kind == "book" then ok = if v.look == "katalog" then M.catalogue(v) elseif v.look == "karte" then M.card(v) else M.diary(v)
		elseif v.kind == "cards" then ok = M.board(v, more.rows, more.item, more.one, more.head)
		elseif v.kind == "type" then ok = M.tag(v) end
		Draw.set_alpha(1)
		return ok
	end
	function M.tick(dt: number, v: any)
		Ink.tick(dt, v ~= nil)
		if v and v.flip then v.flip.t += dt end
		Ink.work()
	end
	M.clear = Ink.clear
	return M
end
