-- Immersive Camping: what the animals you took in think of you. Each has one opinion of Jason and one of Lucia. Stroking, praise, food
-- and time together make it better, scolding and above all violence worse, and you see it in what they do: who keeps away,
-- who comes to greet you, who settles beside you at the fire. The menu says it in one sentence, nothing says it in numbers.
-- They can be hurt. One that is badly hurt runs away and comes back shy a day or two later; one you mistreat again and again
-- stays away, and the shelter has it again. One that dies is gone for good.
-- Making and deleting the animals is done in camp_life_company, which lends its hands. Kept in an entry of its own in the
-- story save, so that all of this could become a mod of its own one day.
local tr = require("camp_life_text")
local Clips = require("camp_life_clips")
local BLOB = "Camp Life Pets"
local OLD, NEW, FED = 20, 3, 8 -- where it starts: animals of older saves, from a shelter, one that came to your hand
local AFRAID, STRANGE, USED, TRUSTS, CLOSE = -45, -10, 10, 40, 75 -- from here up; below the first it is terrified
local DAY_MOST = 12 -- so much better it gets in one day at the most
local STRIKES, FORGIVES, SHELTER_DAYS = 3, 6, 7 -- how often is too often; days until one is forgiven; until the shelter lets you have it again
local LOW = 0.6 -- with less of its health than this it runs away
local NAUGHTY_S = 1200 -- how often one is up to something, on average
local BACK_MAX, TOLD_MAX = 4, 6
local ATTACK_S, LEASH_M, AGAIN_S, TRIES = 60, 45, 3, 4 -- set on somebody: so long at the most, so far from you, how often it is told anew, how often in vain
local BORN_S = 10 -- dying so soon after it was put there, and not by your hand, is the game's mishap: then it only comes back later
-- gain: how fast it warms to you; hurt: how hard it takes harsh words and blows; comes: how often it comes over by itself
local NATURES: { [string]: any } = {
	warm = { gain = 1.3, hurt = 1, naughty = 0.9, learns = 1, comes = 1.6 },
	shy = { gain = 0.7, hurt = 1.6, naughty = 0.5, learns = 1, comes = 0.6 },
	stubborn = { gain = 0.7, hurt = 0.6, naughty = 1.2, learns = 0.5, comes = 0.5 },
	bold = { gain = 1, hurt = 0.8, naughty = 0.9, learns = 0.8, comes = 1, brave = true },
	cheeky = { gain = 1.1, hurt = 0.7, naughty = 1.8, learns = 0.7, comes = 1.2 },
	calm = { gain = 1, hurt = 0.9, naughty = 0.4, learns = 1, comes = 0.8, brave = true },
}
local WORDS = { "Läuft weg, sobald du näher kommst.", "Traut dir nicht und weicht dir aus.", "Kennt dich noch kaum und hält Abstand.",
	"Hat sich an dich gewöhnt.", "Vertraut dir und kommt von selbst.", "Weicht dir am liebsten nicht von der Seite." }
-- What it gets up to, by the thing it goes for, and what its menu says meanwhile. Nothing in the camp changes by it.
local TRICKS: { [string]: string } = { fridge = "Hat gerade die Nase an der Kühlbox.", clothes = "Zupft gerade an deinen Sachen.", tent = "Kratzt gerade am Zelt.",
	table = "Sucht gerade den Tisch nach Essen ab.", wild = "Dreht gerade völlig durch." }
local LIKES: { [string]: { string } } = { dog = { "fridge", "clothes", "table", "wild" }, cat = { "clothes", "tent", "table" }, wild = { "fridge", "table", "wild" },
	goat = { "tent", "clothes", "wild" }, rabbit = { "wild", "tent" }, slow = { "clothes", "table" } }
-- The game's own gestures of the two
local G = "gameplay@gestures@amb@"
local GESTURES = {
	{ dict = G .. "jason@standing", stroke = "j_con_punct_frontlow_r_001", praise = "j_pos_nod_001", scold = "j_neg_disbelief_frontmid_lr_001" },
	{ dict = G .. "lucia@standing", stroke = "lu_con_punct_frontlow_r_001", praise = "lu_pos_punct_frontlow_r_001", scold = "lu_neg_defuse_frontlow_r_002" },
}
local LUCIA = 0xD058819F -- the player's number
local TOLD = { t = "%s kommt jetzt von selbst zu mir.", e = "%s weicht mir nicht mehr von der Seite.", w = "%s ist weggelaufen.", z = "%s ist wieder da.",
	l = "%s kommt nicht zurück und lebt wieder im Tierheim.", d = "%s ist gestorben." }
local function tier_of(v: number): number return if v < AFRAID then 1 elseif v < STRANGE then 2 elseif v < USED then 3 elseif v < TRUSTS then 4 elseif v < CLOSE then 5 else 6 end

