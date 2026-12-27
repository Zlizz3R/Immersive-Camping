-- Immersive Camping: the game's own drinks out of a fridge that is built into a camper, and out of the coolers and fridges of the camp. The
-- first is only a part of the vehicle, and in the others the game does not always put something, so it offers nothing there. The list is the game's (list_menu_helpers) and the names in it
-- are the items' own. The drink you pick is hung in the fridge as a real thing, and the game's own task takes it out: the hand,
-- drinking, putting down and what it does to you are the game's business. Listened to on Jason's veranda on 25 December.

local DRINKS = { -- the game's number for the drink, and how it looks while nobody has it; as in the cooler on the veranda
	{ item = 0xB71C4296, model = vise.mm3_64("prop_am_water_raine_bottle_01a") },
	{ item = 0x547DC52A, model = vise.mm3_64("prop_am_soda_ecola_can_01a") },
	{ item = 0x82C50F74, model = vise.mm3_64("prop_am_beer_pindayho_bottle_02a") },
}
-- What TASK::_TASK_ENTITY_INTERACTION reads. Two numbers in it say what is meant, and with a 0 there the game says yes and does
-- nothing: which kind of doing it is (0 to 3; 2 takes a thing) and what the target is (0 nothing, 1 a place, 2 a thing).
local DOING_AT, TARGET_AT, TARGET_KIND_AT, SIZE = 4, 16, 52, 96
local TAKE, A_THING = 2, 2
local BEHIND_M = 0.30 -- the drink hangs so far behind the words, inside the fridge, until the hand has it
local NEAR_M, FIND_M = 2.2, 1.0
local COMES_S, HANGS_S, TAKEN_S, REST_S = 3.0, 0.15, 5.0, 1.5 -- it appears; it hangs; it is in the hand (1.0 s on the veranda); what is left goes
local GONE_S, AGAIN_S = 1.5, 0.3 -- the list is shut by somebody else; after stocking up it opens again
local ACCEPT, CANCEL = vise.joaat("INPUT_GAME_MENU_ACCEPT"), vise.joaat("INPUT_GAME_MENU_CANCEL")
local TRIES = 2 -- so often it may go wrong, then it is the old menu for good
local NONE = string.rep("\0", 16)

