-- Immersive Camping: a shower at the canister of the camp. The movements are those of the game's people at the beach shower: Jason
-- washes an arm, the hands or a foot, Lucia the legs, the face and the arms. Skin, hair and clothes get wet by the game's own means and dry by themselves afterwards.
-- No jet of water: the names of the game's effects are not known. The clips have no names either, only the numbers; those with the
-- same length beside them are for the face alone. Measured on 28 December 2026: nobody moves from the spot in them.
local DICT = "ambient@scenarios@prop@beachshower@wash@%s_a@average@"
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
-- { the set, the clip, from where in it, how many seconds of it }; the numbers are the same for both, what they show is not
local function parts_of(enter: number, a: number, b: number, c: number, exit: number): any
	return { enter = { "stand_enter", 0x05075805, 0.35, enter }, a = { "idles@idle_med", 0x369043FC, 0, a }, b = { "idles@idle_med", 0x483BE753, 0, b },
		c = { "idles@idle_med", 0xEB9FAE18, 0, c }, exit = { "stand_exit", 0xE9BFF8C2, 0, exit } }
end
local PARTS = { male = parts_of(3.8, 5.6, 7.0, 9.8, 3.0), female = parts_of(3.1, 8.6, 11.0, 7.7, 4.6) }
local TURNS = { male = { { "a", "b" }, { "b", "c" } }, female = { { "a", "c" }, { "c", "b" } } } -- the first time, the second, and so on
local WET_S = 5.0 -- until you are wet all over
-- Where you stand: metres from the canister, away from the camper and along it. The first where nothing else stands.
local SPOTS = { { 0.8, 0 }, { 0.8, -0.7 }, { 0.8, 0.7 }, { 0.2, -0.9 }, { 0.2, 0.9 }, { 1.4, 0 } }
local ROOM_M = 0.55
local ROUND = { 0.5, -0.5, 0.9, -0.9, 0.1, 1.4, -1.4, 2.2, -2.2 } -- from where you are seen, your face first: what stands in the way decides
local IN_THE_WAY = 1 + 2 + 16 + 256 -- the world, cars, things, plants
local AWAY_M, UP_M, AT_M, FOV = 2.7, 1.35, 1.05, 46
local MOVE = { 0x4D8FB4C1, 0xFDA83190 } -- the stick: who walks away is done

return function(api: any): any
	local M: any = {}
	local try, exists = api.try, api.exists
	local n: any = nil -- { ped, sex, parts, i, t, all, eye, clean, held }
	local turns = 0

	local function play(part: any, blend: number)
		api.clips.play(n.ped, string.format(DICT, n.sex) .. part[1], part[2], { blend_in = blend, blend_out = 0.4, start_phase = part[3], hold_last_frame = true })
	end
	-- share: 0 dry, 1 dripping; never drier than you were
	local function wet(share: number)
		if share < n.wet or share == n.wet and n.all < n.again then return end
		n.wet, n.again = share, n.all + 1 -- once a second: the game dries you all the while
		try("PED::_SET_PED_WETNESS_AMOUNT", "h,f32->", n.ped, share)
		try("PED::_SET_OUTFIT_WETNESS_LEVEL", "h,f32->", n.ped, share)
		try("PED::_SET_PED_HAIR_WETNESS", "h,f32->", n.ped, share)
	end
	local function clean()
		if n.clean then return end
		n.clean = true
		try("PED::CLEAR_PED_BLOOD_DAMAGE", "h->", n.ped)
		try("PED::CLEAR_PED_ENV_DIRT", "h->", n.ped)
	end
	local function look(x: number, y: number, z: number, h: number)
		local cx, cy
		for i, a in ROUND do
			local px, py = x - math.sin(h + a) * AWAY_M, y + math.cos(h + a) * AWAY_M
			if i == 1 then cx, cy = px, py end
			if api.clear_line(px, py, z + UP_M, x + (px - x) * 0.2, y + (py - y) * 0.2, z + AT_M, IN_THE_WAY) then cx, cy = px, py break end
		end
		local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", EYE, cx, cy, z + UP_M, math.atan2(AT_M - UP_M, AWAY_M), 0.0, math.atan2(-(x - cx), y - cy), FOV, true, 2)
		if type(cam) ~= "number" or cam <= 0 then return end
		n.eye = cam
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, true, 700, true, false, 0)
	end
	local function eye_off(ms: number)
		if not n.eye then return end
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, ms > 0, ms, true, false, 0)
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.eye, false)
		try("CAMERA::DESTROY_CAM", "i32,b->", n.eye, false)
		n.eye = nil
	end
	function M.on(): boolean return n ~= nil end
	function M.stop()
		if not n then return end
		eye_off(0)
		if exists(n.ped) then clean() api.clips.stop(n.ped) end
		n = nil
		api.set_busy(false)
	end
	-- item: the canister; c: the camp (camper, h, m, floor, list)
	function M.start(item: any, c: any): boolean
		if n or not api.on_feet() then return false end
		local s, k = math.sin(c.h), math.cos(c.h)
		local x, y
		for _, spot in SPOTS do
			local a, b = spot[1] * c.m, spot[2]
			local px, py = item.x + k * a - s * b, item.y + s * a + k * b
			local free = true
			for _, o in c.list do
				if o ~= item and o.obj and o.up < 1 and api.dist(px, py, 0, o.x, o.y, 0) < ROOM_M then free = false break end
			end
			if free then x, y = px, py break end
		end
		if not (x and y) then return false end
		local ped = api.me()
		local _, _, pz = api.pos(ped)
		local z = api.ground_z(x, y, pz) or c.floor
		local h = c.h - c.m * 0.45 -- along the camper, a little toward the camp
		local sex = if try("PED::IS_PED_MALE", "h->b", ped) == true then "male" else "female"
		local set = (PARTS :: any)[sex]
		local two = (TURNS :: any)[sex][turns % 2 + 1]
		n = { ped = ped, sex = sex, i = 1, t = 0, all = 0, wet = 0, again = 0, held = true,
			parts = { set.enter, set[two[1]], set[two[2]], set.exit } }
		turns += 1
		local now = try("PED::_GET_PED_WETNESS_AMOUNT", "h->f32", ped)
		if type(now) == "number" then n.wet = math.clamp(now, 0, 1) end
		api.set_busy(true)
		for _, part in n.parts do try("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(string.format(DICT, n.sex) .. part[1])) end
		try("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z + 1.0, false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, h)
		look(x, y, z, h)
		play(n.parts[1], 0.3)
		return true
	end
	function M.tick(dt: number) -- in every tick
		if not n then return end
		if not exists(n.ped) or n.ped ~= api.me() or api.current_vehicle() or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true or try("PED::IS_PED_RAGDOLL", "h->b", n.ped) == true then M.stop() return end
		n.t += dt
		n.all += dt
		local last = #n.parts
		if n.i < last then wet(math.floor(math.clamp((n.all - 1) / WET_S, 0, 1) * 20) / 20) end
		if n.i == 3 then clean() end
		local press = api.wants_out()
		local leaves = press and not n.held
		n.held = press
		for _, a in MOVE do
			local v = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, a)
			if n.all > 1.5 and type(v) == "number" and math.abs(v) > 0.6 then leaves = true end
		end
		if n.i < last and leaves then -- enough: dry off and go
			clean()
			n.i, n.t = last, 0
			play(n.parts[last], 0.4)
			return
		end
		if n.t < n.parts[n.i][4] then return end
		if n.i == last then
			eye_off(600)
			M.stop()
			return
		end
		n.i, n.t = n.i + 1, 0
		play(n.parts[n.i], 0.35)
	end
	return M
end
