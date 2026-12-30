-- Immersive Camping: where the mod's data is kept. In the story save, so that it goes back with it (vise.gameui.save_get and save_set). Some
-- launchers and older versions of VISE have no way into the story saves; then nothing at all could be bought or kept, and the catalogue only
-- said "load a save first". There the data goes into vise.storage instead: one set for all saves. As soon as VISE gets at the saves again,
-- the next one without data of its own takes it over.
local KEY, WAIT_S, OWN = "own_save_", 12, -1 -- so long VISE may take after the start; the number of the save when it is ours

return function(api: any): any
	local M: any = {}
	local own, waited, told = false, 0, false
	local moved: { [string]: boolean } = {} -- was taken over from the storage, and is not in a story save yet
	local function ask(name: string): (any, any, any)
		local g = vise.gameui :: any
		if type(g) ~= "table" or type(g.save_get) ~= "function" then return false, "this version of VISE can't" end
		local ok, gen, text, why = pcall(g.save_get, name)
		if not ok then return false, tostring(gen) end
		return gen, text, why
	end
	-- The number of the save that is loaded, and the text kept under that name; false and why as long as there is none.
	function M.get(name: string): (any, any, any)
		local gen, text, why = ask(name)
		if type(gen) == "number" then
			if own then own = false api.log("the story saves can be reached again") end
			if text == nil and why ~= "not_read" then
				local mine = vise.storage.get(KEY .. name)
				if type(mine) == "string" then moved[name] = true return gen, mine end
			end
			return gen, text, why
		end
		if own then return OWN, vise.storage.get(KEY .. name) end
		return false, text
	end
	function M.set(name: string, gen: number, text: string): (any, any)
		if own or gen == OWN then
			if not own then return false, "not_found" end -- it was ours a moment ago, and is read anew first
			vise.storage.set(KEY .. name, text)
			return true
		end
		local ok, why = (vise.gameui :: any).save_set(name, gen, text)
		if ok and moved[name] then moved[name] = nil vise.storage.set(KEY .. name, nil) end
		return ok, why
	end
	-- Asked twice a second, once the player is there.
	function M.tick(dt: number, name: string)
		if own then return end
		local gen, why = ask(name)
		if type(gen) == "number" then waited = 0 return end
		waited += dt
		if waited < WAIT_S then return end
		own = true
		api.log("no way into the story saves (" .. tostring(why) .. "): camps and campers are kept in the mod's own file, the same for every save")
	end
	function M.own(): boolean return own end
	function M.tell() -- once, when it matters: something is about to be bought
		if not own or told then return end
		told = true
		api.tell("VISE kommt hier nicht an die Spielstände: Camper und Camp gelten für alle Spielstände.", 7)
	end
	return M
end
