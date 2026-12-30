-- Immersive Camping: what comes of a conversation with a guest, and what is kept of it in the story save: how each of them parted from you,
-- what they have laid down for you, what is missing in the morning, what you promised, and what people say about you. And for the travel
-- diary who was at the camp and how it went, the rangers, the police and passers-by as well (the words are in camp_life_visits).
local tr = require("camp_life_text")
local BLOB = "Camp Life Deeds"
local TALK_DAYS = 3 -- so long people talk about you
local THINGS = { -- what somebody may lay down, by the word in the trees: its model, how high it lies above its middle
	knife = "knife_fillet_anim_01a", letter = "envelope_01a", book = "book_old_01a", notebook = "notebook_01a", candle = "candle_04a", mug = "cup_mug_leonida_01a", cup = "cup_mug_01a",
	honey = "jar_food_01b", cake = "plate_cake_01a", radio = "radio_01a", fan = "fan_desk_02a", map = "map_vintage_01a", tackle = "fishing_tacklebox_01a", lure = "baits_lure_fw_m_01a",
	shell = "orn_shell_03a", figure = "orn_figurine_01a", watch = "jewel_watch_01b", gnome = "gnome_01a", lantern = "lantern_01a", pawn = "chess_pawn_01a", hat = "hat_sport_01a", whiskey = "drink_whiskey_01a",
}
local NONE = string.rep("\0", 16)
local VISITS, OFFICIALS, SAVE_MAX = 60, 10, 3950 -- so many visits stay in the diary, so many of them of rangers, the police and passers-by; a save entry may have 4096 bytes
local MORE = { function() return require("camp_life_visits_2") end, function() return require("camp_life_visits_3") end } -- as many as camp_life_visits says
local RANGERS = require("camp_life_lines").rangers
local ART: { [string]: string } = { gift = "becher", pet = "pfote", place = "pfeil", errand = "pfeil", stay = "zelt", moveout = "zelt", chat = "zelt", ["repair"] = "camper" } -- the drawing on a page of the diary

