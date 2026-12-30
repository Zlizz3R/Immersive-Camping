-- Immersive Camping: training with the two dumbbells of the workout corner, with the movements of the game's people who curl two dumbbells in
-- turn. The game has no workout of its own at dumbbells (only at kettlebells), so they could only be looked at (reported on
-- 30 December 2026). Nothing is counted for your strength: that is the business of the game's own script at the kettlebells.
local DICT = "ambient@scenarios@stand@curls@botharmsalternating@male_a@average@" -- there is only this one, Lucia trains in it as well
local REST = 0x44E21C90
local SETS = { 0x369043FC, 0x483BE753, 0xEB9FAE18 }
local HANDS = { "PH_R_Hand", "PH_L_Hand" }
local NEAR_M, AWAY_M, OVER_S = 1.6, 2.0, 90
local DUCK, JUMP = 0xDB096B85, 0xD9D0E1C0 -- on the button that ends it one also ducks
local MOVE = { 0x4D8FB4C1, 0xFDA83190 } -- the stick: who walks away is done

return function(api: any): any
	local M: any = {}
	local try, exists = api.try, api.exists
	local after = 0 -- so long the button that ended it stays without another meaning
	local n: any = nil -- { ped, held = the dumbbells and where they lay, step, t, all, x, y, set }

	local function play(set: string, clip: number, blend: number, more: any?)
		local o: any = { blend_in = blend, blend_out = 0.4, hold_last_frame = true }
		for k, v in more or {} do o[k] = v end
		return api.clips.play(n.ped, DICT .. set, clip, o)
	end
	local function lay_down()
		for _, b in n.held do
			if not exists(b.h) then continue end
			try("ENTITY::DETACH_ENTITY", "h,b,b->", b.h, false, false)
			try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", b.h, b.x, b.y, b.z, false, false, false, 0.0)
			try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", b.h, b.rx, b.ry, b.rz, 2, true)
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", b.h, true)
		end
		n.held = {}
	end
	function M.on(): boolean return n ~= nil end
	function M.stop()
		if not n then return end
		lay_down()
		if exists(n.ped) then api.clips.stop(n.ped) end
		n, after = nil, 0.5
		api.set_busy(false)
	end
	-- item: the dumbbell you stand at; list: the things of the camp
	function M.start(item: any, list: { any }): boolean
		if n or not api.on_feet() then return false end
		local two = { item }
		for _, o in list do
			if o ~= item and o.f == item.f and o.obj and exists(o.obj) and api.dist(o.x, o.y, 0, item.x, item.y, 0) < NEAR_M then table.insert(two, o) break end
		end
		local ped = api.me()
		local x, y = api.pos(ped)
		n = { ped = ped, held = {}, take = two, step = "take", t = 0, all = 0, x = x, y = y, set = 1, let_go = false }
		api.set_busy(true)
		try("TASK::CLEAR_PED_TASKS", "h,b->", ped, true)
		if play("base", REST, 0.3, { loop = true }) == "unavailable" then M.stop() return false end
		for _, s in { "idles@idle_med" } do try("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(DICT .. s)) end
		return true
	end
	local function take()
		for i, o in n.take do
			local bone = try("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", n.ped, vise.joaat(HANDS[i]))
			if type(bone) ~= "number" or bone < 0 or not o.obj or not exists(o.obj) then continue end
			local x, y, z = api.pos(o.obj)
			local ok, rx, ry, rz = pcall(api.N, "ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", o.obj, 2)
			if not ok then rx, ry, rz = 0, 0, o.h end
			table.insert(n.held, { h = o.obj, x = x, y = y, z = z, rx = rx, ry = ry, rz = rz })
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", o.obj, false)
			try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", o.obj, n.ped, bone, 0, 0, 0, 0, 0, 0, false, false, false, false, 2)
		end
	end
	local function step(name: string) n.step, n.t = name, 0 end
	local function phase(clip: number): number? -- how far the clip has come, 0 to 1
		local v = try("ENTITY::GET_ENTITY_ANIM_CURRENT_TIME", "h,u32,u32->f32", n.ped, vise.joaat(DICT .. "idles@idle_med"), clip)
		return if type(v) == "number" then v else nil
	end
	function M.tick(dt: number) -- in every tick
		if n or after > 0 then for _, a in { DUCK, JUMP } do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, a, true) end end
		if not n then after = math.max(0, after - dt) return end
		local x, y = api.pos(n.ped)
		if not exists(n.ped) or n.ped ~= api.me() or api.current_vehicle() or api.dist(x, y, 0, n.x, n.y, 0) > AWAY_M or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true
			or try("PED::IS_PED_RAGDOLL", "h->b", n.ped) == true or api.wanted() or n.all > OVER_S then M.stop() return end
		n.t += dt
		n.all += dt
		local out = api.wants_out() or api.cancels()
		for _, a in MOVE do
			local v = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, a)
			if type(v) == "number" and math.abs(v) > 0.6 then out = true end
		end
		local leaves = out and n.let_go
		if not out then n.let_go = true end
		if n.step == "take" then
			if n.t < 0.35 then return end
			take()
			step("rest")
		elseif n.step == "rest" then
			if leaves then step("done") return end
			if n.t < 0.6 then return end
			play("idles@idle_med", SETS[n.set], 0.35)
			step("curls")
		elseif n.step == "curls" then
			if leaves then step("done") return end
			if n.t < 2 or n.t < 25 and (phase(SETS[n.set]) or 0) < 0.96 then return end
			n.set = n.set % #SETS + 1 -- and on, until you have had enough
			play("base", REST, 0.3, { loop = true })
			step("rest")
		elseif n.step == "done" then M.stop() end
	end
	return M
end
