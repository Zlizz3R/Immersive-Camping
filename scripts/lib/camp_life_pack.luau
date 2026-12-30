-- Immersive Camping: how an arranged camp is written down in the story save. A thing is { furniture, x, y, turn, height }.
-- Ten signs a thing: what, x, y, turn and height, two signs each, in centimetres, 80 signs to the digit ("=" in front).
-- A camp with more than PLAIN_MAX things (that many have always fitted) takes eight signs a thing, all five as one number,
-- to the centimetre as well ("*" in front). So the biggest camp needs less room than one of 54 things did.
local PLAIN_MAX = 54
local WIDE = { 160, 6400, 6400, 640, 400 } -- how many values each of the five may have: together 80 ^ 8
local TURN = 320 -- a turn is at most 314 either way

local DIGITS, DIGIT = "", {}
for i = 33, 126 do
	local c = string.char(i)
	if #DIGITS < 80 and not string.find(";:,/-=\"\\%<>&'`", c, 1, true) then DIGIT[c] = #DIGITS DIGITS ..= c end
end
local function signs(n: number, count: number): string
	local out = ""
	for _ = 1, count do out = string.sub(DIGITS, n % 80 + 1, n % 80 + 1) .. out n //= 80 end
	return out
end
local function number(text: string, from: number, count: number): number?
	local n = 0
	for i = from, from + count - 1 do
		local d = DIGIT[string.sub(text, i, i)]
		if not d then return nil end
		n = n * 80 + d
	end
	return n
end

local M = {}
-- tight: the short way also for a small camp, when the save is nearly full
function M.write(list: { any }, tight: boolean?): string
	local out, small = {}, tight == true or #list > PLAIN_MAX
	for _, e in list do
		local turn = math.round(((e[4] + math.pi) % (2 * math.pi) - math.pi) * 100)
		local x, y, up = math.round(e[2] * 100) + 3200, math.round(e[3] * 100) + 3200, math.round((e[5] or 0) * 100)
		if small then
			local n = 0
			for k, v in { e[1], x, y, turn + TURN, up } do n = n * WIDE[k] + math.clamp(v, 0, WIDE[k] - 1) end
			table.insert(out, signs(n, 8))
		else
			for _, v in { e[1], x, y, turn + 3200, up } do table.insert(out, signs(math.clamp(v, 0, 6399), 2)) end
		end
	end
	return (if small then "*" else "=") .. table.concat(out)
end
-- known: the furniture there is; what is not in it is left out. nil: this was not written by write.
-- Up to version 60 the engine floated beside the hook of its hoist, in every camp that came with one: where it still stands as we put it, it goes to the hook.
local HOIST, ENGINE = 107, 108
function M.hang(list: { any }): { any }
	for _, h in list do
		if h[1] ~= HOIST then continue end
		local function at(along: number): (number, number) return h[2] + math.sin(h[4]) * along, h[3] - math.cos(h[4]) * along end
		local x, y = at(0.45)
		for _, e in list do
			if e[1] == ENGINE and math.abs(e[5] - h[5] - 0.75) < 0.03 and math.abs(e[2] - x) + math.abs(e[3] - y) < 0.05 then e[2], e[3] = at(0.743) e[5] = h[5] + 0.95 end
		end
	end
	return list
end
function M.read(text: string, known: { any }): { any }?
	local list, head = {}, string.sub(text, 1, 1)
	local size = if head == "*" then 8 elseif head == "=" then 10 else 0
	if size == 0 or (#text - 1) % size ~= 0 then return nil end
	for at = 2, #text, size do
		local f: { number } = {}
		if size == 8 then
			local n = number(text, at, 8)
			if not n then return nil end
			for k = 5, 1, -1 do f[k] = n % WIDE[k] n //= WIDE[k] end
			f[4] += 3200 - TURN
		else
			for k = 1, 5 do
				local n = number(text, at + (k - 1) * 2, 2)
				if not n then return nil end
				f[k] = n
			end
		end
		if known[f[1]] then table.insert(list, { f[1], (f[2] - 3200) / 100, (f[3] - 3200) / 100, (f[4] - 3200) / 100, f[5] / 100 }) end
	end
	return M.hang(list)
end
return M
