-- Immersive Camping: going to bed as in a safehouse, with the game's own scene: lying down with the phone, the alarm, the night, getting
-- up. The scene, its words and its buttons are the game's (camp_life_stock); the clock, the healing and the saving stay ours.

local BED = 0xA3D28A62 -- the scene
local ROLE = 0x257E5BAC -- "jason": who goes to bed. Lucia gets that part too: the one named after her only lies beside him, alone she just stands there
local GO_ON, SLEEP = 0xDB78C9B2, 0xEEFA61FF -- the scene waits for this word; the other one means: asleep
local LEAVE = 0x11EFB101 -- set before the word: up again without having slept
-- the numbers of the lines, which also say the button, and the game's words for them
local L_SLEEP, L_BACK, L_ALARM, L_GO, L_PHONE = 0xE3F63A64, 0x7576AE41, 0x10E20AB0, 0x4C059837, 0xA313F24D
local INPUT_PHONE, RAISE_S, COMES_S = 0x4CF871D0, 0.15, 2.5
-- The alarm lies on the d-pad, where the phone and the calls of its assistant are as well: while the alarm is set these are held back.
local DPAD = { INPUT_PHONE, 0x0F39B3D4, 0x972F8D1E, 0xE8342FF2, 0x580C4473, 0xF1301666, 0xAC4BD4F1 }
local T_SLEEP, T_UP, T_ALARM, T_BACK, T_UNTIL = 0x07782097, 0x881E7C2F, 0xEBAAD40A, 0x847AFB8A, 0x6C32BEEA
-- Where the body lies in the scene, seen from where the scene is put: across, along (the head is further along), above the floor.
local LIES = { x = 0.31, y = -0.45, z = 0.60 }
-- The scene brings two pillows of its own. A camper's bed has pillows already, and beside you they would float over those. Asleep you
-- lie lower down and are seen from above: from then on the one under your head stays.
local PILLOWS = "0xE14FE2BC28149D9A" -- vise-validate: model-hash
local PUT_DOWN_S = 1.4 -- the phone is put away, and the eye goes up
local LINES_S, NIGHT_S, DRESS_S, UP_S, OVER_S = 5.6, 5.0, 12.0, 15.5, 40 -- the lines come; the night passes; the clothes are got ready; you stand; it can't take longer
-- In a bunk there is no room for the scene, you sit up in it. There the alarm is set standing, then you lie, seen by a camera of ours.
local SHORT_NIGHT_S, SHORT_UP_S, LEFT_M = 1.8, 4.6, 1.2
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local CLIP, CLIMB_S = "ambient@scenarios@lying@ground@sleep@pillow@%s_a@average@base", 3 -- how one lies; out of the chair by then
local WAKE = { { 7, "Bis morgens schlafen" }, { 12, "Bis mittags schlafen" }, { 20, "Bis abends schlafen" } }

