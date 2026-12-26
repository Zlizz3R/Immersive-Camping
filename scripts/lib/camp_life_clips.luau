-- Immersive Camping: playing one of the game's animation clips on a person. vise.anim.play only waits for a dictionary that is not there yet
-- and then forgets the clip, so the dictionary is fetched here first, asked for in every tick, and the clip starts once it has come.
local M: any = {}
local COMES_S = 5.0
local waiting: { any } = {} -- { ped, dict, hash, clip, opts, t }

local function try(name: string, sig: string, ...: any): any
	local ok, r = pcall(vise.native.call, name, sig, ...)
	return if ok then r else nil
end
local function forget(ped: string) for i = #waiting, 1, -1 do if waiting[i].ped == ped then table.remove(waiting, i) end end end
local function start(w: any): string
	local ok, r = pcall(function() return vise.anim.play(w.ped, w.dict, w.clip, w.opts) end)
	return if ok and type(r) == "table" then r.status or "playing" else "unavailable"
end
local function there(hash: number): boolean
	try("STREAMING::REQUEST_ANIM_DICT", "u32->", hash)
	return try("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", hash) == true
end

-- opts as for vise.anim.play. "playing", "queued" (it starts as soon as it is there) or "unavailable". A new clip for the same person
-- takes the place of one that still waits.
function M.play(ped: string, dict: string, clip: string, opts: any): string
	forget(ped)
	local w = { ped = ped, dict = dict, hash = vise.joaat(dict), clip = clip, opts = opts, t = 0 }
	if try("STREAMING::DOES_ANIM_DICT_EXIST", "u32->b", w.hash) == false then return "unavailable" end
	if there(w.hash) then return start(w) end
	table.insert(waiting, w)
	return "queued"
end
function M.stop(ped: string)
	forget(ped)
	pcall(function() vise.anim.stop(ped) end)
end
function M.tick(dt: number) -- in every tick
	for i = #waiting, 1, -1 do
		local w = waiting[i]
		w.t += dt
		if there(w.hash) then
			table.remove(waiting, i)
			start(w)
		elseif w.t > COMES_S then
			table.remove(waiting, i)
			vise.log("[camp-life] a clip did not come: " .. w.dict)
		end
	end
end
return M
