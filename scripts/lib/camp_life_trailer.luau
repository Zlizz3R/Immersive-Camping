-- Immersive Camping: the last trailer you towed stays where you leave it, with what stands on it. (The Voyager caravan is a
-- camper of its own and not handled here.)
local ON_IT = { "kayak", "seashark", "dinghy", "sanchez", "manchez", "enduro", "blast", "blazer4", "verus", "outlaw", "bmx", "scorcher",
	"tribike", "cruiser", "airgator", "bombora", "blade500", "calder", "clarion", "cretacean", "dibnah", "flatdeck", "fortune",
	"hemming", "inflatableflamingo", "inflatabletowring", "lurepredator", "nepa", "pontoon", "rhode", "seacab", "seaenchantress",
	"sedna", "shasa", "skivvy", "speeder700gt", "squalo", "tao", "torlan", "yakuruna", "alvinov1", "aphid", "avarus", "carbonrs",
	"cliffhanger", "crusher", "double", "eboost", "erode", "esskey", "fcr", "lectro", "lombike", "mobilityscooter", "nightblade2",
	"nimbe", "pulsebike", "ragno", "sfb1000", "sovereign107", "zombieb", "bandito", "bfinjection4", "dominatorbuggy", "swamp" }
local LOAD_MAX, EACH_TICK, SPAWN_M = 3, 5, 100