-- Of the api, besides the usual: drinks_left() -> number and drink_used(), what is in stock; fill_drinks(), nil while it is
-- full; old_drinks(), the mod's own menu. All four may be missing.
return function(api: any): any
	local M: any = {}
	local try, log, exists, dist = api.try, api.log, api.exists, api.dist
	local has_list, List = pcall(require, "list_menu_helpers")
	local now: any = nil -- { state, t, ped, v, at = { x, y, z }, fill, one, obj, before, held }
	local rest: { any } = {} -- what may still hang there after it was taken: { obj, t }
	local wrong = 0
	-- The row the game itself has marked: 1 for the first, 0 while there is no list, nil without the plugin (besitz.asi from 1.5.0).
	-- VISE's helper counts the presses instead and misses quick ones and the mouse wheel: then you got the water, whatever you chose.
	local marked: number? = nil
	vise.events.on("camp_life:list_say", function(p: any) marked = if type(p) == "table" and type(p.row) == "number" then p.row else nil end)
	local function game_row(): number?
		marked = nil
		pcall(vise.events.emit, "camp_life:list", {})
		return marked
	end

	function M.on(): boolean return now ~= nil end
	local function drop(obj: string)
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", obj, true, true)
		try("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(obj)) -- it takes a pointer to the handle
	end
	local function hands(ped: string): { string }
		local list = {}
		for _, name in { "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND", "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND" } do
			local h = try(name, "h->h", ped)
			if type(h) == "string" and h ~= NONE and exists(h) then table.insert(list, h) end
		end
		return list
	end
	local function item_of(obj: string): number return try("ENTITY::_GET_OBJECT_ITEM_HASH", "h->u32", obj) or 0 end
	-- A thing of this model that is there, but none of those in known.
	local function there(n: any, known: { string }): string?
		local x, y, z = api.at_offset(n.v, n.at[1], n.at[2], n.at[3])
		for _, mission in { true, false } do
			local o = try("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", x, y, z, FIND_M, n.one.model, 0, mission)
			if exists(o) and not table.find(known, o) then return o end
		end
		return nil
	end
	local function preview(item: number?) -- what it would do to you, on the bars at the map, as the game's fridge shows it
		if item then try("HUD::_SET_ITEM_EFFECTS_PREVIEW", "u32->", item) else try("HUD::_STOP_EFFECTS_PREVIEW", "->") end
	end

	local function is_down(button: number): boolean return try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, button) == true end
	-- What was done with the list: "picked", "back" or nothing, and the row that is marked.
	local function choice(n: any): (string?, number?)
		local row = game_row()
		if not row then
			local event, at = List.update()
			return event, at or List.highlighted()
		end
		if row > 0 then n.row, n.t = row, 0 elseif n.t > GONE_S then return "back", n.row end
		local ok, no = is_down(ACCEPT), is_down(CANCEL)
		local picked, back = ok and not n.ok, no and not n.no
		n.ok, n.no = ok, no
		if row == 0 or not (picked or back) then return nil, n.row end
		List.close()
		return if picked then "picked" else "back", row
	end

	-- Over, whatever happened: the list is gone, the drink nobody took too, and you are free.
	local function over(why: string)
		local n = now
		if not n then return end
		now = nil
		if has_list then pcall(List.close) end
		preview(nil)
		if n.obj and exists(n.obj) and not table.find(hands(n.ped), n.obj) then drop(n.obj) end
		api.set_busy(false)
		log("fridge: " .. why)
	end
	local function failed(why: string)
		local n = now
		wrong += 1
		if n.state == "taking" and n.ped == api.me() then try("TASK::CLEAR_PED_TASKS", "h,b,b->", n.ped, true, false) end
		over(why .. ", our own menu then")
		if api.old_drinks then api.old_drinks() end
	end

	-- v: the camper; s: its fridge (Inside.FRIDGES), with the door at dx, dy, dz as the camper sees it. Or a cooler and its own
	-- frame; there s.at is where the drink lies in it. False: not this way, take the old menu.
	function M.start(v: string, s: any): boolean
		if now or not has_list or wrong >= TRIES or api.is_busy() or api.wanted() or not exists(v) then return false end
		local left = if api.drinks_left then api.drinks_left() else 1
		local rows: { any } = {}
		for _, one in DRINKS do table.insert(rows, { text = one.item, enabled = left > 0 }) end
		if api.fill_drinks then table.insert(rows, api.tr("Vorräte auffüllen")) end
		local x, y, z = api.at_offset(v, s.dx, s.dy, s.dz)
		local ok, opened, why = pcall(List.open, rows, { x = x, y = y, z = z })
		if not ok or not opened then
			wrong += 1
			log("fridge: no list: " .. tostring(if ok then why else opened))
			return false
		end
		-- ok, no: a button that is down now is no press until it was let go
		now = { state = "choosing", t = 0, ped = api.me(), v = v, s = s, ok = true, no = true, at = s.at or { s.dx + (if s.dx < 0 then -BEHIND_M else BEHIND_M), s.dy, s.dz }, fill = api.fill_drinks }
		api.set_busy(true)
		return true
	end

	local function pick(n: any, row: number)
		n.one = DRINKS[row]
		if not n.one then
			log("fridge: stocking up")
			if n.fill then api.safe("fridge", n.fill) end
			n.state, n.t = "again", 0 -- and the list comes back, without that row: so you see that it is done, and nothing is taken yet
			return
		end
		preview(nil)
		n.held = hands(n.ped)
		n.before = table.clone(n.held)
		local o = there(n, n.before) -- one that was put down there
		while o and #n.before < 6 do table.insert(n.before, o) o = there(n, n.before) end
		local x, y, z = api.at_offset(n.v, n.at[1], n.at[2], n.at[3])
		if try("VISE::_CREATE_OBJECT", "u64,v3,b->i32", n.one.model, x, y, z, true) ~= 1 then failed("the game does not make the drink") return end
		n.state, n.t = "coming", 0
	end
	local function hang(n: any)
		if item_of(n.obj) ~= n.one.item then failed(string.format("the thing is %08X, not %08X", item_of(n.obj), n.one.item)) return end
		try("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", n.obj, n.v, 0, n.at[1], n.at[2], n.at[3], 0, 0, 0, false, false, false, false, 2)
		n.state, n.t = "hanging", 0
	end
	local function take(n: any)
		local what = buffer.create(SIZE)
		buffer.writeu32(what, DOING_AT, TAKE)
		buffer.writestring(what, TARGET_AT, n.obj)
		buffer.writeu32(what, TARGET_KIND_AT, A_THING)
		if try("TASK::_TASK_ENTITY_INTERACTION", "h,buf->b", n.ped, what) ~= true then failed("the game does not take it") return end
		n.state, n.t = "taking", 0
	end
	local function in_hand(n: any): boolean
		for _, h in hands(n.ped) do
			if not table.find(n.held, h) and (h == n.obj or item_of(h) == n.one.item) then return true end
		end
		return false
	end

	function M.tick(dt: number) -- in every tick, also when nothing is open
		for i = #rest, 1, -1 do
			local r = rest[i]
			r.t += dt
			if r.t > REST_S then
				table.remove(rest, i)
				if exists(r.obj) and not table.find(hands(api.me()), r.obj) then drop(r.obj) end
			end
		end
		local n = now
		if not n then return end
		n.t += dt
		if n.ped ~= api.me() or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true then over("you are not there any more") return end
		if not exists(n.v) then over("it is gone") return end
		local px, py, pz = api.pos(n.ped)
		local x, y, z = api.at_offset(n.v, n.at[1], n.at[2], n.at[3])
		if dist(px, py, pz, x, y, z) > NEAR_M then over("too far away") return end
		if api.wanted() then over("the police is after you") return end
		if n.state == "choosing" then
			local ok, event, row = pcall(choice, n)
			if not ok then failed("the list broke: " .. tostring(event)) return end
			if event == "picked" then pick(n, row :: number)
			elseif event == "back" then over("nothing taken")
			else
				local at = DRINKS[row or 0]
				local item = if at then at.item else nil
				if item ~= n.shown then n.shown = item preview(item) end
			end
		elseif n.state == "again" then
			if n.t < AGAIN_S then return end
			over("stocked up")
			if api.open_fridge then api.open_fridge(n.v, n.s) end
		elseif n.state == "coming" then
			n.obj = there(n, n.before)
			if n.obj then hang(n) elseif n.t > COMES_S then failed("the drink does not appear") end
		elseif n.state == "hanging" then
			if n.t > HANGS_S then take(n) end
		elseif in_hand(n) then
			if exists(n.obj) then table.insert(rest, { obj = n.obj, t = 0 }) end
			n.obj = nil
			wrong = 0
			if api.drink_used then api.safe("fridge", api.drink_used) end
			over("taken, the rest is up to the game")
		elseif n.t > TAKEN_S then failed("it is not in the hand") end
	end
	function M.stop()
		over("put away")
		for _, r in rest do if exists(r.obj) and not table.find(hands(api.me()), r.obj) then drop(r.obj) end end
		table.clear(rest)
	end
	return M
end
