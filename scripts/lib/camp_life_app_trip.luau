-- Immersive Camping: pages of the phone app: the trip so far, the badges, and the check before you drive off.
local MEDALS = { { 224, 150, 92, 1 }, { 208, 216, 222, 1 }, { 255, 206, 84, 1 } } -- bronze, silver, gold

local tr = require("camp_life_text")
return function(U: any)
	local api, A, C, Draw, words, P = U.api, U.app, U.C, U.draw, U.words, U.app.pages -- Draw: in the units of a page, see camp_life_app
	-- Looked up once a second and not for every picture: the game is asked a good deal for it.
	local badges: { any }, check: { any }, checked: any, lines_: { any } = {}, {}, nil, {}
	local function refresh()
		badges, lines_ = api.check.badges(), (api.diary.short or api.diary.lines)()
		check, checked = api.check.departure()
	end
	function A.check(): ({ any }, any) return check, checked end
	local function medal(b: any): any return MEDALS[if b.need >= 20 then 3 elseif b.need >= 4 then 2 else 1] end

	-- An animal: the middle of its photo, as wide as it is high; back: what it lies on, then it is round.
	function U.face(p: any, x: number, y: number, size: number, back: any)
		local sheet = if p.photo then Draw.picture(p.photo[1]) else nil
		if sheet then
			local u = (p.photo[4] - p.photo[2]) / 4
			Draw.image(sheet, x, y, size, size, nil, { p.photo[2] + u, p.photo[3], p.photo[4] - u, p.photo[5] })
			if back then U.corners(x, y, size, size, back, nil, size / 2) end
		else
			Draw.shape("circle", x, y, size, size, C.low)
			U.img("paw", x + size * 0.24, y + size * 0.24, size * 0.52, size * 0.52, C.amber)
		end
	end

	P.trip = {
		refresh = refresh,
		title = function(_: any) return "Reise", string.format(tr("Tag %d unterwegs in Leonida"), api.st().diary.nights + 1), C.grey end,
		rows = function(_: any): { any }
			local list: { any } = { function() A.push("badges") end, function() if #api.pet_list() > 0 then A.push("pets") end end }
			for _ in lines_ do table.insert(list, function() end) end
			return list
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local d = api.st().diary
			for i, s in { { "moon", d.nights, "Nächte" }, { "road", math.floor(if tr.metric() then d.km else d.km / 1.609344), if tr.metric() then "Kilometer" else "Miles" }, { "pin", api.count() .. "/" .. #api.places, "Plätze" }, { "people", d.visits, "Besuche" } } do
				local cx, cy = x + (i - 1) % 2 * 291, y + (i - 1) // 2 * 114
				U.card(cx, cy, 279, 102, false)
				Draw.shape("circle", cx + 18, cy + 20, 62, 62, C.low)
				U.img(s[1], cx + 31, cy + 33, 36, 36, C.amber)
				words(tostring(s[2]), cx + 98, cy + 23, 29, C.white, "bold", nil, 168)
				words(s[3] :: string, cx + 98, cy + 66, 18, C.grey, "plain", nil, 168)
			end
			y += 228
			local list, got = badges, {}
			for _, b in list do if b.have >= b.need then table.insert(got, b) end end
			U.card(x, y, w, 104, pg.at == 1)
			words("Abzeichen", x + 22, y + 25, 23, C.white, "bold")
			words(string.format(tr("%d von %d"), #got, #list), x + 22, y + 65, 19, C.grey, "plain")
			for i = math.max(1, #got - 4), #got do U.img("medal", x + w - 54 - (#got - i + 1) * 56, y + 25, 54, 54, medal(got[i])) end
			U.img("right", x + w - 42, y + 39, 26, 26, if pg.at == 1 then C.amber else C.dim)
			y += 116
			local pets, names = api.pet_list(), {}
			for _, p in pets do table.insert(names, p.name) end
			U.card(x, y, w, 104, pg.at == 2)
			words("Meine Tiere", x + 22, y + 25, 23, C.white, "bold")
			local faces = math.min(4, #pets) -- the newest four look at you
			for i = 1, faces do U.face(pets[i], x + w - 54 - (faces - i + 1) * 74, y + 19, 66, if pg.at == 2 then C.on else C.card) end
			words(if #pets == 0 then "Noch keine. Schau am Futternapf." elseif #pets > 1 then string.format(tr("%d Tiere"), #pets) else names[1], x + 22, y + 65, 19, C.grey, "plain", nil, w - 84 - faces * 74, #pets == 1)
			if #pets > 0 then U.img("right", x + w - 42, y + 39, 26, 26, if pg.at == 2 then C.amber else C.dim) end
			y += 122
			local lines, shown = lines_, 3
			U.label("Zuletzt", x, y + 6)
			y += 44
			if #lines == 0 then U.para("Noch steht hier nichts. Die Reise fängt gerade erst an.", x + 2, y, w - 4, C.grey) return end
			pg.top = U.top(pg.top, math.max(1, pg.at - 2), shown, #lines)
			local last = math.min(#lines, pg.top + shown - 1)
			for i = pg.top, last do
				local l = lines[i]
				Draw.shape("circle", x + 4, y + 2, 17, 17, if i == pg.at - 2 then C.amber else C.dim)
				if i < last then Draw.rect(x + 11, y + 24, 3, 82, C.line) end
				words(string.format(tr("Tag %d"), l[1]), x + 40, y + 2, 18, C.grey, "bold")
				local parts = U.lines(l[2], w - 44, 19)
				for k = 1, math.min(2, #parts) do words(parts[k], x + 40, y + 2 + k * 32, 19, C.white, "plain", nil, w - 42) end
				y += 110
			end
			U.bar(x + w + 9, y - last * 110 + (pg.top - 1) * 110, shown * 110 - 20, pg.top, shown, #lines)
		end,
	}

	-- ---- badges: worked in two directions, so it has no rows --------------------------------------------------------------------------------

	local WIDE = 4
	P.badges = {
		title = function(_: any)
			local list, n = badges, 0
			for _, b in list do if b.have >= b.need then n += 1 end end
			return "Abzeichen", string.format(tr("%d von %d"), n, #list), C.grey
		end,
		rows = function(_: any): { any } return {} end,
		side = function(pg: any, by: number): boolean pg.no = ((pg.no or 1) - 1 + by) % #badges + 1 return true end,
		step = function(pg: any, by: number): boolean
			local no = (pg.no or 1) + by * WIDE
			if no >= 1 and no <= #badges then pg.no = no end
			return true
		end,
		draw = function(pg: any, x: number, y: number, w: number)
			local list = badges
			for i, b in list do
				local cx, cy = x + (i - 1) % WIDE * 146, y + (i - 1) // WIDE * 146
				if i == (pg.no or 1) then U.card(cx, cy, 132, 136, true) end
				U.img("medal", cx + 18, cy + 20, 96, 96, if b.have >= b.need then medal(b) elseif i == (pg.no or 1) then { 98, 114, 109, 1 } else { 48, 59, 57, 1 })
			end
			local b = list[pg.no or 1]
			y += math.ceil(#list / WIDE) * 146 + 14
			local lines = U.lines(b.words, w - 122, 19)
			local h = 148 + #lines * 34
			U.card(x, y, w, h, false)
			Draw.shape("circle", x + 20, y + 24, 66, 66, C.low)
			U.img(b.sign, x + 34, y + 38, 38, 38, if b.have >= b.need then medal(b) else C.grey)
			words(b.name, x + 104, y + 28, 24, C.white, "bold", nil, w - 122)
			for i, line in lines do words(line, x + 104, y + 34 + i * 34, 19, C.grey, "plain") end
			local share = math.clamp(b.have / b.need, 0, 1)
			if not U.img("track", x + 24, y + h - 72, w - 48, 12, C.low) then Draw.rect(x + 24, y + h - 72, w - 48, 12, C.low) end
			if share > 0 then U.img("track", x + 24, y + h - 72, math.max(12, (w - 48) * share), 12, if share >= 1 then C.green else C.amber) end
			words(if share >= 1 then "Geschafft" else string.format(tr("%d von %d"), b.have, b.need), x + 24, y + h - 42, 19, if share >= 1 then C.green else C.grey, "bold")
		end,
	}

	-- ---- the animals: who they are, and how each of them gets on with the one who is looking -----------------------------------------------

	local ROW = 206
	P.pets = {
		title = function(_: any) return "Meine Tiere", "So stehen sie zu dir", C.grey end,
		rows = function(_: any): { any } return {} end,
		draw = function(_: any, x: number, y: number, w: number)
			for _, p in api.pet_list() do
				U.card(x, y, w, ROW - 14, false)
				local tx = x + 24
				if p.photo and Draw.picture(p.photo[1]) then
					U.face(p, x, y, ROW - 14)
					U.corners(x, y, ROW - 14, ROW - 14, C.night, "left")
					tx = x + ROW + 6
				end
				local room = x + w - 20 - tx
				words(p.name, tx, y + 22, 24, C.white, "bold", nil, room, true)
				words(p.kind, tx, y + 58, 18, C.grey, "plain", nil, room, true)
				for i = 1, 6 do -- from "runs from you" to "doesn't leave your side"
					U.img("heart", tx + (i - 1) * 34, y + 88, 28, 28, if p.away or i > p.tier then C.dim else C.red)
				end
				for k, line in U.lines(tr(p.word), room, 18) do if k <= 2 then words(line, tx, y + 98 + k * 28, 18, C.white, "plain", nil, room, true) end end
				y += ROW
			end
		end,
	}

	P.check = {
		title = function(_: any)
			local list, c = check, checked
			local bad = 0
			for _, one in list do if one.good == false then bad += 1 end end
			return "Abfahrts-Check", if #list == 0 then (if c then string.format(tr("%s ist zu weit weg"), c.name) else "Du hast noch keinen Camper") elseif bad == 0 then string.format(tr("%s: alles startklar"), c.name) else c.name .. (if bad == 1 then tr(": eine Sache offen") else string.format(tr(": %d Sachen offen"), bad)), if #list == 0 then C.grey elseif bad == 0 then C.green else C.amber
		end,
		rows = function(_: any): { any } return {} end,
		draw = function(_: any, x: number, y: number, w: number)
			local list, c = check, checked
			if #list == 0 then
				U.para(if c then "Geh zu deinem Camper. Dann siehst du hier, ob Camp, Türen, Reifen und Tank bereit für die Straße sind." else "Den ersten bekommst du beim Händler.", x + 2, y + 10, w - 4, C.grey)
				return
			end
			for _, one in list do
				U.card(x, y, w, 90, false)
				Draw.shape("circle", x + 16, y + 16, 58, 58, C.low)
				U.img(one.sign, x + 28, y + 28, 34, 34, if one.good then C.grey else C.amber)
				words(one.words, x + 94, y + 35, 21, C.white, "plain", nil, w - 172)
				U.img(if one.good then "check" else "warn", x + w - 66, y + 23, 44, 44, if one.good then C.green else C.amber)
				y += 102
			end
			U.para("Das Camp packt sich beim Losfahren selbst ein.", x + 2, y + 14, w - 4, C.grey, 19)
		end,
	}
end
