-- Immersive Camping: a camper that is furnished, but solid for people, the Osprey Journey. You can walk about in it all the same, with the
-- game's own steps: an unseen floor and unseen walls are put into it, and it stops being solid for you alone, one frame at a time,
-- so nothing has to be put back, whatever happens. On the mattress, under the low ceiling, you go bent.
-- In at the side door goes the game's own way to an armchair, left off as soon as you stand inside. The two armchairs behind the
-- front are real seats. What it lacks is a bed: a mattress and two pillows lie on the free floor as long as you are near.
-- Measured in the test game on 26 December 2026: floor 0.16, counter to x -0.39, right wall 1.01, back wall about -3.25.
local MAT, BOX, Q = "prop_am_gym_mat_01a", "prop_am_cabinet_filing_04a", math.pi / 2
local MOVE_LR, MOVE_UD, PACE = vise.joaat("INPUT_MOVE_LR"), vise.joaat("INPUT_MOVE_UD"), 0.55 -- the stick, and how far it is pushed: walking
local ENTER, USE = vise.joaat("INPUT_ENTER"), 0xF2BB78BB -- get in; and the use action, whatever key it is on
local ROOMS: { [string]: any } = {
	["0x21D5061307A28EDC"] = { -- Osprey Journey -- vise-validate: model-hash
		seats = { 1, 2 }, -- the chair at the door, the one across
		way = { -1.14, 0.02, 1.10 }, -- where the words hang: outside, in front of the window of the side door
		-- { model, x, y, z, turned }
		things = { { "prop_am_mattress_double_02a", 0.285, -2.15, 0.18, math.pi / 2 }, { "prop_am_bedpillow_01b", -0.05, -2.95, 0.40, 0.05 }, { "prop_am_bedpillow_01b", 0.68, -2.95, 0.40, -0.06 } },
		-- standing, measured in the user's game on 27 December 2026. solid: { model, x, y, z, turned about x, about z }; a gym mat is
		-- 2.46 by 1.24 metres and 5 centimetres thick, lying it is the floor, on its edge a wall; a filing cabinet fills an armchair
		solid = {
			{ MAT, -0.36, -0.12, 0.11, 0, Q }, { MAT, 0.36, -0.12, 0.11, 0, Q }, { MAT, 0.30, -2.33, 0.35, 0, Q }, -- the floor, and on the mattress
			{ MAT, -1.00, -0.05, 0.78, Q, Q }, { MAT, 1.03, -0.05, 0.78, Q, Q }, { MAT, 0.0, 0.76, 0.78, Q, 0 }, -- left, right, front: further on the ceiling is lower
			{ MAT, -0.44, -2.33, 0.98, Q, Q }, { MAT, 1.05, -2.40, 0.98, Q, Q }, { MAT, 0.3, -3.25, 0.98, Q, 0 }, -- the bed: counter, wall, back
			{ BOX, -0.66, -0.40, -0.50, 0, 0 }, { BOX, 0.66, -0.40, -0.50, 0, 0 }, -- the two armchairs, as high as their arms
		},
		stand = { 0.0, 0.15, 1.15 }, -- where you get up to
		door = { id = 1, wall = 4, out = { -2.2, 0.25, 0.50 }, gone = -1.6 }, -- the side door, the wall that is in front of it, and where you step out to
		up_at = { 0.0, -0.75, 1.15 }, -- beside the bed
		low = -1.05, -- behind this, on the mattress, there is no room to stand up straight; elsewhere Jason just fits, his hair at the ceiling
		inside = { -1.35, 1.35, -3.5, 1.3, 0.7, 2.0 }, -- x, y, z from and to: your middle, as long as all is well
		-- what is offered while you stand: { where you are, as far as that } and where its words hang: never in or behind one of the
		-- unseen parts, for what the camera can't see the game does not offer
		offers = {
			{ k = "lounge_1", at = { -0.45, -0.05, 1.10 }, r = 1.00, spot = { -0.60, -0.72, 1.05 }, text = "Hinsetzen", seat = 1 },
			{ k = "lounge_2", at = { 0.45, -0.05, 1.10 }, r = 1.00, spot = { 0.62, -0.72, 1.05 }, text = "Hinsetzen", seat = 2 },
			{ k = "lounge_out", at = { -0.70, 0.30, 1.10 }, r = 1.10, spot = { -0.92, 0.25, 1.25 }, text = "Aussteigen", out = true },
			{ k = "lounge_wheel", at = { 0.0, 0.42, 1.10 }, r = 0.90, spot = { 0.12, 0.70, 1.20 }, text = "Ans Steuer setzen", seat = -1 },
			{ k = "lounge_bed", at = { 0.20, -1.70, 1.30 }, r = 1.30, spot = { 0.30, -2.30, 0.60 }, text = "Ausruhen", bed = true },
		},
	},
}
local LOOK_S, FAR_M, TRIES, MISSES = 0.5, 60, 8, 60
local SEAT_S, OUT_S, PUSH_S = 0.15, 0.7, 4 -- how often it is looked whether you sit there; you wanted out and still sit: helped; and thrown out
local PART_S, READY_S, UP_S, UP_Y, CLEAR_Y, FALLS = 0.03, 6, 4, -0.16, -0.05, 2 -- one part of the floor after the other; it does not get ready; you stay in the chair; so far from the armchairs you are up, and so far nothing of them is in your way; how often you are put back
local NEAR_S, CLIMB_S, WALK_S, DOOR_S = 3, 14, 4.5, 0.6 -- the floor stays that long after you were at the door; climbing in; stepping out; the door opens

