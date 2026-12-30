-- Immersive Camping: the animal shelters of Leonida. Every kind of animal waits there every day, a few of each; who exactly, in which
-- coat, how old, with what name and story, in which shelter and for how much changes with the day of the game. All of that comes
-- out of one small number, and only that number and the name are kept with an animal you took in (camp_life_company). So changing
-- the lines below changes the stories of animals already taken in, and nothing else.

-- By the number of the animal in camp_life_company, which is stored in saves:
-- { whose lines it gets, what it costs, how old they get, what is said about this one }
local ABOUT: { [number]: any } = {
	{ "dog", 250, 12, "Gutmütig und immer hungrig." }, { "dog", 300, 12, "Wachsam. Hört aufs Wort, wenn die Laune stimmt." },
	{ "dog", 320, 13, "Hütet alles, auch die Campingstühle." }, { "dog", 320, 14, "Der Schlauste von allen." },
	{ "dog", 260, 11, "Viel Kraft, wenig Plan." }, { "dog", 220, 16, "Hält sich für einen Wolf." },
	{ "dog", 340, 11, "Ernster Blick, weiches Herz." }, { "dog", 450, 11, "Schnarcht lauter als der Generator." },
	{ "dog", 280, 14, "Blitzsauber, bis zum ersten Lagerfeuer." }, { "dog", 160, 13, "Will nur auf deinen Arm." },
	{ "dog", 300, 10, "Passt auf. Vor allem auf dein Essen." }, { "dog", 380, 14, "Feine Frisur, trotzdem im Dreck." },
	{ "dog", 260, 15, "Kleiner Hund, laute Meinung." }, { "dog", 180, 12, "Folgt jeder Spur. Jeder." },
	{ "dog", 350, 14, "Immer im Dienst." }, { "dog", 200, 13, "Kommt aus dem Sumpf und will dahin zurück." },
	{ "dog", 150, 14, "Halb wild, ganz lieb." }, { "dog", 280, 14, "Kurze Beine, langer Weg." },
	{ "cat", 120, 16, "Macht, was sie will." }, { "cat", 40, 12, "Hat schon alles gesehen." },
	-- the strays
	{ "dog", 60, 12, "Boxt sich seit Jahren durch." }, { "dog", 80, 11, "Schnauft wie ein alter Auspuff." },
	{ "dog", 50, 14, "Kennt jeden Hinterhof." }, { "dog", 60, 13, "Sieht Dinge, die sonst keiner sieht." },
	{ "dog", 50, 16, "Drei Kilo Wut mit viel Herz." }, { "dog", 70, 14, "Hütet Einkaufswagen." },
	{ "dog", 50, 12, "Auf der Flucht. Wovor, ist unklar." }, { "dog", 60, 12, "Keine Papiere, aber Manieren." },
	{ "dog", 60, 10, "Sieht gefährlich aus. Ist nur müde." }, { "dog", 70, 12, "Früher Wachmann, jetzt auf Jobsuche." },
	{ "dog", 50, 13, "Schlechter Ruf, gutes Herz." }, { "dog", 60, 15, "Klein, zottelig, trotzdem der Chef." },
	-- the wild ones
	{ "wild", 150, 10, "Wäscht alles. Auch dein Handy." }, { "wild", 90, 3, "Stellt sich tot, sobald es Arbeit gibt." },
	{ "wild", 300, 9, "Höflich, solange du hinsiehst." }, { "rabbit", 50, 8, "Überlebt seit Jahren durch Weglaufen." },
	{ "wild", 140, 12, "Trägt Rüstung. Sicher ist sicher." }, { "goat", 180, 14, "Frisst erst und denkt dann." },
	{ "slow", 160, 60, "War vor dir hier und ist es danach noch." },
	{ "wild", 340, 9, "Klettert auf Bäume. Wirklich." }, { "wild", 120, 6, "Alle halten Abstand. Du nicht." },
	{ "wild", 1800, 12, "Leise, schnell und selten." }, { "slow", 240, 14, "Liegt am liebsten auf dem warmen Dach." },
	{ "wild", 40, 8, "Vergräbt alles und findet nichts wieder." }, { "wild", 280, 10, "Pflügt jeden Zeltplatz um." },
	{ "wild", 20, 3, "Klug, sauber und völlig unterschätzt." }, { "wild", 6500, 14, "Einer der Letzten in Leonida. Schnurrt sogar." },
	{ "wild", 5000, 22, "Frühstückt dein Frühstück." },
}
local OTHER = { "any", 100, 10, "Schwer zu beschreiben." }
-- { name, "aus ...", for the wild ones }
local HOMES: { any } = {
	{ "Pfotenhof Mariana", "dem" }, { "Tierheim Lummox", "dem" }, { "Arche Key Lento", "der" }, { "Tierheim Vice City", "dem" }, { "Gnadenhof Kelly", "dem" },
	{ "Wildstation Kalaga", "der", true }, { "Wildhof Leonard", "dem", true },
}
-- What they are like, what they have behind them, what they do, what they need. No "he" or "she": the animals differ. No
-- sharp s either: the kit's letters have none.
local LINES: { [string]: { { string } } } = {
	any = {
		{ "Stur, aber charmant dabei.", "Ruhig. Verdächtig ruhig.", "Hat Manieren. Zeigt sie selten.", "Mag Menschen. Einzelne.", "Schläft viel, bereut nichts." },
		{ "Kam ohne Papiere und ohne Erklärung.", "Hat einen Hurrikan verschlafen.", "Wurde in einem Motel vergessen.", "Hatte drei Besitzer. Alle umgezogen.",
			"Lebte im Wohnwagen. Kennt sich also aus.", "Aus einer Villa. Vermisst den Pool.", "War Maskottchen einer Tankstelle." },
		{ "Klaut Campingbesteck.", "Wartet nachts neben dem Kühlschrank.", "Starrt Leute an, bis sie teilen.", "Liegt immer genau im Weg." },
		{ "Braucht Platz, Schatten und wenig Fragen.", "Sucht ein Zuhause mit Rädern.", "Sucht jemanden mit Geduld und Snacks.", "Nur in gute Hände. Mittelgute gehen auch.", "Umtausch ausgeschlossen." },
	},
	dog = {
		{ "Mag alle Menschen und keine Staubsauger.", "Hält Kommandos für Vorschläge.", "Mutig, solange niemand zurückbellt.", "Begeistert von allem, was quietscht.",
			"Klug genug, um dumm zu tun.", "Eifersüchtig auf dein Handy.", "Schüchtern, aber nicht beim Essen.", "Sehr wachsam. Meldet auch Blätter.", "Kuschelt erst, fragt später." },
		{ "Flog bei der Polizei raus. Zu nett.", "Fuhr mit einem Trucker durch sechs Staaten.", "Kam mit einem Golfball im Maul.", "Dreimal zurückgebracht, immer mit fremdem Schuh.",
			"Gehörte einem Countrysänger. Jault im Takt.", "Bewachte einen Schrottplatz. Der ist jetzt leer.", "Wartete zwei Wochen vor einem Diner. Auf Pommes.",
			"War in einer Realityshow. Redet nicht darüber.", "Gehörte einem Makler. Der zog ohne Bescheid um.", "Trieb allein auf einem Boot. Es war geklaut." },
		{ "Bellt Möwen an und verliert.", "Gräbt Löcher und vergisst, warum.", "Träumt laut und mit allen vier Beinen.", "Trägt deine Schuhe spazieren.", "Wälzt sich in allem, was alt ist.",
			"Kennt jeden Grill im Umkreis.", "Fährt gern mit, am liebsten vorn.", "Liebt Besuch. Auch den Ranger.", "Macht um Alligatoren einen Bogen. Meistens.", "Holt Stöckchen, behält sie aber." },
		{ "Braucht Auslauf und einen Fensterplatz.", "Braucht ein Körbchen. Nimmt auch deins.", "Kinder ja, Katzen nein.", "Sucht jemanden mit Wurst.", "Braucht zwei Runden am Tag und Publikum." },
	},
	cat = {
		{ "Duldet Menschen, solange sie nützlich sind.", "Unnahbar. Nur nicht um vier Uhr früh.", "Elegant, bis eine Fliege kommt.", "Schnurrt. Das hat nichts zu sagen.", "Urteilt leise.", "Kennt ihren Namen. Reagiert nicht." },
		{ "Wohnte in einer Fischbude. Ging nicht freiwillig.", "Leitete drei Jahre lang einen Waschsalon.", "Hatte zwei Familien. Keine wusste von der anderen.",
			"Kommt aus einem Jachtclub. Erwartet Personal.", "Fuhr auf einem Autodach mit. Freiwillig.", "Hat schon sieben Leben verbraucht." },
		{ "Schiebt Tassen vom Tisch und sieht dich dabei an.", "Sitzt nur auf Dingen, die du gerade brauchst.", "Bringt Geschenke. Manche leben noch.", "Schläft auf warmen Motorhauben.",
			"Starrt in leere Ecken. Grundlos, hofft man.", "Verschwindet tagelang und kommt dicker zurück." },
		{ "Braucht dich nicht, nimmt dich aber.", "Sucht ein Dach mit Abendsonne.", "Braucht einen Karton. Irgendeinen.", "Sucht Personal mit Erfahrung." },
	},
	wild = {
		{ "Halb zahm. Welche Hälfte, wechselt.", "Neugierig und nicht versichert.", "Nachtaktiv. Du dann auch.", "Zutraulich, solange die Taschen voll sind.", "Vorsichtig mit Menschen. Zu Recht.", "Schlau. Leider." },
		{ "Lebte hinter einem Burgerladen. Vermisst ihn.", "Steckte im Lüftungsschacht eines Casinos.", "Mit der Flasche aufgezogen, jetzt verwöhnt.", "Fiel durch die Decke eines Fitnessstudios.",
			"Wohnte unter einer Veranda. Mietfrei.", "Aus einem Tierpark. Kam dort zu oft raus.", "Beim Zoll beschlagnahmt, im Handgepäck.", "Fuhr als blinder Passagier im Eiswagen mit." },
		{ "Öffnet Kühlboxen, auch verschlossene.", "Räumt nachts um.", "Vergräbt Vorräte. Auch deine.", "Erkennt Mülltonnen am Klang.", "Erschrickt vor Ventilatoren.", "Ist weg, sobald jemand Kamera sagt." },
		{ "Braucht ein gutes Schloss an der Kühlbox.", "Sucht jemanden, der nachts auch wach ist.", "Braucht eine Ecke für sich und deine Reste.", "Nichts für Leute mit hellem Sofa." },
	},
	slow = {
		{ "Hat es nicht eilig. Nie.", "Ausgeglichen bis zur Unsichtbarkeit.", "Blinzelt, wenn Besuch kommt. Einmal.", "Weise oder eingeschlafen.", "Nachtragend, aber langsam." },
		{ "Überlebte zwei Besitzer, beide namens Frank.", "Wohnte im Whirlpool einer Rentnersiedlung.", "Floh aus einem Terrarium. Es dauerte elf Tage.", "Lag auf einer Landebahn. Drei Flüge warteten.",
			"War in zwei Musikvideos. Ohne Text.", "Stand im Souvenirladen, als Deko geführt." },
		{ "Sonnt sich genau da, wo du parken willst.", "Frisst Salat und deine Zeit.", "Läuft weg. Du hast Zeit für einen Kaffee.", "Zieht Blumen jedem Gespräch vor." },
		{ "Braucht Sonne, Wasser und keine Termine.", "Wird vermutlich älter als dein Camper.", "Sucht einen warmen Stein mit Aussicht." },
	},
	goat = {
		{ "Meckert, meist zu Recht.", "Hat vor nichts Respekt, auch nicht vor Zäunen.", "Klettert auf alles, was du geputzt hast." },
		{ "Mähte den Rasen vor dem Rathaus. Und die Beete.", "Flog aus dem Streichelzoo. Hat zurückgerempelt.", "Verputzte ein Beweisstück. Freispruch." },
		{ "Frisst Zeltleinen, Karten und Strafzettel.", "Steht gern auf Autodächern.", "Hält Wäsche für ein Buffet." },
		{ "Braucht Gras und Leute mit starken Nerven.", "Sucht ein Zuhause ohne Vorgarten." },
	},
	rabbit = {
		{ "Weich, schnell und leicht beleidigt.", "Denkt vor allem an Klee.", "Tut harmlos." },
		{ "Arbeitete für einen Zauberer. Die Show lief mies.", "War ein Ostergeschenk. Ostern ist vorbei.", "Lebte auf einem Golfplatz, Loch sieben." },
		{ "Knabbert Kabel, am liebsten deine.", "Klopft nachts auf den Boden.", "Gräbt Fluchttunnel und bleibt dann doch." },
		{ "Braucht Heu, Ruhe und keine Greifvögel.", "Sucht jemanden mit weicher Decke." },
	},
}
-- What an animal is like, by the first line of its story (camp_life_pets makes it show): warm, shy, stubborn, bold, cheeky or
-- calm. Where the line is the one about its kind, the kind counts, and so it does for animals of old saves, which have no story.
local NATURE: { [string]: string } = {
	["Stur, aber charmant dabei."] = "stubborn", ["Ruhig. Verdächtig ruhig."] = "calm", ["Hat Manieren. Zeigt sie selten."] = "cheeky", ["Mag Menschen. Einzelne."] = "shy", ["Schläft viel, bereut nichts."] = "calm",
	["Mag alle Menschen und keine Staubsauger."] = "warm", ["Hält Kommandos für Vorschläge."] = "stubborn", ["Mutig, solange niemand zurückbellt."] = "bold", ["Begeistert von allem, was quietscht."] = "warm",
	["Klug genug, um dumm zu tun."] = "cheeky", ["Eifersüchtig auf dein Handy."] = "warm", ["Schüchtern, aber nicht beim Essen."] = "shy", ["Sehr wachsam. Meldet auch Blätter."] = "bold", ["Kuschelt erst, fragt später."] = "warm",
	["Duldet Menschen, solange sie nützlich sind."] = "stubborn", ["Unnahbar. Nur nicht um vier Uhr früh."] = "shy", ["Elegant, bis eine Fliege kommt."] = "cheeky", ["Schnurrt. Das hat nichts zu sagen."] = "calm",
	["Urteilt leise."] = "calm", ["Kennt ihren Namen. Reagiert nicht."] = "stubborn",
	["Halb zahm. Welche Hälfte, wechselt."] = "cheeky", ["Neugierig und nicht versichert."] = "cheeky", ["Nachtaktiv. Du dann auch."] = "bold", ["Zutraulich, solange die Taschen voll sind."] = "warm",
	["Vorsichtig mit Menschen. Zu Recht."] = "shy", ["Schlau. Leider."] = "cheeky",
	["Hat es nicht eilig. Nie."] = "calm", ["Ausgeglichen bis zur Unsichtbarkeit."] = "calm", ["Blinzelt, wenn Besuch kommt. Einmal."] = "calm", ["Weise oder eingeschlafen."] = "calm", ["Nachtragend, aber langsam."] = "stubborn",
	["Meckert, meist zu Recht."] = "stubborn", ["Hat vor nichts Respekt, auch nicht vor Zäunen."] = "bold", ["Klettert auf alles, was du geputzt hast."] = "cheeky",
	["Weich, schnell und leicht beleidigt."] = "shy", ["Denkt vor allem an Klee."] = "calm", ["Tut harmlos."] = "cheeky",
}
local KIND_NATURE = string.split("warm bold bold cheeky cheeky bold warm calm calm warm bold cheeky stubborn cheeky bold stubborn warm stubborn stubborn calm " -- 1 to 20
	.. "bold calm cheeky shy bold cheeky shy warm calm bold warm bold cheeky shy shy shy calm stubborn calm cheeky " -- 21 to 40
	.. "calm shy calm cheeky bold cheeky warm bold", " ") -- 41 to 48
