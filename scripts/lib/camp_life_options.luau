-- Immersive Camping: what the player may switch off in the settings of the program that runs the game. So far that is PengVIn
-- (../../pengvin); anywhere else nobody answers, and everything stays as it is written here.
-- "camp_life:options" asks, "camp_life:options_say" answers at once and comes again whenever something is changed.
local O = {
	workshop = true, -- its things and its page in the catalogue; what is fitted to a camper stays, and it stays bought
	visitors = true,
	often = 1, -- how fast the time between two visits runs
	campers = true, -- these four are visitors
	animals = true,
	passers = true,
	rangers = true, -- the police too
	voices = true,
	volume = 1,
}
local M = { now = O }
local WORKSHOP = 15 -- its number among the extensions (camp_life_furniture)
-- An extension the player does without: it is not offered and its things are not put up. Nothing of it is forgotten.
function M.hides(ext: number?): boolean return ext == WORKSHOP and not O.workshop end
vise.events.on("camp_life:options_say", function(p: any)
	if type(p) ~= "table" then return end
	for name, was in O :: any do if type(p[name]) == type(was) then (O :: any)[name] = p[name] end end
end)
pcall(vise.events.emit, "camp_life:options", {})
return M
