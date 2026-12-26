-- Immersive Camping: arranging the camp, seen from above. You stay where you are and are held there. The mouse (or the right stick)
-- moves a mark over the camp, the walk action moves the eye and the mark with it, the menu buttons pick a thing up, turn it,
-- lift it, put it down and tilt the eye: from right above down to the height of a table, where you see whether a thing lies
-- on it or hangs over it. A new thing shows itself at the mark while
-- you leaf through the list. A thing in the hand touches nothing, so it can't push the camper; it can't go into it either.
local MOVE_LR, MOVE_UD = vise.joaat("INPUT_MOVE_LR"), vise.joaat("INPUT_MOVE_UD")
local SPEED, TURN, LIFT = 3.4, 1.7, 0.7 -- metres a second, radians a second, metres a second
local FAR, CLOSE, HIGH_MAX = 11.5, 3.6, 3.0 -- how far the eye is off, from above and when it is low; how high a thing may be put
local LOW, STEEP, TILT = math.rad(7), math.rad(84), 0.9 -- how the eye may be tilted, and how fast
local REACH = 11 -- metres the mark goes for one radian the mouse turns the game's own camera, which goes on behind ours
local OUT = math.pi / 2
local EYE = vise.joaat("DEFAULT_SCRIPTED_CAMERA")
local ROOF = { [18] = true, [19] = true, [58] = true } -- seen through while you arrange

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local FURN, EXT = api.furn, api.ext
	local try, dist, log, tell, W = api.try, api.dist, api.log, api.tell, api.window
	local on: any = nil -- { c = the camp, x, y = the mark in the camper's frame, hand = the thing carried, ... }

	function M.on(): boolean return on ~= nil end

	-- ---- places ---------------------------------------------------------------------------------------------------------

	-- The camper's frame is that of a camp on the right: x is away from the camper. On the left (c.m is -1) all of it is the
	-- mirror image, so what is right on the screen is left in the frame.
	local function world(x: number, y: number): (number, number)
		local c = on.c
		local s, k = math.sin(c.h), math.cos(c.h)
		x *= c.m
		return c.x + k * x - s * y, c.y + s * x + k * y
	end
	local function frame(item: any): (number, number) -- where a thing is; what hangs on the left begins at its other end
		local c = on.c
		local s, k = math.sin(c.h), math.cos(c.h)
		local dx, dy = item.x - c.x, item.y - c.y
		local span = if c.left then (FURN[item.f] :: any).span else nil
		return c.m * (k * dx + s * dy), k * dy - s * dx - (if span then span[1] + span[2] else 0)
	end
	-- How far a thing reaches in the camper's frame when it is turned by t: least x, least y, most y.
	local function reach(f: number, t: number): (number, number, number)
		local x1, y1, _, x2, y2 = api.size_of(f)
		local s, k, m = math.sin(t), math.cos(t), on.c.m
		local least, low, high = math.huge, math.huge, -math.huge
		for _, p in { { x1, y1 }, { x2, y1 }, { x1, y2 }, { x2, y2 } } do
			least = math.min(least, m * (k * p[1] - s * p[2]))
			low, high = math.min(low, s * p[1] + k * p[2]), math.max(high, s * p[1] + k * p[2])
		end
		return least, low, high
	end
	local function is_wall(item: any): boolean return (FURN[item.f] :: any).wall == true end
	-- The top of the table under that place, when the thing is small enough to stand on it.
	local function table_top(item: any, wx: number, wy: number): number
		if (FURN[item.f] :: any).top then return 0 end
		local x1, y1, _, x2, y2, z2 = api.size_of(item.f)
		local wide = math.max(x2 - x1, y2 - y1)
		if not (wide < 1 and z2 < 0.25 or wide < 0.55 and z2 < 0.7) then return 0 end
		for _, t in on.c.list do
			local top = (FURN[t.f] :: any).top
			if top and t ~= item then
				local a1, b1, _, a2, b2 = api.size_of(t.f)
				local s, k = math.sin(t.h), math.cos(t.h)
				local dx, dy = wx - t.x, wy - t.y
				local lx, ly = k * dx + s * dy, k * dy - s * dx
				if lx > a1 - 0.05 and lx < a2 + 0.05 and ly > b1 - 0.05 and ly < b2 + 0.05 then return top + t.up end
			end
		end
		return 0
	end
	-- A small thing rests on whatever is really under it, to the centimetre.
	local function rest(item: any, wx: number, wy: number): number
		local up = table_top(item, wx, wy)
		if up == 0 then return 0 end
		local g = on.g or on.c.floor
		local z = api.below(wx, wy, g + up + 0.3, g + up - 0.3, item.obj)
		local _, _, low = api.size_of(item.f)
		return if z then z - g - low else up
	end
	-- How far a thing is over what stands below it: 0 when it lies on it, less when it is in it; nil when that can't be told.
	local function gap(item: any): number?
		if is_wall(item) then return nil end
		local _, _, low = api.size_of(item.f)
		local z = api.below(item.x, item.y, item.z + low + 0.1, item.z + low - 2.5, item.obj)
		return if z then item.z + low - z else nil
	end
	local function touch(item: any, yes: boolean) if item.obj then try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", item.obj, yes, yes, false) end end
	local function show_at(item: any)
		if not item.obj then return end
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", item.obj, item.x, item.y, item.z, false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_HEADING", "h,f32->", item.obj, item.h)
	end
	-- The thing at the mark. It stays out of the camper and in reach of the camp.
	local function follow(item: any)
		local c = on.c
		if is_wall(item) then
			on.y = math.clamp(on.y, on.back + 0.2, on.front - 0.2)
			local key = string.format("%.2f %.2f", on.y, on.up)
			if item.key == key and item.shown == item.obj then return end
			item.key, item.shown = key, item.obj
			local at = api.fit(c, { item.f, on.wall, on.y, OUT, on.up })
			if at then item.x, item.y, item.z, item.h, item.up = at.x, at.y, at.z, at.h, at.up end
			show_at(item)
			return
		end
		local least, low, high = reach(item.f, item.h - c.h)
		if on.y + high > on.back and on.y + low < on.front then on.x = math.max(on.x, on.wall + 0.04 - least) end
		local wx, wy = world(on.x, on.y)
		local g = api.ground_z(wx, wy, c.floor + 0.6)
		if g and math.abs(g - c.floor) < 1.5 then on.g = g end
		if not on.free then on.up = rest(item, wx, wy) end
		item.x, item.y, item.up = wx, wy, on.up
		item.z = (on.g or c.floor) + on.up
		show_at(item)
		for _, r in on.riders or {} do -- what stands on a table goes with it
			local s, k = math.sin(item.h), math.cos(item.h)
			local o = r.item
			o.x, o.y, o.z, o.h, o.up = wx + k * r.x - s * r.y, wy + s * r.x + k * r.y, item.z + r.z, item.h + r.h, item.up + r.z
			show_at(o)
		end
	end

	-- ---- picking up and putting down --------------------------------------------------------------------------------------

	local function changed() on.c.dirty = true end
	local function drop_item(item: any) -- out of the camp
		local c = on.c
		local i = table.find(c.list, item)
		if not i then return end
		if item.coming then item.unwanted = true return end -- main takes it away as it comes
		if c.i > i then c.i -= 1 end
		api.take_away(item)
		table.remove(c.list, i)
	end
	local function pick(item: any)
		on.hand, on.x, on.y = item, frame(item)
		on.up, on.was = item.up, { x = item.x, y = item.y, z = item.z, h = item.h, up = item.up }
		on.free = not is_wall(item) and math.abs(table_top(item, item.x, item.y) - item.up) > 0.02
		on.riders = {}
		if (FURN[item.f] :: any).top then
			local s, k = math.sin(item.h), math.cos(item.h)
			for _, o in on.c.list do
				if o ~= item and o.up > 0 and not is_wall(o) and o.obj then
					local dx, dy = o.x - item.x, o.y - item.y
					local lx, ly = k * dx + s * dy, k * dy - s * dx
					local x1, y1, _, x2, y2 = api.size_of(item.f)
					if lx > x1 and lx < x2 and ly > y1 and ly < y2 then
						table.insert(on.riders, { item = o, x = lx, y = ly, z = o.z - item.z, h = o.h - item.h, was = { x = o.x, y = o.y, z = o.z, h = o.h, up = o.up } })
						touch(o, false)
					end
				end
			end
		end
		touch(item, false)
	end
	local function settle(item: any)
		if not item.obj then return end
		touch(item, true)
		api.settle(item)
	end
	local function put_down(): boolean
		local item = on.hand
		local px, py = api.pos(on.ped)
		if not is_wall(item) and item.up < 1.5 and dist(item.x, item.y, 0, px, py, 0) < 0.75 then tell("Da stehst du gerade.", 3) return false end
		on.hand, item.new = nil, nil
		if item.obj then settle(item) end -- else it settles when it comes
		for _, r in on.riders do settle(r.item) end
		on.riders = nil
		changed()
		return true
	end
	local function undo()
		local item = on.hand
		on.hand = nil
		if item.new then drop_item(item) return end
		item.x, item.y, item.z, item.h, item.up, item.key = on.was.x, on.was.y, on.was.z, on.was.h, on.was.up, nil
		show_at(item)
		settle(item)
		for _, r in on.riders do
			r.item.x, r.item.y, r.item.z, r.item.h, r.item.up = r.was.x, r.was.y, r.was.z, r.was.h, r.was.up
			show_at(r.item)
			settle(r.item)
		end
		on.riders = nil
	end
	local function put_away()
		local item = on.hand
		on.hand = nil
		for _, r in on.riders or {} do -- they come down to the ground
			r.item.z -= r.item.up
			r.item.up = 0
			settle(r.item)
		end
		on.riders = nil
		if not item.new then changed() end
		drop_item(item)
		log(FURN[item.f][2] .. " put away")
	end

	-- ---- a new thing --------------------------------------------------------------------------------------------------------

	-- While its row is chosen it is at the mark already. It comes into the world five metres under the ground, where there is
	-- nothing it could push, and touches nothing until it is put down.
	local function tick_new(dt: number)
		local v = W.now()
		local row = if v and v.kind == "list" and v.rows[v.i] then v.rows[v.i].peek else nil
		if row ~= on.row then on.row, on.row_t = row, 0 else on.row_t += dt end
		local want = if on.hand then nil elseif on.row_t > 0.15 or row == nil then row else on.show
		on.show = want
		local n = on.new
		if n and not table.find(on.c.list, n) then n, on.new = nil, nil end -- the game did not make it
		if n and n.f ~= want and n ~= on.hand and not n.coming then drop_item(n) n, on.new = nil, nil end
		if want and not n and not on.c.list[on.c.i] then on.new = M.make(want) end
		if on.new then follow(on.new) end
	end
	function M.make(f: number): any
		local c = on.c
		if #c.list >= api.item_max then return nil end
		local d: any = FURN[f]
		on.up, on.free = if d.wall then 1.75 else 0, false
		local wx, wy = world(on.x, on.y)
		local item = { f = f, x = wx, y = wy, z = c.floor, h = c.h + c.m * OUT, up = 0, new = true, coming = true, low = 5 }
		table.insert(c.list, item)
		return item
	end
	-- It is there: main asks for this instead of settling it. False: it was put down already, or is no longer wanted.
	function M.arrived(item: any)
		item.coming, item.low = nil, nil
		if not on or not (item == on.hand or item == on.new) then show_at(item) settle(item) return end
		touch(item, false)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", item.obj, true)
		item.key = nil
		follow(item)
	end
	local function take(f: number)
		local n = on.new
		if not n or n.f ~= f then n = if on.c.list[on.c.i] then nil else M.make(f) end
		on.new = nil
		W.resume(on.view)
		if not n then tell("Mehr Möbel passen nicht ins Camp.") return end
		on.hand, on.riders, on.was = n, {}, nil
	end

	-- ---- lists ----------------------------------------------------------------------------------------------------------------

	local function saved() if on then on.c.dirty = nil M.stop() end end
	local function save_as()
		local list = api.layout_now()
		if list then api.templates.save_as(on.c.model, list, api.keep_standard(on.c.model), saved) else tell("Einen Moment noch.", 3) end
	end
	local function rebuild(why: string)
		local c = on.c
		M.stop()
		api.rebuild(c, why)
	end
	local function camps_menu()
		local model = on.c.model
		local rows: { any } = { { "Speichern als", save_as } }
		if api.templates.any(model) then table.insert(rows, { "Vorlage löschen", function() api.templates.delete_menu(model) end }) end
		if api.has_standard(model) and not api.templates.name(model) then table.insert(rows, { "Ursprüngliches Standard-Camp", function()
			if api.keep_standard(model)(nil) then rebuild("back to the first standard") end
		end }) end
		table.insert(rows, { "Zurück", function() end })
		api.show(rows, "Vorlagen")
	end
	local function add_menu()
		local groups: { any } = { { name = "Feuer, Stühle und Extras", has = {} } }
		for f, d in FURN do if (d :: any).ext == nil and api.owned(f) and not (d :: any).hidden then table.insert(groups[1].has, f) end end
		for i, e in EXT do
			local has = api.things_of(i)
			if api.owned(has[1]) then table.insert(groups, { name = e.name, has = has }) end
		end
		local rows = {}
		for _, g in groups do
			table.insert(rows, { g.name, function()
				local things = {}
				for _, f in g.has do if not (FURN[f] :: any).hidden then table.insert(things, { FURN[f][2], function() take(f) end, peek = f }) end end
				api.show(things, g.name)
			end })
		end
		table.insert(rows, { "Vorlagen", camps_menu })
		api.show(rows, "Dazustellen")
	end
	local function finish()
		local c = on.c
		if not c.dirty then M.stop() return end
		api.show({
			{ string.format(tr("Speichern (%s)"), tr(api.templates.name(c.model) or "Standard")), function()
				local list = api.layout_now()
				if list then api.templates.save(c.model, list, api.keep_standard(c.model), saved) else tell("Einen Moment noch.", 3) end
			end },
			{ "Speichern als", save_as },
			{ "Weiter einrichten", function() W.resume(on.view) end },
			{ "Verwerfen", function() rebuild("changes thrown away") end },
		}, "Fertig")
	end

	-- ---- the buttons -----------------------------------------------------------------------------------------------------------

	-- on.moved: the walk action has answered. on.flip: which way it counts, seen once from the key or stick that goes with it.
	local function axis(hash: number, less: string, more: string): number
		for _, name in { "PAD::GET_CONTROL_NORMAL", "PAD::GET_CONTROL_UNBOUND_NORMAL" } do
			local v = try(name, "i32,u32->f32", 0, hash)
			if type(v) == "number" and math.abs(v) > 0.2 then
				local ok, stick = pcall(vise.input.pad_axis, if hash == MOVE_LR then "LX" else "LY")
				local way = if not ok or type(stick) ~= "number" or math.abs(stick) < 0.3 then 0 elseif hash == MOVE_LR then stick else -stick
				way += (if vise.input.is_down(more) then 1 else 0) - (if vise.input.is_down(less) then 1 else 0)
				if not on.flip[hash] and way ~= 0 then
					on.flip[hash] = if way * v < 0 then -1 else 1
					log(string.format("walk action %s answers, %d", more, on.flip[hash]))
				end
				on.moved = true
				return math.clamp(v, -1, 1) * (on.flip[hash] or 1)
			end
		end
		if on.moved then return 0 end
		local ok, stick = pcall(vise.input.pad_axis, if hash == MOVE_LR then "LX" else "LY")
		if ok and type(stick) == "number" and math.abs(stick) > 0.2 then return if hash == MOVE_LR then stick else -stick end
		-- the game keeps its walk action back: the letters it usually lies on, only until it answers
		return (if vise.input.is_down(more) then 1 else 0) - (if vise.input.is_down(less) then 1 else 0)
	end
	-- How far the mouse went since last time, right and forward, in metres. A script can't ask for the mouse; but the game's own
	-- camera follows it all the while, unseen behind ours.
	local function mouse(): (number, number)
		local ok, pitch, _, yaw = pcall(api.N, "CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", 2)
		if not ok or type(yaw) ~= "number" then return 0, 0 end
		local was = on.rot
		on.rot = { pitch, yaw }
		if not was then return 0, 0 end
		local dy, dx = pitch - was[1], (yaw - was[2] + math.pi) % (2 * math.pi) - math.pi
		if math.abs(dx) > 1 or math.abs(dy) > 0.7 or math.abs(dx) + math.abs(dy) < 0.0004 then return 0, 0 end -- a jump, or nothing
		if not on.mouse then on.mouse = true log("the mouse answers") end
		return -dx * REACH, dy * REACH
	end
	local function eye(): number return math.clamp((on.p - LOW) / math.rad(45), 0, 1) end -- 0: low and close, 1: from above
	local function update(dt: number)
		local I = W.input
		for _, a in { MOVE_LR, MOVE_UD } do try("PAD::ENABLE_CONTROL_ACTION", "i32,u32->", 0, a) end
		local mx, my = axis(MOVE_LR, "A", "D"), -axis(MOVE_UD, "W", "S")
		for _, a in { MOVE_LR, MOVE_UD } do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, a, true) end -- you don't walk on the spot
		local n = math.sqrt(mx * mx + my * my)
		if n > 1 then mx, my = mx / n, my / n end
		local fx, fy = -math.cos(on.a), -math.sin(on.a) -- where the eye looks, in the camper's frame; right of it: fy, -fx
		local wide, m = 0.35 + 0.65 * eye(), on.c.m -- close up everything goes slower
		local ax, ay = mouse()
		ax, ay = ax * wide * m, ay * wide
		local px, py = mx * SPEED * wide * dt * m, my * SPEED * wide * dt
		-- the walk action takes the eye and the mark along, the mouse the mark alone
		on.px = math.clamp(on.px + fy * px + fx * py, -2.5, 14)
		on.py = math.clamp(on.py - fx * px + fy * py, on.back - 7, on.front + 7)
		on.x = math.clamp(on.x + fy * (px + ax) + fx * (py + ay), -2.5, 14)
		on.y = math.clamp(on.y - fx * (px + ax) + fy * (py + ay), on.back - 7, on.front + 7)
		local off, far = math.sqrt((on.x - on.px) ^ 2 + (on.y - on.py) ^ 2), 4.6 * wide
		if off > far then -- at the edge of the picture the eye comes along
			on.px += (on.x - on.px) * (1 - far / off)
			on.py += (on.y - on.py) * (1 - far / off)
		end
		for _, d in { { "left", -1 }, { "right", 1 } } do
			if n < 0.1 and I.held(d[1]) then on.pw = math.clamp(on.pw + d[2] * TILT * dt, LOW, STEEP) end
		end
		if on.y > on.back and on.y < on.front then on.x = math.max(on.x, on.wall) end
		local item = on.hand
		if not item then
			local wx, wy = world(on.x, on.y)
			local best: any, best_d = nil, 1.3
			for _, o in on.c.list do
				local ox, oy = o.x, o.y
				if is_wall(o) and m < 0 then ox, oy = world(frame(o)) end
				local d = dist(wx, wy, 0, ox, oy, 0) - (if is_wall(o) then 0 else o.up * 0.3)
				if o.obj and not ROOF[o.f] and d < best_d then best, best_d = o, d end
			end
			if not best then for _, o in on.c.list do if o.obj and ROOF[o.f] and dist(wx, wy, 0, o.x, o.y, 0) < 1.6 then best = o end end end
			on.near = best
			if I.pressed("tab_left") then on.want = math.clamp(on.want - 0.4 * m, -1.5, 1.5) end
			if I.pressed("tab_right") then on.want = math.clamp(on.want + 0.4 * m, -1.5, 1.5) end
			if I.pressed("accept") then if best then pick(best) end
			elseif I.pressed("alt") then add_menu()
			elseif I.pressed("back") then finish() end
			return
		end
		if not is_wall(item) then
			local way = if I.held("tab_left") then 1 elseif I.held("tab_right") then -1 else 0
			if way ~= on.turn_way then on.turn_way, on.turning = way, 0 item.h += way * math.pi / 24 -- a tap: a small step
			elseif way ~= 0 then
				on.turning += dt
				if on.turning > 0.25 then item.h += way * TURN * dt end
			end
		end
		local way = if n >= 0.1 then 0 elseif I.held("up") then 1 elseif I.held("down") then -1 else 0
		if way ~= 0 then
			on.free = true
			local step = if way ~= on.lift_way then 0.01 elseif on.lift_t > 0.3 then LIFT * wide * dt else 0 -- a tap: one centimetre
			on.lift_t = if way ~= on.lift_way then 0 else on.lift_t + dt
			on.up = math.clamp(on.up + way * step, 0, HIGH_MAX)
		end
		on.lift_way = way
		follow(item)
		on.gap = gap(item)
		if on.gap and on.free and way == 0 and on.gap ~= 0 and math.abs(on.gap) < 0.008 then -- as good as on it: then on it
			on.up = math.max(0, on.up - on.gap)
			follow(item)
			on.gap = 0
		end
		if I.pressed("accept") then put_down() elseif I.pressed("alt") then put_away() elseif I.pressed("back") then undo() end
	end

	-- ---- what is seen ------------------------------------------------------------------------------------------------------------

	local bar = 900
	local function draw(top: boolean)
		if not on then return end
		local D, L = W.draw, W.look
		local item = on.hand or on.new or on.near
		local wx, wy = world(on.x, on.y)
		local mx, my = W.on_screen(wx, wy, (on.g or on.c.floor) + 0.02)
		if mx and my then
			D.shape("ring", mx - 24, my - 24, 48, 48, if on.hand then L.amber else L.white)
			D.shape("circle", mx - 4, my - 4, 8, 8, if on.hand then L.amber else L.white)
		end
		if item then
			local _, _, _, _, _, high = api.size_of(item.f)
			local x, y = W.on_screen(item.x, item.y, item.z + math.max(0.1, if is_wall(item) then 0.1 else high))
			if x and y then
				local text = tr(FURN[item.f][2])
				local color = if on.hand then L.amber else L.white
				if item == on.hand and on.gap then
					local cm = math.round(on.gap * 100)
					if cm == 0 then text, color = text .. tr("  liegt auf"), L.good
					elseif cm > 0 then text ..= string.format(tr("  schwebt %d cm"), cm)
					else text, color = text .. string.format(tr("  steckt %d cm drin"), -cm), L.bad end
				end
				local w = D.measure(text, D.cap_size(14, "bold"), "bold") + 36
				D.round_rect(x - w / 2, y - 52, w, 36, 10, L.screen)
				W.words(text, x, y - 41, 14, color, "bold", "center")
			end
		end
		if not top then return end
		local list: { any } = if on.hand then { { "mouse", "Bewegen" }, { "move", "Kamera" }, { "tilt", "Blickwinkel" }, { "turn", "Drehen" }, { "height", "Höhe" }, { "accept", "Abstellen" }, { "alt", "Wegräumen" }, { "back", "Doch nicht" } }
			else { { "mouse", "Zeigen" }, { "move", "Kamera" }, { "tilt", "Blickwinkel" }, { "turn", "Ansicht drehen" }, { "accept", "Nehmen" }, { "alt", "Dazustellen" }, { "back", "Fertig" } }
		if on.hand and is_wall(on.hand) then table.remove(list, 4) end
		local x, y = D.width() / 2, D.height() - 96
		D.round_rect(x - bar / 2 - 28, y - 22, bar + 56, 56, 14, L.screen)
		bar = x + bar / 2 - W.hints(list, x + bar / 2, y, L.grey)
	end

	-- ---- beginning and ending ---------------------------------------------------------------------------------------------------

	local function eye_at(a: number, p: number): (number, number, number)
		local e = math.clamp((p - LOW) / math.rad(45), 0, 1)
		local d = CLOSE + (FAR - CLOSE) * e
		local x, y = world(on.tx + math.cos(a) * d * math.cos(p), on.ty + math.sin(a) * d * math.cos(p))
		local g = api.ground_z(x, y, on.c.floor + 2)
		return x, y, math.max(on.c.floor + on.tz + d * math.sin(p), if g and g < on.c.floor + 2 then g + 0.25 else -1e9)
	end
	local function look(dt: number)
		local k = math.min(1, dt * 5)
		on.a += (on.want - on.a) * k
		on.p += (on.pw - on.p) * k
		-- from above it looks at the camp, from low down at the thing itself
		local e, item = eye(), on.hand or on.near
		local tz = 0.2
		if item and not is_wall(item) then
			local _, _, low, _, _, high = api.size_of(item.f)
			tz = math.clamp(item.z + low + math.min(0.15, (high - low) / 2) - on.c.floor, 0, HIGH_MAX)
		elseif item then tz = item.up end
		on.tx += (on.x + (on.px - on.x) * e - on.tx) * k
		on.ty += (on.y + (on.py - on.y) * e - on.ty) * k
		on.tz += (tz * (1 - e) - on.tz) * k
		local x, y, z = eye_at(on.a, on.p)
		try("CAMERA::SET_CAM_COORD", "i32,v3,b->", on.cam, x, y, z, false)
		try("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", on.cam, -on.p, 0.0, on.c.h + math.atan2(on.c.m * math.cos(on.a), -math.sin(on.a)), 2, false)
	end
	local function see_through(alpha: number)
		for _, o in on.c.list do if ROOF[o.f] and o.obj then try("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", o.obj, alpha, false) end end
	end
	function M.start()
		local c = api.site()
		if on or not c or api.wanted() then return end
		if not c.ready or c.list[c.i] then tell("Das Camp wird noch aufgebaut.") return end
		local ped = api.me()
		local back, front = api.length(c.camper)
		if back >= 0 then back, front = -4, 4 end
		on = { c = c, flip = {}, ped = ped, x = 4.4, y = 0, px = 4.4, py = 0, tx = 4.4, ty = 0, tz = 0, a = 0, want = 0, p = math.rad(52), pw = math.rad(52), up = 0, row_t = 0, back = back, front = front,
			wall = api.side(c, 0, 1.2) or api.side(c, -2, 1.2) or 1.35, health = try("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped) }
		-- an eye nothing is in front of: trees and roofs
		for _, e in { { 0, 52 }, { 0.5, 52 }, { -0.5, 52 }, { 0, 66 }, { 0.6, 66 }, { -0.6, 66 }, { 0, 82 } } do
			local x, y, z = eye_at(e[1], math.rad(e[2]))
			local mx, my = world(on.tx, on.ty)
			on.a, on.want, on.p, on.pw = e[1], e[1], math.rad(e[2]), math.rad(e[2])
			if api.clear_line(mx, my, c.floor + 1, x, y, z) then break end
		end
		local x, y, z = eye_at(on.a, on.p)
		local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", EYE, x, y, z, -on.p, 0.0, c.h + c.m * OUT, 50.0, true, 2)
		if type(cam) ~= "number" or cam == 0 or cam == -1 then
			on = nil
			log("no camera from above: " .. tostring(cam))
			tell("Die Ansicht von oben geht gerade nicht.")
			return
		end
		on.cam = cam
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		look(0)
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, true, 500, true, false, 0)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
		see_through(110)
		on.view = W.scene({ update = update, draw = draw })
		log(string.format("arranging from above, eye %.1f %d", on.a, math.round(math.deg(on.p))))
	end
	function M.stop()
		if not on then return end
		local o = on
		if o.new and o.new ~= o.hand then drop_item(o.new) end
		if o.hand then undo() end
		see_through(255)
		on = nil
		try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, true, 400, true, false, 0)
		try("CAMERA::SET_CAM_ACTIVE", "i32,b->", o.cam, false)
		vise.timer.after(500, function() try("CAMERA::DESTROY_CAM", "i32,b->", o.cam, false) end)
		if api.exists(o.ped) then try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", o.ped, false) end
		local v = W.now()
		while v and v ~= o.view do v = v.parent end
		if v then W.close() end
		log("arranging is over")
	end
	function M.tick(dt: number)
		if not on then return end
		if api.site() ~= on.c or on.view.failed or api.current_vehicle() then M.stop() return end
		if not W.is_open() then W.resume(on.view) end -- a list is done with
		if on.hand and not table.find(on.c.list, on.hand) then -- the game did not make it
			on.hand, on.riders = nil, nil
			tell("Das gibt es gerade nicht.", 4)
		end
		local health = try("ENTITY::GET_ENTITY_HEALTH", "h->i32", on.ped)
		if api.me() ~= on.ped or api.wanted() or type(health) == "number" and type(on.health) == "number" and health < on.health - 5 then
			M.stop()
			return
		end
		tick_new(dt)
		look(dt)
	end
	-- For the tests: what is in the hand, and where the mark is.
	function M.now(): any return on end
	return M
end
