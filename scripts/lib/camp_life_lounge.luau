-- Immersive Camping: a camper that is furnished, but where nobody can stand. For people the Osprey Journey is solid, and under its roof
-- there are 1.74 metres. But the two armchairs behind the front are real seats of the game: so the way in is the side door and
-- a chair, with the game's own movements, and out again the way you leave any car. What it lacks is a bed: a mattress and two
-- pillows lie on the free floor at the back as long as you are near.
-- Measured in the test game on 26 December 2026: floor 0.16, counter to x -0.39, right wall 1.01, back wall about -3.25.
local ROOMS: { [string]: any } = {
	["0x21D5061307A28EDC"] = { -- Osprey Journey -- vise-validate: model-hash
		seats = { 1, 2 }, -- the chair at the door, the one across
		way = { -1.14, 0.02, 1.10 }, -- where the words hang: outside, in front of the window of the side door
		-- { model, x, y, z, turned }
		things = { { "prop_am_mattress_double_02a", 0.285, -2.15, 0.18, math.pi / 2 }, { "prop_am_bedpillow_01b", -0.05, -2.95, 0.40, 0.05 }, { "prop_am_bedpillow_01b", 0.68, -2.95, 0.40, -0.06 } },
	},
}
local LOOK_S, FAR_M, TRIES = 0.5, 60, 8
local SEAT_S, OUT_S, PUSH_S = 0.15, 0.7, 4 -- how often it is looked whether you sit there; you wanted out and still sit: helped; and thrown out

return function(api: any): any
	local M: any = {}
	local try, exists, log = api.try, api.exists, api.log
	local laid: any = nil -- { v, things = { { m, h, t } } }: the camper with our things in it
	local wait = 0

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
	-- Outside, at the side door.
	function M.door(v: string, at: any)
		local r = room(v)
		if not r or not chair(v) then return end
		local x, y, z = api.at_camper(v, r.way[1], r.way[2], r.way[3])
		at("lounge", x, y, z, 1.7, "Hineinsetzen", function()
			local s = if exists(v) then chair(v) else nil
			if s then try("TASK::TASK_ENTER_VEHICLE", "h,h,i32,i32,f32,i32,i32->", api.me(), v, 12000, s, 1.0, 1, 0) end
		end, nil, { x, y, z })
	end
	local function at_wheel(v: string): boolean return not free(v, -1) and try("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", v, -1) == api.me() end

	-- In the chair you can sleep or get out, each with one press. The game shows no lines of its own while you sit in a car (seen in the
	-- user's game on 26 December), so they are drawn, and the buttons are asked for here. Getting out is the game's own; when it
	-- does not come, it is done for you: nobody is ever caught in there.
	local sat: any = nil -- { v, let_go, out }
	local look_in = 0
	local function get_off() if sat then api.window.bar(nil) end sat = nil end
	local function down(ask: string, key: any): boolean
		local ok, r = pcall(function() return (vise.input :: any)[ask](key) end)
		return ok and r == true
	end
	function M.chair(dt: number, bed: (string) -> any) -- in every tick; bed: the one of this camper
		look_in -= dt
		if look_in <= 0 then
			look_in = SEAT_S
			local v = api.current_vehicle()
			if not v or not exists(v) or not M.has(v) or api.is_busy() or api.window.is_open() or api.speed(v) > 0.5 or api.on_mission() or not M.sits(v) or at_wheel(v) then get_off()
			elseif not sat or sat.v ~= v then
				sat = { v = v, let_go = false }
				api.keep_camper(v)
				local key = vise.storage.get("enter_key")
				api.window.bar({ { "alt", api.sleep_words() }, { "leave", "Aussteigen", if type(key) == "string" then key else "F" } })
			end
		end
		local s = sat
		if not s then return end
		if s.out then
			s.out += dt
			if s.out > OUT_S and not s.helped then s.helped = true try("TASK::TASK_LEAVE_VEHICLE", "h,h,i32,h,u64,i32->", api.me(), s.v, 0, string.rep("\0", 16), "0x0000000000000000", 0)
			elseif s.out > PUSH_S then log("out of the chair at once") api.out_of(api.me(), s.v) s.out = nil s.helped = nil end
			return
		end
		local key = vise.storage.get("enter_key")
		local out = api.wants_out() or down("is_down", if type(key) == "string" then key else "F") or down("pad_is_down", "Y")
		local sleep = down("is_down", "SPACE") or down("pad_is_down", "X")
		if not s.let_go then s.let_go = not out and not sleep return end -- what was down as you sat down counts once it was let go
		if out then s.out = 0
		elseif sleep then
			local v = s.v
			get_off()
			api.rest(v, bed(v))
		end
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
		if laid then for _, e in laid.things do if e.h then api.drop_thing(e.h) end end end
		laid = nil
	end
	-- One thing after the other; two pillows of a kind would be taken for each other.
	local function lay()
		for _, e in laid.things do
			if e.h or e.tries >= TRIES then continue end
			if not e.asked then
				try("STREAMING::REQUEST_MODEL", "u64,b->", e.m, false)
				e.wx, e.wy, e.wz = api.at_camper(laid.v, e.at[2], e.at[3], e.at[4] + 0.1)
				if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", e.m, e.wx, e.wy, e.wz, false) == 1 then e.asked = true else e.tries += 1 end
				return
			end
			local h = near_one(e)
			if not h then
				e.tries += 1
				if e.tries >= TRIES then log("not laid in the camper: " .. e.at[1]) end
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
