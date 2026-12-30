-- Immersive Camping: in the city. No deer and no rangers there: passers-by stop at the camper, and the police send you on.
-- Where the city and the towns are: squares of 200 m, "row: from_to, from_to". Made from how close together the shops, houses
-- and stations of "GTA VI Landmarks Data" (CC BY 4.0, gtadb.org and contributors) stand; approximate.
local SQUARES = [[
-34:-33_-32,-16_-15 -33:-33_-31,-16_-14 -32:-34_-31,-16_-13 -31:-33_-32,-15_-12 -30:-14_-12
-29:-14_-11 -28:-13_-10 -27:-13_-12,-10_-9 -26:-12_-10 -19:-26_-24,-14_-13,-9_-7
-18:-27_-23,-15_-8 -17:-27_-23,-16_-10 -16:-27_-24,-17_-11 -15:-27_-26,-17_-11 -14:-15_-15,-11_-9
-13:-11_-8,-5_-5 -12:-12_-4 -11:-12_-4 -10:-12_-4 -9:-11_-4
-8:-11_-3 -7:-11_-1 -6:-10_0 -5:-11_1 -4:-12_0
-3:-13_-1,8_10 -2:-35_-33,-15_-1,7_11 -1:-36_-33,-16_0,6_11 0:-37_-32,-15_1,6_11 1:-37_-35,-32_-32,-14_1,6_11
2:-36_-34,-32_-32,-14_0,6_11 3:-36_-34,-13_-1,6_11 4:-11_-1,6_11 5:-10_-1,6_11 6:-9_-1,5_11
7:-7_-1,5_10 8:-6_-1,5_10 9:-6_0,5_10 10:-5_0,4_10 11:-4_0,4_9
12:-8_-6,-3_0,5_9 13:-9_-5,5_8 14:-9_-5,6_7 15:-32_-32,-8_-5 16:-33_-32
17:-34_-31 18:-35_-31,-11_-11 19:-35_-31,-14_-13,-1_1 20:-35_-31,-15_-13,-2_1 21:-34_-31,-16_-14,-2_1
22:-33_-31,-16_-14 23:-15_-14 31:-7_-5 32:-29_-29,-7_-5 33:-30_-28,-7_-5
34:-30_-28]]
local SIDE = 200
local TREES = require("camp_life_rangers_trees").city
local FINE, FINE_MAX, BRIBE, SMALL = 200, 500, 150, 50
local PASSERS_N = 3 -- so many of them have a conversation of their own; the angry neighbor is another one
local COPS = { "s_m_x_bv_policeambient_00", "s_f_x_bv_policeambient_00" }
local PASSERS = { "a_m_x_aa_genpop_casual_mixed_mid_00", "a_f_x_aa_genpop_casual_mixed_mid_00", "a_m_x_aa_genpopcuban_casual_mixed_mid_00",
	"a_f_x_aa_genpopcuban_casual_mixed_mid_00", "a_m_x_aa_genpopbasic_mixed_mixed_low_00", "a_f_x_aa_genpopbasic_mixed_mixed_low_00",
	"a_m_o_aa_genpopretireecasual_mixed_mixed_mid_00", "a_f_o_aa_genpopretireecasual_mixed_mixed_mid_00" }
local rows: { [number]: { { number } } } = {}
for j, runs in string.gmatch(SQUARES, "(%-?%d+):(%S+)") do
	local list = {}
	for a, b in string.gmatch(runs, "(%-?%d+)_(%-?%d+)") do table.insert(list, { tonumber(a) :: number, tonumber(b) :: number }) end
	rows[tonumber(j) :: number] = list
