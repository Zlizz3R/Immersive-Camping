-- Immersive Camping: its own window, drawn with VISE's UI kit in the game's own letters, in the style of the GT Persistence app.
-- Kinds: a list, a book to leaf through, cards to browse, a line to type a name in, and a scene, which another module draws
-- and works itself (arranging the camp), and a conversation: the answers you have, low in the middle. It is worked with the buttons the game's menus use; no key of its own. The game's list lost count when scrolled fast and its page was white on white, so neither is used.
-- Since version 54 every window looks like the thing it is about (look; drawn by camp_life_pages). What is drawn here is what there was before:
-- it is still shown when the pictures can't be had.
local UI = require("ui_kit")
local Draw, Input = UI.draw, UI.input

local tr = require("camp_life_text")
local SCREEN = { 15, 17, 26, 0.97 }
local CARD, CHOSEN = { 28, 31, 45, 1 }, { 52, 57, 82, 1 }
local WHITE, GREY, DIM = { 246, 247, 251, 1 }, { 158, 164, 184, 1 }, { 96, 101, 120, 1 }
local AMBER, GREEN, INK = { 255, 179, 71, 1 }, { 116, 217, 146, 1 }, { 24, 20, 12, 1 }
local PAPER, EDGE, PEN, RUST = { 236, 227, 205, 1 }, { 205, 190, 158, 1 }, { 56, 46, 36, 1 }, { 142, 66, 40, 1 }
local LIST_W, LIST_MAX, ROW = 480, 8, 52
local PHOTO_H = 296 -- a page's photo, and so much higher is a book that has some
local BOOK_W, BOOK_H, BOOK_LETTERS = 720, 640, 215 -- the game draws only so many letters at once
local CARDS_W, CARDS_H, CARDS_MAX = 960, 640, 7
local TALK_W = 860