-- hands: { shelter, id(pet) = its text in the save, read(text) = the pet, name(pet), home(), walk(h, x, y, z, pace), delete(h) }
return function(api: any, hands: any): any
	local M: any = {}
	local try, dist, log = api.try, api.dist, api.log
	local gen: number? = nil -- of the story save
	local data: any = { day = 0, by = {}, back = {}, told = {} } -- by: what is known of each, by its text in the save
	local runs: { any } = {} -- hurt and on their way out of your sight, or lying there
	local who = 1 -- 1 Jason, 2 Lucia
	local still: any = { x = 0, y = 0, t = 0 } -- how long you have stood in one place
	local shot, any_here = false, false -- you fired; one of them is there
	local dirty, save_in, seconds = false, 0, 0

	-- ---- what is known of them ------------------------------------------------------------------------------------------

	-- care: the last day somebody looked after it; away: the day it comes back; struck: the day of the last strike;
	-- manners: what it has learnt from being told off at the right moment; told: what the diary knows already, for each of you
	local function fresh(v: number, w: number): any return { v = { v, w }, care = data.day, away = 0, strikes = 0, struck = 0, manners = 0, told = { 0, 0 }, shy = false } end
	local function of(p: any): any
		local id = hands.id(p)
		local e = data.by[id]
		if not e then e = fresh(OLD, OLD) data.by[id] = e end
		return e
	end
	local function nature(p: any): any
		return NATURES[if p.seed then hands.shelter.about(p.kind, p.seed).nature else hands.shelter.nature(p.kind)] or NATURES.calm
	end
	local function note(what: string, p: any) -- for the travel diary
		table.insert(data.told, { day = api.st().diary.nights + 1, what = what, name = hands.name(p) })
		while #data.told > TOLD_MAX do table.remove(data.told, 1) end
	end
	-- 0 to 999 days back; the days themselves are long numbers
	local function ago(day: number): number return if day <= 0 then 999 else math.clamp(data.day - day, 0, 999) end
	local function encode(): string
		local out, back, told = {}, {}, {}
		local seen: { [string]: boolean } = {}
		for _, p in api.st().pets do
			local id = hands.id(p)
			local e = data.by[id]
			if not e or seen[id] then continue end
			seen[id] = true
			table.insert(out, string.format("%s,%d,%d,%d,%d,%d,%d,%d,%d,%d", id, math.round(e.v[1]), math.round(e.v[2]), ago(e.care), math.max(0, e.away - data.day), e.strikes, ago(e.struck),
				e.manners, e.told[1] + e.told[2] * 3, if e.shy then 1 else 0))
		end
		for _, b in data.back do table.insert(back, string.format("%s,%d,%d,%d", b.id, math.round(b.v[1]), math.round(b.v[2]), ago(b.day))) end
		for _, t in data.told do table.insert(told, string.format("%d,%s,%s", t.day, t.what, t.name)) end
		return string.format("1;%d;%s;%s;%s", data.day, table.concat(out, ":"), table.concat(back, ":"), table.concat(told, ":"))
	end
	local function decode(text: string?): any
		local d: any = { day = hands.shelter.day(), by = {}, back = {}, told = {} }
		local f = string.split(text or "", ";")
		if f[1] ~= "1" or #f < 5 then return d end
		d.day = tonumber(f[2]) or d.day
		local function each(part: string, n: number, fn: (string, { string }, (number) -> number) -> ())
			if part ~= "" then for _, t in string.split(part, ":") do
				local p = string.split(t, ",")
				if #p >= n then fn(p[1], p, function(k: number): number return tonumber(p[k]) or 0 end) end
			end end
		end
		each(f[3], 10, function(id, _, n)
			local function v(k: number): number return math.clamp(n(k), -100, 100) end
			d.by[id] = { v = { v(2), v(3) }, care = d.day - n(4), away = if n(5) > 0 then d.day + n(5) else 0, strikes = n(6), struck = d.day - n(7), manners = math.clamp(n(8), 0, 5),
				told = { n(9) % 3, n(9) // 3 % 3 }, shy = n(10) == 1 }
		end)
		each(f[4], 4, function(id, _, n) if #d.back < BACK_MAX then table.insert(d.back, { id = id, v = { n(2), n(3) }, day = d.day - n(4) }) end end)
		each(f[5], 3, function(_, p, n) if TOLD[p[2]] and #d.told < TOLD_MAX then table.insert(d.told, { day = n(1), what = p[2], name = p[3] }) end end)
		return d
	end
	function M.keep()
		dirty, save_in = false, 20
		if not gen then return end
		local ok, why = api.save_set(BLOB, gen, encode())
		if not ok then log("pets not kept: " .. tostring(why)) end
	end
	local function sync()
		local g, text = api.save_get(BLOB)
		if type(g) ~= "number" then gen = nil return end
		if g == gen then return end
		gen, data, dirty = g, decode(text), false
	end

	local function change(p: any, by: number)
		local e = of(p)
		local before = tier_of(e.v[who])
		e.v[who] = math.clamp(e.v[who] + by, -100, 100)
		dirty = true
		local now = tier_of(e.v[who])
		if now == before then return end
		log(string.format("%s and %s: now %d of 6", hands.name(p), if who == 2 then "Lucia" else "Jason", now))
		local mark = if now == 6 then 2 elseif now == 5 then 1 else 0
		if mark > e.told[who] then -- once for each of you, however often it goes up and down
			e.told[who] = mark
			note(if mark == 2 then "e" else "t", p)
		end
		M.keep()
	end
	-- Something good. A day has only so many of each kind, and only so much of all of them. Counted until you load.
	local function earn(p: any, what: string, by: number, most: number): boolean
		local e = of(p)
		if e.today ~= data.day then e.today, e.done = data.day, {} end
		e.care = data.day
		local key, sum = what .. who, "sum" .. who
		local n, all = e.done[key] or 0, e.done[sum] or 0
		if n >= most or all >= DAY_MOST then return false end
		by = math.min(by * nature(p).gain, DAY_MOST - all)
		e.done[key], e.done[sum] = n + 1, all + by
		change(p, by)
		return true
	end
	-- Days go by: what was bad fades, and closeness nobody tends cools a little, but never below trust.
	local function pass(e: any, days: number)
		local idle = math.min(days, data.day - e.care - 3)
		for i, v in e.v do
			if v < USED then e.v[i] = math.min(USED, v + 2 * days) elseif v > TRUSTS and idle > 0 then e.v[i] = math.max(TRUSTS, v - idle) end
		end
		if e.strikes > 0 and data.day - e.struck >= FORGIVES then e.strikes, e.struck = e.strikes - 1, data.day end
	end
	local function tick_days()
		local now = hands.shelter.day()
		if now == data.day or now == 0 then return end
		local days = now - data.day
		data.day = now
		if days < 0 or days > 400 then return end -- the clock was set, no time has passed
		for _, e in data.by do pass(e, days) end
		dirty = true
	end

	-- ---- for the menus and the shelters -----------------------------------------------------------------------------------

	function M.new(p: any, fed: boolean) -- just taken in
		local e = data.by[hands.id(p)]
		if not e then
			e = fresh(0, 0)
			e.v[who] = if fed then FED else NEW
			data.by[hands.id(p)] = e
		end
		M.keep()
	end
	function M.gone(p: any) -- given away
		data.by[hands.id(p)] = nil
		M.keep()
	end
	-- Those the shelter has again, of this kind: { p, again }; again.no: it does not let you have it yet.
	function M.again(kind: number): { any }
		local list = {}
		for _, b in data.back do
			local p = hands.read(b.id)
			if p and p.kind == kind then table.insert(list, { p = p, again = b, no = ago(b.day) < SHELTER_DAYS }) end
		end
		return list
	end
	function M.taken(p: any, b: any) -- a second chance; it remembers
		local i = table.find(data.back, b)
		if i then table.remove(data.back, i) end
		local e = fresh(b.v[1], b.v[2])
		e.strikes, e.struck, e.shy = 1, data.day, true
		data.by[hands.id(p)] = e
		M.keep()
	end
	-- It has run off and is not back yet.
	function M.away(p: any): boolean
		local e = of(p)
		if e.away <= 0 then return false end
		local left = e.away - data.day
		if left > 0 and left <= 3 then return true end
		e.away, e.shy = 0, true
		note("z", p)
		M.keep()
		return false
	end
	function M.walks_in(p: any): boolean return of(p).shy end -- comes from out of your sight, not beside its bed
	function M.tier(p: any): number return tier_of(of(p).v[who]) end
	-- One sentence on how it stands with you.
	function M.word(p: any, l: any): string
		if M.away(p) then return "Ist weggelaufen. Braucht wohl etwas Zeit." end
		if l and l.act and l.act.trick then return TRICKS[l.act.trick] end
		return WORDS[if l and (l.fear or 0) > 0 then math.min(2, M.tier(p)) else M.tier(p)]
	end
	function M.comes(p: any, l: any): boolean return M.tier(p) >= 3 and (l.fear or 0) <= 0 end
	-- What it did, for the travel diary: into its list { day, words }, the newest first.
	function M.lines(list: { any })
		for _, t in data.told do
			local at = 1
			while list[at] and list[at][1] > t.day do at += 1 end
			table.insert(list, at, { t.day, string.format(tr(TOLD[t.what]), t.name) })
		end
	end

	-- ---- what they do -------------------------------------------------------------------------------------------------------

	local function face(h: string, at: string, ms: number) try("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", h, at, ms, 0, 0, 0) end
	local function begin(l: any, k: string, seconds: number, more: any?): any
		local a = more or {}
		a.k, a.t = k, seconds
		l.act, l.fresh = a, false
		return a
	end
	-- Away from you, but not out of the camp.
	local function step_back(g: any, by: number, pace: number)
		local dx, dy = g.x - g.px, g.y - g.py
		local n = math.sqrt(dx * dx + dy * dy)
		if n < 0.1 then dx, dy, n = 1, 0, 1 end
		dx, dy = dx / n, dy / n
		local tx, ty = g.x + dx * by, g.y + dy * by
		for _, turn in { 0, 0.9, -0.9, 1.7, -1.7 } do
			local c, s = math.cos(turn), math.sin(turn)
			local ax, ay = g.x + (dx * c - dy * s) * by, g.y + (dx * s + dy * c) * by
			if dist(ax, ay, 0, g.home.x, g.home.y, 0) < 18 then tx, ty = ax, ay break end
		end
		hands.walk(g.h, tx, ty, g.z, pace)
	end
	local function flee(l: any, seconds: number, fear: number)
		try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", l.h, api.me(), 0, "0x0000000000000000")
		begin(l, "flee", seconds)
		l.fear = math.max(l.fear or 0, fear)
	end

	local function thing(role: string): any
		local c = api.camp()
		if c then for _, item in c.list do
			local f = api.furn[item.f]
			if item.obj and (f.role == role or role == "table" and f.top and f.top > 0.6) then return item end
		end end
		return nil
	end
	local function fire(x: number, y: number): any -- the one you are at
		local c = api.camp()
		if c then for _, item in c.list do if item.f <= 4 and item.obj and dist(x, y, 0, item.x, item.y, 0) < 4.5 then return item end end end
		return nil
	end
	local function naughty_now(): boolean
		for _, l in hands.live() do if l.act and l.act.trick then return true end end
		return false
	end
	local function be_naughty(p: any, l: any, g: any)
		local group = (hands.shelter.about_kind[p.kind] or { "dog" })[1]
		local likes = table.clone(LIKES[group] or LIKES.dog)
		while #likes > 0 do
			local role = table.remove(likes, math.random(#likes)) :: string
			local item = if role == "wild" then nil else thing(role)
			if role ~= "wild" and not item then continue end
			local a = begin(l, "naughty", if item then 40 else 14, { trick = role, turn = math.random() * 6 })
			if item then
				a.x, a.y = api.front_of(item)
				hands.walk(l.h, a.x, a.y, g.z, 1.5)
			end
			log(hands.name(p) .. " is up to something: " .. role)
			return
		end
	end

	-- One tick of what it is doing. g: where you and it are; true: that was it.
	local ACTS: { [string]: (any, any, any, any) -> boolean? } = {}
	function ACTS.flee(_a: any, _g: any) return nil end
	function ACTS.off(_a: any, _g: any) return nil end
	-- To you, and a moment with you.
	function ACTS.come(a: any, g: any, l: any)
		if api.current_vehicle() then return true end -- never in front of your wheels
		if a.here then return g.d > 5 end
		if g.d < 2.4 then
			a.here, a.t = true, a.stay
			face(g.h, api.me(), -1)
			l.good = 60
			return nil
		end
		a.go = (a.go or 0) - g.dt
		if a.go <= 0 then a.go = 2 hands.walk(g.h, g.px, g.py, g.pz, a.pace) end
		return nil
	end
	-- Beside you at the fire, for as long as you stay.
	function ACTS.rest(a: any, g: any)
		if dist(g.px, g.py, 0, a.px, a.py, 0) > 2.5 then return true end
		a.t = 30
		if a.here then return nil end
		if dist(g.x, g.y, 0, a.x, a.y, 0) < 1.1 or a.try > 10 then
			a.here = true
			try("TASK::TASK_STAND_STILL", "h,i32->", g.h, -1)
			return nil
		end
		a.go = (a.go or 0) - g.dt
		if a.go <= 0 then a.go, a.try = 3, a.try + 1 hands.walk(g.h, a.x, a.y, g.z, 1.0) end
		return nil
	end
	-- To the bowl. One that fears you waits until you have gone a few steps.
	function ACTS.eat(a: any, g: any, l: any, p: any)
		if a.here then return nil end
		if g.tier <= 2 and dist(g.px, g.py, 0, a.x, a.y, 0) < 5 then
			if g.d < 7 and not a.waits then a.waits = true step_back(g, 5, 2.0) end
			return nil
		end
		if dist(g.x, g.y, 0, a.x, a.y, 0) < 1.3 then
			a.here, a.t = true, 10
			try("TASK::TASK_STAND_STILL", "h,i32->", g.h, 10000)
			earn(p, "fed", 3, 1)
			l.good = 60
			return nil
		end
		a.go = (a.go or 0) - g.dt
		if a.go <= 0 then a.go = 4 hands.walk(g.h, a.x, a.y, a.z, 2.0) end
		return nil
	end
	function ACTS.naughty(a: any, g: any, l: any)
		l.sin = 20 -- told off soon after still counts
		a.go = (a.go or 0) - g.dt
		if a.x then
			if not a.here and dist(g.x, g.y, 0, a.x, a.y, 0) < 1.2 then a.here, a.t = true, 20 try("TASK::TASK_STAND_STILL", "h,i32->", g.h, 20000) end
		elseif a.go <= 0 then
			a.go, a.turn = 1.5, a.turn + 1.9
			hands.walk(g.h, g.home.x + math.cos(a.turn) * 6, g.home.y + math.sin(a.turn) * 6, g.z, 3.0)
		end
		return nil
	end

	-- At somebody you set it on, until that one is down, it gets too far from you, or you call it off.
	function ACTS.attack(a: any, g: any, l: any, p: any)
		local function over(why: string): boolean
			log(string.format("%s lets go: %s, %s, police %s", hands.name(p), why, if a.fought then "it fought" else "it never fought", if api.wanted() then "yes" else "no"))
			return true
		end
		if not api.exists(a.who) then return over("nobody there") end
		if try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", a.who, true) == true then l.good = 60 return over("it is done") end
		if g.d > LEASH_M or api.current_vehicle() or api.on_mission() then return over("too far from you") end
		if a.t <= 0 then return over("long enough") end
		local fights = try("PED::IS_PED_IN_COMBAT", "h,h->b", g.h, a.who) == true
		if fights and not a.fought then a.fought = true log(hands.name(p) .. " attacks") end
		a.go -= g.dt
		if fights or a.go > 0 then return nil end
		a.go, a.n = AGAIN_S, a.n + 1
		if a.n > TRIES and not a.fought then return over("it does not know how") end
		try("TASK::TASK_COMBAT_PED", "h,h,i32,i32,i32,i32->", g.h, a.who, 0, 0, -1, 0)
		return nil
	end
	local function attacks(l: any): boolean return l.act ~= nil and l.act.k == "attack" end
	M.attacks = attacks
	function M.attack(p: any, l: any, who: string)
		begin(l, "attack", ATTACK_S, { who = who, go = 0, n = 0 })
		l.own = false
		for _, what in { 5, 46 } do try("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", l.h, what, true) end -- it always fights, also somebody with a gun
		log(hands.name(p) .. " is set on somebody")
	end
	function M.call_off(p: any, l: any)
		if not attacks(l) then return end
		log(hands.name(p) .. " is called off")
		l.act, l.fresh = nil, true
	end

	-- Has somebody hurt it? true: it is on its way out of the camp, and not ours to steer any more.
	local function lose(p: any)
		local pets = api.st().pets
		local i, e = table.find(pets, p), of(p)
		if i then table.remove(pets, i) end
		table.insert(data.back, { id = hands.id(p), v = e.v, day = data.day })
		while #data.back > BACK_MAX do table.remove(data.back, 1) end
		data.by[hands.id(p)] = nil
		api.keep()
	end
	-- It is dead: out of the list at the bowl, and no shelter has it again.
	local function bury(p: any, id: string)
		local i = table.find(api.st().pets, p)
		if i then table.remove(api.st().pets, i) end
		for k = #data.back, 1, -1 do if data.back[k].id == id then table.remove(data.back, k) end end
		data.by[id] = nil
		for k = #data.told, 1, -1 do -- "ran away" is not true any more, if that is all it was
			local n = data.told[k]
			if n.name == hands.name(p) and (n.what == "w" or n.what == "l") and n.day >= api.st().diary.nights + 1 then table.remove(data.told, k) end
		end
		note("d", p)
		log(hands.name(p) .. " is dead")
		api.keep()
		M.keep()
	end
	function M.harm(p: any, l: any): boolean
		local h = l.h
		local dead = try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) == true
		local now, full = try("ENTITY::GET_ENTITY_HEALTH", "h->i32", h), try("ENTITY::GET_ENTITY_MAX_HEALTH", "h,b->i32", h, false)
		local known = type(now) == "number" and type(full) == "number" and full > 0
		local less = known and l.hp ~= nil and now < l.hp - 1
		if known then l.hp = now end
		local mark = api.rangers.hurt_by_you(h)
		if not mark then l.marked = false end
		local you = mark and (less or not l.marked) or dead and api.rangers.by_you(h)
		if not (dead or you or less) then return false end
		try("ENTITY::CLEAR_ENTITY_LAST_DAMAGE_ENTITY", "h->", h) -- or the same blow would count again
		l.marked = api.rangers.hurt_by_you(h) -- should the game not forget it: only when its health goes down as well
		local e, nat = of(p), nature(p)
		local driving = you and api.current_vehicle() ~= nil -- run over: hardly on purpose
		if you and seconds - (l.hit_at or -9) > 3 then
			l.hit_at = seconds
			change(p, if driving then -10 else -30 * math.clamp(nat.hurt, 0.8, 1.4))
		end
		local low = dead or known and now / full < LOW
		log(string.format("%s was hurt %s%s", hands.name(p), if driving then "by your car" elseif you then "by you" else "by somebody else", if dead then ", badly" elseif low then " and runs away" else ""))
		if not low and attacks(l) and not you then return false end -- it stands its ground
		if not low then flee(l, 5, if you then 60 else 20) return false end
		if dead and (you or seconds - (l.born or -99) > BORN_S) then
			table.insert(runs, { h = h, t = 0, go = 6, dead = true })
			l.h, l.act, l.follow, l.own, l.hp, l.tries = nil, nil, false, false, nil, 0
			bury(p, hands.id(p))
			return true
		end
		local lost = false
		e.away = data.day + (if you and not driving then 2 else 1)
		e.shy = true
		if you and not driving then
			e.strikes += 1
			e.struck = data.day
			change(p, -15)
			lost = e.strikes >= STRIKES
		end
		if not dead then try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", h, api.me(), 0, "0x0000000000000000") end
		table.insert(runs, { h = h, t = 0, go = 6, dead = dead, p = p, id = hands.id(p), says = if lost then string.format(tr("%s kommt nicht zurück. Das Tierheim kümmert sich jetzt."), hands.name(p)) else nil })
		l.h, l.act, l.follow, l.own, l.hp, l.tries = nil, nil, false, false, nil, 0
		note(if lost then "l" else "w", p)
		if lost then lose(p) end
		M.keep()
		return true
	end
	-- They are gone once you can't see it: neither the one that runs nor one that lies there vanishes before your eyes.
	local function tick_runs(dt: number)
		for i = #runs, 1, -1 do
			local r = runs[i]
			r.t += dt
			if not api.exists(r.h) then table.remove(runs, i) if r.says then api.tell(r.says) end continue end
			if not r.dead and try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", r.h, true) == true then
				r.dead, r.says = true, nil
				if r.p then bury(r.p, r.id) end
			end
			local x, y, z = api.pos(r.h)
			local px, py, pz = api.pos(api.me())
			if r.t > (if r.dead then 15 else 5) and dist(x, y, z, px, py, pz) > (if r.dead then 12 else 25) and api.unseen(x, y, z) then
				hands.delete(r.h)
				table.remove(runs, i)
				if r.says then api.tell(r.says) end
			elseif not r.dead and r.t > r.go then
				r.go = r.t + 8
				try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", r.h, api.me(), 0, "0x0000000000000000")
			end
		end
	end
	-- It doesn't want to be with you any more, and there is no camp here to go back to: it runs home, out of your sight.
	function M.slips(p: any, l: any): boolean
		if M.tier(p) > 2 and (l.fear or 0) <= 0 then return false end
		table.insert(runs, { h = l.h, t = 0, go = 0, dead = false, p = p, id = hands.id(p) })
		l.h, l.act, l.follow, l.own = nil, nil, false, false
		return true
	end
	function M.has(h: string): boolean
		for _, r in runs do if r.h == h then return true end end
		return false
	end

	-- ---- you and one of them ------------------------------------------------------------------------------------------------

	local function gesture(what: string)
		local list = GESTURES[who]
		Clips.play(api.me(), list.dict, (list :: any)[what], { upper_body = true, secondary = true, blend_in = 0.3, blend_out = 0.4 })
	end
	M.petting = require("camp_life_petting")(api, { walk = hands.walk, face = face, small = function(what: string) gesture(if what == "scold" then "scold" else "stroke") end, on_feet = function(): boolean return api.on_feet == nil or api.on_feet() end })
	local function here(l: any): any
		local px, py, pz = api.pos(api.me())
		local x, y, z = api.pos(l.h)
		return { h = l.h, px = px, py = py, pz = pz, x = x, y = y, z = z, d = dist(px, py, pz, x, y, z), home = hands.home() or { x = x, y = y } }
	end
	-- by_game: the game's own petting; then both are busy already.
	function M.stroke(p: any, l: any, by_game: boolean?)
		local tier = if (l.fear or 0) > 0 then math.min(2, M.tier(p)) else M.tier(p)
		if by_game then log("the game's petting: " .. hands.name(p)) else
			if tier <= 2 and math.random() < (if tier == 1 then 1 else 0.5) then -- not yet
				face(api.me(), l.h, 800)
				gesture("stroke")
				step_back(here(l), 4, 2.0)
				begin(l, "off", 3)
				return
			end
			if M.petting.start(p.kind, l.h, who == 2) then begin(l, "off", 14)
			else
				face(api.me(), l.h, 800)
				gesture("stroke")
				begin(l, "off", 5)
				face(l.h, api.me(), 5000)
			end
		end
		earn(p, "stroke", 2, 3)
		l.fear = math.max(0, (l.fear or 0) - 30)
	end
	function M.praise(p: any, l: any)
		face(api.me(), l.h, 800)
		gesture("praise")
		local e = of(p)
		if l.act and l.act.trick or (l.sin or 0) > 0 then -- it learns that this is fine
			e.manners = math.max(0, e.manners - 1)
			earn(p, "praise", 1, 3)
			return
		end
		local good = (l.good or 0) > 0
		l.good = 0
		earn(p, "praise", if good then 2.5 else 1, 3)
		if M.tier(p) >= 3 and (l.fear or 0) <= 0 then begin(l, "off", 3) face(l.h, api.me(), 3000) end
	end
	function M.scold(p: any, l: any, by_game: boolean?)
		local scene = false -- squatting before it; then it backs off when you are done
		if by_game then log("the game's harsh words: " .. hands.name(p)) else
			local g, lh = here(l), l.h
			if g.d < 1.9 and M.petting.start(p.kind, lh, who == 2, "scold", function()
				if l.h == lh and api.exists(lh) then step_back(here(l), 4, 1.0) begin(l, "off", 4) end
			end) then scene = true
			else
				face(api.me(), l.h, 800)
				gesture("scold")
			end
		end
		local e, nat = of(p), nature(p)
		local caught = l.act and l.act.trick or (l.sin or 0) > 0
		l.sin, l.good = 0, 0
		if caught then
			if math.random() < nat.learns then e.manners = math.min(5, e.manners + 1) end
			change(p, -1 * nat.hurt)
			log(hands.name(p) .. " was told off for it")
		else
			change(p, -5 * nat.hurt)
			l.fear = math.max(l.fear or 0, 12 * nat.hurt)
		end
		if scene then begin(l, "off", 14) return end
		step_back(here(l), 4, if caught then 1.0 else 2.0)
		begin(l, "off", 4)
	end
	-- A snack out of your hand: like stroking, and it counts like the bowl.
	function M.from_hand(p: any, l: any)
		if M.petting.start(p.kind, l.h, who == 2, "feed") then begin(l, "off", 14)
		else
			face(api.me(), l.h, 800)
			gesture("stroke")
			begin(l, "off", 5)
			face(l.h, api.me(), 5000)
		end
	end
	function M.feed(p: any, l: any)
		if api.st().snacks < 1 then api.tell("Du hast keine Snacks mehr.") return end
		api.st().snacks -= 1
		api.keep()
		M.from_hand(p, l)
		earn(p, "fed", 3, 1)
		l.fear = math.max(0, (l.fear or 0) - 20)
	end
	-- there: the animal as it is when the row is chosen
	function M.rows(p: any, l: any, there: () -> any): { any }
		local rows: { any } = {}
		if not (l and l.h and api.exists(l.h)) then return rows end
		local d = here(l).d
		local function row(words: string, fn: (any, any) -> ()) table.insert(rows, { words, function()
			local now = there()
			if now and now.h and api.exists(now.h) then fn(p, now) end
		end }) end
		if d < 3.2 then
			row("Streicheln", M.stroke)
			if api.st().snacks > 0 then row(string.format(tr("Snack geben (%d da)"), api.st().snacks), M.feed) end
		end
		if d < 15 then row("Loben", M.praise) row("Schimpfen", M.scold) end
		return rows
	end
	function M.call(l: any, x: number, y: number, z: number)
		l.follow, l.own, l.t = false, false, 0
		begin(l, "eat", 60, { x = x, y = y, z = z })
	end
	function M.told(l: any, follow: boolean) -- "come along" or "stay here"
		l.act, l.own, l.stay = nil, false, not follow
		if follow then l.good = 60 end
	end
	function M.born(p: any, l: any) -- it stands there anew
		local e, g = of(p), here(l)
		l.born = seconds
		l.hp, l.act, l.marked, l.shied, l.own, l.stay, l.sin, l.good, l.near, l.far = nil, nil, false, 0, false, false, 0, 0, 0, g.d > 24
		l.fear = if e.shy then 90 else 0
		l.next = 60 + math.random() * 120
		if e.shy then e.shy = false M.keep() end
	end

	-- ---- every half second ----------------------------------------------------------------------------------------------------

	-- Time together, and the game's own petting where it can be noticed.
	local function moments(p: any, l: any, g: any)
		if l.follow then
			l.walked = (l.walked or 0) + (if still.t == 0 then g.dt else 0)
			if l.walked > 150 then l.walked = 0 earn(p, "walk", 1, 3) end
		elseif g.d < 25 then
			l.near = (l.near or 0) + g.dt
			l.sat = (l.sat or 0) + g.dt
			if l.sat > 480 then l.sat = 0 earn(p, "near", 1, 3) end
		end
		if g.d > 3.5 then l.pets, l.petted, l.scolded = 0, false, false return end
		local me = api.me()
		local function says(native: string): boolean return try(native, "h,h->b", me, g.h) == true or try(native, "h,h->b", g.h, me) == true end
		if says("PED::_GET_IS_PED_INSULTING_PED") then
			if not l.scolded then l.scolded = true M.scold(p, l, true) end
			return
		end
		l.scolded = false
		if try("PED::_GET_ENTITY_PED_IS_INTERACTING_WITH", "h->h", me) == g.h or says("PED::_GET_IS_PED_SAYING_HELLO_TO_PED") then
			l.pets = (l.pets or 0) + g.dt
			if l.pets >= 1 and not l.petted then l.petted = true M.stroke(p, l, true) end
		else l.pets, l.petted = 0, false end
	end
	-- true: it is doing something of its own; else it goes about the camp, or follows, as always.
	function M.steer(p: any, l: any, dt: number): boolean
		local g = here(l)
		local e, nat = of(p), nature(p)
		g.dt = dt
		for _, k in { "fear", "good", "sin" } do l[k] = math.max(0, (l[k] or 0) - dt) end
		local calm = tier_of(e.v[who]) -- how it stands with you when nothing has just frightened it
		g.tier = if l.fear > 0 then math.min(2, calm) else calm
		moments(p, l, g)
		if shot and g.d < 35 and not nat.brave and g.tier < 6 and not attacks(l) then flee(l, 4, 10) return true end
		local a = l.act
		if a then
			a.t -= dt
			local done = ACTS[a.k](a, g, l, p) or a.t <= 0
			if not done then return true end
			l.act, l.fresh = nil, true
			return false
		end
		if l.follow and calm > 2 and l.fear > 0 then -- still with you, at a distance for now
			l.fresh = true
			if g.d < 5 then step_back(g, 4, 2.0) begin(l, "off", 2.5) end
			return true
		end
		if g.tier <= 2 then
			l.follow, l.own = false, false
			local near = if g.tier == 1 then 9 else 6
			if g.d > near * 2 then l.shied = 0 end
			if g.d < near then -- twice it backs off; if you are still there then, it holds still and watches you
				if g.tier == 1 or (l.shied or 0) < 2 then
					l.shied = (l.shied or 0) + 1
					step_back(g, near - g.d + 4, if g.tier == 1 then 3.0 else 2.0)
					begin(l, "off", 2.5)
				else
					begin(l, "off", 10)
					face(g.h, api.me(), 10000)
				end
				return true
			end
			return false
		end
		if l.follow then
			-- it went along by itself and is home again
			if l.own and dist(g.px, g.py, 0, g.home.x, g.home.y, 0) < 9 then l.follow, l.own, l.fresh = false, false, true end
			return false
		end
		if g.tier == 3 then
			if g.d > 9 then l.shied = 0 elseif g.d < 3 and (l.shied or 0) == 0 then
				l.shied = 1
				step_back(g, 3.5, 1.0)
				begin(l, "off", 3)
				return true
			end
		end
		if g.d > 28 then l.far = true end
		if g.tier >= 5 then
			local on_foot = not api.current_vehicle()
			if on_foot and l.far and g.d < (if g.tier == 6 then 24 else 15) then -- you are back
				l.far = false
				begin(l, "come", 25, { pace = 3.0, stay = 6 })
				log(hands.name(p) .. " comes to greet you")
				return true
			end
			local away = dist(g.px, g.py, 0, g.home.x, g.home.y, 0)
			if g.tier == 6 and not l.stay and hands.home() and away > 16 and away < 40 and g.d < 40 and still.t == 0 and on_foot then
				l.follow, l.own, l.fresh = true, true, true
				return false
			end
			local f = if still.t > 8 and g.d < 25 then fire(g.px, g.py) else nil
			if f and (g.tier == 6 or math.random() < 0.02 * nat.comes) then
				-- beside you, on the side that is not the fire
				local dx, dy = f.x - g.px, f.y - g.py
				local n = math.max(0.1, math.sqrt(dx * dx + dy * dy))
				local side = if (g.x - g.px) * -dy + (g.y - g.py) * dx > 0 then 1 else -1
				begin(l, "rest", 30, { x = g.px - dy / n * 1.2 * side, y = g.py + dx / n * 1.2 * side, px = g.px, py = g.py, try = 0 })
				return true
			end
			l.next = (l.next or 120) - dt
			if l.next <= 0 then
				l.next = (120 + math.random() * 180) / nat.comes
				if on_foot and g.d > 4 and g.d < 20 and not api.busy() then begin(l, "come", 20, { pace = 1.2, stay = 10 }) return true end
			end
		end
		if g.d < 25 and (l.near or 0) > 120 and not api.busy() and math.random() < dt * nat.naughty / (NAUGHTY_S * (1 + 0.6 * e.manners)) and not naughty_now() then
			be_naughty(p, l, g)
			return l.act ~= nil
		end
		return false
	end
	-- Every frame: a shot lasts no longer than that.
	function M.frame(dt: number)
		M.petting.tick(dt)
		if any_here and not shot and try("PED::IS_PED_SHOOTING", "h->b", api.me()) == true then shot = true end
	end
	function M.tick(dt: number) -- before they are steered
		seconds += dt
		local number_ = try("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0)
		who = if number_ == LUCIA then 2 else 1
		sync()
		tick_days()
		local x, y = api.pos(api.me())
		if dist(x, y, 0, still.x, still.y, 0) < 0.4 then still.t += dt else still = { x = x, y = y, t = 0 } end
		tick_runs(dt)
		save_in -= dt
		if dirty and save_in <= 0 then M.keep() end
	end
	function M.done() shot, any_here = false, false for _, l in hands.live() do if l.h then any_here = true end end end -- after they are steered
	function M.clear()
		for _, r in runs do hands.delete(r.h) end
		runs, gen, data = {}, nil, { day = 0, by = {}, back = {}, told = {} }
	end
	M.test = { data = function(): any return data end, of = of, change = change, earn = earn, encode = encode, decode = decode, runs = function(): any return runs end, -- for the tests
		naughty = function(p: any, l: any) be_naughty(p, l, here(l)) end, set = function(d: any) data = d end }
	return M
end
