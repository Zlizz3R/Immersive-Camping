-- Paint and parts of a vehicle: what is fitted in each of its slots. A workshop changes nothing else, so whoever keeps this list keeps
-- the camper as it left the shop. Packed it is base64 of the parts' numbers, four bytes each, sorted: the same look is always the same text.
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local VALUE: { [number]: number } = {}
for i = 1, 64 do VALUE[string.byte(B64, i)] = i - 1 end
-- a mark of the game on a vehicle: the region where it was stolen; no region has the name NOWHERE
local NOTE, NOWHERE = 0x0368AC64, 0x1234
-- the number the game knows a vehicle by. Alone it says nothing: every vehicle you drive gets one, and a stored setup beside it.
local NUMBER = 0x45EEBD7D

return function(api: any): any
	local L = {}
	local try = api.try

	function L.pack(parts: { number }): string
		local bytes, out = buffer.create(#parts * 4 + 2), {}
		for i, p in parts do buffer.writeu32(bytes, (i - 1) * 4, p) end
		local n = #parts * 4
		for i = 0, n - 1, 3 do
			local v = buffer.readu8(bytes, i) * 65536 + buffer.readu8(bytes, i + 1) * 256 + buffer.readu8(bytes, i + 2)
			for k = 3, 0, -1 do
				local at = v // 64 ^ k % 64 + 1
				table.insert(out, if 3 - k > n - i then "=" else string.sub(B64, at, at))
			end
		end
		return table.concat(out)
	end
	function L.unpack(text: any): { number }?
		if type(text) ~= "string" or #text % 4 ~= 0 then return nil end
		local bytes: { number } = {}
		for i = 1, #text, 4 do
			local v, n = 0, 0
			for k = 0, 3 do
				local c = string.byte(text, i + k)
				if c ~= 61 then n += 1 if not VALUE[c] then return nil end end
				v = v * 64 + (VALUE[c] or 0)
			end
			for k = 1, n - 1 do table.insert(bytes, v // 256 ^ (3 - k) % 256) end
		end
		if #bytes % 4 ~= 0 then return nil end
		local parts = {}
		for i = 1, #bytes, 4 do table.insert(parts, bytes[i] + bytes[i + 1] * 256 + bytes[i + 2] * 65536 + bytes[i + 3] * 16777216) end
		return parts
	end

	-- The vehicle's own list of slots, some 330 on a camper. The game hands over a list of its scripts: how many at 8, the entries from 40.
	local slots = api.slots or function(h: string): { number }
		local out, list = buffer.create(64), {}
		if not pcall(vise.native.call, "VEHICLE::_GET_MOD_SLOTS_FOR_VEHICLE", "h,buf->", h, out) then return list end
		local at = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 4294967296
		if at == 0 then return list end
		local ok, head = pcall(vise.memory.read, at, 40)
		if not ok or not head then return list end
		local n = buffer.readu32(head, 8)
		if n == 0 or n > 1000 then return list end
		local ok2, data = pcall(vise.memory.read, at + 40, n * 4)
		if ok2 and data then for i = 0, n - 1 do table.insert(list, buffer.readu32(data, i * 4)) end end
		return list
	end
	function L.read(h: string): { number }
		local seen: { [number]: boolean }, parts = {}, {}
		for _, s in slots(h) do
			local p = try("VEHICLE::_GET_CURRENT_MOD_ITEM_IN_SLOT_ON_VEHICLE", "h,u32->u32", h, s)
			if type(p) == "number" and p ~= 0 and p ~= s and not seen[p] then seen[p] = true table.insert(parts, p) end -- an empty slot answers with its own name
		end
		table.sort(parts)
		return parts
	end
	-- Takes off what does not belong there and puts on what is missing. How many are right then, and how many are wrong; nothing is
	-- touched when the vehicle does not tell what it has.
	function L.put(h: string, parts: { number }): (number, number)
		local want: { [number]: boolean }, on: { [number]: boolean } = {}, {}
		for _, p in parts do want[p] = true end
		local has = L.read(h)
		if #has == 0 or #parts == 0 then return 0, 0 end
		for _, p in has do
			if want[p] then on[p] = true else try("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", h, p) end
		end
		for _, p in parts do if not on[p] then try("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32->", h, p) end end
		local right, wrong = 0, 0
		for _, p in L.read(h) do if want[p] then right += 1 else wrong += 1 end end
		return right, wrong + #parts - right
	end

	-- When you sit down in a vehicle that is not registered, the game notes the region on it, unless there is a note already. Pay 'n' Spray
	-- sends away what was stolen in its own region, and looks in the same moment. A camper you bought, or one that has been yours for a
	-- while, was not stolen around here, so it gets a note of nowhere before you sit down.
	function L.mine(h: string): boolean
		return try("DECORATOR::DECOR_SET_STRING", "h,u32,u32->b", h, NOTE, NOWHERE) == true
	end
	-- A vehicle registered at Pay 'n' Spray stands for an entry in the inventory of Jason or Lucia, and nothing else does.
	function L.registered(h: string): boolean
		local inventory, entry = buffer.create(16), buffer.create(16)
		try("ENTITY::_GET_INFO_FOR_ITEM_ON_ENTITY", "h,buf,buf->", h, inventory, entry)
		local of = buffer.readu32(inventory, 0)
		return of ~= 0 and of ~= 0xFFFFFFFF
	end
	-- Its number, the same after a load and after Scooter Bros has brought it; nil: it isn't registered.
	function L.papers(h: string): number?
		if not L.registered(h) then return nil end
		local n = try("DECORATOR::DECOR_GET_INT", "h,u32->i32", h, NUMBER)
		return if type(n) == "number" and n ~= 0 and n ~= -1 then n % 0x100000000 else nil
	end
	return L
end
