-- Immersive Camping: the guests. Other campers come by, alone or two together, and each of them is somebody: a name, a voice, a past and
-- stories (camp_life_guests_lines). They look round, ask whether they may sit down, tell their stories one after the other over
-- many visits, and know places. Who likes you asks to stay, and then belongs to the camp like your animals.
-- Who was here and what has been said is in vise.storage; who lives in the camp is in the story save.
local tr = require("camp_life_text")
local BLOB = "Camp Life Guests"
local STAY_MAX, STAY_DAYS = 2, { 6, 10 } -- people living in the camp, at the most; after so many days they move on
local HUSH, HUSH_STAY = { 25, 60 }, { 75, 170 } -- seconds between two things said unasked: by visitors, by those who live here
local PATIENCE, LONGEST = 130, 900 -- how long they stay when nothing happens, and in any case
local TWO, LIKES = 0.35, 6 -- how often two come together; how much somebody has to like you before they ask to stay
local LOST_M = 12 -- further away than this you are not listening
local NONE, NONE8 = string.rep("\0", 16), string.rep("\0", 8)

-- What they look like, by look: names from the game's own list, for women and men alike (a_f_, a_m_). x: of any age.
local MODELS: { [string]: { string } } = {
	camper = { "x_aa_camperrvpark_casual_mixed_mid_00", "x_aa_genpopcountryrural_casual_mixed_mid_00", "x_aa_touristdaywear_casual_mixed_mid_00", "x_aa_genpoprural_mixed_mixed_mid_00" },
	hiker = { "x_aa_hiker_casual_mixed_mid_00", "x_aa_hiker_casual_mixed_mid_00", "x_aa_touristdaywear_casual_mixed_mid_00" },
	hippie = { "x_aa_ruralhippie_casual_mixed_low_00" },
	city = { "x_aa_genpop_casual_mixed_mid_00", "x_aa_touristdaywear_mixed_mixed_mid_00", "x_aa_tourist_mixed_mixed_mid_00", "x_aa_genpopbasic_mixed_mixed_low_00" },
	fisher = { "x_aa_genpopfishing_casual_mixed_mid_00", "x_aa_genpopfishingrural_casual_mixed_mid_00", "x_kl_fishing_casual_mixed_mid_00", "x_ca_boatowner_casual_mixed_mid_00" },
	biker = { "x_aa_motorcycleclassic_casual_mixed_mid_00", "x_aa_motorcycleclassic_casual_mixed_mid_00", "x_aa_genpopcountryrural_casual_mixed_mid_00" },
}
local YOUNG: { [string]: { string } } = {
	camper = { "y_aa_genpop_casual_mixed_mid_00", "y_aa_touristgeneral_mixed_mixed_mid_00", "x_aa_camperrvpark_casual_mixed_mid_00" },
	hippie = { "x_aa_ruralhippie_casual_mixed_low_00", "y_aa_hipsterarty_casual_mixed_mid_00" },
	city = { "y_aa_genpop_casual_mixed_mid_00", "y_aa_hipsterarty_casual_mixed_mid_00", "y_aa_touristgeneral_mixed_mixed_mid_00", "y_kl_genpop_casual_mixed_mid_00" },
}
-- An old voice needs an old face, whatever they wear.
local OLD = { "o_aa_genpopruralretiree_mixed_mixed_mid_00", "o_aa_genpopretireecasual_mixed_mixed_mid_00", "o_ca_touristsnowbird_mixed_mixed_mid_00", "o_aa_retireebeachlocal_casual_mixed_mid_00" }
local ANY = { m = { "a_m_x_aa_camperrvpark_casual_mixed_mid_00", "a_m_x_aa_hiker_casual_mixed_mid_00", "a_m_x_aa_ruralhippie_casual_mixed_low_00" },
	f = { "a_f_x_aa_camperrvpark_casual_mixed_mid_00", "a_f_x_aa_hiker_casual_mixed_mid_00" } }

