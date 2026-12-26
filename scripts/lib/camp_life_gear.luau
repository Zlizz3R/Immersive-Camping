-- Immersive Camping: the game's own "Ausrüstung" at a gun locker, as at the one in Ammu-Nation. The shop only tells the game a point in
-- the world and what kind it is; the words, holding the button and the wheel with your guns are the game's business. So your
-- guns are where the game keeps them, and nothing of them is in our save.
local KIND, WHAT = 0xC9384E7F, 0xE7298C29 -- as the shop's locker has them (listened to on 23 December)
local LOOKS = { 0x7DB295D0, 0x7943B5FC } -- the shop sets these two on it as well
local NEAR_M, UP_M = 15, 0.95 -- the shop's point is 0.95 m above the floor

return function(api: any): any
	local M: any = {}
	local try, exists, log, dist = api.try, api.exists, api.log, api.dist
	local points: { [any]: { id: number, x: number, y: number, z: number } } = {} -- by the thing in the camp

	local function put(x: number, y: number, z: number): number?
		local place, what = buffer.create(256), buffer.create(256)
		buffer.writef32(place, 16, x) buffer.writef32(place, 20, y) buffer.writef32(place, 24, z)
		buffer.writeu32(place, 36, 1) buffer.writeu32(place, 52, KIND)
		buffer.writeu32(what, 4, KIND) buffer.writeu32(what, 96, WHAT)
		local id = try("PLAYER::_REGISTER_ENTITY_INTERACTION", "buf,buf->i32", place, what)
		if type(id) ~= "number" or id <= 0 then return nil end
		for _, f in LOOKS do try("PLAYER::_ADD_INTERACTION_OPTION_FLAG", "i32,u32->", id, f) end
		return id
	end
	local function off(item: any)
		local p = points[item]
		points[item] = nil
		if p then try("PLAYER::_UNREGISTER_STANDALONE_INTERACTION", "i32->", p.id) end
	end
	function M.clear()
		for item in table.clone(points) do off(item) end
	end
	function M.has(item: any): boolean return points[item] ~= nil end

	function M.tick() -- twice a second
		local c = api.camp()
		if not c or not api.gear_free() then M.clear() return end
		for item in table.clone(points) do
			if not table.find(c.list, item) then off(item) end
		end
		local px, py, pz = api.pos(api.me())
		for _, item in c.list do
			if api.furn[item.f].role ~= "guns" or item.no_gear then continue end
			if not exists(item.obj) then off(item) continue end
			local x, y, z = api.front_of(item)
			local _, _, floor = api.pos(item.obj)
			z = math.min(z, floor + UP_M)
			local p = points[item]
			local near = dist(px, py, pz, x, y, z) < NEAR_M
			if p and (not near or dist(p.x, p.y, p.z, x, y, z) > 0.03) then off(item) p = nil end
			if near and not p then
				local id = put(x, y, z)
				if id then
					points[item] = { id = id, x = x, y = y, z = z }
					log("the game's own gear menu is at the locker")
				else
					item.no_gear = true
					log("the game takes no point for the locker, so it has our own menu")
				end
			end
		end
	end
	return M
end
