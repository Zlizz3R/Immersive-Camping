-- Immersive Camping: the app on the in-game phone. This is its frame: where it is drawn, the row of buttons at the bottom, going from page
-- to page, and what the pages draw with. The pages are in camp_life_app_places (today, map, places), camp_life_app_campers (yours,
-- the dealer) and camp_life_app_trip (the trip, badges, the check before you drive off).
-- The furniture catalogue and arranging the camp stay with the things in the camp. It is worked with the phone's own buttons:
-- up and down choose, left and right turn over, accept opens, back goes back.
--
-- It is drawn on the handset's own screen (camp_life_handset). Where that can't be had, the same pages come smaller, on a phone
-- drawn beside the game. The game draws only so many pieces at once for all mods, every letter is one. So everything that is no
-- letter comes from one sheet (tools/app_bogen.py) or is a photo (tools/app_fotos.py), and no page may need more than 300.
local SPOT = require("camp_life_app_bogen")
local Handset = require("camp_life_handset")
local has_photos, PHOTOS = pcall(require, "camp_life_camper_photos") -- taken in the game; a silhouette until there is one
if not has_photos then PHOTOS = {} end
local tr = require("camp_life_text")
local SHEET, STARS, PLACES = "lib/camp_life_app.png", "lib/camp_life_sterne.png", "lib/camp_life_app_plaetze.jpg"
-- Pine, amber and cream. night is the colour of the page itself: the corners of a photo that lies on it are painted with it.
local C = {
	card = { 31, 40, 40, 1 }, on = { 45, 59, 57, 1 }, low = { 23, 30, 31, 1 }, line = { 52, 65, 63, 1 }, white = { 247, 243, 231, 1 }, grey = { 172, 183, 177, 1 }, dim = { 104, 118, 113, 1 },
	amber = { 255, 178, 72, 1 }, ink = { 30, 22, 10, 1 }, green = { 126, 214, 142, 1 }, red = { 246, 114, 100, 1 }, blue = { 124, 180, 248, 1 }, night = { 16, 21, 22, 1 }, black = { 8, 11, 12, 1 },
}
-- Where the best of a place's photo is, 0 (left) to 1: that much is kept when only a piece of it is shown.
local BEST = { 0.82, 0.8, 0.55, 0.45, 0.2, 0.6, 0.4, 0.5, 0.78, 0.15, 0.5, 0.45, 0.2, 0.7, 0.35, 0.4, 0.35, 0.25, 0.4, 0.75, 0.5, 0.5, 0.35, 0.5, 0.35, 0.55, 0.7 }
-- A page, in units: the handset's glass is 1080 of them high. On a screen of 1080 lines it is about 650 lines high, so letters
-- need capitals of 18 units and more; the game's own apps have 20 for small print and 28 for headings.
local W_, H_, EDGE = 618, 1080, 24
local SMALL = 16 -- letters are made smaller to fit, but not below this
local SMALLER, FRAME_X, FRAME_Y = 0.8, 14, 42 -- the overlay: how big the page is there, and the rim of the phone around it
local TABS = { { "today", "Heute", "tent" }, { "map", "Karte", "pin" }, { "places", "Plätze", "star" }, { "campers", "Camper", "rv" }, { "trip", "Reise", "book" } }