-- What is worth a look in the camp, by the number of the furniture: what they say about it, and how they stand there. The ways to
-- stand and sit are scenarios of the game, by name (VISE's scenario_catalog lists them, checked against this version).
local THINGS: { [number]: any } = {}
local function thing(art: string?, poses: { string }, list: { number }) for _, f in list do THINGS[f] = { art = art, poses = poses } end end
thing("fire", { "stand_armscrossed", "stand_wait", "stand_generic" }, { 1, 2, 3, 4 })
thing("music", { "stand_browse_armscrossed", "stand_inspect" }, { 37, 38, 39 })
thing(nil, { "stand_browse_armscrossed", "stand_inspect", "stand_generic" }, { 20, 21, 22, 40, 41, 42, 46, 47, 48, 49, 50, 51, 52, 53, 54, 63, 69, 70, 71, 74 })
local RV_POSES = { "stand_browse_armscrossed", "stand_wait", "stand_cellphone_camera" }
local ROOFS = { [18] = true, [58] = true }
local BELLS = { [87] = true, [88] = true, [90] = true }
-- What they can sit on: how high the seat is, and which of the game's ways of sitting goes with it. Everything faces its own -Y.
local SEATS: { [number]: any } = { [5] = { h = 0.46, clip = "armchair" }, [6] = { h = 0.47, clip = "chair@noback" }, [7] = { h = 0.36, back = 0.08, clip = "armchair" },
	[8] = { h = 0.45, clip = "chair" }, [9] = { h = 0.43, clip = "armchairplastic" }, [10] = { h = 0.45, clip = "armchair" } }
-- The clips of the game's own chairs. Where they can't be had, a scenario of the game: that one takes the middle of the person for
-- the height of the bench. Measured on 26 December: so much above the seat.
local CLIP = "ambient@scenarios@sit@%s@%s_a@average@base"
local ON_SEAT, ROOT_UP, STAND_UP, FOOT_UP = "sit_bench", 0.16, 1.0, 0.10 -- the last two: the middle and the ankle above the ground
local TALL, BENT = 0.80, 0.58 -- from the ankle to the hips: standing it is 0.88, sitting 0.53
local SETTLE_S, DRIFT_M = 0.6, 0.03 -- sitting so long, the place is fixed; put back only when the game has moved them further than that
-- The kinds of seat the game itself may have put on a chair.
local SITS = { "sit_chair", "sit_armchair", "sit_armchairplastic", "sit_chair_noback", "sit_beachchair", "sit_chairmuskoka", "sit_bench_noback", "sit_bench" }
local GROUND = "sit_ground"
local Clips = require("camp_life_clips")
local HIPS, FOOT = vise.joaat("SKEL_Pelvis"), vise.joaat("SKEL_L_Foot")
local FACE, FACE_AT = "TASK::TASK_TURN_PED_TO_FACE_ENTITY", "TASK::TASK_TURN_PED_TO_FACE_COORD"

-- VISE takes no file above 256 KB: the rest of the people are in more files, as many as T.more has.
local MORE = { function() return require("camp_life_guests_lines_2") end, function() return require("camp_life_guests_lines_3") end,
	function() return require("camp_life_guests_lines_4") end, function() return require("camp_life_guests_lines_5") end, function() return require("camp_life_guests_lines_6") end }

-- tools: what camp_life_company does for its visitors: make, making, walk, roam, delete, fade, let_go, dead, closest, real; pets: the
-- animals in the camp; official: somebody else is here to talk to you, a ranger, the police or a passer-by.
-- T: other lines, for the tests.
return function(api: any, tools: any, T: any?): any
	local M: any = { heads = false }
	local try, dist, log = api.try, api.dist, api.log
	if T == nil then
		local ok, got = pcall(require, "camp_life_guests_lines")
		if ok then T = got end
	end
	local people: { [string]: any } = {}
	local units: { any } = {} -- who comes together: { ids, talks }
	local crowd: { any } = {} -- everybody of ours who is in the world: { id, p, h, g, k, act, t, ... }
	local cur: any = nil -- the visit: { ids, talks, list, have, tries, t, pat, here, may_sit, ask, stay, ... }
	local stays: { any } = {} -- those who live in the camp, the same with day and days
	local clothes: { any } = {}
	local telling: any = nil -- who is in the middle of a story
	local gen: number? = nil
	local hush = 0

	local function lines_of(p: any, art: string): { any }
		local l = p.lines[art]
		return if type(l) == "table" then l else {}
	end
	if type(T) == "table" and type(T.people) == "table" then
		local paired: { [string]: boolean } = {}
		local all = table.clone(T.people)
		for i, name in if type(T.more) == "table" then T.more else {} do
			local ok, part = pcall(MORE[i])
			if ok and type(part) == "table" then for _, p in part do table.insert(all, p) end else log("guests: " .. tostring(name) .. " is missing") end
		end
		for _, p in all do if type(p) == "table" and type(p.id) == "string" and type(p.lines) == "table" and #lines_of(p, "hello") > 0 then people[p.id] = p end end
		for _, two in if type(T.pairs) == "table" then T.pairs else {} do
			if people[two.a] and people[two.b] then
				table.insert(units, { ids = { two.a, two.b }, talks = if type(two.talks) == "table" then two.talks else {} })
				paired[two.a], paired[two.b] = true, true
			end
		end
		for _, p in all do if type(p) == "table" and people[p.id] == p and not paired[p.id] then table.insert(units, { ids = { p.id }, talks = {} }) end end
		if log then log(string.format("guests: %d to come, alone or two together", #units)) end
	end

	-- ---- what is remembered ---------------------------------------------------------------------------------------------------

	-- A value in vise.storage may have 1024 parts at the most, tables and what is in them: so each person is one text there, and each
	-- kind of line about places or between two is one.
	local mem: any, dirty, flush_t = nil, false, 0
	local function said_text(l: any): string
		local out = {}
		for art, list in l do if #list > 0 then table.insert(out, art .. "=" .. table.concat(list, ".")) end end
		return table.concat(out, ",")
	end
	local function said_read(text: any): any
		local l = {}
		if type(text) == "string" then for art, list in string.gmatch(text, "([%w_]+)=([%d%.]+)") do
			l[art] = {}
			for n in string.gmatch(list, "%d+") do table.insert(l[art], tonumber(n)) end
		end end
		return l
	end
	-- n: visits; s: the story they tell next; like; k: you have talked; m: model; o: clothes; l: which lines they have said
	local function person_text(r: any): string
		return string.format("%d;%d;%d;%d;%s;%s;%s", r.n, r.s, math.round(r.like), if r.k then 1 else 0, r.m or "", if r.o then string.format("%d", r.o) else "", said_text(r.l))
	end
	local function person_read(text: any): any
		local f = string.split(if type(text) == "string" then text else "", ";")
		return { n = tonumber(f[1]) or 0, s = tonumber(f[2] or "") or 1, like = tonumber(f[3] or "") or 0, k = f[4] == "1", m = if f[5] and f[5] ~= "" then f[5] else nil,
			o = tonumber(f[6] or ""), l = said_read(f[7]) }
	end
	local function memory(): any -- p: the people; said: lines about places and between two; tips: places named lately; last: who came last
		if mem then return mem end
		local got = vise.storage.get("guests")
		if type(got) ~= "table" then got = {} end
		mem = { p = {}, said = said_read(got.said), tips = {}, last = {} }
		if type(got.p) == "table" then for id, text in got.p do mem.p[id] = person_read(text) end end
		for n in string.gmatch(tostring(got.tips), "%d+") do table.insert(mem.tips, tonumber(n)) end
		for id in string.gmatch(tostring(got.last or ""), "[^,]+") do table.insert(mem.last, id) end
		return mem
	end
	local function rec(id: string): any
		local all = memory().p
		if not all[id] then all[id] = person_read(nil) end
		return all[id]
	end
	local function flush()
		if not dirty then return end
		dirty = false
		local m = memory()
		local out: any = { p = {}, said = said_text(m.said), tips = table.concat(m.tips, ","), last = table.concat(m.last, ",") }
		for id, r in m.p do out.p[id] = person_text(r) end
		local ok, took = pcall(vise.storage.set, "guests", out)
		if not (ok and took ~= false) then log("the guests' memory was not kept: " .. tostring(took)) end
	end
	-- Which of n lines is next: one that was not said yet. When all of them were, it starts over, but not with the one said last.
	-- As long as some of them have a sound, the others are not used.
	local function choose(said: { number }, n: number, name_of: (number) -> string): number
		local can, free = {}, {}
		for i = 1, n do if api.voice.sounds(name_of(i)) then table.insert(can, i) end end
		if #can == 0 then for i = 1, n do table.insert(can, i) end end
		for _, i in can do if not table.find(said, i) then table.insert(free, i) end end
		if #free == 0 then
			local last = said[#said]
			table.clear(said)
			for _, i in can do if i ~= last or #can == 1 then table.insert(free, i) end end
		end
		local i = free[math.random(#free)]
		table.insert(said, i)
		dirty = true
		return i
	end
	local function said_of(all: any, key: string): { number }
		if not all[key] then all[key] = {} end
		return all[key]
	end
	local function like(g: any, n: number)
		for _, id in g.ids do local r = rec(id) r.like = math.clamp(r.like + n, 0, 40) end
		dirty = true
	end
	local function today(): number
		local y, m, d = try("CLOCK::GET_CLOCK_YEAR", "->i32"), try("CLOCK::GET_CLOCK_MONTH", "->i32"), try("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32")
		return if y and m and d then (y * 12 + m) * 31 + d else 0
	end

	-- ---- who comes, and what they look like -------------------------------------------------------------------------------------

	local function lives_here(id: string): boolean
		for _, g in stays do if table.find(g.ids, id) then return true end end
		return false
	end
	local function visits(u: any): number local r = memory().p[u.ids[1]] return if r then r.n else 0 end
	-- Whose turn it is: one of those who were here least often; when it starts over, not one of the last few again. nil: there is
	-- nobody, then the old visitors come.
	function M.pick(): any
		local can, low, last = {}, math.huge, memory().last
		for _, u in units do
			local free = true
			for _, id in u.ids do if lives_here(id) then free = false end end
			if free then low = math.min(low, visits(u)) table.insert(can, u) end
		end
		for _, late in { false, true } do
			local ones, twos = {}, {}
			for _, u in can do
				if visits(u) == low and (late or not table.find(last, u.ids[1])) then table.insert(if #u.ids > 1 then twos else ones, u) end
			end
			if #ones + #twos > 0 then
				local from = if #ones == 0 or #twos > 0 and math.random() < TWO then twos else ones
				return from[math.random(#from)]
			end
		end
		return nil
	end
	-- Always the same one for the same person, and another one than their partner's.
	function M.model(id: string, other: string?): string
		local r, p = rec(id), people[id]
		if r.m and tools.real(r.m) then return r.m end
		local sex, can = if p.sex == "f" then "f" else "m", {}
		local list = if p.age == "old" then OLD elseif p.age == "young" then YOUNG[p.look] or MODELS[p.look] else MODELS[p.look]
		for _, name in list or {} do
			local full = "a_" .. sex .. "_" .. name
			if full ~= other and tools.real(full) then table.insert(can, full) end
		end
		if #can == 0 then for _, full in ANY[sex] do if tools.real(full) then table.insert(can, full) end end end
		if #can == 0 then can = ANY[sex] end
		local n = 0
		for i = 1, #id do n = (n * 31 + string.byte(id, i)) % 1000003 end
		r.m = can[n % #can + 1]
		dirty = true
		return r.m
	end
	local function clothe(b: any)
		local r = rec(b.id)
		local wears = try("PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", b.h)
		if type(wears) ~= "number" or wears == 0 then return end
		if not r.o then r.o, dirty = wears, true return end
		if r.o == wears then return end
		local ok, req = pcall(api.N, "VISE::_REQUEST_MODEL_OUTFIT", "u64,u32->h", vise.mm3_64(r.m), r.o)
		if ok and type(req) == "string" and req ~= NONE then table.insert(clothes, { h = b.h, req = req, t = 0 }) else r.o, dirty = wears, true end
	end
	local function tick_clothes(dt: number)
		for i = #clothes, 1, -1 do
			local c = clothes[i]
			c.t += dt
			local ready = try("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", c.req) == true
			if not ready and c.t < 8 then continue end
			table.remove(clothes, i)
			if ready and api.exists(c.h) then try("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", c.h, c.req, false) end
			try("MISC::_RELEASE_OUTFIT_REQUEST", "h->", c.req)
		end
	end

	local function party(ids: { string }, talks: any): any
		return { ids = ids, talks = talks, list = {}, have = {}, tries = {}, t = 0, pat = PATIENCE, tales = 0 }
	end
	local function add(g: any, k: number, h: string, what: string): any
		local b = { id = g.ids[k], p = people[g.ids[k]], h = h, g = g, k = k, act = what, t = 0, noted = {} }
		g.have[k] = b
		table.insert(g.list, b)
		table.insert(crowd, b)
		clothe(b)
		return b
	end
	local function drop(b: any) -- not ours any more, or not there any more
		local i, j = table.find(crowd, b), table.find(b.g.list, b)
		if i then table.remove(crowd, i) end
		if j then table.remove(b.g.list, j) end
		b.out = true
	end
	local function alive(b: any): boolean return not b.out and api.exists(b.h) end
	-- The visit of these people begins: the first one is there, h.
	function M.begin(unit: any, h: string): any
		cur = party(unit.ids, unit.talks)
		add(cur, 1, h, "come")
		return cur
	end
	-- Who is still missing comes from where you don't look.
	local function fill(g: any)
		local c = api.camp()
		if not c or tools.making() then return end
		for k, id in g.ids do
			if g.have[k] or (g.tries[k] or 0) >= 8 then continue end
			local mate, x, y, z = g.list[1], nil, nil, nil
			if mate and mate.act == "come" then
				x, y, z = api.pos(mate.h)
				x, z = x + 1.2, z - 1
			elseif g.stay and not g.tries[k] then x, y, z = api.free_spot(c.x, c.y, 3 + k) end
			if not (x and y and z and api.unseen(x, y, z)) then x, y, z = api.hidden_spot(c.x, c.y, c.floor, 16, 45) end
			if not (x and y and z) then return end
			g.tries[k] = (g.tries[k] or 0) + 1
			tools.make(M.model(id, if mate then rec(mate.id).m else nil), x, y, z + 0.5, 0, function(h: string?, seen: boolean?)
				if not h then if seen then g.tries[k] -= 1 end return end
				if g.gone or not api.camp() or g.have[k] or not (g == cur or table.find(stays, g)) then tools.delete(h) return end
				add(g, k, h, if mate and alive(mate) and mate.act == "come" then "come" else "idle")
				log("guest: " .. id .. " is here too")
			end)
			return
		end
	end

	-- ---- where they stand and what they do ---------------------------------------------------------------------------------------

	local function apart(h: string): number
		local x, y, z = api.pos(h)
		local px, py, pz = api.pos(api.me())
		return dist(x, y, z, px, py, pz)
	end
	-- You have no time to listen: a mission, the police, a menu, a car, a ranger at the camp, a workout.
	local function loud(): boolean
		if api.on_mission() or api.wanted() or api.busy() or api.current_vehicle() ~= nil then return true end
		if tools.official() or api.others and api.others() then return true end
		local c, x, y = api.camp(), api.pos(api.me())
		if c then for _, item in c.list do if BELLS[item.f] and item.obj and dist(x, y, 0, item.x, item.y, 0) < 1.2 then return true end end end
		return false
	end
	local function raining(): boolean
		local r = try("MISC::GET_RAIN_LEVEL", "->f32")
		return type(r) == "number" and r > 0.15
	end
	local function fire(c: any): any -- else the middle of the camp
		for _, item in c.list do if item.f <= 4 and item.obj then return item end end
		local x, y = api.at_offset(c.camper, 5.2, 0.6, 0)
		return { x = x, y = y, z = c.floor }
	end
	-- Is the radio on? What they say about music is about music that plays.
	local function plays(item: any): boolean return try("AUDIO::_IS_ENTITY_AUDIO_EMITTER_ENABLED", "h->b", item.obj) == true end
	local function things(c: any): { any }
		local list = {}
		for _, item in c.list do
			local t = THINGS[item.f]
			if not t or not item.obj then continue end
			table.insert(list, { key = item, x = item.x, y = item.y, z = item.z, art = if t.art ~= "music" or plays(item) then t.art else nil, poses = t.poses })
		end
		local x, y = api.at_offset(c.camper, 3.0, -2.5 + math.random() * 5, 0)
		table.insert(list, { key = "rv", x = c.x, y = c.y, z = c.floor + 1, art = "rv", poses = RV_POSES, by = { x, y } })
		for _, pet in tools.pets() do
			local px, py, pz = api.pos(pet)
			table.insert(list, { key = pet, h = pet, x = px, y = py, z = pz, art = "dog", poses = {} })
		end
		return list
	end
	local function there(art: string): boolean
		local c = api.camp()
		if c then for _, s in things(c) do if s.art == art then return true end end end
		return false
	end
	local function seated(b: any): boolean return b.act == "sit" or b.act == "down" or b.act == "up" end

	-- Turning only the head. What the game wants in that command is not proven, so it is off until it was tried in the game.
	local function head(b: any, who: string)
		if M.heads then try("TASK::TASK_LOOK_AT_ENTITY", "h,h,i32,b,i32,u64->", b.h, who, 6000, false, 0, 0) end
	end
	-- Whoever speaks looks at the one they speak to and stops what they were doing. Who sits stays seated.
	local function face(b: any, who: string)
		if not alive(b) or not api.exists(who) then return end
		head(b, who)
		if seated(b) then return end
		b.act, b.t = "talk", 3
		try(FACE, "h,h,i32,f32,f32,f32->", b.h, who, -1, 0, 0, 0)
	end
	local function pose(b: any, name: string, at_once: boolean?) -- at_once: without the game's four seconds of getting ready
		try("TASK::TASK_START_SCENARIO_IN_PLACE_HASH", "h,u32,i32,b,u32,f32,b->", b.h, vise.joaat(name), -1, not at_once, 0, b.turn or api.heading(b.h), false)
	end
	local function go(b: any, s: any, nth: number)
		local x, y, z = api.free_spot(if s.by then s.by[1] else s.x, if s.by then s.by[2] else s.y, nth)
		b.act, b.t, b.x, b.y, b.spot = "walk", 18, x, y, s
		tools.walk(b.h, x, y, z, 1.0)
	end
	local function arrived(b: any): boolean
		local x, y = api.pos(b.h)
		return dist(x, y, 0, b.x, b.y, 0) < 0.9
	end

	-- ---- sitting down ------------------------------------------------------------------------------------------------------------

	-- How high the hips are above the ground: about a metre standing, half of that on a chair. nil: the game does not say.
	local function bone(b: any, name: number): (number?, number?, number?)
		local i = try("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", b.h, name)
		if type(i) ~= "number" or i < 0 then return nil end
		local ok, x, y, z = pcall(api.N, "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", b.h, i)
		if not ok or type(z) ~= "number" or z == 0 then return nil end
		return x, y, z
	end
	local function height(b: any, name: number): number? return (select(3, bone(b, name))) end
	local function hips(b: any): number?
		local z = height(b, HIPS)
		return if z and b.low then z - b.low else nil
	end
	-- Do they sit? The game says "no scenario" about people it has just put into one, so it is the height that tells.
	local function low(b: any): boolean
		if b.chair then
			local foot, hip = height(b, FOOT), height(b, HIPS)
			if foot and hip then return hip - foot < 0.68 end
		end
		local hip = hips(b)
		if hip == nil then return b.n > 4 or b.act == "sit" end
		return if b.seat then hip > 0.25 and hip < 0.85 else hip < 0.6
	end
	local function held(b: any, on: boolean) -- on a chair nothing pushes them off it, nor they the chair away
		try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", b.h, not on, not on, false)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", b.h, on)
	end
	local function off_chair(b: any) -- at once, whatever happened: in front of it, on their own feet
		local c = b.chair
		b.chair = nil
		if not c or not api.exists(b.h) then return end
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", b.h, c.x, c.y, c.z + STAND_UP, false, false, false, 0.0)
		held(b, false)
	end
	local function seat_free(item: any, b: any): boolean
		if not item.obj or item.unwanted or not api.exists(item.obj) then return false end
		for _, o in crowd do if o ~= b and o.seat and o.seat.item == item then return false end end
		local x, y = api.pos(api.me())
		if dist(x, y, 0, item.x, item.y, 0) < 0.9 then return false end
		local p = tools.closest(item.x, item.y, item.z + 0.5, 0.7)
		return p == nil or p == b.h
	end
	local function find_seat(b: any): any -- the one closest to the fire
		local c = api.camp()
		local f, best, best_d = fire(c), nil, 9
		for _, item in c.list do
			if not SEATS[item.f] then continue end
			local d = dist(item.x, item.y, 0, f.x, f.y, 0)
			if d < best_d and seat_free(item, b) then best, best_d = item, d end
		end
		return best
	end
	local function to_ground(b: any)
		local f = fire(api.camp())
		local x, y, z = api.free_spot(f.x, f.y, 1 + math.random(5))
		b.seat, b.low = nil, z
		b.act, b.t, b.x, b.y, b.spot = "toground", 18, x, y, { x = f.x, y = f.y, z = f.z, poses = {} }
		tools.walk(b.h, x, y, z, 1.0)
	end
	local function sit_down(b: any)
		local item = if b.no_chair then nil else find_seat(b)
		if not item then to_ground(b) return end
		b.seat, b.low, b.spot = { item = item, obj = item.obj, x = item.x, y = item.y }, item.z, nil
		b.x, b.y = item.x + math.sin(item.h) * 0.8, item.y - math.cos(item.h) * 0.8
		b.act, b.t = "toseat", 18
		tools.walk(b.h, b.x, b.y, item.z, 1.0)
	end
	-- The place to sit that the game itself has on that chair, when it has one and nobody is on it.
	local function point_of(item: any): string?
		for _, name in SITS do
			local p = try("TASK::FIND_SCENARIO_OF_TYPE_HASH", "v3,u32,f32,b,b->h", item.x, item.y, item.z + 0.4, vise.joaat(name), 0.9, false, false)
			if type(p) == "string" and #p == 16 and string.sub(p, 1, 8) ~= NONE8 and try("TASK::DOES_SCENARIO_POINT_EXIST", "h->b", p) == true
				and try("TASK::_IS_SCENARIO_OCCUPIED", "h,b->b", p, false) ~= true then return p end
		end
		return nil
	end
	-- 1: the game's own place on the chair; 2: the game's way of sitting, put on the chair by us; 3: on the ground.
	local function try_seat(b: any, way: number)
		local item = b.seat.item
		b.act, b.n, b.ok = "down", 0, 0
		if way == 1 then
			local p = point_of(item)
			if p then
				b.way = 1
				try("TASK::TASK_USE_SCENARIO_POINT", "h,h,i32,i32,b,b,u32,b,f32,b,b->", b.h, p, 0, -1, true, false, 0, false, -1.0, false, false)
				return
			end
			way = 2
		end
		if way == 2 then
			b.way = 2
			local s, turn = SEATS[item.f], item.h + math.pi
			local back = s.back or 0
			local _, _, feet = api.pos(b.h)
			-- in front of it, and k = 1 on it; how far on the way, the knees say (M.frame)
			b.chair = { x = b.x, y = b.y, z = feet - STAND_UP, sx = item.x + math.sin(turn) * back, sy = item.y - math.cos(turn) * back, sz = item.z + s.h + ROOT_UP, k = 0 }
			try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", b.h, false, false)
			held(b, true)
			try("ENTITY::SET_ENTITY_HEADING", "h,f32->", b.h, turn)
			b.turn, b.again = turn, 0
			b.clip = string.format(CLIP, s.clip, if try("PED::IS_PED_MALE", "h->b", b.h) == false then "female" else "male")
			return
		end
		log(b.id .. " can't sit on that chair, so on the ground")
		b.no_chair = true
		to_ground(b)
	end
	local function take_seat(b: any)
		if b.tried ~= b.clip and Clips.play(b.h, b.clip, "base", { loop = true, blend_in = 0.8, blend_out = 0.8, seated = true }) ~= "unavailable" then b.tried = b.clip return end
		b.tried = nil -- the second time the other way
		pose(b, ON_SEAT, true)
	end
	local function up_again(b: any)
		if b.chair then Clips.stop(b.h) end
		try("TASK::CLEAR_PED_TASKS", "h,b,b->", b.h, true, false)
	end
	-- Up from the seat, then what comes next; at once for who stands.
	local function rise(b: any, after: () -> ())
		if b.act == "up" then b.after = after return end
		local sat = b.act == "sit" or b.act == "down"
		b.seat, b.turn = nil, nil
		if not sat then after() return end
		up_again(b)
		b.act, b.n, b.after = "up", 0, after
	end
	local function still_there(b: any): boolean -- the chair, at its place
		local s, c = b.seat, api.camp()
		return s == nil or c ~= nil and s.item.obj == s.obj and table.find(c.list, s.item) ~= nil and math.abs(s.item.x - s.x) + math.abs(s.item.y - s.y) < 0.15
	end

	-- ---- speaking -------------------------------------------------------------------------------------------------------------------

	local function entry(b: any, name: string, line: any): any return api.voice.entry(b.h, if b.p.sex == "f" then "f" else "m", name, line) end
	local function has(b: any, art: string): boolean return #lines_of(b.p, art) > 0 end
	local function spoke(b: any)
		local span = if b.g.stay then HUSH_STAY else HUSH
		hush = span[1] + math.random() * (span[2] - span[1])
	end
	-- b says one of their lines of that kind, to you, or to the thing they are looking at. False: they have none.
	local function say(b: any, art: string, done: ((boolean) -> ())?): boolean
		local list = lines_of(b.p, art)
		if #list == 0 or not alive(b) then
			if done then done(false) end
			return false
		end
		local i = choose(said_of(rec(b.id).l, art), #list, function(n: number): string return b.id .. "_" .. art .. "_" .. n end)
		local e = entry(b, b.id .. "_" .. art .. "_" .. i, list[i])
		if b.act == "look" and b.spot and b.spot.art == art then b.t = math.max(b.t, e.s + 3) else e.start = function() face(b, api.me()) end end
		api.voice.tell({ e }, done)
		spoke(b)
		return true
	end
	-- A whole story, part by part: the next one they have not told you. It counts once you have heard it to the end.
	local function tell_story(b: any): boolean
		local list = b.p.stories
		if type(list) ~= "table" or #list == 0 or not alive(b) then return false end
		local r = rec(b.id)
		if r.s > #list or r.s < 1 then r.s = 1 end
		local no = r.s
		local parts, from = list[no], if b.part and b.part[1] == no then b.part[2] else 1
		local out = {}
		for i = from, #parts do
			local e = entry(b, b.id .. "_story_" .. no .. "_" .. i, parts[i])
			e.start = function() b.part = { no, i } face(b, api.me()) end
			table.insert(out, e)
		end
		if #out == 0 then return false end
		api.voice.tell(out, function(whole: boolean)
			if telling == b then telling = nil end
			spoke(b)
			if not whole then return end
			b.part, r.s = nil, no + 1
			b.g.tales += 1
			b.g.pat = math.max(b.g.pat, 90)
			like(b.g, 2)
			log(b.id .. " has told story " .. no)
		end)
		telling = b
		return true
	end
	-- They know a place: the way to it is set, and what they say is about that place. When you know them all, they may still rave
	-- about one of those.
	local function tell_place(b: any)
		local tips = memory().tips
		local new, i = api.tip(tips)
		local art = if new then "place_any" else "place_none"
		local list = if type(T) == "table" and type(T[art]) == "table" then T[art] else {}
		local own = if i and type(T) == "table" and type(T.places) == "table" then T.places[tostring(i)] else nil
		local function voiced(kind: string, n: number): boolean
			for k = 1, n do if api.voice.sounds(b.id .. "_" .. kind .. "_" .. k) then return true end end
			return false
		end
		if type(own) == "table" and #own > 0 and (voiced("place_" .. i, #own) or not voiced(art, #list)) and (new or #list == 0 or math.random() < 0.6) then
			art, list = "place_" .. i, own
			if not new then api.go_place(i) end
		end
		if i and art ~= "place_none" then
			table.insert(tips, i)
			while #tips > 5 do table.remove(tips, 1) end
			dirty = true
		end
		if #list == 0 then return end
		local no = choose(said_of(memory().said, art), #list, function(n: number): string return b.id .. "_" .. art .. "_" .. n end)
		local e = entry(b, b.id .. "_" .. art .. "_" .. no, list[no])
		e.start = function() face(b, api.me()) end
		api.voice.tell({ e })
		spoke(b)
	end
	local CHATS = { look = true, talk = true, stroll = true, sit = true, idle = true } -- not on the way somewhere
	-- Two talk with each other, looking at each other.
	local function talk_two(g: any): boolean
		local a, b = g.have[1], g.have[2]
		if #g.talks == 0 or not a or not b or not alive(a) or not alive(b) or not CHATS[a.act] or not CHATS[b.act] then return false end
		local ax, ay = api.pos(a.h)
		local bx, by = api.pos(b.h)
		if dist(ax, ay, 0, bx, by, 0) > 4.5 then
			if not seated(a) and not seated(b) then go(b, { key = a.id, h = a.h, x = ax, y = ay, z = 0, poses = {} }, 1) end
			return false
		end
		local key = a.id .. "_" .. b.id
		local no = choose(said_of(memory().said, key), #g.talks, function(n: number): string return key .. "_talk_" .. n .. "_1" end)
		local out = {}
		for i, l in g.talks[no] do
			local who, other = if l[1] == 2 then b else a, if l[1] == 2 then a else b
			local e = entry(who, key .. "_talk_" .. no .. "_" .. i, { l[2], l[3] })
			e.start = function() face(who, other.h) face(other, who.h) end
			table.insert(out, e)
		end
		if #out == 0 then return false end
		api.voice.tell(out)
		spoke(a)
		return true
	end

	-- ---- what they do by themselves ---------------------------------------------------------------------------------------------------

	local function ask(g: any, b: any, what: string): boolean
		if not say(b, what) then return false end
		g.ask = { what = what, t = 45, b = b }
		g.pat = math.max(g.pat, 60)
		return true
	end
	local function living(): number
		local n = 0
		for _, g in stays do n += #g.ids end
		return n
	end
	-- Once in a visit, when there is room, and more likely when they know you already.
	local function wants_to_stay(g: any, b: any): boolean
		if g.asked or g.t < 90 or g.tales < 1 or #g.list < #g.ids or living() + #g.ids > STAY_MAX then return false end
		if not (has(b, "join") and has(b, "camp")) or rec(b.id).like < LIKES then return false end
		g.asked = true
		return math.random() < (if rec(b.id).n > 1 then 0.8 else 0.45)
	end
	local function remark(b: any): boolean
		local can = {}
		local hour = api.hour()
		for art, on in { rain = raining(), night = (hour >= 21 or hour < 5) and not raining(), fire = there("fire"), music = there("music"), dog = there("dog"), rv = true } do
			if on and has(b, art) and not b.noted[art] then table.insert(can, art) end
		end
		if #can == 0 then
			if b.g.stay then table.clear(b.noted) end
			return false
		end
		local art = if b.spot and table.find(can, b.spot.art) then b.spot.art else can[math.random(#can)]
		b.noted[art] = true
		return say(b, art)
	end
	local function unasked(g: any): boolean
		local near = {}
		for _, b in g.list do if alive(b) and CHATS[b.act] and apart(b.h) < LOST_M then table.insert(near, b) end end
		if #near == 0 or g.ask then return false end
		local b = near[math.random(#near)]
		if not g.stay then
			if wants_to_stay(g, b) and ask(g, b, "join") then return true end
			if g.may_sit == nil and g.t > 15 and find_seat(b) and ask(g, b, "sit") then return true end
		end
		if #g.list == 2 and #g.talks > 0 and math.random() < (if g.chatted then 0.3 else 0.8) then
			if talk_two(g) then g.chatted = true return true end
			g.late = (g.late or 0) + 1
			if g.late % 7 ~= 0 and not g.chatted then hush = 4 return true end -- one of them is still on the way: in a moment
		end
		if g.stay and math.random() < 0.65 and say(b, "camp") then return true end
		if b.act == "sit" and (g.stay or g.tales < 4) and math.random() < (if g.stay then 0.4 else 0.8) and tell_story(b) then return true end
		return remark(b)
	end
	local function speak_up()
		if hush > 0 or api.voice.busy() or not api.camp() or loud() then return end
		if cur and cur.here and not cur.bye and unasked(cur) then return end
		for _, g in stays do if not g.bye and unasked(g) then return end end
		hush = 6 -- nobody has anything to say just now
	end

	-- What comes next for who has just finished something.
	local function onward(b: any)
		local c, g = api.camp(), b.g
		if not c then return end
		if b.rested then b.rested = nil -- has only just got up
		elseif g.may_sit and not b.stands and (not g.stay or math.random() < 0.4) then sit_down(b) return end
		local lead = g.have[1]
		if lead and lead ~= b and alive(lead) and lead.spot and lead.act ~= "come" and math.random() < 0.7 then go(b, lead.spot, 2 + math.random(2)) return end
		if raining() then
			for _, item in c.list do if ROOFS[item.f] and item.obj and b.last ~= item then
				b.last = item
				go(b, { key = item, x = item.x, y = item.y, z = item.z, poses = { "stand_wait", "stand_armscrossed" } }, b.k)
				return
			end end
		end
		if math.random() < 0.15 then
			local f = fire(c)
			b.act, b.t, b.spot = "stroll", 12 + math.random() * 10, nil
			tools.roam(b.h, f.x, f.y, f.z, 5.0)
			return
		end
		local all, best = things(c), {}
		for _, s in all do if s.art then table.insert(best, s) end end
		local from, s = if #best > 1 and math.random() < 0.65 then best else all, nil
		for _ = 1, 6 do
			s = from[math.random(#from)]
			if s.key ~= b.last then break end
		end
		b.last = s.key
		go(b, s, math.random(3))
	end
	local function look(b: any)
		local s = b.spot
		b.act, b.t, b.pose = "look", 9 + math.random() * 14, 1.6
		if s.h then if api.exists(s.h) then try(FACE, "h,h,i32,f32,f32,f32->", b.h, s.h, 2000, 0, 0, 0) end
		else try(FACE_AT, "h,v3,i32->", b.h, s.x, s.y, s.z, 2000) end
	end
	local function on_seat(b: any)
		local g = b.g
		b.act, b.t, b.idle = "sit", 60 + math.random() * 150, 0
		log(string.format("%s sits, %s", b.id, if b.seat then "on a chair, way " .. b.way else "on the ground"))
		if g.stay or g.sat then return end
		g.sat = true
		g.pat = math.max(g.pat, 210)
		like(g, 2)
		if b.seat then b.glad = 20 end -- so long there is a word about it, once nobody else is speaking
	end

	local STEP: { [string]: (any, number) -> () } = {}
	function STEP.idle(b: any) onward(b) end
	function STEP.talk(b: any)
		local who, a, o = api.voice.who(), b.g.have[1], b.g.have[2]
		if api.busy() or who == b.h or who ~= nil and a and o and (who == a.h or who == o.h) then b.t = 2 + math.random() * 2 end
		if b.t <= 0 then b.act = "idle" end -- and looks away again
	end
	function STEP.walk(b: any) if arrived(b) or b.t <= 0 then look(b) end end
	function STEP.look(b: any, dt: number)
		if b.pose then
			b.pose -= dt
			if b.pose <= 0 then
				b.pose = nil
				local p = b.spot.poses
				if #p > 0 and api.voice.who() ~= b.h then b.turn = nil pose(b, p[math.random(#p)]) end
			end
		end
		if b.t <= 0 then b.act = "idle" end
	end
	function STEP.stroll(b: any) if b.t <= 0 then b.act = "idle" end end
	function STEP.toseat(b: any)
		if not still_there(b) or not seat_free(b.seat.item, b) then b.seat = nil b.act = "idle" return end
		if arrived(b) or b.t <= 0 then
			local x, y = api.pos(b.h)
			if dist(x, y, 0, b.x, b.y, 0) > 3 then try_seat(b, 3) else try_seat(b, 1) end
		end
	end
	function STEP.toground(b: any)
		if not arrived(b) and b.t > 0 then return end
		local x, y = api.pos(b.h)
		b.turn = math.atan2(-(b.spot.x - x), b.spot.y - y) -- to the fire
		try(FACE_AT, "h,v3,i32->", b.h, b.spot.x, b.spot.y, b.spot.z, 1500)
		b.act, b.t = "turn", 1.5
	end
	function STEP.turn(b: any)
		if b.t > 0 then return end
		b.act, b.n, b.ok, b.way = "down", 0, 0, 3
		pose(b, GROUND)
	end
	function STEP.down(b: any, dt: number)
		if not still_there(b) then rise(b, function() b.act = "idle" end) return end
		b.n += dt
		local x, y = api.pos(b.h)
		local at = b.seat == nil or dist(x, y, 0, b.seat.x, b.seat.y, 0) < 0.8
		b.ok = if at and low(b) and (not b.chair or b.chair.k > 0.9) then b.ok + dt else 0
		if b.way == 2 and b.ok == 0 and b.n > (b.again or 0) then -- the game does not take it in the moment the last task ends
			b.again = b.n + 6 -- it takes its time: asked again too soon, they never sit
			take_seat(b)
		end
		if b.ok >= 1 then on_seat(b) return end
		if b.n < (if b.way == 2 then 18 else 8) then return end
		if b.way == 3 then -- not even that: they stand by the fire
			log(b.id .. " stays standing")
			b.stands = true
			rise(b, function() look(b) end)
			return
		end
		up_again(b)
		off_chair(b)
		try_seat(b, b.way + 1)
	end
	function STEP.sit(b: any, dt: number)
		if b.glad then
			b.glad -= dt
			if b.glad <= 0 then b.glad = nil elseif not loud() and not api.voice.busy() and apart(b.h) < LOST_M then b.glad = nil say(b, "sat") end
		end
		b.idle = if low(b) then 0 else b.idle + dt
		if b.chair and b.idle > 0.4 and not b.redone then -- the game lets them get up after a while: down again
			b.redone = true
			take_seat(b)
		elseif b.idle == 0 then b.redone = nil end
		if b.idle > 4 then off_chair(b) b.seat = nil b.act = "idle" return end -- got up without us
		if not still_there(b) or b.g.stay and b.t <= 0 and api.voice.who() ~= b.h then rise(b, function() b.rested = b.g.stay end) end
	end
	function STEP.up(b: any, dt: number)
		b.n += dt
		if b.chair then -- forward and up, out of the chair, and only then on their own feet
			if b.chair.k > 0.05 and b.n < 4 then return end
			off_chair(b)
		end
		local hip = hips(b)
		local stands = hip == nil or hip > 0.75
		if b.n < 1 or not stands and b.n < 5 then return end
		if not stands then try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", b.h, false, false) end
		local fn = b.after
		b.act, b.after = "idle", nil
		if fn then fn() end
	end
	-- On the way out, until you don't see them any more.
	function STEP.off(b: any, dt: number)
		b.n += dt
		if b.n < 12 then return end
		local x, y, z = api.pos(b.h)
		if api.unseen(x, y, z) or b.n > 240 then tools.delete(b.h) drop(b) return end
		if b.n > b.more then
			b.more = b.n + 25
			local px, py = api.pos(api.me())
			local d = math.max(1, dist(x, y, 0, px, py, 0))
			tools.walk(b.h, x + (x - px) / d * 60, y + (y - py) / d * 60, z, 1.0)
		end
	end

	-- ---- coming, leaving, staying ------------------------------------------------------------------------------------------------------

	api.guest_sits = function(h: string): boolean
		for _, b in crowd do if b.h == h then return seated(b) end end
		return false
	end
	-- With every picture: who has a chair. The clip bends the knees where the person stands; the person comes down and back into the
	-- chair just as far as the hips have come closer to the feet, and forward and up again the same way. It only ever goes one way,
	-- and once they sit the place is fixed: followed all the time, every small move of the legs moved the whole body.
	function M.frame(dt: number)
		for _, b in crowd do
			local c = b.chair
			if not c or not api.exists(b.h) then continue end
			local x, y, z = api.pos(b.h)
			local up = b.act == "up"
			if up then c.fixed, c.calm = nil, 0 end
			if c.fixed then
				local f = c.fixed
				if dist(x, y, z, f[1], f[2], f[3]) > DRIFT_M then try("ENTITY::_SET_ENTITY_COORDS_NO_OFFSET_DEFERRED", "h,v3,b,b,b,f32->", b.h, f[1], f[2], f[3], true, true, true, 0.0) end
				continue
			end
			local foot, hx, hy, hz = height(b, FOOT), bone(b, HIPS)
			local want = if up then 0 else 1
			if foot and hx and hy and hz then
				want = math.clamp((TALL - (hz - foot)) / (TALL - BENT), 0, 1)
				hx, hy = hx - x, hy - y -- the hips are not above the middle in every way of sitting
				if want > 0.8 then c.sz += (math.clamp(c.z + FOOT_UP + z - foot, c.z + 0.4, c.z + 0.7) - c.sz) * math.min(1, dt * 4) end -- the feet on the ground
			else hx, hy = 0, 0 end
			want = if up then math.min(want, c.k) elseif want > 0.85 then 1 else math.max(want, c.k)
			local k = c.k + (want - c.k) * math.min(1, dt * 7)
			if math.abs(want - k) < 0.01 then k = want end
			c.k = k
			local top = c.z + STAND_UP + 0.03
			local tx, ty, tz = c.x + (c.sx - hx - c.x) * k, c.y + (c.sy - hy - c.y) * k, top + (c.sz - top) * k
			c.calm = if k > 0.9 and not up then (c.calm or 0) + dt else 0
			if c.calm > SETTLE_S then c.fixed = { tx, ty, tz } end
			if dist(x, y, z, tx, ty, tz) < 0.004 then continue end
			-- with a no there the clip ends, and moved the usual way the body would drift back to where the person stood
			try("ENTITY::_SET_ENTITY_COORDS_NO_OFFSET_DEFERRED", "h,v3,b,b,b,f32->", b.h, tx, ty, tz, true, true, true, 0.0)
		end
	end
	-- While the first one comes to you: tx, ty, tz is where to.
	function M.coming(g: any, tx: number, ty: number, tz: number)
		local b = g.have[2]
		if not b then fill(g) elseif alive(b) then tools.walk(b.h, tx + 1.6, ty + 1.2, tz, 1.0) end
	end
	function M.arrive(g: any)
		g.here, g.t = true, 0
		local again = rec(g.ids[1]).n > 0
		for _, id in g.ids do rec(id).n += 1 end
		local last = memory().last
		table.insert(last, g.ids[1])
		while #last > math.min(5, #units // 2) do table.remove(last, 1) end
		dirty = true
		for _, b in g.list do if apart(b.h) < 7 then face(b, api.me()) else b.act = "idle" end end
		local b = g.list[1]
		if b and not (again and say(b, "again")) then say(b, "hello") end
	end
	local function walk_off(b: any, x: number, y: number, z: number)
		rise(b, function()
			b.act, b.n, b.more = "off", 0, 30
			tools.walk(b.h, x, y, z, 1.0)
		end)
	end
	-- They go. x, y, z: where they came from.
	function M.leave(g: any, x: number?, y: number?, z: number?)
		if cur == g then cur = nil end
		g.gone = true
		for i, b in table.clone(g.list) do
			if not alive(b) then drop(b) continue end
			if x and y and z then walk_off(b, x + i, y, z)
			else -- away from you
				local ax, ay, az = api.pos(b.h)
				local px, py = api.pos(api.me())
				local d = math.max(1, dist(ax, ay, 0, px, py, 0))
				walk_off(b, ax + (ax - px) / d * 60, ay + (ay - py) / d * 60, az)
			end
		end
	end
	-- With a word, when you are there to hear it; g.gone once it is said.
	local function farewell(g: any, art: string)
		if g.bye then return end
		g.bye, g.ask = true, nil
		local b = g.list[1]
		if not b or not alive(b) or apart(b.h) > LOST_M or api.on_mission() or api.wanted() then g.gone = true return end
		say(b, art, function() g.gone = true end)
	end
	-- Every tick of a visit once they are there. "goes": it is over; "stays": they live here now.
	function M.visit(g: any, dt: number, busy: boolean): string?
		if g.stay then return "stays" end
		if g.gone or #g.list == 0 then return "goes" end
		if busy or g.bye then return nil end -- while you choose, nobody loses patience
		fill(g)
		g.t += dt
		local who = api.voice.who()
		for _, b in g.list do if b.h == who then return nil end end
		g.pat -= dt
		if g.ask then
			g.ask.t -= dt
			if g.ask.t <= 0 then
				if g.ask.what == "sit" then g.may_sit = false end
				g.ask = nil
			end
		end
		if (g.pat <= 0 or g.t > LONGEST) and not api.voice.busy() then farewell(g, "bye") end
		return nil
	end
	-- Somebody was hurt by you, or is dead: from then on they are the game's. True when it is so.
	function M.struck(g: any): boolean
		local hit = false
		for _, b in g.list do if alive(b) and (tools.dead(b.h) or api.rangers.hurt_by_you(b.h)) then hit = true end end
		if not hit then return false end
		g.gone = true
		for _, b in table.clone(g.list) do
			if alive(b) then
				if api.voice.who() == b.h then api.voice.stop() end
				off_chair(b)
				if not tools.dead(b.h) then
					try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", b.h, false)
					try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", b.h, api.me(), 0, "0x0000000000000000")
				end
				tools.let_go(b.h)
			end
			drop(b)
		end
		for _, id in g.ids do rec(id).like = 0 end
		dirty = true
		if cur == g then cur = nil end
		return true
	end

	local function encode(): string
		local out = { "1" }
		for _, g in stays do table.insert(out, string.format("%s,%d,%d", table.concat(g.ids, "+"), g.day, g.days)) end
		return table.concat(out, ";")
	end
	local function decode(text: string?): { any }
		local out, f, n = {}, string.split(text or "", ";"), 0
		if f[1] ~= "1" then return out end
		for i = 2, #f do
			local p = string.split(f[i], ",")
			local ids, day, days = string.split(p[1], "+"), tonumber(p[2] or ""), tonumber(p[3] or "")
			local known = #ids <= 2 and n + #ids <= STAY_MAX
			for _, id in ids do if not people[id] then known = false end end
			if not known or not day or not days then continue end
			local talks = {}
			for _, u in units do if u.ids[1] == ids[1] and u.ids[2] == ids[2] then talks = u.talks end end
			local g = party(ids, talks)
			g.stay, g.may_sit, g.day, g.days = true, true, day, days
			n += #ids
			table.insert(out, g)
		end
		return out
	end
	local function keep(): boolean
		if not gen then return false end
		local ok, why = api.save_set(BLOB, gen, encode())
		if not ok then log("guests not kept: " .. tostring(why)) end
		return ok == true
	end
	local function sync()
		if not api.save_get then return end
		local g, text = api.save_get(BLOB)
		if type(g) ~= "number" then gen = nil return end
		if g == gen then return end
		gen, stays = g, decode(text)
	end
	local function move_in(g: any, b: any)
		g.ask = nil
		if living() + #g.ids > STAY_MAX then return end
		g.stay, g.may_sit, g.day, g.days = true, true, today(), math.random(STAY_DAYS[1], STAY_DAYS[2])
		table.insert(stays, g)
		if not keep() then
			table.remove(stays)
			g.stay = nil
			api.tell("Das ließ sich nicht speichern.")
			return
		end
		if cur == g then cur = nil end
		log(table.concat(g.ids, " and ") .. " stays")
		say(b, "joined")
	end
	local function move_out(g: any)
		local i = table.find(stays, g)
		if i then table.remove(stays, i) keep() end
	end
	local function vanish(g: any) -- with the camp, like the furniture
		for _, b in table.clone(g.list) do
			if api.voice.who() == b.h then api.voice.stop() end
			if alive(b) then tools.fade(b.h, true) end
			drop(b)
		end
		g.have, g.tries = {}, {}
	end
	function M.dissolve() for _, g in stays do vanish(g) end end
	local function tick_stay(g: any, dt: number)
		local c = api.camp()
		local x, y, z = api.pos(api.me())
		local far = if c then dist(x, y, z, c.x, c.y, c.floor) else math.huge
		if #g.list > 0 then
			if M.struck(g) then move_out(g) return end
			if g.gone then move_out(g) M.leave(g) return end
			if far > 90 then vanish(g) return end
			g.t += dt
			if g.day > 0 and today() >= g.day + g.days and g.t > 30 and not g.bye and not loud() and not api.voice.busy() and apart(g.list[1].h) < LOST_M then farewell(g, "leave") end
		end
		if far < 60 and not g.bye then
			for k in g.ids do if g.have[k] and g.have[k].out then g.have[k] = nil end end -- the game took them away: they come back
			fill(g)
		end
	end

	-- ---- talking to them ---------------------------------------------------------------------------------------------------------------

	local function talk(b: any)
		local g = b.g
		local two = #g.list > 1
		local r = rec(b.id)
		if not r.k then r.k, dirty = true, true end
		face(b, api.me())
		local rows: { any } = {}
		local function row(words: string, fn: () -> ()) table.insert(rows, { words, function() if alive(b) and not g.gone and not g.bye then fn() end end }) end
		local function answer(art: string, n: number?)
			g.pat = math.max(g.pat, 75)
			if n then like(g, n) end
			say(b, art)
		end
		local function sit()
			g.ask, g.may_sit = nil, true
			g.pat = math.max(g.pat, 120)
			for _, o in g.list do if not seated(o) then o.act = "idle" end end
		end
		if g.ask and g.ask.what == "sit" then
			row(if two then "Setzt euch ruhig" else "Setz dich ruhig", sit)
			row("Lieber nicht", function() g.ask, g.may_sit = nil, false answer("nosit", -1) end)
		elseif g.ask and g.ask.what == "join" then
			row(if two then "Klar, bleibt hier" else "Klar, bleib hier", function() move_in(g, b) end)
			row("Das geht leider nicht", function() g.ask = nil answer("nojoin", -1) end)
		end
		if g.stay and has(b, "camp") then row("Wie gefällt es dir hier?", function() answer("camp") end) end
		if has(b, "from") then row("Woher kommst du?", function() answer("from") end) end
		if has(b, "life") then row("Wie lebst du so?", function() answer("life") end) end
		if type(b.p.stories) == "table" and #b.p.stories > 0 then
			row(if b.part then "Erzähl weiter" else "Was hast du so erlebt?", function() g.pat = math.max(g.pat, 75) tell_story(b) end)
		end
		row("Kennst du einen schönen Platz?", function() g.pat = math.max(g.pat, 75) tell_place(b) end)
		row(string.format(tr("Snack anbieten (%d da)"), api.st().snacks), function()
			if b.ate and (not g.stay or g.t - b.ate < 600) then answer("full") return end
			if api.st().snacks < 1 then api.tell("Du hast keine Snacks mehr.") return end
			api.st().snacks -= 1
			api.keep()
			b.ate = g.t
			api.heal(0.35)
			answer("eat", 2)
		end)
		if not g.stay and not g.ask and not g.may_sit then row(if two then "Setzt euch doch" else "Setz dich doch", sit) end
		if g.stay then
			row("Zeit, weiterzuziehen", function()
				api.show({ { string.format(tr("%s wirklich verabschieden"), if two then g.list[1].p.name .. tr(" und ") .. g.list[2].p.name else b.p.name), function()
					if g.gone or g.bye then return end
					api.voice.stop()
					farewell(g, "leave")
				end }, { "Doch nicht", function() end } })
			end)
		else row("Verabschieden", function() api.voice.stop() farewell(g, "bye") end) end
		api.show(rows, b.p.name)
	end
	-- at(key, x, y, z, how near, words, what it does, the one its words go with)
	function M.wants(at: any)
		for _, b in crowd do
			local g = b.g
			if not alive(b) or g.gone or g.bye or not (g.stay or g.here) then continue end
			local x, y, z = api.pos(b.h)
			local words = if g.ask then "Antworten" elseif rec(b.id).k then string.format(tr("Mit %s reden"), b.p.name) else "Reden"
			at("guest_" .. b.id, x, y, z, 2.6, words, function() if alive(b) and not b.g.gone and not b.g.bye then talk(b) end end, b.h)
		end
	end

	-- ---- for the others -----------------------------------------------------------------------------------------------------------------

	function M.mine(h: string): boolean
		for _, b in crowd do if b.h == h then return true end end
		return false
	end
	function M.tick(dt: number)
		sync()
		tick_clothes(dt)
		for _, b in table.clone(crowd) do
			if b.out then continue end
			if not api.exists(b.h) then drop(b) continue end
			if b.g.gone and M.struck(b.g) then continue end
			b.t -= dt
			-- camp_life_company brings the visitors to you; and without a camp there is nothing to do but to leave
			if b.act == "come" or not api.camp() and b.act ~= "off" and b.act ~= "up" then continue end
			local step = STEP[b.act]
			if step then step(b, dt) end
		end
		for _, g in table.clone(stays) do tick_stay(g, dt) end
		if #crowd > 0 then
			if not api.voice.busy() then
				hush -= dt
				telling = nil
			elseif telling and (loud() or not alive(telling) or apart(telling.h) > LOST_M) then api.voice.enough() end
			speak_up()
		end
		flush_t += dt
		if flush_t > 5 then flush_t = 0 flush() end
	end
	-- Everything away: another save, or the script ends.
	function M.clear()
		for _, b in table.clone(crowd) do b.out = true tools.delete(b.h) end
		for _, c in clothes do try("MISC::_RELEASE_OUTFIT_REQUEST", "h->", c.req) end
		crowd, clothes, stays, cur, telling, gen = {}, {}, {}, nil, nil, nil
		flush()
	end
	M.test = { people = people, units = units, rec = rec, memory = memory, crowd = function() return crowd end, stays = function() return stays end, cur = function() return cur end, -- for the tests
		forget = function() mem = nil hush = 0 end, quiet = function(s: number) hush = s end, encode = encode, decode = decode, keep = keep }
	return M
end
