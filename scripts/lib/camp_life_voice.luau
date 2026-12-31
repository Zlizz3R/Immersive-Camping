-- Immersive Camping: visitors speak. The voice comes from where they stand, the subtitle is the game's own line.
local has_cuts, CUTS = pcall(require :: any, "camp_life_guests_cuts") -- long recordings are in parts, see there
if not has_cuts then CUTS = {} end
local tr = require("camp_life_text")
local Options = require("camp_life_options").now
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
local PIECE = 150 -- letters of a subtitle at the most, where the sentences allow it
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
	-- A long line is read in pieces, sentence by sentence, each as long as its share of the whole.
	local function pieces(words: string): { string }
		local out, now_ = {}, ""
		local function take(part: string)
			if now_ ~= "" and #now_ + #part > PIECE then table.insert(out, now_) now_ = "" end
			now_ = if now_ == "" then part else now_ .. " " .. part
		end
		for one in string.gmatch(words .. " ", "(.-[%.!%?]+[\"“”]*)%s+") do
			if #one <= PIECE then take(one) continue end
			local part = "" -- a sentence too long for one: at its commas
			for bit in string.gmatch(one .. " ", "(.-[,:;%.!%?])%s+") do
				if part ~= "" and #part + #bit > PIECE then take(part) part = "" end
				part = if part == "" then bit else part .. " " .. bit
			end
			if part ~= "" then take(part) end
		end
		if now_ ~= "" then table.insert(out, now_) end
		return if #out > 0 then out else { words }
	end
	M.pieces = pieces
	local function next_piece(n: any)
		local e = n.list[n.i]
		n.piece += 1
		local s = math.max(1.2, e.s * #n.parts[n.piece] / n.letters)
		n.until_ -= s
		subtitle(n.parts[n.piece], s, n.heard)
	end
	-- Words that stay while something else is waited for: the last piece of e. nil: away with them.
	function M.show(e: any, s: number?)
		if not e then pcall(vise.subtitle.clear) return end
		local parts = pieces(e.words)
		if e.mute or not Options.voices or M.subtitles() then pcall(vise.subtitle.show, parts[#parts], math.floor((s or 5) * 1000)) end
	end
	local function ears()
		local ok, x, y, z = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
		local ok_r, _, _, h = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
		if ok and ok_r then pcall(vise.audio.listener, x, y, z, h) end
	end
	local function gesture(e: any)
		local g = GESTURES[e.sex]
		-- waving is made for people who stand: it would pull somebody out of a chair
		if g and not (api.guest_sits and api.guest_sits(e.h)) then require("camp_life_clips").play(e.h, g[1], g[math.random(2, #g)], { upper_body = true, secondary = true, blend_in = 0.3, blend_out = 0.4 }) end
	end
	local function sound(h: string, name: string): number?
		local x, y, z = api.pos(h)
		local ok, got = pcall(vise.audio.play_at, DIR .. name .. ".opus", x, y, z + 0.65, { near = 3, far = 35, volume = 1.4 * Options.volume })
		return if ok and type(got) == "number" then got else nil
	end
	local function start(n: any)
		local e = n.list[n.i]
		ears()
		local id = nil
		if not e.mute and Options.voices then
			local got = sound(e.h, e.name)
			if got then id, silent = got, 0
			else
				if e.guest then silent += 1 end
				if not mouth_failed then mouth_failed = true log("no voice: " .. e.name .. " does not play") end
			end
		end
		n.parts, n.piece, n.letters, n.heard = pieces(e.words), 0, 0, id ~= nil
		for _, p in n.parts do n.letters += #p end
		n.id, n.h, n.t, n.wave, n.until_ = id, e.h, e.s + GAP_S, 0, e.s + GAP_S
		n.cuts, n.cut = if id and type(CUTS[e.name]) == "string" then string.split(CUTS[e.name], " ") else nil, 1
		next_piece(n)
		log("says " .. e.name)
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
		for _ = 1, 4 do M.stop() end -- whoever was interrupted may have begun something else at that moment
		start({ list = list, i = 1, done = done })
		return list[1].s
	end
	-- On to the next line at once, or to the end: all of it counts as said.
	function M.skip()
		if not now then return end
		if now.id then pcall(vise.audio.stop, now.id) end
		now.t = 0
	end
	-- What is being said is said to its end, but no more of it.
	function M.enough() if now then now.enough = true end end
	function M.busy(): boolean return now ~= nil end
	function M.who(): string? return if now then now.h else nil end -- who is speaking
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
		if n.piece < #n.parts and n.t <= n.until_ then next_piece(n) end
		if n.cuts and n.cuts[n.cut] and n.list[n.i].s + GAP_S - n.t >= tonumber(n.cuts[n.cut]) then -- a long one comes in parts
			n.cut += 1
			n.id = sound(n.h, n.list[n.i].name .. "-" .. n.cut) or n.id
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
