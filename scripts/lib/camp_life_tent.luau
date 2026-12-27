-- Immersive Camping: a night in the tent. You kneel down on an air bed and go to sleep by the light of a lantern, the sky goes by over the
-- tent until it is time, and you wake up in there and sit up. The movements are the game's own for people who sleep on the ground;
-- each has a part in which one stands, which is left out: there is no room for that under the canvas. Measured on 27 December 2026.
-- When to wake up is chosen as in a camper's bunk (camp_life_sleep), and that also says when all is over.
local DICT = "ambient@scenarios@lying@ground@sleep@pillow@%s_a@average@"
local ENTER, EXIT = 0x5055E0AD, { male = 0x36E6DA66, female = 0xA3B743CD } -- their names are not known, only the numbers; 10.8 and 14.1 seconds
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local THINGS = { { "prop_am_inflatable_lilo_01a", 0, -0.02, 0.06, math.pi / 2 }, { "prop_am_bedpillow_01b", 0.02, -0.66, 0.22, 0 } } -- across, along, up, turned: as the tent sees it
local LIES = { 0, 0.05, 1.17 } -- where you are in it, on the air bed; your head is toward the way out
local LAMP = { 0.35, 0.35, 1.00, 255, 170, 90 } -- place and colour
-- The eye inside; how far, how high and at what height the one outside looks; how far the lantern shines, and how bright.
local SMALL = { from = { 0.62, -0.25, 0.82 }, to = { -0.35, -0.10, 0.42 }, fov = 90, far = 4.9, up = 1.35, at = 0.75, shine = 3, bright = 1.5 }
local LARGE = { from = { 1.25, -0.45, 1.05 }, to = { -0.20, -0.02, 0.42 }, fov = 60, far = 8.0, up = 1.70, at = 1.05, shine = 6, bright = 4 }
local ROUND = { 0.6, -0.6, 1.1, -1.1, 0.1, 1.8, -1.8, 2.6, -2.6, 3.1 } -- from where it is seen from outside, the front first: what stands in the way decides
local IN_THE_WAY = 1 + 2 + 16 + 256 -- the world, cars, things, plants
local DOWN_S, REST_S, DUSK_S, SKY_S, DAWN_S, WAKE_S, UP_S = 4.4, 2.0, 1.6, 5.0, 1.4, 1.6, 4.5
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = {}
	local try, exists = api.try, api.exists
	local n: any = nil -- { ped, v, bed, to, step, t, cams, things, lamp }

	local function camera(x: number, y: number, z: number, tx: number, ty: number, tz: number, fov: number)
		if n.eye then
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.eye, false)
			try("CAMERA::DESTROY_CAM", "i32,b->", n.eye, false)
		end
		n.eye = nil
		local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", EYE, x, y, z, math.atan2(tz - z, api.dist(x, y, 0, tx, ty, 0)), 0.0, math.atan2(-(tx - x), ty - y), fov, true, 2)
		if type(cam) ~= "number" or cam <= 0 then return end
		n.eye = cam
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
	end
	local function inside()
		local s = n.look
		local x, y, z = api.at_camper(n.v, s.from[1], s.from[2], s.from[3])
		local tx, ty, tz = api.at_camper(n.v, s.to[1], s.to[2], s.to[3])
		camera(x, y, z, tx, ty, tz, s.fov)
	end
	local function outside()
		local s = n.look
		local tx, ty, tz = api.at_camper(n.v, 0, 0, s.at)
		local x, y, z
		for i, a in ROUND do
			local px, py, pz = api.at_camper(n.v, math.sin(a) * s.far, -math.cos(a) * s.far, s.up)
			if i == 1 then x, y, z = px, py, pz end
			local nx, ny = px + (tx - px) * 0.45, py + (ty - py) * 0.45 -- the tent itself is not in the way
			if api.clear_line(px, py, pz, nx, ny, pz + (tz - pz) * 0.45, IN_THE_WAY) then x, y, z = px, py, pz break end
		end
		camera(x, y, z, tx, ty, tz, 48)
	end
	local function clip(set: string, what: any, opts: any)
		opts.seated = true
		api.clips.play(n.ped, string.format(DICT, n.sex) .. set, what, opts)
	end

	-- ---- the air bed and the pillow: there as long as you are ---------------------------------------------------------------

	local function lay()
		for _, e in n.things do
			if e.h or e.tries > 3 then continue end
			if not e.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", e.m, false)
				e.x, e.y, e.z = api.at_camper(n.v, e.at[2], e.at[3], e.at[4])
				if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", e.m, e.x, e.y, e.z, false) == 1 then e.asked, e.t = true, 0 else e.tries += 1 end
				return
			end
			local h: any = nil
			for _, mission in { true, false } do
				local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", e.x, e.y, e.z, 1.2, e.m, 0, mission)
				if not h and o and o ~= NONE and exists(o) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", o) ~= true then h = o end
			end
			if not h then
				e.t += 1
				if e.t > 60 then e.tries = 9 end -- it does not come: then without
				return
			end
			e.h = h
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
			try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, n.v, 0, e.at[2], e.at[3], e.at[4], 0, 0, e.at[5], false, false, false, true, 2)
			return
		end
	end

	-- ---- the night ------------------------------------------------------------------------------------------------------------

	-- ped sleeps in the tent v until to (an hour)
	function M.start(ped: string, v: string, to: number)
		M.stop()
		local h, m = vise.native.call("CLOCK::GET_CLOCK_HOURS", "->i32"), vise.native.call("CLOCK::GET_CLOCK_MINUTES", "->i32")
		local large = api.plain(api.model_of(v)) == api.plain(vise.mm3_64("prop_am_camping_tent_l_01b"))
		n = { ped = ped, v = v, to = to, from = h * 60 + m, tomorrow = to <= h, step = "down", t = 0, lamp = true, things = {}, look = if large then LARGE else SMALL,
			sex = if try("PED::IS_PED_MALE", "h->b", ped) == true then "male" else "female", held = true }
		for _, at in THINGS do table.insert(n.things, { at = at, m = vise.mm3_64(at[1]), tries = 0 }) end
		for _, set in { "stand_enter", "base", "stand_exit" } do try("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(string.format(DICT, n.sex) .. set)) end
		try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
		api.lie(ped, v)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", ped, v, 0, LIES[1], LIES[2], LIES[3], 0, 0, 0, false, false, false, true, 2)
		clip("stand_enter", ENTER, { blend_in = 0, start_phase = 0.25, rate = 1.25, hold_last_frame = true })
		inside()
	end
	function M.stop() -- the things away and the camera back; to your feet is the business of the one who asked
		if not n then return end
		for _, e in n.things do
			if e.h and exists(e.h) then try("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(e.h)) end
		end
		if n.eye then
			try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.eye, false)
			try("CAMERA::DESTROY_CAM", "i32,b->", n.eye, false)
		end
		if exists(n.ped) then api.clips.stop(n.ped) end
		n = nil
	end
	function M.on(): boolean return n ~= nil end
	-- A scene of the story that ends just then, or another mod, takes the eye and the clip away: twice a second both are set right.
	local function hold(dt: number)
		n.check = (n.check or 0.5) - dt
		if n.check > 0 then return end
		n.check = 0.5
		if n.eye and try("CAMERA::IS_GAMEPLAY_CAM_RENDERING", "->b") == true then
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.eye, true)
			try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
		end
		if n.asleep and n.step ~= "up" and try("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", n.ped, vise.joaat(string.format(DICT, n.sex) .. "base"), vise.joaat("base"), 1) == false then
			clip("base", "base", { loop = true, blend_in = 0 })
		end
	end
	local function step(name: string) n.step, n.t = name, 0 end
	-- In every tick; true: you are awake and sit up. The button for getting out of a car leaves out what is on just now.
	function M.tick(dt: number): boolean
		if not n then return true end
		n.t += dt
		lay()
		hold(dt)
		if n.lamp then
			local x, y, z = api.at_camper(n.v, LAMP[1], LAMP[2], LAMP[3])
			try("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", x, y, z, LAMP[4], LAMP[5], LAMP[6], n.look.shine, n.look.bright)
		end
		local press = api.wants_out()
		local skip = press and not n.held
		n.held = press
		if n.step == "down" then
			if n.t > DOWN_S and not n.asleep then n.asleep = true clip("base", "base", { loop = true, blend_in = 0.6 }) end
			if n.t > DOWN_S + REST_S or skip then outside() step("sky") end
		elseif n.step == "sky" then
			if not n.asleep then n.asleep = true clip("base", "base", { loop = true, blend_in = 0 }) end
			if n.t > DUSK_S then n.lamp = false end -- light out
			local share = math.clamp((n.t - DUSK_S) / SKY_S, 0, 1)
			if share > 0 and share < 1 and not skip then
				local soft = share * share * (3 - 2 * share)
				local now = math.floor(n.from + ((n.to * 60 - n.from) % 1440) * soft) % 1440
				try("CLOCK::SET_CLOCK_TIME", "i32,i32,i32,b->", now // 60, now % 60, 0, true)
			elseif share >= 1 or skip then
				if not n.slept then
					n.slept, n.lamp = true, false
					pcall(api.wake, n.to, 0, n.tomorrow)
				end
				if n.t > DUSK_S + SKY_S + DAWN_S or skip then inside() step("wake") end
			end
		elseif n.step == "wake" then
			if n.t > WAKE_S or skip then
				clip("stand_exit", EXIT[n.sex], { blend_in = 0.5, start_phase = 0.25, rate = 1.5, hold_last_frame = true })
				step("up")
			end
		elseif n.t > UP_S or skip then return true end
		return false
	end
	return M
end