return function(api: any): any
	local M: any = {}
	local try, log, tell = api.try, api.log, api.tell
	local gen: number? = nil
	local d: any = nil
	local lying: any = nil -- the thing that lies in the camp: { gift, h, m, x, y, z, asked, missed }
	local look_t = 0
	local waiting: any = nil -- somebody is here and the talk is not over: { id, here, h, near }

	local function today(): number
		local y, m, day = try("CLOCK::GET_CLOCK_YEAR", "->i32"), try("CLOCK::GET_CLOCK_MONTH", "->i32"), try("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32")
		return if y and m and day then (y * 12 + m) * 31 + day else 0
	end
	M.today = today
	-- outs: how each parted, { node, kind, day, more = they come again, times }; gifts: { id, node, day, taken }; theft: { id, sum, day };
	-- mood: what people say, { good or bad, until }; errands: by id, { place, done }
	-- visits: for the diary, the newest last, { id, node, day of the trip (0: from before they were kept), place (0 none, below 0: near it) }
	local function fresh(): any return { outs = {}, gifts = {}, theft = nil, mood = { 0, 0 }, errands = {}, visits = {} } end
	d = fresh()
	-- Which visit is given up first when there are too many: the oldest of somebody who was here again since, else the oldest.
	local function spare(list: { any }): number
		local last = {}
		for i, v in list do last[v.id] = i end
		for i, v in list do if last[v.id] > i then return i end end
		return 1
	end
	local function encode(): string
		local outs, gifts, errands = {}, {}, {}
		for id, o in d.outs do table.insert(outs, string.format("%s,%s,%s,%d,%d", id, o.node, o.kind, o.day, if o.more then 1 else 0)) end
		for _, g in d.gifts do table.insert(gifts, string.format("%s,%s,%d,%d", g.id, g.node, g.day, if g.taken then 1 else 0)) end
		for id, e in d.errands do table.insert(errands, string.format("%s,%d,%d", id, e.place, if e.done then 1 else 0)) end
		table.sort(outs)
		local head = string.format("1;%s;%s;%s;%d,%d;%s;", table.concat(outs, ":"), table.concat(gifts, ":"), if d.theft then string.format("%s,%d,%d", d.theft.id, d.theft.sum, d.theft.day) else "", d.mood[1], d.mood[2], table.concat(errands, ":"))
		local list, parts, room = table.clone(d.visits), {}, SAVE_MAX - #head
		for _, v in list do
			local one = string.format("%s,%s,%d,%d", v.id, v.node, v.day, v.place)
			table.insert(parts, one)
			room -= #one + 1
		end
		while room < 0 and #list > 0 do
			local i = spare(list)
			table.remove(list, i)
			room += #(table.remove(parts, i) :: string) + 1
		end
		return head .. table.concat(parts, ":")
	end
	local function decode(text: string?): any
		local n, f = fresh(), string.split(text or "", ";")
		if f[1] ~= "1" or #f < 6 then return n end
		local function each(part: string, fn: ({ string }) -> ()) if part ~= "" then for _, one in string.split(part, ":") do fn(string.split(one, ",")) end end end
		each(f[2], function(p) if #p >= 5 then n.outs[p[1]] = { node = p[2], kind = p[3], day = tonumber(p[4]) or 0, more = p[5] == "1" } end end)
		each(f[3], function(p) if #p >= 4 then table.insert(n.gifts, { id = p[1], node = p[2], day = tonumber(p[3]) or 0, taken = p[4] == "1" }) end end)
		each(f[4], function(p) if #p >= 3 then n.theft = { id = p[1], sum = tonumber(p[2]) or 0, day = tonumber(p[3]) or 0 } end end)
		local m = string.split(f[5], ",")
		n.mood = { tonumber(m[1]) or 0, tonumber(m[2] or "") or 0 }
		each(f[6], function(p) local place = tonumber(p[2] or "") if place then n.errands[p[1]] = { place = place, done = p[3] == "1" } end end)
		if f[7] then each(f[7], function(p) if #p >= 4 then table.insert(n.visits, { id = p[1], node = p[2], day = tonumber(p[3]) or 0, place = tonumber(p[4]) or 0 }) end end)
		else -- saved before the visits were kept: how each of them parted is known, but not on which day of the trip
			for id, o in n.outs do table.insert(n.visits, { id = id, node = if o.kind == "hurt" then "HURT" elseif o.node == "" then "MET" else o.node, day = 0, place = 0, at = o.day }) end
			table.sort(n.visits, function(a, b) return a.at < b.at or a.at == b.at and a.id < b.id end)
		end
		return n
	end
	local function keep()
		if not gen then return end
		local ok, why = api.save_set(BLOB, gen, encode())
		if not ok then log("deeds not kept: " .. tostring(why)) end
	end
	local function put_away()
		if lying and lying.h and api.exists(lying.h) then api.drop_thing(lying.h) end
		lying = nil
	end
	function M.sync()
		if not api.save_get then return end
		local g, text = api.save_get(BLOB)
		if type(g) ~= "number" then gen = nil return end
		if g == gen then return end
		put_away()
		gen, d, waiting = g, decode(text), nil
	end

	-- ---- who was at the camp, for the diary --------------------------------------------------------------------------------------------

	-- What the log of the diary calls them: 1 a camper, 2 a ranger, 5 a passer-by, 6 the police.
	local function sort_of(id: string): number return if string.find(id, "^r%d") then 2 elseif id == "cop" then 6 elseif string.find(id, "^g%d") then 1 else 5 end
	local function place_here(): number
		local c, best, best_d = api.camp(), 0, 1
		if not c or not c.x then return 0 end
		for i, p in api.places do
			local far = api.dist(c.x, c.y, 0, p[2], p[3], 0) / p[4]
			if far < best_d then best, best_d = i, far end
		end
		return best
	end
	local function trip_day(): number local s = api.st().diary return if s then s.nights + 1 else 1 end
	-- A visit has ended. id: "g01", "r12" (a ranger by number), "cop", "pass1", "mad"; node: where in their conversation, or a word in
	-- capitals of camp_life_visits; near: the place it was near, should the camp be at none.
	function M.visit(id: string, node: string, near: number?)
		if waiting and waiting.id == id then waiting = nil end
		local list, day, place = d.visits, trip_day(), place_here()
		for i = #list, 1, -1 do
			local v = list[i]
			if v.id == id and v.node == node and (v.day == day or node == "chat") then table.remove(list, i) end -- a word with who lives here: only the last one
		end
		table.insert(list, { id = id, node = node, day = day, place = if place > 0 then place else -(near or 0) })
		local officials, first = 0, 0
		for i = #list, 1, -1 do if sort_of(list[i].id) ~= 1 then officials += 1 first = i end end
		if officials > OFFICIALS then table.remove(list, first) end
		while #list > VISITS do table.remove(list, spare(list)) end
		keep()
	end
	-- Somebody is here and begins to speak. here(): whether they still stand there; when they don't and the talk was never ended, that is a visit too.
	function M.meet(id: string, here: () -> boolean, h: string, near: number?) waiting = { id = id, here = here, h = h, near = near } end
	local function tick_waiting()
		local w = waiting
		if not w or w.here() then return end
		waiting = nil
		local hurt = api.exists(w.h) and (try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", w.h, true) == true or api.rangers ~= nil and api.rangers.hurt_by_you(w.h))
		M.visit(w.id, if hurt then "HURT" else "IGNORED", w.near)
	end
	-- Does the diary tell more of a visit of that sort on that day than that there was one?
	function M.written(sort: number, day: number): boolean
		for _, v in d.visits do if v.day == day and sort_of(v.id) == sort then return true end end
		return false
	end

	function M.names(day: number): { string } -- the other campers who were there on that day
		local list = {}
		for _, v in d.visits do
			local name = if v.day == day and sort_of(v.id) == 1 then api.guest_name(v.id) else nil
			if name and not table.find(list, name) then table.insert(list, name) end
		end
		return list
	end

	-- ---- how they parted ------------------------------------------------------------------------------------------------------------

	local function out(id: string): any return d.outs[id] end
	M.out = out
	-- "new": never talked to the end; "again": they have something to tell you, now; "wait": not yet; "done": that was all; "never": they keep away.
	function M.state(id: string): string
		local o = out(id)
		if not o then return "new" end
		if o.more then
			local e = d.errands[id]
			return if o.kind == "errand" and not (e and e.done) or today() <= o.day then "wait" else "again"
		end
		return if o.kind == "angry" or o.kind == "steal" or o.kind == "attack" or o.kind == "hurt" then "never" else "done"
	end
	function M.mark(id: string, node: string, kind: string, more: boolean)
		d.outs[id] = { node = node, kind = kind, day = today(), more = more }
		if not more then d.errands[id] = nil end
		M.visit(id, if kind == "hurt" then "HURT" else node)
	end
	function M.forget(id: string) d.outs[id] = nil keep() end
	-- What people say about you just now: 1 good, -1 bad, 0 nothing.
	function M.mood(): number return if today() <= d.mood[2] then d.mood[1] else 0 end
	local function talked_of(good: number) d.mood = { good, today() + TALK_DAYS } end

	-- ---- what comes of it --------------------------------------------------------------------------------------------------------------

	local function said(text: string, ...: any) tell(string.format(tr(text), ...), 6) end
	local DO: { [string]: (any, string?) -> () } = {}
	function DO.money(c: any, sum: string?)
		local n = tonumber(sum) or 100
		local rest = api.give(n)
		if rest >= n then said("%s wollte dir $%d geben, aber du hast keinen Platz für mehr Geld.", c.name, n) else said("%s hat dir $%d gegeben.", c.name, n - rest) end
	end
	function DO.snacks(c: any, many: string?)
		local s, n = api.st(), tonumber(many) or 3
		s.snacks = math.min(api.snack_max or 10, s.snacks + n)
		api.keep()
		said("%s hat dir etwas zu essen dagelassen. Snacks: %d", c.name, s.snacks)
	end
	function DO.meal(c: any) api.heal(1) said("Ihr habt zusammen gegessen. Du bist satt und ausgeruht.") end
	DO["repair"] = function(c: any)
		local camp = api.camp()
		if camp and api.exists(camp.camper) then
			try("VEHICLE::SET_VEHICLE_FIXED", "h->", camp.camper)
			for i = 0, 7 do try("VEHICLE::SET_VEHICLE_TYRE_FIXED", "h,i32->", camp.camper, i) end
		end
		said("%s hat deinen Camper in Ordnung gebracht.", c.name)
	end
	function DO.gift(c: any) table.insert(d.gifts, { id = c.id, node = c.node, day = today() + 1, taken = false }) end
	function DO.place(c: any, which: string?)
		local i = tonumber(which)
		if i then api.go_place(i) else local new, j = api.tip({}) i = j if not new and j then api.go_place(j) end end
		if i and api.places[i] then said("%s hat dir %s auf der Karte markiert.", c.name, tr(api.places[i][1])) end
	end
	function DO.angry(c: any, sum: string?) -- some leave you money all the same, to be rid of you
		talked_of(-1)
		if tonumber(sum) then DO.money(c, sum) end
	end
	function DO.praise() talked_of(1) end
	function DO.steal(c: any, sum: string?) d.theft = { id = c.id, sum = tonumber(sum) or 150, day = today() } end
	function DO.ranger(c: any) if api.send then api.send("ranger") end end
	function DO.errand(c: any, which: string?)
		local i = tonumber(which)
		if not i then -- one of the five nearest
			local x, y = api.pos(api.me())
			local list = {}
			for k, p in api.places do local far = api.dist(x, y, 0, p[2], p[3], 0) if far > 250 then table.insert(list, { k, far }) end end
			table.sort(list, function(a, b) return a[2] < b[2] end)
			i = list[math.random(math.min(5, #list))][1]
		end
		d.errands[c.id] = { place = i, done = false }
		api.go_place(i)
		said("%s wartet darauf, dass du bei %s vorbeifährst.", c.name, tr(api.places[i :: number][1]))
	end
	function DO.pet(c: any, kind: string?) if api.give_pet and not api.give_pet(tonumber(kind) or 28) then said("Für ein Tier hast du gerade keinen Platz. %s nimmt es wieder mit.", c.name) end end
	-- c: id, name, node. False: that is not ours to do.
	function M.run(ends: string, c: any): boolean
		local f = string.split(ends, " ")
		local fn = DO[f[1]]
		if fn then
			fn(c, f[2])
			keep()
		end
		log(string.format("comes of it: %s (%s)", ends, c.id))
		return fn ~= nil
	end

	-- ---- what lies in the camp ------------------------------------------------------------------------------------------------------------

	local function told(g: any): any -- { its name, what is told of it }
		local n = api.guest_node and api.guest_node(g.id, g.node)
		return if n then n.gift else nil
	end
	local function word(g: any): string return string.split((api.guest_node(g.id, g.node)).ends, " ")[2] or "letter" end
	local function pick(line: any): string return if tr.german() then line[2] else line[1] end
	local function spot(c: any): (number, number, number) -- on a table, else on the ground
		for _, item in c.list do
			local top = (api.furn[item.f] or {}).top
			if top and item.obj and (item.up or 0) < 0.2 then return item.x + 0.12, item.y + 0.1, item.z + top end
		end
		local x, y = api.at_offset(c.camper, 3.2, 0.4, 0)
		return api.free_spot(x, y, 1)
	end
	local function lay()
		local c = api.camp()
		if not c then put_away() return end
		if lying then
			if lying.h then if not api.exists(lying.h) or lying.camp ~= c.camper then put_away() end return end
			if not lying.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", lying.m, false)
				lying.missed += 1
				if try("STREAMING::HAS_MODEL_LOADED", "u64->b", lying.m) == false and lying.missed < 40 then return end
				lying.asked = try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", lying.m, lying.x, lying.y, lying.z + 0.02, false) == 1
				return
			end
			for _, mission in { true, false } do
				local h = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", lying.x, lying.y, lying.z, 1.5, lying.m, 0, mission)
				if type(h) == "string" and h ~= NONE and api.exists(h) then
					lying.h = h
					try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
					try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
					try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
					log("laid down: " .. lying.gift.id .. " " .. lying.gift.node)
					return
				end
			end
			lying.missed += 1
			if lying.missed > 60 then lying.h, lying.gift.unseen = nil, true end -- it does not come: then it is only offered at its place
			return
		end
		for _, g in d.gifts do
			if g.taken or g.day > today() or not told(g) then continue end
			local x, y, z = spot(c)
			lying = { gift = g, camp = c.camper, m = vise.mm3_64("prop_am_" .. (THINGS[word(g)] or THINGS.letter)), x = x, y = y, z = z, asked = false, missed = 0 }
			return
		end
	end
	local function take(g: any)
		if g.taken then return end
		for i = #d.gifts, 1, -1 do local o = d.gifts[i] if o.taken and o.id == g.id and o.node == g.node then table.remove(d.gifts, i) end end -- the same once more
		g.taken = true
		put_away()
		keep()
		said("Mitgenommen: %s", pick(told(g)[1]))
	end
	function M.wants(at: any)
		local l = lying
		if not l or not l.asked then return end
		local g = l.gift
		at("gift", l.x, l.y, l.z, 1.7, "Ansehen", function()
			local text = told(g)
			api.window.book({ { pick(text[1]), pick(text[2]), "Mitnehmen", function() take(g) end } }, true)
		end, l.h)
	end

	-- ---- every tick ---------------------------------------------------------------------------------------------------------------------------

	function M.tick(dt: number)
		look_t += dt
		if look_t < 0.5 then return end
		look_t = 0
		M.sync()
		tick_waiting()
		lay()
		if d.theft and today() > d.theft.day and api.camp() and not api.busy() and not api.on_mission() then
			local t = d.theft
			d.theft = nil
			local sum = math.min(t.sum, math.max(0, api.bank(1e6)))
			local had = sum > 0 or api.st().snacks > 0
			if sum > 0 and api.pay(sum) then said("In der Nacht war jemand an deiner Kasse: $%d fehlen. %s ist längst über alle Berge.", sum, api.guest_name(t.id))
			elseif api.st().snacks > 0 then api.st().snacks = 0 api.keep() said("In der Nacht war jemand an deinem Kühlschrank. Die Snacks sind weg.") end
			if had then M.visit(t.id, "THEFT") else keep() end
		end
		local x, y = api.pos(api.me())
		for id, e in d.errands do
			local p = api.places[e.place]
			if not e.done and p and api.dist(x, y, 0, p[2], p[3], 0) < p[4] * 0.7 then
				e.done = true
				keep()
				said("Das wolltest du für %s erledigen. Beim nächsten Besuch kannst du davon erzählen.", api.guest_name(id))
			end
		end
	end
	function M.clear() put_away() d, gen, waiting = fresh(), nil, nil end

	-- ---- the diary ------------------------------------------------------------------------------------------------------------------------------

	local texts: any = nil -- only read once the diary is opened
	local function text_of(id: string, node: string): any
		if not texts then
			texts = table.clone(require("camp_life_visits"))
			for i = 1, texts.more do for who, t in MORE[i]() do texts[who] = t end end
		end
		return if texts[id] then texts[id][node] else nil
	end
	-- What the diary says about a visit.
	local function entry(v: any): string
		local sort, name, line = sort_of(v.id), "", nil
		if sort == 1 then
			name = api.guest_name(v.id)
			local node = v.node
			if node == "IGNORED" then
				local n = (v.day + string.byte(v.id, -1)) % 3 -- not always in the same words, but each visit always in its own
				if n > 0 then node ..= n + 1 end
			end
			line = text_of(v.id, node) or text_of("any", node) or text_of("any", "MET")
		elseif sort == 2 then
			local no = tonumber(string.sub(v.id, 2)) or 0
			local p = RANGERS[no]
			name = if p then p[1] else "?"
			line = p and text_of("r_" .. p[3], v.node) or text_of("rall", v.node) or text_of("rall", "IGNORED")
		else line = text_of(v.id, v.node) or text_of(v.id, "IGNORED") or text_of("pass1", "IGNORED") end
		local place = api.places[math.abs(v.place)]
		local when = if v.day < 1 then tr("Irgendwann unterwegs. ") elseif not place then string.format(tr("Tag %d. "), v.day)
			else string.format(tr(if v.place > 0 then "Tag %d, %s. " else "Tag %d, nahe %s. "), v.day, tr(place[1]))
		local text = pick(line)
		return when .. (if string.find(text, "{", 1, true) then (string.gsub(text, "{name}", name)) else text)
	end
	-- The little drawing on the page: it goes with the first visit on it.
	local function drawing(v: any): string
		local sort = sort_of(v.id)
		if sort ~= 1 then return if sort == 5 then "camper" else "stern" end
		local n = api.guest_node and api.guest_node(v.id, v.node)
		return ART[if n and n.ends then string.split(n.ends, " ")[1] else ""] or "feuer"
	end
	-- Who was here, what they wanted and what you did, the last one first, two to a page; and what you were given.
	function M.pages(): { any }
		local pages, got = {}, {}
		for i = #d.visits, 1, -2 do
			local v, w = d.visits[i], d.visits[i - 1]
			table.insert(pages, { "BEGEGNUNGEN", if w then entry(v) .. "\n\n" .. entry(w) else entry(v), art = drawing(v) } :: any)
		end
		for _, g in d.gifts do if g.taken and told(g) then table.insert(got, pick(told(g)[1])) end end
		for from = 1, #got, 7 do table.insert(pages, { "ANDENKEN", table.concat(got, "\n\n", from, math.min(from + 6, #got)) }) end
		return pages
	end
	M.test = { data = function(): any return d end, entry = entry, limits = { VISITS, OFFICIALS, SAVE_MAX }, encode = encode, decode = decode, lying = function(): any return lying end, things = THINGS } -- for the tests
	return M
end