end

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local last: number? = nil -- the passer-by who came last
	local called = false -- a neighbour has had enough

	function M.here(x: number, y: number): boolean
		local i = math.floor(x / SIDE)
		for _, r in rows[math.floor(y / SIDE)] or {} do if i >= r[1] and i <= r[2] then return true end end
		return false
	end
	-- How much a visit is due, against the others.
	function M.weights(night: boolean, wild: boolean, sign: boolean, done: boolean): (number, number)
		local passer = if sign then 6 elseif night then 15 else 45 -- the sign keeps the curious away, not the angry
		local cop = if done or not wild then 0 elseif called then 400 elseif night then 22 else 14
		return passer, cop
	end
	function M.new_camp() called = false end
	function M.model(kind: string): string
		local list = if kind == "cop" then COPS else PASSERS
		return list[math.random(#list)]
	end
	local function on_file(): any return api.rangers.city() end
	local function sex_of(model: string): string return if string.find(model, "^%a_f_") then "f" else "m" end
	-- One of the things they say by the way: remind, police, bye.
	function M.say(v: any, art: string, done: ((boolean) -> ())?)
		local list = (TREES[v.who] or { lines = {} }).lines[art] or {}
		if #list == 0 or not api.exists(v.h) then if done then done(false) end return end
		local i = math.random(#list)
		api.voice.tell({ api.voice.entry(v.h, v.sex, string.format("%s%s_%s_%d", v.who, v.sex, art, i), list[i]) }, done)
	end
	-- They are there: the conversation begins. here: whether they still stand there; go: they leave.
	function M.meet(v: any, here: () -> boolean, go: () -> ()): any
		local file = on_file()
		v.sex = sex_of(v.name)
		if v.kind == "cop" then
			v.who, v.called, called = "cop", called, false
			v.fine = math.min(FINE_MAX, FINE + 75 * file.n)
		else
			v.mad = vise.storage.get("no_visits") == true or math.random() < 0.25
			if v.mad then v.who = "mad" else
				last = if last then last % PASSERS_N + 1 else math.random(PASSERS_N) -- another one than the last time
				v.who = "pass" .. last
			end
		end
		local COST: { [string]: number } = { fine = v.fine or FINE, small = SMALL, bribe = BRIBE }
		local function cost(what: string): number return COST[what] or tonumber(what) or 0 end
		local WHEN: { [string]: () -> boolean } = {
			called = function() return v.called == true end, sent = function() return v.sent == true end, again = function() return file.n > 0 end, many = function() return file.n > 1 end,
			night = function() local x = api.hour() return x >= 20 or x < 6 end, snack = function() return api.st().snacks > 0 end, dog = function() return #api.st().pets > 0 end,
			lucia = function() return api.lucia() end, jason = function() return not api.lucia() end,
		}
		local function noted() file.n += 1 api.rangers.keep() end
		local tree = TREES[v.who]
		v.talk = api.talk.new({ h = v.h, sex = v.sex, name = if v.kind == "cop" then "Polizei" else "Passant", id = v.who .. v.sex, tree = tree.tree, here = here,
			can = function(what: string): boolean local f = WHEN[what] return f ~= nil and f() end,
			cost = cost, afford = function(what: string): boolean return if what == "snack" then api.st().snacks > 0 else api.bank(cost(what)) >= cost(what) end,
			pay = function(what: string): boolean
				if what ~= "snack" then return api.pay(cost(what)) end
				if api.st().snacks < 1 then return false end
				api.st().snacks -= 1
				api.keep()
				return true
			end,
			step = function() end,
			mark = function(name: string, n: any)
				if api.deeds then api.deeds.visit(v.who, name) end -- for the diary
				local kind = string.split(n.ends, " ")[1]
				api.log("city: " .. v.who .. " " .. n.ends)
				v.settled = true
				if kind == "fine" or kind == "threat" then noted() elseif kind == "call" then called = true end
			end,
			over = function(n: any)
				local f = string.split(n.ends, " ")
				if f[1] == "pack" then
					if f[2] == "tip" then api.tip() end
					api.pack_up("the police")
				elseif f[1] == "threat" then api.try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), 2)
				elseif v.kind == "passer" and f[1] ~= "talked" and f[1] ~= "calm" and f[1] ~= "call" then api.deeds.run(n.ends, { id = v.who, name = tr("Die Person"), node = "" }) end
				go()
			end })
		if api.deeds then api.deeds.meet(v.who, here, v.h) end
		api.talk.begin(v.talk)
		return v.talk
	end
	function M.leaves(v: any): (string, number) -- without an answer: what they say, and how many stars it brings
		if v.settled then return "bye", 0 end
		if v.kind == "cop" then
			on_file().n += 1
			api.rangers.keep()
			if api.deeds then api.deeds.visit("cop", "POLICE") end
			return "police", 1
		end
		if v.mad then called = true end
		return "bye", 0
	end
	return M
end
