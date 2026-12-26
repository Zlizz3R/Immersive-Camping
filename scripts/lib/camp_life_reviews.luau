-- Immersive Camping: what other campers write about a place, and which animals live there; for the app on the phone. All of it is
-- fixed text. A place always shows the same reviews: they are handed out once, by its number and by what kind of place it is.
-- Only the word about the ranger goes with who has the post at the moment.
local LINES = require("camp_life_lines")

-- What each place is, in the order of camp_life_places.luau; the first is what it is most of all.
local KIND: { { string } } = {
	{ "rv" }, { "rv" }, { "park", "mountain" }, { "cabin", "tower" }, { "cabin", "forest" }, { "cabin", "lake" }, { "cabin", "beach" }, { "park", "forest" },
	{ "lake" }, { "lake", "forest" }, { "lake", "mountain" }, { "lake" }, { "falls", "mountain" }, { "lake", "swamp" }, { "lake" }, { "mountain" },
	{ "tower", "forest" }, { "tower", "forest" }, { "swamp" }, { "creek", "forest" }, { "creek" }, { "beach" }, { "beach" }, { "light" }, { "cave" },
	{ "lake", "town" }, { "creek" },
}
-- { stars, words, who }. Short: the game draws only so many letters at once.
local POOL: { [string]: { any } } = {
	rv = {
		{ 4, "Nette Nachbarn. Einer grillt seit Dienstag.", "Kalle Kocher" }, { 2, "Stellplatz 12. Nehmt nicht Stellplatz 12.", "Horst W." },
		{ 4, "Wollte eine Nacht bleiben. Das war im März.", "Nomadin77" }, { 3, "Ruhe ab 22 Uhr. Um 22:05 kam die Band.", "Frau Krüger" },
		{ 2, "Nebenan drei Generatoren und kein Gewissen.", "Schlafsack-Sven" }, { 4, "Hier duzt dich jeder. Auch die Polizei.", "Moni on Tour" },
		{ 3, "Das WLAN reicht genau bis zur Toilette.", "Luftmatratze" },
	},
	cabin = {
		{ 4, "Sauber. Die Spinne wohnt schon länger hier.", "Bea Baumstamm" }, { 3, "Dünne Wände. Ich kenne jetzt die Ehe von nebenan.", "Walter K." },
		{ 5, "Kein Empfang. Endlich.", "Einmannzelt" }, { 2, "Kamin da, Holz da, Feuerzeug zu Hause.", "Dosenbier-Dan" },
		{ 4, "Morgens Nebel, abends Ruhe, dazwischen Kaffee.", "Tante Gerda" }, { 2, "Das Dach singt, wenn es regnet. Es regnet gern.", "Opa Jupp" },
		{ 5, "Schaukelstuhl auf der Veranda. Mehr braucht keiner.", "Rosi & Rolf" }, { 3, "Schlüssel passt auch nebenan. Sorry noch mal.", "Kalle Kocher" },
	},
	park = {
		{ 5, "Schöner als im Prospekt. Und der war gelogen.", "Rucksack-Rita" }, { 2, "14 Kilometer Wanderweg. Das stand auf der Rückseite.", "Klappstuhl-Klaus" },
		{ 4, "Alles ausgeschildert. Hab mich trotzdem verlaufen.", "Nachtwanderer" }, { 3, "Tiere nicht füttern! Sagt das mal den Tieren.", "Frau Krüger" },
		{ 4, "Das Besucherzentrum ist klimatisiert. War drei Stunden dort.", "Horst W." },
	},
	forest = {
		{ 2, "Zwei Sterne. Der Waschbär hat mein Brot.", "Zelt-Zora" }, { 4, "Man hört nur Vögel. Und Dieter.", "Bea Baumstamm" },
		{ 3, "Nachts knackt es. Morgens fehlte die Wurst.", "Grillmeister99" }, { 5, "Wald, Feuer, kein Chef. Perfekt.", "Einmannzelt" },
		{ 1, "Überall Bäume. Im Ernst, überall.", "Sandy Sand" }, { 3, "Hirsch gesehen. Er hat mich zuerst gesehen.", "Nachtwanderer" },
		{ 2, "Am Hang eingeschlafen, am Weg aufgewacht.", "Schlafsack-Sven" },
	},
	lake = {
		{ 5, "Riesenfisch gefangen! Das Foto ist leider nichts geworden.", "Angel-Andi" }, { 2, "Die Mücken haben mich adoptiert.", "Mücken-Mike" },
		{ 4, "Wasser klar, Kopf auch.", "Rucksack-Rita" }, { 3, "Drei Stunden geangelt. Ein Schuh. Nicht meine Größe.", "Walter K." },
		{ 4, "Sonnenaufgang über dem See. Dafür steh ich sogar auf.", "Moni on Tour" }, { 1, "Der See war nass.", "Horst W." },
		{ 5, "Hier lernt man schweigen. Die Familie war begeistert.", "Opa Jupp" }, { 3, "Boot geliehen. Das Boot hatte andere Pläne.", "Rosi & Rolf" },
		{ 2, "Die Enten sind organisiert. Mehr sage ich nicht.", "Zelt-Zora" }, { 4, "Stühle raus, Angel rein, Handy aus.", "Kalle Kocher" },
		{ 5, "Nachts spiegeln sich die Sterne. Ich auch, leider.", "Nomadin77" }, { 3, "Der Fisch und ich haben uns auf Nudeln geeinigt.", "Gaskocher-Gabi" },
		{ 4, "Hab nichts gefangen, aber sehr professionell.", "Angel-Andi" }, { 2, "Steg war glatt. Hose jetzt auch.", "Dosenbier-Dan" },
	},
	creek = {
		{ 4, "Der Bach rauscht die ganze Nacht. Ich musste oft raus.", "Tante Gerda" }, { 3, "Bier im Bach gekühlt. Der Bach hat es behalten.", "Dosenbier-Dan" },
		{ 5, "Kein Mensch weit und breit. Hab sogar gesungen.", "Moni on Tour" }, { 2, "Füße rein: herrlich. Handy rein: weniger.", "Luftmatratze" },
		{ 3, "Der Weg hierher ist eine Mutprobe für die Achse.", "Nomadin77" }, { 4, "Kaffee mit Bachwasser. Lebe noch.", "Gaskocher-Gabi" },
	},
	mountain = {
		{ 5, "Oben angekommen. Nie wieder runter.", "Rucksack-Rita" }, { 2, "Aussicht: Nebel. Sehr viel Nebel.", "Klappstuhl-Klaus" },
		{ 4, "Sterne ohne Ende. Einer war ein Flugzeug.", "Nachtwanderer" }, { 3, "Handbremse prüfen. Fragt nicht.", "Walter K." },
		{ 4, "Die Luft ist dünn. Das Abendessen war es auch.", "Gaskocher-Gabi" },
	},
	tower = {
		{ 4, "Viele Stufen. Hab jede einzeln beleidigt.", "Horst W." }, { 5, "Von oben sieht man alles. Auch mein offenes Zelt.", "Zelt-Zora" },
		{ 2, "Turm super. Meine Höhenangst leider auch.", "Frau Krüger" }, { 4, "Oben gewunken. Unten hat keiner zurückgewunken.", "Einmannzelt" },
		{ 3, "Das Geländer hält. Hab es für euch getestet.", "Dosenbier-Dan" },
	},
	falls = {
		{ 5, "Hundert Fotos gemacht. Auf jedem ist mein Daumen.", "Tante Gerda" }, { 4, "Dusche inklusive. Temperatur: mutig.", "Bea Baumstamm" },
	},
	swamp = {
		{ 3, "Romantisch, wenn man Frösche mag. Sehr viele Frösche.", "Rosi & Rolf" }, { 1, "Der Baumstamm hat sich bewegt. Ich bin dann los.", "Klappstuhl-Klaus" },
		{ 2, "Schuhe mitgebracht: zwei. Mitgenommen: einer.", "Mücken-Mike" }, { 5, "Endlich Ruhe vor Nachbarn. Die trauen sich nicht her.", "Opa Jupp" },
	},
	beach = {
		{ 5, "Sand überall. Auch eine Woche später noch.", "Sandy Sand" }, { 4, "Meeresrauschen, Sonnenuntergang, Sonnenbrand.", "Nomadin77" },
		{ 2, "Möwen eins, Pommes null.", "Grillmeister99" }, { 3, "Palmen geben Schatten. Und Kokosnüsse. Helm mitnehmen.", "Walter K." },
		{ 1, "Das Meer war schon wieder salzig.", "Horst W." }, { 2, "Zelt bei Flut getestet. Schwimmt kurz.", "Zelt-Zora" },
	},
	light = {
		{ 5, "Das Ende der Welt, mit Parkplatz.", "Nomadin77" }, { 3, "Wind ist gratis. Meine Mütze war es dann auch.", "Klappstuhl-Klaus" },
	},
	cave = {
		{ 4, "Kühl, dunkel, still. Wie meine alte Wohnung, nur größer.", "Einmannzelt" }, { 2, "Hallo gerufen. Etwas hat geantwortet.", "Nachtwanderer" },
	},
	town = { { 3, "Nah an der Stadt. Leider hört man das.", "Frau Krüger" } },
	-- where there is no camp site, and where there is one
	wild = {
		{ 4, "Offiziell verboten. Inoffiziell herrlich.", "Rucksack-Rita" }, { 3, "Kein Klo, kein Strom, kein Stress. Eins davon fehlt mir.", "Moni on Tour" },
		{ 5, "Den Platz verrate ich keinem. Mist.", "Einmannzelt" }, { 2, "Das Navi sagt, hier ist nichts. Es hat recht.", "Walter K." },
		{ 4, "Komme wieder. Muss ich auch, mein Stuhl steht noch da.", "Klappstuhl-Klaus" }, { 1, "Regen. Ein Stern Abzug. Und noch drei.", "Sandy Sand" },
		{ 5, "Bestes Rührei meines Lebens. Lag am Platz, nicht am Ei.", "Kalle Kocher" }, { 2, "Die Luftmatratze hielt bis zwei. Ich bis drei.", "Luftmatratze" },
		{ 3, "War da. Kann man machen.", "Horst W." },
	},
	site = {
		{ 4, "Hier darf man stehen. Das ist in Leonida schon viel.", "Schlafsack-Sven" }, { 3, "Um sieben mäht jemand Rasen. Es gibt keinen Rasen.", "Frau Krüger" },
		{ 5, "Keine Polizei, kein Ranger, kein Problem.", "Dosenbier-Dan" }, { 4, "Der Müll wird abgeholt. Mich hätten sie fast mitgenommen.", "Opa Jupp" },
		{ 3, "Warmes Wasser bis zur dritten Person. Ich war Nummer vier.", "Zelt-Zora" }, { 4, "Kinder nett, Hunde nett, Eltern müde.", "Tante Gerda" },
		{ 2, "Mein Stellplatz war schief. Ich jetzt auch.", "Mücken-Mike" }, { 5, "Schon das dritte Mal hier. Diesmal mit Absicht.", "Rosi & Rolf" },
	},
}
-- The ranger who has the post, by the character that goes with the name; %s is the name. none: nobody has it.
local RANGER: { [string]: { any } } = {
	s = { { 2, "Ranger %s misst den Zeltabstand mit dem Maßband.", "Schlafsack-Sven" }, { 1, "Strafe von Ranger %s. Fürs Husten, glaube ich.", "Mücken-Mike" }, { 2, "Ranger %s lacht nie. Hab drei Witze getestet.", "Dosenbier-Dan" } },
	g = { { 5, "Ranger %s hat mir den Weg erklärt. Zweimal.", "Tante Gerda" }, { 4, "Ranger %s ist nett und trinkt gern Kaffee mit.", "Rosi & Rolf" }, { 5, "Erwischt, geplaudert, weitergecampt. Danke, Ranger %s.", "Nomadin77" } },
	k = { { 3, "Ranger %s hat ein Herz. Und eine offene Hand.", "Walter K." }, { 4, "Mit Ranger %s kann man handeln. Bargeld mitbringen.", "Kalle Kocher" }, { 2, "Bei Ranger %s war es ohne Quittung billiger.", "Horst W." } },
	j = { { 4, "Ranger %s hat sich für meine Strafe entschuldigt.", "Moni on Tour" }, { 3, "Ranger %s ist neu hier. Ich hab den Weg gezeigt.", "Opa Jupp" }, { 4, "Ranger %s musste erst im Handbuch nachsehen.", "Bea Baumstamm" } },
	a = { { 4, "Ranger %s hat gewinkt und weitergeschlafen.", "Einmannzelt" }, { 3, "Ranger %s zählt die Tage bis zur Rente. Laut.", "Frau Krüger" }, { 4, "Ranger %s will nur seine Ruhe. Ich auch. Passt.", "Klappstuhl-Klaus" } },
	none = { { 5, "Seit Wochen kein Ranger. Hab ich das jetzt verraten?", "Nachtwanderer" }, { 3, "Kein Ranger weit und breit. Auch sonst keiner.", "Rucksack-Rita" }, { 4, "Hier kommt kein Ranger hin. Der weiß schon, warum.", "Opa Jupp" } },
}
-- The animals that come to a camp by themselves: { model, name, a word about it }.
local ANIMALS = {
	doe = { "crm_deer_whitetailed_f_00", "Reh", "Morgens am Waldrand. Sehr scheu." },
	deer = { "crm_deer_whitetailed_m_00", "Hirsch", "Bleibt stehen, schaut, geht wieder." },
	skunk = { "crm_skunk_spottedeastern_m_00", "Stinktier", "Abstand halten. Wirklich." },
	cat = { "crm_cat_feral_m_00", "Straßenkatze", "Kommt, wenn der Grill an ist." },
	coon = { "crm_raccoon_northern_m_00", "Waschbär", "Nachts. Interessiert sich für alles." },
	opossum = { "crm_opossum_virginia_m_00", "Opossum", "Stellt sich tot und hört trotzdem zu." },
	fox = { "crm_fox_redamerican_m_00", "Fuchs", "In der Dämmerung, immer allein." },
	hare = { "crm_rabbit_cottontaileastern_m_00", "Kaninchen", "Eins gesehen heißt zehn übersehen." },
	arma = { "crm_armadillo_ninebanded_m_00", "Gürteltier", "Gräbt genau da, wo das Zelt steht." },
	goat = { "crm_goat_alpine_f_00", "Ziege", "Klettert überall hoch. Auch am Camper." },
	turtle = { "crr_tortoise_gopher_m_00", "Schildkröte", "Hat Zeit. Hat Vorfahrt." },
}
local LIVES: { { string } } = { -- in the order of the places
	{ "coon", "opossum", "cat" }, { "coon", "arma", "hare" }, { "doe", "deer", "fox", "skunk" }, { "deer", "fox", "goat" }, { "doe", "skunk", "coon" },
	{ "coon", "doe", "hare" }, { "cat", "coon", "turtle" }, { "arma", "turtle", "hare", "doe" }, { "coon", "opossum", "hare" }, { "doe", "deer", "coon" },
	{ "deer", "fox", "skunk" }, { "doe", "hare", "opossum" }, { "fox", "goat", "doe" }, { "opossum", "coon", "turtle" }, { "hare", "arma", "coon" },
	{ "goat", "deer", "fox" }, { "deer", "skunk", "fox" }, { "doe", "goat", "skunk" }, { "opossum", "coon", "arma" }, { "coon", "doe", "opossum" },
	{ "arma", "hare", "opossum" }, { "turtle", "cat", "coon" }, { "turtle", "cat" }, { "fox", "goat", "cat" }, { "opossum", "skunk", "arma" },
	{ "turtle", "hare", "coon", "cat" }, { "doe", "fox", "hare" },
}

