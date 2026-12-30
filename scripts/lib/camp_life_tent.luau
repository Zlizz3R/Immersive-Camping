-- Immersive Camping: a night in the tent. You kneel down on an air bed and go to sleep by the light of a lantern, the sky goes by over the
-- tent until it is time, and you wake up in there and sit up. The movements are the game's own for people who sleep on the ground;
-- each has a part in which one stands, which is left out: there is no room for that under the canvas. Measured on 27 December 2026.
-- You can also just be in there: sitting on the air bed, the lantern lit, and looking about (M.enter). A night begun from there ends
-- there as well. When to wake up is chosen as in a camper's bunk (camp_life_sleep), and that also says when all is over.
local DICT = "ambient@scenarios@lying@ground@sleep@pillow@%s_a@average@"
local ENTER, EXIT = 0x5055E0AD, { male = 0x36E6DA66, female = 0xA3B743CD } -- their names are not known, only the numbers; 10.8 and 14.1 seconds
local SIT = "ambient@scenarios@characters@%s@sit@ground@%s_a@average@base" -- how the two sit on the ground
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local LOOK, LOOK_SPEED = vise.joaat("INPUT_LOOK_LR"), 1.1 -- the right stick or the mouse, to the side; radians a second
local THINGS = { { "prop_am_inflatable_lilo_01a", 0, -0.02, 0.06, math.pi / 2 }, { "prop_am_bedpillow_01b", 0.02, -0.66, 0.22, 0 } } -- across, along, up, turned: as the tent sees it
-- The large one's floor carries nobody either, you would stand in the grass below it: gym mats, unseen, as in the Journey.
local MAT, Q = "prop_am_gym_mat_01a", math.pi / 2
local FLOOR = { { MAT, -1.50, -0.05, -0.03, Q }, { MAT, -0.30, -0.05, -0.03, Q }, { MAT, 0.90, -0.05, -0.03, Q } }
local LIES = { 0, 0.05, 1.17 } -- where you are in it, on the air bed; your head is toward the way out
local SITS = { 0, 0.30, 1.17, math.pi } -- sitting on it, looking at the way out
local LAMP = { 0.35, 0.35, 1.00, 255, 170, 90 } -- place and colour
-- The eye inside; how far, how high and at what height the one outside looks; how far the lantern shines, and how bright.
-- sit: the eye while you sit goes round this place: how far from it, how high, at what height it looks, how far round at most, the angle of view.
local SMALL = { sit = { 1.02, 0.92, 0.66, 0.75, 84 }, from = { 0.62, -0.25, 0.82 }, to = { -0.35, -0.10, 0.42 }, fov = 90, far = 4.9, up = 1.35, at = 0.75, shine = 3, bright = 1.5 }
-- The large one has a room to stand in, 4.1 by 2.4 metres and 2 high, and a low sleeping cabin behind it (measured on 28 December): the
-- air bed lies half in there (back), and the room stays free. Its door is sewn shut and the canvas throws people out, so it is
-- no hindrance for you while you are in there, one frame at a time, and room is as far as you can go: from and to, across and along.
local LARGE = { back = 1.45, room = { -1.65, 0.95, -0.80, 0.62 }, enter = { -0.35, -0.60 }, walk = { 1.52, -0.62, 1.62, -0.75, 0.42, 0.72, 84 },
	lamp = { -1.1, 0.30, 1.65 }, sit = { 1.55, 1.25, 0.70, 0.70, 64 }, from = { 0.60, -0.45, 1.25 }, to = { 0, 1.15, 0.35 }, fov = 62, far = 8.0, up = 1.70, at = 1.05, shine = 6, bright = 4 }
