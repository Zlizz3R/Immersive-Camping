-- Immersive Camping: how the camp's workshop looks: like the tuning shops of the game itself (measured on its own screens, 29 December 2026), so that
-- nobody has to learn a second one. Tabs at the top, a list under them; what is chosen in it opens a page of its own, with its price and its
-- name at the bottom left, and what it does to the camper on the right. All of it is drawn with the game's letters by the kit.
local tr = require("camp_life_text")
local WHITE, INK, GREY, DIM = { 250, 250, 252, 1 }, { 24, 24, 32, 1 }, { 158, 158, 168, 1 }, { 255, 255, 255, 0.42 }
local NIGHT, BOX, EDGE = { 30, 30, 43 }, { 58, 58, 72, 0.86 }, { 255, 255, 255, 0.26 }
local GOOD, BAD = { 98, 214, 140, 1 }, { 224, 52, 60, 1 }
local RIM = { 120, 120, 132, 1 } -- round the colours: black would not be seen otherwise
local LEFT = 34
local ROWS, PITCH, ROW_H, ROW_W, LIST_Y = 8, 62.6, 63, 500, 157

return function(W: any): any
	local M: any = {}
	local D, words = W.draw, W.words

	-- A box that leans, as the game's tabs do.
	local function leaning(x: number, y: number, w: number, h: number, c: any, n: number) -- n: in so many steps. The game draws 360 to 400 pieces a frame at most, and letters count
		for i = 0, n - 1 do D.rect(x + 2.4 - 4.8 * (i + 0.5) / n, y + h * i / n, w, h / n, c) end
	end
	-- A key, or the button of a pad. Gives back how wide it is.
	local function key(name: string, x: number, y: number, size: number): number
		if W.input.device() ~= "keyboard" then
			local icon = ({ Q = "btn_lb", E = "btn_rb", enter = "btn_a", back = "btn_b", sides = "btn_dpad", ups = "btn_dpad" } :: any)[name]
			local w, h = D.button_size(icon, size)
			D.icon(icon, x, y + (size - h) / 2, w, h)
			return w
		end
		D.round_rect(x, y, size, size, 5, WHITE)
		local m, t = size / 2, math.max(1.6, size * 0.075)
		if name == "enter" then
			D.rect(x + size * 0.70, y + size * 0.28, t, size * 0.32, INK)
			D.rect(x + size * 0.34, y + size * 0.58, size * 0.36 + t, t, INK)
			D.shape("chevron_left", x + size * 0.14, y + size * 0.42, size * 0.38, size * 0.38, INK)
		elseif name == "back" then
			D.round_rect(x + size * 0.32, y + size * 0.30, size * 0.50, size * 0.40, 2, INK)
			D.shape("arrow", x + size * 0.12, y + size * 0.30, size * 0.30, size * 0.40, INK, 180)
			words("x", x + size * 0.57, y + size * 0.41, size * 0.2, WHITE, "bold", "center", nil, true)
		elseif name == "sides" then
			D.shape("chevron_left", x + size * 0.06, y + size * 0.28, size * 0.44, size * 0.44, INK)
			D.shape("chevron_right", x + size * 0.50, y + size * 0.28, size * 0.44, size * 0.44, INK)
		elseif name == "ups" then
			D.shape("chevron_left", x + size * 0.28, y + size * 0.06, size * 0.44, size * 0.44, INK, 90)
			D.shape("chevron_left", x + size * 0.28, y + size * 0.50, size * 0.44, size * 0.44, INK, 270)
		else words(name, x + m, y + size * 0.27, size * 0.46, INK, "bold", "center", nil, true) end
		return size
	end
	local function upper(text: string): string return M.upper(text) end
	local function hints(list: { any })
		local x = D.width() - 41
		for i = #list, 1, -1 do
			x -= if W.input.device() == "keyboard" then 29 else D.button_size(({ enter = "btn_a", back = "btn_b" } :: any)[list[i][1]] or "btn_a", 29)
			key(list[i][1], x, D.height() - 57, 29)
			x -= 12 + words(upper(tr(list[i][2])), x - 12, D.height() - 52, 19, WHITE, "condensed", "right", nil, true) + 18
		end
	end
	-- What the camper is like now, and what the choice makes of it. stats: { { name, now, then } }, from 0 to 10
	local function stats(v: any)
		local w, h = 428, 72 + #v.stats * 61 + 14
		local x, y = D.width() - 33 - w, D.height() - 96 - h
		D.rect(x, y, w, h, { 36, 34, 40, 0.74 })
		D.rect(x, y, w, 72, { NIGHT[1], NIGHT[2], NIGHT[3], 0.92 })
		words(upper(v.maker), x + 13, y + 14, 18, GREY, "condensed", nil, 400, true)
		words(upper(v.car), x + 13, y + 42, 18, WHITE, "condensed", nil, 400, true)
		for i, s in v.stats do
			local sy = y + 72 + (i - 1) * 61 + 15
			local long = w - 26
			local a, b = math.clamp(s[2], 0, 10), math.clamp(s[3], 0, 10)
			words(upper(tr(s[1])), x + 13, sy, 18, WHITE, "condensed", nil, 250, true)
			words(string.format("%.1f", b), x + w - 16, sy, 18, WHITE, "condensed", "right", nil, true)
			if math.abs(a - b) >= 0.05 then words((if b > a then "+" else "-") .. string.format("%.1f", math.abs(b - a)), x + w - 74, sy, 18, if b > a then GOOD else BAD, "condensed", "right", nil, true) end
			D.rect(x + 13, sy + 25, long, 11, { 255, 255, 255, 0.3 })
			D.rect(x + 13, sy + 25, long * math.min(a, b) / 10, 11, WHITE)
			if a ~= b then D.rect(x + 13 + long * math.min(a, b) / 10, sy + 25, long * math.abs(a - b) / 10, 11, if b > a then GOOD else BAD) end
			D.rect(x + 11 + long * a / 10, sy + 21, 4, 19, WHITE)
		end
	end

	-- v: { t, tabs = { names }, tab, rows = { names }, i, top, deep, title, name, note = lines, n, count, swatches, price, owned, is, maker, car, stats, money }
	function M.draw(v: any)
		local fade = math.clamp(v.t / 0.25, 0, 1)
		D.set_alpha(fade)
		local high = D.height()
		for _, w in { 1360, 980, 640 } do D.shape("fade_right", 0, 0, w, high, { NIGHT[1], NIGHT[2], NIGHT[3], 0.82 }) end -- one over the other: no edge anywhere
		words(string.format("$%d", v.money), D.width() - 41, 34, 21, WHITE, "heavy", "right", nil, true)
		if not v.deep then
			words(upper(tr("Camper-Werkstatt")), LEFT, 35, 25, WHITE, "condensed", nil, 700, true)
			local x = LEFT + key("Q", LEFT, 79, 30) + 18
			for i, name in v.tabs do
				local text, on = upper(name), i == v.tab
				local w = D.measure((string.gsub(text, "\xC3[\x80-\xBF]", "A")), D.cap_size(18, "condensed"), "condensed") + 34
				leaning(x, 77, w, 35, if on then WHITE else BOX, if on then 9 else 4)
				if not on then D.rect(x + 2, 77, w, 1, EDGE) D.rect(x - 2, 111, w, 1, EDGE) end
				words(text, x + 17, 86, 18, if on then INK else WHITE, "condensed", nil, nil, true)
				x += w + 4
			end
			key("E", x + 16, 79, 30)
			local n = math.min(#v.rows, ROWS)
			for k = v.top, v.top + n - 1 do
				local y, on = LIST_Y + (k - v.top) * PITCH, k == v.i
				if on then
					D.rect(LEFT - 1, y, ROW_W * 0.42 + 1, ROW_H, WHITE)
					D.rect(LEFT - 1 + ROW_W * 0.42, y, ROW_W * 0.58, ROW_H, { 104, 103, 112, 1 })
					D.shape("fade_right", LEFT - 1 + ROW_W * 0.42, y, ROW_W * 0.58, ROW_H, WHITE)
				else
					D.rect(LEFT - 1, y + ROW_H - 1, ROW_W * 0.6, 1, { 255, 255, 255, 0.28 })
					D.shape("fade_right", LEFT - 1 + ROW_W * 0.6, y + ROW_H - 1, ROW_W * 0.4, 1, { 255, 255, 255, 0.28 })
				end
				words(v.rows[k], LEFT + 17, y + 22, 18, if on then INK elseif k == v.top + ROWS - 1 and #v.rows > k then DIM else WHITE, "plain", nil, ROW_W - 40, true)
			end
			if #v.rows > ROWS then
				words(string.format("%d", v.i), LEFT + 2, LIST_Y + ROWS * PITCH + 26, 17, WHITE, "plain", nil, nil, true)
				words(string.format("/  %d", #v.rows), LEFT + 34, LIST_Y + ROWS * PITCH + 26, 17, DIM, "plain", nil, nil, true)
				local long = ROWS * PITCH - 6
				D.rect(LEFT + ROW_W + 8, LIST_Y, 6, long, { 255, 255, 255, 0.12 })
				D.rect(LEFT + ROW_W + 8, LIST_Y + long * (v.top - 1) / #v.rows, 6, long * ROWS / #v.rows, { 255, 255, 255, 0.5 })
			end
			hints({ { "enter", "Auswählen" }, { "back", "Verlassen" } })
		else
			words(upper(v.tabs[v.tab]) .. " /", LEFT, 34, 20, GREY, "condensed", nil, 700, true)
			words(upper(v.title), LEFT, 66, 30, WHITE, "condensed", nil, 900, true)
			-- from the bottom up: whether it is yours, how many there are, what it is called, what it costs
			local y = high - 46
			if v.is then
				D.shape("circle", LEFT, y - 5, 26, 26, WHITE)
				D.shape("check", LEFT + 5, y, 16, 16, INK)
				words(tr("Angewendet"), LEFT + 40, y, 17, WHITE, "plain", nil, nil, true)
			else words(tr(if v.owned then "Im Besitz" else "Nicht im Besitz"), LEFT + 6, y, 17, WHITE, "plain", nil, nil, true) end
			y -= 32
			D.rect(LEFT - 1, y, 460, 1, { 255, 255, 255, 0.34 })
			D.shape("fade_right", LEFT + 459, y, 300, 1, { 255, 255, 255, 0.34 })
			if v.swatches then
				local c, size = v.swatches, 72
				y -= size + 26
				for k, s in c.list do
					local sx = LEFT + (k - 1) * (size + 8)
					if k == c.at then D.rect(sx - 4, y - 4, size + 8, size + 8, WHITE) else D.rect(sx - 1, y - 1, size + 2, size + 2, RIM) end
					D.rect(sx, y, size, size, { s[1], s[2], s[3], 1 })
					D.shape("fade_down", sx, y, size, size, { 255, 255, 255, 0.16 })
				end
				words(string.format("%d  /  %d", c.n, c.count), LEFT + 9 * (size + 8) - 8, y - 32, 15, WHITE, "plain", "right", nil, true)
				-- the families, each with its most colourful one
				y -= 48
				local fx = LEFT + key("ups", LEFT, y, 28) + 14
				for k, f in c.families do
					if k == c.family then D.rect(fx - 4, y - 4, 36, 36, WHITE) else D.rect(fx - 1, y - 1, 30, 30, RIM) end
					D.rect(fx, y, 28, 28, { f.rgb[1], f.rgb[2], f.rgb[3], 1 })
					fx += 40
				end
			else
				y -= 50
				local w = key("sides", LEFT, y, 30)
				words(string.format("%d", v.n), LEFT + w + 18, y + 6, 18, WHITE, "plain", nil, nil, true)
				words(string.format("/  %d", v.count), LEFT + w + 64, y + 6, 18, DIM, "plain", nil, nil, true)
			end
			if v.note then
				for k = #v.note, 1, -1 do
					y -= 36
					words(v.note[k], LEFT, y, 17, { 232, 232, 236, 1 }, "plain", nil, 740, true)
				end
				y -= 6
			end
			y -= 42
			words(upper(v.name), LEFT, y, 26, WHITE, "condensed", nil, 760, true)
			if v.price > 0 then words(string.format("$%d", v.price), LEFT, y - 44, 27, WHITE, "heavy", nil, nil, true) end
			if v.stats then stats(v) end
			hints(if v.is then { { "back", "Zurück" } } else { { "enter", if v.price > 0 then "Kaufen" else "Einbauen" }, { "back", "Zurück" } })
		end
		D.set_alpha(1)
	end
	return M
end