return function(api: any): any
	local M: any = {}
	local try, exists, log = api.try, api.exists, api.log
	local laid: any = nil -- { v, things = { { m, h, t } } }: the camper with our things in it
	local up: any = nil -- { v, me, t, on, falls, climb, going }: you stand in it, or are about to
	local parts: any = nil -- { v, list = { h } }: the floor and the walls
	local near: any = nil -- { v, t }: you are at its door
	local late: any = nil -- { m, x, y, z, t }: asked for, and by the time it comes nobody wants it any more
	local wait = 0

	-- Soft and far away first: the game may take its time to delete a thing, or never do so when the mod goes, and a wall that stays
	-- behind unseen lifts the camper off the ground.
	local function out_of_the_way(h: string)
		try("ENTITY::DETACH_ENTITY", "h,b,b->", h, false, false)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, false) -- held in the world it stays where it is, and hard, whatever it is told
		try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, 0, 0, -90, false, false, false, 0.0)
	end
	local function throw_out(h: string)
		if not exists(h) then return end
		out_of_the_way(h)
		api.drop_thing(h)
	end
	local function leave(ped: string, v: string) try("TASK::TASK_LEAVE_VEHICLE", "h,h,i32,h,u64,i32->", ped, v, 0, string.rep("\0", 16), "0x0000000000000000", 0) end -- the game's own way out
	local function crouch(ped: string, on: boolean) try("TASK::TASK_SET_CROUCH_MOVEMENT", "h,b,u32,b->", ped, on, 0, false) end
	local function room(v: string): any
		local m = api.plain(api.model_of(v))
		for k, r in ROOMS do if api.plain(k) == m then return r end end
		return nil
	end
	local function free(v: string, seat: number): boolean return try("VEHICLE::IS_VEHICLE_SEAT_FREE", "h,i32,b->b", v, seat, false) == true end
	local function chair(v: string): number?
		for _, s in room(v).seats do if free(v, s) then return s end end
		return nil
	end
	function M.has(v: string): boolean return room(v) ~= nil end
	function M.sits(v: string): boolean return try("PED::IS_PED_SITTING_IN_VEHICLE", "h,h->b", api.me(), v) == true end
	function M.seat(ped: string, v: string) -- into the chair at once
		local s = chair(v)
		if s then try("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", ped, v, s) end
	end
	-- Outside, at the side door. In the game's own way to the chair; it is left off as soon as you stand inside (M.standing).
	function M.door(v: string, at: any)
		local r = room(v)
		if not r or up or not chair(v) then return end
		local x, y, z = api.at_camper(v, r.way[1], r.way[2], r.way[3])
		local px, py, pz = api.pos(api.me())
		if api.dist(px, py, pz, x, y, z) < 4 then near = { v = v, t = NEAR_S } end
		at("lounge", x, y, z, 1.7, "Einsteigen", function()
			local s = if exists(v) and not up then chair(v) else nil
			if not s then return end
			up = { v = v, me = api.me(), t = 0, on = false, falls = 0, climb = true }
			try("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32,i32->", up.me, v, 12000, s, 1.0, 1, 0)
		end, nil, { x, y, z })
	end
	local function at_wheel(v: string): boolean return not free(v, -1) and try("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", v, -1) == api.me() end

	-- In the chair you can get up or get out, each with one press. The game shows no lines of its own while you sit in a car (seen in the
	-- user's game on 26 December), so they are drawn, and the buttons are asked for here. Getting out is the game's own; when it
	-- does not come, it is done for you: nobody is ever caught in there.
	local sat: any = nil -- { v, let_go, out }
	local look_in = 0
	local function get_off() if sat then api.window.bar(nil) end sat = nil end
	local function down(ask: string, key: any): boolean
		local ok, r = pcall(function() return (vise.input :: any)[ask](key) end)
		return ok and r == true
	end
	function M.chair(dt: number) -- in every tick
		look_in -= dt
		if look_in <= 0 then
			look_in = SEAT_S
			local v = api.current_vehicle()
			if up or not v or not exists(v) or not M.has(v) or api.is_busy() or api.window.is_open() or api.speed(v) > 0.5 or api.on_mission() or not M.sits(v) or at_wheel(v) then get_off()
			elseif not sat or sat.v ~= v then
				sat = { v = v, let_go = false }
				api.keep_camper(v)
				local key = vise.storage.get("enter_key")
				api.window.bar({ { "accept", "Aufstehen", "E" }, { "leave", "Aussteigen", if type(key) == "string" then key else "F" } })
			end
		end
		local s = sat
		if not s then return end
		if s.out then
			s.out += dt
			if s.out > OUT_S and not s.helped then s.helped = true leave(api.me(), s.v)
			elseif s.out > PUSH_S then log("out of the chair at once") api.out_of(api.me(), s.v) s.out = nil s.helped = nil end
			return
		end
		local key = vise.storage.get("enter_key")
		local out = api.wants_out() or down("is_down", if type(key) == "string" then key else "F") or down("pad_is_down", "Y")
		local rise = down("is_down", "E") or down("pad_is_down", "A") or try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, USE) == true
		if not s.let_go then s.let_go = not out and not rise return end -- what was down as you sat down counts once it was let go
		if out then s.out = 0
		elseif rise then
			local v = s.v
			get_off()
			M.rise(v)
		end
	end

	-- ---- getting up -------------------------------------------------------------------------------------------------------------

	local function drop_parts()
		if parts then
			for _, h in parts.list do throw_out(h) end
			if parts.asked then late = parts.asked late.t = 2 end
		end
		parts = nil
	end
	-- One frame of walking to a place in the camper, with the stick, as you would yourself: told to go there, one stays where one is.
	-- True: there.
	local function walk_to(ped: string, at: any): boolean
		local ok, a, b = pcall(api.to_local, up.v, api.pos(ped))
		if not ok then return true end
		local dx, dy = at[1] - a, at[2] - b
		local d = math.sqrt(dx * dx + dy * dy)
		if d < 0.15 then return true end
		local v = api.heading(up.v)
		local c = api.heading(ped) + (try("CAMERA::GET_GAMEPLAY_CAM_RELATIVE_HEADING", "->f32") or 0) -- where the camera looks: that is up on the stick
		local wx, wy = (dx * math.cos(v) - dy * math.sin(v)) / d, (dx * math.sin(v) + dy * math.cos(v)) / d
		try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, MOVE_LR, (wx * math.cos(c) + wy * math.sin(c)) * PACE)
		try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, MOVE_UD, -(wy * math.cos(c) - wx * math.sin(c)) * PACE)
		return false
	end
	local function made_one(m: any, x: number, y: number, z: number): string? -- what the game made there and nobody has yet
		for _, mission in { true, false } do
			local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", x, y, z, 1.2, m, 0, mission)
			if exists(o) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", o) ~= true and not (parts and table.find(parts.list, o)) then return o end
		end
		return nil
	end
	-- One part after the other, over the roof, where nothing of the kind stands; then it hangs on the camper, unseen and soft.
	local function make_part()
		local all = room(parts.v).solid
		local e = all[#parts.list + 1]
		if not e then return end
		local m = vise.mm3_64(e[1])
		if try("STREAMING::HAS_MODEL_LOADED", "u64->b", m) ~= true then try("STREAMING::REQUEST_MODEL", "u64,b->", m, false) return end
		if not parts.asked then
			local x, y, z = api.at_camper(parts.v, 0, 0, 3.6)
			if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", m, x, y, z, false) == 1 then parts.asked = { m = m, x = x, y = y, z = z } end
			return
		end
		local h = made_one(m, parts.asked.x, parts.asked.y, parts.asked.z)
		if not h then return end
		parts.asked = nil
		try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
		try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, parts.v, 0, e[2], e[3], e[4], e[5], 0, e[6], false, false, false, true, 2)
		table.insert(parts.list, h)
	end
	local function ready(): boolean return parts ~= nil and #parts.list == #room(parts.v).solid end
	-- Hanging on the camper a part sits right to the centimetre, but nobody can stand on it: it is let go there and held in the world.
	local function harden()
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", parts.v, true) -- or the walls push it about
		for _, h in parts.list do
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
			try("ENTITY::DETACH_ENTITY", "h,b,b->", h, false, true)
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, true, true, false)
		end
	end
	local function place_me(at: any)
		local x, y, z = api.at_camper(up.v, at[1], at[2], at[3])
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", up.me, x, y, z, false, false, false, 0.0)
	end
	-- The end of it. seat: where you sit then; nil: you are left where you are.
	local function settle(seat: number?)
		local u = up
		if not u then return end
		up = nil
		if u.bent then crouch(u.me, false) end
		if seat and exists(u.v) and u.me == api.me() then
			local s: number? = if free(u.v, seat) then seat else chair(u.v)
			if s then try("PED::SET_PED_INTO_VEHICLE", "h,h,i32->", u.me, u.v, s) end
		end
		drop_parts()
		if exists(u.v) then try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", u.v, false) end
	end
	function M.stands(): string? return if up and up.on then up.v else nil end
	function M.rise(v: string)
		if up or not exists(v) or api.speed(v) > 0.5 or api.on_mission() then return end
		up = { v = v, me = api.me(), t = 0, on = false, falls = 0 }
	end
	function M.halt() settle(if up and up.on then 1 else nil) drop_parts() end -- the mod goes: into the chair with you
	function M.back(ped: string, v: string) -- after the night: beside the bed, or in the chair
		if up and up.on and up.v == v then
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", v, true)
			place_me(room(v).up_at)
		else M.seat(ped, v) end
	end
	-- Out at the side door, on your own feet: the wall in front of it gives way.
	local function step_out()
		local d = room(up.v).door
		up.going, up.t = "door", DOOR_S
		if (try("VEHICLE::GET_VEHICLE_DOOR_ANGLE_RATIO", "h,i32->f32", up.v, d.id) or 0) < 0.5 then
			try("VEHICLE::SET_VEHICLE_DOOR_OPEN", "h,i32,b,b->", up.v, d.id, false, false)
			up.t = 0
		end
	end
	local function on_the_way(u: any, a: number) -- a: how far to the side you are
		local d = room(u.v).door
		if u.going == "door" then
			if u.t < DOOR_S then return end
			u.going, u.t = "walk", 0
			local wall = parts and parts.list[d.wall]
			if wall then out_of_the_way(wall) end
			local x, y, z = api.at_camper(u.v, d.out[1], d.out[2], d.out[3])
			try("TASK::TASK_GO_TO_COORD_ANY_MEANS", "h,v3,f32,h,b,u32,f32->", u.me, x, y, z, 1.0, string.rep("\0", 16), false, 0, -1.0)
		elseif a < d.gone then settle(nil)
		elseif u.t > WALK_S then
			log("put outside")
			place_me(d.out)
			settle(nil)
		end
	end
	-- What you can do while you stand. bed: the one of this camper.
	function M.wants(at: any, bed: any)
		local u = up
		if not u or not u.on or u.going then return end
		for _, o in room(u.v).offers do
			if o.seat and not free(u.v, o.seat) then continue end
			local x, y, z = api.at_camper(u.v, o.at[1], o.at[2], o.at[3])
			at(o.k, x, y, z, o.r, o.text, function()
				if up ~= u or u.going or not exists(u.v) then return end
				if o.bed then api.rest(u.v, bed) elseif o.out then step_out() else settle(o.seat) end
			end, nil, { api.at_camper(u.v, o.spot[1], o.spot[2], o.spot[3]) })
		end
	end
	local part_in, watch_in = 0, 0
	local function inside_at(u: any): (number?, number, number) -- where you are, as the camper sees it
		local ok, a, b, c = pcall(api.to_local, u.v, api.pos(u.me))
		if not ok then return nil, 0, 0 end
		return a, b, c
	end
	function M.standing(dt: number) -- in every tick
		if late then
			late.t -= dt
			local h = made_one(late.m, late.x, late.y, late.z)
			if h then throw_out(h) end
			if h or late.t <= 0 then late = nil end
		end
		if near then
			near.t -= dt
			if near.t <= 0 or not exists(near.v) or api.speed(near.v) > 0.5 then near = nil end
		end
		local v = if up then up.v elseif sat and not sat.out then sat.v elseif near then near.v else nil
		if parts and (parts.v ~= v or not exists(parts.v)) then drop_parts() end
		if not v then return end
		if not parts then parts = { v = v, list = {} } end
		part_in -= dt
		if part_in <= 0 and not ready() then part_in = PART_S make_part() end
		local u = up
		if not u then return end
		if not exists(u.v) or u.me ~= api.me() or try("ENTITY::IS_ENTITY_DEAD", "h->b", u.me) == true then settle(nil) return end
		u.t += dt
		if u.on or u.out then try("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", u.me, u.v, true) end -- for this frame
		if u.climb then
			local a, b, c = inside_at(u)
			if a and a > -0.52 and a < 0.6 and c > 1.05 and ready() and not M.sits(u.v) then -- on your feet in there, and not in the chair yet
				u.climb, u.on, u.t = nil, true, 0
				harden()
				try("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", u.me, u.v, true)
				try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", u.me, false, false) -- asked nicely, the way into the chair goes on
				place_me({ a, math.max(b, CLEAR_Y), room(u.v).stand[3] })
				u.step = 1.2
				log("climbed in")
			elseif M.sits(u.v) or u.t > CLIMB_S or u.t > 1.5 and try("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", u.me, true) ~= true then
				up = nil -- in the chair after all, or you went away: nothing has been changed yet
			end
			return
		end
		if not u.on then
			if not ready() then
				if u.t > READY_S then log("no floor to stand on") settle(nil) end
				return
			end
			if not u.out then -- the way you leave any car, left off once you are out of the chair; the walls are still soft, or the game sees no way
				u.out, u.t = true, 0
				leave(u.me, u.v)
				return
			end
			local a, b = inside_at(u)
			if a and a < room(u.v).door.gone or not api.current_vehicle() and a and math.abs(a) > 1.35 then settle(nil) -- outside after all
			elseif a and not M.sits(u.v) and b > UP_Y then
				u.on, u.t, u.step = true, 0, 0.8
				try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", u.me, false, false)
				place_me({ a, math.max(b, CLEAR_Y), room(u.v).stand[3] })
				harden()
				log("on your feet in the camper")
			elseif u.t > UP_S then log("the chair keeps you") settle(1) end
			return
		end
		if u.step then -- on into the middle: at the wall the camera has no room
			u.step -= dt
			if u.step <= 0 or u.going or walk_to(u.me, room(u.v).stand) then u.step = nil end
		end
		try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, ENTER, true) -- or you go for the wheel right through the wall
		watch_in -= dt
		if watch_in > 0 or api.is_busy() then return end -- busy: you lie on the bed
		watch_in = SEAT_S
		if M.sits(u.v) then settle(nil) return end
		if api.speed(u.v) > 0.5 or api.on_mission() then settle(1) return end
		local a, b, c = inside_at(u)
		if not a then return end
		if u.going then on_the_way(u, a) return end
		local bent = b < room(u.v).low + (if u.bent then 0.1 else 0)
		if bent ~= (u.bent == true) then
			u.bent = bent
			crouch(u.me, bent)
		end
		local i = room(u.v).inside
		if a >= i[1] and a <= i[2] and b >= i[3] and b <= i[4] and c >= i[5] and c <= i[6] then return end
		u.falls += 1
		log(string.format("out of the room at %.2f %.2f %.2f", a, b, c))
		if math.abs(a) > 6 or math.abs(b) > 8 or math.abs(c) > 5 then settle(nil) -- you are somewhere else by now
		elseif u.falls > FALLS then settle(1)
		else place_me(room(u.v).stand) end
	end

	-- At the wheel: to the back. Nil: nothing to offer.
	function M.offer(v: string, bed: any): (string?, (() -> ())?)
		if not M.has(v) or api.speed(v) > 0.5 or api.on_mission() or not M.sits(v) then return nil, nil end
		if not at_wheel(v) or not chair(v) then return nil, nil end
		return "Nach hinten setzen", function()
			if not exists(v) or api.speed(v) > 0.5 then return end
			try("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", v, false, false, false)
			M.seat(api.me(), v)
		end
	end

	-- ---- the bed ------------------------------------------------------------------------------------------------------------

	local function near_one(e: any): string? -- what the game made there and nobody has yet
		for _, mission in { true, false } do
			local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", e.wx, e.wy, e.wz, 1.2, e.m, 0, mission)
			if exists(o) and try("ENTITY::IS_ENTITY_ATTACHED", "h->b", o) ~= true then return o end
		end
		return nil
	end
	function M.clear()
		if laid then for _, e in laid.things do if e.h then throw_out(e.h) end end end
		laid = nil
	end
	-- One thing after the other; two pillows of a kind would be taken for each other.
	local function lay()
		for _, e in laid.things do
			if e.h or e.tries >= TRIES then continue end
			if not e.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", e.m, false)
				e.wx, e.wy, e.wz = api.at_camper(laid.v, 0, -1.8, 3.8) -- over the roof: in there the camper throws it out before it is ours
				if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", e.m, e.wx, e.wy, e.wz, false) == 1 then e.asked = true else e.tries += 1 end
				return
			end
			local h = near_one(e)
			if not h then
				e.missed = (e.missed or 0) + 1
				if e.missed >= MISSES then
					log("not laid in the camper: " .. e.at[1])
					e.tries = TRIES
					late = { m = e.m, x = e.wx, y = e.wy, z = e.wz, t = 2 }
				end
				return
			end
			e.h = h
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
			try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, laid.v, 0, e.at[2], e.at[3], e.at[4], 0, 0, e.at[5], false, false, false, true, 2)
			return
		end
	end
	function M.tick(dt: number)
		wait -= dt
		if wait > 0 then return end
		wait = LOOK_S
		if laid then for _, e in laid.things do if e.asked and not e.h and e.tries < TRIES then wait = 0 end end end -- one is on its way: at once
		if laid then
			local x, y, z = api.pos(api.me())
			if not exists(laid.v) then M.clear() return end
			local a, b, c = api.pos(laid.v)
			if api.dist(x, y, z, a, b, c) > FAR_M then M.clear() return end
		end
		local v = api.current_vehicle() or api.camper_here()
		if v and v ~= (laid and laid.v) and exists(v) and room(v) and api.speed(v) < 0.5 then
			M.clear()
			laid = { v = v, things = {} }
			for _, t in room(v).things do table.insert(laid.things, { at = t, m = vise.mm3_64(t[1]), tries = 0 }) end
		end
		if laid and api.speed(laid.v) < 0.5 then lay() end
	end
	function M.laid(): any return laid end -- for the tests
	return M
end