local ROUND = { 0.6, -0.6, 1.1, -1.1, 0.1, 1.8, -1.8, 2.6, -2.6, 3.1 } -- from where it is seen from outside, the front first: what stands in the way decides
local IN_THE_WAY = 1 + 2 + 16 + 256 -- the world, cars, things, plants
local DOWN_S, REST_S, DUSK_S, SKY_S, DAWN_S, WAKE_S, UP_S = 4.4, 2.0, 1.6, 5.0, 1.4, 1.6, 4.5
local NONE = string.rep("\0", 16)
local KEEP_OFF = { "INPUT_ENTER", "INPUT_JUMP" } -- what one does not do in a tent
local BED_M = 1.25 -- so near to the bed you can sit down on it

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
	-- While you sit: from the front, as far round as you turned it.
	local function eye_sits(): (number, number, number, number, number, number)
		local s = n.look.sit
		local at = SITS[2] + (n.look.back or 0)
		local x, y, z = api.at_camper(n.v, math.sin(n.turn) * s[1], at - math.cos(n.turn) * s[1], s[2])
		local tx, ty, tz = api.at_camper(n.v, SITS[1], at, s[3])
		return x, y, z, tx, ty, tz
	end
	local function look_about(dt: number)
		local by = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, LOOK)
		if type(by) ~= "number" or math.abs(by) < 0.05 or not n.eye then return end
		local most = n.look.sit[4]
		n.turn = math.clamp(n.turn + by * dt * LOOK_SPEED, -most, most)
		local x, y, z, tx, ty, tz = eye_sits()
		try("CAMERA::SET_CAM_COORD", "i32,v3,b->", n.eye, x, y, z, false)
		try("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", n.eye, math.atan2(tz - z, api.dist(x, y, 0, tx, ty, 0)), 0.0, math.atan2(-(tx - x), ty - y), 2, false)
	end
	local function clip(set: string, what: any, opts: any)
		opts.seated = true
		api.clips.play(n.ped, string.format(DICT, n.sex) .. set, what, opts)
	end

	-- ---- the air bed and the pillow: there as long as you are ---------------------------------------------------------------

	local function mine(h: string): boolean
		for _, e in n.things do if e.h == h then return true end end
		return false
	end
	local function lay()
		for _, e in n.things do
			if e.h or e.tries > 3 then continue end
			if not e.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", e.m, false)
				e.x, e.y, e.z = api.at_camper(n.v, e.at[2], e.at[3] + e.back, e.at[4])
				if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", e.m, e.x, e.y, e.z, false) == 1 then e.asked, e.t = true, 0 else e.tries += 1 end
				return
			end
			local h: any = nil
			for _, mission in { true, false } do
				local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", e.x, e.y, e.z, 1.2, e.m, 0, mission)
				if not h and o and o ~= NONE and exists(o) and not mine(o) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", o) ~= true then h = o end
			end
			if not h then
				e.t += 1
				if e.t > 60 then e.tries = 9 end -- it does not come: then without
				return
			end
			e.h = h
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
			try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, n.v, 0, e.at[2], e.at[3] + e.back, e.at[4], 0, 0, e.at[5], false, false, false, true, 2)
			if e.floor then -- hanging on the tent it sits right, but carries nobody: let go there and held in the world
				try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
				try("ENTITY::DETACH_ENTITY", "h,b,b->", h, false, true)
				try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
				try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, true, true, false)
				n.lift = true
			end
			return
		end
	end

	-- ---- the night ------------------------------------------------------------------------------------------------------------

	local function new(ped: string, v: string)
		local large = api.plain(api.model_of(v)) == api.plain(vise.mm3_64("prop_am_camping_tent_l_01b"))
		n = { ped = ped, v = v, step = "sit", t = 0, lamp = true, things = {}, turn = 0.35, look = if large then LARGE else SMALL,
			sex = if try("PED::IS_PED_MALE", "h->b", ped) == true then "male" else "female", held = true }
		n.sits = string.format(SIT, if n.sex == "male" then "jason" else "lucia", n.sex)
		if n.look.room then for _, at in FLOOR do table.insert(n.things, { at = at, m = vise.mm3_64(at[1]), tries = 0, back = 0, floor = true }) end end
		for _, at in THINGS do table.insert(n.things, { at = at, m = vise.mm3_64(at[1]), tries = 0, back = n.look.back or 0 }) end
	end
	local function down() -- off your feet: fixed to the tent from here on
		if n.down then return end
		n.down = true
		try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", n.ped, false, false)
		api.lie(n.ped, n.v)
	end
	local function fix(at: any)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", n.ped, n.v, 0, at[1], at[2] + (n.look.back or 0), at[3], 0, 0, at[4] or 0, false, false, false, true, 2)
	end
	local function sit()
		n.step, n.t, n.asleep, n.slept, n.lamp = "sit", 0, false, false, true
		down()
		fix(SITS)
		api.clips.play(n.ped, n.sits, "base", { loop = true, blend_in = 0, seated = true })
		local x, y, z, tx, ty, tz = eye_sits()
		camera(x, y, z, tx, ty, tz, n.look.sit[5])
	end
	-- On your feet in the large one.
	local function place(x: number, y: number)
		local a, b, c = api.at_camper(n.v, x, y, 1.03)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", n.ped, a, b, c, false, false, false, 0.0)
	end
	local function through() try("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", n.ped, n.v, true) end -- for this frame
	local function walk(x: number, y: number, turned: number)
		n.step, n.t = "walk", 0
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", n.v, true)
		if n.down then
			n.down = false
			api.clips.stop(n.ped)
			try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", n.ped, false, false)
			try("ENTITY::DETACH_ENTITY", "h,b,b->", n.ped, false, false)
			try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", n.ped, 0, 0, api.heading(n.v) + turned, 2, true)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", n.ped, true, true, false)
		end
		through()
		place(x, y)
		try("ENTITY::SET_ENTITY_HEADING", "h,f32->", n.ped, api.heading(n.v) + turned)
		local w = n.look.walk
		local cx, cy, cz = api.at_camper(n.v, w[1], w[2], w[3])
		local tx, ty, tz = api.at_camper(n.v, w[4], w[5], w[6])
		camera(cx, cy, cz, tx, ty, tz, w[7])
	end
	-- Into the tent v, up to M.stop: to sit there, or in the large one to walk about.
	function M.enter(ped: string, v: string)
		M.stop()
		new(ped, v)
		n.room = true
		if n.look.room then walk(n.look.enter[1], n.look.enter[2], 0) else sit() end
	end
	-- Where you are: "walk", "bed" (on your feet beside it), "sit"; nil: not awake in there.
	function M.where(): string?
		if not n or not n.room then return nil end
		if n.step == "walk" then return if n.by_bed then "bed" else "walk" end
		return if n.step == "sit" then "sit" else nil
	end
	function M.can_stand(): boolean return n ~= nil and n.look.room ~= nil end
	function M.sit_down() if n and n.step == "walk" then sit() end end
	function M.stand_up() if n and n.step == "sit" and n.look.room then walk(0.25, 0.30, math.pi) end end
	local function walking()
		through()
		for _, k in KEEP_OFF do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, vise.joaat(k), true) end
		local ok, a, b = pcall(api.to_local, n.v, api.pos(n.ped))
		if not ok or type(a) ~= "number" then return end
		local r = n.look.room
		local x, y = math.clamp(a, r[1], r[2]), math.clamp(b, r[3], r[4])
		if n.lift or math.abs(x - a) > 0.01 or math.abs(y - b) > 0.01 then place(x, y) end -- up onto a part of the floor that has just come
		n.lift = false
		n.by_bed = math.sqrt(x * x + (y - 0.62) ^ 2) < BED_M
	end
	-- The night is over: true, when it was begun from in there; you sit there again.
	function M.rest_over(): boolean
		if not n or not n.room then return false end
		sit()
		return true
	end
	-- ped sleeps in the tent v until to (an hour)
	function M.start(ped: string, v: string, to: number)
		if not (n and n.room and n.ped == ped and n.v == v) then M.stop() new(ped, v) end
		down()
		local h, m = vise.native.call("CLOCK::GET_CLOCK_HOURS", "->i32"), vise.native.call("CLOCK::GET_CLOCK_MINUTES", "->i32")
		n.to, n.from, n.tomorrow, n.step, n.t, n.held = to, h * 60 + m, to <= h, "down", 0, true
		for _, set in { "stand_enter", "base", "stand_exit" } do try("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(string.format(DICT, n.sex) .. set)) end
		fix(LIES)
		clip("stand_enter", ENTER, { blend_in = 0, start_phase = 0.25, rate = 1.25, hold_last_frame = true })
		inside()
	end
	function M.stop() -- the things away and the camera back; to your feet is the business of the one who asked
		if not n then return end
		for _, e in n.things do
			if not e.h or not exists(e.h) then continue end
			if e.floor then -- soft and far away first: the game may take its time to delete it
				try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", e.h, false)
				try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", e.h, false, false, false)
				try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", e.h, 0, 0, -90, false, false, false, 0.0)
			end
			try("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(e.h))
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
		elseif n.step == "sit" and n.t > 1 and try("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", n.ped, vise.joaat(n.sits), vise.joaat("base"), 1) == false then
			api.clips.play(n.ped, n.sits, "base", { loop = true, blend_in = 0, seated = true })
		end
	end
	local function shine()
		if not n.lamp then return end
		local at = n.look.lamp or LAMP
		local x, y, z = api.at_camper(n.v, at[1], at[2], at[3])
		try("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", x, y, z, LAMP[4], LAMP[5], LAMP[6], n.look.shine, n.look.bright)
	end
	function M.sitting(dt: number) -- in every tick while you are awake in there
		if not n or n.step ~= "sit" and n.step ~= "walk" then return end
		n.t += dt
		lay()
		hold(dt)
		shine()
		if n.step == "walk" then walking() else look_about(dt) end
	end
	local function step(name: string) n.step, n.t = name, 0 end
	-- In every tick; true: you are awake and sit up. The button for getting out of a car leaves out what is on just now.
	function M.tick(dt: number): boolean
		if not n then return true end
		n.t += dt
		lay()
		hold(dt)
		shine()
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