return function(api: any): any
	local A: any = { tab = 1, stack = {}, pages = {} }
	local F: any = { blur = false }
	local Window = api.window
	local UI, Draw, Input, words = Window.kit, Window.draw, Window.input, Window.words
	local Hand = Handset(api, Draw, Input)
	local phone = api.phone or vise.gameui.phone
	local ox, oy, size = 0, 0, 1 -- where the page is and how big: 0, 0, 1 on the handset
	local toast: any = nil
	local roots: { any } = {}
	for i, t in TABS do roots[i] = { id = t[1], at = 1 } end

	-- ---- what the pages draw with -----------------------------------------------------------------------------------------------

	-- The kit's drawing, in the units of a page.
	local Pen: any = {}
	function Pen.picture(path: string): any return Draw.picture(path) end
	function Pen.rect(x: number, y: number, w: number, h: number, color: any) Draw.rect(ox + x * size, oy + y * size, w * size, h * size, color) end
	function Pen.shape(name: string, x: number, y: number, w: number, h: number, color: any) Draw.shape(name, ox + x * size, oy + y * size, w * size, h * size, color) end
	function Pen.image(p: any, x: number, y: number, w: number, h: number, color: any, uv: any) Draw.image(p, ox + x * size, oy + y * size, w * size, h * size, color, uv) end
	local U: any = { C = C, api = api, app = A, draw = Pen, width = W_ - EDGE * 2 }
	-- How high the capitals may be for the words to fit; not lower than least. Kept, as nothing else is measured so often.
	local fits: { [string]: number }, kept_n, kept_for = {}, 0, ""
	function U.fit(text: string, cap: number, face: string, max: number, least: number): number
		local now = Draw.font_source() .. size -- the game's own letters come a little after the start
		if now ~= kept_for or kept_n > 400 then fits, kept_n, kept_for = {}, 0, now end
		local key = text .. "|" .. cap .. face .. max
		local c = fits[key]
		if not c then
			local wide = Draw.measure((string.gsub(string.gsub(text, "ß", "ss"), "\xC3[\x84\x96\x9C]", "O")), Draw.cap_size(cap * size, face), face) / size
			c = if wide > max then math.min(cap, math.max(least, cap * max / wide * 0.96)) else cap
			fits[key] = c
			kept_n += 1
		end
		return c
	end
	function U.words(text: string, x: number, y: number, cap: number, color: any, face: string?, align: string?, max: number?, typed: boolean?): number
		local c = if max then U.fit(if typed then text else tr(text), cap, face or "plain", max, math.max(SMALL, cap * 0.8)) else cap
		return words(text, ox + x * size, oy + (y + (cap - c) / 2) * size, c * size, color, face, align, if max then max * size else nil, typed) / size
	end
	function U.lines(text: string, width: number, cap: number): { string } return Window.lines(text, width * size, cap * size) end
	-- A picture of the sheet; false when there is no sheet.
	function U.img(name: string, x: number, y: number, w: number, h: number, color: any): boolean
		local p = Draw.picture(SHEET)
		if p then Pen.image(p, x, y, w, h, color, SPOT[name]) end
		return p ~= nil
	end
	-- A card with round corners: of the full width, half or a quarter of it. on: it is the chosen one, with a bright edge.
	local function slab(x: number, y: number, w: number, h: number, c: any)
		local kind = if w > 420 then "full" elseif w > 200 then "half" else "third"
		if not U.img(kind .. "_top", x, y, w, 20, c) then Pen.rect(x, y, w, h, c) return end
		if h > 40 then Pen.rect(x, y + 20, w, h - 40, c) end
		U.img(kind .. "_low", x, y + h - 20, w, 20, c)
	end
	function U.card(x: number, y: number, w: number, h: number, on: boolean?, color: any)
		if on then slab(x - 4, y - 4, w + 8, h + 8, C.amber) end
		slab(x, y, w, h, color or if on then C.on else C.card)
	end
	-- Round corners for what was just drawn: painted over it in the colour it lies on. which: "left" for only those two.
	function U.corners(x: number, y: number, w: number, h: number, color: any, which: string?, r: number?)
		local r = r or 20
		U.img("corner_tl", x, y, r, r, color)
		U.img("corner_bl", x, y + h - r, r, r, color)
		if which == "left" then return end
		U.img("corner_tr", x + w - r, y, r, r, color)
		U.img("corner_br", x + w - r, y + h - r, r, r, color)
	end
	-- A camper; back: what it lies on, then it gets round corners.
	function U.photo(model: string, x: number, y: number, w: number, h: number, back: any, r: number?)
		local p = PHOTOS[model]
		local sheet = if p then Draw.picture(string.format("lib/camp_life_camper_%d.jpg", p[1])) else nil
		if sheet then
			local u, v, uw, vh = p[2] * 409 + 2, p[3] * 204 + 2, 405, 200
			if w / h > 405 / 200 then vh = 405 * h / w v += (200 - vh) * 0.45 else uw = 200 * w / h u += (405 - uw) / 2 end
			Pen.image(sheet, x, y, w, h, nil, { u / 2048, v / 1024, (u + uw) / 2048, (v + vh) / 1024 })
		else
			Pen.rect(x, y, w, h, C.low)
			local m, fit = api.garage.model(model), math.min(w, h * 2)
			if m then U.img(string.lower(m.short), x + (w - fit) / 2 + fit * 0.04, y + (h - fit / 2) / 2 + fit * 0.02, fit * 0.92, fit * 0.46, C.dim) end
		end
		if back then U.corners(x, y, w, h, back, nil, r) end
	end
	-- A place as it looks; one you have still to find only shows that there is something, one of your own a tent.
	function U.view(e: any, x: number, y: number, w: number, h: number, back: any, r: number?)
		local sheet = if e.no and not e.secret then Draw.picture(PLACES) else nil
		if sheet then
			local cw, ch = 682, 227
			local uw, vh = math.min(cw, ch * w / h), math.min(ch, cw * h / w)
			local u = (e.no - 1) % 3 * 683 + math.clamp((BEST[e.no] or 0.5) * cw - uw / 2, 1, math.max(1, cw - uw - 1))
			local v = (e.no - 1) // 3 * 227 + (ch - vh) / 2
			Pen.image(sheet, x, y, w, h, nil, { u / 2048, (v + 1) / 2048, (u + uw - 1) / 2048, (v + vh - 1) / 2048 })
		else
			local p, s = Draw.picture(SHEET), SPOT[if e.secret then "secret" else "own"]
			if not p then Pen.rect(x, y, w, h, C.low) return end
			local part = math.min(1, w / h / 3) * (s[3] - s[1]) / 2
			local mid = (s[1] + s[3]) / 2
			local cut = math.min(1, 3 * h / w) * (s[4] - s[2]) / 2
			local deep = (s[2] + s[4]) / 2
			Pen.image(p, x, y, w, h, nil, { mid - part, deep - cut, mid + part, deep + cut })
		end
		if back then U.corners(x, y, w, h, back, nil, r) end
	end
	-- Small words over a part of a page.
	function U.label(text: string, x: number, y: number, w: number?) U.words(text, x + 4, y, 18, C.amber, "bold", nil, w) end
	-- Five stars, filled up to the value; two pieces, however many there are.
	function U.stars(value: number, x: number, y: number, h: number)
		local p = Draw.picture(STARS)
		if not p then U.words(string.format("%d/5", math.round(value)), x, y, h * 0.7, C.amber, "bold") return end
		Pen.image(p, x, y, h * 5, h, C.dim, { 0, 0, 1, 0.5 })
		Pen.image(p, x, y, h * value, h, C.amber, { 0, 0, value / 5, 0.5 })
	end
	-- Something to press: a sign and words at the left, what it costs or the like at the right. off: it can't be done now.
	U.BUTTON = 72
	function U.button(text: string, value: string?, x: number, y: number, w: number, on: boolean, off: boolean?, sign: string?)
		local color = if on then C.ink elseif off then C.dim else C.white
		if not U.img("button", x, y, w, 72, if on then C.amber else C.card) then Pen.rect(x, y, w, 72, if on then C.amber else C.card) end
		if value then
			local left = if sign then 72 else 24
			if sign then U.img(sign, x + 22, y + 19, 34, 34, if on then C.ink elseif off then C.dim else C.amber) end
			local right = if value == "" then 0 else U.words(value, x + w - 24, y + 26, 20, if on then C.ink elseif off then C.dim else C.amber, "bold", "right", w * 0.42)
			U.words(text, x + left, y + 25, 22, color, "bold", nil, w - 40 - left - right)
		else U.words(text, x + w / 2, y + 25, 22, color, "bold", "center", w - 40) end
	end
	-- Words over several lines; where it goes on below them.
	function U.para(text: string, x: number, y: number, w: number, color: any, cap: number?): number
		local c = cap or 20
		for _, line in U.lines(text, w, c) do U.words(line, x, y, c, color, "plain") y += c * 1.8 end
		return y
	end
	function U.metres(d: number): string
		if d < 30 then return tr("hier") end
		return tr.far(d)
	end
	-- The small thing at the top right that says what is shown; chosen with up, changed with left and right.
	function U.chip(text: string, on: boolean)
		local x, y = W_ - EDGE - 200, 40
		if not U.img("chip", x, y, 200, 46, if on then C.amber else C.on) then Pen.rect(x, y, 200, 46, if on then C.amber else C.on) end
		local color = if on then C.ink else C.white
		U.img("filter", x + 18, y + 11, 24, 24, if on then C.ink else C.amber)
		U.words(text, x + 52, y + 14, 18, color, "bold", nil, 134)
	end
	-- Where a button at the very bottom goes, on the pages without the row of buttons; and where a page with that row ends.
	function U.low(): number return H_ - EDGE - 72 end
	U.FOOT = 986
	-- How far down a long list is.
	function U.bar(x: number, y: number, h: number, first: number, shown: number, all: number)
		if all <= shown then return end
		local len = h * shown / all
		Pen.rect(x, y + (h - len) * (first - 1) / (all - shown), 6, len, C.dim)
	end
	-- The first row to show, so that the chosen one is among them.
	function U.top(top: number?, at: number, shown: number, all: number): number
		return math.clamp(math.clamp(top or 1, at - shown + 1, at), 1, math.max(1, all - shown + 1))
	end

	-- ---- going from page to page ------------------------------------------------------------------------------------------------------

	-- A page is { title = fn(pg) -> words, small words, their colour; rows = fn(pg) -> what accept does on each row; draw = fn(pg, x, y,
	-- w); and, when it wants: side = fn(pg, by) and step = fn(pg, by) -> true when the button was for it, moved = fn(pg); takes =
	-- fn(pg, seconds) -> false when it is done: a page that reads the buttons itself }.
	-- pg: { id, at = the chosen row, ... } is what is remembered of an open page.
	local P: { [string]: any } = A.pages
	function A.page(): any return A.stack[#A.stack] or roots[A.tab] end
	function A.push(id: string, data: any)
		local pg = data or {}
		pg.id, pg.at = id, pg.at or 1
		table.insert(A.stack, pg)
	end
	function A.pop() A.stack[#A.stack] = nil end
	function A.go(id: string) -- to one of the pages at the bottom
		A.stack = {}
		for i, t in TABS do if t[1] == id then A.tab = i end end
	end
	function A.say(text: string, bad: boolean?) toast = { text = text, t = 5, bad = bad } end
	function A.done(ok: boolean, text: string) A.say(text, not ok) end
	function A.hush() toast = nil end

	local mode = "overlay" -- or "handset"
	local raised, mission = false, false -- the phone was taken out for the app; a mission was running already when it opened
	local since, deaf = 0, 0 -- deaf: that long back does not count, as it was for the phone
	local away = 0 -- that long the phone is still to be put away, once it has its own screen again
	local watching = false
	local function rebuild() for _, name in { "places", "campers", "trip" } do P[name].refresh() end end
	A.refresh = rebuild
	-- Not on the handset after all: the same as an overlay, and the phone behind it is put away.
	local function to_overlay()
		mode, away, deaf = "overlay", 3, 0.4
		Hand.close()
	end
	function F.update(self: any, dt: number): boolean
		since += dt
		if deaf > 0 then deaf -= dt Input.consume("back") end
		if toast then toast.t -= dt if toast.t <= 0 then toast = nil end end
		if not api.may_open() then return false end
		if mode == "handset" then
			local why, was_on = Hand.lost()
			if why and was_on then return false end -- put away, or the game wants its screen back
			if why then to_overlay() elseif Hand.state() ~= "on" then return true end -- what is pressed counts once you can see it
		end
		api.sky.update(dt)
		if since > 1 then
			since = 0
			if not mission and api.on_mission() then return false end
			rebuild()
		end
		local pg = A.page()
		local def = P[pg.id]
		if def.takes then
			if not def.takes(pg, dt) and A.page() == pg then A.pop() end
			return true
		end
		if def.tick then def.tick(pg, dt) end
		local rows = def.rows(pg)
		pg.at = math.clamp(pg.at, 1, math.max(1, #rows))
		local by = if Input.pressed("right") or Input.pressed("tab_right") then 1 elseif Input.pressed("left") or Input.pressed("tab_left") then -1 else 0
		if by ~= 0 then
			if not (def.side and def.side(pg, by)) and #A.stack == 0 then A.tab = (A.tab - 1 + by) % #TABS + 1 end
			return true
		end
		local go = if Input.pressed("down") then 1 elseif Input.pressed("up") then -1 else 0
		if go ~= 0 and not (def.step and def.step(pg, go)) and #rows > 0 then
			pg.at = (pg.at - 1 + go) % #rows + 1
			if def.moved then def.moved(pg) end
		end
		if Input.pressed("accept") and rows[pg.at] then
			rows[pg.at]()
			rebuild()
		end
		if Input.pressed("back") then
			if #A.stack == 0 then return false end
			A.pop()
		end
		return true
	end

	-- ---- the picture ------------------------------------------------------------------------------------------------------------------

	local function bottom()
		Pen.rect(0, 988, W_, H_ - 988, C.low)
		Pen.rect(0, 988, W_, 2, C.line)
		local wide = W_ / #TABS
		for i, t in TABS do
			local mid, on = (i - 0.5) * wide, i == A.tab
			if on and not U.img("nav", mid - 38, 998, 76, 40, C.amber) then Pen.rect(mid - 38, 998, 76, 40, C.amber) end
			U.img(t[3], mid - 16, 1002, 32, 32, if on then C.ink else C.grey)
			U.words(t[2], mid, 1048, 18, if on then C.amber else C.grey, if on then "bold" else "plain", "center", wide - 8)
		end
	end
	local function paint()
		if not U.img("page", 0, 0, W_, H_) then Pen.rect(0, 0, W_, H_, C.night) end
		local pg = A.page()
		local def = P[pg.id]
		local title, small, color, chip = def.title(pg)
		title = tr(title)
		local left = if #A.stack > 0 then EDGE + 36 else EDGE + 2
		if #A.stack > 0 then U.img("left", EDGE - 8, 34, 36, 36, C.amber) end -- there is a way back
		local room = W_ - EDGE - left - (if chip then 212 else 0) -- a long name gets smaller letters
		local cap = U.fit(title, 32, "bold", room, 20)
		U.words(title, left, 36 + (32 - cap) / 2, cap, C.white, "bold", nil, room)
		if small then U.words(small, left, 86, 20, color or C.grey, "plain", nil, W_ - EDGE - left - (if chip then 212 else 0)) end
		def.draw(pg, EDGE, 126, U.width)
		if #A.stack == 0 then bottom() end
		if toast then
			local lines = U.lines(toast.text, U.width - 104, 20)
			local h = 44 + #lines * 36 - 16
			local y = (if #A.stack == 0 then 974 else U.low() - 14) - h
			U.card(EDGE, y, U.width, h, false, if toast.bad then { 122, 44, 40, 1 } else { 40, 92, 62, 1 })
			U.img(if toast.bad then "warn" else "check", EDGE + 20, y + h / 2 - 20, 40, 40, if toast.bad then { 255, 196, 186, 1 } else { 178, 240, 190, 1 })
			for i, line in lines do U.words(line, EDGE + 78, y + 22 + (i - 1) * 36, 20, C.white, "plain") end
		end
	end
	function F.draw(self: any, on_top: boolean)
		if mode == "handset" then
			ox, oy, size = 0, 0, 1
			Hand.draw(paint)
			return
		end
		if not on_top then return end
		local wide = Draw.width()
		-- where the game's phone is; the setting for screens where it stands elsewhere is in the GT Persistence app
		local side = 1
		if vise.exports.has("persistence_gt.option") then
			local ok, s = pcall(vise.exports.call, "persistence_gt.option", "side")
			if ok and type(s) == "number" then side = s end
		end
		local right = if side == 2 and wide > 1920 then (wide + 1920) / 2 elseif side == 3 then wide - 430 else wide
		size = SMALLER
		ox, oy = right - 34 - FRAME_X - W_ * size, Draw.height() - 40 - FRAME_Y - H_ * size
		local w, h = W_ * size + FRAME_X * 2, H_ * size + FRAME_Y * 2
		Draw.round_rect(ox - FRAME_X - 2, oy - FRAME_Y - 2, w + 4, h + 4, 34, { 74, 78, 96, 1 })
		Draw.round_rect(ox - FRAME_X, oy - FRAME_Y, w, h, 32, { 9, 10, 15, 1 })
		paint()
	end

	-- ---- open and closed --------------------------------------------------------------------------------------------------------------------

	local LAUNCH = 0xE15DE0A1 -- what the phone's home screen waits for to start an app: held back while ours is open
	function F._closed(self: any)
		away = 0
		if mode == "handset" then
			Hand.close()
			if raised then away = 3 end -- as it was before; otherwise you are back on the phone's home screen
		end
		if watching then watching = false pcall(phone.select_watch, LAUNCH, false) end
		toast = nil
		api.sky.rest()
	end
	-- to: "dealer" opens there, as at the dealer's own place; else it begins with today.
	function A.open(to: string?)
		if Window.is_open() or not api.may_open() then return end
		A.tab, A.stack = 1, {}
		for i, t in TABS do roots[i] = { id = t[1], at = 1 } end
		if to == "dealer" then A.go("campers") A.push("dealer") end
		rebuild()
		api.sky.update(0, true)
		mode = if Hand.open() then "handset" else "overlay"
		raised, mission = mode == "handset" and Hand.state() == "raise", api.on_mission() == true
		since, deaf, toast = 0, 0.4, nil
		away = if mode == "overlay" then 3 else 0
		UI.focus(F)
	end
	function A.is_open(): boolean return UI.is_open(F) == true end
	function A.on_handset(): boolean return A.is_open() and mode == "handset" and Hand.state() == "on" end
	Window.also = A.is_open -- nothing else is offered meanwhile
	A.screen, A.hand = F, Hand
	local function put_away(dt: number)
		if away <= 0 or Hand.state() ~= "off" then return end
		away -= dt
		if A.is_open() and not watching then
			watching = true
			pcall(phone.select_watch, LAUNCH, true)
		end
		if not Hand.out() then return end
		away, deaf = 0, 0.4
		-- as if you had pressed back on it
		for _, action in { 0x308588E6, 0x22A3B800, 0x156F7119 } do api.try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, action, 1.0) end
	end

	-- The tile on the phone's home screen; it shows the next time the phone comes out.
	local tile: any = { t = 2, n = 0 }
	function A.tick(dt: number)
		Hand.tick(dt)
		put_away(dt)
		if tile.id then return end
		tile.t -= dt
		if tile.t > 0 then return end
		tile.t = 6
		tile.n += 1
		local ok, id, why = pcall(api.phone_app, { id = "camp-life", label = "Immersive Camping", icon_path = "lib/camp_life_icon.png", on_open = function() api.safe("app", A.open) end })
		if ok and type(id) == "number" then
			tile.id = id
			api.log("the app is on the phone, " .. id)
		elseif tile.n >= 6 then
			tile.id = -1
			api.log("no app on the phone: " .. tostring(if ok then why else id))
		end
	end
	require("camp_life_app_places")(U)
	require("camp_life_app_campers")(U)
	require("camp_life_app_trip")(U)
	return A
end
