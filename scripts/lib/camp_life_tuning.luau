-- Immersive Camping: the workshop of the camp. At its tool chest you change the camper that stands there: paint, body, wheels, suspension,
-- light and glass, performance, and what is fixed to its rear, its roof and its front (camp_life_mounts). You see every choice on the
-- camper itself before you pay for it, and the camera goes round to where it is.
-- The parts are the game's own ones, the same its workshops sell; which of them a camper takes was tried out one by one on
-- 29 December 2026 (camp_life_tuning_parts). They count as paint and parts, so camp_life_look keeps them with the camper.
-- What a game's part can't do for a camper (power, the exhaust's smoke) is done here while you drive: "tuning_<slot>" in vise.storage.
local PARTS = require("camp_life_tuning_parts")
local tr = require("camp_life_text")
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local LOOK_LR, LOOK_UD = vise.joaat("INPUT_LOOK_LR"), vise.joaat("INPUT_LOOK_UD")
local WAIT_S = 0.16 -- so long a choice has to stay before the camper gets it: whoever leafs on quickly waits for nothing
local AGAIN_S, FAST_S = 0.38, 0.07 -- held down: how long until it goes on by itself, and how fast
local EVERY_S = 1.5 -- how often the one you drive is looked at
local ROWS = 8
local EVO = { "throttle", "rpm", "power", "load" } -- what the effects of an exhaust may ask for
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = {}
	local try, W, Mounts = api.try, api.window, api.mounts
	local on: any = nil
	local Look = require("camp_life_tuning_look")(W)
	Look.upper = api.upper
	local function hex(p: number): string return string.format("%08X", p) end

	-- ---- what a camper has ------------------------------------------------------------------------------------------------------------

	-- orig: the parts it had when it came to the workshop for the first time; "back to stock" means them. No two campers of a kind leave the factory alike.
	-- { has = { ["wheel:12"] = true }, set = { engine = 3 } }: what was bought for it and may be fitted again for nothing, and what is no part of the game
	local function kept(slot: string, model: string): any
		local t = vise.storage.get("tuning_" .. slot)
		local out: any = { has = {}, set = {} }
		if type(t) ~= "table" or t.model ~= model then return out end
		for one in string.gmatch(tostring(t.has or ""), "[^,]+") do out.has[one] = true end
		for key, n in string.gmatch(tostring(t.set or ""), "([%w_]+)=(%d+)") do out.set[key] = tonumber(n) end
		if type(t.orig) == "string" and #t.orig % 16 == 0 then
			out.orig = {}
			for i = 1, #t.orig, 16 do out.orig[tonumber(string.sub(t.orig, i, i + 7), 16) :: number] = tonumber(string.sub(t.orig, i + 8, i + 15), 16) end
		end
		return out
	end
	local function keep(slot: string, model: string, t: any): boolean
		local has, set = {}, {}
		for one in t.has do table.insert(has, one) end
		for key, n in t.set do if n > 0 then table.insert(set, key .. "=" .. n) end end
		table.sort(has)
		table.sort(set)
		local orig = {}
		for s, p in t.orig or {} do table.insert(orig, hex(s) .. hex(p)) end
		table.sort(orig)
		return vise.storage.set("tuning_" .. slot, if #has + #set + #orig > 0 then { model = model, has = table.concat(has, ","), set = table.concat(set, ","), orig = if #orig > 0 then table.concat(orig) else nil } else nil) and true or false
	end
	M.of = kept
	function M.forget(slot: string) vise.storage.set("tuning_" .. slot, nil) end
	function M.move(from: string, to: string)
		vise.storage.set("tuning_" .. to, vise.storage.get("tuning_" .. from))
		vise.storage.set("tuning_" .. from, nil)
	end

	-- ---- power, on the road ------------------------------------------------------------------------------------------------------------

	-- How much stronger all of it together makes the engine; 1 is as it left the factory.
	function M.power(set: any): number
		local f = 1
		for _, g in PARTS.POWER do f += (g.adds[set[g.key] or 0] or 0) end
		return f
	end
	-- The smoke: the game's own effect for it, which looks at how far the gas is down. It comes out of the hole of the pipe (camp_life_mounts).
	-- { effect, from high pipes, from its own pipe at the side }, both { how big, down by, out to its side by }, in degrees. 0, 0 is straight back, into the
	-- camera of who drives, and straight up it hid the road: so the smoke goes down and out to the side (looked at while driving, 30 December 2026: rauch62.py).
	-- Flames go the way the hole looks.
	local SMOKE: { any } = { { "veh_exhaust_coal_roll", { 1.15, 35, 50 }, { 1.2, 5, 65 } }, { "veh_exhaust_coal_roll", { 1.9, 35, 50 }, { 2.0, 5, 65 } }, { "veh_exhaust_nitrous", { 7.0, -25, 0 }, { 7.0, 0, 90 } } }
	local GAS, CORE = vise.joaat("INPUT_VEH_ACCELERATE"), vise.joaat("core")
	local function signed(name: string): number local h = vise.joaat(name) return if h > 0x7FFFFFFF then h - 0x100000000 else h end
	local smoke: any = nil -- { h, n = which one, list = the effects that run, t, gas }
	local function smoke_off()
		if smoke then for _, id in smoke.list do try("GRAPHICS::STOP_PARTICLE_FX_LOOPED", "i32,b->", id, false) end end
		smoke = nil
	end
	M.smoke_off = smoke_off
	local function smoke_on(h: string, n: number, outlets: { any })
		smoke_off()
		smoke = { h = h, n = n, list = {}, t = 0, gas = 0 }
		try("STREAMING::REQUEST_NAMED_PTFX_ASSET", "u32->", CORE)
		for _, o in outlets do
			local how = SMOKE[n][if o.low then 3 else 2]
			try("GRAPHICS::USE_PARTICLE_FX_ASSET", "u32->", CORE)
			local id = try("GRAPHICS::_START_PTFX_LOOPED_ON_ENTITY", "i32,h,v3,v3,f32,b,b,b,b,i32->i32", signed(SMOKE[n][1]), h, o[1], o[2], o[3], math.rad(how[2]), 0, math.rad(if o[1] < 0 then -how[3] else how[3]), how[1], false, false, false, false, 0)
			if type(id) == "number" and id > 0 then table.insert(smoke.list, id) end
		end
	end
	local function smoke_tick(dt: number)
		if not smoke then return end
		if not api.exists(smoke.h) or not smoke.show and api.current_vehicle() ~= smoke.h then smoke_off() return end
		if smoke.show then smoke.show += dt end
		local gas = if smoke.show then (if smoke.show % 3.2 < 1.9 then 1 else 0) else try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, GAS) -- shown in the workshop: on the gas and off it, again and again
		gas = if type(gas) == "number" then math.clamp(gas, 0, 1) else 0
		smoke.gas += (gas - smoke.gas) * math.min(1, dt * (if gas > smoke.gas then 8 else 2.5)) -- it comes at once and goes slowly
		smoke.t -= dt
		if smoke.t > 0 then return end
		smoke.t = 0.05
		for _, id in smoke.list do for _, name in EVO do try("GRAPHICS::SET_PARTICLE_FX_LOOPED_EVOLUTION", "i32,i32,f32,b->", id, signed(name), smoke.gas, false) end end
	end
	local strong: { [string]: number } = {}
	local wait = 0
	function M.tick(dt: number) -- in every tick
		smoke_tick(dt)
		M.watch()
		wait -= dt
		if wait > 0 then return end
		wait = EVERY_S
		local h = api.current_vehicle()
		local slot = if h then api.slot_of(h) else nil
		if not h or not slot or on then return end
		local model = api.st()[slot].model
		local set = kept(slot, model).set
		local n = set.smoke or 0
		if n > 0 and SMOKE[n] and not (smoke and smoke.h == h and smoke.n == n) then smoke_on(h, n, Mounts.outlets(slot, model)) end
		local f = M.power(set)
		if f > 1 or strong[h] and strong[h] ~= f then try("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE", "h,f32->", h, f) end -- said again and again: a load forgets it
		strong[h] = if f > 1 then f else nil
	end

	-- ---- one group of choices ---------------------------------------------------------------------------------------------------------------

	-- A group of the parts file: { key, name, kind = "part", "set" or "mount", slots, options = { { name, price, { parts } or nil } } }. 0 is as it came.
	local function current(slot: number): number
		local p = try("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", on.h, slot)
		return if type(p) == "number" and p ~= slot then p % 0x100000000 else 0
	end
	local function stock(g: any): { number }
		local out = {}
		for _, slot in g.all do table.insert(out, on.orig[slot] or 0) end
		return out
	end
	-- Puts a choice on: in each of its slots what belongs there, and nothing else.
	local function put(g: any, want: { number })
		local new_ones = {}
		for k, w in want do -- the slots of the group, and behind them those that change along with it
			local slot = g.all[k]
			local is, new = current(slot), w
			if is ~= new then
				if is ~= 0 then try("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", on.h, is) end
				if new ~= 0 then table.insert(new_ones, new) end
			end
		end
		for _, p in new_ones do try("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32->", on.h, p) end
		if g.lifts then on.settle = 0.35 end
	end
	local fit: any, restore: any
	-- A kit: every choice in it. Whatever the one before it had changed goes back first.
	local function fit_kit(g: any, i: number)
		local kit = if i > 0 then g.kits[i].with else {}
		local taken: { [number]: boolean } = {} -- one foil goes straight in the place of the other: the game needs a moment to take one off
		for key in kit do local o = on.by[key] if o and o.slots then for _, slot in o.slots do taken[slot] = true end end end
		for key in on.kit_on do
			local o = on.by[key]
			if kit[key] == nil and o and not (o.slots and taken[o.slots[1]]) then restore(o) end
		end
		on.kit_on = {}
		for key, k in kit do if on.by[key] then fit(on.by[key], math.min(k, on.by[key].count)) on.kit_on[key] = true end end
	end
	fit = function(g: any, i: number)
		if g.kind == "kit" then fit_kit(g, i) return end
		if g.kind == "mount" then Mounts.try_on(on.slot, on.model, g.place, i) return end
		if g.kind == "set" then on.trying[g.key] = i end
		if g.key == "smoke" and on.deep then M.show_smoke(i) end
		if not g.slots then return end
		local want = if i > 0 then PARTS.parts(g, i) else stock(g)
		if g.also and i > 0 then table.insert(want, on.orig[g.also] or 0) end -- that one as the camper came
		put(g, want)
	end
	-- What was only tried on comes off again: back to what is paid for. Several groups may share a slot (one colour or one foil).
	restore = function(g: any)
		if g.kind ~= "part" then fit(g, on.is[g.key] or 0) return end
		local was = {}
		for _, slot in g.all do table.insert(was, on.base[slot] or 0) end
		put(g, was)
	end
	-- Which choice is on the camper now.
	local function fitted(g: any): number
		if g.kind == "kit" then return 0 end
		if g.kind == "mount" then return Mounts.which(on.slot, on.model, g.place) end
		if g.kind == "set" then return on.kept.set[g.key] or 0 end
		local is = current(g.slots[g.tell or 1])
		return if is == 0 then 0 else PARTS.find(g, is)
	end
	local function learn() -- what is in the slots now is paid for
		on.base = {}
		for _, g in on.by do if g.kind == "part" then for _, slot in g.all do on.base[slot] = current(slot) end end end
	end
	local function price(g: any, i: number): number
		if i == 0 or i == on.is[g.key] or on.kept.has[g.key .. ":" .. i] then return 0 end
		if g.kind == "mount" then return Mounts.price(on.slot, on.model, g.place, i) end
		return PARTS.price(g, i)
	end
	local function group(): any return on.rows[on.i] end
	-- Before you pay: what comes out of the pipes, as if somebody stepped on the gas; and the headlights are on where their colour is chosen.
	function M.show_smoke(n: number)
		if n > 0 and SMOKE[n] then smoke_on(on.h, n, Mounts.outlets(on.slot, on.model)) if smoke then smoke.show = 0 end else smoke_off() end
	end
	local function lights(yes: boolean)
		if yes ~= (on.lit == true) then on.lit = yes try("VEHICLE::SET_VEHICLE_LIGHTS", "h,i32->", on.h, if yes then 2 else 0) end
	end
	local function undo() -- what was only tried on goes back
		on.wait = nil
		local g = group()
		if on.pick[g.key] ~= on.is[g.key] then on.pick[g.key] = on.is[g.key] restore(g) end
	end
	local function show_row() on.look, on.spot = group().look or on.cat.look, string.match(group().key, "^(.-)%d*$") end
	local function open_cat(k: number)
		on.k = (k - 1) % #on.cats + 1
		on.cat = on.cats[on.k]
		on.rows, on.i, on.top = on.cat.groups, 1, 1
		for _, g in on.rows do
			if on.is[g.key] == nil then on.is[g.key] = fitted(g) end
			on.pick[g.key] = on.is[g.key]
		end
		show_row()
	end
	local function choose(by: number)
		local g = group()
		local n = g.count
		local f = PARTS.families(g)
		local was = on.pick[g.key]
		local i = (if f and was > 0 then f.at[was] else was) + by
		i = if i < 0 then n elseif i > n then 0 else i
		on.pick[g.key] = if f and i > 0 then f.seq[i] else i
		on.wait = WAIT_S
		W.pages.sound("klick")
	end
	local function family(by: number) -- colours: on to the next kind, to the one that stands for it
		local g = group()
		local f = PARTS.families(g)
		if not f then return end
		local k = f.of[on.pick[g.key]] or (if by > 0 then 0 else 1)
		on.pick[g.key] = f.list[(k - 1 + by) % #f.list + 1].best
		on.wait = WAIT_S
		W.pages.sound("klick")
	end
	local function buy()
		local g = group()
		local i = on.pick[g.key]
		if i == on.is[g.key] then return end
		if g.kind == "kit" and i == 0 then on.is[g.key] = 0 W.pages.sound("klick") return end -- nothing comes off: what is bought is yours
		local cost = price(g, i)
		if cost > 0 and api.bank(cost) < cost then api.tell(string.format(tr("Dafür fehlt Geld ($%d)."), cost)) return end
		if on.wait then on.wait = nil fit(g, i) end
		if cost > 0 and not api.pay(cost) then return end
		local function take(o: any, k: number)
			on.is[o.key], on.pick[o.key] = k, k
			if o.kind == "mount" then Mounts.take(on.slot, on.model, o.place, k) return end
			if o.keeps and k > 0 then on.kept.has[o.key .. ":" .. k] = true end
			if o.kind == "set" then on.kept.set[o.key] = k end
		end
		if g.kind == "kit" then
			for key, k in g.kits[i].with do if on.by[key] then take(on.by[key], math.min(k, on.by[key].count)) end end
			on.kit_on = {}
			if not keep(on.slot, on.model, on.kept) then api.tell("Das ließ sich nicht speichern.") end
		elseif g.kind == "mount" then Mounts.take(on.slot, on.model, g.place, i)
		else
			if g.keeps and i > 0 then on.kept.has[g.key .. ":" .. i] = true end
			if g.kind == "set" then on.kept.set[g.key] = i end
			if not keep(on.slot, on.model, on.kept) then api.tell("Das ließ sich nicht speichern.") end
		end
		for _, o in on.by do if o.kind == "kit" then on.is[o.key], on.pick[o.key] = 0, 0 end end -- a kit is no more than its parts: with another part it is none any more
		on.is[g.key], on.pick[g.key] = i, i
		W.pages.sound("schalter")
		on.spent += cost
		if g.slots or g.kind == "kit" then
			learn()
			for _, o in on.by do if o.kind == "part" then on.is[o.key] = fitted(o) on.pick[o.key] = on.is[o.key] end end -- a foil takes the place of the colour
			api.look_keep(on.slot, on.h)
		end
		api.log(string.format("workshop: %s %d for $%d", g.key, i, cost))
	end

	-- ---- the camera -------------------------------------------------------------------------------------------------------------------------------

	-- Where it looks: for every row the very place that changes, as in the game's own shops; the part of the camper where a row has none.
	-- In the camper's own frame: { from where (turned about it, 0 = straight ahead of its nose), how high, how far, the point along it, over the ground, to its right }
	local function eye_for(look: string, spot: string?): any
		local b, f = on.back, on.front
		local side = if on.c.left then -1 else 1 -- from the side the camp is not on
		local m = Mounts.BODY[on.model]
		if m and spot then
			local up = select(3, api.pos(on.h)) - on.floor -- its middle over the ground: what is measured there goes up and down with it
			local top, wall, rear = up + m.top, m.back, math.pi
			local axle = if m.van then -0.9 else f - 2.0
			local E: any = {
				ride = { 1.0 * side, 0.3, 9.5, (b + f) / 2, 1.1, 0 },
				grille = { 0.35 * side, 0.4, 4.4, m.nose, up + m.high, 0 }, bumper_f = { 0.45 * side, 0.5, 4.4, m.nose, 0.7, 0 }, head = { 0.4 * side, 0.4, 4.2, m.nose, up + m.high - 0.1, 0 },
				mirrors = { 0.55 * side, 0.2, 3.6, f - 0.6, top - 1.1, -0.6 * side }, strip = { 0.3 * side, 0.3, 4.8, m.nose - 0.4, top - 0.8, 0 }, tint_front = { 0.35 * side, 0.3, 5.0, m.nose - 0.4, top - 1.0, 0 },
				inside = { 0.95 * side, 0.7, 4.0, f - 0.9, top - 1.1, 0 }, tint = { 1.25 * side, 0.3, 7.0, (b + f) / 2 + 0.6, top - 1.0, 0 },
				bumper_r = { rear - 0.45 * side, 0.5, 4.4, wall, 0.7, 0 }, trim = { rear - 0.5 * side, 0.7, 5.6, wall, top - 1.4, 0 }, sticker = { rear - 0.3 * side, 0.2, 3.6, wall, top - 1.1, 0 },
				tyre = { 1.2 * side, 0.2, 4.2, axle, 0.6, 0 }, size = { 1.1 * side, 0.4, 6.0, axle - 0.6, 0.9, 0 }, rim = { 1.35 * side, 0.2, 3.3, axle, 0.6, 0 },
				rim_small = { 1.35 * side, 0.2, 3.3, axle, 0.6, 0 }, rim_paint = { 1.35 * side, 0.2, 3.3, axle, 0.6, 0 }, brake = { 1.4 * side, 0.1, 2.6, axle, 0.6, 0 },
				roof_front = { 0.6 * side, 1.6, 5.6, m.fore or m.to, top + 0.3, 0 }, roof_mid = { 1.2 * side, 1.9, 7.0, m.mid or (m.from + m.to) / 2, top + 0.4, 0 },
				roof_side = { -1.3, 1.9, 6.0, (m.mid or (m.from + m.to) / 2) - 0.6, top + 0.2, 0.4 }, roof_rear = { rear - 0.75 * side, 1.7, 5.8, m.from + 0.7, top + 0.3, 0 }, roof_edge = { 1.2 * side, 0.3, 7.5, (m.from + m.to) / 2, top - 0.2, 0 },
				rear_wall = { rear - 0.4 * side, 0.5, 4.4, wall, up + m.hang + 0.2, m.spare or 0 }, rear_low = { rear - 0.35 * side, 0.5, 3.8, wall, up + m.low + 0.4, -m.half + 0.5 }, pipes = { rear - 0.55 * side, 0.6, 6.6, wall, top + 0.1, 0 },
				smoke = { rear - 0.7 * side, 1.0, 8.0, wall, top + 0.3, 0 }, hook = { rear - 0.6 * side, 0.4, 2.4, if m.ball then m.ball[1] else m.eggs[1], up + (if m.ball then m.ball[2] else m.eggs[2]) - 0.1, 0 },
				flag = { rear + 0.5, 0.3, 5.4, wall - 0.4, top - 0.5, -m.half + 0.5 }, nose = { 0.4 * side, 0.4, 4.2, m.nose, up + m.high + 0.1, 0 },
				-- the snorkel is on its right, the ladder at the side without the door, whatever side the camp is on
				bull = { 0.45 * side, 0.5, 5.0, m.nose + 0.2, up + m.high - 0.4, 0 }, snorkel = { -0.65, 0.4, 5.2, m.pillar or f, top - 0.5, 0.4 }, ladder = { -1.2 * (m.wall or -1), 0.5, 6.0, m.rung, top - 1.0, 0.6 * (m.wall or -1) },
			}
			if E[spot] then return E[spot] end
		end
		local V: any = {
			front = { 0.55 * side, 0.9, 6.4, f - 1.6, 1.3 }, rear = { math.pi - 0.55 * side, 0.9, 6.6, b + 1.4, 1.4 }, roof = { 0.9 * side, 3.4, 9.4, (b + f) / 2, 2.4 },
			wheels = { 1.15 * side, 0.35, 5.0, f - 2.0, 0.8 }, all = { 0.8 * side, 1.5, 10.5, (b + f) / 2, 1.4 }, side = { math.pi / 2 * side, 1.2, 9.0, (b + f) / 2, 1.3 },
		}
		return V[look] or V.all
	end
	local function aim(dt: number)
		local e = eye_for(on.look, on.spot)
		local place = on.look .. (on.spot or "")
		if place ~= on.looked then on.looked, on.da, on.dz = place, 0, 0 end
		local ax, ay = 0, 0
		for _, a in { LOOK_LR, LOOK_UD } do try("PAD::ENABLE_CONTROL_ACTION", "i32,u32->", 0, a) end
		local yaw = try("CAMERA::GET_GAMEPLAY_CAM_RELATIVE_HEADING", "->f32")
		local pitch = try("CAMERA::GET_GAMEPLAY_CAM_RELATIVE_PITCH", "->f32")
		if type(yaw) == "number" and type(pitch) == "number" then -- the mouse turns the game's own camera; ours goes along
			if on.yaw then
				local d = (yaw - on.yaw + math.pi) % (2 * math.pi) - math.pi
				if math.abs(d) < 1 then ax = d end
				if math.abs(pitch - on.pitch) < 0.7 then ay = pitch - on.pitch end
			end
			on.yaw, on.pitch = yaw, pitch
		end
		on.da += ax
		on.dz = math.clamp(on.dz - ay * 3, -1.2, 4)
		local k = if dt == 0 then 1 else math.min(1, dt * 4)
		local want = { e[1] + on.da, math.max(0.25, e[2] + on.dz), e[3], e[4], e[5], e[6] or 0 }
		on.at = on.at or want
		on.at[1] += ((want[1] - on.at[1] + math.pi) % (2 * math.pi) - math.pi) * k
		for i = 2, 6 do on.at[i] += (want[i] - on.at[i]) * k end
		local a, high, far, along, up = on.at[1], on.at[2], on.at[3], on.at[4], on.at[5]
		local floor = on.floor
		-- the menu covers the left: on a normal screen the camper moves to the right of it
		local cx, cy = on.x - math.sin(on.head) * along + math.cos(on.head) * on.at[6], on.y + math.cos(on.head) * along + math.sin(on.head) * on.at[6]
		local dir = on.head + a -- where the eye is, seen from the camper
		local ex, ey = cx - math.sin(dir) * far, cy + math.cos(dir) * far
		local g = api.ground_z(ex, ey, floor + 3)
		local ez = math.max(floor + up + high, if g and g < floor + 3 then g + 0.3 else -1e9)
		local rx, ry = math.cos(dir), math.sin(dir) -- to the right in the picture is this way, turned round
		local shift = -far * 0.24 * math.clamp((2900 - W.draw.width()) / 980, 0.15, 1)
		local tx, ty = cx - rx * shift, cy - ry * shift
		local flat = math.sqrt((tx - ex) ^ 2 + (ty - ey) ^ 2)
		on.seen = (on.seen or 1.5) - dt -- the first second and a half it is only coming
		if on.seen <= 0 then
			on.seen = 0.4
			if try("CAMERA::IS_CAM_RENDERING", "i32->b", on.cam) == false then -- the game took the picture for something of its own: take it back
				api.log("workshop: the camera is ours again")
				try("CAMERA::SET_CAM_ACTIVE", "i32,b->", on.cam, true)
				try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
			end
		end
		try("CAMERA::SET_CAM_COORD", "i32,v3,b->", on.cam, ex, ey, ez, false)
		try("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", on.cam, math.atan2(floor + up - ez, flat), 0.0, math.atan2(-(tx - ex), ty - ey), 2, false)
	end

	-- ---- the window ----------------------------------------------------------------------------------------------------------------------------------

	local function held(I: any, dt: number): number
		local by = if I.held("left") then -1 elseif I.held("right") then 1 else 0
		if by == 0 then on.hold = nil return 0 end
		if not on.hold or on.hold.by ~= by then on.hold = { by = by, t = AGAIN_S } return by end
		on.hold.t -= dt
		if on.hold.t > 0 then return 0 end
		on.hold.t = FAST_S
		return by
	end
	local function update(dt: number)
		if not api.exists(on.h) then M.stop() W.close() return end
		local I = W.input
		on.t += dt
		if on.settle then -- a camper at rest does not notice that its springs have changed
			on.settle -= dt
			if on.settle <= 0 then
				on.settle = nil
				try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", on.h, 0, 0, 0.3)
			end
		end
		-- it stays where it is, whatever the new wheels stand on
		on.look_after = (on.look_after or 0) - dt
		if on.look_after <= 0 then
			on.look_after = 0.2
			local x, y, z = api.pos(on.h)
			if math.abs(x - on.x) + math.abs(y - on.y) > 0.25 or math.abs(z - on.z) > 1.6 then
				try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", on.h, on.x, on.y, math.max(z, on.z) + 0.1, false, false, false, 0.0)
				try("ENTITY::SET_ENTITY_HEADING", "h,f32->", on.h, on.head)
				try("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", on.h, 0, 0, 0)
			end
		end
		aim(dt)
		if on.wait then
			on.wait -= dt
			if on.wait <= 0 then on.wait = nil fit(group(), on.pick[group().key]) end
		end
		if on.deep then
			local step = held(I, dt)
			local tab = if I.pressed("tab_left") then -1 elseif I.pressed("tab_right") then 1 else 0
			if PARTS.families(group()) then
				if tab == 0 then tab = if I.pressed("up") then -1 elseif I.pressed("down") then 1 else 0 end
				if tab ~= 0 then family(tab) end
			elseif step == 0 then step = tab end
			if step ~= 0 then choose(step) end
			if I.pressed("accept") then buy() elseif I.pressed("back") then undo() on.deep = false smoke_off() lights(false) W.pages.sound("klick") end
			return
		end
		if I.pressed("tab_left") then open_cat(on.k - 1) W.pages.sound("klick") elseif I.pressed("tab_right") then open_cat(on.k + 1) W.pages.sound("klick") end
		local by = if I.pressed("up") then -1 elseif I.pressed("down") then 1 else 0
		if by ~= 0 then
			on.i = (on.i - 1 + by) % #on.rows + 1
			show_row()
			W.pages.sound("klick")
		end
		if I.pressed("accept") then
			on.deep, on.hold = true, nil
			if group().key == "smoke" then M.show_smoke(on.pick.smoke) end
			lights(on.spot == "head")
			W.pages.sound("klick")
		elseif I.pressed("back") then W.close() M.stop() end
	end
	local function name_of(g: any, i: number): string
		if i == 0 then return tr(g.none or "Serie") end
		if g.kind == "mount" then return tr(Mounts.name(on.model, g.place, i)) end
		return PARTS.name(g, i, tr)
	end
	-- What it can do, from 0 to 10, as it is now and with the choice. Rough figures: the camper's own ones of the garage, and what each part adds to them.
	local BASE: any = { speed = 3.4, pull = 2.6, road = 3.2, wild = 2.4 }
	local function able(with: { [string]: number }): { number }
		local power = M.power(with) - 1
		local by = PARTS.effect(on.by, with)
		return { BASE.speed + power * 2.6, BASE.pull + power * 4.2, BASE.road + by.road, BASE.wild + by.wild }
	end
	local function figures(): any
		local now, new = {}, {}
		for key, i in on.is do now[key], new[key] = i, i end
		for key, i in on.kept.set do now[key], new[key] = i, i end
		local g = group()
		if g.kind == "kit" then if on.pick[g.key] > 0 then for key, i in g.kits[on.pick[g.key]].with do new[key] = i end end
		else new[g.key] = on.pick[g.key] end
		local a, b = able(now), able(new)
		return { { "Geschwindigkeit", a[1], b[1] }, { "Beschleunigung", a[2], b[2] }, { "Asphalthandling", a[3], b[3] }, { "Offroadhandling", a[4], b[4] } }
	end
	local function draw(top: boolean)
		if not on then return end
		local g = group()
		local i = on.pick[g.key]
		on.top = math.clamp(math.clamp(on.top, on.i - ROWS + 1, on.i), 1, math.max(1, #on.rows - ROWS + 1))
		local tabs, rows = {}, {}
		for _, c in on.cats do table.insert(tabs, tr(c.name)) end
		for _, r in on.rows do table.insert(rows, tr(r.name)) end
		local v: any = { t = on.t, tabs = tabs, tab = on.k, rows = rows, i = on.i, top = on.top, deep = on.deep, money = api.bank(0) }
		if on.deep then
			local cost = price(g, i)
			local note = if g.kind == "kit" and i > 0 then g.kits[i].words else g.note
			if on.noted ~= note then on.noted, on.lines = note, if note then W.lines(note, 720, 17) else nil end
			v.title, v.name, v.note, v.n, v.count = tr(g.name), name_of(g, i), on.lines, i, g.count
			v.swatches, v.price, v.is, v.owned = PARTS.swatches(g, i), cost, i == on.is[g.key], cost == 0
			v.maker, v.car = on.maker, on.car
			if on.figured ~= g.key .. i .. on.is[g.key] then on.figured, on.stats = g.key .. i .. on.is[g.key], figures() end
			v.stats = on.stats
		end
		Look.draw(v)
	end

	-- ---- beginning and ending --------------------------------------------------------------------------------------------------------------------------

	function M.on(): boolean return on ~= nil end
	-- What stands or hangs close to the camper would push it about when it comes down or gets bigger wheels: it is soft as long as the workshop is open.
	local function soft(c: any, yes: boolean)
		for _, item in c.list do
			if item.obj and api.exists(item.obj) then
				local dx, dy = item.x - c.x, item.y - c.y
				local side, along = math.cos(c.h) * dx + math.sin(c.h) * dy, math.cos(c.h) * dy - math.sin(c.h) * dx
				if math.abs(side) < 2.9 and math.abs(along) < 8.5 then try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", item.obj, not yes, not yes, false) end
			end
		end
	end
	function M.start(h: string)
		local c = api.site()
		local slot = api.slot_of(h)
		if on or not c or not slot or api.wanted() then return end
		local model = api.st()[slot].model
		local back, front = api.length(h)
		if back >= 0 then back, front = -4, 4 end
		local x, y, z = api.pos(h)
		on = { c = c, h = h, slot = slot, model = model, ped = api.me(), t = 0, kept = kept(slot, model), is = {}, pick = {}, trying = {}, back = back, front = front, x = x, y = y, z = z, head = try("ENTITY::GET_ENTITY_HEADING", "h->f32", h) or 0,
			floor = c.floor or z - 1, maker = api.garage.model(model).name, car = api.st().names[slot] or api.garage.model(model).short, da = 0, dz = 0, look = "all", spent = 0, by = {}, kit_on = {}, base = {} }
		on.cats = {}
		for _, cat in PARTS.CATS do -- only what this one takes
			local list = {}
			for _, g in cat.groups do
				if g.place then
					local n = Mounts.count(model, g.place)
					if n > 0 then table.insert(list, setmetatable({ count = n }, { __index = g } :: any)) end
				elseif not g.only or table.find(g.only, model) then table.insert(list, setmetatable({ count = PARTS.count(g), slots = PARTS.slots(g), all = PARTS.all(g) }, { __index = g } :: any)) end
			end
			for _, g in list do on.by[g.key] = g end
			if #list > 0 then table.insert(on.cats, { name = cat.name, look = cat.look, groups = list }) end
		end
		on.saved = api.look_read(h)
		local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", EYE, x, y, z + 3, 0.0, 0.0, 0.0, 46.0, true, 2)
		if type(cam) ~= "number" or cam == 0 or cam == -1 then on = nil api.tell("Die Werkstatt geht gerade nicht.") return end
		on.cam = cam
		on.orig = on.kept.orig
		learn()
		if not on.orig then
			on.orig = {}
			for s, p in on.base do if p ~= 0 then on.orig[s] = p end end
			on.kept.orig = on.orig
		end
		for _, g in on.by do on.is[g.key] = fitted(g) end
		soft(c, true)
		on.high = (on.is.ride or 0) .. " " .. (on.is.size or 0)
		open_cat(1)
		aim(0)
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, true, 600, true, false, 0)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", on.ped, true)
		on.view = W.scene({ update = update, draw = draw })
		api.log("workshop opened: " .. slot)
	end
	function M.watch() if on and on.t > 0.2 and not W.shown(on.view) then M.stop() end end -- closed by something else
	function M.stop()
		if not on then smoke_off() return end
		local o = on
		local g = group()
		if api.exists(o.h) then
			if on.pick[g.key] ~= on.is[g.key] then restore(g) end
			lights(false)
		end
		Mounts.done(o.slot)
		smoke_off() -- the pipes may be others now
		local changed = o.high ~= (o.is.ride or 0) .. " " .. (o.is.size or 0)
		on = nil
		wait = 0
		if api.site() == o.c then
			if changed and api.exists(o.h) then -- the lights, the shelves and the rest on its wall go where the wall is now
				vise.timer.after(700, function() if not on and api.site() == o.c and api.exists(o.h) then api.rebuild(o.c, "the camper is higher or lower now") end end)
			else soft(o.c, false) end
		end
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, true, 500, true, false, 0)
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", o.cam, false)
		vise.timer.after(600, function() try("CAMERA::DESTROY_CAM", "i32,b->", o.cam, false) end)
		if api.exists(o.ped) then try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", o.ped, false) end
		if o.spent > 0 then api.log(string.format("workshop closed, $%d", o.spent)) end
	end
	M.test = { on = function(): any return on end, look = function(): any return Look end }
	return M
end
