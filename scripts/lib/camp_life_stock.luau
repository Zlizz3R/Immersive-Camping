-- Immersive Camping: what the game itself has in a safehouse, for use anywhere: the scene at a bed, the lines at the lower right that go
-- with it, and the wardrobe. A scene is an object with methods and the wardrobe a service of the story script; a script can call
-- neither, so the plugin besitz.asi does it when it is told to by an event. Without the plugin everything here says no, and the
-- mod does it its own way. (That the game's bed and wardrobe work in a camper was first shown by sjackp's "Sleeping Around".)

return function(api: any): any
	local M: any = {}
	local try, log = api.try, api.log
	local said: string? = nil
	vise.events.on("camp_life:scene_says", function(p: any) said = if type(p) == "table" and type(p.r) == "string" then p.r else nil end)
	local function ask(q: string): string? -- two cells in hex, or nil
		said = nil
		pcall(vise.events.emit, "camp_life:scene", { q = q })
		return if said and said ~= "no" then said else nil
	end
	local function yes(q: string): boolean
		local r = ask(q)
		return r ~= nil and (tonumber(string.match(r, "^%x+") or "0", 16) or 0) ~= 0
	end
	function M.there(): boolean -- the plugin answers, if only with a no
		said = nil
		pcall(vise.events.emit, "camp_life:scene", { q = "running 7" })
		return said ~= nil
	end
	local cell = buffer.create(4)
	local function bits(v: number): number buffer.writef32(cell, 0, v) return buffer.readu32(cell, 0) end
	local function two(first: number, second: number): string return string.format("%X%08X", bits(second), bits(first)) end
	local function handle(h: string): string
		local a, b, c, d = string.unpack("<I4I4I4I4", h)
		return string.format("%X%08X %X%08X", b, a, d, c)
	end

	-- ---- scenes ---------------------------------------------------------------------------------------------------------------

	local Scene = {}
	Scene.__index = Scene
	-- place: 0 to 7, only one scene at a time in each
	function M.scene(place: number, hash: number, kind: number?): any -- kind: some scenes are made with one; a plugin that can't take it makes it without
		if not (kind and ask(string.format("make %d %X %X", place, hash, kind))) and not ask(string.format("make %d %X", place, hash)) then return nil end
		return setmetatable({ at = place }, Scene)
	end
	function Scene.load(s: any) ask("load " .. s.at) end
	function Scene.loaded(s: any): boolean return yes("loaded " .. s.at) end
	function Scene.start(s: any) ask("start " .. s.at) end
	function Scene.running(s: any): boolean return yes("running " .. s.at) end
	function Scene.stop(s: any) ask("stop " .. s.at) end
	function Scene.place(s: any, x: number, y: number, z: number, rx: number, ry: number, rz: number) -- turned in radians
		ask(string.format("place %d %s %X %s %X", s.at, two(x, y), bits(z), two(rx, ry), bits(rz)))
	end
	function Scene.role(s: any, name: number, ped: string) ask(string.format("role %d %X %s", s.at, name, handle(ped))) end
	function Scene.flag(s: any, name: number, on: boolean) ask(string.format("flag %d %X %d", s.at, name, if on then 1 else 0)) end
	function Scene.number(s: any, name: number, n: number) ask(string.format("number %d %X %X", s.at, name, n)) end
	function Scene.signal(s: any, name: number, what: number) ask(string.format("signal %d %X %X", s.at, name, what)) end
	function Scene.knows(s: any, name: number): boolean return yes(string.format("knows %d %X", s.at, name)) end
	-- The next two need the addition to the plugin (besitz_ergaenzung.cpp.txt); without it they say no.
	function Scene.fraction(s: any, name: number, v: number): boolean return ask(string.format("fraction %d %X %X", s.at, name, bits(v))) ~= nil end
	-- The person walks up to it and the scene begins by itself, as at the game's own places. The scene must be loaded and put.
	function Scene.enter(s: any, name: number, ped: string, how: number): boolean
		local a, b = string.match(ask("who " .. s.at) or "", "^(%x+) (%x+)$")
		if not a or a == "0" and b == "0" then return false end
		local way = buffer.create(96)
		for i, cell in { a, b } do
			local c = string.rep("0", 16 - #cell) .. cell
			buffer.writeu32(way, i * 8, tonumber(string.sub(c, 9), 16) :: number)
			buffer.writeu32(way, i * 8 + 4, tonumber(string.sub(c, 1, 8), 16) :: number)
		end
		buffer.writeu32(way, 24, name)
		buffer.writeu32(way, 32, how)
		buffer.writei32(way, 40, 20000)
		for _, at in { 28, 44, 48, 52 } do buffer.writef32(way, at, -1) end
		local r = try("TASK::TASK_ENTER_ANIM_SCENE", "h,buf->u64", ped, way)
		return r ~= nil and (tonumber(r) or 0) ~= 0
	end

	-- ---- the lines at the lower right -------------------------------------------------------------------------------------------

	local GROUP, LOOKS = 0xAF7C55A7, { 0xC1F3CFA4, 0x64BC5360, 0x0176E28B } -- as the bed has them
	-- lines: { what = the game's number for the line, which also says its button; label = the game's words, or text = ours; fn }
	local Lines = {}
	Lines.__index = Lines
	function M.lines(list: { any }): any
		local group = try("PLAYER::_REGISTER_INTERACTION_GROUP", "u32,i32,i32,h,i32,i32,i32,i32,i32,i32,i32->i32", GROUP, 0, 0, api.me(), 0, 0, 1, 0, 0, 0, 0)
		if type(group) ~= "number" or group <= 0 then return nil end
		local l = setmetatable({ group = group, list = {}, down = true }, Lines)
		for _, one in list do
			local id = try("PLAYER::_ADD_INTERACTION_OPTION", "i32,u32->i32", group, one.what)
			if type(id) ~= "number" or id <= 0 then continue end
			if one.last ~= true then for _, f in LOOKS do try("PLAYER::_ADD_INTERACTION_OPTION_FLAG", "i32,u32->", id, f) end end
			try("PLAYER::_GRANT_INTERACTION", "i32->", id)
			if one.text then api.words(id, one.text) end
			local text = if one.label then try("HUD::_CREATE_LOCALIZED_TEXT", "i32,u32,u64->u64", 0, one.label, 0) else nil
			if text then try("PLAYER::_SET_PLAYER_ACTION_PROMPT_LABEL_TEXT", "i32,u64->", id, text) end
			table.insert(l.list, { id = id, fn = one.fn })
		end
		if #l.list == 0 then l:close() return nil end
		return l
	end
	function Lines.close(l: any)
		if l.shut then return end
		l.shut = true
		for _, one in l.list do try("PLAYER::_CLEAR_PLAYER_ACTION_LABEL_FOR_HASH", "i32->", one.id) end
		try("PLAYER::_UNREGISTER_INTERACTION_GROUP", "i32->", l.group)
	end
	-- The one that was just pressed. A button that was down when the lines came is no press until it was let go.
	function Lines.pressed(l: any): any
		if l.shut then return nil end
		local which: any = nil
		for _, one in l.list do
			-- a line on a button says the one, a line on a direction (the alarm) the other
			if try("PLAYER::_IS_INTERACTION_DISABLED", "i32->u32", one.id) == 1
				or try("PLAYER::_GET_HAS_INTERACTION_BEEN_COMPLETED", "i32->u32", one.id) == 1 then which = one end
		end
		local new = which ~= nil and not l.down
		l.down = which ~= nil
		return if new then which else nil
	end

	-- ---- the wardrobe -----------------------------------------------------------------------------------------------------------

	-- The camera stands this far in front of the person and a little below the eyes, as at the closet in Jason's house.
	local AHEAD_M, UP_M = 1.858, -0.262
	local room: any = nil -- { state, t, x, y, z, h, far }
	vise.events.on("camp_life:wardrobe_says", function(p: any)
		local r = room
		if not r or type(p) ~= "table" then return end
		local ok = type(p.r) == "string" and p.r ~= "no"
		if p.q == "prepare" and r.state == "asked" then r.state = if ok and p.r ~= "0" then "ready" elseif ok then "wait" else "no"
		elseif p.q == "open" and r.state == "opening" then r.state = if ok and p.r ~= "0" then "open" else "no" end
		r.t = 0
	end)
	local function tell_room(q: string) pcall(vise.events.emit, "camp_life:wardrobe", { q = q }) end
	-- x, y, z: the ground where the person is shown, looking to h (radians). failed: called when the game won't.
	function M.wardrobe(x: number, y: number, z: number, h: number, failed: () -> ()): boolean
		if room or not M.there() then return false end
		room = { state = "asked", t = 0, all = 0, x = x, y = y, z = z, h = h, failed = failed, seen = false, same = 0 }
		tell_room("prepare")
		return true
	end
	function M.wardrobe_open(): boolean return room ~= nil end
	-- While its menu is up the game hides you and shows a copy in your place.
	local function dressing(): boolean return try("ENTITY::IS_ENTITY_VISIBLE", "h->b", api.me()) == false end
	function M.tick(dt: number)
		local r = room
		if not r then return end
		r.t += dt
		r.all += dt
		if r.state == "wait" and r.t > 0.25 then r.state, r.t = "asked", 0 tell_room("prepare")
		elseif r.state == "ready" then
			r.state, r.t = "opening", 0
			local who = try("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) or 0
			tell_room(string.format("open %s %X %X %X %s %X", two(r.x, r.y), bits(r.z), bits(r.h), who, two(0, AHEAD_M), bits(UP_M)))
		elseif r.state == "open" then
			if dressing() then r.seen, r.same = true, 0 else r.same += dt end
			if r.seen and r.same > 0.5 or not r.seen and r.t > 8 then log("the wardrobe is shut again") room = nil end
			return
		end
		if r.state == "no" or r.state ~= "open" and (r.t > 3 or r.all > 8) then
			room = nil
			tell_room("release")
			log("the game's wardrobe does not open here (" .. r.state .. ")")
			r.failed()
		end
	end
	return M
end
