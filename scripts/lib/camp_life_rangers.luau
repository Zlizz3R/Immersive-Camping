-- Immersive Camping: the rangers. Every place has one of its own, with a name, a voice and a character, who remembers you. Kill one
-- and the post stays empty for two days; then somebody new comes, and all of them grow wary. After the second one nobody
-- takes the post any more.
-- What they know of you is kept in the story save, apart from the camper's data.
local LINES = require("camp_life_lines")
local PEOPLE = LINES.rangers -- { surname, voice, character }: one for each place, then the ones who come after them
local tr = require("camp_life_text")
local BLOB = "Camp Life Rangers"
local FINE, FINE_MAX, PERMIT, GIFT = 150, 500, 500, 100
local EMPTY_DAYS, COOL = 2, 3 -- how long a post stays empty; how much of the suspicion goes each day
local WARY, WARIER, PAIR, KNOWN = 20, 55, 85, 115 -- suspicion: a warning, cold, two of them come, and they call the police
local FRIEND = 40
-- s strict, g good-natured, k takes money, j new to the job, a close to retiring: how easily they let you off, take money, get scared
local TRAITS = {
	s = { off = 0.15, bribe = 0, scared = 0, fights = true, words = "Nimmt alles sehr genau." },
	g = { off = 0.75, bribe = 0.2, scared = 0.1, words = "Hat ein gutes Herz." },
	k = { off = 0.45, bribe = 0.95, scared = 0, fights = true, words = "Hat nichts gegen einen Schein unter der Hand." },
	j = { off = 0.6, bribe = 0.3, scared = 0.6, words = "Neu im Dienst und etwas unsicher." },
	a = { off = 0.6, bribe = 0.35, scared = 0, fights = true, words = "Macht den Job schon ewig und will nur seine Ruhe." },
}
local MODELS = { m = { "s_m_x_aa_parkranger_00", "s_m_x_aa_wildernessranger_00" }, f = { "s_f_x_aa_parkranger_00" } }
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = {}
	local try, dist, log, tell, show = api.try, api.dist, api.log, api.tell, api.show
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
				table.insert(out, string.format("%d,%d,%d,%d,%s,%d,%d,%d,%d,%d,%d", i, r.n, math.round(r.rel), math.min(r.met, 999), r.last, r.fines, if r.permit then 1 else 0, r.task, if r.shot then 1 else 0, r.look, r.empty))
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
				d.recs[i] = { n = math.max(1, n(2)), rel = n(3), met = n(4), last = p[5], fines = n(6), permit = n(7) == 1, task = n(8), shot = n(9) == 1, look = n(10), empty = n(11) }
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
		return { place = i, name = PEOPLE[no][1], words = (TRAITS :: any)[PEOPLE[no][3]].words, view = view(r), met = r.met, permit = r.permit, friend = r.rel >= FRIEND and h < WARIER,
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
	-- They are there: what they say first. The second one follows the first.
	function M.hello(w: any): ({ string }, { string }?)
		local h, r = heat(), w.r
		local first = r.met == 0
		r.met += 1
		local last = r.last
		w.before = last
		r.last = ""
		w.day = today()
		keep()
		log(string.format("ranger %s (%s) at %s: rel %d, met %d, last '%s', suspicion %d", w.name, w.trait, places[w.place][1], r.rel, r.met, last, h))
		local name = "#" .. w.no
		if h >= KNOWN then w.calls = true return { "know" } end
		if r.shot then return { "shot" } end
		if h >= PAIR then return { "wary3" }, { "pair" } end
		if first and r.n > 1 then return { name }, { "new" } end
		if h >= WARIER and data.fallen > 1 then if first then return { name }, { "wary2" } end return { "wary2" } end
		if h >= WARY and data.fallen > 0 and (first or r.rel < FRIEND and math.random() < 0.6) then
			if first then return { name }, { "wary1" } end
			return { "wary1" }
		end
		if first then return { name }, if w.due then { "hello" } else { "site" } end
		if r.rel >= FRIEND then return { "friend1", "friend2" } end
		if last == "t" then return { "backthreat" } end
		if not w.due then return if r.permit then { "permit" } else { "site" } end
		if last == "b" and w.trait == "k" then return { "backbribe" } end
		if r.fines > 1 then return { "back" }, { "more" } end
		return if last == "p" then { "backpaid" } elseif last == "w" then { "backwarn" } else { "back" }
	end
	-- They go without having got an answer.
	function M.leaves(w: any): { string }
		local r = w.r
		if not w.due or w.settled then return if r.rel >= 15 then { "byefriend" } else { "bye" } end
		if w.trait ~= "g" or w.before == "w" or r.fines > 0 or heat() >= WARY then -- only a kind one lets it go, and only once
			r.fines += 1
			r.last = "i"
			like(r, -12)
			keep()
			w.police = true
			return { "police" }
		end
		r.last = "w"
		like(r, -2)
		keep()
		return { "warn" }
	end

	-- ---- what you do to them ----------------------------------------------------------------------------------------------

	local function alarm(n: number) data.heat = math.min(200, heat() + n) end
	function M.attacked(w: any)
		w.r.shot, w.r.permit, w.r.task, w.r.last = true, false, 0, "t"
		like(w.r, -60)
		alarm(12)
		keep()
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

	-- ---- talking ------------------------------------------------------------------------------------------------------------

	-- v: the visit (h, w, ...). go: they leave. here: whether they are still there.
	function M.talk(v: any, go: () -> (), here: () -> boolean)
		local w = v.w
		local r, t = w.r, (TRAITS :: any)[w.trait]
		local h = heat()
		local function say(keys: { string }) v.t = math.min(v.t, 35) api.voice.say(v.h, w.voice, keys) end
		local function row(words: string, fn: () -> ()) return { words, function() if here() then fn() keep() end end } end
		local function settle(keys: { string }, last: string, rel: number)
			w.settled, r.last = true, last
			like(r, rel)
			say(keys)
			go()
		end
		local function once(key: string): boolean if w[key] then return false end w[key] = true return true end

		local function fallen()
			say(if r.n > 1 then { "fallen3" } elseif data.fallen > 1 then { "fallen2" } else { "fallen1" })
			show({
				row("Mein Beileid", function()
					if h < WARIER and not r.shot then if once("condoled") then like(r, 6) end say({ "condole" }) else like(r, -3) say({ "condoleno" }) end
				end),
				row(string.format(tr("$%d für die Familie geben"), GIFT), function()
					if h >= PAIR or r.shot then like(r, -3) say({ "donateno" }) return end
					if w.gave then say({ "condole" }) return end
					if api.pay(GIFT) then w.gave = true like(r, 10) data.heat = math.max(0, heat() - 15) say({ "donate" }) end
				end),
				row("Ich war das", function()
					r.last = "t"
					like(r, -80)
					data.heat = math.max(heat(), KNOWN + 10)
					say({ "confess" })
					try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), 3)
					go()
				end),
				{ "Zurück", function() if here() then M.talk(v, go, here) end end },
			})
		end
		local function permit()
			if r.permit then say({ "permit" }) return end
			if r.shot or h >= WARIER or r.rel < (if w.trait == "s" then 20 else 8) then say({ "permitno" }) return end
			if r.favour or r.rel >= 60 then r.permit, r.favour, w.settled, w.due = true, nil, true, false say({ "permitfree" }) return end
			say({ "permitoffer" })
			show({
				row(string.format(tr("Genehmigung kaufen $%d"), PERMIT), function()
					if api.pay(PERMIT) then r.permit, w.settled, w.due = true, true, false like(r, 5) say({ "permitok" }) end
				end),
				{ "Doch nicht", function() end },
			})
		end
		local function task()
			if r.task > 0 then say({ "taskopen" }) api.go_place(r.task) return end
			if r.rel < 0 or r.shot or h >= WARIER then say({ "taskno" }) return end
			local list = {} -- one of the five nearest places
			for i, p in places do if i ~= w.place then table.insert(list, { i = i, d = dist(places[w.place][2], places[w.place][3], 0, p[2], p[3], 0) }) end end
			table.sort(list, function(a, b) return a.d < b.d end)
			r.task = list[math.random(5)].i
			like(r, 2)
			say({ "task" })
			api.go_place(r.task)
		end
		local function more()
			local rows = { row("Wie läuft's?", function()
				if r.rel >= FRIEND and once("told") then say({ "friendtalk" }) return end
				w.story = (w.story or math.random(2)) % 2 + 1
				if once("asked") then like(r, 3) end
				say({ w.trait .. w.story })
			end) }
			if data.fallen > 0 or r.n > 1 then table.insert(rows, row("Was ist mit den Rangern passiert?", fallen)) end
			if r.task < 0 then table.insert(rows, row("Ich war dort, alles ruhig", function() r.task, r.favour = 0, true like(r, 20) say({ "taskdone" }) end))
			else table.insert(rows, row(if r.task > 0 then "Wo sollte ich noch mal hin?" else "Kann ich dir helfen?", task)) end
			table.insert(rows, row("Genehmigung für diese Gegend", permit))
			table.insert(rows, row(string.format(tr("Snack anbieten (%d da)"), api.st().snacks), function()
				if r.shot or r.rel < -20 or h >= PAIR then say({ "snackno" }) return end
				if w.ate then say({ "full" }) return end
				if api.st().snacks < 1 then tell("Du hast keine Snacks mehr.") return end
				api.st().snacks -= 1
				api.keep()
				w.ate = true
				like(r, 5)
				say({ "snack" })
			end))
			if r.rel >= FRIEND then table.insert(rows, row("Kennst du einen geheimen Platz?", function() if api.tip() then say({ "tip" }) else say({ "friendtalk" }) end end)) end
			if r.rel < 0 then table.insert(rows, row("Tut mir leid wegen letztem Mal", function()
				if once("sorry2") and math.random() < 0.6 and h < PAIR then r.shot = false like(r, 25) say({ "sorryok" }) else say({ "sorryno" }) end
			end)) end
			table.insert(rows, row("Wo darf ich denn stehen?", function() say({ "rules" }) end))
			table.insert(rows, { "Zurück", function() if here() then M.talk(v, go, here) end end })
			show(rows)
		end

		if not w.due or w.settled then
			show({ row("Reden", more), row("Verabschieden", function() like(r, 1) say(if r.rel >= 15 then { "byefriend" } else { "bye" }) go() end) })
			return
		end
		local rows: { any } = { row(string.format(tr("Strafe zahlen $%d"), w.fine), function()
			if api.pay(w.fine) then r.fines += 1 settle({ "paid" }, "p", 4) end
		end) }
		local under = if h >= WARY then 160 else 80
		if not w.bribed then table.insert(rows, row(string.format(tr("Unter der Hand $%d zustecken"), under), function()
			w.bribed = true
			if math.random() < t.bribe + (if t.bribe > 0 then r.rel / 200 - h / 200 else 0) then
				if api.pay(under) then settle({ "bribe" }, "b", if w.trait == "k" then 6 else 1) else w.bribed = nil end
			else w.fine = math.min(FINE_MAX, w.fine + 100) like(r, -8) say({ "nobribe" }) end
		end)) end
		if not w.excused then table.insert(rows, row("Herausreden", function()
			w.excused = true
			if math.random() < t.off + r.rel / 150 - h / 120 + (if api.count() >= 20 then 0.2 else 0) then settle({ "ok1", "ok2" }, "w", 1)
			else like(r, -2) say({ "no" }) end
		end)) end
		if not w.sorry then table.insert(rows, row("Ehrlich entschuldigen", function()
			w.sorry = true
			if math.random() < 0.25 + t.off / 2 + r.rel / 150 - h / 120 - r.fines * 0.08 then settle({ "sorry" }, "w", 4) else say({ "no" }) end
		end)) end
		table.insert(rows, row("Reden", more))
		table.insert(rows, row("Camp abbauen", function()
			settle({ "pack" }, "c", 3)
			api.pack_up("the ranger")
		end))
		table.insert(rows, row("Drohen", function() -- some are scared; the others call the police
			local scared = math.random() < t.scared and h < PAIR
			r.permit = false
			settle(if scared then { "scared" } else { "threat" }, "t", -35)
			alarm(5)
			if not scared then try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), 1) end
		end))
		show(rows)
	end

	-- ---- for the others --------------------------------------------------------------------------------------------------------

	M.fights = function(w: any): boolean return (TRAITS :: any)[w.trait].fights == true end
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
				if r.met > 1 then what = what .. " " .. tr((TRAITS :: any)[PEOPLE[no][3]].words) end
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
