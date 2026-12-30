-- Immersive Camping: the rangers. Every place has one of its own, with a name, a voice and a character, who remembers you. Kill one
-- and the post stays empty for two days; then somebody new comes, and all of them grow wary. After the second one nobody
-- takes the post any more.
-- What they know of you is kept in the story save, apart from the camper's data.
local LINES = require("camp_life_lines")
local PEOPLE = LINES.rangers -- { surname, voice, character }: one for each place, then the ones who come after them
local tr = require("camp_life_text")
local BLOB = "Camp Life Rangers"
local TREES = require("camp_life_rangers_trees")
local FINE, FINE_MAX, PERMIT, GIFT, DOCTOR = 150, 500, 500, 100, 200
local EMPTY_DAYS, COOL = 2, 3 -- how long a post stays empty; how much of the suspicion goes each day
local WARY, WARIER, PAIR, KNOWN = 20, 55, 85, 115 -- suspicion: a warning, cold, two of them come, and they call the police
local FRIEND = 40
-- s strict, g good-natured, k takes money, j new to the job, a close to retiring: who takes money, and who fights back
local TRAITS: { [string]: any } = {
	s = { fights = true, words = "Nimmt alles sehr genau." },
	g = { words = "Hat ein gutes Herz." },
	k = { bribe = true, fights = true, words = "Hat nichts gegen einen Schein unter der Hand." },
	j = { words = "Neu im Dienst und etwas unsicher." },
	a = { fights = true, words = "Macht den Job schon ewig und will nur seine Ruhe." },
}
local MODELS = { m = { "s_m_x_aa_parkranger_00", "s_m_x_aa_wildernessranger_00" }, f = { "s_f_x_aa_parkranger_00" } }
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = {}
	local try, dist, log, tell = api.try, api.dist, api.log, api.tell
	local places = api.places
	local gen: number? = nil -- of the story save
	local data: any = { heat = 0, day = 0, fallen = 0, recs = {}, city = { n = 0 } }
	local watch: { [string]: boolean } = {} -- rangers of the game close to you
	local dress: any = nil
	local look_t = 0

	-- ---- what is kept --------------------------------------------------------------------------------------------------

	local function today(): number
		local y, m, d = try("CLOCK::GET_CLOCK_YEAR", "->i32"), try("CLOCK::GET_CLOCK_MONTH", "->i32"), try("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32")
		return if y and m and d then (y * 12 + m) * 31 + d else 0
	end
	-- n: how many the post has had; rel: what they think of you; last: how it ended the last time
	local function fresh(n: number): any return { n = n, rel = 0, met = 0, last = "", fines = 0, permit = false, task = 0, shot = false, look = 0, empty = 0 } end
	local function rec(i: number): any
		if not data.recs[i] then data.recs[i] = fresh(1) end
		return data.recs[i]
	end
	local function encode(): string
		local out = {}
		for i, r in data.recs do
			if r.met > 0 or r.n > 1 or r.empty > 0 then
				table.insert(out, string.format("%d,%d,%d,%d,%s,%d,%d,%d,%d,%d,%d,%d", i, r.n, math.round(r.rel), math.min(r.met, 999), r.last, r.fines, if r.permit then 1 else 0, r.task, if r.shot then 1 else 0, r.look, r.empty, if r.favour then 1 else 0))
			end
		end
		return string.format("1;%d;%d;%d;%s;%d", math.round(data.heat), data.day, data.fallen, table.concat(out, ":"), data.city.n)
	end
	local function decode(text: string?): any
		local d: any = { heat = 0, day = today(), fallen = 0, recs = {}, city = { n = 0 } }
		local f = string.split(text or "", ";")
		if f[1] ~= "1" then return d end
		d.heat, d.day, d.fallen = tonumber(f[2]) or 0, tonumber(f[3]) or d.day, tonumber(f[4]) or 0
		d.city.n = tonumber(f[6]) or 0 -- how often the police in the city had to do with you
		if f[5] and f[5] ~= "" then for _, t in string.split(f[5], ":") do
			local p = string.split(t, ",")
			local i = tonumber(p[1])
			if i and places[i] and #p >= 11 then
				local function n(k: number): number return tonumber(p[k]) or 0 end
				d.recs[i] = { n = math.max(1, n(2)), rel = n(3), met = n(4), last = p[5], fines = n(6), permit = n(7) == 1, task = n(8), shot = n(9) == 1, look = n(10), empty = n(11), favour = if n(12) == 1 then true else nil }
			end
		end end
		return d
	end
	local function keep()
		if not gen then return end
		local ok, why = api.save_set(BLOB, gen, encode())
		if not ok then log("rangers not kept: " .. tostring(why)) end
	end
	M.keep = keep
	function M.city(): any return data.city end
	function M.sync()
		local g, text = api.save_get(BLOB)
		if type(g) ~= "number" then gen = nil return end
		if g == gen then return end
		gen, data, watch = g, decode(text), {}
	end
	-- How much they suspect you today.
	local function heat(): number
		local on = today()
		if on > data.day then data.heat = math.max(0, data.heat - (on - data.day) * COOL) end
		data.day = on
		return data.heat
	end
	M.heat = heat
	local function like(r: any, n: number) r.rel = math.clamp(r.rel + n, -100, 100) end
	local function alarm(n: number) data.heat = math.min(200, heat() + n) end
	local function assign(w: any) -- one of the five nearest places to look after
		local list = {}
		for i, p in places do if i ~= w.place then table.insert(list, { i = i, d = dist(places[w.place][2], places[w.place][3], 0, p[2], p[3], 0) }) end end
		table.sort(list, function(a, b) return a.d < b.d end)
		w.r.task = list[math.random(5)].i
		like(w.r, 2)
	end

	-- ---- who it is ------------------------------------------------------------------------------------------------------

	local function person_no(i: number, n: number): number? return if PEOPLE[i + (n - 1) * #places] then i + (n - 1) * #places else nil end
	-- For the diary: a number that stays with this person.
	function M.name(no: number): string return if PEOPLE[no] then PEOPLE[no][1] else "?" end
	-- The place whose ranger looks after this ground: the nearest.
	local function area(x: number, y: number): number
		local best, best_d = 1, math.huge
		for i, p in places do
			local d = dist(x, y, 0, p[2], p[3], 0)
			if d < best_d then best, best_d = i, d end
		end
		return best
	end
	local function who(x: number, y: number): any -- nil: the post is empty
		local i = area(x, y)
		local r = rec(i)
		if r.empty > 0 and today() < r.empty then return nil end
		local no = person_no(i, r.n)
		if not no then return nil end
		local p = PEOPLE[no]
		return { place = i, no = no, name = p[1], voice = p[2], trait = p[3], r = r }
	end
	-- For the phone app: who looks after this ground and how you stand with them. No name: the post is empty. Changes nothing.
	M.PERMIT = PERMIT
	local function view(r: any): string
		return if r.shot then "Vergisst dir den Angriff nicht." elseif r.rel >= FRIEND then "Ein Freund." elseif r.rel >= 15 then "Mag dich." elseif r.rel <= -25 then "Kann dich nicht leiden." else "Kennt dich."
	end
	function M.about(x: number, y: number): any
		local i = area(x, y)
		local r = data.recs[i] or fresh(1)
		local no = person_no(i, r.n)
		if not no or r.empty > 0 and today() < r.empty then return { place = i, met = r.met } end
		local h = heat()
		return { place = i, name = PEOPLE[no][1], words = TRAITS[PEOPLE[no][3]].words, view = view(r), met = r.met, permit = r.permit, friend = r.rel >= FRIEND and h < WARIER,
			fine = math.min(FINE_MAX, FINE + 50 * math.min(r.fines, 3) + (if h >= WARY then 100 else 0)) }
	end
	-- How much a visit is due here, against the other visitors; 0: nobody comes.
	function M.weight(x: number, y: number, wild: boolean, night: boolean): number
		local w = who(x, y)
		if not w then return 0 end
		if w.r.task < 0 then return 70 end -- you did what they asked for
		if wild and not w.r.permit and w.r.rel < FRIEND then return if night then 10 else 18 end
		return if w.r.rel >= FRIEND then 16 else 8
	end
	-- Everything the visit needs to know.
	function M.visitor(x: number, y: number, wild: boolean): any
		local w = who(x, y)
		if not w then return nil end
		local sex = string.sub(w.voice, 2, 2)
		local list = (MODELS :: any)[sex]
		w.model = list[w.no % #list + 1]
		if M.no_model then w.model = list[1] end
		local h, r = heat(), w.r
		w.pair = h >= PAIR and h < KNOWN
		w.due = wild and not r.permit and (r.rel < FRIEND or h >= WARIER)
		w.fine = math.min(FINE_MAX, FINE + 50 * math.min(r.fines, 3) + (if h >= WARY then 100 else 0))
		return w
	end
	-- ---- what they say ------------------------------------------------------------------------------------------------------------

	local trees: { [string]: any } = {} -- by character: what all of them say, and what is its own
	local function tree_of(trait: string): any
		if trees[trait] then return trees[trait] end
		local own = TREES.rangers[trait] or { lines = {}, tree = { nodes = {} } }
		local t = { start = "start", nodes = table.clone(TREES.rangers.all.tree.nodes), lines = table.clone(TREES.rangers.all.lines) }
		for name, n in own.tree.nodes do t.nodes[name] = n end
		for art, l in own.lines do t.lines[art] = l end
		trees[trait] = t
		return t
	end
	M.tree = tree_of
	local function fill(w: any): (string) -> string
		return function(text: string): string return (string.gsub(text, "{name}", w.name)) end
	end
	-- One of the things they say by the way: remind, police, warn, bye, hurt.
	function M.say(w: any, h: string, art: string, done: ((boolean) -> ())?): number
		local list = tree_of(w.trait).lines[art] or {}
		if #list == 0 or not api.exists(h) then if done then done(false) end return 0 end
		local i = math.random(#list)
		local f = fill(w)
		return api.voice.tell({ api.voice.entry(h, string.sub(w.voice, 2, 2), string.format("r%d_%s_%d", w.no, art, i), { f(list[i][1]), f(list[i][2]) }) }, done)
	end
	-- For the diary: how the visit ended (camp_life_deeds).
	local function visited(w: any, how: string) if api.deeds then api.deeds.visit("r" .. w.no, how, w.place) end end
	local function under(): number return if heat() >= WARY then 160 else 80 end
	local COST = { fine = function(w: any): number return w.fine end, under = under, permit = function(): number return PERMIT end, doctor = function(): number return DOCTOR end, gift = function(): number return GIFT end }
	-- They are there: the conversation begins. h: who; mate; here: whether they still stand there; go: they leave.
	function M.pleased(w: any) like(w.r, 3) keep() end -- a small kindness
	function M.meet(w: any, h: string, here: () -> boolean, go: () -> ()): any
		local r = w.r
		w.before, w.first = r.last, r.met == 0
		r.met += 1
		w.day = today()
		keep()
		log(string.format("ranger %s (%s) at %s: rel %d, met %d, last '%s', suspicion %d", w.name, w.trait, places[w.place][1], r.rel, r.met, r.last, heat()))
		local function trusted(): boolean return not r.shot and heat() < WARIER and r.rel >= (if w.trait == "s" then 20 else 8) end
		local WHEN: { [string]: (string?) -> boolean } = {
			known = function() return heat() >= KNOWN end, shot = function() return r.shot end, pair = function() return heat() >= PAIR end,
			first = function() return w.first end, new = function() return r.n > 1 end, cold = function() return heat() >= WARIER and data.fallen > 1 end,
			wary = function() return heat() >= WARY and data.fallen > 0 and (w.first or r.rel < FRIEND) end, sent = function() return w.sent == true end,
			done = function() return r.task < 0 end, task = function() return r.task > 0 end, friend = function() return r.rel >= FRIEND and not w.first end, liked = function() return r.rel >= 15 end,
			last = function(x) return w.before == x end, due = function() return w.due and not w.settled end, permit = function() return r.permit end,
			many = function() return r.fines > 1 end, trusted = trusted, favour = function() return r.favour == true or r.rel >= 60 end, fallen = function() return data.fallen > 0 or r.n > 1 end,
			bribed = function() return TRAITS[w.trait].bribe end, again = function() return w.before == "w" or w.before == "b" end,
			snack = function() return api.st().snacks > 0 end, dog = function() return #api.st().pets > 0 end, lucia = function() return api.lucia() end, jason = function() return not api.lucia() end,
			night = function() local x = api.hour() return x >= 20 or x < 6 end, day = function() local x = api.hour() return x < 20 and x >= 6 end,
		}
		local ACT: { [string]: (string?) -> () } = {
			like = function(n) like(r, tonumber(n) or 1) end, fine_up = function() w.fine = math.min(FINE_MAX, w.fine + 100) like(r, -4) end,
			healed = function() r.shot = false like(r, 25) end, report = function() r.task, r.favour = 0, true like(r, 20) end,
			condole = function() like(r, 6) end, donate = function() like(r, 10) data.heat = math.max(0, heat() - 15) end,
		}
		local END: { [string]: (string?) -> () } = {
			fine = function(n) r.fines += 1 r.last = "p" like(r, tonumber(n) or 4) end, bribe = function(n) r.last = "b" like(r, tonumber(n) or 1) end,
			pass = function(n) if w.due then r.last = "w" end like(r, tonumber(n) or 2) end, permit = function(n) r.permit, r.favour, r.last = true, nil, "" like(r, tonumber(n) or 5) end,
			pack = function() r.last = "c" like(r, 3) w.packs = true end, talked = function() if r.last ~= "t" then like(r, 1) end r.last = "" end,
			tip = function() r.last = "" if not api.tip() then tell("Diese Plätze kennst du schon alle.") end end,
			favour = function() r.last = "" if r.task <= 0 then assign(w) end api.go_place(r.task) end,
			threat = function(n) r.permit, r.last = false, "t" like(r, -35) alarm(5) if n ~= "scared" then w.stars = 1 end end,
			call = function() w.stars = 2 end,
			confess = function() r.last = "t" like(r, -80) data.heat = math.max(heat(), KNOWN + 10) w.stars = 3 end,
		}
		local function cost(what: string): number local f = (COST :: any)[what] return if f then f(w) else tonumber(what) or 0 end
		w.talk = api.talk.new({ h = h, sex = string.sub(w.voice, 2, 2), name = string.format(tr("Ranger %s"), w.name), id = "r" .. w.no, tree = tree_of(w.trait), here = here,
			fill = function(text: string): string
				return (string.gsub(fill(w)(text), "{place}", if r.task > 0 then tr(places[r.task][1]) else "?"))
			end,
			can = function(what: string, much: string?): boolean local f = WHEN[what] return f ~= nil and f(much) == true end,
			cost = cost, afford = function(what: string): boolean return if what == "snack" then api.st().snacks > 0 else api.bank(cost(what)) >= cost(what) end,
			pay = function(what: string): boolean
				if what ~= "snack" then return api.pay(cost(what)) end
				if api.st().snacks < 1 then return false end
				api.st().snacks -= 1
				api.keep()
				return true
			end,
			step = function(a: string) local f = string.split(a, " ") if ACT[f[1]] then ACT[f[1]](f[2]) keep() end end,
			mark = function(name: string, n: any)
				visited(w, name)
				local f = string.split(n.ends, " ")
				log("ranger: " .. n.ends)
				w.settled = true
				if END[f[1]] then END[f[1]](f[2]) end
				keep()
			end,
			over = function() -- once the last word is said
				if w.stars then try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), w.stars) end
				if w.packs then api.pack_up("the ranger") end
				go()
			end })
		if r.last ~= "t" then r.last = "" end
		if api.deeds then api.deeds.meet("r" .. w.no, here, h, w.place) end
		api.talk.begin(w.talk)
		return w.talk
	end
	-- They go without having got an answer: what they say, and how many stars it brings.
	function M.leaves(w: any): (string, number)
		local r = w.r
		if not w.due or w.settled then return "bye", 0 end
		if w.trait ~= "g" or w.before == "w" or r.fines > 0 or heat() >= WARY then -- only a kind one lets it go, and only once
			r.fines += 1
			r.last = "i"
			like(r, -12)
			keep()
			visited(w, "POLICE")
			return "police", 1
		end
		r.last = "w"
		like(r, -2)
		keep()
		visited(w, "WARN")
		return "warn", 0
	end

	-- ---- what you do to them ----------------------------------------------------------------------------------------------

	function M.attacked(w: any)
		w.r.shot, w.r.permit, w.r.task, w.r.last = true, false, 0, "t"
		like(w.r, -60)
		alarm(12)
		keep()
		visited(w, "HURT")
		log("ranger " .. w.name .. " was attacked")
	end
	-- w: the one of this place; nil: one of the game's own. by_you: false for an accident.
	function M.died(w: any, by_you: boolean)
		if by_you then data.fallen += 1 alarm(30) end
		if w then
			local n = w.r.n
			data.recs[w.place] = fresh(n + 1)
			data.recs[w.place].empty = today() + EMPTY_DAYS
			api.diary.ranger("r", w.no)
			visited(w, "HURT")
		end
		keep()
		log(string.format("a ranger died%s, %s. Suspicion %d, %d so far", if w then ": " .. w.name else "", if by_you then "by you" else "not by you", heat(), data.fallen))
	end
	-- Whether you did it: by hand, or with what you drive.
	function M.by_you(h: string): boolean
		local by = try("PED::GET_PED_SOURCE_OF_DEATH", "h->h", h)
		if by == api.me() or by ~= nil and by ~= NONE and by == api.current_vehicle() then return true end
		return try("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY", "h,h,b,b->b", h, api.me(), true, true) == true
	end
	function M.hurt_by_you(h: string): boolean
		return try("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY", "h,h,b,b->b", h, api.me(), true, true) == true
	end
	local HASHES = {}
	for _, l in MODELS do for _, m in l do HASHES[api.plain(vise.mm3_64(m))] = true end end
	-- The game's own rangers count too: the ones near you or in your sights are looked after until they are gone.
	local function tick_watch(ours: (string) -> boolean)
		local out, seen = buffer.create(16), {}
		local x, y, z = api.pos(api.me())
		if try("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", x, y, z, 25.0, true, true, out, false, false, false, false) == true then table.insert(seen, buffer.readstring(out, 0, 16)) end
		for _, name in { "PLAYER::GET_PLAYER_TARGET_ENTITY", "PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT" } do
			if try(name, "i32,buf->b", 0, out) == true then table.insert(seen, buffer.readstring(out, 0, 16)) end
		end
		local n = 0
		for _ in watch do n += 1 end
		for _, h in seen do
			if h ~= NONE and not watch[h] and n < 8 and api.exists(h) and HASHES[api.plain(api.model_of(h))] and not ours(h)
				and try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) ~= true then watch[h] = true n += 1 end
		end
		for h in watch do
			if not api.exists(h) or ours(h) then watch[h] = nil
			elseif try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) == true then
				watch[h] = nil
				if M.by_you(h) then M.died(nil, true) end
			end
		end
	end

	-- ---- always the same clothes --------------------------------------------------------------------------------------------

	function M.dress(w: any, h: string)
		local now = try("PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", h)
		if type(now) ~= "number" or now == 0 then return end
		if w.r.look == 0 then w.r.look = now keep() return end
		if w.r.look == now then return end
		local ok, req = pcall(api.N, "VISE::_REQUEST_MODEL_OUTFIT", "u64,u32->h", vise.mm3_64(w.model), w.r.look)
		if ok and req ~= NONE then dress = { h = h, req = req, t = 0 } else w.r.look = now end
	end
	local function tick_dress(dt: number)
		local d = dress
		if not d then return end
		d.t += dt
		local ready = try("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", d.req) == true
		if not ready and d.t < 8 then return end
		dress = nil
		if ready and api.exists(d.h) then try("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", d.h, d.req, false) end
		try("MISC::_RELEASE_OUTFIT_REQUEST", "h->", d.req)
	end

	-- ---- for the others --------------------------------------------------------------------------------------------------------

	M.fights = function(w: any): boolean return TRAITS[w.trait].fights == true end
	-- For the diary: what you know about them.
	function M.pages(): { any }
		local lines, pages = {}, {}
		local h = heat()
		for i, p in places do
			local r = data.recs[i]
			if not r then continue end
			if r.n > 1 then
				local before = person_no(i, r.n - 1)
				table.insert(lines, string.format(tr("%s: %s ist tot. %s"), tr(p[1]), if before then M.name(before) else "?", if not person_no(i, r.n) then tr("Den Posten will keiner mehr.") elseif r.met == 0 then tr("Es heißt, es kommt jemand Neues.") else ""))
			end
			local no = person_no(i, r.n)
			if no and r.met > 0 then
				local what = tr(view(r))
				if r.met > 1 then what = what .. " " .. tr(TRAITS[PEOPLE[no][3]].words) end
				if r.permit then what = what .. tr(" Du hast hier eine Genehmigung.") end
				if r.task > 0 then what = what .. string.format(tr(" Bittet dich, bei %s nach dem Rechten zu sehen."), tr(places[r.task][1])) elseif r.task < 0 then what = what .. tr(" Wartet auf deinen Bericht.") end
				table.insert(lines, string.format("%s, %s. %s", M.name(no), tr(p[1]), what))
			end
		end
		if #lines == 0 then return {} end
		if h >= PAIR then table.insert(lines, 1, tr("Sie gehen nur noch zu zweit raus. Ich sollte vorsichtig sein.")) elseif h >= WARY then table.insert(lines, 1, tr("Die Ranger sind angespannt. Man redet über die Toten.")) end
		for from = 1, #lines, 5 do table.insert(pages, { "DIE RANGER", table.concat(lines, "\n\n", from, math.min(from + 4, #lines)) }) end
		return pages
	end
	function M.tick(dt: number, ours: (string) -> boolean)
		M.sync()
		tick_dress(dt)
		look_t += dt
		if look_t < 1 or not gen then return end
		look_t = 0
		tick_watch(ours)
		local x, y = api.pos(api.me())
		for _, r in data.recs do -- the place they asked you to look at
			if r.task > 0 and dist(x, y, 0, places[r.task][2], places[r.task][3], 0) < places[r.task][4] * 0.7 then
				log("looked after " .. places[r.task][1])
				r.task = -r.task
				keep()
				tell("Hier ist alles ruhig. Das kannst du dem Ranger erzählen.")
			end
		end
	end
	M.test = { where = function(i: number): any return places[i] end, data = function() return data end, area = area, who = who, encode = encode, decode = decode } -- for the tests
	return M
end
