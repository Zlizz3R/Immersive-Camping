-- Immersive Camping: pages of the phone app: today, the map, the places and a place's own page. Where camping is allowed, where it is put
-- up with and where it is not; where you have been; the ranger, what others wrote (camp_life_reviews) and which animals live there.
-- The picture of the map (tools/app_karte.py) and the part of the world on it.
local MAP = "lib/camp_life_karte.png"
local WEST, EAST, SOUTH, NORTH = -10200, 3900, -8800, 9832
local MAP_W, MAP_H, NEAR_H, TALL = 618, 722, 678, 896 / 1184 -- its window in the app, from edge to edge, and lower beside a place's card; how wide the picture is for its height
local CLOSE = 2.3 -- how much closer it moves to the chosen place
local ROWS, ROW_H, ROW_GAP = 5, 160, 11
local SKY = "lib/camp_life_app_himmel.jpg" -- tools/app_fotos.py: a row for each time of day, in it clear, clouds, overcast; each 636 x 279, every 640 and 282
local SKY_ROW, SKY_COL = { morning = 0, day = 1, evening = 2, night = 3 }, { clear = 0, clouds = 1, overcast = 2, fog = 2 }
-- The animals of the places on the photos of the pets: { the sheet camp_life_tiere_N.jpg, column, row }. Deer have none.
local SEEN: { [string]: any } = {
	crm_skunk_spottedeastern_m_00 = { 9, 3, 0 }, crm_cat_feral_m_00 = { 7, 1, 0 }, crm_raccoon_northern_m_00 = { 8, 0, 2 }, crm_opossum_virginia_m_00 = { 8, 3, 2 }, crm_fox_redamerican_m_00 = { 8, 0, 3 },
	crm_rabbit_cottontaileastern_m_00 = { 8, 2, 3 }, crm_armadillo_ninebanded_m_00 = { 8, 1, 4 }, crm_goat_alpine_f_00 = { 8, 3, 4 }, crr_tortoise_gopher_m_00 = { 9, 0, 0 },
}
-- How it stands with camping somewhere: { words, one word, colour }
local STATES: { [string]: any } = {
	ok = { "Erlaubt", "Erlaubt", { 126, 214, 142, 1 } },
	permit = { "Genehmigt", "Genehmigt", { 104, 208, 200, 1 } },
	liked = { "Geduldet", "Geduldet", { 124, 180, 248, 1 } },
	empty = { "Unbewacht", "Unbewacht", { 190, 198, 194, 1 } },
	wild = { "Auf eigenes Risiko", "Risiko", { 255, 178, 72, 1 } },
	city = { "Verboten", "Verboten", { 246, 114, 100, 1 } },
}
-- What the map and the list can be narrowed to. A place you have not found only shows where nothing is given away by it.
local FILTERS = {
	{ "Alle", function(_: any): boolean return true end },
	{ "Erlaubt", function(e: any): boolean return e.state == "ok" or e.state == "permit" or e.state == "liked" end },
	{ "Favoriten", function(e: any): boolean return e.fav end },
	{ "Am Wasser", function(e: any): boolean return e.kinds ~= nil and (e.kinds.lake or e.kinds.creek or e.kinds.beach or e.kinds.falls or e.kinds.light) == true end },
	{ "Berge", function(e: any): boolean return e.kinds ~= nil and (e.kinds.mountain or e.kinds.tower) == true end },
	{ "Besucht", function(e: any): boolean return e.found end },
	{ "Neu", function(e: any): boolean return not e.found end },
}
local GOOD_TONIGHT = { ok = true, permit = true, liked = true }

