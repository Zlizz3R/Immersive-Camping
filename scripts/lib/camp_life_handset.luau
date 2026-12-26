-- Immersive Camping: the app on the handset's own screen. The game draws the phone's screen into a picture of its own (a render target);
-- while our app is open, one of ours is put in its place and given back afterwards. The phone stays in the hand, the player can
-- walk on, and the buttons are those of the phone.
--
-- How it is done (find the phone in the hand, allocate, swap, wait before freeing, and which buttons to hold back) is taken from
-- the runtime of phone-kit 0.3.0, parts of it adapted; phone-kit itself credits vise-trailer (bagelshootingvertigo) and Palmshift
-- (Piixell) for working it out. phone-kit need not be installed; when it is, only one of us has the handset's screen at a time.
--
--   MIT License. Copyright (c) 2026 dazacode
--   Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation
--   files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy,
--   modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software
--   is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be
--   included in all copies or substantial portions of the Software.
--   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
--   WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
--   COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
--   ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

-- ---- what may need adjusting, tried out in the game -------------------------------------------------------------------------
local W, H = 690, 1206 -- our picture in pixels; the handset's glass has this shape
local FORMAT = 28 -- RGBA8, as the game's own
local WARM = 3 -- pictures drawn before ours goes on the handset, so that it never shows an empty one
local IN_HAND_S = 1.5 -- how long the phone may take to reach the hand once the tile was pressed
local TRY_S, AGAIN_S = 0.6, 0.15 -- how long the phone may take to say that ours is on it, and how often it is put there meanwhile
local LOST_S = 0.4 -- how long it may be missing from the hand before the app closes
local SETTLE_S = 0.5 -- the game draws a little behind the scripts: this long ours stays alive after it was taken off
local BACK_S = 3 -- how long the game may take to report its own screen again
local BLOCK_S = 0.3 -- the buttons stay held back this long after closing, so that the last press does not reach the phone
local HOLD_S = 3 -- and longer while that button is still down, but never longer than this
local RAISE = true -- take the phone out by itself when the app is opened somewhere else (the dealer's place)
local PRESS_S = 0.15 -- how long the phone button is pressed for that
local RAISE_S = 2.5 -- how long to wait for the phone then; after that the app comes as an overlay
local MAX_FAILS = 2 -- after so many tries that came to nothing it is an overlay for the rest of the session (counted for each of the two)
local WALK = true -- the player can walk while the app is open, as with the game's own apps
local STICK = 0.3 -- while the stick is pushed further than this, up and down of the game's menus are not taken for the d-pad

-- The buttons, by the game's names for them: INPUT_GAME_MENU_*, INPUT_SCRIPT_*, INPUT_FRONTEND_* (which of the three fires
-- depends on what the game is showing).
local READ: { [string]: { number } } = {
	up = { 0x911CB09E, 0x0DC15ADD, 0x6319DB71 }, down = { 0x4403F97F, 0xB1DA5574, 0x05CA7C52 },
	left = { 0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4 }, right = { 0x65F9EC5B, 0x82A9B758, 0xDEB34313 },
	accept = { 0x43DBF61F, 0x37933367, 0xC7B5340A }, back = { 0x308588E6, 0x22A3B800, 0x156F7119 },
	alt = { 0xFBD7B3E6, 0xA4DB0458, 0x6DB8C62F }, extra = { 0xD596CFB0, 0x771D6E13, 0x7C0162C0 },
	tab_left = { 0xCBD5B26E, 0xE624C062, 0xE885EF16 }, tab_right = { 0x110AD1D2, 0x91E9231C, 0x17BEC168 },
}
-- The same on the keyboard; space and control are what the game writes beside its phone.
local KEYS: { [string]: { string } } = {
	up = { "UP" }, down = { "DOWN" }, left = { "LEFT" }, right = { "RIGHT" }, accept = { "RETURN", "SPACE" }, back = { "BACK", "CTRL" },
	alt = {}, extra = {}, tab_left = { "Q" }, tab_right = { "E" },
}
local PAD: { [string]: string } = {
	up = "DPAD_UP", down = "DPAD_DOWN", left = "DPAD_LEFT", right = "DPAD_RIGHT", accept = "A", back = "B", alt = "X", extra = "Y", tab_left = "LB", tab_right = "RB",
}
local AIMS = { up = true, down = true, left = true, right = true }
local INPUT_PHONE = 0x4CF871D0
local MOVE_LR, MOVE_UD = 0x4D8FB4C1, 0xFDA83190
-- What the player would do with those buttons.
local PLAYER = {
	0x0F39B3D4, 0x972F8D1E, 0xE8342FF2, 0x580C4473, 0xF1301666, 0xAC4BD4F1, -- the d-pad: radar, character wheel, info, special, headlight, wheel
	0xD9D0E1C0, 0x8FFC75D6, 0xCEFD9220, 0xB2F377E8, 0xE30CD707, 0xDE794E3E, 0xDB096B85, 0x06052D11, -- jump, sprint, get in, hit, reload, cover, duck, dive
	0x7DCA9C75, 0xB73BCA77, 0xF19BE385, 0x9469BE68, 0xCEE12B50, 0xD0842EDF, 0xF78D7337, 0xF6BB7378, 0x424BD2D2, -- talk, use, weapons, interact
}
-- What the phone's home screen waits for: to start the app under the highlight, and to put the phone away.
local LAUNCH, EXIT = 0xE15DE0A1, 0xDE4D21CB
local RIGHT, LEFT = "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND", "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND"
local OURS = 0x43414D50 -- by this number other phone apps see that the screen is taken

