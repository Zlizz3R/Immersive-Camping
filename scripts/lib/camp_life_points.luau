-- Immersive Camping: the points at things, as the game makes them itself: a small ring that says from afar "here is something", and the
-- words once you look at it. All of them are there at once, and which one is meant the game decides by where you look. Bed,
-- closet and shower have the kinds they have in a safehouse, so words and symbol are the game's too. The rest is of the
-- shower's kind with our words: given others, it is a plain one without a symbol.
-- Looked at in the game: PLAYER::_REGISTER_ENTITY_INTERACTION(place, kind), then _GRANT_INTERACTION(id).
local SHOWER = { 0x3A95B176, 0x7E81A37F }
local KINDS = { ["Ausruhen"] = { 0x37A501EF, 0x9578D364 }, ["Kleidung"] = { 0xEC5E5F62, 0x618F99D5 }, ["Duschen"] = SHOWER }
local MOVED_M, GIVE_UP = 0.05, 3

return function(api: any): any
	local M: any = {}
	local try, log = api.try, api.log
	local points: { [string]: any } = {} -- { id, text, x, y, z, fn, down }
	local failed = 0

	local function put(text: string, x: number, y: number, z: number): number?
		local kind = KINDS[text] or SHOWER
		local place, what = buffer.create(256), buffer.create(256)
		buffer.writef32(place, 16, x) buffer.writef32(place, 20, y) buffer.writef32(place, 24, z)
		buffer.writeu32(place, 36, 1) buffer.writeu32(place, 48, kind[2]) buffer.writeu32(place, 52, kind[1])
		buffer.writeu32(what, 0, kind[2]) buffer.writeu32(what, 4, kind[1])
		local id = try("PLAYER::_REGISTER_ENTITY_INTERACTION", "buf,buf->i32", place, what)
		if type(id) ~= "number" or id <= 0 then return nil end
		if not KINDS[text] then
			local ok, why = api.words(id, text)
			if not ok then log("a point without words: " .. tostring(why)) end
		end
		try("PLAYER::_GRANT_INTERACTION", "i32->", id)
		return id
	end
	local function off(k: string)
		local p = points[k]
		points[k] = nil
		if p then try("PLAYER::_UNREGISTER_STANDALONE_INTERACTION", "i32->", p.id) end
	end
	local function there(id: number): boolean return try("PLAYER::IS_PLAYER_CONTROL_ON", "i32->b", id) == true end -- really: is this point known

	function M.can(): boolean return failed < GIVE_UP and api.points ~= false end
	function M.clear() for k in table.clone(points) do off(k) end end
	-- What there is right now, by name: { text, fn, spot = { x, y, z } }.
	function M.set(wants: { [string]: any })
		for k, p in table.clone(points) do
			local n = wants[k]
			local s = n and n.spot
			if not n or n.text ~= p.text or api.dist(p.x, p.y, p.z, s[1], s[2], s[3]) > MOVED_M or not there(p.id) then off(k) else p.fn = n.fn end
		end
		for k, n in wants do
			if points[k] or not M.can() then continue end
			local s = n.spot
			local id = put(n.text, s[1], s[2], s[3])
			if id then points[k] = { id = id, text = n.text, x = s[1], y = s[2], z = s[3], fn = n.fn, k = k, down = true }
			else
				failed += 1
				if failed >= GIVE_UP then log("the game takes no points at things, so there is one prompt at a time") M.clear() return end
			end
		end
	end
	function M.ids(): { [string]: number } local r = {} for k, p in points do r[k] = p.id end return r end
	-- The one that was just used. A button that was down when the point came is no press until it was let go.
	function M.pressed(): any
		local which = nil
		for _, p in points do
			local now = try("PLAYER::_GET_HAS_INTERACTION_BEEN_COMPLETED", "i32->u32", p.id) == 1
			if now and not p.down then which = p end
			p.down = now
		end
		return which
	end
	return M
end