local GOAT = 38 -- the only one whose model is a female
local Names = require("camp_life_pet_names")
local tr = require("camp_life_text")
local ROOM = 84 -- letters the card has for a story (camp_life_window)
local FEW, LEAST = 3, 20 -- how many wait of a kind without known coats; the lowest price
local STORIES = 1295 -- so many numbers fit into two signs of a save

return function(api: any): any
	local M: any = { about_kind = ABOUT, room = ROOM, stories = STORIES }
	local function letters(text: string): number return (select(2, string.gsub(text, "[^\x80-\xBF%s]", ""))) end
	-- Numbers that are the same every time for the same start. n: 1 to n.
	local function dice(a: number, b: number): (number) -> number
		local x = (a * 7919 + b * 104729 + 1) % 2147483646 + 1
		local function roll(n: number): number
			x = x * 16807 % 2147483647
			return math.floor(x / 2147483647 * n) + 1
		end
		for _ = 1, 4 do roll(1) end
		return roll
	end
	function M.day(): number
		local y, m, d = api.try("CLOCK::GET_CLOCK_YEAR", "->i32"), api.try("CLOCK::GET_CLOCK_MONTH", "->i32"), api.try("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32")
		return if y and m and d then (y * 12 + m) * 31 + d else 0
	end
	-- One line of these lists taken together, in the language shown and as it stands above.
	local function one_of(roll: (number) -> number, ...: { string }): (string, string)
		local n, lists = 0, { ... }
		for _, l in lists do n += #l end
		local k = roll(n)
		for _, l in lists do if k <= #l then return tr(l[k]), l[k] end k -= #l end -- in the language shown, so that its length counts
		return "", ""
	end

	-- What is said about this kind of animal.
	function M.line(kind: number): string return (ABOUT[kind] or OTHER)[4] end
	function M.nature(kind: number): string return KIND_NATURE[kind] or "calm" end
	function M.sex(kind: number): string -- by the game's models
		local group = (ABOUT[kind] or OTHER)[1]
		return tr(if kind == GOAT then "Weibchen" elseif group == "dog" then "Rüde" elseif group == "cat" then "Kater" else "Männchen")
	end
	-- The one behind a number; below 0: it came to the camp by itself, and nobody knows where from.
	function M.about(kind: number, seed: number): any
		local a = ABOUT[kind] or OTHER
		local own, any = LINES[a[1]], LINES.any
		local roll = dice(math.abs(seed), kind)
		local age = roll(a[3])
		local wild, homes = a[1] == "wild" or a[1] == "slow", {}
		for _, h in HOMES do if (h[3] == true) == wild then table.insert(homes, h) end end
		local home = homes[roll(#homes)]
		local first, said = one_of(roll, own[1], any[1], { a[4], a[4], a[4] })
		local second = if seed < 0 then one_of(roll, own[3], any[3]) else one_of(roll, own[2], own[3], any[2], any[3])
		local text, last = first .. " " .. second, (one_of(roll, own[4], any[4]))
		if letters(text) + letters(last) <= ROOM then text ..= " " .. last end
		local fee = a[2] * (if age <= a[3] * 0.2 then 1.2 elseif age > a[3] * 0.6 then 0.5 else 1)
		local nature = NATURE[said] or M.nature(kind)
		local name = Names.pick(dice(math.abs(seed) + 2000, kind), kind, nature, if kind == GOAT then "f" else "m") -- by itself: the stories stay as they were
		return { seed = seed, name = name, called = Names.list[name], nature = nature, age = age, years = if age == 1 then tr("1 Jahr") else string.format(tr("%d Jahre"), age), home = home[1], fee = math.max(LEAST, math.round(fee / 10) * 10),
			from = if seed < 0 then tr("Kam von selbst ans Camp.") elseif tr.german() then "Aus " .. home[2] .. " " .. home[1] .. "." else "From " .. tr(home[1]) .. ".", text = text, first = first, second = second }
	end
	-- Those who wait today: one in each coat (each: so many), the first one another every day. coats: how many are known.
	local day: number?, waiting: { [number]: any } = nil, {}
	function M.today(kind: number, coats: number, each: number?): { any }
		local now = M.day()
		if now ~= day then day, waiting = now, {} end
		if waiting[kind] then return waiting[kind] end
		local roll, order, list, told, used = dice(now, kind + 1000), {}, {}, {}, {}
		for i = 1, coats do order[i] = i end
		for i = coats, 2, -1 do local k = roll(i) order[i], order[k] = order[k], order[i] end
		for i = 1, math.max(coats * (each or 1), FEW) do
			local one
			for try = 1, 20 do -- not the same said twice on one day, and above all not the same name
				local seed = roll(STORIES)
				while used[seed] do seed = seed % STORIES + 1 end
				one = M.about(kind, seed)
				if not told[one.called] and (try > 6 or not (told[one.first] or told[one.second])) then break end
			end
			told[one.first], told[one.second], told[one.called], used[one.seed] = true, true, true, true
			one.coat = if coats > 0 then order[(i - 1) % coats + 1] else nil -- more of them than coats: the coats begin again
			list[i] = one
		end
		waiting[kind] = list
		return list
	end
	return M
end
