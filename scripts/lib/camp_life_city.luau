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
local FINE, FINE_MAX, BRIBE = 200, 500, 150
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
	local tell, show = api.tell, api.show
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
	function M.voice(kind: string, model: string): string
		local sex = if string.find(model, "^%a_f_") then "f" else "m"
		return if kind == "cop" then "p" .. sex .. "1" else "c" .. sex .. math.random(2)
	end
	local function on_file(): any return api.rangers.city() end
	-- What they say when they get there.
	function M.hello(v: any): { string }
		if v.kind == "cop" then
			local by = called
			called = false
			v.fine = math.min(FINE_MAX, FINE + 75 * on_file().n)
			return if by then { "called" } elseif on_file().n > 0 then { "again" } else { "hello" }
		end
		v.mad = vise.storage.get("no_visits") == true or math.random() < 0.25
		return if v.mad then { "pmad" } else { "phello1", "phello2", "phello3" }
	end
	function M.leaves(v: any): ({ string }, number) -- what they say, and how many stars it brings
		if v.kind == "cop" then
			if v.settled then return { "bye" }, 0 end
			on_file().n += 1
			api.rangers.keep()
			return { "ignored" }, 1
		end
		if v.mad then called = true return { "pmadgo" }, 0 end
		return { "pbye" }, 0
	end
	local function row(words: string, here: () -> boolean, fn: () -> ()) return { words, function() if here() then fn() end end } end
	function M.cop_talk(v: any, go: () -> (), here: () -> boolean)
		local function say(keys: { string }) v.t = math.min(v.t, 35) api.voice.say(v.h, v.voice, keys) end
		local function done(keys: { string }) v.settled = true say(keys) go() end
		local function stars(n: number) api.try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), n) end
		local file = on_file()
		local list: { any } = { row(string.format(tr("Bußgeld zahlen $%d"), v.fine), here, function()
			if api.pay(v.fine) then file.n += 1 api.rangers.keep() done({ "paid" }) end
		end) }
		if not v.excused then table.insert(list, row("Nur diese eine Nacht, bitte", here, function()
			v.excused = true
			if math.random() < 0.45 - 0.12 * file.n then done({ "ok" }) else say({ "no" }) end
		end)) end
		table.insert(list, row(string.format(tr("Unter der Hand $%d zustecken"), BRIBE), here, function()
			if not api.pay(BRIBE) then return end
			if math.random() < 0.4 then done({ "bribe" }) else done({ "nobribe" }) stars(2) end
		end))
		table.insert(list, row("Wo ist das Problem?", here, function() say({ "rules" }) end))
		table.insert(list, row("Harte Schicht?", here, function() v.chat = (v.chat or 0) % 2 + 1 say({ "chat" .. v.chat }) end))
		table.insert(list, row("Camp abbauen", here, function() done({ "pack" }) api.pack_up("the police") end))
		table.insert(list, row("Drohen", here, function() file.n += 1 api.rangers.keep() done({ "threat" }) stars(2) end))
		show(list)
	end
	function M.passer_talk(v: any, go: () -> (), here: () -> boolean)
		local function say(keys: { string }) v.t = math.min(v.t, 60) api.voice.say(v.h, v.voice, keys) end
		local function snack(): boolean
			if v.ate then say({ "full" }) return false end
			if api.st().snacks < 1 then tell("Du hast keine Snacks mehr.") return false end
			api.st().snacks -= 1
			api.keep()
			v.ate = true
			return true
		end
		if v.mad then
			show({
				row("Ich bin morgen wieder weg", here, function()
					if v.asked then say({ "pmad" }) return end
					v.asked = true
					if math.random() < 0.5 then v.mad = false say({ "pcalm" }) go() else say({ "pmad" }) end
				end),
				row(string.format(tr("Snack anbieten (%d da)"), api.st().snacks), here, function() if snack() then v.mad = false say({ "pcalm" }) go() end end),
				row("$50 für die Störung", here, function() if api.pay(50) then v.mad = false say({ "pcalm" }) go() end end),
				row("Geh weiter", here, function() called = true say({ "pmadgo" }) go() end),
			})
			return
		end
		show({
			row("Wohnst du hier in der Nähe?", here, function() say({ "plive" }) end),
			row("Was gibt's Neues in der Stadt?", here, function() v.news = (v.news or math.random(2)) % 2 + 1 say({ "pnews" .. v.news }) end),
			row("Gibt es hier Ärger, wenn ich bleibe?", here, function() say({ "ptip" }) end),
			row(string.format(tr("Snack anbieten (%d da)"), api.st().snacks), here, function() if snack() then say({ "peat" }) end end),
			row("Verabschieden", here, function() say({ "pbye" }) go() end),
		})
	end
	return M
end