return function(api: any): any
	local M: any = {}
	local F: any = { blur = false }
	local view: any = nil -- what is on the screen
	local from: any = nil -- the view whose choice is being carried out
	local title_next: string? = nil
	local at: { number } = { 0, 0, 0 } -- where you stood when it opened
	local Pages: any = nil

	-- ---- letters ------------------------------------------------------------------------------------------------------

	-- The kit has no capital umlauts and no sharp s: the dots are drawn over the plain letter.
	local PLAIN = { ["Ä"] = "A", ["Ö"] = "O", ["Ü"] = "U" }
	local BIG = "\xC3[\x84\x96\x9C]"
	-- Every text of the windows and the phone app goes through here, so this is where most of them get their language.
	local function words(text: string, x: number, y: number, cap: number, color: any, face: string?, align: string?, max: number?, typed: boolean?): number
		if not typed then text = tr(text) end
		local f = face or "plain"
		local size = Draw.cap_size(cap, f)
		text = (string.gsub(text, "ß", "ss"))
		local plain = string.gsub(text, BIG, PLAIN :: any)
		local w = math.min(Draw.measure(plain, size, f), max or 1e9)
		local left = if align == "right" then x - w elseif align == "center" then x - w / 2 else x
		Draw.text(plain, left, y, { size = size, face = f, color = color, capline = true, max_width = max })
		local i = 1
		while plain ~= text do
			local a, b = string.find(text, BIG, i)
			if not a then break end
			local before = string.gsub(string.sub(text, 1, a - 1), BIG, PLAIN :: any)
			local mid = left + Draw.measure(before, size, f) + Draw.measure((PLAIN :: any)[string.sub(text, a, b :: number)], size, f) / 2
			if mid < left + w then for _, s in { -1, 1 } do Draw.shape("circle", mid + s * cap * 0.24 - cap * 0.1, y - cap * 0.32, cap * 0.2, cap * 0.2, color) end end
			i = (b :: number) + 1
		end
		return w
	end
	-- Broken into lines of that width, once for each text.
	local function lines_of(text: string, width: number, cap: number): { string }
		local size, out = Draw.cap_size(cap, "plain"), {}
		text = tr(text)
		for part in string.gmatch(text .. "\n", "(.-)\n") do
			local line = ""
			for word in string.gmatch(part, "%S+") do
				local more = if line == "" then word else line .. " " .. word
				if line ~= "" and Draw.measure((string.gsub(more, BIG, PLAIN :: any)), size, "plain") > width then
					table.insert(out, line)
					more = word
				end
				line = more
			end
			table.insert(out, line)
		end
		return out
	end
	local function letters(text: string): number return (select(2, string.gsub(text, "[^\x80-\xBF%s]", ""))) end
	-- Which button does what, from the right: { action, word, the key when it is not always the same }. The pad's own buttons, or the keys the kit's menus take.
	local KEYS = { accept = "Enter", back = "Rücktaste", alt = "Leertaste", turn = "Q E", height = "Pfeil hoch, runter", tilt = "Pfeil links, rechts", move = "Lauftasten", mouse = "Maus", breathe = "Beide Maustasten" }
	local PADS = { move = { "btn_ls" }, height = { "btn_dpad" }, tilt = { "btn_dpad" }, mouse = { "btn_rs" }, turn = { "tab_left", "tab_right" }, breathe = { "btn_lt", "btn_rt" }, leave = { "btn_y" } }
	local function hints(list: { any }, right: number, y: number, color: any): number -- where it begins
		for i = #list, 1, -1 do
			local left = right
			if Input.device() == "keyboard" then
				local name = list[i][3] or tr((KEYS :: any)[list[i][1]]) -- its box is as wide as the word that is shown
				local w = Draw.measure(name, Draw.cap_size(11, "bold"), "bold") + 20
				left = right - w
				Draw.rect(left, y - 5, w, 26, { 226, 228, 236, 1 })
				words(name, left + 10, y + 2, 11, INK, "bold")
				left -= 10
			else
				local icons = (PADS :: any)[list[i][1]] or { list[i][1] }
				for k = #icons, 1, -1 do left = UI.hints({ { icons[k], "" } }, left, y) + UI.look.hints.pair_gap end
			end
			right = left - words(list[i][2], left, y + 2, 13, color, "bold", "right") - 24
		end
		return right + 24
	end
	-- What you hold: the keyboard, until a button of a pad really goes down. The kit takes the game's own menu actions for a
	-- pad, and those fire for keys as well; so the first window came up with the pad's buttons.
	local WATCH = { "RETURN", "BACK", "SPACE", "UP", "DOWN", "LEFT", "RIGHT", "Q", "E", "F", "W", "A", "S", "D" }
	local BUTTONS = { "A", "B", "X", "Y", "LB", "RB", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
	local device, key_at = "keyboard", 0
	local function any_down(ask: any, names: { string }): boolean
		for _, k in names do
			local ok, down = pcall(ask, k)
			if ok and down == true then return true end
		end
		return false
	end
	local function sense()
		if Input.state.test ~= nil then return end
		if any_down(vise.input.is_down, WATCH) then device, key_at = "keyboard", vise.time.clock()
		elseif vise.time.clock() - key_at > 0.4 and any_down(vise.input.pad_is_down, BUTTONS) then device = "pad" end
		Input.set_device(device)
	end

	-- ---- opening and closing --------------------------------------------------------------------------------------------

	local function open(v: any)
		v.t = 0
		view = v
		if v.kind ~= "talk" and v.kind ~= "scene" and v.fresh ~= false then Pages.sound(if v.kind == "list" then "klick" else "papier") end
		sense()
		if not UI.is_open(F) then
			at = { api.pos(api.me()) }
			UI.focus(F)
		end
	end
	-- What a list is called when nobody says: after what you chose to get there.
	function M.called(title: string?) title_next = title end
	-- note: one line under the title.
	-- look: what the list is written on (camp_life_pages); without one, what the list it was opened from is written on.
	function M.list(rows: { any }, title: string?, note: string?, look: string?, about: any?)
		local name = title or title_next or "Camp"
		local old = from
		local again = old ~= nil and old.kind == "list" and old.title == name -- the same one once more: the highlight stays
		if not look and old and old.kind == "list" then look = if old.look == "inhalt" then "anleitung" else old.look end
		open({ kind = "list", title = name, note = note, look = look or if old and (old.kind == "scene" or old.kind == "grid") then "anleitung" else "zettel", about = about, rows = rows, i = if again then math.min(old.i, #rows) else 1, top = if again then old.top else 1,
			parent = if again then old.parent else old })
	end
	-- pages: { heading, words, what the button says, what it does, tag = a price or the like, picture = { file, u1, v1, u2, v2 } }. paper: looks like a book.
	local function leaves(pages: { any }, most: number?): { any }
		local list = {}
		local MOST = most or BOOK_LETTERS
		for _, p in pages do -- a page with too many letters becomes two
			local part, n = {}, 0
			local body = tr(p[2])
			local function done(last: boolean)
				table.insert(list, { head = p[1], text = table.concat(part, "\n\n"), button = if last then p[3] else nil, fn = if last then p[4] else nil, tag = p.tag, good = p.good, picture = p.picture, owned = p.owned, hidden = p.hidden, sketch = if #list > 0 and list[#list].from == p then nil else p.sketch, stamp = if last then p.stamp else nil, art = p.art, title = p.title, from = p })
				part, n = {}, 0
			end
			for _, one in string.split(body, "\n\n") do
				local c = letters(one)
				if #part > 0 and n + c > (if p.sketch then MOST * 0.55 else MOST) then done(false) end
				table.insert(part, one)
				n += c
			end
			done(true)
		end
		return list
	end
	-- first: the page it opens at; opened by a page of the same book it takes that one's place. turned: told the page whenever you leaf.
	-- look: "buch" the diary, "katalog" the catalogue (front: so many pages of it are in front of its sets), "karte" an animal's card.
	function M.book(pages: { any }, paper: boolean?, first: number?, turned: ((number) -> ())?, look: string?, front: number?): any
		local most = if look == "buch" then 620 elseif look then 2000 else nil
		local list = leaves(pages, most)
		local parent = from
		local again = first ~= nil and parent ~= nil and parent.kind == "book"
		if again then parent = parent.parent end
		local v = { kind = "book", pages = list, i = math.clamp(first or 1, 1, #list), paper = paper == true, parent = parent, turned = turned, look = look or if paper then "buch" else "karte", front = front, most = most }
		if again and from and from.look == v.look then v.fresh, v.inks = false, from.inks end -- the same one, a page of it has changed
		open(v)
		return v
	end
	-- While it is open: other pages, and which one is shown.
	function M.rewrite(v: any, pages: { any }, i: number)
		v.pages = leaves(pages, v.most)
		v.i = math.clamp(i, 1, #v.pages)
	end
	function M.shows(v: any): boolean return v ~= nil and view == v end
	function M.shown(v: any): boolean -- also under what was opened on top of it
		local w = view
		while w and w ~= v do w = w.parent end
		return w ~= nil
	end
	-- tabs: { name, items = { { name, look, fn, ones = the ones there are of it, or what makes that list } } }
	-- one: { line, place, text, tag = its price, called = its name, picture = { file, u1, v1, u2, v2 } }; fn gets the one that was chosen.
	-- Every single one has a row of its own, by its name; what they are stands beside the first of them.
	-- may: whether it will work; then it is stamped first.
	function M.cards(title: string, tabs: { any }, button: string, may: ((any) -> boolean)?)
		open({ kind = "cards", may = may, title = title, tabs = tabs, tab = 1, i = 1, top = 1, button = button, parent = from })
	end
	-- The rows of a tab are made one kind at a time, one in every tick: all of them at once is more than a script may do in one go.
	function M.more(tab: any): boolean
		local at = (tab.made or 0) + 1
		local item = tab.items[at]
		if not item then return false end
		tab.rows, tab.made = tab.rows or {}, at
		if type(item.ones) == "function" then item.ones = item.ones() end
		for k, one in item.ones do table.insert(tab.rows, { item = item, one = one, k = k }) end
		return true
	end
	function M.rows_of(tab: any): { any } -- those made so far: { item, one, k = the how manyth of its kind }
		if not tab.rows then M.more(tab) end
		return tab.rows or {}
	end
	-- The card shown: the item, the one of it in front, how many there are, and the how manyth it is.
	function M.card(): (any, any, number, number)
		local v = view
		local row = if v and v.kind == "cards" then M.rows_of(v.tabs[v.tab])[v.i] else nil
		if not row then return nil, nil, 0, 0 end
		return row.item, row.one, #row.item.ones, row.k
	end
	-- Pictures to choose from. spec: { look = "seite" or "layout", items, i, and what that look wants (camp_life_pages) }; each item: { name, fn }. more: what "alt" opens.
	function M.grid(spec: any): any
		spec.kind, spec.i, spec.parent = "grid", spec.i or 1, from
		if from and from.kind == "grid" then
			spec.fresh = false
			open(spec)
			Pages.flip(spec, 1)
		else open(spec) end
		return spec
	end
	-- A line to type in. done: gets what was typed, never nothing.
	function M.type(title: string, done: (string) -> (), max: number?)
		open({ kind = "type", title = title, value = "", max = max or 12, done = done, parent = from })
	end
	-- spec: { update = fn(seconds), draw = fn(is it on top) }; it stays until it is closed, also under the lists it opens.
	function M.scene(spec: any): any
		local v = { kind = "scene", title = "", update = spec.update, draw = spec.draw }
		open(v)
		return v
	end
	-- A conversation: rows are the answers, nil while somebody speaks. on: skip = go on at once, shut = the window went away without an answer.
	function M.talk(name: string, rows: { any }?, on: any)
		local i = 1
		while rows and rows[i] and rows[i][3] and i < #rows do i += 1 end -- the first one that can be chosen
		open({ kind = "talk", title = name, rows = rows, i = i, skip = on.skip, shut = on.shut })
	end
	function M.talking(): boolean return view ~= nil and view.kind == "talk" end
	local function shut(v: any) if v and v.kind == "talk" and v.shut then local fn = v.shut v.shut = nil api.safe("talk", fn) end end
	function M.resume(v: any) open(v) end
	-- For a choice that comes to nothing: the window it was made in stays.
	function M.stay() if from then view = from end end
	local function scene_under(): any
		local v = view
		while v and v.kind ~= "scene" do v = v.parent end
		return v
	end
	-- also: the phone app is open, which is drawn with the same kit (camp_life_app)
	M.also = nil :: any
	function M.is_open(): boolean return view ~= nil or M.also ~= nil and M.also() end
	function M.reading(): boolean return view ~= nil and view.kind == "book" end
	-- While a name is typed the letters must not move or kick anybody. Holding single actions back is not enough for that: the
	-- game runs more frames than this script. So the plugin besitz.asi holds the whole keyboard back from the game for as long
	-- as it hears this; without it the letters still reach the game, as they always did. (PLAYER::SET_PLAYER_CONTROL is no way:
	-- in this game that name belongs to something else.)
	local function hold(want: boolean)
		if want then pcall(vise.events.emit, "camp_life:typing") end
	end
	function M.close()
		local v = view
		view = nil
		if v and v.kind == "talk" then v.shut = nil end
		if UI.is_open(F) or M.also and M.also() then UI.close_all() end
	end
	-- For the tests: what is shown.
	function M.now(): any return view end

	-- ---- buttons --------------------------------------------------------------------------------------------------------------

	-- Carries out a choice; the window closes unless the choice opened the next one.
	local function carry_out(v: any, name: string, fn: () -> ())
		from, view, title_next = v, nil, name
		api.safe("window: " .. name, fn)
		from = nil
	end
	function M.back()
		local v = view
		if not v then return end
		view = v.parent
		if view then
			view.t = 0
			if view.kind == v.kind and v.kind == "grid" then view.fresh = false Pages.flip(view, -1) else view.fresh = nil end
		end
		shut(v)
	end
	function M.accept()
		local v = view
		if not v then return end
		if v.kind == "list" then
			local row = v.rows[v.i]
			if not row or row[3] then return end
			if row[1] == "Zurück" then M.back() return end
			Pages.sound("klick")
			carry_out(v, row[1], row[2])
		elseif v.kind == "grid" then
			local one = v.items[v.i]
			if one and one.fn then Pages.sound("klick") carry_out(v, one.name, one.fn) end -- a place without anything to do: nothing happens
		elseif v.kind == "talk" then
			local row = if v.rows then v.rows[v.i] else nil
			if row then if not row[3] then carry_out(v, v.title, row[2]) end elseif not v.rows and v.skip and v.t > 0.25 then v.skip() end
		elseif v.kind == "book" then
			local p = v.pages[v.i]
			if p.fn then carry_out(v, p.head, p.fn) end
		else
			local item, one = M.card()
			if not one or v.stamp then return end
			if v.may and v.may(one) and Pages.ink.count() > 0 then
				v.stamp, v.then_do = 0, function() carry_out(v, item[1], function() item.fn(one) end) end
				Pages.sound("stempel")
			else carry_out(v, item[1], function() item.fn(one) end) end
		end
	end
	-- On to the first one of the next kind; after the last kind the first again.
	function M.other()
		local v = view
		if v and v.kind == "grid" and v.more then carry_out(v, "Mehr", v.more) return end
		local item = M.card()
		if not v or not item then return end
		local rows = M.rows_of(v.tabs[v.tab])
		local i = v.i
		while rows[i] and rows[i].item == item do i += 1 end
		if not rows[i] then M.more(v.tabs[v.tab]) end
		v.i = if rows[i] then i else 1
		v.top = v.i
	end
	-- Typing: the real keyboard, or up and down for the last letter on a pad. The keys that type are the kit's menu buttons
	-- too, so those rest while a key is down.
	local LETTERS: { any } = { { "SPACE", " " }, { "MINUS", "-" }, { 0xBA, "ü" }, { 0xC0, "ö" }, { 0xDE, "ä" }, { 0xDB, "ß" } }
	for c = 65, 90 do table.insert(LETTERS, { string.char(c), string.lower(string.char(c)) }) end
	for d = 0, 9 do table.insert(LETTERS, { tostring(d), tostring(d) }) end
	-- Only a German keyboard has the umlauts there; on others those keys are the apostrophe, a bracket and the like.
	local function types(k: any): boolean return type(k[1]) == "string" or tr.german() end
	local UPPER = { ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü" }
	function M.add(text: string)
		local v = view
		if not v or v.kind ~= "type" or letters(v.value) + 1 > v.max or #v.value > v.max * 2 then return end
		if v.value == "" and text == " " then return end
		local first = v.value == "" or string.find(v.value, "[ %-]$") ~= nil
		v.value ..= if first or v.shift then (UPPER :: any)[text] or string.upper(text) else text
	end
	function M.rub()
		local v = view
		if v and v.kind == "type" then v.value = string.gsub(v.value, "[^\x80-\xBF][\x80-\xBF]*$", "") end
	end
	function M.done()
		local v = view
		if not v or v.kind ~= "type" then return end
		local text = string.gsub(v.value, "%s+$", "")
		if text ~= "" then carry_out(v, v.title, function() v.done(text) end) end
	end
	local function type_in(v: any, dt: number)
		if not v.held then -- what is down as it opens counts once let go
			v.held = {}
			for _, k in LETTERS do if any_down(vise.input.is_down, { k[1] }) then v.held[k[1]] = true end end
			for _, k in { "RETURN", "BACK", "ESCAPE" } do if any_down(vise.input.is_down, { k }) then v.held[k] = true end end
		end
		local function hit(k: any): boolean
			local down = any_down(vise.input.is_down, { k })
			local new = down and not v.held[k]
			if down then v.rest = 0.3 end
			v.held[k] = down or nil
			return new
		end
		v.shift = any_down(vise.input.is_down, { "SHIFT" })
		for _, k in LETTERS do if hit(k[1]) and types(k) then M.add(k[2]) end end
		if hit("BACK") then M.rub() end
		if hit("ESCAPE") then M.back() return end
		if hit("RETURN") then M.done() return end
		v.rest = (v.rest or 0) - dt
		if v.rest > 0 or device ~= "pad" and Input.state.test == nil then return end
		local step = if Input.pressed("up") then 1 elseif Input.pressed("down") then -1 else 0
		if step ~= 0 then
			local last = string.byte(string.lower(string.sub(v.value, -1)))
			if v.value == "" then M.add("a")
			elseif last and last >= 97 and last <= 122 then M.rub() M.add(string.char((last - 97 + step) % 26 + 97)) end
		end
		if Input.pressed("right") then M.add("a") end
		if Input.pressed("alt") or Input.pressed("left") then M.rub() end
		if Input.pressed("accept") then M.done() elseif Input.pressed("back") then M.back() end
	end
	function M.turn(by: number)
		local v = view
		if not v then return end
		if v.kind == "book" then
			local was = v.i
			v.i = math.clamp(v.i + by, 1, #v.pages)
			if v.i ~= was then
				local same = if v.look == "katalog" then was > (v.front or 0) and v.i > (v.front or 0) and Pages.same_spread(was - v.front, v.i - v.front) else (was - 1) // 2 == (v.i - 1) // 2
				if v.look ~= "karte" and not same then v.fresh = false Pages.flip(v, by) else Pages.sound("klick") end
			end
			if v.turned then v.turned(v.i) end
		elseif v.kind == "cards" then v.tab, v.i, v.top = (v.tab - 1 + by) % #v.tabs + 1, 1, 1 end
	end
	function M.move(by: number)
		local v = view
		if v and v.kind == "grid" then -- up and down a line, else one on
			local step = if v.look == "layout" and math.abs(by) > 1 then by // 2 * 2 else by
			local to = v.i + step
			if to < 1 or to > #v.items then to = if math.abs(step) > 1 then v.i else (to - 1) % #v.items + 1 end
			if to ~= v.i then v.i = to Pages.sound("klick") end
			return
		end
		if not v or v.kind ~= "list" and v.kind ~= "cards" and not (v.kind == "talk" and v.rows) then return end
		local n = if v.kind == "list" or v.kind == "talk" then #v.rows else #M.rows_of(v.tabs[v.tab])
		if n > 0 then v.i = (v.i - 1 + by) % n + 1 end
		if n > 1 then Pages.sound("klick") end
	end
	function F.update(self: any, dt: number): boolean
		local v = view
		if not v then return false end
		v.t += dt
		sense()
		local x, y, z = api.pos(api.me())
		local away = v.t > 0.5 and not scene_under() and (api.dist(x, y, z, at[1], at[2], at[3]) > 4 or v.t > 300)
		if away or api.current_vehicle() then view = nil shut(v) return false end
		if v.kind == "scene" then
			from = v
			local ok, why = pcall(v.update, dt)
			from = nil
			if not ok then api.log("ERROR in the scene: " .. tostring(why)) v.failed, view = true, nil end -- it never holds you
			return view ~= nil
		end
		if v.kind == "type" then type_in(v, dt) return view ~= nil end
		if v.kind == "cards" then
			M.more(v.tabs[v.tab])
			if v.then_do then
				v.wait = (v.wait or 0.9) - dt
				if v.wait <= 0 then local go = v.then_do v.then_do, v.stamp, v.wait = nil, nil, nil go() end
				return view ~= nil
			end
		end
		local line = if v.kind == "grid" and v.look == "layout" then 2 else 1
		if Input.pressed("up") then M.move(-line) end
		if Input.pressed("down") then M.move(line) end
		if v.kind == "grid" then
			if Input.pressed("left") or Input.pressed("tab_left") then M.move(-1) end
			if Input.pressed("right") or Input.pressed("tab_right") then M.move(1) end
		elseif Input.pressed("left") or Input.pressed("tab_left") then M.turn(-1)
		elseif Input.pressed("right") or Input.pressed("tab_right") then M.turn(1) end
		if Input.pressed("alt") then M.other() end
		if Input.pressed("accept") then M.accept() elseif Input.pressed("back") then M.back() end
		return view ~= nil
	end
	function F._closed(self: any) local v = view view = nil shut(v) end

	-- ---- the picture ------------------------------------------------------------------------------------------------------------

	-- Always in the middle part of the screen, also on a 32:9 one.
	local function right_edge(): number
		local wide = Draw.width()
		return if wide > 1920 then (wide + 1920) / 2 else wide
	end
	local function bar(x: number, y: number, h: number, top: number, shown: number, all: number)
		if all <= shown then return end
		local size = h * shown / all
		Draw.rect(x, y + (h - size) * (top - 1) / (all - shown), 4, size, DIM)
	end
	local function draw_list(v: any)
		local n = math.min(#v.rows, LIST_MAX)
		local more = if v.note then 26 else 0
		local h = 104 + more + n * ROW + 62
		local x, y = right_edge() - LIST_W - 90, (Draw.height() - h) / 2
		Draw.round_rect(x, y, LIST_W, h, 16, SCREEN)
		Draw.rect(x + 28, y + 70, 56, 4, AMBER)
		words(v.title, x + 28, y + 32, 20, WHITE, "bold", nil, LIST_W - 56)
		if v.note then words(v.note, x + 28, y + 90, 13, GREY, nil, nil, LIST_W - 56) end
		v.top = math.clamp(math.clamp(v.top, v.i - n + 1, v.i), 1, math.max(1, #v.rows - n + 1))
		for k = v.top, v.top + n - 1 do
			local row, ry, on = v.rows[k], y + 96 + more + (k - v.top) * ROW, k == v.i
			Draw.rect(x + 20, ry, LIST_W - 40, ROW - 6, if on then (if row[3] then CHOSEN else AMBER) else CARD)
			words(row[1], x + 38, ry + 16, 14, if row[3] then DIM elseif on then INK else WHITE, "bold", nil, LIST_W - 76)
		end
		bar(x + LIST_W - 12, y + 96 + more, n * ROW - 6, v.top, n, #v.rows)
		hints({ { "accept", "Wählen" }, { "back", "Zurück" } }, x + LIST_W - 28, y + h - 42, GREY)
	end
	local function draw_book(v: any)
		local p = v.pages[v.i]
		if v.tall == nil then -- as high on every page, so that it does not jump while you leaf
			v.tall = false
			for _, one in v.pages do v.tall = v.tall or one.picture ~= nil and Draw.picture(one.picture[1]) ~= nil end
		end
		local BOOK_H = if v.tall then BOOK_H + PHOTO_H - 120 else BOOK_H
		local x, y = (Draw.width() - BOOK_W) / 2, (Draw.height() - BOOK_H) / 2
		local ink, soft, mark = WHITE, GREY, AMBER
		if v.paper then
			ink, soft, mark = PEN, { 122, 104, 80, 1 }, RUST
			Draw.round_rect(x - 8, y - 8, BOOK_W + 16, BOOK_H + 16, 14, { 74, 46, 30, 1 }) -- the leather
			Draw.rect(x, y, BOOK_W, BOOK_H, PAPER)
			Draw.rect(x, y, 26, BOOK_H, EDGE)
		else
			Draw.round_rect(x, y, BOOK_W, BOOK_H, 16, SCREEN)
			Draw.rect(x + 56, y + 96, 72, 4, mark)
		end
		words(p.head, x + 56, y + 52, 24, if v.paper then mark else ink, "bold", nil, BOOK_W - 112)
		if v.paper then Draw.rect(x + 56, y + 96, BOOK_W - 112, 2, EDGE) end
		p.lines = p.lines or lines_of(p.text, BOOK_W - 112, 16)
		local ly = y + 132
		local photo = if p.picture then Draw.picture(p.picture[1]) else nil
		if photo then
			Draw.image(photo, x + 56, y + 118, PHOTO_H * 2, PHOTO_H, nil, { p.picture[2], p.picture[3], p.picture[4], p.picture[5] })
			ly += PHOTO_H + 8
		end
		for _, line in p.lines do
			if line == "" then ly += 16 else words(line, x + 56, ly, 16, ink) ly += 34 end
		end
		if p.tag then words(p.tag, x + 56, y + BOOK_H - 116, 22, if p.good then GREEN else AMBER, "bold") end
		local fy = y + BOOK_H - 52
		if #v.pages > 1 then
			if v.i > 1 then Draw.shape("chevron_left", x + 50, fy - 6, 26, 26, mark) end
			if v.i < #v.pages then Draw.shape("chevron_right", x + 160, fy - 6, 26, 26, mark) end
			words(string.format("%d / %d", v.i, #v.pages), x + 118, fy, 14, soft, "bold", "center")
		end
		local list = { { "back", if v.paper then "Zuklappen" else "Zurück" } }
		if p.button then table.insert(list, 1, { "accept", p.button }) end
		hints(list, x + BOOK_W - 48, fy, soft)
	end
	-- An animal's head from a few circles. look: { fur, ears = "flop" | "point" | "round" | "bat" | "long" | "none", second colour, muzzle }
	local function head(cx: number, cy: number, s: number, look: any)
		local fur, second = look.fur, look.second or look.fur
		local muzzle, dark = look.muzzle or second, { 30, 26, 28, 1 }
		local function dot(x: number, y: number, w: number, h: number, c: any) Draw.shape("circle", cx + (x - w / 2) * s, cy + (y - h / 2) * s, w * s, h * s, c) end
		if look.ears == "point" or look.ears == "bat" then
			local big = if look.ears == "bat" then 0.62 else 0.5
			for _, m in { -1, 1 } do
				Draw.shape("tri_down", cx + (m * 0.3 - big / 2) * s, cy - (0.36 + big / 2) * s, big * s, big * s, look.ear or fur, 180 + m * 14)
				Draw.shape("tri_down", cx + (m * 0.29 - big * 0.26) * s, cy - (0.34 + big * 0.26) * s, big * 0.52 * s, big * 0.52 * s, { 214, 150, 140, 1 }, 180 + m * 14)
			end
		elseif look.ears == "round" then
			for _, m in { -1, 1 } do dot(m * 0.36, -0.36, 0.34, 0.34, look.ear or fur) end
		elseif look.ears == "long" then
			for _, m in { -1, 1 } do dot(m * 0.2, -0.48, 0.22, 0.64, look.ear or fur) dot(m * 0.2, -0.48, 0.1, 0.48, { 214, 150, 140, 1 }) end
		end
		dot(0, 0, 1, 0.96, fur)
		if look.blaze then dot(0, -0.14, 0.24, 0.66, look.blaze) end
		if look.mask then for _, m in { -1, 1 } do dot(m * 0.22, -0.06, 0.36, 0.34, look.mask) end end
		dot(0, 0.24, 0.56, 0.42, muzzle)
		if look.ears == "flop" then for _, m in { -1, 1 } do dot(m * 0.47, -0.02, 0.26, 0.62, look.ear or second) end end
		for _, m in { -1, 1 } do
			dot(m * 0.2, -0.08, 0.15, 0.16, look.eye or dark)
			if look.eye then dot(m * 0.2, -0.08, 0.05, 0.14, dark) else dot(m * 0.2 + 0.03, -0.11, 0.05, 0.05, WHITE) end
		end
		dot(0, 0.14, 0.17, 0.12, look.nose or dark)
		if look.whiskers then
			for _, m in { -1, 1 } do for k = 0, 1 do
				Draw.line(cx + m * 0.26 * s, cy + (0.22 + k * 0.08) * s, cx + m * 0.62 * s, cy + (0.16 + k * 0.16) * s, 2, { 232, 228, 220, 0.8 })
			end end
		elseif not look.shut then dot(0, 0.36, 0.13, 0.14, { 224, 110, 118, 1 }) end -- the tongue
	end
	local function draw_cards(v: any)
		local x, y = right_edge() - CARDS_W - 90, (Draw.height() - CARDS_H) / 2
		Draw.round_rect(x, y, CARDS_W, CARDS_H, 16, SCREEN)
		words(v.title, x + 28, y + 30, 20, WHITE, "bold")
		local tx = x + CARDS_W - 28
		for t = #v.tabs, 1, -1 do -- the tabs, from the right
			local on = t == v.tab
			local w = words(v.tabs[t][1], tx, y + 34, 14, if on then AMBER else GREY, "bold", "right")
			if on then Draw.rect(tx - w, y + 62, w, 3, AMBER) end
			tx -= w + 34
		end
		local rows = M.rows_of(v.tabs[v.tab])
		local n = math.min(#rows, CARDS_MAX)
		v.top = math.clamp(math.clamp(v.top, v.i - n + 1, v.i), 1, math.max(1, #rows - n + 1))
		for k = v.top, v.top + n - 1 do
			local row, ry, on = rows[k], y + 90 + (k - v.top) * ROW, k == v.i
			Draw.rect(x + 20, ry, 340, ROW - 6, if on then AMBER else CARD)
			local name = row.one.called
			local wide = words(name or row.item[1], x + 38, ry + 16, 14, if on then INK else WHITE, "bold", nil, if name then 150 else 304, name ~= nil)
			if name and (row.k == 1 or k == v.top) then words(row.item[1], x + 342, ry + 18, 11, if on then INK else GREY, nil, "right", 290 - wide) end
		end
		bar(x + 366, y + 90, n * ROW - 6, v.top, n, #rows)
		local item, one = M.card()
		local list = { { "back", "Zurück" } }
		if one then
			local cx, cw = x + 384, CARDS_W - 404
			local mid, right = cx + cw / 2, cx + cw - 14
			Draw.rect(cx, y + 90, cw, CARDS_H - 166, CARD)
			local p = one.picture
			local photo = if p then Draw.picture(p[1]) else nil
			if photo then Draw.image(photo, cx + 14, y + 104, cw - 28, (cw - 28) / 2, nil, { p[2], p[3], p[4], p[5] })
			else
				Draw.shape("circle", mid - 130, y + 104, 260, 260, CHOSEN)
				head(mid, y + 244, 178, item[2])
			end
			local wide = Draw.measure(one.tag, Draw.cap_size(17, "bold"), "bold") + 32 -- the price, on the corner of the picture
			Draw.rect(right - wide, y + 104, wide, 42, AMBER)
			words(one.tag, right - wide / 2, y + 117, 17, INK, "bold", "center")
			words(one.line, mid, y + 390, 16, WHITE, "bold", "center", cw - 30)
			if one.place then words(one.place, mid, y + 420, 13, GREY, nil, "center", cw - 30) end
			one.lines = one.lines or lines_of(one.text, cw - 50, 15)
			for k, line in one.lines do words(line, mid, y + 456 + (k - 1) * 31, 15, GREY, nil, "center") end
			table.insert(list, 1, { "accept", v.button })
			if #v.tabs[v.tab].items > 1 then table.insert(list, 1, { "alt", "Nächste Art" }) end
		end
		hints(list, x + CARDS_W - 28, y + CARDS_H - 44, GREY)
	end
	-- The same choice as a plain list, when there are no pictures.
	local function draw_grid(v: any)
		local rows = {}
		for _, one in v.items do table.insert(rows, { one.name }) end
		v.plain = v.plain or { top = 1 }
		draw_list({ rows = rows, title = v.title or "Camp aufbauen", i = v.i, top = v.plain.top })
	end
	local function draw_type(v: any)
		local w, h = 620, 236
		local x, y = (Draw.width() - w) / 2, (Draw.height() - h) / 2
		Draw.round_rect(x, y, w, h, 16, SCREEN)
		words(v.title, x + 28, y + 32, 20, WHITE, "bold", nil, w - 56)
		Draw.rect(x + 28, y + 70, 56, 4, AMBER)
		Draw.rect(x + 28, y + 98, w - 56, 60, CARD)
		Draw.rect(x + 28, y + 156, w - 56, 2, AMBER)
		local wide = if v.value == "" then 0 else words(v.value, x + 46, y + 118, 20, WHITE, "bold", nil, nil, true)
		if string.sub(v.value, -1) == " " then wide += 10 end
		if v.t % 1 < 0.6 then Draw.rect(x + 50 + wide, y + 112, 3, 32, AMBER) end
		hints({ { "accept", "Fertig" }, { "back", if Input.device() == "keyboard" then "Löschen" else "Zurück" } }, x + w - 28, y + h - 44, GREY)
	end
	local function upper(text: string): string return (string.gsub(string.upper(text), "\xC3[\xA4\xB6\xBC]", { ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü" } :: any)) end
	local function draw_talk(v: any)
		local w, x = TALK_W, (Draw.width() - TALK_W) / 2
		local low = Draw.height() - 252 -- the game's subtitle is below that
		if not v.rows then hints({ { "accept", "Weiter" } }, x + w, low - 26, GREY) return end
		if not v.lines then
			v.lines, v.high = {}, 0
			for k, row in v.rows do v.lines[k] = lines_of(row[1], w - 72, 14) v.high += 18 + 24 * #v.lines[k] + 6 end
		end
		local h = 56 + v.high + 42
		local y = low - h
		-- as the game writes over its picture: no box, only a shade behind the words, and what is chosen is a white bar with dark letters
		Draw.shape("soft", x - 90, y - 60, w + 180, h + 130, { 0, 0, 0, 0.72 })
		Draw.rect(x + 16, y + 6, w - 32, h - 6, { 8, 9, 12, 0.42 })
		words(upper(v.title), x + 36, y + 20, 15, WHITE, "condensed", nil, w - 72)
		Draw.rect(x + 36, y + 41, w - 72, 1.5, { 255, 255, 255, 0.32 })
		local ry = y + 52
		for k, row in v.rows do
			local on, high = k == v.i, 18 + 24 * #v.lines[k]
			if on then Draw.rect(x + 16, ry, w - 32, high, if row[3] then { 255, 255, 255, 0.16 } else { 246, 247, 250, 1 }) end
			for n, line in v.lines[k] do words(line, x + 36, ry + 14 + (n - 1) * 24, 14, if row[3] then GREY elseif on then { 14, 15, 20, 1 } else WHITE, if on then "bold" else "plain", nil, nil, true) end
			ry += high + 6
		end
		hints({ { "accept", "Sagen" }, { "back", "Später" } }, x + w - 24, y + h - 32, GREY)
	end
	function F.draw(self: any, on_top: boolean)
		local v = view
		if not (v and on_top) then return end
		local under = scene_under()
		if under then under.draw(under == v) end
		if v.kind == "scene" then return end
		if v.kind ~= "talk" then
			local more: any = nil
			if v.kind == "cards" then
				local item, one = M.card()
				more = { rows = M.rows_of(v.tabs[v.tab]), item = item, one = one, head = head }
			end
			if Pages.draw(v, more) then return end
		end
		if v.kind == "grid" then draw_grid(v) return end
		if v.kind == "list" then draw_list(v) elseif v.kind == "book" then draw_book(v) elseif v.kind == "type" then draw_type(v) elseif v.kind == "cards" then draw_cards(v) elseif v.kind == "talk" then draw_talk(v) end
	end
	-- For a scene: letters, the row of buttons, and where a place in the world is on the screen.
	M.words, M.hints, M.input, M.draw, M.lines = words, hints, Input, Draw, lines_of
	Pages = require("camp_life_pages")(api, Draw, hints, Input)
	M.pages = Pages
	M.look = { screen = SCREEN, card = CARD, white = WHITE, grey = GREY, amber = AMBER, dim = DIM, good = { 126, 214, 140, 1 }, bad = { 240, 110, 100, 1 } }
	function M.on_screen(x: number, y: number, z: number): (number?, number?)
		local place = UI.hooks.world_to_screen
		if not place then return nil end
		local sx, sy = place(x, y, z)
		if not sx or not sy or sx < 0.01 or sx > 0.99 or sy < 0.01 or sy > 0.99 then return nil end
		return sx * Draw.width(), sy * Draw.height()
	end

	-- ---- a sign in the world ---------------------------------------------------------------------------------------------------

	-- Words at a place with the button in a ring, as the game marks what is to be held. key: the letter on it, "pad", or nil
	-- when it is not known (then the words have to say it). It looks like the game's own prompts, which can't have this button.
	local sign: any, full = nil, 0
	function M.fill(share: number) full = math.clamp(share, 0, 1) end -- how long it has been held, 0 to 1
	function M.sign(x: number?, y: number?, z: number?, text: string?, key: string?)
		sign = if x then { x = x, y = y, z = z, text = text, key = key } else nil
	end
	UI.hud(function()
		local s, place = sign, UI.hooks.world_to_screen
		if not s or view or not place then return end
		local sx, sy = place(s.x, s.y, s.z)
		if not sx or not sy or sx < 0.02 or sx > 0.98 or sy < 0.03 or sy > 0.97 then return end
		local x, y = sx * Draw.width(), sy * Draw.height()
		if s.key then
			Draw.shape("circle", x - 21, y - 21, 42, 42, { 0, 0, 0, 0.55 })
			if full > 0 then -- the ring fills while it is held
				for i = 0, math.floor(full * 40) do
					local a = i / 40 * 2 * math.pi
					Draw.shape("circle", x + math.sin(a) * 17.5 - 2.5, y - math.cos(a) * 17.5 - 2.5, 5, 5, { 255, 255, 255, 1 })
				end
			else Draw.shape("circle", x - 19, y - 19, 38, 38, { 255, 255, 255, 1 }) end
			Draw.shape("circle", x - 16, y - 16, 32, 32, { 20, 20, 24, 1 })
			Draw.shape("circle", x - 13, y - 13, 26, 26, { 255, 255, 255, 1 })
			words(if s.key == "pad" then "Y" else s.key, x, y - 6, if #s.key > 1 and s.key ~= "pad" then 7 else 12, { 20, 20, 24, 1 }, "bold", "center")
			x += 28
		end
		for _, d in { { 1.5, 1.5 }, { -1, 1 } } do words(s.text, x + d[1], y - 8 + d[2], 16, { 0, 0, 0, 0.7 }, "condensed") end
		words(s.text, x, y - 8, 16, { 255, 255, 255, 1 }, "condensed")
	end)

	-- Two rings beside somebody, one for each trigger, as the game has them where you meditate: they fill with the breath. And the line at
	-- the lower right that says how to stop. { { x, y, z }, { x, y, z }, stop = words }; full: 0 to 1
	local breath: any, breath_full, breath_held = nil, 0, false
	function M.breath(at: any?) breath = at end
	function M.breathes(share: number, held: boolean) breath_full, breath_held = math.clamp(share, 0, 1), held end
	UI.hud(function()
		local place = UI.hooks.world_to_screen
		if not breath or view or not place then return end
		local board = Input.device() == "keyboard"
		for i = 1, 2 do
			local p = breath[i]
			local sx, sy = place(p[1], p[2], p[3])
			if not sx or not sy or sx < 0.02 or sx > 0.98 or sy < 0.03 or sy > 0.97 then continue end
			local x, y = sx * Draw.width(), sy * Draw.height()
			Draw.shape("circle", x - 29, y - 29, 58, 58, { 0, 0, 0, 0.45 })
			Draw.shape("circle", x - 26, y - 26, 52, 52, { 255, 255, 255, if breath_held then 0.5 else 0.35 })
			for k = 0, math.floor(breath_full * 44) - 1 do
				local a = k / 44 * 2 * math.pi
				Draw.shape("circle", x + math.sin(a) * 23.5 - 3, y - math.cos(a) * 23.5 - 3, 6, 6, { 238, 78, 150, 1 })
			end
			Draw.shape("circle", x - 21, y - 21, 42, 42, { 24, 24, 28, 0.95 })
			if board then -- a mouse, with the button that is meant
				Draw.round_rect(x - 9, y - 13, 18, 26, 8, { 255, 255, 255, 1 })
				Draw.round_rect(x - 7, y - 11, 14, 22, 6, { 24, 24, 28, 1 })
				Draw.rect(if i == 1 then x - 6 else x + 1, y - 9, 5, 9, { 255, 255, 255, 1 })
			else words(if i == 1 then "LT" else "RT", x, y - 6, 12, { 255, 255, 255, 1 }, "bold", "center") end
		end
		if breath.stop then
			local key = if board then tr("Leertaste") else "B"
			local right, y = Draw.width() - 46, Draw.height() - 56
			local w = Draw.measure(key, Draw.cap_size(11, "bold"), "bold") + 16
			Draw.round_rect(right - w, y - 6, w, 25, 4, { 255, 255, 255, 1 })
			words(key, right - w + 8, y + 1, 11, { 20, 20, 24, 1 }, "bold")
			for _, d in { { 1.5, 1.5 }, { -1, 1 } } do words(tr(breath.stop), right - w - 12 + d[1], y - 2 + d[2], 16, { 0, 0, 0, 0.7 }, "condensed", "right") end
			words(tr(breath.stop), right - w - 12, y - 2, 16, { 255, 255, 255, 1 }, "condensed", "right")
		end
	end)

	-- Which button does what while a scene of the game runs that shows no lines of its own: at the lower edge, as { action, word }.
	local below: { any }?, below_wide = nil, 0
	function M.bar(list: { any }?) below = list end
	UI.hud(function()
		local list = below
		if not list or view then return end
		local x, y = Draw.width() / 2, Draw.height() - 96
		if below_wide > 0 then Draw.round_rect(x - below_wide / 2 - 28, y - 22, below_wide + 56, 56, 14, SCREEN) end
		below_wide = x + below_wide / 2 - hints(list, x + below_wide / 2, y, WHITE)
	end)

	-- ---- every tick --------------------------------------------------------------------------------------------------------------

	local after = 0
	function M.tick(dt: number)
		Pages.tick(dt, view)
		hold(view ~= nil and view.kind == "type")
		if UI.busy() then after = 1.5 elseif after > 0 then after -= dt elseif not sign and not below and not breath then return end -- the closing press is still let go
		if below or breath then sense() end
		UI.tick(dt)
	end
	M.kit = UI
	return M
end
