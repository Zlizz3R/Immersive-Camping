-- Immersive Camping: meditating on the yoga mat with the game's own scene, as at one of its spots: walking up, sitting down, breathing
-- with both triggers, getting up. The scene is the game's (camp_life_stock); the breaths are counted here, because the game's own
-- script only runs at its own spots. It does not show its lines at the lower right in this scene (seen on 26 December, in the user's
-- game and in the test game): so which button does what is drawn here, and the buttons are asked for one by one. Nothing is counted for the game's spots (see COUNT).
-- Where the numbers come from: the recordings of 25 December, meditieren_*.txt.

local SCENE, PLACE = 0xB6C86DED, 1 -- the scene; the plugin's place 0 is the bed's
local JASON, LUCIA = 0x072B3FF4, 0xD058819F
local ROLE = 0x257E5BAC -- "jason", the only part in this scene; Lucia sits down in it just as well
local HOW = 8 -- how he walks up, as the game's script asks for it
local SEATED = 0xC227EB02 -- set to no before the person sits
local STEER, GO_ON, BREATHE = 0x7305D9A9, 0xB400E7FD, 0x4F9ABFD6 -- no steering; the scene waits for the word: breathe
local LEAVE = 0x11EFB101 -- up again, as at the bed
local CHEST = 0xF730C9C2 -- a number on the person: from -1 to 0 breathing in, from 0 to 1 breathing out
local KEYS, LEFT, RIGHT = 0xF1252C90, 0x2B314A1E, 0x26E9CD17 -- the game's own actions: input_script_lt, input_script_rt
local MOUSE_L, MOUSE_R = "LMB", "RMB"
local UP_KEYS, UP_PAD = { "SPACE", "BACK", "CTRL", "W", "A", "S", "D" }, { "B", "A" } -- whoever wants to walk gets up
local SIT_S, IN_S, HOLD_S, OUT_S, REST_S = 4.5, 2.81, 0.39, 2.82, 0.28 -- as the game has it
local WALK_S, BREATHS, ALONE_S, UP_S, OVER_S = 8, 9, 12, 6.9, 240 -- so long to get there; how many; no button for so long: by itself; getting up; it can't take longer
-- In front of the person, looking back, as at the game's spots; in a camp a table may stand there, so it looks for a free side.
local CAM = { ahead = 2.9, up = 1.15, at = 0.7, fov = 55.0, ms = 2500, sides = { 0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, 2.6, -2.6 } }
local IN_THE_WAY = 1 + 2 + 16 + 256 -- the world, cars, things, plants
local DEEP = 1.0 -- time in every third breath: the game goes down to 0.21, 1.0 leaves it out

-- Counting for one of the game's spots WRITES INTO THE SAVE and takes the real spot away. Off; whether it ever goes on is the
-- user's decision.
local COUNT = false
local STAT, KIND = 0xA74BEE3D, 0xD609028B
local DONE = { -- meditationspot_jason_01 to _08 and meditationspot_lucia_01 to _08
	[JASON] = { 0xBA2D8FCE, 0xC37FA272, 0x8C9BB4AB, 0xE7DB6B29, 0xAAACF0CD, 0x7C6A1448, 0x4E7CB866, 0xA0CFDD13 },
	[LUCIA] = { 0xEA10142F, 0xB448A8A1, 0xC7A54F5A, 0x9132E266, 0xA3088621, 0x555FEAC5, 0x67C08F86, 0x2EEB9DDD },
}
-- What locks a spot, by its number: only what was seen. 1 is the swamp; the others have to be read first (spots.py).
local LOCK: { [number]: { [number]: number } } = { [JASON] = { [1] = 0x4A3DCFB9 }, [LUCIA] = {} }

