-- Immersive Camping: the kettlebell comes along in the workout. The game's own scene swings a bell of the map; ours it leaves on the
-- ground, and the hands are empty. The scene still moves the place in the right hand where the bell belongs, so ours is hung there
-- as long as the game says the exercise lasts, and stands where it stood afterwards.

local YOU, BELL = 0x05EC927B, 0x7951C6DC -- the game's marks on who trains and on the bell
local HAND = "PH_R_Hand"
local NEAR_M, GRIP_M, EXACT_M, AWAY_M = 1.6, 0.05, 0.006, 2.5

return function(api: any): any
	local M: any = {}
	local try, exists = api.try, api.exists
	local held: any = nil -- { h, ped, x, y, z, rx, ry, rz }
	local t = 0
	local near: string? = nil
	local closest, lowest = nil :: number?, 0 -- how near the hand has come to the handle so far

	local function marked(h: string, mark: number): boolean return try("ENTITY::_HAS_ENTITY_TAG", "h,u32->b", h, mark) == true end
	local function turned(p: number, r: number, h: number): { number } -- the rows of the matrix, for the game's order 2
		local cp, sp, cr, sr, ch, sh = math.cos(p), math.sin(p), math.cos(r), math.sin(r), math.cos(h), math.sin(h)
		return { ch * cr - sh * sp * sr, -sh * cp, ch * sr + sh * sp * cr, sh * cr + ch * sp * sr, ch * cp, sh * sr - ch * sp * cr, -cp * sr, sp, cp * cr }
	end
	-- Where one thing is, seen from another: x, y, z and the three turns.
	function M.seen_from(a: { number }, b: { number }): (number, number, number, number, number, number)
		local A, B = turned(a[4], a[5], a[6]), turned(b[4], b[5], b[6])
		local d = { b[1] - a[1], b[2] - a[2], b[3] - a[3] }
		local o, C = {}, {}
		for i = 1, 3 do
			o[i] = A[i] * d[1] + A[i + 3] * d[2] + A[i + 6] * d[3]
			for j = 1, 3 do C[(i - 1) * 3 + j] = A[i] * B[j] + A[i + 3] * B[j + 3] + A[i + 6] * B[j + 6] end
		end
		return o[1], o[2], o[3], math.asin(math.clamp(C[8], -1, 1)), math.atan2(-C[7], C[9]), math.atan2(-C[2], C[5])
	end
	local function put_back()
		local b = held
		held = nil
		if not b or not exists(b.h) then return end
		try("ENTITY::DETACH_ENTITY", "h,b,b->", b.h, false, false)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", b.h, b.x, b.y, b.z, false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", b.h, b.rx, b.ry, b.rz, 2, true)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", b.h, true)
	end
	M.put_back = put_back
	function M.held(): string? return if held then held.h else nil end
	local function take(ped: string, h: string)
		local bone = try("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", ped, vise.joaat(HAND))
		if type(bone) ~= "number" or bone < 0 then return end
		local ok, hx, hy, hz = pcall(api.N, "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", ped, bone)
		local x, y, z = api.pos(h)
		-- the place in the hand is at the handle as soon as the hands are on their way to it
		if not ok then return end
		local d = api.dist(hx, hy, 0, x, y, 0)
		if d > GRIP_M or hz - z < 0.1 or hz - z > 0.4 then closest = nil return end
		-- not at the first touch: the hand is still on its way then, and the bell would hang beside it by as much as was missing
		local c = closest
		if d > EXACT_M and (not c or d < c - 0.0005) and not (c and hz > lowest + 0.012) then closest, lowest = d, math.min(hz, if c then lowest else hz) return end
		closest = nil
		local fine, a, b, c = pcall(api.N, "ENTITY::_GET_WORLD_ROTATION_OF_ENTITY_BONE", "h,i32->v3", ped, bone)
		local good, rx, ry, rz = pcall(api.N, "ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", h, 2)
		if not fine or not good then return end
		held = { h = h, ped = ped, x = x, y = y, z = z, rx = rx, ry = ry, rz = rz }
		local ox, oy, oz, p, r, w = M.seen_from({ hx, hy, hz, a, b, c }, { x, y, z, rx, ry, rz })
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, false)
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", h, ped, bone, ox, oy, oz, p, r, w, false, false, false, false, 2)
	end
	function M.tick(dt: number)
		if held then
			if not exists(held.h) then held = nil
			elseif held.ped ~= api.me() or not marked(held.ped, YOU) then put_back()
			else -- something took you away in the middle of it: the game may not have noticed
				local x, y = api.pos(held.ped)
				if api.dist(x, y, 0, held.x, held.y, 0) > AWAY_M then put_back() end
			end
			return
		end
		t += dt
		if t >= 0.25 then
			t, near = 0, nil
			local x, y, z = api.pos(api.me())
			for _, h in api.bells() do
				if exists(h) then
					local a, b, c = api.pos(h)
					if api.dist(x, y, 0, a, b, 0) < NEAR_M and marked(h, BELL) then near = h break end
				end
			end
		end
		if near and exists(near) and marked(api.me(), YOU) then take(api.me(), near) end
	end
	return M
end