local CHARACTER: { [string]: string } = {}
for _, p in LINES.rangers do CHARACTER[p[1]] = p[3] end

local tr = require("camp_life_text")
return function(api: any): any
	local M: any = { pool = POOL, ranger = RANGER, lives = LIVES, animals_known = ANIMALS } -- for the tests
	local given: { { any } } = {}
	local shown: { [any]: number } = {}
	-- The one that was shown least so far, so that two places seldom say the same; never a second one by the same person.
	local function next_of(kind: string, list: { any })
		local best = nil
		for _, r in POOL[kind] do
			local there = false
			for _, o in list do if o[3] == r[3] then there = true end end
			if not there and (not best or (shown[r] or 0) < (shown[best] or 0)) then best = r end
		end
		if not best then return end
		shown[best] = (shown[best] or 0) + 1
		table.insert(list, best)
	end
	for i, p in api.places do
		local kind, list = KIND[i] or { "wild" }, {}
		local rest = if p.site then "site" else "wild"
		for _, k in { kind[1], kind[1], kind[2] or rest } do next_of(k, list) end
		if p.site then next_of("site", list) end -- elsewhere the fourth is about the ranger
		given[i] = list
	end

	-- Everything written about a place: { stars, words, who }. ranger: who looks after it, as api.rangers.about tells.
	function M.of(i: number, ranger: any): { any }
		local list = table.clone(given[i] or {})
		if api.places[i].site then return list end
		local name = ranger and ranger.name
		local pool = RANGER[if name then CHARACTER[name] or "g" else "none"]
		for n = 0, #pool - 1 do
			local one, there = pool[(i + n) % #pool + 1], false
			for _, o in list do if o[3] == one[3] then there = true end end
			if not there then
				table.insert(list, 2, { one[1], if name then string.format(tr(one[2]), name) else one[2], one[3] })
				break
			end
		end
		return list
	end
	function M.value(list: { any }): number -- the average, 1 to 5
		local sum = 0
		for _, r in list do sum += r[1] end
		return if #list > 0 then sum / #list else 0
	end
	function M.kinds(i: number): { [string]: boolean } -- what kind of place it is
		local set: { [string]: boolean } = {}
		for _, k in KIND[i] or {} do set[k] = true end
		return set
	end
	function M.animals(i: number): { any } -- { model, name, a word about it }
		local out = {}
		for _, k in LIVES[i] or {} do table.insert(out, (ANIMALS :: any)[k]) end
		return out
	end
	-- For the visits at the camp: the models that live around there; nil: no place of the map is near, so any may come.
	function M.wild(x: number, y: number): { string }?
		for i, p in api.places do
			if api.dist(x, y, 0, p[2], p[3], 0) < p[4] and LIVES[i] then
				local out = {}
				for _, a in M.animals(i) do table.insert(out, a[1]) end
				return out
			end
		end
		return nil
	end
	return M
end