local tr = require("camp_life_text")
return function(U: any)
	local api, A, C, Draw, words, P = U.api, U.app, U.C, U.draw, U.words, U.app.pages -- Draw: in the units of a page, see camp_life_app
	local items: { any }, shown: { any }, here: any = {}, {}, nil
	local filter = 1

	-- ---- what it knows ----------------------------------------------------------------------------------------------------------------

	-- The rules are those the visits at the camp go by: a camp site is free, in town the police come, anywhere else the ranger.
	function A.state(x: number, y: number, site: boolean?): (string, any)
		if site or api.places_at.allowed(x, y) then return "ok", api.rangers.about(x, y) end
		if api.city.here(x, y) then return "city", nil end
		local r = api.rangers.about(x, y)
		if not r.name then return "empty", r end
		return (if r.permit then "permit" elseif r.friend then "liked" else "wild"), r
	end
	-- What that means, in a line or two.
	local function meaning(state: string, r: any): string
		if state == "ok" then return "Campingplatz. Hier darfst du stehen, solange du willst." end
		if state == "city" then return "In der Stadt beschweren sich die Leute, und die Polizei schickt dich weg." end
		if state == "permit" then return "Du hast eine Genehmigung für diese Gegend." end
		if state == "liked" then return string.format(tr("Ranger %s mag dich und drückt ein Auge zu."), r.name) end
		if state == "empty" then return "Hier ist gerade kein Ranger im Dienst." end
		return string.format(tr("Erwischt dich der Ranger, kostet es $%d."), r.fine)
	end
	A.meaning = meaning
	local function narrow()
		shown = {}
		for _, e in items do if FILTERS[filter][2](e) then table.insert(shown, e) end end
	end
	local function refresh()
		local x, y = api.pos(api.me())
		local st = api.st()
		items = {}
		for i, p in api.places do
			local found = st.found[i] == true
			local known = found or p.site == true
			local state, ranger = A.state(p[2], p[3], p.site)
			local about = tr(api.diary.about(i))
			local region = string.match(about, "%a+ County") or string.match(about, "^([^%.]+)%.") or ""
			table.insert(items, {
				key = "p" .. i, no = i, x = p[2], y = p[3], state = state, ranger = ranger, found = found, nights = api.diary.nights(i), region = region,
				-- a place you have to find yourself gives nothing away before; the camp sites are known to everybody
				reviews = if known then api.reviews.of(i, ranger) else nil, animals = if found then api.reviews.animals(i) else nil, kinds = if known then api.reviews.kinds(i) else nil,
				name = if known then p[1] else "Geheimtipp", secret = not known,
				about = if known then about else region .. tr(". Noch nicht entdeckt: Schlag dort dein Camp auf."),
				go = function() api.places_at.go(i) end,
			})
		end
		for i, o in st.own_places do
			local state, ranger = A.state(o.x, o.y, o.site)
			local name = api.places_at.own_name(i)
			table.insert(items, { key = string.format("o%d,%d", o.x, o.y), x = o.x, y = o.y, state = state, ranger = ranger, found = true, own = true, nights = 0, name = name,
				about = "Selbst gefunden und gemerkt.", go = function() api.places_at.goal(name, o.x, o.y) end })
		end
		for _, e in items do
			e.d, e.fav = api.dist(x, y, 0, e.x, e.y, 0), st.favs[e.key] == true
			if e.reviews then e.value = api.reviews.value(e.reviews) end
		end
		table.sort(items, function(a, b) return a.d < b.d end)
		local state, ranger = A.state(x, y, api.places_at.site())
		here = { x = x, y = y, state = state, ranger = ranger, no = api.places_at.here() }
		narrow()
	end
	function A.items(): { any } return items end
	function A.shown(): { any } return shown end
	function A.here(): any return here end
	function A.filter(n: number?): string if n then filter = n narrow() end return FILTERS[filter][1] end
	local function item(key: string?): any
		for _, e in items do if e.key == key then return e end end
		return nil
	end
	A.item = item
	local function been(e: any): string?
		if e.nights > 0 then return if e.nights == 1 then tr("1 Nacht") else string.format(tr("%d Nächte"), e.nights) end
		return if e.found and not e.own then tr("besucht") else nil
	end
	local function side_note(e: any): string? return been(e) or if e.secret then e.region else nil end -- they all have the same name
	-- Where to stay tonight: allowed there, liked by others, not too far; rather one you don't know yet.
	function A.tip(): any
		local best, best_v = nil, -math.huge
		for _, e in items do
			if e.value and GOOD_TONIGHT[e.state] and e.d > 400 then
				local v = e.value - e.d / 2500 + (if e.nights == 0 then 0.6 else 0) + (if e.fav then 0.4 else 0)
				if v > best_v then best, best_v = e, v end
			end
		end
		return best
	end

	-- ---- choosing a place, on the map and in the list ---------------------------------------------------------------------------------------

	-- Row 1 is the filter, the places follow. The chosen one stays chosen while you drive and they change their order.
	local function rows(pg: any): { any }
		if pg.key == nil then pg.at = math.min(2, #shown + 1) end
		if pg.at > 1 then
			if not (shown[pg.at - 1] and shown[pg.at - 1].key == pg.key) then
				for i, e in shown do if e.key == pg.key then pg.at = i + 1 end end
			end
			pg.at = math.min(pg.at, #shown + 1)
			pg.key = if shown[pg.at - 1] then shown[pg.at - 1].key else ""
		end
		local list: { any } = { function() filter = filter % #FILTERS + 1 narrow() end }
		for _, e in shown do table.insert(list, function() A.push("place", { key = e.key, part = 1 }) end) end
		return list
	end
	local function moved(pg: any) pg.key = if pg.at > 1 and shown[pg.at - 1] then shown[pg.at - 1].key else "" end
	local function side(pg: any, by: number): boolean
		if pg.at > 1 then return false end
		filter = (filter - 1 + by) % #FILTERS + 1
		narrow()
		return true
	end
	local function head(name: string): (string, string, any, boolean)
		return name, string.format(tr("%d von %d Plätzen"), #shown, #items), C.grey, true
	end
	local function nothing(x: number, y: number, w: number)
		Draw.shape("circle", x + w / 2 - 62, y + 150, 124, 124, C.card)
		U.img(if FILTERS[filter][1] == "Favoriten" then "heart_o" else "pin", x + w / 2 - 32, y + 180, 64, 64, C.amber)
		words("Nichts dabei", x + w / 2, y + 310, 26, C.white, "bold", "center")
		words(if FILTERS[filter][1] == "Favoriten" then "Merk dir einen Platz mit dem Herz." else "Schau mal, was die anderen Filter zeigen.", x + w / 2, y + 362, 20, C.grey, "plain", "center", w)
	end
	-- How it stands with camping there: a dot in its colour, and the words.
	local function standing(state: string, short: boolean, x: number, y: number, cap: number, max: number?)
		local s = STATES[state]
		Draw.shape("circle", x, y + cap / 2 - 8, 16, 16, s[3])
		words(s[if short then 2 else 1], x + 26, y, cap, s[3], "bold", nil, if max then max - 26 else nil)
	end

	-- ---- the map ------------------------------------------------------------------------------------------------------------------------------

	local cam = { u = 0.5, v = 0.5, z = 1 }
	local function on_map(x: number, y: number): (number, number) return (x - WEST) / (EAST - WEST), (NORTH - y) / (NORTH - SOUTH) end
	-- A window onto the map around u, v (0 to 1 each), z times closer than the whole of it; sign puts something at a place of the world.
	local function window(mx: number, my: number, mw: number, mh: number, u: number, v: number, z: number): any
		local fw = 1 / z
		local fh = fw * TALL * mh / mw
		local u0, v0 = math.clamp(u - fw / 2, 0, 1 - fw), math.clamp(v - fh / 2, 0, math.max(0, 1 - fh))
		local picture = Draw.picture(MAP)
		if picture then Draw.image(picture, mx, my, mw, mh, nil, { u0, v0, u0 + fw, v0 + fh }) else Draw.rect(mx, my, mw, mh, { 40, 54, 52, 1 }) end
		return function(name: string, wx: number, wy: number, size: number, color: any, stands: boolean?) -- stands: its tip is at the place, not its middle
			local a, b = on_map(wx, wy)
			local sx, sy = mx + (a - u0) / fw * mw, my + (b - v0) / fh * mh
			if sx < mx + size / 2 or sx > mx + mw - size / 2 or sy < my + size / 2 or sy > my + mh - size / 2 then return end
			if stands then sy = math.max(my + size / 2, sy - size * 0.46) end
			if not U.img(name, sx - size / 2, sy - size / 2, size, size, color) then Draw.shape("circle", sx - size / 2, sy - size / 2, size, size, color) end
		end
	end
	P.map = {
		rows = rows, moved = moved, side = side,
		title = function(_: any) return head("Karte") end,
		tick = function(pg: any, dt: number) -- it glides to the chosen place
			local e = if pg.at > 1 then shown[pg.at - 1] else nil
			local u, v, z = 0.5, 0.49, 1
			if e then u, v = on_map(e.x, e.y) z = CLOSE end
			local k = math.min(1, dt * 7)
			cam.z += (z - cam.z) * k
			cam.u += (u - cam.u) * k
			cam.v += (v - cam.v) * k
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local e = if pg.at > 1 then shown[pg.at - 1] else nil
			local mh = if e then NEAR_H else MAP_H
			local sign = window(0, y - 2, MAP_W, mh, cam.u, cam.v, cam.z)
			Draw.rect(0, y - 2, MAP_W, 2, C.line)
			Draw.rect(0, y - 4 + mh, MAP_W, 2, C.line)
			local big = if cam.z > 1.5 then 34 else 26
			for i = #shown, 1, -1 do
				local o = shown[i]
				if o ~= e then sign(if o.found then "dot_been" else "dot_new", o.x, o.y, big, STATES[o.state][3]) end
			end
			for _, c in A.mine() do if not c.lost then sign("dot_rv", c.x, c.y, big + 12, nil) end end
			if e then sign("dot_at", e.x, e.y, big + 26, STATES[e.state][3], true) end
			if here then sign("dot_me", here.x, here.y, 46, C.blue) end
			U.chip(FILTERS[filter][1], pg.at == 1)
			if #shown == 0 then nothing(x, y, w) return end
			local cy = y + mh + 10
			if not e then -- seen as a whole: what the colours mean
				U.card(x, cy, w, 112, false)
				for i, k in { "ok", "permit", "liked", "wild", "empty", "city" } do
					local lx, ly = x + 24 + (i - 1) % 3 * 184, cy + 26 + (i - 1) // 3 * 42
					Draw.shape("circle", lx, ly, 18, 18, STATES[k][3])
					words(STATES[k][2], lx + 28, ly, 19, C.white, "plain", nil, 146)
				end
				return
			end
			U.card(x, cy, w, 156, true)
			U.view(e, x, cy, 152, 156)
			U.corners(x, cy, 152, 156, C.amber, "left")
			local tx, room = x + 172, w - 192
			words(e.name, tx, cy + 24, 24, C.white, "bold", nil, room - (if e.fav then 40 else 0))
			if e.fav then U.img("heart", x + w - 50, cy + 20, 30, 30, C.red) end
			standing(e.state, true, tx, cy + 70, 20)
			if e.value then U.stars(e.value, x + w - 138, cy + 67, 24) end
			local far = words(U.metres(e.d), tx, cy + 114, 19, C.white, "plain")
			local b = side_note(e)
			if b then words(b, x + w - 20, cy + 114, 19, C.grey, "plain", "right", room - far - 20) end
		end,
	}

	-- ---- the list -----------------------------------------------------------------------------------------------------------------------------

	P.places = {
		rows = rows, moved = moved, side = side, refresh = refresh,
		title = function(_: any) return head("Plätze") end,
		draw = function(pg: any, x: number, y: number, w: number)
			U.chip(FILTERS[filter][1], pg.at == 1)
			if #shown == 0 then nothing(x, y, w) return end
			local h, gap, wide = ROW_H, ROW_GAP, 172
			pg.top = U.top(pg.top, math.max(1, pg.at - 1), ROWS, #shown)
			for i = pg.top, math.min(#shown, pg.top + ROWS - 1) do
				local e, cy, on = shown[i], y + (i - pg.top) * (h + gap), i == pg.at - 1
				U.card(x, cy, w, h, on)
				U.view(e, x, cy, wide, h)
				U.corners(x, cy, wide, h, if on then C.amber else C.night, "left")
				local tx, room = x + wide + 20, w - wide - 40
				words(e.name, tx, cy + 25, 23, C.white, "bold", nil, room - (if e.fav then 40 else 0))
				if e.fav then U.img("heart", x + w - 50, cy + 20, 30, 30, C.red) end
				standing(e.state, true, tx, cy + 71, 20)
				if e.value then U.stars(e.value, x + w - 138, cy + 68, 24) end
				local far = words(U.metres(e.d), tx, cy + 116, 19, C.white, "plain")
				local b = side_note(e)
				if b then words(b, x + w - 20, cy + 116, 19, C.grey, "plain", "right", room - far - 20) end
			end
			U.bar(x + w + 9, y, ROWS * (h + gap) - gap, pg.top, ROWS, #shown)
		end,
	}

	-- ---- a place's own page: leafed through with left and right --------------------------------------------------------------------------------

	local function parts(e: any): { any } -- { name, which leaf of it }
		local list: { any } = { { "Info", 1 }, { "Ranger", 1 } }
		for i = 1, if e.reviews then math.ceil(#e.reviews / 2) else 1 do table.insert(list, { "Bewertungen", i }) end
		table.insert(list, { "Tiere", 1 })
		return list
	end
	A.parts = parts
	local LEAVES = { { "Info", 0.18 }, { "Ranger", 0.23 }, { "Bewertungen", 0.36 }, { "Tiere", 0.23 } } -- and how much of the width
	local function comma(n: number): string
		local s = string.format("%.1f", n)
		return if tr.german() then (string.gsub(s, "%.", ",")) else s
	end
	P.place = {
		title = function(pg: any)
			local e = item(pg.key)
			if not e then return "Platz", "" end
			return e.name, U.metres(e.d) .. (if e.d >= 30 then tr(" entfernt") else ""), C.grey
		end,
		rows = function(pg: any): { any }
			local e = item(pg.key)
			if not e then return {} end
			return { function() e.go() A.say("Route ist gesetzt.") end, function()
				local favs = api.st().favs
				favs[e.key] = if favs[e.key] then nil else true
				api.keep()
				A.say(if favs[e.key] then "Gemerkt. Du findest ihn bei den Favoriten." else "Nicht mehr gemerkt.")
			end }
		end,
		side = function(pg: any, by: number): boolean
			local e = item(pg.key)
			if e then pg.part = (pg.part - 1 + by) % #parts(e) + 1 end
			return true
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local e = item(pg.key)
			if not e then return end
			local list = parts(e)
			pg.part = math.clamp(pg.part, 1, #list)
			local part, r = list[pg.part], e.ranger
			local s, low = STATES[e.state], U.low()
			-- the photo, and on it how it stands with camping here
			U.view(e, x, y, w, 190)
			U.img("shade_low", x, y + 90, w, 100, C.black)
			U.corners(x, y, w, 190, C.night)
			standing(e.state, false, x + 22, y + 146, 23, w - 200)
			if e.value then U.stars(e.value, x + w - 162, y + 143, 28) end
			-- the leaves; several of reviews are one of them
			y += 204
			U.card(x, y, w, 52, false, C.low)
			local at = x
			for _, t in LEAVES do
				local on, wide = t[1] == part[1], t[2] * w
				if on and not U.img("leaf", at, y, wide, 52, C.on) then Draw.rect(at, y, wide, 52, C.on) end
				words(t[1], at + wide / 2, y + 17, 18, if on then C.amber else C.grey, if on then "bold" else "plain", "center", wide - 14)
				at += wide
			end
			y += 76
			local function para(text: string, color: any) y = U.para(text, x + 2, y, w - 4, color) + 18 end
			if part[1] == "Info" then
				para(meaning(e.state, r), C.white)
				if e.about ~= "" then para(e.about, C.grey) end
				local b = been(e)
				U.img(if b then "moon" else "flag", x + 2, y - 5, 30, 30, C.amber)
				words(if e.nights > 0 then string.format(tr("Du hast hier %s verbracht."), b :: string) elseif b then "Dein Camp stand hier schon." else "Hier warst du noch nicht.", x + 46, y, 20, C.white, "plain", nil, w - 50)
				y += 48
				local h = math.min(320, low - 20 - y) -- as much of the map as there is room for
				if h > 110 then
					local u, v = on_map(e.x, e.y)
					local sign = window(x, low - 20 - h, w, h, u, v, 3.2)
					if here then sign("dot_me", here.x, here.y, 46, C.blue) end
					sign("dot_at", e.x, e.y, 54, s[3], true)
					U.corners(x, low - 20 - h, w, h, C.night)
				end
			elseif part[1] == "Ranger" then
				if e.state == "ok" then para("Auf einem Campingplatz hast du deine Ruhe. Hier kontrolliert niemand.", C.white)
				elseif e.state == "city" then para("In der Stadt ist die Polizei zuständig, kein Ranger.", C.white)
				elseif not r or not r.name then para("Der Posten ist gerade nicht besetzt.", C.white)
				elseif r.met > 0 then
					Draw.shape("circle", x, y - 6, 64, 64, C.card)
					U.img("people", x + 14, y + 8, 36, 36, C.amber)
					words("Ranger " .. r.name, x + 82, y + 14, 26, C.white, "bold", nil, w - 84)
					y += 88
					para(r.words, C.white)
					para(tr(r.view) .. (if r.met == 1 then tr(" Ihr seid euch einmal begegnet.") else string.format(tr(" Ihr seid euch %d Mal begegnet."), r.met)), C.grey)
					if r.permit then para("Du hast eine Genehmigung.", C.grey) end
				else para("Den Ranger hier kennst du noch nicht.", C.white) end
				if e.state == "wild" then para(string.format(tr("Kennt er dich besser, verkauft er dir für $%d eine Genehmigung."), api.rangers.PERMIT), C.grey) end
			elseif part[1] == "Bewertungen" then
				if not e.reviews then
					para(if e.own then "Noch keine Bewertungen. Den Platz kennst nur du." else "Was andere schreiben, siehst du, wenn du hier gecampt hast.", C.grey)
				else
					local wide = words(comma(e.value), x + 2, y, 36, C.white, "bold")
					U.stars(e.value, x + 22 + wide, y - 1, 38)
					local leaves = math.ceil(#e.reviews / 2)
					for i = 1, leaves do Draw.shape("circle", x + w - (leaves - i + 1) * 26, y + 11, 14, 14, if i == part[2] then C.amber else C.dim) end
					y += 60
					for k = part[2] * 2 - 1, math.min(part[2] * 2, #e.reviews) do
						local one = e.reviews[k]
						local lines = U.lines(one[2], w - 44, 20)
						local h = 84 + #lines * 35
						U.card(x, y, w, h, false)
						U.stars(one[1], x + 22, y + 22, 25)
						words(one[3], x + w - 22, y + 25, 19, C.grey, "plain", "right", 330)
						for i, line in lines do words(line, x + 22, y + 34 + i * 35, 20, C.white, "plain") end
						y += h + 14
					end
				end
			elseif not e.animals then
				para(if e.own then "Hier hat noch keiner gezählt." else "Wer hier wohnt, siehst du, wenn du hier gecampt hast.", C.grey)
			else
				for _, a in e.animals do
					local p = SEEN[a[1]]
					local sheet = if p then Draw.picture(string.format("lib/camp_life_tiere_%d.jpg", p[1])) else nil
					U.card(x, y, w, 118, false)
					if sheet then Draw.image(sheet, x, y, 130, 118, nil, { (p[2] * 409 + 92) / 2048, (p[3] * 204 + 2) / 1024, (p[2] * 409 + 312) / 2048, (p[3] * 204 + 202) / 1024 })
					else
						Draw.rect(x, y, 130, 118, C.on)
						U.img("paw", x + 39, y + 33, 52, 52, C.amber)
					end
					U.corners(x, y, 130, 118, C.night, "left")
					local lines = U.lines(a[3], w - 170, 19)
					words(a[2], x + 150, y + (if #lines > 1 then 18 else 30), 23, C.white, "bold", nil, w - 170)
					for k, line in lines do words(line, x + 150, y + (if #lines > 1 then 22 else 34) + k * 31, 19, C.grey, "plain") end
					y += 128
				end
			end
			U.button("Ziel setzen", nil, x, low, w - 94, pg.at == 1)
			if not U.img("square", x + w - 80, low, 80, 72, if pg.at == 2 then C.amber else C.card) then Draw.rect(x + w - 80, low, 80, 72, if pg.at == 2 then C.amber else C.card) end
			U.img(if e.fav then "heart" else "heart_o", x + w - 60, low + 16, 40, 40, if pg.at == 2 then C.ink else C.red)
		end,
	}

	-- ---- today --------------------------------------------------------------------------------------------------------------------------------

	local function cards(): { any } -- { which, what accept does }
		local list: { any } = { { "sky", function() A.push("weather") end } }
		local o = api.garage.order()
		if o then table.insert(list, { "order", function() A.go("campers") end }) end
		if here then table.insert(list, { "here", function() if here.no then A.push("place", { key = "p" .. here.no, part = 1 }) end end }) end
		local tip = A.tip()
		if tip then table.insert(list, { "tip", function() A.push("place", { key = tip.key, part = 1 }) end, tip }) end
		local c = A.nearest()
		if not o or not c then table.insert(list, { "camper", function() if c then A.push("camper", { slot = c.slot }) else A.push("dealer") end end, c }) end
		table.insert(list, { "check", function() A.push("check") end })
		return list
	end
	local function clock(h: number): string
		local hour, minute = math.floor(h), math.floor(h % 1 * 60)
		if tr.german() then return string.format("%d:%02d", hour, minute) end
		return string.format("%d:%02d %s", (hour + 11) % 12 + 1, minute, if hour % 24 < 12 then "AM" else "PM")
	end
	A.clock = clock
	-- The sky with the weather of now, what comes next and what time it is; also at the top of the weather's own page.
	function U.sky(x: number, y: number, w: number, on: boolean, high: number?)
		local hour, h = (api.hour() or 0) + (api.try("CLOCK::GET_CLOCK_MINUTES", "->i32") or 0) / 60, high or 236
		local now, sun, scene = api.sky.now(), api.sky.sun(), api.sky.scene((api.hour() or 0) + (api.try("CLOCK::GET_CLOCK_MINUTES", "->i32") or 0) / 60)
		if on then U.card(x, y, w, h, true) end
		local picture = Draw.picture(SKY)
		if picture then
			local u, v = (SKY_COL[if now then now.sky else "clear"] or 0) * 640, SKY_ROW[scene] * 282 + 278 - math.min(277, h / w * 634)
			Draw.image(picture, x, y, w, h, nil, { (u + 1) / 2048, v / 1130, (u + 635) / 2048, (SKY_ROW[scene] * 282 + 278) / 1130 })
		else Draw.rect(x, y, w, h, C.on) end
		if now and now.sky == "fog" then U.img("fog", x, y, w, h, if scene == "night" then { 120, 134, 158, 0.75 } else { 236, 238, 240, 0.8 }) end
		if now and now.wet then U.img("rain", x, y, w, h) end
		U.img("shade_left", x, y, w * 0.72, h, { 8, 11, 12, 0.62 })
		U.img("shade_low", x, y + h - 110, w, 110, { 8, 11, 12, 0.72 })
		U.corners(x, y, w, h, if on then C.amber else C.night)
		words(clock(hour), x + w - 24, y + 26, 24, C.white, "bold", "right")
		if sun then
			local dark = api.sky.dark(hour)
			local wide = words(clock(if dark then sun.up else sun.down), x + w - 24, y + 70, 19, C.white, "plain", "right")
			U.img(if dark then "sunrise" else "sunset", x + w - 64 - wide, y + 63, 32, 32, C.amber)
		end
		if not now then words("Das Spiel verrät gerade nichts.", x + 26, y + h - 48, 20, C.white, "plain", nil, w - 52) return end
		local ty = y + 28
		if now.temp then words(now.temp .. "°", x + 24, ty, 58, C.white, "bold") ty += 80 end
		U.img(now.sign, x + 22, ty - 9, 42, 42)
		words(now.words, x + 76, ty, 23, C.white, "bold", nil, w - 260)
		local next_ = api.sky.outlook()
		if next_ then words(next_, x + 26, y + h - 42, 19, C.white, "plain", nil, w - 52) end
	end
	P.today = {
		title = function(_: any)
			local h = api.hour() or 12
			return "Immersive Camping", string.format(tr("%s Tag %d deiner Reise."), tr(if h < 5 then "Noch wach?" elseif h < 11 then "Guten Morgen!" elseif h < 18 then "Guten Tag!" elseif h < 23 then "Guten Abend!" else "Noch wach?"), api.st().diary.nights + 1), C.grey
		end,
		rows = function(_: any): { any }
			local list = {}
			for _, c in cards() do table.insert(list, c[2]) end
			return list
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local list_ = cards()
			local high, low, gap = if #list_ > 5 then 236 else 276, if #list_ > 5 then 88 else 96, if #list_ > 5 then 11 else 14 -- with a delivery on its way it gets a little tighter
			-- A line to press: a sign, or the photo of a camper, small words over big ones, and at the right how far it is.
			local function line(sign: string?, color: any, small: string, big: string, on: boolean, right: string?, model: string?): number
				local h = low
				U.card(x, y, w, h, on)
				local tx = x + 90
				if model then
					U.photo(model, x, y, 136, h)
					U.corners(x, y, 136, h, if on then C.amber else C.night, "left")
					tx = x + 156
				else
					Draw.shape("circle", x + 16, y + h / 2 - 29, 58, 58, C.low)
					U.img(sign :: string, x + 28, y + h / 2 - 17, 34, 34, color)
				end
				local far = if right then words(right, x + w - 50, y + h / 2 - 9, 19, C.grey, "plain", "right") + 16 else 0
				U.img("right", x + w - 42, y + h / 2 - 13, 26, 26, if on then C.amber else C.dim)
				local room = x + w - 56 - far - tx
				words(small, tx, y + h / 2 - 24, 18, if model then color else C.grey, "plain", nil, room)
				words(big, tx, y + h / 2 + 6, 23, C.white, "bold", nil, room)
				return y + h + gap
			end
			for i, c in list_ do
				local on = i == pg.at
				if c[1] == "sky" then U.sky(x, y, w, on, high) y += high + gap
				elseif c[1] == "order" then
					local o = api.garage.order()
					y = line(if o.k == "mend" then "wrench" else "truck", C.amber, if o.k == "mend" then "Der Mechaniker wartet, bis du weg bist" else "Der Fahrer sucht einen Platz", if o.slot then api.garage.name_of(o.slot) else api.garage.model(o.model).short, on)
				elseif c[1] == "here" then
					local e = if here.no then item("p" .. here.no) else nil
					y = line("pin", STATES[here.state][3], STATES[here.state][1], if e then e.name elseif here.state == "ok" then "Campingplatz" elseif here.state == "city" then "Stadtgebiet" else "Freie Natur", on)
				elseif c[1] == "tip" then
					local e, wide, h = c[3], 210, if #list_ > 5 then 142 else 160
					U.card(x, y, w, h, on)
					U.view(e, x, y, wide, h)
					U.corners(x, y, wide, h, if on then C.amber else C.night, "left")
					local tx, room = x + wide + 20, w - wide - 40
					words("Tipp für heute Nacht", tx, y + h / 2 - 50, 18, C.amber, "bold", nil, room)
					words(e.name, tx, y + h / 2 - 13, 23, C.white, "bold", nil, room)
					U.stars(e.value, tx, y + h / 2 + 28, 23)
					words(U.metres(e.d), x + w - 20, y + h / 2 + 31, 19, C.grey, "plain", "right")
					y += h + gap
				elseif c[1] == "camper" then
					local m = c[3]
					y = if m then line(nil, C.green, A.camper_state(m), m.name, on, U.metres(m.d), m.model) else line("rv", C.blue, "Noch kein Camper", "Zum Händler", on)
				else
					local list, m = A.check()
					local bad = 0
					for _, one in list do if one.good == false then bad += 1 end end
					if #list == 0 then y = line("check", C.dim, "Abfahrts-Check", if m then "Erst am Camper" else "Erst mit Camper", on)
					elseif bad == 0 then y = line("check", C.green, "Abfahrts-Check", "Startklar", on)
					else y = line("warn", C.amber, "Abfahrts-Check", if bad == 1 then "Eine Sache offen" else string.format(tr("%d Sachen offen"), bad), on) end
				end
			end
		end,
	}
	-- The game's wind is in metres a second.
	local function wind(v: number): string return if tr.metric() then string.format("%d km/h", math.floor(v * 3.6 + 0.5)) else string.format("%d mph", math.floor(v * 2.23694 + 0.5)) end
	P.weather = {
		title = function(_: any)
			return "Wetter", if api.sky.off_plan() then "Gerade ist es anders als geplant." else api.sky.night() or "Das Spiel verrät gerade nichts.", C.grey
		end,
		rows = function(_: any): { any } return {} end,
		draw = function(_: any, x: number, y: number, w: number)
			U.sky(x, y, w, false)
			y += 250
			-- three small facts: the wind, the lowest it gets in the night, and the sun's other time of the day
			local now, sun, tiles = api.sky.now(), api.sky.sun(), {}
			if now and now.wind then table.insert(tiles, { "wind", wind(now.wind), "Wind" }) end
			local cold: number? = nil
			for _, one in api.sky.hours() do if one.temp and api.sky.dark(one.hour) then cold = math.min(cold or 999, one.temp) end end
			if cold then table.insert(tiles, { "moon", cold .. "°", "nachts" }) end
			if sun then
				local dark = api.sky.dark((api.hour() or 0) + (api.try("CLOCK::GET_CLOCK_MINUTES", "->i32") or 0) / 60)
				table.insert(tiles, if dark then { "sunset", clock(sun.down), "Untergang" } else { "sunrise", clock(sun.up), "Aufgang" })
			end
			local wide = (w - (#tiles - 1) * 12) / math.max(1, #tiles)
			for i, t in tiles do
				local tx = x + (i - 1) * (wide + 12)
				U.card(tx, y, wide, 88, false)
				U.img(t[1], tx + 12, y + 26, 36, 36, C.amber)
				words(t[2], tx + 56, y + 21, 20, C.white, "bold", nil, wide - 62)
				words(tr(t[3]), tx + 56, y + 53, 18, C.grey, "plain", nil, wide - 62)
			end
			if #tiles > 0 then y += 106 end
			local spans = api.sky.spans()
			if #spans == 0 then return end
			U.label("Die nächsten 24 Stunden", x, y)
			y += 34
			local lines, n, pieces = {}, 0, 0 -- as many as there is room for, and no more letters than the page may have
			for i, one in spans do
				local t = { if one.ahead == 0 then tr("Jetzt") else api.sky.oclock(one.from), if one.temp then one.temp .. "°" else "" }
				pieces += #string.gsub(t[1] .. t[2] .. one.words, "[\x80-\xBF%s]", "") + 3
				if i > math.min(8, (1062 - y) // 58) or pieces > 140 then break end
				lines[i], n = t, i
			end
			U.card(x, y, w, n * 58 + 8, false)
			for i = 1, n do
				local one, ty = spans[i], y + 4 + (i - 1) * 58
				if i > 1 then Draw.rect(x + 20, ty, w - 40, 1.5, C.line) end
				words(lines[i][1], x + 22, ty + 20, 19, if one.ahead == 0 then C.amber else C.grey, "bold", nil, 92)
				U.img(one.sign, x + 122, ty + 6, 46, 46)
				local warm = if lines[i][2] == "" then 0 else words(lines[i][2], x + w - 22, ty + 19, 20, C.white, "bold", "right")
				words(one.words, x + 186, ty + 20, 20, C.white, "plain", nil, w - 224 - warm)
			end
		end,
	}
end
