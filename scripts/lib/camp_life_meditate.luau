-- Immersive Camping: meditating on the yoga mat with the game's own scene, as at one of its spots: walking up, sitting down, breathing
-- with both triggers, getting up. The scene is the game's (camp_life_stock). The game's own script for it only runs at its own spots, so
-- what it does there is done here in the same order with the same things, as recorded: two rings beside the chest that fill with the
-- breath, the line at the lower right, its picture effects, the mist of the breath, its music, and the close view for the deep breaths.
-- Left out: keeping the balance with the sticks, the voice, and the slowing of time (a camp has company). Nothing is counted for the
-- game's spots (see COUNT).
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
local DEEP_IN_S, DEEP_OUT_S = 4.1, 1.1 -- the deep ones
local WALK_S, ALONE_S, UP_S, OVER_S = 8, 12, 6.9, 240 -- so long to get there; no button for so long: by itself; getting up; it can't take longer
-- In front of the person, looking back, as at the game's spots; in a camp a table may stand there, so it looks for a free side.
local CAM = { ahead = 3.13, up = 0.77, at = 0.58, fov = 65.0, ms = 3000, sides = { 0, 0.3, -0.3, 0.6, -0.6, 0.9, -0.9, 1.2, -1.2, 1.9, -1.9, 2.6, -2.6 } }
local IN_THE_WAY = 1 + 2 + 16 + 256 -- the world, cars, things, plants
local CLOSE = { ahead = 1.25, up = 0.80, at = 0.74 } -- the close view, for the second deep breath
-- One after the other: n an ordinary breath, d a deep one, c a deep one seen from close by.
local ROUND = { "n", "n", "n", "d", "c", "n", "n", "n" }
-- Its picture effects: the breath is full; it goes out; it is out; while a deep one comes in; close by; the end of it.
local FULL, OUT, DONE_FX, OLD, DEEP_FX, NEAR_FX, LAST_FX = 0x3D080164, 0x0E9531A5, 0x09E55784, 0x3719007B, 0xD5C7490F, { 0xAB8305CD, 0x77BF2316, 0x2ADA894A }, { 0xB66BA02E, 0x10DA0990 }
local MIST, MIST_IN, MIST_A, MIST_B = 0xF0D9FF54, 0x64CE67A1, 0xC052DEA7, 0x6E9C2BB6
local MUSIC = { start = 0x85AF3C91, deep = 0xFFA8A2C0, back = 0x5D2E3B18, stop = 0xEB628462 }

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
			local x, y, z, ahead
			-- to the head, to both shoulders and to both knees: a pole or a cloth in front of an arm is in the way as well
			local function free(a: number, m: number): boolean
				x, y, z = n.x - math.sin(a) * m, n.y + math.cos(a) * m, n.z + CAM.up
				for _, to in { { 0, 0.75 }, { 0.5, 0.6 }, { -0.5, 0.6 }, { 0.6, 0.15 }, { -0.6, 0.15 } } do
					if api.clear_line and not api.clear_line(x, y, z, n.x + math.cos(a) * to[1], n.y + math.sin(a) * to[1], n.z + to[2], IN_THE_WAY) then return false end
				end
				return true
			end
			for _, side in CAM.sides do -- rather nearer than from the side
				for _, m in { CAM.ahead, 2.6, 2.1 } do if free(n.h + side, m) then ahead = m break end end
				if ahead then break end
			end
			if not ahead then x = nil :: any end
			n.ahead = ahead
			if not x then return end -- nowhere: the usual view then
			local cam = try("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", 0x019286A9, x, y, z,
				math.atan2(CAM.at - CAM.up, n.ahead), 0.0, math.atan2(x - n.x, n.y - y), CAM.fov, false, 2)
			if type(cam) ~= "number" or cam < 0 then return end
			n.cam, n.side = cam, math.atan2(n.x - x, y - n.y)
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
	local function signed(h: number): number return if h > 0x7FFFFFFF then h - 0x100000000 else h end
	local function fx(what: number) try("GRAPHICS::_PLAY_ANIMPOSTFX_STACKHASH", "u32->", what) end
	local function fx_off(what: number) try("GRAPHICS::_FORCE_FINISH_ANIMPOSTFX_STACKHASH", "u32->", what) end
	local function music(what: number) try("AUDIO::TRIGGER_MUSIC_EVENT", "u32->b", what) end
	local function mist(n: any, on: boolean)
		if on and not n.mist and try("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED", "u32->b", MIST_IN) == true then
			try("GRAPHICS::USE_PARTICLE_FX_ASSET", "u32->", MIST_IN)
			local id = try("GRAPHICS::_START_PTFX_LOOPED_ON_ENTITY", "i32,h,v3,v3,f32,b,b,b,b,i32->i32", signed(MIST), n.ped, 0, 0, -0.58, 0, 0, 0, 1.0, false, false, false, true, 0)
			n.mist = if type(id) == "number" and id > 0 then id else nil
		elseif not on and n.mist then
			try("GRAPHICS::STOP_PARTICLE_FX_LOOPED", "i32,b->", n.mist, false)
			n.mist = nil
		end
	end
	-- Everything the picture and the sound were given goes again.
	local function plain_picture(n: any)
		mist(n, false)
		for _, one in { FULL, OUT, DONE_FX, DEEP_FX, LAST_FX[1], LAST_FX[2], NEAR_FX[1], NEAR_FX[2], NEAR_FX[3] } do fx_off(one) end
		try("PAD::STOP_CONTROL_SHAKE", "i32->", 0)
		if n.music then n.music = false music(MUSIC.stop) end
	end
	-- The two rings beside the chest and the line at the lower right: as the game shows them, but drawn here. Its own can be asked for
	-- (0x57F5A7C7 left, 0x0649069F right, 0x5B38252B stop), and are taken, but show nowhere outside its own script.
	local function lines(on: boolean, n: any?)
		if not on then api.window.breath(nil) return end
		local a = (n :: any).side or (n :: any).h
		local rx, ry = -math.cos(a), -math.sin(a) -- to the right, for who looks at the person
		local function at(k: number): any return { (n :: any).x + rx * k, (n :: any).y + ry * k, (n :: any).z + 0.62 } end
		api.window.breath({ at(-0.44), at(0.44), stop = "BEENDEN" })
	end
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
		-- and as the game sees it: a controller VISE does not know (PlayStation) could not get up before
		any = any or api.cancels ~= nil and api.cancels()
		for _, a in { 0x4D8FB4C1, 0xFDA83190 } do any = any or math.abs(tonumber(try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, a)) or 0) > 0.6 end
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
		plain_picture(n)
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
		plain_picture(n)
		buttons(n, false)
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
		try("STREAMING::REQUEST_NAMED_PTFX_ASSET", "u32->", MIST_IN)
		return true
	end

	-- The breath that comes now: its rings, how long it takes, and from where it is seen.
	local function next_breath(n: any)
		local kind = ROUND[n.n + 1]
		local deep = kind ~= "n"
		if deep ~= (n.deep == true) then
			n.deep = deep
			if n.music then music(if deep then MUSIC.deep else MUSIC.back) end
			if not deep then for _, one in NEAR_FX do fx_off(one) end fx_off(DEEP_FX) end
		end
		if kind == "d" then fx(DEEP_FX) try("GRAPHICS::_SET_ANIMPOSTFX_STRENGTH", "u32,f32->", DEEP_FX, 0) end
		if kind == "c" then for _, one in NEAR_FX do fx(one) end end
		n.kind, n.near = kind, kind == "c"
		n.p, n.full, n.goes = -1, false, false
	end
	-- One breath: in while both are held, out while they are let go.
	local function breathe(n: any, dt: number)
		-- the view goes close for the last deep one, and back
		n.close = math.clamp((n.close or 0) + (if n.near then dt else -dt) / 1.2, 0, 1)
		if n.cam and n.side and (n.close > 0 or n.was_close) then
			n.was_close = n.close > 0
			local k = n.close * n.close * (3 - 2 * n.close)
			local function mid(a: number, b: number): number return a + (b - a) * k end
			local ahead, up, at = mid(n.ahead, CLOSE.ahead), mid(CAM.up, CLOSE.up), mid(CAM.at, CLOSE.at)
			local a = n.side
			local x, y = n.x - math.sin(a) * ahead, n.y + math.cos(a) * ahead
			try("CAMERA::SET_CAM_COORD", "i32,v3,b->", n.cam, x, y, n.z + up, false)
			try("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", n.cam, math.atan2(at - up, ahead), 0.0, math.atan2(x - n.x, n.y - y), 2, false)
		end
		if n.rest > 0 then
			n.rest -= dt
			if n.rest <= 0 and n.p == 1 then
				if n.n >= #ROUND then n.done = true leave(n) return end
				next_breath(n)
			end
			return
		end
		local into, out = if n.deep then DEEP_IN_S else IN_S, if n.deep then DEEP_OUT_S else OUT_S
		local a, b = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, LEFT) or 0, try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, RIGHT) or 0
		local held = a > 0.5 and b > 0.5 or down("is_down", MOUSE_L) == true and down("is_down", MOUSE_R) == true
			or (tonumber(down("pad_axis", "LT")) or 0) > 0.5 and (tonumber(down("pad_axis", "RT")) or 0) > 0.5
		if held then n.idle, n.alone = 0, false else n.idle += dt end
		if n.p < 0 and n.idle > ALONE_S then n.alone = true end
		if n.p < 0 and (held or n.alone) then
			n.p = math.min(0, n.p + dt / into)
			try("PAD::SET_CONTROL_SHAKE", "i32,i32,i32->", 0, 60, math.floor(1 + (1 + n.p) * 30))
			if n.kind == "d" then try("GRAPHICS::_SET_ANIMPOSTFX_STRENGTH", "u32,f32->", DEEP_FX, 1 + n.p) end
			if n.p == 0 then
				n.rest = HOLD_S
				try("PAD::STOP_CONTROL_SHAKE", "i32->", 0)
				if not n.deep then fx(FULL) end
			end
		elseif n.p < 0 then n.p = math.max(-1, n.p - dt / into) -- let go too early: back
		elseif not held or n.alone then
			if not n.goes then
				n.goes = true
				if n.kind == "c" then fx(LAST_FX[1]) else fx(OUT) end
				fx_off(OLD)
			end
			n.p = math.min(1, n.p + dt / out)
		end
		chest(n, n.p)
		api.window.breathes(1 - math.abs(n.p), held)
		if n.mist then
			local full = (1 - math.abs(n.p)) ^ 4
			try("GRAPHICS::SET_PARTICLE_FX_LOOPED_EVOLUTION", "i32,i32,f32,b->", n.mist, signed(MIST_A), 1 - 0.41 * full, true)
			try("GRAPHICS::SET_PARTICLE_FX_LOOPED_EVOLUTION", "i32,i32,f32,b->", n.mist, signed(MIST_B), 1.0, true)
		end
		if n.p < 1 then return end
		n.n += 1
		n.rest = REST_S
		if n.kind == "c" then fx(LAST_FX[2]) elseif n.kind == "d" then fx_off(DEEP_FX) fx(DONE_FX) else fx(DONE_FX) end
	end
	local function step(dt: number)
		local n = now
		n.t += dt
		n.all += dt
		if n.ped ~= api.me() or not n.item.obj or not exists(n.item.obj) or try("ENTITY::IS_ENTITY_DEAD", "h->b", n.ped) == true then over("you are not there any more") return end
		if api.wanted() then over("wanted") return end
		local px, py = api.pos(n.ped)
		if n.state ~= "loading" and n.state ~= "walking up" and api.dist(px, py, 0, n.x, n.y, 0) > 4 then over("somewhere else") return end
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
			mist(n, true)
			n.music = true
			music(MUSIC.start)
			next_breath(n)
			lines(true, n)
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
