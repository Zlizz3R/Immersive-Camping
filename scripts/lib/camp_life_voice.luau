-- Immersive Camping: visitors speak. The voice comes from where they stand, the subtitle is the game's own line.
local LINES = require("camp_life_lines")
local EN = require("camp_life_lines_en")
local tr = require("camp_life_text")
local has_seconds, SECONDS = pcall(require, "camp_life_guests_seconds") -- how long each sound of a guest takes; a sound that is not in it does not exist
if not has_seconds or type(SECONDS) ~= "table" then SECONDS = nil end
local MORE = { function() return require("camp_life_guests_seconds_2") end, function() return require("camp_life_guests_seconds_3") end, function() return require("camp_life_guests_seconds_4") end }
for i in if SECONDS and type((SECONDS :: any).more) == "table" then (SECONDS :: any).more else {} do -- VISE takes no file above 256 KB
	local ok, part = pcall(MORE[i])
	if ok and type(part) == "table" then for k, s in part do (SECONDS :: any)[k] = s end end
end
local DIR = "camp_life_voices/"
-- Subtitles are the player's choice in the game's settings, which only the plugin can look up (Besitz 1.4); without it they are shown.
local shown = true
vise.events.on("camp_life:subtitles_say", function(p: any) if type(p) == "table" then shown = p.on ~= 0 end end)
local GESTURES = { m = { "gameplay@gestures@amb@male@neutral@standing", "mnu_con_punct_frontmid_lr_003", "mnu_con_punct_frontmid_lr_004", "mnu_con_pointself_frontmid_r_001" },
	f = { "gameplay@gestures@amb@female@neutral@standing", "fnu_con_punct_frontmid_lr_002", "fnu_con_punct_frontmid_lr_003", "fnu_con_shrug_sidemid_lr_001" } }
local GAP_S, WORD_S = 0.7, 0.36 -- after each line; how long a word takes where the sound's length is not known
local WAVE_S = 3.2 -- between two gestures of the same speaker, at least

