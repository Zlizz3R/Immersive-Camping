-- Immersive Camping: the sky, for the app on the phone: when the sun rises and sets, the weather there is now, and the weather of the next
-- 24 hours as the game has planned it. It is only read, and only while the app is open. Nothing here is guessed.
-- The game has 168 kinds of weather, and their names are nowhere to be found: it only hands out numbers. But its own phone shows
-- words for them, and asks for those with _GET_WEATHER_NAME (a text label: its number is the lower half). So does this.
--
-- What the words mean: { a sign by day, by night, wet, the picture of the sky, parts of words in the languages of the game }. The first that fits counts.
local KINDS: { any } = {
	{ "w_storm", "w_storm", true, "overcast", { "gewitter", "thunder", "blitz", "lightning", "hurri", "hurac", "ouragan", "orkan", "storm", "sturm", "stürm", "torment", "orage", "tempor", "tempest", "trovo" } },
	{ "w_snow", "w_snow", true, "overcast", { "schnee", "snow", "neige", "nieve", "nevic" } },
	{ "w_rain", "w_rain", true, "overcast", { "regen", "rain", "schauer", "shower", "niesel", "drizzle", "hagel", "hail", "pluie", "averse", "bruine", "lluv", "lloviz", "granizo", "chuv", "piogg", "grandin" } },
	{ "w_fog", "w_fog", false, "fog", { "nebel", "neblig", "fog", "mist", "dunst", "haz", "smog", "brum", "brouillard", "niebl", "neblina", "nebbia", "foschia", "calima" } },
	{ "w_sun_cloud", "w_moon_cloud", false, "clouds", { "teils", "quellwolk", "wechselhaft", "teilweise", "leicht bew", "heiter", "vereinzelt", "partly", "partial", "few cloud", "scattered", "mostly sunny", "mostly clear", "parcial", "partiel", "clairci", "peu nuag", "poco nuv" } },
	{ "w_cloud", "w_cloud", false, "overcast", { "bedeckt", "stark bew", "trüb", "overcast", "mostly cloudy", "gloom", "couvert", "cubierto", "coperto", "encoberto" } },
	{ "w_wind", "w_wind", false, "clouds", { "wind", "böig", "breez", "gust", "venteux", "viento", "ventos" } },
	{ "w_sun_cloud", "w_moon_cloud", false, "clouds", { "wolk", "wölk", "cloud", "nuag", "nubl", "nubos", "nuvol" } },
	{ "w_sun", "w_moon", false, "clear", { "sonn", "sun", "klar", "clear", "heiß", "hot", "fair", "soleil", "clair", "despej", "soleado", "seren", "limpo", "ensolar", "dégagé" } },
}
-- For a game that has no words for one: the names of the weathers VISE knows.
local NAMES: { [string]: string } = {
	extrasunny = "Sonnig", sunny = "Sonnig", sun = "Sonnig", clear = "Klar", clouds = "Wolkig", cloudy = "Wolkig", overcast = "Bedeckt", drizzle = "Nieselregen", rain = "Regen", hail = "Hagel",
	thunder = "Gewitter", thunderstorm = "Gewitter", hurricane = "Hurrikan", wind = "Windig", fog = "Nebel", foggy = "Nebel", misty = "Dunst", smog = "Dunst", snow = "Schnee",
}
-- The words of the game's phone are often not loaded, only their labels are known. So what these mean was looked at in the sky, on 29 December 2026:
-- the lower half of the label = { by day, by night, which of the KINDS }. A plan of 50 days has no others.
local LABELS: { [number]: any } = {
	[0x0AB7FD04] = { "Sonnig", "Klar", 9 }, [0x3B2C1910] = { "Sonnig", "Klar", 9 },
	[0x350A4AAF] = { "Teils bewölkt", "Teils bewölkt", 5 }, [0x2F022C58] = { "Teils bewölkt", "Teils bewölkt", 5 },
	[0xD1C46E7D] = { "Wolkig", "Wolkig", 6 }, [0x4EDCC0D5] = { "Bedeckt", "Bedeckt", 6 },
}
-- What the game itself calls them, and what the app says: am_<this>, alone or with the season behind it. Two words: by day, by night.
local OWN: { [string]: string } = {
	clear = "Sonnig|Klar", clear_cool = "Sonnig|Klar", sunny = "Sonnig|Klar", highpressure = "Sonnig|Klar", highpressure_cool = "Sonnig|Klar",
	clouds = "Teils bewölkt", scattered_clouds = "Teils bewölkt", convection = "Quellwolken", mixed = "Wechselhaft", mixed_heavy = "Wechselhaft",
	overcast = "Bedeckt", overcast_bright = "Bedeckt", overcast_light = "Bedeckt", haze = "Dunst", haze_cool = "Dunst", veryhaze = "Dichter Dunst",
	misty = "Neblig", patchymist = "Nebelfelder", fog = "Nebel", seafog = "Seenebel", veryfoggy = "Dichter Nebel",
	drizzle = "Nieselregen", rain = "Regen", heavyrain = "Starker Regen", shower = "Schauer", shower_clear = "Sonne und Schauer", shower_mixed = "Schauer", shower_mixedh = "Kräftige Schauer",
	shower_thick = "Schauer", shower_thin = "Leichte Schauer", heavyshowera = "Kräftige Schauer", heavyshowerb = "Kräftige Schauer",
	thunder = "Gewitter", thunder_lightning = "Gewitter", thunder_storm = "Schweres Gewitter", thunder_thick = "Gewitter", tropical_storm = "Tropensturm", hurricane = "Hurrikan",
}
local SEASONS = { "", "_sp", "_su", "_au", "_w" }
local AHEAD = 24 -- hours
local EVERY_S = 5
local WET = 0.1 -- that much rain counts

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local by_hash: { [number]: string } = {}
	for name, words in OWN do for _, season in SEASONS do by_hash[vise.joaat("am_" .. name .. season) % 0x100000000] = words end end
	for name, words in NAMES do by_hash[vise.joaat(string.upper(name)) % 0x100000000] = words end
	local list: { any }, spans: { any }, sun: any, now: any, t = {}, {}, nil, nil, 0
	local off_plan = false -- the weather is another one than planned, as in some missions

	-- Nobody has asked the game for its plan before. Should that ever end the game, it is not asked a third time: the word that it
	-- is about to be asked is written down first, a second earlier, and taken back when the answer is there.
	local trusted, announced = false, false
	local function may_ask(): boolean
		if trusted then return true end
		local n = tonumber(vise.storage.get("sky_asked")) or 0 -- 9: it answered; else how often it was asked and never did
		if n == 9 or announced then trusted = true return true end
		if n >= 2 then return false end
		vise.storage.set("sky_asked", n + 1)
		announced = true
		return false
	end
	function M.rest() -- closed again before it was asked
		if not announced or trusted then return end
		announced = false
		vise.storage.set("sky_asked", math.max(0, (tonumber(vise.storage.get("sky_asked")) or 1) - 1))
	end

	-- ---- words and signs for a weather -------------------------------------------------------------------------------------------------

	local out = buffer.create(256)
	local kept: { [number]: any } = {} -- a word costs the game two questions: each is asked once
	local function game_label(hash: number, dark: boolean): number?
		local label = api.try(if dark then "MISC::_GET_WEATHER_NAME_AT_NIGHT" else "MISC::_GET_WEATHER_NAME", "u32->u64", hash)
		local n = if type(label) == "string" then tonumber(string.sub(label, -8), 16) elseif type(label) == "number" then label % 0x100000000 else nil
		return if n ~= 0 then n else nil
	end
	local function game_words(hash: number, dark: boolean): string?
		local n = game_label(hash, dark)
		if not n then return nil end
		local ok, len = pcall(api.N, "VISE::_GET_TEXT_LABEL", "u32,buf,i32->i32", n, out, 256)
		if not ok or type(len) ~= "number" or len < 2 or len > 60 then return nil end
		local text = string.gsub(string.gsub(buffer.readstring(out, 0, len), "~[^~]*~", ""), "^%s*(.-)%s*$", "%1")
		if text == "" or string.find(text, "[\xC6-\xFF]") then return nil end -- letters this app does not have
		return text
	end
	-- { words, kind }; the kind is nil when the words say nothing about the sky.
	local function describe(hash: number, dark: boolean): any
		local key = hash * 2 + (if dark then 1 else 0)
		local one = kept[key]
		if one then return one end
		one = { words = game_words(hash, dark) or game_words(hash, not dark), kind = nil }
		local own = if one.words then nil else by_hash[hash]
		if own then
			local day, night = string.match(own, "^(.-)|(.*)$")
			one.words, one.ours = if day and night then (if dark then night else day) else own, true
		end
		local known = LABELS[game_label(hash, dark) or 0]
		if not one.words and known then
			one.words, one.kind, one.ours = known[if dark then 2 else 1], KINDS[known[3]], true
			kept[key] = one
		elseif one.words then
			local low = string.gsub(string.lower(one.words), "\xC3[\x80-\x9E]", function(c: string): string return "\xC3" .. string.char(string.byte(c, 2) + 32) end)
			for _, k in KINDS do
				for _, part in k[5] do if string.find(low, part, 1, true) then one.kind = k break end end
				if one.kind then break end
			end
			kept[key] = one
		end
		return one
	end
	-- How it looks at that hour. rain: how much of it the game says there will be, or nil.
	local function looks(hash: number, hour: number, rain: number?): any
		local dark = M.dark(hour)
		local about = describe(hash, dark)
		local k, wet = about.kind, rain ~= nil and rain > WET
		if not k then k = if wet then KINDS[3] else { "w_sun_cloud", "w_moon_cloud", false, "clouds" } end -- without words: at least whether it rains
		if about.ours and wet and not (k and k[3]) then
			return { words = tr(if (rain or 0) > 0.5 then "Starker Regen" elseif (rain or 0) < 0.25 then "Leichter Regen" else "Regen"), sign = "w_rain", wet = true, sky = "overcast" }
		end
		local words = about.words or if rain == nil then "Keine Angabe" elseif wet then "Regen" else "Trocken"
		return { words = tr(words), sign = if dark then k[2] else k[1], wet = wet or k[3], sky = k[4] }
	end
	local function good(temp: number): number? return if temp == temp and temp > -40 and temp < 130 then temp else nil end
	local function between(a: number, b: number, share: number): number? return good(a + (b - a) * (if share == share then math.clamp(share, 0, 1) else 0)) end

	-- ---- what the game says --------------------------------------------------------------------------------------------------------------

	local b = {}
	for i = 1, 5 do b[i] = buffer.create(16) end
	local function clean() for _, one in b do buffer.fill(one, 0, 0) end end
	-- The weather there really is, the way the game's own phone asks for it.
	local function current(hour: number): any
		clean()
		if not pcall(api.N, "MISC::GET_CURR_WEATHER_STATE", "buf,buf,buf->", b[1], b[2], b[3]) then return nil end
		local first, second, share = buffer.readu32(b[1], 0), buffer.readu32(b[2], 0), buffer.readf32(b[3], 0)
		if first == 0 and second == 0 then return nil end
		if first == 0 or second == 0 then first = math.max(first, second) second = first end
		local rain = api.try("MISC::GET_RAIN_LEVEL", "->f32")
		local one = looks(if share == share and share > 0.5 then second else first, hour, if type(rain) == "number" then rain else nil)
		local t1, t2 = api.try("MISC::_GET_WEATHER_TYPE_TEMPERATURE", "u32,b->f32", first, not tr.celsius()), api.try("MISC::_GET_WEATHER_TYPE_TEMPERATURE", "u32,b->f32", second, not tr.celsius())
		if type(t1) == "number" and type(t2) == "number" then one.warm = between(t1, t2, share) end
		local wind = api.try("MISC::GET_WIND_SPEED", "->f32") -- metres a second
		if type(wind) == "number" and wind >= 0 and wind < 120 then one.wind = wind end
		one.first, one.second = first, second
		return one
	end
	local function plan(ahead: number, hour: number): any
		clean()
		if not pcall(api.N, "MISC::_GET_WEATHER_FORECAST", "f32,buf,buf,buf,buf,buf,b->", ahead, b[1], b[2], b[3], b[4], b[5], not tr.celsius()) then return nil end
		local first, second, share = buffer.readu32(b[1], 0), buffer.readu32(b[2], 0), buffer.readf32(b[3], 0)
		if first == 0 and second == 0 then return nil end
		if first == 0 or second == 0 then first = math.max(first, second) second = first end
		local warm = between(buffer.readf32(b[4], 0), buffer.readf32(b[5], 0), share)
		local rain = api.try("MISC::_GET_RAINFALL_FORECAST_IN_HOURS", "f32->f32", ahead)
		local one = looks(if share == share and share > 0.5 then second else first, (hour + ahead) % 24, if type(rain) == "number" then rain else nil)
		one.warm, one.first, one.second = warm, first, second
		return one
	end
	local function stamp(one: any, hour: number, ahead: number): any
		one.hour, one.ahead, one.temp = math.floor((hour + ahead) % 24 + 0.001) % 24, ahead, if one.warm then math.floor(one.warm + 0.5) else nil
		return one
	end

	-- ---- for the pages -------------------------------------------------------------------------------------------------------------------

	function M.dark(hour: number): boolean
		return if sun then hour < sun.up or hour >= sun.down else hour < 6 or hour >= 20
	end
	function M.sun(): any return sun end -- { up, down } in hours, or nil
	function M.now(): any return now or list[1] end -- { words, sign, wet, sky, temp, wind }; nil while the game doesn't tell
	function M.hours(): { any } return list end -- { hour, words, sign, wet, sky, temp, ahead }: now, then every full hour; empty while the game doesn't tell
	function M.spans(): { any } return spans end -- the same, hours alike put together: { from, to, ahead, words, sign, wet, temp (when it begins) }
	function M.off_plan(): boolean return off_plan end
	function M.oclock(hour: number): string
		return if tr.german() then string.format("%d Uhr", hour % 24) else string.format("%d %s", (hour + 11) % 12 + 1, if hour % 24 < 12 then "AM" else "PM")
	end
	-- Which picture of the sky fits.
	function M.scene(hour: number): string
		local up, down = if sun then sun.up else 6.5, if sun then sun.down else 19.5
		if hour >= up - 0.7 and hour < up + 1.5 then return "morning" end
		if hour >= down - 1.5 and hour < down + 0.7 then return "evening" end
		return if M.dark(hour) then "night" else "day"
	end
	-- What the coming night brings (or what is left of this one), in a line.
	function M.night(): string?
		local wet: any, cold: number?, in_it = nil, nil, false
		for _, one in list do
			if M.dark(one.hour) then
				in_it = true
				wet = wet or if one.wet then one else nil
				if one.temp then cold = math.min(cold or 999, one.temp) end
			elseif in_it then break end
		end
		if #list == 0 then return nil end
		if wet then
			if wet.ahead == 0 then return wet.words .. tr(", und es ist Nacht.") end
			return string.format(tr("%s gegen %s."), wet.words, M.oclock(wet.hour))
		end
		return if cold then string.format(tr("Trockene Nacht, bis %d°."), cold) else tr("Trockene Nacht.")
	end
	-- The one thing you want to know before you put up a camp: when it starts to rain, or when it stops.
	function M.outlook(): string?
		if #list < 2 or off_plan then return nil end
		local first = list[1]
		for i = 2, #list do
			local one = list[i]
			if one.wet ~= first.wet then
				if first.wet then return string.format(tr("Trocken ab etwa %s."), M.oclock(one.hour)) end
				return string.format(tr("%s ab etwa %s."), one.words, M.oclock(one.hour))
			end
		end
		return tr(if first.wet then "Die nächsten 24 Stunden bleibt es nass." else "Die nächsten 24 Stunden bleibt es trocken.")
	end
	local function put_together()
		spans = {}
		for i, one in list do
			local last = spans[#spans]
			if not (last and last.words == one.words and last.sign == one.sign) then
				table.insert(spans, { from = one.hour, ahead = one.ahead, words = one.words, sign = one.sign, wet = one.wet, temp = one.temp })
				if last then last.to = one.hour end
			end
			if i == #list then spans[#spans].to = one.hour end
		end
	end
	function M.update(dt: number, again: boolean?)
		t -= dt
		if t > 0 and not again then return end
		t = EVERY_S
		local up, down = api.try("CLOCK::_GET_SUNRISE_TIME", "->f32"), api.try("CLOCK::_GET_SUNSET_TIME", "->f32")
		sun = if type(up) == "number" and type(down) == "number" and up > 2 and up < 12 and down > 14 and down < 24 then { up = up, down = down } else nil
		local hour = (api.hour() or 0) + (api.try("CLOCK::GET_CLOCK_MINUTES", "->i32") or 0) / 60
		now = current(hour)
		if now then stamp(now, hour, 0) end
		if not may_ask() then t = 1 return end
		list, off_plan = {}, false
		local first = plan(0, hour)
		if first then
			-- a mission can hold another weather than the planned one: what you see out of the window is right
			if now then off_plan = first.first ~= now.first and first.second ~= now.second and first.first ~= now.second and first.second ~= now.first and first.words ~= now.words end
			table.insert(list, now or stamp(first, hour, 0))
			for i = 1, AHEAD do
				local ahead = i - hour % 1
				local one = plan(ahead, hour)
				if one then table.insert(list, stamp(one, hour, ahead)) end
			end
		end
		put_together()
		if trusted then vise.storage.set("sky_asked", 9) end
	end
	return M
end
