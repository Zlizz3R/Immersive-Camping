-- Immersive Camping: the pictures of the menus, and writing in letters of our own.
-- The game draws only 360 to 400 pieces in a frame, for all mods together, and in the kit every letter is one. So the words of a
-- page are put together here, point by point, and handed over as pictures: however much is written, a page takes six pieces at most.
-- A script has 16 megabytes for everything and may do only so much in one tick. So a page is made in tiles, one after the other in the same
-- piece of memory, and a little in every tick; while the page is being turned nobody sees that.
-- The big pictures are loaded when they are to be seen and given back when the menu is shut.
-- New points never go into a picture that is there already: the game may be drawing it, and then it goes down within seconds (tried on
-- 29 December 2026, _Werkzeug/geisterspiel/start/zz_bilder.luau). So every new one has a name of its own, and what is no longer drawn
-- is given back half a second later. That way more than a thousand in a row did no harm.
local TILE_W, TILE_H = 1024, 512 -- points; a unit has 4/3 of them
local P = 4 / 3
local WORK = 26000 -- about so many steps in a tick; the game stops a script at 120.000
local KEEP = 5 -- so many big pictures at most
local REST_S = 0.5 -- so long nothing of a picture may have been drawn before it is given back
local FONTS: { [string]: any } = {}
for _, name in { "camp_life_letters", "camp_life_letters_2" } do for k, v in (require :: any)(name) do FONTS[k] = v end end
for _, name in { "hand", "title" } do if FONTS[name] then FONTS[name].hand = true end end
local OTHER = { ["\u{2019}"] = "'", ["\u{201C}"] = '"', ["\u{201D}"] = '"', ["\u{201E}"] = '"', ["\u{A0}"] = " ", ["\u{2014}"] = "\u{2013}" }