return function(api: any): any
	local M: any = {}
	local try, log = api.try, api.log
	local now: any = nil -- { list, i, done, id, h, t, wave }: what is being said, one line of the list after the other
	local mouth_failed, silent = false, 0
	local lengths: any = if api.guest_seconds ~= nil then api.guest_seconds or nil else SECONDS -- others only in the tests

	-- Whether words are shown while somebody speaks. Every subtitle of the visitors, rangers, police and passers-by asks here.
	function M.subtitles(): boolean
		pcall(vise.events.emit, "camp_life:subtitles", {})
		return shown
	end
	-- Without a sound they are shown in any case, or nobody would know that somebody speaks.
	local function subtitle(words: string, s: number, heard: boolean)
		if heard and not M.subtitles() then return end
		pcall(vise.subtitle.show, words, math.floor(s * 1000) + 700)
	end
	local function ears()
		local ok, x, y, z = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
		local ok_r, _, _, h = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
		if ok and ok_r then pcall(vise.audio.listener, x, y, z, h) end
	end
	-- One of the voices for this kind of visitor: c camper, r ranger; by the model's name.
	function M.pick(kind: string, model: string): string
		local sex = if string.find(model, "^%a_f_") then "f" else "m"
		return if kind == "ranger" then "r" .. sex .. "1" else "c" .. sex .. math.random(2)
	end
	local function gesture(e: any)
		local g = GESTURES[e.sex]
		-- waving is made for people who stand: it would pull somebody out of a chair
		if g and not (api.guest_sits and api.guest_sits(e.h)) then require("camp_life_clips").play(e.h, g[1], g[math.random(2, #g)], { upper_body = true, secondary = true, blend_in = 0.3, blend_out = 0.4 }) end
	end
	local function start(n: any)
		local e = n.list[n.i]
		ears()
		local id = nil
		if not e.mute then
			local x, y, z = api.pos(e.h)
			local ok, got = pcall(vise.audio.play_at, DIR .. e.name .. ".opus", x, y, z + 0.65, { near = 3, far = 35, volume = 1.4 })
			if ok and type(got) == "number" then id, silent = got, 0
			else
				if e.guest then silent += 1 end
				if not mouth_failed then mouth_failed = true log("no voice: " .. e.name .. " does not play") end
			end
		end
		subtitle(e.words, e.s, id ~= nil)
		log("says " .. e.name)
		n.id, n.h, n.t, n.wave = id, e.h, e.s + GAP_S, 0
		now = n
		if e.start then e.start() end
		gesture(e)
	end
	local function finish(whole: boolean)
		local n = now
		now = nil
		if n and n.done then n.done(whole) end
	end
	function M.stop()
		if not now then return end
		if now.id then pcall(vise.audio.stop, now.id) end
		pcall(vise.subtitle.clear)
		finish(false)
	end
	-- list: { h, sex, name of the sound, words, s, mute, start }, said one after the other, also by different people. done(whole)
	-- is called once, whole: all of it was said. Returns how many seconds the first one takes.
	function M.tell(list: { any }, done: ((boolean) -> ())?): number
		if #list == 0 or not api.exists(list[1].h) then
			if done then done(false) end
			return 0
		end
		M.stop()
		start({ list = list, i = 1, done = done })
		return list[1].s
	end
	-- What is being said is said to its end, but no more of it.
	function M.enough() if now then now.enough = true end end
	function M.busy(): boolean return now ~= nil end
	function M.who(): string? return if now then now.h else nil end -- who is speaking
	-- h says one of the lines in keys. Returns how many seconds it takes.
	-- after: more, once that is said. A key "#12" is a ranger saying their name.
	function M.say(h: string, voice: string, keys: { string }, after: { string }?): number
		local said: any = if tr.german() then LINES else EN -- in English the subtitle is what is said
		local list = {}
		for _, ways in { keys, after or {} } do
			if #ways == 0 then continue end
			local key = ways[math.random(#ways)]
			local no = tonumber(string.match(key, "^#(%d+)$"))
			local words = if no then string.format(tr(if no % 2 == 1 then "Mein Name ist %s. Parkaufsicht." else "Ranger %s, Parkaufsicht."), LINES.rangers[no][1])
				else (if string.sub(voice, 1, 1) == "r" then said.ranger elseif string.sub(voice, 1, 1) == "p" then said.police else said.camper :: any)[key]
			if not words then break end
			local name = if no then "rn" .. no else voice .. "_" .. key
			table.insert(list, { h = h, sex = string.sub(voice, 2, 2), name = name, words = words, s = (LINES.seconds :: any)[name] or 5 })
		end
		if #list == 0 or not api.exists(h) then return 0 end
		return M.tell(list)
	end
	-- Is there a sound of that name? Only known for sure when the list of their lengths is there.
	function M.sounds(name: string): boolean return lengths ~= nil and lengths[name] ~= nil end
	-- A line of a guest, { English, German } as camp_life_guests_lines has it, for tell().
	function M.entry(h: string, sex: string, name: string, line: { string }): any
		local s = if lengths then lengths[name] else nil
		if not s then s = 0.8 + WORD_S * select(2, string.gsub(line[1], "%S+", "")) end
		-- without that list a sound is tried for, until a few in a row were not there
		return { h = h, sex = sex, name = name, words = if tr.german() then line[2] else line[1], s = s, guest = true,
			mute = if lengths then lengths[name] == nil else silent >= 3 }
	end
	function M.tick(dt: number)
		local n = now
		if not n then return end
		if not api.exists(n.h) then M.stop() return end
		n.t -= dt
		if n.t <= 0 then
			if n.i < #n.list and not n.enough and api.exists(n.list[n.i + 1].h) then
				n.i += 1
				start(n)
			else finish(n.i == #n.list) end
			return
		end
		n.wave += dt
		if n.wave > WAVE_S and n.t > 1.8 then -- nobody tells a long story with hanging arms
			n.wave = math.random() * -2
			gesture(n.list[n.i])
		end
		if not n.id then return end
		ears()
		local x, y, z = api.pos(n.h)
		pcall(vise.audio.move, n.id, x, y, z + 0.65)
	end

	return M
end
