-- Immersive Camping: two real fishing rods in the rod stand. They are the game's own: it offers to take one out by itself, as on the
-- piers. A rod has many parts, and there is no safe way to make one straight away (asking the game for a weapon object crashed
-- it on 23 December). So a helper nobody sees gets a rod, takes it in the hand and lays it down; that makes a whole one.
-- Putting one back is ours: you lay yours down, and it is hung into the stand. The game folds a rod in your hand by itself when
-- something stands too close around you, which in a camp is nearly always so, and nothing a script may do unfolds it. So for a
-- folded one the helper makes a fresh one beforehand; it waits under the ground and takes the place of yours.
local ROD, STAND = 0xCCCA787D, 54 -- the fishing rod; its stand in the furniture list
local EMPTY = 0x5595784F -- what the game calls the empty hand
-- Where the two hang, from the stand: right, ahead, up, turned, tilted. Measured at a stand of the game's on a pier in Key Lento.
local HANG = { { 0.150, -0.350, 0.330, 1.6105, 0.4446 }, { -0.253, -0.507, 0.299, 1.3962, 0.6646 } }
local HELPER = "s_f_x_aa_parkranger_00"
local NEAR_M, DEEP_M = 12, 6 -- a fresh one is made when you come this close with a folded one, and waits this far below
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = {}
	local try, exists, log = api.try, api.exists, api.log
	local job: any = nil -- the rod being made: { item, slot, step, t, ped, spare }
	local hanging: { any } = {} -- laid down, on its way into the stand: { h, item, slot, t }
	local spare: any = nil -- the fresh one under the ground: { h, item, t, ready }
	local wish: any = nil -- you want to put yours back, the fresh one is not there yet: { item, slot, t }
	local gone: { any } = {} -- folded ones, hidden, deleted a moment later: { h, t }
	local pause, look = 0, 0
	local votes = 0 -- what a fresh rod, never a folded one, answers when asked whether it is folded
	local with_rod, gun, gun_t, before = false, nil :: number?, 99, nil :: number? -- the gun in your hand last, and the one before the rod
	local want, want_t = nil :: number?, 0 -- what your hand shall hold now that the rod is gone

	local function in_hand(ped: string): number
		local b = buffer.create(16)
		try("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", ped, b, 0, true)
		return buffer.readu32(b, 0)
	end
	local function thing_in_hand(ped: string): string?
		local h = try("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", ped, 0)
		return if exists(h) then h else nil
	end
	local function holds(ped: string): boolean return in_hand(ped) == ROD end
	local function says_folded(h: string): boolean return try("OBJECT::_GET_FISHING_ROD_STATE_FLAG", "h->b", h) == true end
	local function folded(h: string?): boolean return h ~= nil and says_folded(h) ~= (votes > 0) end
	-- next: the game then draws the next gun by itself. The helper may, you may not.
	local function lay_down(ped: string, next: boolean): string?
		local h = try("WEAPON::MAKE_PED_DROP_WEAPON", "h,b,i32,b,b->h", ped, true, 0, next, false)
		return if exists(h) then h else nil
	end
	local function take_up(what: number, now: boolean)
		try("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", api.me(), what, now, 0, false, false, 0)
	end
	local function hang(h: string, item: any, slot: number, first: any?)
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
		item.rods[slot] = h
		table.insert(hanging, { h = h, item = item, slot = slot, t = 0, first = first })
	end
	local function attach(h: string, item: any, slot: number)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, false)
		local p = HANG[slot]
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, item.obj, 0, p[1], p[2], p[3], 0, p[5], p[4], false, false, false, false, 2)
		pause = 0.5 -- asked in the same moment, the game may not know yet that it hangs there
	end
	-- From your hand into the stand it does not jump: it glides there, as if you put it in. first: how it lies at the beginning.
	local GLIDE_S = 0.55
	local function lies(h: string): any
		local ok, rx, ry, rz = pcall(api.N, "ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", h, 2)
		if not ok or type(rx) ~= "number" then return nil end
		local x, y, z = api.pos(h)
		return { x, y, z, rx, ry, rz }
	end
	local function glide(e: any): boolean -- true: it is there
		local k = math.clamp(e.t / GLIDE_S, 0, 1)
		k = k * k * (3 - 2 * k)
		local p, a = HANG[e.slot], e.first
		local x, y, z = api.at_offset(e.item.obj, p[1], p[2], p[3])
		local to = { x, y, z, 0, p[5], api.heading(e.item.obj) + p[4] }
		local at = {}
		for i = 1, 6 do
			local d = to[i] - a[i]
			if i > 3 then d = (d + math.pi) % (2 * math.pi) - math.pi end
			at[i] = a[i] + d * k
		end
		at[3] += math.sin(k * math.pi) * 0.12 -- lifted a little on the way, over the rim of the stand
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", e.h, true)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", e.h, at[1], at[2], at[3], false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", e.h, at[4], at[5], at[6], 2, true)
		return k >= 1
	end
	-- One a hidden helper held is hidden itself, and once it hangs that can't be changed any more. So it stays loose, held where it
	-- is, until it is really seen.
	local function seen(h: string, t: number): boolean
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
		if t < 0.15 then return false end
		try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, true)
		try("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, 254, false)
		return t >= 0.3 and (t >= 2 or try("ENTITY::IS_ENTITY_VISIBLE", "h->b", h) == true)
	end
	local function delete(h: string?)
		if h and exists(h) then try("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h)) end
	end
	local function in_stand(h: any, item: any): boolean return exists(h) and exists(item.obj) and try("ENTITY::GET_ENTITY_ATTACHED_TO", "h->h", h) == item.obj end
	local function on_its_way(h: string): boolean
		for _, e in hanging do if e.h == h then return true end end
		return false
	end
	local function free_slot(item: any): number?
		for slot = 1, #HANG do if item.rods and not item.rods[slot] then return slot end end
		return nil
	end
	local function near(item: any, m: number): boolean
		local x, y, z = api.pos(api.me())
		return exists(item.obj) and api.dist(x, y, z, api.pos(item.obj)) < m
	end
	local function send_off()
		if job and exists(job.ped) then try("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(job.ped)) end
		job = nil
	end

	-- The stand leaves: its rods too, but never the one in your hand.
	function M.clear(item: any)
		if job and job.item == item then send_off() end
		for slot, h in item.rods or {} do
			if h and (in_stand(h, item) or on_its_way(h)) then delete(h) end
		end
		for i = #hanging, 1, -1 do if hanging[i].item == item then table.remove(hanging, i) end end
		if spare and spare.item == item then delete(spare.h) spare = nil end
		if wish and wish.item == item then wish = nil end
		item.rods = nil
	end

	local function failed(j: any)
		if j.spare then j.item.no_spare = true log("no fresh rod came for the stand, step " .. j.step)
		else j.item.no_rods = true log("no rod came into the stand, step " .. j.step) end
	end
	local function tick_job(dt: number)
		local j = job
		j.t += dt
		if j.t > 6 or not exists(j.item.obj) then
			if exists(j.item.obj) then failed(j) end
			send_off()
			return
		end
		if j.step == 1 then
			local x, y, z = api.pos(j.item.obj)
			if j.spare then -- you stand there and look: this helper comes behind your back
				j.wait = (j.wait or 0) - dt
				if j.wait > 0 then return end
				j.wait = 0.2
				if not folded(thing_in_hand(api.me())) and not wish or not near(j.item, NEAR_M) then job = nil return end -- not needed any more
				local px, py, pz = api.pos(api.me())
				x, y, z = api.hidden_spot(px, py, pz, 6, 14)
				if not x then return end
			end
			j.x, j.y, j.z = x, y, z + 1.0
			if try("VISE::_CREATE_PED", "u64,v3,f32->i32", vise.mm3_64(HELPER), j.x, j.y, j.z, 0) == 1 then j.step, j.t = 2, 0 end
		elseif j.step == 2 then
			local b = buffer.create(16)
			if try("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", j.x, j.y, j.z, 1.6, true, true, b, false, false, false, false) ~= true then return end
			local h = buffer.readstring(b, 0, 16)
			if h == api.me() or not exists(h) or api.plain(api.model_of(h)) ~= api.plain(vise.mm3_64(HELPER)) then return end
			j.ped = h
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
			try("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
			try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
			j.step, j.t = 3, 0
		elseif j.step == 3 then
			if try("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32->i32", j.ped, ROD, 1) == 1 then j.step, j.t = 4, 0 end
		elseif j.step == 4 then
			if j.t < 0.4 then return end
			if not holds(j.ped) then try("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", j.ped, ROD, true, 0, false, false, 0) end
			if thing_in_hand(j.ped) then j.step, j.t = 5, 0 end
		elseif j.step == 5 then
			if j.t < 0.4 then return end
			local h = lay_down(j.ped, true)
			if not h then j.step = 4 return end
			if j.spare then
				try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
				if folded(h) then -- never seen so far
					delete(h)
					j.bad = (j.bad or 0) + 1
					if j.bad < 3 then j.step, j.t = 3, 0 else failed(j) send_off() end
					return
				end
				local x, y, z = api.pos(j.item.obj)
				try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
				try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, x, y, z - DEEP_M, false, false, false, 0.0)
				spare = { h = h, item = j.item, t = 0, ready = false }
				send_off()
				return
			end
			votes += if says_folded(h) then 1 else -1
			hang(h, j.item, j.slot)
			j.slot += 1
			if HANG[j.slot] then j.step, j.t = 3, 0 return end
			log(if votes > 0 then "two rods in the stand; a fresh one calls itself folded, so it is taken the other way round" else "two rods in the stand")
			send_off()
		end
	end

	-- Yours goes into the stand: the very same one, or, if it is folded, the fresh one in its place.
	local function put_back(item: any, slot: number)
		local me = api.me()
		if not item.rods or item.rods[slot] or not holds(me) then return end
		local small = folded(thing_in_hand(me))
		local fresh = if small and spare and spare.item == item and spare.ready and exists(spare.h) then spare.h else nil
		if small and not fresh and not item.no_spare and not api.on_mission() then wish = { item = item, slot = slot, t = 0 } return end
		local h = lay_down(me, false)
		if not h then return end
		take_up(EMPTY, true)
		if before then take_up(before, false) end
		want, want_t = before or EMPTY, 0
		if fresh then
			spare = nil
			local first = lies(h)
			if first then hang(fresh, item, slot, first) else item.rods[slot] = fresh attach(fresh, item, slot) end
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
			try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
			table.insert(gone, { h = h, t = 0 })
			log("a rod is back in the stand: yours was folded, a fresh one is in its place")
		else
			hang(h, item, slot, lies(h))
			log(if small then "a rod is back in the stand, folded: no fresh one came" else "a rod is back in the stand")
		end
	end

	-- Five times a second: which gun was in your hand before the rod? While you take a rod the game puts the gun away first, so one
	-- you held a moment ago counts as well.
	local function watch_hand(dt: number)
		gun_t += dt
		want_t += dt
		look -= dt
		if look > 0 then return end
		look = 0.2
		local k = in_hand(api.me())
		if k == ROD then
			if not with_rod then before = if gun_t < 1.5 then gun else nil end
			with_rod = true
			return
		end
		with_rod = false
		if want == EMPTY and want_t < 0.6 and k ~= EMPTY and k ~= 0 then -- drawn by itself after all
			take_up(EMPTY, true)
			log("the game drew a gun after the rod, put away again")
			return
		end
		if k ~= EMPTY and k ~= 0 and thing_in_hand(api.me()) then gun, gun_t = k, 0 end
	end
	local function tick_spare(dt: number)
		for i = #gone, 1, -1 do
			gone[i].t += dt
			if gone[i].t > 0.5 then delete(gone[i].h) table.remove(gone, i) end
		end
		if spare then
			spare.t += dt
			if not exists(spare.h) or not exists(spare.item.obj) then spare = nil
			elseif not spare.ready then spare.ready = seen(spare.h, spare.t) end
		end
		if wish then
			wish.t += dt
			local w = wish
			if w.t > 15 or not holds(api.me()) or not near(w.item, 4) then wish = nil
			elseif w.item.no_spare or spare and spare.ready or not folded(thing_in_hand(api.me())) then
				wish = nil
				put_back(w.item, w.slot)
			end
		end
	end

	function M.tick(dt: number) -- every tick
		watch_hand(dt)
		for i = #hanging, 1, -1 do
			local e = hanging[i]
			e.t += dt
			if not exists(e.h) or not exists(e.item.obj) then table.remove(hanging, i) continue end
			if e.first then if not glide(e) then continue end
			elseif not seen(e.h, e.t) then continue end
			attach(e.h, e.item, e.slot)
			table.remove(hanging, i)
		end
		tick_spare(dt)
		if job then tick_job(dt) return end
		pause -= dt
		if pause > 0 then return end
		pause = 0.5
		local c = api.camp()
		if not c then return end
		for _, item in c.list do
			if item.f ~= STAND or not exists(item.obj) then continue end
			if not item.rods then
				if not item.no_rods and not api.on_mission() then
					item.rods = {}
					job = { item = item, slot = 1, step = 1, t = 0 }
					return
				end
				continue
			end
			for slot, h in item.rods do -- one you took is yours now
				if h and not on_its_way(h) and not in_stand(h, item) then item.rods[slot] = nil end
			end
			local wanted = holds(api.me()) and near(item, NEAR_M)
			if spare then
				if spare.item == item and not wanted and not near(item, NEAR_M * 2) then delete(spare.h) spare = nil end
			elseif wanted and not item.no_spare and not api.on_mission() and free_slot(item) and folded(thing_in_hand(api.me())) then
				job = { item = item, slot = 0, step = 1, t = 0, spare = true }
				return
			end
		end
	end
	-- What is offered at a stand: nothing while the game does it, else to put yours back or, if none could be made, to get one.
	function M.offer(item: any): (string?, (() -> ())?)
		if job and job.item == item and not job.spare or wish then return nil end
		if item.rods and holds(api.me()) then
			local slot = free_slot(item)
			if not slot then return nil end
			return "Platzieren", function() put_back(item, slot) end -- the words of the game itself
		end
		return if item.no_rods then "Angel nehmen" else nil
	end
	return M
end
