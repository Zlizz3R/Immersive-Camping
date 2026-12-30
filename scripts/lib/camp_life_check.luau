-- Immersive Camping: two lists for the app on the phone. The check before you drive off, which looks at the camper as it really stands
-- there, and the badges, which only count what the diary and the garage know anyway; nothing of it is stored.

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = {}

	-- { sign, words, good } for the camper you are at, or the one you used last; and that camper. good: nil when it is only told.
	function M.departure(): ({ any }, any)
		local list: { any } = {}
		local function add(sign: string, good: boolean?, words: string) table.insert(list, { sign = sign, good = good, words = words }) end
		local at, mine = api.here(), api.garage.mine()
		local c, best = nil, math.huge
		for _, m in mine do
			if m.h and m.h == at then c = m break end
			if not m.van and not m.lost and m.d < best then c, best = m, m.d end
		end
		if not c then return {}, nil end
		local h = c.h
		if not h or c.d > 60 then return list, c end -- from afar there is nothing to look at
		add("tent", not api.has_camp(h), if api.has_camp(h) then "Camp steht noch" else "Camp ist eingepackt")
		local open = api.open_doors(h)
		add("door", open == 0, if open == 0 then "Türen sind zu" elseif open == 1 then "Eine Tür ist offen" else string.format(tr("%d Türen sind offen"), open))
		if not c.van then -- a caravan of yours standing by
			for _, m in mine do
				if m.van and m.h and m.slot ~= c.slot and m.d < 60 then
					local on = api.coupled(h) or api.tow ~= nil and api.tow.holds(h) -- on the hook of the workshop the game knows nothing of it
					add("hook", on, if on then "Wohnwagen hängt dran" else "Wohnwagen nicht gekuppelt")
					break
				end
			end
		end
		local _, d = api.garage.damage(h)
		if d then
			add("tyre", d.tyres == 0, if d.tyres == 0 then "Reifen in Ordnung" elseif d.tyres == 1 then "Ein Reifen ist platt" else string.format(tr("%d Reifen sind platt"), d.tyres))
			if not c.van then add("wrench", d.engine > 0.6, if d.engine > 0.6 then "Motor läuft rund" else string.format(tr("Motor nur noch %d %%"), math.floor(d.engine * 100))) end
		end
		local cap, level = buffer.create(16), buffer.create(16)
		if not c.van and pcall(api.N, "VEHICLE::_GET_VEHICLE_PETROL_CAPACITY_AND_LEVEL", "h,buf,buf->", h, cap, level) then
			local all, now = buffer.readf32(cap, 0), buffer.readf32(level, 0)
			if all == all and now == now and all > 0.5 and all < 100000 and now >= 0 then
				local share = math.clamp(now / all, 0, 1)
				add("fuel", share > 0.2, string.format(tr("Tank %d %% voll"), math.floor(share * 100 + 0.5)))
			end
		end
		local snacks = api.st().snacks
		add("fridge", snacks > 0, if snacks == 0 then "Kühlschrank ist leer" elseif snacks == 1 then "Noch ein Snack da" else string.format(tr("%d Snacks im Kühlschrank"), snacks))
		local pets = {}
		for _, p in api.st().pets do if not (api.pets and api.pets.away(p)) then table.insert(pets, p) end end
		if #pets > 0 then add("paw", true, if #pets == 1 then string.format(tr("%s kommt mit"), api.name_of(pets[1])) else string.format(tr("Alle %d Tiere kommen mit"), #pets)) end
		return list, c
	end

	-- { name, words, have, need, sign }; earned when have reaches need.
	function M.badges(): { any }
		local st = api.st()
		local d = st.diary
		local places, friends, models, bought = api.count(), 0, {}, 0
		for _, p in api.places do
			local r = api.rangers.about(p[2], p[3])
			if not p.site and r and r.name and (r.friend or r.permit) then friends += 1 end
		end
		for _, m in api.garage.mine() do
			models[m.model] = true
			if m.own then bought += 1 end
		end
		local kinds = 0
		for _ in models do kinds += 1 end
		return {
			{ name = "Erste Nacht", words = "Einmal im Camper geschlafen.", have = d.nights, need = 1, sign = "moon" },
			{ name = "Dauercamper", words = "Zehn Nächte im Camper.", have = d.nights, need = 10, sign = "bed" },
			{ name = "Sesshaft? Nie.", words = "Fünfzig Nächte im Camper.", have = d.nights, need = 50, sign = "bed" },
			{ name = "Losgefahren", words = "Hundert Kilometer im Camper.", have = math.floor(d.km), need = 100, sign = "road" },
			{ name = "Asphaltcowboy", words = "Tausend Kilometer im Camper.", have = math.floor(d.km), need = 1000, sign = "road" },
			{ name = "Entdecker", words = "Fünf Plätze entdeckt.", have = places, need = 5, sign = "pin" },
			{ name = "Pfadfinder", words = "Zwanzig Plätze entdeckt.", have = places, need = 20, sign = "pin" },
			{ name = "Ganz Leonida", words = "Alle Plätze entdeckt.", have = places, need = #api.places, sign = "flag" },
			{ name = "Geheimplatz", words = "Einen eigenen Platz gemerkt.", have = #st.own_places, need = 1, sign = "heart" },
			{ name = "Gastgeber", words = "Zehnmal Besuch am Camp.", have = d.visits, need = 10, sign = "people" },
			{ name = "Tierfreund", words = "Ein Tier aufgenommen.", have = #st.pets, need = 1, sign = "paw" },
			{ name = "Arche", words = "Vier Tiere an Bord.", have = #st.pets, need = 4, sign = "paw" },
			{ name = "Fahrzeugbrief", words = "Einen Camper gekauft.", have = bought, need = 1, sign = "key" },
			{ name = "Fuhrpark", words = "Jedes Modell in der Garage.", have = kinds, need = #api.campers, sign = "rv" },
			{ name = "Per Du", words = "Ein Ranger drückt ein Auge zu.", have = friends, need = 1, sign = "star" },
			{ name = "Stammgast", words = "Fünf Nächte am selben Platz.", have = (function() local n = 0 for _, k in d.at do n = math.max(n, k) end return n end)(), need = 5, sign = "tent" },
		}
	end
	return M
end