return function(api: any, Draw: any): any
	local M: any = { P = P }
	local g = vise.gameui :: any

	-- ---- letters ----------------------------------------------------------------------------------------------------------------

	local read: { [string]: { [string]: any } } = {} -- font -> letter -> { advance, left, top, width, rows, points }
	local function letter(font: string, c: string): any
		local f = read[font]
		if not f then f = {} read[font] = f end
		local l = f[c]
		if l == nil then
			local all = FONTS[font].letters
			local text = all[c] or OTHER[c] and all[OTHER[c]] or nil
			if text then
				local bar = string.find(text, "|", 1, true) :: number
				local n = string.split(string.sub(text, 1, bar - 1), ",")
				-- a letter of the handwriting that reaches further than it says would swallow the full stop after it
				local wide, left, w = tonumber(n[1]) :: number, tonumber(n[2]) :: number, tonumber(n[4]) :: number
				if FONTS[font].hand then wide = math.max(wide, left + w + 1) end
				l = { wide, tonumber(n[2]), tonumber(n[3]), tonumber(n[4]), tonumber(n[5]), string.sub(text, bar + 1) }
			else l = false end
			f[c] = l
		end
		return l or nil
	end
	local function chars(text: string): { string }
		local out = {}
		for c in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do table.insert(out, c) end
		return out
	end
	local widths: { [string]: number }, kept = {}, 0
	-- How wide words are, in units.
	function M.measure(text: string, font: string): number
		local key = font .. text
		local w = widths[key]
		if w then return w end
		if kept > 1500 then widths, kept = {}, 0 end
		w = 0
		for _, c in chars(text) do
			local l = letter(font, c)
			w += if l then l[1] else FONTS[font].space
		end
		w /= P
		widths[key] = w
		kept += 1
		return w
	end
	function M.wrap(text: string, font: string, width: number): { string }
		local out = {}
		for part in string.gmatch(text .. "\n", "(.-)\n") do
			local line, wide = "", 0
			local space = FONTS[font].space / P
			for word in string.gmatch(part, "%S+") do
				local w = M.measure(word, font)
				if line ~= "" and wide + space + w > width then
					table.insert(out, line)
					line, wide = "", 0
				end
				if line == "" then line, wide = word, w else line, wide = line .. " " .. word, wide + space + w end
			end
			table.insert(out, line)
		end
		return out
	end
	-- How high the capitals of a font are, in units.
	function M.cap(font: string): number return (FONTS[font].low - FONTS[font].cap) / P end

	-- The points of a letter in its colour, ready to be laid down row by row.
	local tinted: { [string]: buffer }, held = {}, 0
	local function stamp(font: string, c: string, l: any, color: number): (buffer, number)
		local key = font .. color .. c
		local b = tinted[key]
		if b then return b, 0 end
		if held > 1200000 then tinted, held = {}, 0 end
		local text: string = l[6]
		b = buffer.create(math.max(4, l[4] * l[5] * 4))
		held += l[4] * l[5] * 4
		local at = 0
		for i = 1, #text do
			local v = string.byte(text, i)
			if v >= 97 then at += v - 96
			else
				buffer.writeu32(b, at * 4, color + bit32.lshift((v - 65) * 17, 24))
				at += 1
			end
		end
		tinted[key] = b
		return b, #text * 2
	end

	-- ---- a page of words --------------------------------------------------------------------------------------------------------------

	local memory: buffer? = nil -- one tile, used again and again
	local leaving: { { key: string, t: number, name: string?, p: any } } = {} -- pictures to be given back, and how long they have not been drawn
	local alive: { [any]: boolean } = {} -- the pages whose pictures are there
	local now, made = 0, 0
	local jobs: { any } = {}
	local Page = {}
	Page.__index = Page
	local count = 0
	-- name: pages of the same name take each other's place. w, h: in units.
	function M.page(name: string, w: number, h: number): any
		return setmetatable({ name = name, w = w, h = h, ops = {}, tiles = {}, ready = false }, Page)
	end
	local function colour(c: { number }): number return c[1] + c[2] * 256 + c[3] * 65536 end
	-- y is where the capitals begin. how: align = "right" or "center", max = so wide at most, then it ends in dots. Gives back how wide it is.
	function Page.write(self: any, text: string, x: number, y: number, font: string, color: { number }, how: any?): number
		local max = if how then how.max else nil
		if max and M.measure(text, font) > max then
			local c = chars(text)
			while #c > 1 and M.measure(table.concat(c) .. "\u{2026}", font) > max do table.remove(c) end
			while c[#c] == " " do table.remove(c) end
			text = table.concat(c) .. "\u{2026}"
		end
		local w = M.measure(text, font)
		local align = if how then how.align else nil
		local left = if align == "right" then x - w elseif align == "center" then x - w / 2 else x
		table.insert(self.ops, { text = text, x = math.round(left * P), y = math.round(y * P) - FONTS[font].cap, w = w * P, font = font, color = colour(color) })
		return w
	end
	-- Several lines; gives back where the next one would begin. lines: so many at most.
	function Page.block(self: any, text: string, x: number, y: number, width: number, font: string, color: { number }, step: number, lines: number?, align: string?, gap: number?): number
		local all = M.wrap(text, font, width)
		for i, line in all do
			if lines and i > lines then break end
			if line ~= "" then self:write(line, if align == "center" then x + width / 2 else x, y, font, color, if align then { align = align } else nil) end
			y += if line == "" then gap or step * 0.55 else step
		end
		return y
	end
	local function tiles_of(self: any)
		local W, H = math.ceil(self.w * P), math.ceil(self.h * P)
		local list = {}
		for ty = 0, H - 1, TILE_H do for tx = 0, W - 1, TILE_W do
			local mine = {}
			for _, o in self.ops do
				local size = FONTS[o.font].size * 1.5
				if o.x + o.w + 12 > tx and o.x - 12 < tx + TILE_W and o.y + size > ty and o.y - 12 < ty + TILE_H then table.insert(mine, o) end
			end
			if #mine > 0 then table.insert(list, { x = tx, y = ty, w = math.min(TILE_W, W - tx), h = math.min(TILE_H, H - ty), ops = mine }) end
		end end
		return list
	end
	-- Everything is written: make it.
	function Page.done(self: any): any
		self.todo, self.ready = tiles_of(self), false
		for i = #jobs, 1, -1 do if jobs[i].name == self.name then jobs[i]:drop() end end -- it was never seen
		table.insert(jobs, self)
		return self
	end
	-- One letter into the tile; what is outside of it is left out.
	local function lay(b: buffer, t: any, l: any, points: buffer, x: number, y: number, over: boolean): number
		local w, h = l[4], l[5]
		local x1, x2 = math.max(0, t.x - x), math.min(w, t.x + t.w - x)
		local y1, y2 = math.max(0, t.y - y), math.min(h, t.y + t.h - y)
		if x1 >= x2 or y1 >= y2 then return 1 end
		if not over then
			local n = (x2 - x1) * 4
			for r = y1, y2 - 1 do buffer.copy(b, ((y + r - t.y) * TILE_W + x + x1 - t.x) * 4, points, (r * w + x1) * 4, n) end
			return y2 - y1
		end
		for r = y1, y2 - 1 do -- it reaches into the letter before it: only where it has more ink
			for q = x1, x2 - 1 do
				local v = buffer.readu32(points, (r * w + q) * 4)
				local at = ((y + r - t.y) * TILE_W + x + q - t.x) * 4
				if v > buffer.readu32(b, at) then buffer.writeu32(b, at, v) end
			end
		end
		return (y2 - y1) * (x2 - x1) * 2
	end
	-- A little of what there is to do. True: something is still to be made.
	function M.work(budget: number?): boolean
		local left = budget or WORK
		while jobs[1] and left > 0 do
			local job = jobs[1]
			local t = job.todo[1]
			if not t then
				table.remove(jobs, 1)
				job.ready = true
				continue
			end
			memory = memory or buffer.create(TILE_W * TILE_H * 4)
			local b = memory :: buffer
			if not t.i then
				buffer.fill(b, 0, 0)
				t.i, t.c = 1, 1
			end
			local o = t.ops[t.i]
			if o then
				o.chars = o.chars or chars(o.text)
				if t.c == 1 then t.at, t.edge = o.x, -1e9 end
				while o.chars[t.c] and left > 0 do
					local l = letter(o.font, o.chars[t.c])
					if l then
						local x, y = math.round(t.at) + l[2], o.y + l[3]
						if x + l[4] > t.x and x < t.x + t.w then
							local points, cost = stamp(o.font, o.chars[t.c], l, o.color)
							left -= cost + 12 + lay(b, t, l, points, x, y, x < t.edge)
							t.edge = x + l[4]
						else left -= 3 end
						t.at += l[1]
					else t.at += FONTS[o.font].space end
					t.c += 1
				end
				if not o.chars[t.c] then t.i += 1 t.c = 1 end
				continue
			end
			-- the tile is full of what belongs there
			if t.again and t.again > now then break end -- there was no room for it a moment ago
			made += 1
			local name = "camp_life_ink_" .. made
			alive[job] = true
			job.at = now
			local ok, key, why = pcall(g.picture_rgba, name, TILE_W, TILE_H, b)
			if ok and type(key) == "string" then table.insert(job.tiles, { p = { key = key, name = name }, x = t.x / P, y = t.y / P, w = t.w / P, h = t.h / P, uv = { 0, 0, t.w / TILE_W, t.h / TILE_H } })
			else
				t.tries = (t.tries or 0) + 1
				if t.tries < 12 then t.again = now + 0.2 break end -- others are being given back
				api.log("no picture of words: " .. tostring(if ok then why else key))
				job.short = now
			end
			table.remove(job.todo, 1)
			left -= 3000
		end
		return #jobs > 0
	end
	function M.busy(): boolean return #jobs > 0 end
	function M.short(page: any): boolean return page.short ~= nil and now - page.short > 2 end -- a part of it could not be made, a while ago
	-- x, y: where the page is on the screen; scale: smaller while it moves.
	function Page.draw(self: any, x: number, y: number, alpha: number?)
		if not self.ready then return end
		self.at = now
		for _, t in self.tiles do Draw.image(t.p, x + t.x, y + t.y, t.w, t.h, if alpha and alpha < 1 then { 255, 255, 255, alpha } else nil, t.uv) end
	end
	-- No longer needed. Its pictures go a little later.
	function Page.drop(self: any)
		for _, t in self.tiles do table.insert(leaving, { key = t.p.key, t = 0 }) end
		self.tiles, self.ready, self.gone = {}, false, true
		alive[self] = nil
		for i = #jobs, 1, -1 do if jobs[i] == self then table.remove(jobs, i) end end
	end

	-- ---- the big pictures -------------------------------------------------------------------------------------------------------------

	local loaded: { [string]: any } = {} -- path -> { p, at } ; p = false: it can't be had
	local loads = 0
	-- The picture in lib of that name; nil while it is not there. The first time it takes a fiftieth of a second.
	function M.picture(name: string): any
		local one = loaded[name]
		if one and not (one.again and now >= one.again) then
			one.at = now
			return one.p or nil
		end
		for i, l in leaving do -- on its way out, and wanted again: it stays
			if l.name == name then
				table.remove(leaving, i)
				loaded[name] = { p = l.p, at = now }
				return l.p
			end
		end
		if type(g.picture_load) ~= "function" or type(g.picture_rgba) ~= "function" then return nil end
		if loads > 0 then return nil end -- one in a tick
		loads += 1
		local n = 0
		for _ in loaded do n += 1 end
		if n >= KEEP then M.free(now - REST_S, 1) end
		local tag = "camp_life_" .. string.gsub(name, "[^%w]", "_")
		local ok, key, why = pcall(g.picture_load, "lib/" .. name, tag)
		if ok and type(key) == "string" then loaded[name] = { p = { key = key, name = tag }, at = now }
		else
			-- Leafing fast, the pictures of a moment ago still take up the room: they go, and it is tried again, a few times.
			local n2 = (if one then one.n else 0) + 1
			local full = ok and why == "out_of_memory" -- it is tried on and on: a menu without its buttons is no menu
			loaded[name] = { p = false, at = now, n = n2, again = if full then now + (if n2 > 8 then 2 else REST_S + 0.1) else nil }
			if full then M.free(now - 0.1) end
			if full and n2 > 1 then return nil end -- said once
			api.log("picture " .. name .. " not loaded: " .. tostring(if ok then why else key))
		end
		return loaded[name].p or nil
	end
	-- Gives back what was not drawn since then; the oldest first, so many at most.
	function M.free(since: number, most: number?)
		local list = {}
		for name, one in loaded do if one.at < since then table.insert(list, { name, one }) end end
		table.sort(list, function(a, b) return a[2].at < b[2].at end)
		for i, e in list do
			if most and i > most then break end
			loaded[e[1]] = nil
			if e[2].p then table.insert(leaving, { key = e[2].p.key, t = 0, name = e[1], p = e[2].p }) end
		end
	end
	function M.tick(dt: number, open: boolean)
		now += dt
		loads = 0
		if not open and next(loaded) then M.free(now - 1) end
		for page in table.clone(alive) do if page.ready and page.at < now - REST_S then page:drop() end end
		for i = #leaving, 1, -1 do -- a picture the game still holds is asked for again
			local l = leaving[i]
			l.t += dt
			if l.t < REST_S then continue end
			local ok, gone, why = pcall(g.picture_release, l.key)
			if not ok or gone == true or why ~= "unavailable" or l.t > 8 then table.remove(leaving, i) end
		end
	end
	function M.count(): number local n = 0 for _, one in loaded do if one.p then n += 1 end end return n end
	function M.clear() -- the script goes: VISE gives back what is still there, and nothing may go while the game still draws it
		loaded, leaving, jobs, alive, memory, tinted, held = {}, {}, {}, {}, nil, {}, 0
	end
	function M.all(): number -- pictures that are there, also the ones on their way out
		local n = M.count() + #leaving
		for page in alive do n += #page.tiles end
		return n
	end
	function M.has(font: string, c: string): boolean return letter(font, c) ~= nil end
	function M.fake(other: any) g = other end -- for the tests
	M.fonts = FONTS
	return M
end