return function(api: any): any
	local M: any = {}
	local try, log, exists, Stock = api.try, api.log, api.exists, api.stock
	local now: any = nil -- { scene, state, t, ped, v, bed, lines, wake }
	local Tent = require("camp_life_tent")(api)

	local room: any = nil -- { v, bed, ped, t, lines, bar, let_go }: you are in the tent, whether you sit or sleep there

	function M.on(): boolean return now ~= nil or room ~= nil end
	local function words(text: string?) -- the game's label for "sleep until ..." says ours while the lines are up
		if not text then try("VISE::_CLEAR_TEXT_LABEL", "u32->b", T_UNTIL) return end
		local s = api.tr(text)
		local b = buffer.create(#s + 1)
		buffer.writestring(b, 0, s)
		try("VISE::_SET_TEXT_LABEL", "u32,buf->b", T_UNTIL, b)
	end
	local function lines(n: any, list: { any }?)
		if n.lines then n.lines:close() end
		n.lines = if list then Stock.lines(list) else nil
	end
	local function phone_out(): boolean
		local ok, on = pcall(function() return if api.phone_out then api.phone_out() else (vise.gameui :: any).phone.is_open() end)
		return ok and on == true
	end
	local function over(why: string)
		local n = now
		if not n then return end
		now = nil
		lines(n, nil)
		words(nil)
		if n.scene then n.scene:stop() end
		log("bed: " .. why)
		if room then -- back to sitting in the tent
			room.t = 0
			if not n.down or why == "slept" and Tent.rest_over() then return end
			room = nil
		end
		Tent.stop()
		if n.eye then
			try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.eye, false)
			try("CAMERA::DESTROY_CAM", "i32,b->", n.eye, false)
		end
		if n.short and not n.down then api.set_busy(false) return end -- still on your feet
		if n.short and exists(n.ped) then
			api.clips.stop(n.ped)
			try("ENTITY::DETACH_ENTITY", "h,b,b->", n.ped, false, false)
			try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", n.ped, 0, 0, api.heading(n.v) + (n.bed.sh or 0), 2, true)
		end
		api.up(n.ped, n.v, n.bed)
	end
	local function look(n: any) -- the camera inside
		local e = n.bed.eye
		local x, y, z = api.at_camper(n.v, e[1], e[2], e[3])
		local tx, ty, tz = api.at_camper(n.v, e[4], e[5], e[6])
		local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", EYE, x, y, z,
			math.atan2(tz - z, api.dist(x, y, 0, tx, ty, 0)), 0.0, math.atan2(-(tx - x), ty - y), e[7], true, 2)
		if type(cam) ~= "number" or cam <= 0 then return end
		n.eye = cam
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
	end
	-- Asleep on your side in the bunk, fixed to the camper, and the camera inside with you.
	local function lay(n: any)
		local b = n.bed
		n.down = true
		try("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", n.ped, false, false)
		api.lie(n.ped, n.v)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", n.ped, n.v, 0, b.x, b.y, b.z, 0, 0, b.h, false, false, false, true, 2)
		api.clips.play(n.ped, string.format(CLIP, if try("PED::IS_PED_MALE", "h->b", n.ped) == true then "male" else "female"), "base", { loop = true, blend_in = 0.1, seated = true })
		if not n.eye then look(n) end
	end
	-- ---- in the tent ------------------------------------------------------------------------------------------------------------

	local ROOM_S = 0.8 -- until you are asked what now
	local USE = 0xF2BB78BB -- the use action
	local function down(what: string, key: string): boolean
		local ok, r = pcall(function() return (vise.input :: any)[what](key) end)
		return ok and r == true
	end
	local function ask(on: boolean)
		local r = room
		if r.lines then r.lines:close() r.lines = nil end
		if r.bar then r.bar = nil api.window.bar(nil) end
		r.asked = on
	end
	local function leave()
		local r = room
		if not r then return end
		ask(false)
		room = nil
		log("out of the tent")
		Tent.stop()
		if exists(r.ped) then
			try("ENTITY::DETACH_ENTITY", "h,b,b->", r.ped, false, false) -- sitting, you are fixed to it
			try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", r.ped, 0, 0, api.heading(r.v) + (r.bed.sh or 0), 2, true)
		end
		api.up(r.ped, r.v, r.bed)
	end
	local function sit_down() ask(false) Tent.sit_down() room.t = 0 end
	local function stand_up() ask(false) Tent.stand_up() room.t = 0 end
	local function lie()
		if not api.may_sleep() then return end
		ask(false)
		local r = room
		if not M.start(r.v, r.bed) then -- the game has no choice of hours to offer: out, and the old way
			leave()
			api.old_way(r.v, r.bed)
		end
	end
	-- Into the tent: you sit on the air bed, or walk about in the large one, until you lie down or go out again.
	function M.enter(v: string, bed: any): boolean
		if now or room then return false end
		room = { v = v, bed = bed, ped = api.me(), t = 0, let_go = false }
		Tent.enter(room.ped, v)
		log("into the tent")
		return true
	end
	local function tick_room(dt: number)
		local r = room
		r.t += dt
		Tent.sitting(dt)
		if r.ped ~= api.me() or not exists(r.v) or try("ENTITY::IS_ENTITY_DEAD", "h->b", r.ped) == true or try("PED::IS_PED_RAGDOLL", "h->b", r.ped) == true or api.wanted and api.wanted() then
			if now then over("not there any more") end
			leave()
			return
		end
		if now or r.t < ROOM_S then return end
		if phone_out() then -- the same in the tent
			if r.asked then ask(false) end
			r.t = ROOM_S - 0.4
			return
		end
		local where = Tent.where()
		if r.asked and r.where ~= where then ask(false) end -- to the bed, or away from it
		if not r.asked then
			ask(true)
			r.let_go, r.where = false, where
			local list: { any } = {}
			if where ~= "walk" then table.insert(list, { what = if where == "bed" then L_GO else L_SLEEP, text = "Hinlegen", fn = lie }) end -- the line for the alarm is not shown in here
			if where == "bed" then table.insert(list, { what = L_SLEEP, text = "Hinsetzen", fn = sit_down }) end
			if where == "sit" and Tent.can_stand() then table.insert(list, { what = L_BACK, text = "Aufstehen", last = true, fn = stand_up })
			else table.insert(list, { what = L_BACK, text = "Zelt verlassen", last = true, fn = leave }) end
			r.lines = Stock.lines(list)
			if not r.lines and api.window then -- the game shows none: ours
				r.bar = true
				api.window.bar(if where == "walk" then { { "leave", "Zelt verlassen", "F" } } else { { "accept", "Hinlegen", "E" }, { "leave", "Zelt verlassen", "F" } })
			end
		end
		local out = api.wants_out()
		local use = r.bar and (down("is_down", "E") or down("pad_is_down", "A") or try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, USE) == true)
		if not r.let_go then r.let_go = not out and not use return end -- what was down as you came in counts once it was let go
		local one = r.lines and r.lines:pressed()
		if out then leave() elseif use and r.where ~= "walk" then lie() elseif one then api.safe("tent", one.fn) end
	end
	function M.stop()
		if now then over("called off") end
		leave()
	end

	-- The place of the scene, so that its bed is this one: x, y, z of the mattress and h, all as the camper sees them.
	local function put(n: any)
		local b, v = n.bed, n.v
		local a = b.h + math.pi -- the scene's head end is where the old way of lying had it
		local c, s = math.cos(a), math.sin(a)
		local ox, oy = (b.lx or b.x) - (LIES.x * c - LIES.y * s), (b.ly or b.y) - (LIES.x * s + LIES.y * c)
		local x, y, z = api.at_camper(v, ox, oy, b.z + (b.up or 0.10) - LIES.z)
		local ok, p, r, h = pcall(vise.native.call, "ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", v, 2)
		if not ok then p, r, h = 0, 0, api.heading(v) end
		n.scene:place(x, y, z, p * c + r * s, r * c - p * s, h + a)
	end
	-- The game does not name them when asked for things of that kind, but what is hit from above is them.
	local function hit_below(x: number, y: number, z: number): string?
		local h = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", x, y, z + 0.9, x, y, z, 16, now.ped, 4)
		if type(h) ~= "number" or h == 0 then return nil end
		local hit, at, normal, what = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
		if try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, at, normal, what, false) ~= 2 or buffer.readi32(hit, 0) == 0 then return nil end
		local o = buffer.readstring(what, 0, 16)
		return if exists(o) and api.plain(api.model_of(o)) == api.plain(PILLOWS) then o else nil
	end
	local function no_pillows(n: any, dt: number)
		n.pillows = n.pillows or {}
		local asleep = n.state == "night" and n.t > PUT_DOWN_S
		for _, one in n.pillows do if exists(one.h) then try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", one.h, asleep and one.mine) end end
		n.look_in = (n.look_in or 0) - dt
		if #n.pillows >= 2 or asleep or n.look_in > 0 then return end
		n.look_in = 0.15
		local b = n.bed
		local s, c = math.sin(b.h), math.cos(b.h)
		for _, along in { 0.0, 0.2 } do for _, aside in { 0, 0.25, -0.25, 0.45, -0.45, 0.65, -0.65 } do
			local x, y, z = api.at_camper(n.v, (b.lx or b.x) + s * along - c * aside, (b.ly or b.y) - c * along - s * aside, b.z)
			local o = hit_below(x, y, z)
			if o and not (n.pillows[1] and n.pillows[1].h == o) then
				table.insert(n.pillows, { h = o, mine = math.abs(aside) < 0.3 and #n.pillows == 0 })
				try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", o, false)
				try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", o, false, false, false) -- the other one may lie under it
			end
		end end
	end
	local first: (any) -> ()
	local function next_wake(h: number): number -- the first time to come that is worth a sleep
		local wake = 1
		for i, w in WAKE do if (w[1] - h) % 24 >= 3 and (w[1] - h) % 24 < (WAKE[wake][1] - h) % 24 or (WAKE[wake][1] - h) % 24 < 3 then wake = i end end
		return wake
	end
	local function short_night(n: any) -- down at once, in a place where the game's own scene has no room
		words(nil)
		n.state, n.t = "bunk", 0
		if n.bed.tent then
			n.down = true
			Tent.start(n.ped, n.v, WAKE[n.wake][1])
			return
		end
		if n.bed.seat then -- out of the chair first: who sits in a car can't be laid down
			n.state, n.down = "climbing", true
			look(n)
			api.out_of(n.ped, n.v)
		else lay(n) end
	end
	local function clock(): (number, number) return vise.native.call("CLOCK::GET_CLOCK_HOURS", "->i32"), vise.native.call("CLOCK::GET_CLOCK_MINUTES", "->i32") end
	local function second(n: any)
		words(WAKE[n.wake][2])
		n.state = "alarm"
		lines(n, {
			{ what = L_ALARM, label = T_ALARM, fn = function()
				if n.t - (n.turned or -1) < 0.4 then return end -- held down it would spin through the hours
				n.wake, n.turned = n.wake % #WAKE + 1, n.t
				second(n)
			end },
			{ what = L_GO, label = T_UNTIL, fn = function()
				if not api.may_sleep() then return end
				lines(n, nil)
				if n.short then short_night(n) return end
				n.state, n.t = "night", 0
				n.scene:flag(0x4CF23D14, true) n.scene:number(0xF38368D8, 0) n.scene:number(0x936926B9, 0)
				local h, m = clock()
				n.scene:number(0xBD98E064, h) n.scene:number(0x015ED268, m)
				n.scene:flag(0x8EBF78A5, false) n.scene:flag(0x485859D3, true) n.scene:flag(0x053C9C31, true)
				n.scene:signal(GO_ON, SLEEP)
			end },
			{ what = L_BACK, label = T_BACK, last = true, fn = function() words(nil) if n.short then over("not tired") else first(n) end end },
		})
	end
	function first(n: any)
		n.state = "awake"
		lines(n, {
			{ what = L_SLEEP, label = T_SLEEP, fn = function() second(n) end },
			{ what = L_PHONE, text = "Handy", fn = function() lines(n, nil) n.raise, n.pressed = 0, 0 end },
			{ what = L_BACK, label = T_UP, last = true, fn = function()
				lines(n, nil)
				n.state, n.t = "leaving", 0
				n.scene:flag(LEAVE, true)
				n.scene:signal(GO_ON, 0)
			end },
		})
	end

	-- What sleeping now would be, in words: "sleep until morning".
	function M.what(): string return WAKE[next_wake((clock()))][2] end
	-- v: the camper; bed: where one lies in it. False: the game won't, sleep the old way.
	function M.start(v: string, bed: any): boolean
		if now then return false end
		local ped = api.me()
		local wake = next_wake((clock()))
		if bed.eye or bed.tent then
			local x, y = api.pos(ped)
			now = { short = true, state = "alarm", t = 0, ped = ped, v = v, bed = bed, wake = wake, x = x, y = y }
			-- From the chair at once: in a car the game shows none of its lines, so there is nothing to choose from (camp_life_lounge says what it is).
			if bed.seat and api.current_vehicle() then short_night(now) return true end
			second(now)
			if now.lines then return true end
			now = nil
			words(nil)
			return false
		end
		if bed.narrow then return false end -- narrow: the camera of the scene would be outside
		local scene = Stock.scene(0, BED)
		if not scene then return false end
		now = { scene = scene, state = "loading", t = 0, ped = ped, v = v, bed = bed, wake = wake }
		put(now)
		scene:role(ROLE, ped)
		scene:load()
		return true
	end
	function M.tick(dt: number)
		if room then tick_room(dt) end
		local n = now
		if not n then return end
		n.t += dt
		if n.state == "alarm" and n.lines then for _, a in DPAD do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, a, true) end end
		if n.ped ~= api.me() or not exists(n.v) or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true then over("you are not there any more") return end
		if n.state == "loading" then
			if n.scene:loaded() then
				put(n)
				n.scene:role(ROLE, n.ped)
				api.lie(n.ped, n.v)
				n.scene:start()
				n.state, n.t = "lying down", 0
			elseif n.t > 4 then
				now = nil
				n.scene:stop()
				log("bed: the scene does not load, the old way then")
				api.old_way(n.v, n.bed)
			end
			return
		end
		if n.state == "climbing" then
			if n.t > CLIMB_S or not api.current_vehicle() then
				lay(n)
				n.state, n.t = "bunk", 0
			end
			return
		end
		if n.short then
			local x, y = api.pos(n.ped)
			if not n.down and api.dist(x, y, 0, n.x, n.y, 0) > LEFT_M then over("walked away") return end
			if n.down and n.bed.tent then -- the night there has its own course
				if n.t > OVER_S then over("too long") elseif Tent.tick(dt) then over("slept") end
				return
			end
			if n.down and not n.slept and n.t > SHORT_NIGHT_S then
				n.slept = true
				local to = WAKE[n.wake][1]
				pcall(api.wake, to, 0, to <= clock())
			elseif n.down and n.t > SHORT_UP_S then over("slept") return end
			local one = n.lines and n.lines:pressed()
			if one then api.safe("bed", one.fn) end
			return
		end
		if n.t > 0.6 and not n.scene:running() then over(n.state) return end
		if not n.bed.bare then no_pillows(n, dt) end
		-- With the phone in the hand its buttons are the phone's: our lines are on the same ones, and "back" in an app was "get up" too.
		if n.state == "awake" then
			local out = phone_out()
			if n.raise then
				n.raise += dt
				-- the line for it lies on the same button and would take the press: so it is gone first
				if out or n.raise > COMES_S then n.raise, n.away = nil, 0
				elseif n.raise > 0.1 and (n.pressed < 6 or n.raise < 0.1 + RAISE_S) then n.pressed += 1 try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, INPUT_PHONE, 1.0) end -- unless the press itself did it
			end
			if out then
				if n.lines then lines(n, nil) end
				n.away = 0
				return
			elseif n.raise then return
			elseif not n.lines then
				n.away = (n.away or 0) + dt
				if n.away > 0.4 then first(n) end
				return
			end
		end
		if n.state == "lying down" and n.t > LINES_S then first(n)
		elseif n.state == "night" and not n.slept and n.t > NIGHT_S then
			n.slept = true
			local h = clock()
			local to = WAKE[n.wake][1]
			pcall(api.wake, to, 0, to <= h)
		elseif n.state == "night" and not n.dressed and n.t > DRESS_S then
			n.dressed = true
			api.dress(true)
		elseif n.state == "night" and n.t > UP_S or n.state == "leaving" and n.t > 4.2 or n.t > OVER_S and n.state ~= "awake" and n.state ~= "alarm" then over(n.state) return end
		local one = n.lines and n.lines:pressed()
		if one then api.safe("bed", one.fn) end
	end
	return M
end
