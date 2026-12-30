-- Immersive Camping: things fixed to a camper by the camp's workshop. The game has no bodywork for campers, so these are things of the game,
-- held on the camper without any weight or hardness: they come and go with it and stay on while you drive (the user's wish, 29 December 2026).
-- Each has its place, and in one place there is one thing: so nothing gets into the way of another. What a camper has is in
-- vise.storage: "fit_<slot>" = { model, on = "roof_mid=gator,flag=us", has = "roof_mid.gator,flag.us" }.
local P, Q, PI = "prop_am_", math.pi / 2, math.pi
-- How the four are built, as they see themselves: the top of the roof, where its flat part begins and ends, half its width, the back wall
-- and how high things hang on it, how low the bumper is, and the nose: how far ahead and how high;
-- pillar: where the windscreen ends at the side, rung: where a ladder stands at the side without the door,
-- wall: 1 where that is the right one; lift: how much higher the bull bar has to be than on the big ones.
local BODY: { [string]: any } = {
	["0x2559BA9E0E35B891"] = { top = 2.05, from = -6.40, to = 2.00, half = 1.25, back = -6.78, hang = 0.55, low = 0.0, spare = -0.05, pillar = 2.90, rung = -4.4, nose = 3.64, high = 0.12, ball = { -6.95, -0.53 }, eggs = { -6.88, -0.84 }, big = -0.72, under = -0.62, tail = { -1.279, -1.520, -0.982 } }, -- Trotter -- vise-validate: model-hash
	["0x071F190F26C024CC"] = { top = 2.04, from = -5.90, to = 2.00, half = 1.25, back = -6.20, hang = 0.55, low = 0.0, pillar = 3.05, rung = -4.0, nose = 3.90, high = 0.38, ball = { -6.19, -0.38 }, eggs = { -6.15, -0.70 }, big = -0.50, under = -0.62, tail = { 1.471, -1.798, -0.593 } }, -- Moocher -- vise-validate: model-hash
	["0x21D5061307A28EDC"] = { top = 1.91, from = -3.00, to = 0.00, half = 1.00, back = -3.42, hang = 0.70, low = 0.10, pillar = 1.25, rung = -1.9, wall = 1, lift = 0.35, nose = 2.52, high = 0.25, ball = { -3.60, -0.08 }, eggs = { -3.58, -0.24 }, big = -0.06, under = -0.45, tail = { 1.094, -0.921, -0.226 }, mid = -0.75, fore = 1.0, front = 1.74 }, -- Journey -- vise-validate: model-hash
	["0x2D3AD15FD56BCBC0"] = { top = 1.44, from = -3.95, to = 2.60, half = 1.15, back = -4.45, hang = 0.62, low = -0.30, spare = 0.10, rung = -2.6, nose = 3.70, high = 0.60, eggs = { -4.6, -0.80 }, big = -0.65, under = -0.75, van = true }, -- Voyager -- vise-validate: model-hash
}
local function mid(b: any): number return b.mid or (b.from + b.to) / 2 end
local function fore(b: any): (number, number) return b.fore or b.to, b.front or b.top end -- the Journey is lower in front
-- Up the pillar beside the windscreen: a wide piece below, the pipe with its bend to the front above it. A caravan has no engine to breathe for.
local function snorkel(b: any, both: boolean): any
	if b.van then return nil end
	local out, z = {}, (b.front or b.top) - 1.15
	for _, side in if both then { 1, -1 } else { 1 } do
		table.insert(out, { "roof_pipe_02a", side * (b.half + 0.12), b.pillar, z - 0.60, 0, 0, 0 })
		table.insert(out, { "roof_pipe_01a", side * (b.half + 0.12), b.pillar, z, 0, 0, Q })
	end
	return out
end
-- { place, items = { { key, name, price, its things on this body: { model, x, y, z, turned about x, y, z } } } }. A thing faces its own -Y.
local PLACES: { [string]: any } = {
	roof_front = {
		{ "lamps", "Scheinwerferleiste", 850, function(b: any): any
			local y, z = fore(b)
			local out = {}
			for i = -2, 2 do table.insert(out, { "worklight_01b", i * b.half * 0.38, y - 0.1, z, -0.12, 0, PI }) end
			return out
		end },
		{ "speakers", "Konzertboxen", 1400, function(b: any): any local y, z = fore(b) return { { "speaker_stage_01a", -0.45, y - 0.3, z, 0, 0, PI }, { "speaker_stage_01a", 0.45, y - 0.3, z, 0, 0, PI } } end },
		{ "cones", "Blinkende Leitkegel", 180, function(b: any): any local y, z = fore(b) return { { "roadcone_light_01a", -b.half + 0.3, y - 0.2, z, 0, 0, 0 }, { "roadcone_light_01a", b.half - 0.3, y - 0.2, z, 0, 0, 0 } } end },
		{ "gnome", "Gartenzwerg als Galionsfigur", 120, function(b: any): any local y, z = fore(b) return { { "gnome_01a", 0.1, y - 0.1, z, 0, 0, PI } } end },
		{ "skull", "Riesenschädel", 1900, function(b: any): any local y, z = fore(b) return { { "excon_halloween_skull_xl_01a", 0, y - (if b.fore then -0.2 else 1.0), z + 0.82, 0, 0, PI } } end },
	},
	roof_mid = {
		{ "solar", "Solaranlage", 2400, function(b: any): any return { { "solarpanel_03a", -0.22, mid(b) - 0.2, b.top, 0, 0, Q } } end },
		{ "flamingo", "Flamingo", 350, function(b: any): any return { { "inflatable_flamingo_01a", 0, mid(b), b.top, 0, 0, PI } } end },
		{ "gator", "Alligator", 350, function(b: any): any return { { "inflatable_alligator_01a", 0, mid(b), b.top + 0.02, 0, 0, PI } } end },
		{ "turtle", "Schildkröte", 350, function(b: any): any return { { "inflatable_turtle_01a", 0, mid(b), b.top + 0.08, 0, 0, PI } } end },
		{ "weiner", "Riesenwürstchen", 390, function(b: any): any return { { "inflatable_weiner_01a", 0, mid(b), b.top, 0, 0, 0 } } end },
		{ "boat", "Ruderboot", 1100, function(b: any): any return { { "boat_row_03a", 0, mid(b) + (if b.fore then 0.4 else 0), b.top + 0.62, 0, PI, 0 } } end },
		{ "sofa", "Dachterrasse mit Sofa", 700, function(b: any): any
			local y = mid(b)
			return { { "sofa_01a_3s", 0, y - 0.6, b.top, 0, 0, PI }, { "gnome_03a", b.half - 0.5, y + 0.9, b.top, 0, 0, 0.4 } }
		end },
	},
	roof_side = {
		{ "boards", "Surfbretter", 900, function(b: any): any
			local y = mid(b) - 1.6
			return { { "surfboard_02a", b.half - 0.40, y, b.top + 0.16, -Q, 0, 0 }, { "surfboard_01a", b.half - 0.42, y + 0.4, b.top + 0.44, -Q, 0, 0 } }
		end },
		{ "board", "Kurzes Surfbrett", 420, function(b: any): any return { { "surfboard_03a", b.half - 0.36, mid(b) - 0.9, b.top + 0.14, -Q, 0, 0 } } end },
		{ "paddles", "Paddel", 160, function(b: any): any return { { "kayak_paddle_01a", b.half - 0.18, mid(b), b.top + 0.08, 0, 0, Q }, { "kayak_paddle_01a", b.half - 0.38, mid(b) + 0.2, b.top + 0.08, 0, 0, Q } } end },
	},
	roof_rear = {
		{ "luggage", "Dachgepäck", 600, function(b: any): any
			local y = b.from + 0.75
			if b.fore then return { { "farm_tarp_rolled_01a", 0.04, y - 0.3, b.top, 0, 0, 0 }, { "luggage_06a", -0.4, y + 0.6, b.top, 0, 0, 0.1 } } end
			return { { "farm_tarp_rolled_01a", 0.04, y - 0.3, b.top, 0, 0, 0 }, { "luggage_06a", -0.55, y + 0.6, b.top, 0, 0, 0.1 }, { "crate_plastic_08a", 0.2, y + 0.65, b.top, 0, 0, 0 }, { "luggage_06a", -0.5, y + 1.1, b.top, 0, 0, -0.05 } }
		end },
		{ "box", "Dachbox XXL", 950, function(b: any): any return { { "crate_metal_01a", 0, b.from + 0.7, b.top, 0, 0, 0 } } end },
		{ "dish", "Satellitenschüssel", 750, function(b: any): any return { { "satellite_dish_04a", -0.45, b.from + 0.8, b.top, 0, 0, PI } } end },
		{ "ac", "Dicke Klimaanlage", 1300, function(b: any): any return { { "aircon_m_01a", -0.15, b.from + 0.8, b.top, 0, 0, 0 } } end },
		{ "tyres", "Zwei Ersatzreifen", 480, function(b: any): any return { { "tyre_new_01a", -0.5, b.from + 0.7, b.top, 0, 0, 0 }, { "tyre_new_01a", 0.5, b.from + 0.75, b.top, 0, 0, 0.6 } } end },
		{ "barrel", "Holzfass", 260, function(b: any): any return { { "barrel_wood_01a", 0, b.from + 0.7, b.top, 0, 0, 0 } } end },
	},
	roof_edge = {
		{ "bulbs", "Lichterketten", 500, function(b: any): any
			-- short ones with a bulb each: the long ones hang on the wall of the camp, and it would take these for its own
			local out, n = {}, math.min(5, math.floor((b.to - b.from) / 1.6))
			for _, side in { 1, -1 } do for i = 0, n do table.insert(out, { "festoonlight_01d", side * (b.half + 0.08), b.from + i * (b.to - b.from - 1.0) / n, b.top - 0.02, 0, 0, Q }) end end
			return out
		end },
	},
	flag = {
		{ "us", "USA", 200, function(b: any): any return { { "flagpole_wall_us_01a", -b.half + 0.5, b.back, b.top - 0.9, 0, 0, 0 } } end },
		{ "leonida", "Leonida", 200, function(b: any): any return { { "flagpole_wall_leonida_state_01a", -b.half + 0.5, b.back, b.top - 0.9, 0, 0, 0 } } end },
		{ "mexico", "Mexiko", 200, function(b: any): any return { { "flagpole_wall_mexico_01a", -b.half + 0.5, b.back, b.top - 0.9, 0, 0, 0 } } end },
		{ "two", "USA und Leonida", 380, function(b: any): any return { { "flagpole_wall_us_01a", -b.half + 0.5, b.back, b.top - 0.9, 0, 0, 0 }, { "flagpole_wall_leonida_state_01a", b.half - 0.5, b.back, b.top - 0.9, 0, 0, 0 } } end },
	},
	rear_wall = {
		{ "wheel", "LKW-Ersatzrad", 800, function(b: any): any return { { "scrap_truck_wheel_01a", b.spare or 0, b.back, b.hang, Q, 0, 0 } } end },
		{ "tyre", "Nackter LKW-Reifen", 350, function(b: any): any return { { "scrap_truck_tyre_01a", b.spare or 0, b.back, b.hang, Q, 0, 0 } } end },
		{ "ring", "Rettungsring", 150, function(b: any): any return { { "life_ring_01a", b.spare or 0, b.back, b.hang, 0, 0, 0 } } end },
		{ "hoop", "Basketballkorb", 420, function(b: any): any return { { "basketball_hoop_01d", b.spare or 0, b.back - 0.16, b.top - 0.75, 0, 0, 0 } } end },
	},
	rear_low = {
		{ "cans", "Reservekanister", 250, function(b: any): any return { { "jerrycan_01a", -b.half + 0.22, b.back - 0.10, b.low, 0, 0, 0 }, { "jerrycan_01a", -b.half + 0.58, b.back - 0.10, b.low, 0, 0, 0 } } end },
		{ "gas", "Gasflaschen", 420, function(b: any): any return { { "tank_gas_05b", -b.half + 0.18, b.back - 0.16, b.low, 0, 0, 0 }, { "tank_gas_05b", -b.half + 0.48, b.back - 0.16, b.low, 0, 0, 0 } } end },
		{ "cooler", "Kühlbox am Heck", 300, function(b: any): any return { { "coolbox_01a", -b.half + 0.5, b.back - 0.26, b.low, 0, 0, 0 } } end },
	},
	pipes = {
		{ "stacks", "LKW-Rohre am Heck", 1600, function(b: any): any return { { "scrap_truck_exhaust_01a", b.half + 0.05, b.back - 0.1, b.top - 0.75, 0, Q, 0 }, { "scrap_truck_exhaust_01a", -b.half - 0.05, b.back - 0.1, b.top - 0.75, 0, Q, 0 } } end },
		{ "towers", "Schornsteine", 2600, function(b: any): any return { { "scrap_truck_exhaust_01a", b.half + 0.05, b.back - 0.1, b.top + 0.25, 0, Q, 0 }, { "scrap_truck_exhaust_01a", -b.half - 0.05, b.back - 0.1, b.top + 0.25, 0, Q, 0 } } end },
	},
	hook = {
		{ "hitch", "Anhängerkupplung", 1200, function(b: any): any return if b.van then nil else { { "dumbbell_01a", 0, b.ball[1], b.ball[2] + 0.06, 0, Q, 0 } } end },
		{ "eggs", "Truckeier", 115, function(b: any): any return { { "football_01a", -0.1, b.eggs[1], b.eggs[2], 0, Q, 0 }, { "football_01a", 0.1, b.eggs[1], b.eggs[2] - 0.03, 0, Q, 0 } } end },
		{ "eggs_big", "Riesige Camper-Eier", 260, function(b: any): any return { { "swissball_01a", -0.4, b.eggs[1] - 0.4, b.big + 0.06, 0, 0, 0 }, { "swissball_01a", 0.4, b.eggs[1] - 0.4, b.big, 0, 0, 0 } } end },
	},
	nose = {
		{ "horns", "Geweih", 400, function(b: any): any return { { "trophy_deer_antler_02a", 0, b.nose, b.high, 0, 0, PI } } end },
		{ "deer", "Hirschkopf", 650, function(b: any): any return { { "trophy_deer_01a", 0, b.nose, b.high, 0, 0, PI } } end },
		{ "ring", "Rettungsring", 150, function(b: any): any return { { "life_ring_01a", 0, b.nose, b.high + 0.1, 0, 0, PI } } end },
		{ "tyre", "Ersatzreifen", 240, function(b: any): any return { { "tyre_new_01a", 0, b.nose, b.high + 0.1, -Q, 0, 0 } } end },
	},
	bull = {
		{ "hoops", "Bullenfänger", 650, function(b: any): any
			if b.van then return nil end
			local out = {}
			for i = -1, 1 do table.insert(out, { "bikerack_02a", i * b.half * 0.5, b.nose + 0.12, b.high - 0.80 + (b.lift or 0), 0, 0, 0 }) end
			return out
		end },
		{ "bars", "Kuhfänger", 900, function(b: any): any return if b.van then nil else { { "barrier_metal_01a", 0, b.nose + 0.24, b.high - 0.95 + (b.lift or 0), 0, 0, 0 } } end },
		{ "tyres", "Rammschutz aus Reifen", 720, function(b: any): any
			if b.van then return nil end
			local out = {}
			for i = -1, 1 do table.insert(out, { "tyre_new_01a", i * 0.70, b.nose + 0.02, b.high - 0.55 + (b.lift or 0), -Q, 0, 0 }) end
			return out
		end },
	},
	snorkel = {
		{ "one", "Schnorchel", 450, function(b: any): any return snorkel(b, false) end },
		{ "two", "Doppelschnorchel", 850, function(b: any): any return snorkel(b, true) end },
		{ "scope", "Periskop", 1700, function(b: any): any
			local out = snorkel(b, false)
			if out then
				local z = (b.front or b.top) + 0.65
				out[2] = { "roof_pipe_04a", out[2][2], out[2][3], z - 1.80, 0, 0, 0 }
				table.insert(out, { "roof_pipe_01a", out[2][2], out[2][3], z, 0, 0, Q })
			end
			return out
		end },
	},
	ladder = {
		{ "side", "Leiter an der Seite", 380, function(b: any): any local w = b.wall or -1 return { { "stepladder_05a", w * (b.half + 0.03), b.rung, b.top - 0.88, Q, 0, w * Q } } end },
		{ "long", "Ausziehleiter", 640, function(b: any): any local w = b.wall or -1 return { { "stepladder_05a", w * (b.half + 0.03), b.rung, b.top - 0.88, Q, 0, w * Q }, { "stepladder_05a", w * (b.half + 0.14), b.rung, b.top - 1.75, Q, 0, w * Q } } end },
		{ "stairs", "Gangway aufs Dach", 2100, function(b: any): any return { { "stepladder_09a", (b.wall or -1) * (b.half + 0.50), b.rung, math.max(b.top - 2.75, b.under - 0.35), 0, 0, 0 } } end },
	},
}
-- On the short roof of the Journey the long things in the middle need the place at the back as well: then the last one counts.
local LONG = { solar = true, boat = true }
local function clash(b: any, on: { [string]: string? }, last: string)
	if b and b.fore and on.roof_rear and LONG[on.roof_mid or ""] then on[if last == "roof_rear" then "roof_mid" else "roof_rear"] = nil end
end
local NONE = string.rep("\0", 16)
-- What shines is switched where the game switches the light bar of a pick-up: on the page "vehicle" of the wheel with the radio, "lights".
-- That entry is there because the plugin besitz answers for our campers (camp_life:lamps); the game keeps its step on the vehicle.
local SHINES: { [string]: { number } } = { worklight_01b = { 35, 70 }, roadcone_light_01a = { 1 }, festoonlight_01d = { 1 } } -- how strong, and how far in metres
local LAMPS, OFF, ON, AUTO = 0x9CB9FA3D, 23, 24, 25
local DUSK, DAWN = 19, 7
local NEAR_M, GONE_M, LOOK_S, TRIES, MISSES = 70, 95, 0.5, 6, 60

return function(api: any): any
	local M: any = { PLACES = PLACES, BODY = BODY }
	local try, exists = api.try, api.exists
	local on: { [string]: any } = {} -- by slot: { v, want = its text, things = { { at, m, h, asked, x, y, z, missed, tries } } }
	local trying: { [string]: any } = {} -- by slot: { place = key or "" } while the workshop shows it
	local wait = 0

	local function body(model: string): any
		for k, b in BODY do if api.plain(k) == api.plain(model) then return b end end
		return nil
	end
	-- What there is for a place on this camper.
	local lists: { [string]: { any } } = {}
	local function list(model: string, place: string): { any }
		local k = model .. place
		if not lists[k] then
			local b, out = body(model), {}
			if b and PLACES[place] then for _, e in PLACES[place] do if e[4](b) then table.insert(out, e) end end end
			lists[k] = out
		end
		return lists[k]
	end
	local function find(place: string, key: string): any for _, e in PLACES[place] or {} do if e[1] == key then return e end end return nil end
	local function read(slot: string, model: string): any
		local t = vise.storage.get("fit_" .. slot)
		local out: any = { on = {}, has = {} }
		if type(t) ~= "table" or t.model ~= model then return out end
		out.step = tonumber(t.step)
		for place, key in string.gmatch(tostring(t.on or ""), "([%w_]+)=([%w_]+)") do if find(place, key) then out.on[place] = key end end
		for one in string.gmatch(tostring(t.has or ""), "[%w_%.]+") do out.has[one] = true end
		return out
	end
	M.of = read
	local function keep(slot: string, model: string, t: any): boolean
		local a, b = {}, {}
		for place, key in t.on do table.insert(a, place .. "=" .. key) end
		for one in t.has do table.insert(b, one) end
		table.sort(a)
		table.sort(b)
		return vise.storage.set("fit_" .. slot, if #a + #b > 0 then { model = model, on = table.concat(a, ","), has = table.concat(b, ","), step = t.step } else nil) and true or false
	end
	function M.forget(slot: string) vise.storage.set("fit_" .. slot, nil) end
	function M.move(from: string, to: string)
		vise.storage.set("fit_" .. to, vise.storage.get("fit_" .. from))
		vise.storage.set("fit_" .. from, nil)
	end

	-- ---- for the workshop: a place, and the how manyth thing in it; 0 is nothing ----------------------------------------------------------

	function M.count(model: string, place: string): number return #list(model, place) end
	function M.name(model: string, place: string, i: number): string local e = list(model, place)[i] return if e then e[2] else "?" end
	function M.which(slot: string, model: string, place: string): number
		local key = read(slot, model).on[place]
		for i, e in list(model, place) do if e[1] == key then return i end end
		return 0
	end
	function M.price(slot: string, model: string, place: string, i: number): number
		local e = list(model, place)[i]
		return if not e or read(slot, model).has[place .. "." .. e[1]] then 0 else e[3]
	end
	function M.try_on(slot: string, model: string, place: string, i: number)
		local e = list(model, place)[i]
		trying[slot] = trying[slot] or {}
		trying[slot][place] = if e then e[1] else ""
		wait = 0
	end
	function M.take(slot: string, model: string, place: string, i: number): boolean
		local e, t = list(model, place)[i], read(slot, model)
		t.on[place] = if e then e[1] else nil
		clash(body(model), t.on, place)
		if e then t.has[place .. "." .. e[1]] = true end
		if trying[slot] then trying[slot][place] = nil end
		wait = 0
		return keep(slot, model, t)
	end
	function M.done(slot: string) trying[slot] = nil wait = 0 end
	-- Is the towing hook on it? The rest that asks: which one is in that place.
	function M.key(slot: string, model: string, place: string): string? return read(slot, model).on[place] end
	function M.has(slot: string, model: string, place: string): boolean return place == "hook" and M.key(slot, model, place) == "hitch" end
	-- Where the smoke comes out: at the top of the high pipes, else out of its own pipe (low). { x, y, z }
	function M.outlets(slot: string, model: string): { any }
		local b, key = body(model), M.key(slot, model, "pipes")
		if not b then return {} end
		-- the hole at the top of a high pipe looks back; measured from 20 m with a narrow lens, 30 December 2026 (auspuff2.py)
		local up = if key == "stacks" then 0.33 elseif key == "towers" then 1.33 else nil
		if up then return { { b.half + 0.06, b.back - 0.125, b.top + up }, { -b.half - 0.04, b.back - 0.125, b.top + up } } end
		return if b.tail then { { b.tail[1], b.tail[2], b.tail[3], low = true } } else {} -- its own pipe: where the game's bone "exhaust" is, out of one side in front of the rear wheels
	end

	-- ---- in the world -------------------------------------------------------------------------------------------------------------

	local lost: { any } = {} -- asked for, and not wanted any more before it was there: it is looked for a little longer and taken away
	local function drop(e: any)
		if e.asked and not e.h then table.insert(lost, { m = e.m, x = e.x, y = e.y, z = e.z, n = 40 }) end
		if e.h and exists(e.h) then
			try("ENTITY::DETACH_ENTITY", "h,b,b->", e.h, false, false)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", e.h, false, false, false)
			try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", e.h, 0, 0, -90, false, false, false, 0.0)
			api.drop_thing(e.h)
		end
		e.h = nil
	end
	local function off(slot: string)
		if on[slot] then for _, e in on[slot].things do drop(e) end end
		on[slot] = nil
	end
	function M.clear() for slot in table.clone(on) do off(slot) end trying = {} end
	local function mine(h: string): boolean
		for _, o in on do for _, e in o.things do if e.h == h then return true end end end
		return false
	end
	M.mine = mine
	-- One thing after the other, high over the roof, where nothing of the kind stands; then it hangs on the camper.
	local function make(o: any): boolean -- true: there is still something to do
		for _, e in o.things do
			if e.h or e.tries >= TRIES then continue end
			if not e.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", e.m, false)
				if try("STREAMING::HAS_MODEL_LOADED", "u64->b", e.m) == false then e.missed += 1 if e.missed > MISSES then e.tries = TRIES end return true end
				e.x, e.y, e.z = api.at_camper(o.v, 0, -1, 9)
				if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", e.m, e.x, e.y, e.z, false) == 1 then e.asked, e.missed = true, 0 else e.tries += 1 end
				return true
			end
			for _, mission in { true, false } do
				local h = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", e.x, e.y, e.z, 3.5, e.m, 0, mission)
				if h and h ~= NONE and exists(h) and not mine(h) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", h) ~= true then
					e.h = h
					try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
					try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
					local a = e.at
					try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, o.v, 0, a[2], a[3], a[4], a[5], a[6], a[7], false, false, false, true, 2)
					return true
				end
			end
			e.missed += 1
			if e.missed > MISSES then e.tries = TRIES api.log("not mounted: " .. e.at[1]) end
			return true
		end
		return false
	end
	local function sweep()
		local e = lost[1]
		if not e then return end
		for _, mission in { true, false } do
			local h = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", e.x, e.y, e.z, 3.5, e.m, 0, mission)
			if h and h ~= NONE and exists(h) and not mine(h) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", h) ~= true then
				try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
				drop({ h = h })
				e.n = 0
				break
			end
		end
		e.n -= 1
		if e.n <= 0 then table.remove(lost, 1) end
	end
	local ask, told, told_in, look_in = buffer.create(16), nil :: string?, 0, 0
	local function step_of(v: string): number?
		if try("VEHICLE::_TRY_GET_VEHICLE_CONTROL_INPUT_INT", "h,u64,buf->b", v, LAMPS, ask) ~= true then return nil end
		local n = buffer.readi32(ask, 0)
		return if n >= OFF and n <= AUTO then n else nil
	end
	local function lamps(dt: number)
		told_in -= dt
		look_in -= dt
		if look_in > 0 then return end
		look_in = 0.15
		local ours, hour = {}, api.hour()
		local dark = type(hour) == "number" and (hour >= DUSK or hour < DAWN)
		for slot, o in on do
			local list = {}
			for _, e in o.things do if e.h and SHINES[e.at[1]] then table.insert(list, e) end end
			if #list == 0 or not exists(o.v) then continue end
			table.insert(ours, api.hex(o.v))
			local model = api.st()[slot].model
			if not o.step then -- the vehicle is new: as you left it
				o.step = read(slot, model).step or AUTO
				try("VEHICLE::_SET_VEHICLE_CONTROL_INPUT_INT", "h,u64,i32,i32->", o.v, LAMPS, o.step, 0)
			else
				local n = step_of(o.v)
				if n and n ~= o.step then
					o.step = n
					local t = read(slot, model)
					t.step = n
					keep(slot, model, t)
				end
			end
			local lit = trying[slot] ~= nil or o.step == ON or o.step == AUTO and dark
			for _, e in list do
				if e.lit ~= lit then
					e.lit = lit
					try("GRAPHICS::_SET_LIGHTS_INTENSITY_FOR_ENTITY", "h,f32->", e.h, if lit then SHINES[e.at[1]][1] else 0.0)
					if lit and SHINES[e.at[1]][2] then try("GRAPHICS::_SET_LIGHTS_RANGE_FOR_ENTITY", "h,f32->", e.h, SHINES[e.at[1]][2]) end
				end
			end
		end
		table.sort(ours)
		local q = table.concat(ours, " ")
		if q == told and (q == "" or told_in > 0) then return end
		told, told_in = q, 5
		pcall(vise.events.emit, "camp_life:lamps", { q = q })
	end
	local busy = false
	function M.tick(dt: number) -- in every tick
		sweep()
		lamps(dt)
		wait -= dt
		if busy then
			busy = false
			for _, o in on do if exists(o.v) and make(o) then busy = true break end end
		end
		if wait > 0 then return end
		wait = LOOK_S
		local px, py, pz = api.pos(api.me())
		for _, slot in api.slots do
			local v = api.live(slot).h
			local model = api.st()[slot].model
			local far = 1e9
			if v and exists(v) then
				local x, y, z = api.pos(v)
				far = api.dist(px, py, pz, x, y, z)
			end
			local o = on[slot]
			if far > (if o then GONE_M else NEAR_M) or model == "" or o and o.v ~= v then off(slot) o = nil if far > NEAR_M or model == "" then continue end end
			local b = body(model)
			if not b then continue end
			local places = read(slot, model).on
			for place, key in trying[slot] or {} do places[place] = if key ~= "" then key else nil end
			clash(b, places, if (trying[slot] or {}).roof_rear and not (trying[slot] or {}).roof_mid then "roof_rear" else "roof_mid")
			local names = {}
			for place, key in places do table.insert(names, place .. "=" .. key) end
			table.sort(names)
			local want = table.concat(names, ",")
			if (if o then o.want else "") == want then continue end
			local old = if o then o.things else {}
			local new: any = { v = v, want = want, things = {} }
			for place, key in places do
				local e = find(place, key)
				for i, at in (if e then e[4](b) else nil) or {} do
					local k, was = place .. key .. i, nil
					for n, q in old do if q.k == k then was = table.remove(old, n) break end end -- what stays is not taken down
					table.insert(new.things, was or { k = k, at = at, m = vise.mm3_64(P .. at[1]), tries = 0, missed = 0 })
				end
			end
			for _, q in old do drop(q) end
			on[slot] = if want ~= "" then new else nil
			if want ~= "" then busy = true end
		end
	end
	M.test = { on = function(): any return on end, list = list }
	return M
end
