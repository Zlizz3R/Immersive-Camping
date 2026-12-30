-- Immersive Camping: what you can say to one of your animals, in the game's own menu. When you hold the button for looking at somebody, the
-- game writes who it is at the lower right and, above that, "examine". It leaves room there for lines of a script, each with a
-- button of its own: ours are added while you look at one of yours, and gone when you look away.
-- Tried in the test game on 26 December 2026. The numbers are those of lines the game has elsewhere; each brings its button with
-- it, on a keyboard G, H, R and E, on a pad the ones that go with them. While you look at a person there is one line for setting
-- the animals with you on them. It has arrow up, for the game's own lines (greet, provoke) and those of other mods take the rest.
local PRAISE, SCOLD, COME, STROKE, SIC = 0xFA7CD27F, 0x7C4E820A, 0xE3F63A64, 0x63364687, 0xA313F24D
-- Beside a person there are four buttons. Two are the game's own (greet, insult); these are the other two and then the one of the insult.
local FOR_PEOPLE = { STROKE, PRAISE, SCOLD, COME }
local FAR_M, BESIDE = 9, 0.45 -- how far away it may be, and how far beside the middle of the picture (radians); close by it may be further
local SURE = 0.15 -- an animal so near to the middle of the picture is meant, and not the person behind it
local LOOK_S, GIVE_UP = 0.15, 3
local tr = require("camp_life_text")

-- hands: { live() = { [pet] = { h, follow } }, name(p), comes(p, l), stroke(p, l), praise(p, l), scold(p, l), follow(p, l, yes), pets(p) = the game pets this kind itself,
-- name(p), pack() = those with you that attack, { p, l }, victim() = the person you look at, sic(person), attacks(l), call_off() }
return function(api: any, hands: any): any
	local M: any = {}
	local try = api.try
	local open: any = nil -- { p, key, lines }
	local wait, failed = 0, 0

	function M.focusing(): boolean return try("PLAYER::_IS_PLAYER_INTERACTIVE_FOCUSING", "i32->b", 0) == true end
	-- The one you look at: the nearest to the middle of the picture.
	function M.target(): (any, any, number, number)
		local ok, cx, cy = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
		local ok_r, _, _, yaw = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
		if not ok or not ok_r or type(cx) ~= "number" or type(yaw) ~= "number" then return nil, nil, 0, math.huge end
		local px, py, pz = api.pos(api.me())
		local best, best_l, best_d, best_off = nil, nil, 0, math.huge
		for p, l in hands.live() do
			if not l.h or not api.exists(l.h) then continue end
			local x, y, z = api.pos(l.h)
			local d = api.dist(px, py, pz, x, y, z)
			if d > FAR_M then continue end
			local off = math.atan2(-(x - cx), y - cy) - yaw
			off = math.abs((off + math.pi) % (2 * math.pi) - math.pi)
			if off < (if d < 2.5 then BESIDE * 1.6 else BESIDE) and off < best_off then best, best_l, best_d, best_off = p, l, d, off end
		end
		return best, best_l, best_d, best_off
	end
	local function shut()
		if open then open.lines:close() end
		open = nil
	end
	M.clear = shut
	function M.on(): any return open end -- for the tests
	-- What there is to say to this one, and a word that changes when that changes.
	local function rows(p: any, l: any, d: number): ({ any }, string)
		local list, key = {}, ""
		local function row(k: string, what: number, text: string, fn: (any, any) -> ())
			key ..= k
			table.insert(list, { what = what, text = text, fn = function()
				local now = hands.live()[p]
				if now and now.h and api.exists(now.h) then fn(p, now) end
			end })
		end
		if d < 3 and not hands.pets(p) then row("s", STROKE, "Streicheln", hands.stroke) end
		row("p", PRAISE, "Loben", hands.praise)
		row("c", SCOLD, "Schimpfen", hands.scold)
		if l.follow or hands.comes(p, l) then
			if l.follow then row("b", COME, "Bleib hier", function(q, n) hands.follow(q, n, false) end)
			else row("k", COME, "Komm mit", function(q, n) hands.follow(q, n, true) end) end
		end
		if hands.attacks(l) then
			key ..= "o"
			table.insert(list, { what = SIC, text = "Aus!", fn = hands.call_off })
		end
		return list, key
	end
	-- The one line beside a person: at them, or off again.
	local function sic_rows(who: string, pack: { any }): ({ any }, string)
		local at_it = false
		for _, one in pack do at_it = at_it or hands.attacks(one.l) end
		local name = if #pack == 1 then hands.name(pack[1].p) else nil
		local text = if at_it then (if name then string.format(tr("Aus, %s"), name) else "Aus!") else (if name then string.format(tr("Fass, %s"), name) else "Fass!")
		return { { what = SIC, text = text, fn = if at_it then hands.call_off else function() hands.sic(who) end } }, text
	end
	-- Beside a person: what the camp has to say to them, and below that the animals with you. The game's own two lines (friendly or not) stay where they are.
	local function person_rows(who: string, pack: { any }): ({ any }, string)
		local list, key = {}, ""
		for i, r in hands.rows_for(who) do
			if not FOR_PEOPLE[i] then break end
			key ..= r[1] .. "|"
			table.insert(list, { what = FOR_PEOPLE[i], text = r[1], fn = r[2] })
		end
		if #pack > 0 and hands.victim() == who then
			local sic, more = sic_rows(who, pack)
			table.insert(list, sic[1])
			key ..= more
		end
		return list, key
	end
	function M.tick(dt: number) -- every frame
		if failed >= GIVE_UP then return end
		if open then
			local one = open.lines:pressed()
			if one then api.safe("pet", one.fn) wait = 0 end
		end
		wait -= dt
		if wait > 0 then return end
		wait = LOOK_S
		local p, l, d, off = nil, nil, 0, math.huge
		local list, key: any = nil, nil
		if M.focusing() and not api.busy() and not api.current_vehicle() then
			p, l, d, off = M.target()
			local pack = hands.pack()
			if not p or off > SURE then
				local who = if hands.person then hands.person() else nil
				if who then
					local rows, more = person_rows(who, pack)
					if #rows > 0 then p, list, key = who, rows, more end
				elseif #pack > 0 then
					who = hands.victim()
					if who then p, list, key = who, sic_rows(who, pack) end
				end
			end
		end
		if not p then shut() return end
		if not list then list, key = rows(p, l, d) end
		if open and open.p == p and open.key == key then return end
		shut()
		local lines = api.stock.lines(list)
		if not lines then
			failed += 1
			if failed >= GIVE_UP then api.log("the game takes no lines beside an animal, so there is only our own menu") end
			return
		end
		open = { p = p, key = key, lines = lines }
	end
	return M
end
