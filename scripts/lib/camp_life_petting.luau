-- Immersive Camping: stroking an animal, with the game's own movements: down to it, a hand on its fur, and up again. The game plays them at
-- its own prompt, and that only for dogs and cats; here every animal of yours gets them. There is a set for cats and for three sizes
-- of dogs, for a man and for a woman, and to each a movement of the animal, which only fits the bones of dogs and cats.
-- Measured on 27 December 2026 at the game's own petting: the dog stands 0.76 m in front of you, and you have a set of three strokes.
-- Feeding and scolding lie beside it, each three times, with the animal's part; they are done squatting too (measured on 28 December).
local Clips = require("camp_life_clips")
local DICT = "gameplay@creatures@land@mammal@%s@interaction@%s@%s" -- size, female or male, idle, pat, feed or scold
local DOWN_S, UP_S, COMES_S = 2.5, 1.5, 4.0 -- seconds; the last: how long it may take to come to your hand
local LASTS: { [string]: { number } } = { pat = { 5.4, 5.4, 5.4 }, feed = { 5.4, 4.3, 5.1 }, scold = { 3.1, 3.5, 4.0 } } -- the three of each
local FAR_M = 1.7 -- one that is still farther away then gets only the small gesture
local AWAY_M = 2.2 -- and when it runs off meanwhile, you stand up again
local MOVE = { 0x4D8FB4C1, 0xFDA83190 } -- the stick: who walks away stops stroking
-- { the set, how far in front of you it stands, a dog or a cat }
local SMALL_DOG, MID_DOG, BIG_DOG = { "dog@small", 0.66, true }, { "dog@medium", 0.76, true }, { "dog@x-large", 0.8, true }
local CAT, TINY, MID, TALL = { "cat", 0.72, true }, { "cat", 0.68 }, { "dog@medium", 0.85 }, { "dog@x-large", 1.05 }
local SIZES: { [number]: any } = {}
for i = 1, 32 do SIZES[i] = BIG_DOG end
for _, i in { 6, 9, 13, 18, 25, 32 } do SIZES[i] = SMALL_DOG end -- Chihuahua, Maltese, Yorkshire Terrier, dachshund
for _, i in { 4, 8, 10, 22, 26, 31 } do SIZES[i] = MID_DOG end -- Border Collie, French Bulldog, Pit Bull
SIZES[19], SIZES[20] = CAT, CAT
for _, i in { 38, 42 } do SIZES[i] = MID end -- goat, bobcat
for _, i in { 45, 47, 48 } do SIZES[i] = TALL end -- boar, panther, bear

-- hands: { walk(h, x, y, z, pace), face(h, at, ms), small(what) = the small gesture, on_feet() = you stand there with nothing else to do }
return function(api: any, hands: any): any
	local M: any = { size = function(kind: number): any return SIZES[kind] or TINY end }
	local run: any = nil -- { h, size, sex, step, t, held }

	local function play(who: string, set: string, clip: string, blend: number)
		Clips.play(who, string.format(DICT, run.size[1], run.sex, set), clip, { blend_in = blend, blend_out = 0.4, hold_last_frame = clip ~= "exit" })
	end
	local function step(name: string, seconds: number) run.step, run.t = name, seconds end
	local function done()
		if not run then return end
		if run.dog then Clips.stop(run.h) end
		local after = run.after
		run = nil
		api.set_busy(false)
		if after then after() end
	end
	local function up()
		play(api.me(), "idle", "exit", 0.3)
		step("up", UP_S)
	end
	local function walks_off(): boolean
		for _, c in MOVE do
			local v = api.try("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, c)
			if type(v) == "number" and math.abs(v) > 0.6 then return true end
		end
		return false
	end
	local function gone_m(): number
		local x, y = api.pos(api.me())
		local ax, ay = api.pos(run.h)
		return math.sqrt((ax - x) ^ 2 + (ay - y) ^ 2)
	end
	function M.active(): boolean return run ~= nil end
	-- woman: Lucia. what: pat, feed or scold. after: called at its end, however it ends. false: not now, and the caller does something smaller.
	function M.start(kind: number, h: string, woman: boolean, what: string?, after: (() -> ())?): boolean
		if run or not hands.on_feet() then return false end
		run = { h = h, size = M.size(kind), sex = if woman then "female" else "male", go = 0, what = what or "pat", after = after }
		for _, set in { "idle", run.what } do api.try("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(string.format(DICT, run.size[1], run.sex, set))) end
		api.set_busy(true)
		hands.face(api.me(), h, 1500)
		step("near", COMES_S)
		return true
	end
	function M.stop() if run then Clips.stop(api.me()) done() end end
	function M.tick(dt: number) -- in every tick
		if not run then return end
		local me = api.me()
		if not api.exists(run.h) or api.current_vehicle() or api.try("ENTITY::IS_ENTITY_DEAD", "h->b", me) == true or api.try("PED::IS_PED_RAGDOLL", "h->b", me) == true then M.stop() return end
		run.t -= dt
		if run.step == "near" then -- it comes to your hand, or backs off a little
			local x, y, z = api.pos(me)
			local ax, ay = api.pos(run.h)
			local dx, dy = ax - x, ay - y
			local d = math.max(0.05, math.sqrt(dx * dx + dy * dy))
			local gap = run.size[2]
			local there = math.abs(d - gap) < 0.2
			if not there and run.t > 0 then
				if walks_off() then done() return end
				run.go -= dt
				if run.go <= 0 then
					run.go = 1.2
					hands.walk(run.h, x + dx / d * gap, y + dy / d * gap, z, 1.0)
				end
				return
			end
			if d > FAR_M then hands.small(run.what) done() return end
			hands.face(run.h, me, 14000)
			hands.face(me, run.h, 600)
			step("turn", 0.6)
		elseif run.step == "turn" then
			if run.t > 0 then return end
			play(me, "idle", "intro", 0.25)
			step("down", DOWN_S)
		elseif run.step ~= "up" and (walks_off() or gone_m() > AWAY_M) then up()
		elseif run.t > 0 then return
		elseif run.step == "down" then
			local n = math.random(3)
			local clip = run.what .. "_0" .. n
			play(me, run.what, clip, 0.25)
			if run.size[3] then run.dog = true play(run.h, run.what, clip .. "_animal", 0.3) end
			step("pat", LASTS[run.what][n])
		elseif run.step == "pat" then up()
		else Clips.stop(me) done() end
	end
	return M
end