return function(api: any): any
	local M: any = {}
	local try, dist, log = api.try, api.dist, api.log
	local h: string? = nil -- the trailer in the world
	local load_h: { [any]: string } = {} -- what is on it, by its record
	local held: { [string]: boolean } = {} -- put back and fixed to the trailer until somebody gets in
	local scan: any = nil -- { i, found }
	local note, tries, queue, scanned = 0, 0, nil :: any, false
	local looked = false -- its paint is read once each time it is left standing

	local function rec(): any return api.st().trailer end
	local function to_local(t: string, x: number, y: number, z: number): (number, number, number)
		return api.N("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", t, x, y, z)
	end
	function M.handle(): string? return if h and api.exists(h) then h else nil end
	function M.keeps(v: string): boolean -- the trailer, or something on it
		if v == h then return true end
		for _, l in load_h do if l == v then return true end end
		return false
	end
	function M.is(model: string): boolean local r = rec() return r ~= nil and r.model == model end
	local function write(t: string)
		local r = rec()
		r.x, r.y, r.z = api.pos(t)
		r.h = api.heading(t)
		api.keep()
	end
	-- From now on this is the trailer that stays.
	function M.adopt(t: string)
		if t == h or api.on_mission() or api.info(api.model_of(t)) or api.gt_keeps(t) then return end
		if h and api.exists(h) then try("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(h)) end
		h, load_h, held, scan, scanned, tries, queue, looked = t, {}, {}, nil, false, 0, nil, false
		api.st().trailer = { model = api.model_of(t), x = 0, y = 0, z = 0, h = 0, load = {} }
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", t, true, true)
		write(t)
		log("the trailer stays now: " .. api.model_of(t))
	end
	-- Is v standing on trailer t? In the trailer's own frame: over its bed, not beside or behind it.
	local function on_it(t: string, v: string): any
		local x, y, z = to_local(t, api.pos(v))
		local back, front = api.length(t)
		if math.abs(x) > 1.4 or y < back - 0.8 or y > front + 0.8 or z < -0.2 or z > 3.0 then return nil end
		return { model = api.model_of(v), x = x, y = y, z = z, h = (api.heading(v) - api.heading(t) + math.pi) % (2 * math.pi) - math.pi }
	end
	-- Paint and parts, in the order of the load; too long for the save, so in vise.storage. Matched by the model.
	local function looks_keep(t: string, list: any, handles: any)
		local k = { t = { model = rec().model, look = api.look_read(t) }, load = {} }
		for i, l in list do k.load[i] = { model = l.model, look = api.look_read(handles[l]) } end
		vise.storage.set("look_trailer", k)
	end
	local function look_on(v: string, model: string, i: number?)
		local k = vise.storage.get("look_trailer")
		if type(k) ~= "table" then return end
		local l = if i then (k.load or {})[i] else k.t
		if type(l) == "table" and l.model == model and l.look then api.look_apply(v, l.look) end
	end
	local function end_scan(t: string)
		local r, list, handles = rec(), {}, {}
		for _, f in scan.found do table.insert(list, f.r) handles[f.r] = f.h end
		-- what was put back and is still fixed stays counted
		for l, v in load_h do
			if api.exists(v) and held[v] then
				local known = false
				for _, v2 in handles do if v2 == v then known = true end end
				if not known and #list < LOAD_MAX then table.insert(list, l) handles[l] = v end
			end
		end
		local new = not looked or #list ~= #r.load
		for i, l in list do if not r.load[i] or r.load[i].model ~= l.model then new = true end end
		if #list ~= #r.load then log(string.format("on the trailer: %d", #list)) end
		if new then looks_keep(t, list, handles) looked = true end
		r.load, load_h, scan, scanned = list, handles, nil, true
		for _, v in handles do try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", v, true, true) end
		write(t)
	end
	local function step_scan(t: string)
		if not scan then scan = { i = 0, found = {} } end
		local x, y, z = api.pos(t)
		for _ = 1, EACH_TICK do
			scan.i += 1
			local name = ON_IT[scan.i]
			if not name or #scan.found >= LOAD_MAX then end_scan(t) return end
			local v = api.vehicle_at(x, y, z, 5.0, vise.mm3_64(name))
			if v and v ~= t then
				local r = on_it(t, v)
				if r then table.insert(scan.found, { h = v, r = r }) end
			end
		end
	end
	local function put_on(t: string, l: any, v: string)
		load_h[l], held[v] = v, true
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", v, true, true)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", v, t, 0, l.x, l.y, l.z, 0, 0, l.h, false, false, true, false, 2)
	end
	local function free(v: string)
		held[v] = nil
		try("ENTITY::DETACH_ENTITY", "h,b,b->", v, true, true)
		log("taken off the trailer")
	end
	function M.tick(dt: number)
		local r = rec()
		-- the trailer you tow now
		local car = api.current_vehicle()
		if car and api.coupled(car) then
			local b = buffer.create(16)
			if try("VEHICLE::GET_VEHICLE_TRAILER_VEHICLE", "h,buf->b", car, b) == true then
				local t = buffer.tostring(b)
				-- with Persistence Grand Theft there, the trailers behind other cars are its own
				if api.exists(t) and (not api.gt() or api.info(api.model_of(car))) then M.adopt(t) end
			end
			r = rec()
		end
		if car and held[car] then free(car) end -- you got in: it is yours to drive off
		if not r then return end
		if h and not api.exists(h) then h, scan, scanned = nil, nil, false end
		local px, py, pz = api.pos(api.me())
		if h then
			if try("ENTITY::IS_ENTITY_DEAD", "h->b", h) == true then
				h = nil
				api.st().trailer = nil
				api.keep()
				log("the trailer is a wreck")
				return
			end
			if api.speed(h) > 0.5 then scan, scanned, note, looked = nil, false, 0, false return end
			note += dt
			if queue then return end -- not while its load is on the way
			if not scanned and note > 2 then step_scan(h)
			elseif note > 45 then note, scanned = 3, false end -- something may have been put on it since
			return
		end
		if dist(px, py, pz, r.x, r.y, r.z) > SPAWN_M then tries = 0 return end
		if tries >= 3 or api.on_mission() or api.making() then return end
		local function arrived(t: string)
			h, load_h, held, scanned, note, scan, looked = t, {}, {}, true, 0, nil, true
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", t, true, true)
			queue = { i = 0 }
		end
		local there = api.vehicle_at(r.x, r.y, r.z, 4.0, r.model) -- the game kept it itself
		if there then arrived(there) log("the trailer is where you left it") return end
		tries += 1
		log("putting back the trailer")
		api.make(r.model, r.x, r.y, r.z - 0.5, r.h, function(t: string?) if t and rec() == r then arrived(t) look_on(t, r.model, nil) end end)
	end
	-- One thing after the other onto the trailer that was put back.
	function M.tick_load()
		local r = rec()
		if not queue or queue.busy or not r or not h or not api.exists(h) or api.making() then return end
		queue.i += 1
		local l = r.load[queue.i]
		if not l then queue = nil note = 0 return end
		local t = h :: string
		local x, y, z = api.at_offset(t, l.x, l.y, l.z)
		local there = api.vehicle_at(x, y, z, 1.5, l.model)
		if there and on_it(t, there) then load_h[l] = there return end
		queue.busy = true
		local q, i = queue, queue.i
		api.make(l.model, x, y, z, api.heading(t) + l.h, function(v: string?)
			q.busy = false
			if v and h == t and api.exists(t) then look_on(v, l.model, i) put_on(t, l, v) end
		end)
	end
	-- What was put back is fixed to the trailer; if you can't get in like that, this lets go of it.
	function M.wants(at: any)
		for l, v in load_h do
			if held[v] and api.exists(v) then
				local x, y, z = api.pos(v)
				at("load", x, y, z, 2.4, "Ladung losmachen", function() if held[v] and api.exists(v) then free(v) end end)
			end
		end
	end
	function M.clear() h, load_h, held, scan, scanned, tries, note, queue = nil, {}, {}, nil, false, 0, 0, nil end
	function M.encode(r: any): string
		if not r then return "" end
		local out = { string.format("%s,%.2f,%.2f,%.2f,%.3f", r.model, r.x, r.y, r.z, r.h) }
		for _, l in r.load do table.insert(out, string.format("%s,%.2f,%.2f,%.2f,%.3f", l.model, l.x, l.y, l.z, l.h)) end
		return table.concat(out, "/")
	end
	function M.decode(text: string): any
		local r: any = nil
		if text ~= "" then for i, t in string.split(text, "/") do
			local f = string.split(t, ",")
			local e = { model = f[1], x = tonumber(f[2]), y = tonumber(f[3]), z = tonumber(f[4]), h = tonumber(f[5]) }
			if not (e.x and e.y and e.z and e.h) then return r end
			if i == 1 then r = e r.load = {} elseif #r.load < LOAD_MAX then table.insert(r.load, e) end
		end end
		return r
	end
	return M
end