return function(api: any): any
	local M: any = {}
	local try, log, exists = api.try, api.log, api.exists
	local now: any = nil -- { scene, state, t, all, item, ped, who, x, y, z, h, let_go, cam, keys, n, p, rest, idle, alone, done }

	function M.on(): boolean return now ~= nil end
	local function character(): number return try("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) or 0 end

	-- ---- the game's spots ------------------------------------------------------------------------------------------------------

	local function is_done(owner: number): boolean? -- nil: the game does not say
		local id, out = buffer.create(16), buffer.create(16)
		buffer.writeu32(id, 0, STAT)
		buffer.writeu32(id, 4, owner)
		buffer.writeu32(id, 8, KIND)
		if try("STATS::STAT_ID_GET_BOOL", "buf,buf->b", id, out) ~= true then return nil end
		return buffer.readu8(out, 0) ~= 0
	end
	function M.open_spots(): { number }? -- only reads: the numbers still open for who is played, or nil
		local list, open = DONE[character()], {}
		if not list then return nil end
		for i, owner in list do
			local done = is_done(owner)
			if done == nil then return nil end
			if not done then table.insert(open, i) end
		end
		return open
	end
	local function count_for_spot()
		if not COUNT then return end
		local who, i = character(), nil :: number?
		for k, lock in LOCK[who] or {} do
			if is_done(DONE[who][k]) == false and try("MISC::_CONDITION_IS_ACTIVE", "u32->b", lock) == false then i = k break end
		end
		if not i then return end
		local what = buffer.create(24)
		buffer.writeu32(what, 0, LOCK[who][i])
		try("MISC::_CONDITION_ACTIVATE", "buf->u32", what)
		if try("MISC::_CONDITION_IS_ACTIVE", "u32->b", LOCK[who][i]) ~= true then log("meditate: spot " .. i .. " can't be counted") return end
		try("STATS::_STAT_MINIGAME_AWARD", "u32->", DONE[who][i])
		log("meditate: counted for spot " .. i)
	end

	-- ---- the scene -------------------------------------------------------------------------------------------------------------

	local function camera(n: any, on: boolean)
		if on and not n.cam then
			local x, y, z
			for _, side in CAM.sides do
				local a = n.h + side
				x, y, z = n.x - math.sin(a) * CAM.ahead, n.y + math.cos(a) * CAM.ahead, n.z + CAM.up
				if not api.clear_line or api.clear_line(x, y, z, n.x, n.y, n.z + CAM.at, IN_THE_WAY) then break end
				x = nil :: any
			end
			if not x then return end -- nowhere: the usual view then
			local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", 0x019286A9, x, y, z,
				math.atan2(CAM.at - CAM.up, CAM.ahead), 0.0, math.atan2(x - n.x, n.y - y), CAM.fov, false, 2)
			if type(cam) ~= "number" or cam < 0 then return end
			n.cam = cam
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
			try("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, true, CAM.ms, true, false, 0)
		elseif not on and n.cam then
			try("CAMERA::STOP_RENDERING_SCRIPT_CAMS_USING_CATCH_UP", "b,f32,i32,b->", false, 0.0, 31, false)
			try("CAMERA::SET_CAM_ACTIVE", "i32,b->", n.cam, false)
			try("CAMERA::DESTROY_CAM", "i32,b->", n.cam, false)
			n.cam = nil
		end
	end
	local function buttons(n: any, on: boolean)
		if on and not n.keys then n.keys = try("PAD::_ADD_CONTROL_REQUEST", "u32,i32,i32->i32", KEYS, 2, 0)
		elseif not on and n.keys then
			try("PAD::_DEACTIVATE_CONTROL_REQUEST", "i32->b", n.keys)
			n.keys = nil
		end
	end
	local function chest(n: any, v: number?)
		if v then try("PED::_SET_PED_BLACKBOARD_FLOAT", "h,u32,f32,i32->", n.ped, CHEST, v, -1)
		else try("PED::_REMOVE_PED_BLACKBOARD_FLOAT", "h,u32->", n.ped, CHEST) end
	end
	local function lines(on: boolean) api.window.bar(if on then { { "breathe", "Atmen" }, { "alt", "Aufstehen" } } else nil) end
	local function down(ask: string, key: any): any
		local ok, r = pcall(function() return (vise.input :: any)[ask](key) end)
		return if ok then r else nil
	end
	-- Anything that means getting up. What was down as you began to breathe counts once it was let go.
	local function wants_up(n: any): boolean
		local any = false
		for _, k in UP_KEYS do any = any or down("is_down", k) == true end
		for _, k in UP_PAD do any = any or down("pad_is_down", k) == true end
		for _, a in { "LX", "LY" } do any = any or math.abs(tonumber(down("pad_axis", a)) or 0) > 0.6 end
		local new = any and n.let_go == true
		if not any then n.let_go = true end
		return new
	end
	-- Whatever happened: it never leaves you held, nor the time slow, nor the picture elsewhere.
	local function over(why: string)
		local n = now
		if not n then return end
		now = nil
		api.set_busy(false)
		try("MISC::SET_TIME_SCALE", "f32->", 1.0)
		camera(n, false)
		buttons(n, false)
		pcall(lines, false)
		pcall(function() n.scene:stop() end)
		log("meditate: " .. why .. ", " .. n.n .. " breaths")
		if not exists(n.ped) then return end
		chest(n, nil)
		if n.state ~= "leaving" then try("TASK::CLEAR_PED_TASKS", "h,b,b->", n.ped, true, false) end
		if not n.done or n.ped ~= api.me() then return end
		try("PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER", "h,i32,f32,b,b->", n.ped, 0, 1.0, false, true) -- full, as the game does it
		if character() == n.who then count_for_spot() end
	end
	function M.stop() over("called off") end
	local function old_way(why: string) -- the clip and the slow filling, as before
		local item = now.item
		over(why)
		if api.sit then api.sit(item) end
	end
	local function leave(n: any)
		lines(false)
		buttons(n, false)
		try("MISC::SET_TIME_SCALE", "f32->", 1.0)
		n.state, n.t = "leaving", 0
		n.scene:flag(STEER, false)
		n.scene:flag(LEAVE, true)
	end
	local function sit_down(n: any) -- without walking up: the scene puts the person there
		n.scene:role(ROLE, n.ped)
		n.scene:flag(SEATED, false)
		n.scene:start()
		n.state, n.t = "sitting", 0
	end

	-- item: the mat in the camp. False: the game's scene can't be had here, sit down the old way.
	function M.start(item: any): boolean
		local Stock = api.stock
		if now or api.is_busy() or not Stock or not item.obj or not exists(item.obj) or api.wanted() then return false end
		local who = character()
		if who ~= JASON and who ~= LUCIA then return false end
		local scene = Stock.scene(PLACE, SCENE)
		if not scene then return false end
		local _, _, z = api.pos(item.obj)
		now = { scene = scene, state = "loading", t = 0, all = 0, item = item, ped = api.me(), who = who,
			x = item.x, y = item.y, z = z + 0.02, h = item.h, n = 0, p = -1, rest = 0, idle = 0 }
		api.set_busy(true)
		scene:load()
		return true
	end

	-- One breath: in while both are held, out while they are let go.
	local function breathe(n: any, dt: number)
		if n.rest > 0 then n.rest -= dt return end
		local a, b = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, LEFT) or 0, try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, RIGHT) or 0
		local held = a > 0.5 and b > 0.5 or down("is_down", MOUSE_L) == true and down("is_down", MOUSE_R) == true
			or (tonumber(down("pad_axis", "LT")) or 0) > 0.5 and (tonumber(down("pad_axis", "RT")) or 0) > 0.5
		if held then n.idle, n.alone = 0, false else n.idle += dt end
		if n.p < 0 and n.idle > ALONE_S then n.alone = true end
		if n.p < 0 and (held or n.alone) then
			if n.p == -1 and n.n % 3 == 2 and DEEP < 1 then try("MISC::SET_TIME_SCALE", "f32->", DEEP) end
			n.p = math.min(0, n.p + dt / IN_S)
			if n.p == 0 then n.rest = HOLD_S end
		elseif n.p < 0 then n.p = math.max(-1, n.p - dt / IN_S) -- let go too early: back
		elseif not held or n.alone then n.p = math.min(1, n.p + dt / OUT_S) end
		chest(n, n.p)
		if n.p < 1 then return end
		n.n += 1
		n.p, n.rest = -1, REST_S
		if DEEP < 1 then try("MISC::SET_TIME_SCALE", "f32->", 1.0) end
		if n.n >= BREATHS then n.done = true leave(n) end
	end
	local function step(dt: number)
		local n = now
		n.t += dt
		n.all += dt
		if n.ped ~= api.me() or not n.item.obj or not exists(n.item.obj) or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true then over("you are not there any more") return end
		if api.wanted() then over("wanted") return end
		if n.all > OVER_S then over("too long") return end
		if n.state == "loading" then
			if n.scene:loaded() then
				if not n.scene:knows(ROLE) then old_way("the scene has no part for this one") return end
				n.scene:place(n.x, n.y, n.z, 0, 0, n.h)
				if n.scene:enter(ROLE, n.ped, HOW) then n.state, n.t = "walking up", 0 else sit_down(n) end
			elseif n.t > 4 then old_way("the scene does not load") end
			return
		end
		local runs = n.scene:running()
		if n.state == "walking up" then
			if runs then
				n.scene:flag(SEATED, false)
				n.state, n.t = "sitting", 0
			elseif n.t > WALK_S then
				try("TASK::CLEAR_PED_TASKS", "h,b,b->", n.ped, true, false)
				sit_down(n)
			end
			return
		end
		if n.state == "sitting" and not n.seen then
			if runs then
				n.seen, n.t = true, 0
				camera(n, true)
			elseif n.t > 3 then old_way("the scene does not start") end
			return
		end
		if not runs then over(n.state) return end
		if n.state == "sitting" and n.t > SIT_S then
			n.state, n.t = "breathing", 0
			n.scene:flag(STEER, false)
			n.scene:signal(GO_ON, BREATHE)
			buttons(n, true)
			lines(true)
		elseif n.state == "breathing" then
			if wants_up(n) then log("meditate: you want to get up") leave(n) else breathe(n, dt) end
		elseif n.state == "leaving" and n.t > UP_S then over("up") end
	end
	function M.tick(dt: number) -- in every tick
		if not now then return end
		local ok, why = pcall(step, dt)
		if not ok then over("ERROR " .. tostring(why)) end
	end
	return M
end
