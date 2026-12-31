-- Immersive Camping: camp templates. Every camper model has its standard camp (in the story save) and up to eight templates
-- ("save as"). Templates are in vise.storage, not in the save: they hold only places, no property. What you have not
-- bought is left out when a camp is built. They are written as short as the camps in the save: an entry of the storage may
-- hold 1024 values, and as lists the third template of a full camp was too much for it.
-- Beside them there are seven ready-made camps (camp_life_setups), the same for every camper: "setup:<key>" where a template has its
-- name. Rearranged and saved, yours is kept under that name and counts, until you put it back.
local SETUP = "setup:"
local Pack = require("camp_life_pack")
local Furniture = require("camp_life_furniture")
local FURN, CAMPS, EXT = Furniture.FURN, Furniture.CAMPS, Furniture.EXT
local Setups = require("camp_life_setups")
local Options = require("camp_life_options")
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
		return if type(n) == "string" and (all(model)[n] or M.setup(model, n)) then n else nil
	end
	function M.setup(model: string, name: string): any -- as it was made
		return if string.sub(name, 1, #SETUP) == SETUP and CAMPS[model] then Setups.camp(string.sub(name, #SETUP + 1), CAMPS[model]) else nil
	end
	function M.now(model: string): any
		local n = M.name(model)
		return if n then all(model)[n] or M.setup(model, n) else nil
	end
	function M.label(model: string): string -- for the screen
		local n = M.name(model)
		for _, s in Setups.SETUPS do if n == SETUP .. s.key then return s.name end end
		return n or "Standard"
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
		show(rows, "Speichern als")
	end
	function M.delete_menu(model: string)
		local rows, t = {}, all(model)
		for _, n in NAMES do if t[n] then table.insert(rows, { string.format(tr("Löschen: %s"), tr(n)), function()
			if M.name(model) == n then use(model, nil) end
			write(model, n, nil)
		end }) end end
		table.insert(rows, { "Zurück", function() end })
		show(rows, "Vorlage löschen")
	end
	function M.any(model: string): boolean
		for n in all(model) do if string.sub(n, 1, #SETUP) ~= SETUP then return true end end
		return false
	end
	-- What a setup has that you have not bought, or switched off: said once, since it is left out.
	local function lacks(list: any)
		local names, seen = {}, {}
		for _, e in list do
			local ext = (FURN[e[1]] :: any).ext
			if ext and not seen[ext] and not Options.hides(ext) and not api.owned(e[1]) then seen[ext] = true table.insert(names, tr(EXT[ext].name)) end
		end
		if #names > 0 then api.tell(string.format(tr("Dafür fehlt dir noch aus dem Campingkatalog: %s."), table.concat(names, ", ")), 9) end
	end
	-- What there is to choose from, with pictures: the standard camp, the seven, and your own ones. left: on that side the camp stands. build: puts it up, or anew.
	local PICTURES = { standard = 0, beach = 1, fishing = 2, party = 3, city = 4, wild = 5, family = 6, calm = 7 } -- on camp_life_camps_<camper>.jpg, two in a row
	local WORDS = {
		standard = "Das Camp, das zu deinem Camper gehört. Von allem etwas dabei.",
		beach = "Liegen, Sonnenschirme und ein Strandfeuer. Fehlt nur noch das Meer.",
		fishing = "Ruten im Ständer, Stühle am Feuer und das Zelt daneben. Für alle, die früh aufstehen.",
		party = "Großes Feuer, Gitarre, Verstärker und genug Bier. Die Nachbarn sollten weit weg sein.",
		city = "Schmal gebaut, das passt auch auf einen Parkplatz. Tisch, Schirm und zwei Stühle.",
		wild = "Baumstämme statt Stühle und dazu das große Zelt. Hier draußen hört dich niemand schnarchen.",
		family = "Picknicktisch unter dem Pavillon und zwei Zelte. Hier ist Platz für alle.",
		calm = "Schaukelstühle, Yogamatte und Fackeln. Ein Camp zum Durchatmen.",
	}
	local ROLE: { [number]: string } = { [1] = "fire", [2] = "fire", [3] = "fire", [4] = "fire", [16] = "tent", [17] = "tent", [18] = "roof", [19] = "roof", [58] = "roof" }
	for f = 5, 11 do ROLE[f] = "seat" end
	-- What of a camp is to be seen from above: { x, y, wide, deep, turned, what }.
	local function drawing(list: { any }): { any }
		local out = {}
		for _, e in list do
			local d: any = FURN[e[1]]
			if d.wall or d.gone or (e[5] or 0) > 0 or not api.owned(e[1]) then continue end
			local x1, y1, _, x2, y2 = api.size_of(e[1])
			local turn = if type(e[4]) == "table" then math.atan2(e[4][1] - e[2], -(e[4][2] - e[3])) else e[4]
			local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
			local c, k = math.cos(turn), math.sin(turn)
			table.insert(out, { e[2] + c * mx - k * my, e[3] + k * mx + c * my, x2 - x1, y2 - y1, turn, ROLE[e[1]] or "thing" })
		end
		return out
	end
	function M.choices(model: string, build: () -> (), standing: boolean?): { any }
		local items: { any }, t, now = {}, all(model), M.name(model)
		local short = string.lower(api.garage.model(model).short)
		local function add(name: string, list: any, key: string?, use_name: string?, text: string?, fn: (() -> ())?)
			local lack, count, seen = {}, 0, {}
			for _, e in list do
				local ext = (FURN[e[1]] :: any).ext
				if api.owned(e[1]) then count += 1 elseif ext and not seen[ext] and not Options.hides(ext) then seen[ext] = true table.insert(lack, tr(EXT[ext].name)) end
			end
			local at = if key then PICTURES[key] else nil
			table.insert(items, { name = name, words = text, count = count, missing = lack, now = now == use_name, tag = if now == use_name then (if standing then "Steht" else "Zuletzt") else nil,
				picture = if at then { "camp_life_camps_" .. short .. ".jpg", at % 2 * 0.5 + 0.001, at // 2 * 0.25 + 0.001, at % 2 * 0.5 + 0.499, at // 2 * 0.25 + 0.249 } else nil,
				plan = function(): any return drawing(list) end,
				fn = fn or function() use(model, use_name) lacks(list) build() end })
		end
		local own = api.standard_of(model) -- the standard camp as you arranged it yourself
		add("Standard", own or CAMPS[model], if own then nil else "standard", nil, if own then "Das Standard-Camp, so wie du es eingerichtet hast." else WORDS.standard)
		for _, s in Setups.SETUPS do
			local n = SETUP .. s.key
			local mine = t[n]
			add(if mine then string.format(tr("%s (deine Fassung)"), tr(s.name)) else s.name, mine or M.setup(model, n), if mine then nil else s.key, n, if mine then "So hast du dieses Camp umgestellt." else WORDS[s.key])
			if mine then add(string.format(tr("%s: wieder das Original"), tr(s.name)), M.setup(model, n), s.key, "-", WORDS[s.key], function()
				if write(model, n, nil) then use(model, n) build() end
			end) end
		end
		for _, n in NAMES do if t[n] then add(n, t[n], nil, n, "Deine eigene Vorlage.") end end
		return items
	end
	-- Shows them. body: how far the camper reaches back and ahead.
	function M.choose(model: string, left: boolean, body: { number }, standing: boolean?, build: () -> ())
		local items, i = M.choices(model, build, standing), 1
		for k, one in items do if one.now then i = k end end
		api.window.grid({ look = "layout", title = "Fertige Setups", items = items, i = i, left = left, body = body, verb = if standing then "Umbauen" else "Aufbauen" })
	end
	return M
end
