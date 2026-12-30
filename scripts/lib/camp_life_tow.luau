-- Immersive Camping: the caravan behind a motorhome. The game couples a caravan only to vehicles that were built with a coupling, and none of
-- the three motorhomes was (tried on 29 December 2026). So with the towing hook of the workshop this leads it: many times a second the
-- caravan gets the speed and the turn its drawbar needs to stay on the hook, and the height and the slope of the ground under its
-- axles. The wheels and what it knocks over stay the business of the game. But to the game the caravan stands alone: it would put its
-- landing leg down again at once (seen on 30 December 2026, reported with a picture) and drive without lights. So the leg is held up
-- while you drive, and its lights go with those of the camper, the brake lights too.
-- Coupled by itself when you back up to the drawbar, or with the menu at the camper's back; uncoupled with that menu, or when something
-- tears it off. "tow_<slot>" in vise.storage: the slot of the caravan that hangs on it.
local VOYAGER = "0x2D3AD15FD56BCBC0" -- the caravan -- vise-validate: model-hash
local BAR, AXLE, LOW = 4.42, -0.9, -0.27 -- in the caravan's own frame: how far ahead its drawbar ends, where its axles are, how low the drawbar is
local LONG = BAR - AXLE
local HOOK: { [string]: number } = { -- how far behind the middle of each motorhome its hook is
	["0x2559BA9E0E35B891"] = -7.05, ["0x071F190F26C024CC"] = -6.35, ["0x21D5061307A28EDC"] = -3.72, -- vise-validate: model-hash
}
local UP: { [string]: number } = { -- how much higher than LOW the ball is there, so that the caravan hangs nearly level
	["0x2559BA9E0E35B891"] = 0.40, ["0x071F190F26C024CC"] = 0.50, ["0x21D5061307A28EDC"] = 0.85, -- vise-validate: model-hash
}
local CATCH_M, MENU_M, TORN_M = 0.75, 3.5, 2.6
local STILL_S = 5 -- until its leg is down
local FOLD = 1.05 -- as far as the two fold, in radians: then a corner of the caravan is at the back wall