-- phone-kit tells its host when one of its apps opens and closes. After closing it needs a moment to give the screen back.
local theirs, theirs_rest = false, 0
vise.events.on("phone_kit.to_host", function(m: any)
	if type(m) ~= "table" then return end
	if m.t == "open" then theirs = true elseif m.t == "close" then theirs, theirs_rest = false, 1.5 end
end)

-- Draw, Input: those of the UI kit the app is drawn and worked with.
return function(api: any, Draw: any, Input: any): any
	local M: any = {}
	local phone, input = api.phone or vise.gameui.phone, api.keys or vise.input
	local try = api.try
	-- off; raise: the phone is on its way out; take: waiting to have the screen; on: ours is on the handset; back: giving it back
	local state = "off"
	local t = 0 -- for how long; "take" and "on" count as one
	local why: string? = nil -- what went wrong; the app asks for it
	local was_on = false
	local fails, unraised = 0, 0 -- how often the screen could not be had, and how often the phone did not come out
	local rt: any = nil -- { id, entity, original = the phone's own picture, attached, confirmed, how, draws, missing, puts, took }
	local held = false -- the phone's own events are held back
	local block_t, hold_t = 0, 0

	local function out(): boolean
		local ok, on = pcall(phone.is_open)
		return ok and on == true
	end
	-- The phone in the player's hand.
	local function in_hand(): string?
		local me = api.me()
		local model = try("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u32", me)
		if type(model) ~= "number" or model == 0 then return nil end
		for _, hand in { RIGHT, LEFT } do
			local e = try(hand, "h->h", me)
			if api.exists(e) and try("ENTITY::GET_ENTITY_MODEL", "h->u32", e) == model then return e end
		end
		return nil
	end
	local function screen_of(e: string): any return try("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", e, 0) end
	-- It works, only its answer is always 1; so what is on the handset afterwards is asked for.
	local function set_screen(e: string, id: number) try("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", e, 0, id) end -- vise-validate: ignore
	local function good(id: any): boolean return type(id) == "number" and id > 0 end
	local function hold_phone(on: boolean)
		if held == on then return end
		held = on
		for _, event in { LAUNCH, EXIT } do pcall(phone.select_watch, event, on) end
	end
	local function enter(s: string) state, t = s, 0 end
	local function fail(text: string)
		if why then return end
		why = text
		if state == "raise" then unraised += 1 elseif not was_on and out() then fails += 1 end
		api.log("handset: " .. text)
	end

	-- ---- the buttons ---------------------------------------------------------------------------------------------------------

	local function any(ask: any, name: string): boolean
		local ok, down = pcall(ask, name)
		return ok and down == true
	end
	-- What is down. The game's actions are read before they are held back for this frame; keys and pad answer in any case.
	local function read(): { [string]: boolean }
		local down: { [string]: boolean } = {}
		local lr, ud = try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, MOVE_LR) or 0, try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, MOVE_UD) or 0
		local walks = math.abs(lr) > STICK or math.abs(ud) > STICK
		for action, list in READ do
			local on = any(input.pad_is_down, PAD[action])
			for _, key in KEYS[action] do on = on or any(input.is_down, key) end
			if not on and not (walks and AIMS[action]) then
				for _, h in list do if try("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, h) == true then on = true break end end
			end
			if on then down[action] = true end
		end
		return down
	end
	-- Held back from the phone below and from the player, for this frame.
	local function hold_back()
		for _, list in READ do for _, h in list do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false) end end
		for _, h in PLAYER do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false) end
		try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, INPUT_PHONE, false)
		if not WALK then for _, h in { MOVE_LR, MOVE_UD } do try("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false) end end
	end
	-- The kit reads its buttons through here while the app is on the handset. Two ticks can fall into one frame of the game: the
	-- second would find the buttons held back already and take that for letting go.
	local poll, block = Input.poll, Input.block_game
	local frame, rest = -1, 0
	function Input.poll(dt: number)
		if state == "off" or Input.state.test ~= nil then poll(dt) return end
		local now = try("MISC::GET_FRAME_COUNT", "->i32")
		if dt > 0 and now ~= nil and now == frame then
			rest += dt
			table.clear(Input.state.pressed)
			return
		end
		frame = now
		Input.state.test = read()
		pcall(poll, dt + rest)
		Input.state.test, rest = nil, 0
	end
	function Input.block_game() if state == "off" then block() end end -- else M.tick does it, and less: you can walk

	-- ---- taking the screen and giving it back --------------------------------------------------------------------------------

	-- True when done; the game can take a few ticks to report the swap back, and until then this is asked again.
	local function give_back(dt: number): boolean
		if not rt then return true end
		if rt.attached and not rt.settle and api.exists(rt.entity) then
			local now = screen_of(rt.entity)
			-- somebody else's picture on it by now is left alone
			if not rt.restoring and (now == rt.id or now == rt.original or not good(now)) then
				set_screen(rt.entity, rt.original)
				rt.restoring = 0
				now = screen_of(rt.entity)
			end
			if rt.restoring and now ~= rt.original then
				rt.restoring += dt
				if rt.restoring < BACK_S then return false end
				api.log("handset: the phone's own screen did not come back, ours is kept") -- freeing it could crash the game
				rt = nil
				return true
			end
		end
		if rt.draws > 0 then
			rt.settle = (rt.settle or 0) + dt
			if rt.settle < SETTLE_S then return false end
		end
		try("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", rt.id)
		rt = nil
		return true
	end
	-- Puts ours on the handset and looks at once what the phone says about it.
	local function put(e: string)
		set_screen(e, rt.id)
		rt.puts, rt.put_at, rt.after = (rt.puts or 0) + 1, t, screen_of(e)
		if rt.after == rt.id then rt.took = true end
	end
	-- Ours is on it. how: "said", the phone says so by itself; "held", it takes ours, but has its own again a frame later, so
	-- ours is put there every frame; "blind", it never says so. phone-kit does not ask at all, and its apps can be seen.
	local function taken(how: string, now: any)
		rt.confirmed, rt.how = true, how
		was_on, fails, unraised = true, 0, 0
		if state == "take" then state = "on" end
		api.log(string.format("handset: our picture %d is on the phone (%s), its own is %d; put there %d times, right after it says %s, later %s", rt.id, how, rt.original, rt.puts, tostring(rt.after), tostring(now)))
	end
	-- Gets the picture ready and puts it on the handset; false: nothing to draw on yet.
	local function prepare(): boolean
		local e = in_hand()
		if not e then
			if rt then
				rt.missing = rt.missing or t
				if t - rt.missing > LOST_S then fail("the phone is not in the hand any more") end
			elseif t > IN_HAND_S then fail("no phone in the hand") end
			return false
		end
		if not rt then
			local id = try("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", W, H, FORMAT, false)
			if not good(id) then fail("no render target") return false end
			rt = { id = id, entity = e, draws = 0 }
		end
		rt.missing = nil
		if rt.entity ~= e then fail("another phone in the hand") return false end
		if rt.draws < WARM then return true end
		local now = screen_of(e)
		if not rt.attached then
			if not good(now) or now == rt.id then fail("the phone has no screen to swap") return false end
			rt.original, rt.attached, rt.since = now, true, t
			put(e)
		elseif now == rt.id then
			if not rt.confirmed then taken("said", now) end
		elseif good(now) and now ~= rt.original then fail("the game put another picture on the phone") return false
		elseif not rt.confirmed then
			if t - rt.since > TRY_S then taken(if rt.took then "held" else "blind", now)
			elseif t - rt.put_at >= AGAIN_S then put(e) end
		elseif rt.how == "said" then fail("the game took the phone's screen back") return false
		elseif rt.how == "held" then put(e) end
		return true
	end

	-- ---- for the app ------------------------------------------------------------------------------------------------------------

	function M.state(): string return state end
	M.out = out -- whether the phone is out at all
	-- Something went wrong: what, and whether the app had been on the handset before.
	function M.lost(): (string?, boolean) return why, was_on end
	-- Whether the app can go on the handset; if so it is on its way there.
	function M.open(): boolean
		if fails >= MAX_FAILS then return false end
		if state == "raise" or state == "take" or state == "on" then return true end
		if theirs or theirs_rest > 0 then api.log("handset: phone-kit has the screen") return false end
		local ok, s = pcall(function() return phone.screen_state() end)
		if ok and type(s) == "table" and s.native_overlay_busy == true and s.overlay_token ~= OURS then
			api.log("handset: " .. tostring(s.overlay_label) .. " has the phone")
			return false
		end
		if state == "back" then return false end -- the last one is still being taken off
		if not out() and (not RAISE or unraised >= MAX_FAILS) then return false end
		why, was_on = nil, false
		enter(if out() then "take" else "raise")
		if state == "take" then hold_phone(true) end
		return true
	end
	-- Draws one picture of the app: paint does it, on 0,0 to Draw.width(), Draw.height().
	function M.draw(paint: () -> ())
		if (state ~= "take" and state ~= "on") or why then return end
		if Draw.backend() == "overlay" then fail("VISE draws with its overlay here") return end
		if Draw.state.skipped then return end -- a second tick in the same frame
		if not prepare() then return end
		local w, h = Draw.state.screen_w, Draw.state.screen_h
		Draw.set_screen(W, H)
		try("HUD::SET_TEXT_RENDER_ID", "i32->", rt.id)
		local ok, err = pcall(paint)
		try("HUD::SET_TEXT_RENDER_ID", "i32->", 0) -- the screen itself, always 0
		Draw.set_screen(w, h)
		if not ok then fail("drawing: " .. tostring(err)) return end
		rt.draws += 1
	end
	function M.close()
		if state == "off" or state == "back" then return end
		block_t, hold_t = if state == "raise" then 0 else BLOCK_S, 0
		pcall(phone.overlay_set, OURS, false)
		enter("back")
	end
	-- Every tick, also when the app is closed.
	function M.tick(dt: number)
		if theirs_rest > 0 then theirs_rest -= dt end
		if theirs and not out() then theirs = false end
		if state == "off" then return end
		t += dt
		if state == "raise" then
			if out() then
				enter("take")
				hold_phone(true)
			elseif t > RAISE_S then fail("the phone did not come out")
			elseif t <= PRESS_S + dt then try("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, INPUT_PHONE, 1.0) end
			return
		end
		if state == "take" or state == "on" then
			hold_back()
			if not out() then fail("the phone was put away") end
			if state == "on" and rt and not rt.told then
				rt.told = true
				pcall(phone.overlay_set, OURS, true, "Immersive Camping")
			end
			return
		end
		block_t -= dt
		hold_t += dt
		-- the button that closed the app is still down: held back until it is let go
		if block_t <= 0 and hold_t < HOLD_S and out() then
			local down = read()
			if down.back or down.accept then block_t = 0.1 end
		end
		if block_t > 0 then hold_back() end
		if give_back(dt) and block_t <= 0 then
			hold_phone(false)
			enter("off")
		end
	end
	-- The script goes: the phone gets its screen back at once. Ours is not freed then, as there is no waiting for the game here.
	function M.unload(reason: string)
		if reason ~= "shutdown" and rt and rt.attached and api.exists(rt.entity) and (rt.how ~= "said" or screen_of(rt.entity) == rt.id) then set_screen(rt.entity, rt.original) end
		hold_phone(false)
		rt = nil
		state = "off"
	end
	if vise.on_unload then pcall(vise.on_unload, M.unload) end
	return M
end
