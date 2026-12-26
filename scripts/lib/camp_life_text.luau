-- Immersive Camping: English by default, German only when the game's language is German.
-- tr("German text") is the text to show, tr.german() says which of the two it is, tr.far(metres) is a distance to show. Format strings go through it before string.format.
local EN = require("camp_life_en")

local german: boolean? = nil -- kept once the game has answered; until then English, and asked again
local function is_german(): boolean
	if german == nil then
		local ok, r = pcall(vise.native.call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
		if ok and type(r) == "number" and r ~= 0 then german = r % 0x100000000 == vise.joaat("de") % 0x100000000 end
	end
	return german == true
end

-- Units: German has kilometres and Celsius; English has what the game is set to.
local function asks(name: string): boolean
	local ok, r = pcall(vise.native.call, name, "->b")
	return ok and r == true
end
local function metric(): boolean return is_german() or asks("MISC::SHOULD_USE_METRIC_MEASUREMENTS") end
local function far(d: number): string -- how far away something is
	if metric() then
		if d < 950 then return string.format("%d m", math.floor(d / 10 + 0.5) * 10) end
		local km = string.format("%.1f km", d / 1000)
		return if is_german() then (string.gsub(km, "%.", ",")) else km
	end
	local ft = d * 3.28084
	return if ft < 1000 then string.format("%d ft", math.floor(ft / 50 + 0.5) * 50) else string.format("%.1f mi", d / 1609.344)
end

return setmetatable({ german = is_german, metric = metric, far = far, celsius = function(): boolean return is_german() or asks("MISC::_SHOULD_USE_METRIC_TEMPERATURE") end }, { __call = function(_: any, text: string): string
	if is_german() then return text end
	return EN[text] or text
end })
