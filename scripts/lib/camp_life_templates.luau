-- Immersive Camping: camp templates. Every camper model has its standard camp (in the story save) and up to eight templates
-- ("save as"). Templates are in vise.storage, not in the save: they hold only places, no property. What you have not
-- bought is left out when a camp is built. They are written as short as the camps in the save: an entry of the storage may
-- hold 1024 values, and as lists the third template of a full camp was too much for it.
local Pack = require("camp_life_pack")
local FURN = require("camp_life_furniture").FURN
local NAMES = { "Strand", "Wald", "See", "Berge", "Party", "Angeln", "Kurzer Halt", "Winter" }

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}
	local show = api.show

	local function all(model: string): any
		local t, out = vise.storage.get("camps_" .. model), {}
		if type(t) == "table" then
			for n, one in t do out[n] = if type(one) == "string" then Pack.read(one, FURN) else one end -- lists: up to version 34
		end
		return out
	end
	-- The template the camp of this model is built from now; nil: the standard camp.
	function M.name(model: string): string?
		local n = vise.storage.get("camp_now_" .. model)
		return if type(n) == "string" and all(model)[n] then n else nil
	end
	function M.now(model: string): any
		local n = M.name(model)
		return if n then all(model)[n] else nil
	end
	local function use(model: string, name: string?) vise.storage.set("camp_now_" .. model, name) end
	local function write(model: string, name: string, list: any): boolean
		local t = all(model)
		t[name] = list
		for k, v in t do t[k] = Pack.write(v) end
		if vise.storage.set("camps_" .. model, if next(t) then t else nil) then return true end
		api.tell("Das ließ sich nicht speichern.")
		return false
	end
	-- Every template of the model, to add a new extension to it.
	function M.each(model: string, fn: (any) -> ())
		for k, v in all(model) do fn(v) write(model, k, v) end
	end
	-- list: the camp as it stands; standard(list): keeps it as the standard camp; done: after saving
	function M.save(model: string, list: any, standard: (any) -> boolean, done: () -> ())
		local n = M.name(model)
		if not (if n then write(model, n, list) else standard(list)) then return end
		api.log("camp saved as " .. (n or "standard"))
		done()
	end
	function M.save_as(model: string, list: any, standard: (any) -> boolean, done: () -> ())
		local rows: { any }, t = {}, all(model)
		if M.name(model) then table.insert(rows, { "Standard (überschreiben)", function()
			if standard(list) then use(model, nil) done() end
		end }) end
		for _, n in NAMES do table.insert(rows, { if t[n] then string.format(tr("%s (überschreiben)"), tr(n)) else n, function()
			if not write(model, n, list) then return end
			use(model, n)
			api.log("camp saved as " .. n)
			done()
		end }) end
		show(rows)
	end
	function M.delete_menu(model: string)
		local rows, t = {}, all(model)
		for _, n in NAMES do if t[n] then table.insert(rows, { string.format(tr("Löschen: %s"), tr(n)), function()
			if M.name(model) == n then use(model, nil) end
			write(model, n, nil)
		end }) end end
		table.insert(rows, { "Zurück", function() end })
		show(rows)
	end
	function M.any(model: string): boolean return next(all(model)) ~= nil end
	-- Building a camp: straight away while there are no templates, else you choose.
	function M.build(model: string, build: () -> ())
		if not M.any(model) then use(model, nil) build() return end
		local rows: { any }, t = { { "Standard", function() use(model, nil) build() end } }, all(model)
		for _, n in NAMES do if t[n] then table.insert(rows, { n, function() use(model, n) build() end }) end end
		show(rows)
	end
	return M
end