return function(api: any): any
	local M: any = { HOOK = HOOK }
	local try, N = api.try, api.N
	local on: any = nil -- { v, t = the two, slot, van = their slots, y = the hook, h0 = the axles' height over the ground, still }
	local wait, after = 0, 0
	local loose: any = nil -- the two that were together a moment ago: they stay soft for each other until nothing of one is in the other
	local z_out, normal = buffer.create(16), buffer.create(16)

	local function off(h: string, x: number, y: number, z: number): (number, number, number) return N("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h, x, y, z) end
	local function ground(x: number, y: number, z: number): number?
		if try("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", x, y, z, z_out, normal) ~= true then return nil end
		local g = buffer.readf32(z_out, 0)
		return if g == g and g > z - 4 then g else nil
	end
	local function round(a: number): number return (a + math.pi) % (2 * math.pi) - math.pi end
	local function hook_of(slot: string): number? -- where the hook of that camper is, when it has one
		local model = api.st()[slot].model
		return if model ~= "" and api.mounts.has(slot, model, "hook") then HOOK[model] else nil
	end
	M.hook_of = hook_of
	-- The kept caravan whose drawbar is nearest to that hook, and how far it is.
	local function nearest(v: string, y: number, up: number): (string?, number)
		local hx, hy, hz = off(v, 0, y, LOW + up)
		local best: string?, d = nil, 1e9
		for _, n in api.slots do
			local t = api.live(n).h
			if t and api.st()[n].model == VOYAGER and api.exists(t) and try("VEHICLE::IS_VEHICLE_ATTACHED_TO_TRAILER", "h->b", t) ~= true then
				local x, y2, z = off(t, 0, BAR, LOW)
				local far = api.dist(hx, hy, hz, x, y2, z)
				if far < d then best, d = n, far end
			end
		end
		return best, d
	end
	function M.near(slot: string): (string?, number) -- for the menu at the back
		local v, y = api.live(slot).h, hook_of(slot)
		if not v or not y or on then return nil, 0 end
		local n, d = nearest(v, y, UP[api.st()[slot].model] or 0)
		if d > MENU_M then return nil, d end
		return n, d
	end
	function M.lacks(slot: string): boolean -- a caravan stands ready at its back, but there is no hook to hang it on
		local v, model = api.live(slot).h, api.st()[slot].model
		if on or not v or not HOOK[model] or hook_of(slot) then return false end
		return select(2, nearest(v, HOOK[model], UP[model] or 0)) < MENU_M * 2
	end
	function M.on(slot: string?): boolean return on ~= nil and (slot == nil or on.slot == slot or on.van == slot) end
	function M.holds(h: any): boolean return on ~= nil and (on.v == h or on.t == h) end
	function M.start(slot: string, van: string, quiet: boolean?): boolean
		local v, t, y = api.live(slot).h, api.live(van).h, hook_of(slot)
		if on or not v or not t or not y or not api.exists(v) or not api.exists(t) then return false end
		api.pack_if(t)
		on = { v = v, t = t, slot = slot, van = van, y = y, up = UP[api.st()[slot].model] or 0, still = 0 }
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", t, false)
		vise.storage.set("tow_" .. slot, van)
		if not quiet then api.tell("Wohnanhänger angekuppelt.") end
		api.log("caravan " .. van .. " hangs on " .. slot)
		return true
	end
	function M.stop(why: string?, keep: boolean?)
		if not on then return end
		if not keep then vise.storage.set("tow_" .. on.slot, nil) after = 4 end
		api.log("caravan off: " .. tostring(why))
		loose = { v = on.v, t = on.t, y = on.y }
		if on.lit ~= nil then try("VEHICLE::SET_VEHICLE_LIGHTS", "h,i32->", on.t, 0) end -- its own business again
		if on.braked then try("VEHICLE::SET_VEHICLE_BRAKE_LIGHTS", "h,b->", on.t, false) end
		on = nil
	end
	function M.clear() M.stop("the save goes", true) end

	local BRAKE = vise.joaat("INPUT_VEH_BRAKE")
	local function lamps(o: any, dt: number)
		o.look = (o.look or 0) - dt
		if o.look <= 0 then
			o.look = 0.5
			local lit = try("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING", "h->b", o.v) == true and (api.hour() >= 19 or api.hour() < 7) -- no command says whether its lights are on (all of them asked), so by the hour, like the lamps of the workshop
			if lit ~= o.lit then
				o.lit = lit
				try("VEHICLE::SET_VEHICLE_LIGHTS", "h,i32->", o.t, if lit then 2 else 0)
			end
		end
		local brakes = false
		if api.current_vehicle() == o.v then
			local b = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, BRAKE)
			brakes = type(b) == "number" and b > 0.1 and (o.ahead or 0) > -0.5 -- backwards the same pedal is the gas
		end
		if brakes or o.braked then try("VEHICLE::SET_VEHICLE_BRAKE_LIGHTS", "h,b->", o.t, brakes) end
		o.braked = brakes
	end
	-- One step of the drawbar: what the caravan has to do in this moment so that it follows.
	local function lead(dt: number)
		local o = on
		local v, t = o.v, o.t
		try("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", t, v, false) -- the drawbar lies under the bumper. With true, "this frame only", two vehicles hit each other all the same (tried)
		local hx, hy, hz = off(v, 0, o.y, LOW + o.up)
		local tx, ty, tz = off(t, 0, BAR, LOW)
		local ax, ay, az = off(t, 0, AXLE, 0)
		local cx, cy, cz = api.pos(t)
		local gx, gy = hx - tx, hy - ty
		local gap = math.sqrt(gx * gx + gy * gy)
		if gap > TORN_M or math.abs(hz - tz) > 3 then api.tell("Der Wohnanhänger hat sich losgerissen.") M.stop("torn off") return end
		local px, py = o.px or hx, o.py or hy
		local hvx, hvy = (hx - px) / dt, (hy - py) / dt
		o.px, o.py = hx, hy
		do -- how fast the camper goes ahead
			local a = api.heading(v)
			o.ahead = hvx * -math.sin(a) + hvy * math.cos(a)
		end
		-- With you at the wheel the leg stays up; once is not enough, the game lets it down again. You get out: it comes down, and carries the
		-- caravan while the two are parked.
		local driven = api.current_vehicle() == v
		if driven then try("VEHICLE::SET_TRAILER_LEGS_RAISED", "h->", t) end
		lamps(o, dt)
		if hvx * hvx + hvy * hvy > 6400 then hvx, hvy = 0, 0 end -- set down somewhere else
		-- at rest it is left alone: nothing trembles in the camp
		if not driven and hvx * hvx + hvy * hvy < 0.01 and gap < 0.25 then
			o.still += dt
			if o.still > STILL_S then return end
		else o.still = 0 end
		local head, front = api.heading(t), api.heading(v)
		local e = round(front - head) -- how far the two are folded
		-- its axles don't slide sideways: it turns by as much as the hook goes sideways
		local w = (hvx * -math.cos(head) + hvy * -math.sin(head)) / LONG + round(math.atan2(-(hx - ax), hy - ay) - head) * 4
		-- folded as far as it goes: from there on it turns along with the camper
		local turned = if o.front then round(front - o.front) / dt else 0
		o.front = front
		if math.abs(e) > FOLD and e * (w - turned) < 0 then w = turned + (e - math.sign(e) * FOLD) * 5 end
		w = math.clamp(w, -2.5, 2.5)
		local k = 11
		local lx, ly = hvx + gx * k, hvy + gy * k
		local rx, ry = tx - cx, ty - cy
		-- how high and how steep: from the ground under the axles and the height of the hook
		local r3 = select(3, off(t, 1, 0, 0)) - cz
		local f1, f2, f3 = off(t, 0, 1, 0)
		f1, f2, f3 = f1 - cx, f2 - cy, f3 - cz
		local vx, vy, vz = api.pos(v)
		local lean = select(3, off(v, 1, 0, 0)) - vz
		local g = ground(ax, ay, az + 0.9)
		if g and not o.h0 then o.h0 = math.clamp(az - g, 0.3, 2) end
		local za = if g and az - g < 3 then g + o.h0 else az - 9.81 * dt * 3 -- in the air it falls
		local nose = math.clamp((hz - LOW - za) / LONG, -0.3, 0.3)
		local zt = za - AXLE * nose
		local rise = math.clamp((zt - cz) * 7 + math.clamp((zt - (o.zt or zt)) / dt, -6, 6), -9, 6)
		o.zt = zt
		try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", t, lx + w * ry, ly - w * rx, rise)
		local up, roll = math.clamp((nose - f3) * 7, -1.5, 1.5), math.clamp((r3 - lean) * 6, -1.5, 1.5)
		local c, s = math.cos(head), math.sin(head)
		try("ENTITY::SET_ENTITY_ANGULAR_VELOCITY", "h,v3->", t, f1 * roll + c * up, f2 * roll + s * up, w)
	end
	function M.tick(dt: number) -- in every tick
		if on then
			if not api.exists(on.v) or not api.exists(on.t) then M.stop("one of the two is gone", true) return end
			if on.checked == nil or on.checked <= 0 then
				on.checked = 2
				if not hook_of(on.slot) then M.stop("the hook is off") return end
			end
			on.checked -= dt
			if dt > 0 then lead(dt) end
			return
		end
		if loose then
			local l = loose
			if not api.exists(l.v) or not api.exists(l.t) then loose = nil
			else
				local hx, hy = off(l.v, 0, l.y, LOW)
				local tx, ty = off(l.t, 0, BAR, LOW)
				local vx, vy = api.pos(l.v)
				local cx, cy = api.pos(l.t)
				if api.dist(hx, hy, 0, tx, ty, 0) > 1.2 and api.dist(vx, vy, 0, cx, cy, 0) > 9 then loose = nil else try("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", l.t, l.v, false) end
			end
		end
		after -= dt
		wait -= dt
		if wait > 0 then return end
		wait = 0.4
		-- backed up to a drawbar, or hanging together since the last save
		for _, slot in api.slots do
			local v, y = api.live(slot).h, hook_of(slot)
			if not v or not y or not api.exists(v) then continue end
			local kept = vise.storage.get("tow_" .. slot)
			if type(kept) == "string" then
				local t = if table.find(api.slots, kept) then api.live(kept).h else nil
				if t and api.exists(t) then
					local hx, hy = off(v, 0, y, LOW)
					local tx, ty = off(t, 0, BAR, LOW)
					if api.dist(hx, hy, 0, tx, ty, 0) < TORN_M then M.start(slot, kept, true) return end
				end
			end
			if after <= 0 and v == api.current_vehicle() and api.speed(v) < 3 and not api.has_camp(v) then
				local n, d = nearest(v, y, UP[api.st()[slot].model] or 0)
				if n and d < CATCH_M then M.start(slot, n) return end
			end
		end
	end
	M.test = { on = function(): any return on end, lead = lead }
	return M
end
