-- Immersive Camping: the sky, for the app on the phone: when the sun rises and sets, and the weather of the next hours as the game has
-- planned it. It is only read, and only while the app is open.
-- The game's weathers: { words, sign by day, sign by night, wet }. The names are the ones VISE found loaded.
local WEATHER: { [string]: any } = {
	extrasunny = { "Sonnig", "w_sun", "w_moon" }, sunny = { "Sonnig", "w_sun", "w_moon" }, sun = { "Sonnig", "w_sun", "w_moon" }, clear = { "Klar", "w_sun", "w_moon" },
	clouds = { "Wolkig", "w_sun_cloud", "w_moon_cloud" }, cloudy = { "Wolkig", "w_sun_cloud", "w_moon_cloud" }, overcast = { "Bedeckt", "w_cloud", "w_cloud" },
	drizzle = { "Nieselregen", "w_rain", "w_rain", true }, rain = { "Regen", "w_rain", "w_rain", true }, hail = { "Hagel", "w_rain", "w_rain", true },
	thunder = { "Gewitter", "w_storm", "w_storm", true }, thunderstorm = { "Gewitter", "w_storm", "w_storm", true }, hurricane = { "Hurrikan", "w_storm", "w_storm", true },
	wind = { "Windig", "w_wind", "w_wind" }, fog = { "Nebel", "w_fog", "w_fog" }, foggy = { "Nebel", "w_fog", "w_fog" }, misty = { "Dunst", "w_fog", "w_fog" }, smog = { "Dunst", "w_fog", "w_fog" },
	snow = { "Schnee", "w_cloud", "w_cloud", true },
}
local HOURS = { 0, 2, 4, 6, 8, 10, 12 } -- how far ahead it looks
local EVERY_S = 5

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local by_hash: { [number]: any } = {}
	for name, w in WEATHER do by_hash[vise.joaat(string.upper(name))] = w end
	local list: { any }, sun: any, t = {}, nil, 0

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
	local function plan(ahead: number, hour: number): any
		local b = {}
		for i = 1, 5 do b[i] = buffer.create(16) end
		if not pcall(api.N, "MISC::_GET_WEATHER_FORECAST", "f32,buf,buf,buf,buf,buf,b->", ahead, b[1], b[2], b[3], b[4], b[5], not tr.celsius()) then return nil end
		local first, second, share = buffer.readu32(b[1], 0), buffer.readu32(b[2], 0), buffer.readf32(b[3], 0)
		if first == 0 and second == 0 then return nil end
		local now = if share == share and share > 0.5 then second else first
		local a, c = buffer.readf32(b[4], 0), buffer.readf32(b[5], 0)
		local temp = if share == share and share >= 0 and share <= 1 then a + (c - a) * share else a
		local w = by_hash[now]
		if not w then -- one without a name here: at least whether it rains
			local rain = api.try("MISC::_GET_RAINFALL_FORECAST_IN_HOURS", "f32->f32", ahead)
			w = if type(rain) == "number" and rain > 0.1 then WEATHER.rain else { "Wechselhaft", "w_sun_cloud", "w_moon_cloud" }
		end
		local h = (hour + ahead) % 24
		return { hour = math.floor(h), words = w[1], sign = if M.dark(h) then w[3] else w[2], wet = w[4] == true, temp = if temp == temp and temp > -40 and temp < 130 then math.floor(temp + 0.5) else nil, ahead = ahead }
	end
	function M.dark(hour: number): boolean
		return if sun then hour < sun.up or hour >= sun.down else hour < 6 or hour >= 20
	end
	function M.sun(): any return sun end -- { up, down } in hours, or nil
	function M.hours(): { any } return list end -- { hour, words, sign, wet, temp, ahead }, now first; empty while the game doesn't tell
	-- Which picture of the sky fits.
	function M.scene(hour: number): string
		local up, down = if sun then sun.up else 6.5, if sun then sun.down else 19.5
		if hour >= up - 0.7 and hour < up + 1.5 then return "morning" end
		if hour >= down - 1.5 and hour < down + 0.7 then return "evening" end
		return if M.dark(hour) then "night" else "day"
	end
	-- What the night brings, in a line.
	function M.night(): string?
		local wet: any, cold: number? = nil, nil
		for _, one in list do
			if M.dark(one.hour) then
				wet = wet or if one.wet then one else nil
				if one.temp then cold = math.min(cold or 999, one.temp) end
			end
		end
		if #list == 0 then return nil end
		if wet then
			if wet.ahead == 0 then return tr(wet.words) .. tr(", und es ist Nacht.") end
			if tr.german() then return string.format("%s gegen %d Uhr.", wet.words, wet.hour) end
			return string.format("%s around %d %s.", tr(wet.words), (wet.hour + 11) % 12 + 1, if wet.hour % 24 < 12 then "AM" else "PM")
		end
		return if cold then string.format(tr("Trockene Nacht, bis %d°."), cold) else tr("Trockene Nacht.")
	end
	function M.update(dt: number, again: boolean?)
		t -= dt
		if t > 0 and not again then return end
		t = EVERY_S
		local up, down = api.try("CLOCK::_GET_SUNRISE_TIME", "->f32"), api.try("CLOCK::_GET_SUNSET_TIME", "->f32")
		sun = if type(up) == "number" and type(down) == "number" and up > 2 and up < 12 and down > 14 and down < 24 then { up = up, down = down } else nil
		if not may_ask() then t = 1 return end
		local hour = (api.hour() or 0) + (api.try("CLOCK::GET_CLOCK_MINUTES", "->i32") or 0) / 60
		list = {}
		for _, ahead in HOURS do
			local one = plan(ahead, hour)
			if one then table.insert(list, one) end
		end
		if trusted then vise.storage.set("sky_asked", 9) end
	end
	return M
end
