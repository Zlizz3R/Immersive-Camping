-- Immersive Camping: pages of the phone app: your campers and what can be done with one, the dealer with every model there is, and the
-- contract before you buy. What happens then is camp_life_garage's business.
local HIGH, GAP = 152, 12 -- a camper's card

local tr = require("camp_life_text")
return function(U: any)
	local api, A, C, Draw, words, P = U.api, U.app, U.C, U.draw, U.words, U.app.pages -- Draw: in the units of a page, see camp_life_app
	local G = api.garage
	local mine: { any } = {}
	local function refresh()
		mine = G.mine()
		for _, c in mine do c.mend = G.mend_price(c.slot) end
	end
	function A.mine(): { any } return mine end
	local function one(slot: string): any
		for _, c in mine do if c.slot == slot then return c end end
		return nil
	end
	-- The one today is about: where you are, else the one used last.
	function A.nearest(): any
		local best = nil
		for _, c in mine do
			if c.lost then continue end
			if c.d < 60 and (not best or best.d >= 60 or c.d < best.d) or c.d >= 60 and (not best or best.d >= 60 and c.used > best.used) then best = c end
		end
		return best
	end
	local function state(c: any): (string, any)
		if c.job == "bring" then return "Kommt gleich", C.amber end
		if c.job == "swap" then return "Ersatz kommt", C.amber end
		if c.job == "mend" then return "Wird repariert", C.amber end
		if c.selling then return "Wird abgeholt", C.amber end
		if c.lost then return "Schrott", C.red end
		if c.camp then return "Camp steht", C.green end
		if c.reg then return "Registriert", C.green end
		return if c.own then "Gehört dir" else "Gefunden", if c.own then C.green else C.blue
	end
	function A.camper_state(c: any): string return (state(c)) end
	-- A card with the picture at the left; what is written beside it: { words, height of the letters, colour, face }
	local function card(model: string, x: number, y: number, w: number, on: boolean, lines: { any })
		U.card(x, y, w, HIGH, on)
		U.photo(model, x, y, 256, HIGH)
		U.corners(x, y, 256, HIGH, if on then C.amber else C.night, "left")
		local ty = y + 26
		for _, l in lines do
			words(l[1], x + 278, ty, l[2], l[3], l[4], nil, w - 298)
			ty += 42
		end
	end

	P.campers = {
		refresh = refresh,
		title = function(_: any)
			local own = 0
			for _, c in mine do if c.own then own += 1 end end
			return "Camper", if #mine == 0 then "Noch keiner da" else string.format(tr("%d gekauft, %d gefunden"), own, #mine - own), C.grey
		end,
		rows = function(_: any): { any }
			local list: { any } = { function() A.push("dealer") end }
			for _, c in mine do table.insert(list, function() A.push("camper", { slot = c.slot }) end) end
			return list
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local models = G.models()
			U.card(x, y, w, 104, pg.at == 1)
			Draw.shape("circle", x + 18, y + 19, 66, 66, C.low)
			U.img("key", x + 32, y + 33, 38, 38, C.amber)
			words("Händler", x + 104, y + 25, 24, C.white, "bold")
			words(string.format(tr("%d Modelle ab %s"), #models, G.money(models[1].total)), x + 104, y + 65, 19, C.grey, "plain", nil, w - 164)
			U.img("right", x + w - 46, y + 38, 28, 28, if pg.at == 1 then C.amber else C.dim)
			y += 116
			if #mine == 0 then
				U.para("Kauf dir einen, oder steig in einen, den du findest: Er bleibt dann hier in der Liste.", x + 4, y + 24, w - 8, C.grey)
				return
			end
			local shown = 4
			pg.top = U.top(pg.top, math.max(1, pg.at - 1), shown, #mine)
			for i = pg.top, math.min(#mine, pg.top + shown - 1) do
				local c = mine[i]
				local s, color = state(c)
				card(c.model, x, y + (i - pg.top) * (HIGH + GAP), w, i == pg.at - 1, { { c.name, 23, C.white, "bold" }, { s, 19, color, "bold" }, { U.metres(c.d), 19, C.grey, "plain" } })
			end
			U.bar(x + w + 9, y, shown * (HIGH + GAP) - GAP, pg.top, shown, #mine)
		end,
	}

	-- ---- one of yours -----------------------------------------------------------------------------------------------------------------------

	local function actions(pg: any, c: any): { any } -- { words, value, what it does, it can't be done now }
		local list: { any } = {}
		local function add(sign: string, text: string, value: string?, fn: () -> (), off: boolean?) table.insert(list, { text, value, fn, off, sign }) end
		if c.lost then
			add("truck", "Ersatz liefern lassen", G.money(G.replace_price), function() A.done(G.swap(c.slot)) end, c.job ~= nil)
		else
			local price, free = G.quote(c.slot)
			add("truck", "Liefern lassen", if c.reg then "Scooter Bros" elseif c.d < 45 then "steht hier" elseif c.job then "unterwegs" elseif free then string.format(tr("noch %d frei"), G.free_left()) else G.money(price), function() A.done(G.bring(c.slot)) end, c.reg or c.d < 45 or c.job ~= nil)
			add("flag", "Ziel setzen", nil, function()
				api.try("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", c.x, c.y, c.z, 0)
				A.say("Route ist gesetzt.")
			end)
			if c.mend > 0 and not c.reg then add("wrench", "Werkstatt rufen", G.money(c.mend), function() A.done(G.mend(c.slot)) end, c.job ~= nil) end
			if not c.own and not c.reg then add("check", if pg.sure == "fee" then "Wirklich? Noch einmal drücken" else "Zulassen und behalten", if pg.sure == "fee" then nil else G.money(G.model(c.model).fee), function()
				if pg.sure ~= "fee" then pg.sure = "fee" return end
				pg.sure = nil
				local ok, why = G.register(c.slot)
				A.done(ok, why)
				if ok then A.pop() end
			end) end
		end
		add("pen", "Umbenennen", nil, function() U.name(c) end)
		local words_ = if c.selling then "Doch behalten" elseif c.own and not c.lost and not c.reg then "Verkaufen" else "Aus der Liste nehmen"
		add(if c.own and not c.lost and not c.reg and not c.selling then "coin" else "cross", if pg.sure == "sell" and not c.selling then "Wirklich? Noch einmal drücken" else words_, if c.own and not c.lost and not c.reg and pg.sure ~= "sell" and not c.selling then G.money(G.sell_price(c.slot)) else nil, function()
			if pg.sure ~= "sell" and not c.selling then pg.sure = "sell" return end
			pg.sure = nil
			A.done(G.sell(c.slot))
		end)
		return list
	end
	-- Typed on letters like those of a phone, or on a real keyboard. The letters are the kit's own (UI.keyboard), only drawn here:
	-- on the handset there is no room for its window.
	local LABELS: { [string]: string } = { shift = "Groß", space = "Leertaste", delete = "Löschen", done = "Fertig" }
	function U.name(c: any)
		A.hush() -- its words would lie over the letters
		A.push("name", { slot = c.slot, kb = api.window.kit.keyboard({ value = if c.called then c.name else "", max = 12, on_done = function(text: string) G.rename(c.slot, text) refresh() end }) })
	end
	P.name = {
		title = function(pg: any)
			local c = one(pg.slot)
			return "Umbenennen", if c then G.model(c.model).name else "", C.grey
		end,
		rows = function(_: any): { any } return {} end,
		takes = function(pg: any, dt: number): boolean
			-- the plugin besitz.asi keeps the whole keyboard from the game while it hears this: the letters must not move anybody
			pcall(vise.events.emit, "camp_life:typing")
			return pg.kb:update(dt)
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local kb, c = pg.kb, one(pg.slot)
			if c then U.photo(c.model, x, y, w, 285, C.night) end
			y += 309
			U.card(x, y, w, 92, true)
			local wide = if kb.value == "" then 0 else words(kb.value, x + 26, y + 33, 27, C.white, "bold", nil, w - 160, true)
			if kb.t % 1 < 0.6 then Draw.rect(x + 32 + wide, y + 25, 4, 42, C.amber) end
			words(string.format("%d / %d", #kb.value, kb.max), x + w - 24, y + 37, 19, C.grey, "plain", "right")
			y = U.low() + 72 - #kb.rows * 74 + 14
			local big = kb.shift or kb.value == "" or string.sub(kb.value, -1) == " "
			for r, row in kb.rows do
				for i, key in row do
					local kx, kw = x + key.u0 * 57.5, key.u * 57.5 - 5.5
					local on = r == kb.row and i == kb.col
					local color = if on then C.amber elseif key.id == "shift" and kb.shift then C.on else C.card
					if not U.img(if key.u > 1 then "button" else "keycap", kx, y, kw, 60, color) then Draw.rect(kx, y, kw, 60, color) end
					if LABELS[key.id] then words(LABELS[key.id], kx + kw / 2, y + 22, 18, if on then C.ink else C.white, "bold", "center", kw - 10)
					else words(if big then string.upper(key.text) else key.text, kx + kw / 2, y + 19, 22, if on then C.ink else C.white, "bold", "center", nil, true) end
				end
				y += 74
			end
		end,
	}
	P.camper = {
		title = function(pg: any)
			local c = one(pg.slot)
			if not c then return "Camper", "Er ist nicht mehr da." end
			local m = G.model(c.model)
			return c.name, m.name, C.grey
		end,
		rows = function(pg: any): { any }
			local c = one(pg.slot)
			if not c then return {} end
			local list = {}
			for _, a in actions(pg, c) do table.insert(list, if a[4] then function() A.say(if c.reg and a[5] == "truck" then "Den bringt dir Scooter Bros." else "Das geht gerade nicht.", true) end else a[3]) end
			return list
		end,
		moved = function(pg: any) pg.sure = nil end,
		draw = function(pg: any, x: number, y: number, w: number)
			local c = one(pg.slot)
			if not c then return end
			U.photo(c.model, x, y, w, 312)
			U.img("shade_low", x, y + 192, w, 120, C.black)
			U.corners(x, y, w, 312, C.night)
			local s, color = state(c)
			Draw.shape("circle", x + 22, y + 272, 16, 16, color)
			words(s, x + 48, y + 269, 23, color, "bold")
			words(U.metres(c.d), x + w - 22, y + 271, 20, C.white, "plain", "right")
			y += 332
			for i, a in actions(pg, c) do U.button(a[1], a[2] or "", x, y + (i - 1) * 82, w, i == pg.at, a[4], a[5]) end
		end,
	}

	-- ---- the dealer ------------------------------------------------------------------------------------------------------------------------------

	P.dealer = {
		title = function(_: any) return "Händler", "Paradise RV Park. Lieferung inklusive.", C.grey end,
		rows = function(_: any): { any }
			local list = {}
			for _, m in G.models() do table.insert(list, function() A.push("model", { model = m.model }) end) end
			return list
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			for i, m in G.models() do
				local cy = y + (i - 1) * (HIGH + GAP)
				card(m.model, x, cy, w, i == pg.at, { { m.short, 23, C.white, "bold" }, { if m.own > 0 then "Hast du" elseif m.kept > 0 then "Gefunden" else m.kind, 19, if m.own > 0 then C.green elseif m.kept > 0 then C.blue else C.grey, "bold" }, { G.money(m.total), 22, C.amber, "bold" } })
			end
			y += #G.models() * (HIGH + GAP) + 14
			local vans, rvs = G.room(true), G.room(false)
			U.img("rv", x + 6, y + 10, 42, 42, C.dim)
			y = U.para(string.format(tr("In deine Garage passen noch %d Wohnmobile und %d Wohnwagen."), rvs, vans), x + 68, y, w - 72, C.grey)
			if G.credit() > 0 then U.para(tr("Guthaben beim Händler: ") .. G.money(G.credit()), x + 68, y + 8, w - 72, C.amber) end
		end,
	}
	P.model = {
		title = function(pg: any)
			local m = G.model(pg.model)
			return m.name, m.kind, C.grey
		end,
		rows = function(pg: any): { any }
			return { function()
				local why = G.why_not(pg.model)
				if why then A.say(why, true) else A.push("contract", { model = pg.model }) end
			end }
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local m, f = G.model(pg.model), G.facts(pg.model)
			U.photo(m.model, x, y, w, 285, C.night)
			y = U.para(m.ad, x + 4, y + 309, w - 8, C.white) + 16
			local list: { any } = {
				{ "bed", if f.bed then "Bett zum Hinlegen" else "Schlafplatz" }, { "hook", if m.van then "Braucht ein Zugauto" else "Fährt selbst" },
				{ "tent", (if tr.metric() then string.format("Camp %d x %d m", f.wide, f.deep) else string.format("Camp %d x %d ft", math.floor(f.wide * 3.28084 + 0.5), math.floor(f.deep * 3.28084 + 0.5))) }, { "star", string.format(tr("%d Teile im Camp"), f.things) },
			}
			if f.length then table.insert(list, { "ruler", if tr.german() then (string.gsub(string.format("%.1f m lang", f.length), "%.", ",", 1)) elseif tr.metric() then string.format(tr("%.1f m lang"), f.length) else string.format("%d ft long", math.floor(f.length * 3.28084 + 0.5)) }) end
			if f.seats and not m.van then table.insert(list, { "seat", string.format(tr(if f.seats == 1 then "%d Sitz" else "%d Sitze"), f.seats) }) end
			for i, l in list do
				local cx, cy = x + (i - 1) % 2 * 291, y + (i - 1) // 2 * 87
				U.card(cx, cy, 279, 76, false)
				U.img(l[1], cx + 18, cy + 20, 36, 36, C.amber)
				local lines = U.lines(l[2], 202, 18)
				for k, line in lines do words(line, cx + 70, cy + 29 + (k - 1) * 28 - (#lines - 1) * 14, 18, C.white, "plain") end
			end
			U.button("Kaufen", G.money(m.total), x, U.low(), w, true, G.why_not(pg.model) ~= nil)
		end,
	}
	P.contract = {
		title = function(_: any) return "Kaufvertrag", "Gekauft wie gesehen.", C.grey end,
		rows = function(pg: any): { any }
			return { function()
				local ok, why = G.buy(pg.model)
				if ok then A.go("campers") end
				A.done(ok, why)
			end, function() A.pop() end }
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local m = G.model(pg.model)
			local how = G.split(m.total)
			local lines: { any } = {}
			if how.credit > 0 then table.insert(lines, { "Vom Guthaben beim Händler", how.credit }) end
			if how.cash > 0 then
				if how.bank > 0 then table.insert(lines, { "Vom Konto", how.bank }) end
				table.insert(lines, { "In bar", how.cash })
			else table.insert(lines, { "Danach auf dem Konto", how.left }) end
			local h, high = 336 + #lines * 36, 176
			U.card(x, y, w, h + high, false)
			U.photo(m.model, x, y, w, high + 20) -- the head of the paper, with the name on it
			U.img("shade_low", x, y + high - 90, w, 110, C.card)
			U.corners(x, y, w, high, C.night)
			y += high
			words(m.name, x + 24, y + 32, 24, C.white, "bold", nil, w - 48)
			for i, l in { { "Kaufpreis", G.money(m.price) }, { "Zulassung", G.money(m.fee) }, { "Lieferung", "inklusive" } } do
				words(l[1], x + 24, y + 40 + i * 52, 21, C.grey, "plain")
				words(l[2], x + w - 24, y + 40 + i * 52, 21, C.white, "plain", "right")
			end
			Draw.rect(x + 24, y + 244, w - 48, 2, C.line)
			words("Zusammen", x + 24, y + 276, 24, C.white, "bold")
			words(G.money(m.total), x + w - 24, y + 273, 27, C.amber, "bold", "right")
			for i, l in lines do
				words(l[1], x + 24, y + 292 + i * 36, 19, C.grey, "plain", nil, 370)
				words(G.money(l[2]), x + w - 24, y + 292 + i * 36, 19, C.grey, "plain", "right")
			end
			U.para("Bezahlt wird erst, wenn er in deiner Nähe steht. Dann gehört er dir und bleibt, wo du ihn abstellst.", x + 4, y + h + 24, w - 8, C.grey, 19)
			U.button("Jetzt kaufen", nil, x, U.low() - 84, w, pg.at == 1)
			U.button("Doch nicht", nil, x, U.low(), w, pg.at == 2)
		end,
	}
end
