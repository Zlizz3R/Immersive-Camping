-- Immersive Camping: the furniture and the four standard camps.
-- FURN: the order is stored in saves (camps you arranged yourself), so only ever add at the end.
-- role: what you can do at it. top: height of a table's top. Everything faces its own -Y.
-- places: a reward, yours once you have found that many places.
-- gone: only in old saves, it is not put up any more.
-- words: on which side of it the game hangs its own prompt ("left" is its -X); beside the camper that side is turned to the camp.
-- wall: hangs on the camper's side, so it can't be carried around. span: from where to where it reaches along the side, in
-- metres from its own place; the camp measures the side there and hangs it on it.
local P = "prop_am_"
local FURN = {
	{ P .. "firepit_01a", "Feuerschale" }, -- 1
	{ P .. "firepit_03a", "Feuerstelle" },
	{ P .. "firepit_06a", "Großes Feuer" },
	{ P .. "beach_fire_03a", "Strandfeuer" },
	{ P .. "chair_camping_01a", "Campingstuhl" }, -- 5
	{ P .. "chair_camping_02a", "Hocker" },
	{ P .. "chair_deck_01a", "Liegestuhl" },
	{ P .. "chair_fold_01a", "Klappstuhl" },
	{ P .. "chair_plastic_01a", "Gartenstuhl" },
	{ P .. "chair_rocking_01a", "Schaukelstuhl" }, -- 10
	{ P .. "lounger_01a", "Sonnenliege" },
	{ P .. "table_plastic_folding_01a", "Klapptisch", top = 0.75 },
	{ P .. "table_garden_03a", "Gartentisch", top = 0.75 },
	{ P .. "table_picnic_01a", "Picknicktisch", top = 0.76 },
	{ P .. "table_side_small_01a", "Beistelltisch", top = 0.45 }, -- 15
	{ P .. "camping_tent_s_01a", "Kleines Zelt", role = "tent" },
	{ P .. "camping_tent_l_01b", "Großes Zelt", role = "tent" },
	{ P .. "gazebo_01a", "Pavillon" },
	{ P .. "parasol_beach_01a", "Sonnenschirm" },
	{ P .. "bbq_01a", "Kugelgrill" }, -- 20
	{ P .. "bbq_03a", "Grill" },
	{ P .. "bbq_smoker_01a", "Smoker" },
	{ P .. "coolbox_raptorade_01a", "Raptorade-Kühlbox", role = "fridge" },
	{ P .. "coolbox_06a", "Große Kühlbox", role = "fridge" },
	{ P .. "fridge_half_01a", "Kleiner Kühlschrank", role = "fridge" }, -- 25
	{ P .. "fridge_chest_01a", "Kühltruhe", role = "fridge" },
	{ P .. "ld_gunlocker_01a", "Waffenschrank", role = "guns" },
	{ P .. "guncase_01a", "Waffenkoffer", role = "guns", lid = 0.14 }, -- lid: how high it really is; the game counts an open one
	{ P .. "guncase_02a", "Waffenkoffer", role = "guns", lid = 0.1 },
	{ P .. "ammo_crate_02a", "Waffenkiste", role = "guns" }, -- 30
	{ P .. "clothes_horse_01a", "Kleiderständer", role = "clothes" },
	{ P .. "coatrack_01a", "Garderobe", role = "clothes" },
	{ P .. "luggage_01a", "Kleiderkoffer", role = "clothes" },
	{ P .. "lantern_01a", "Laterne" },
	{ P .. "camping_stove_01a", "Gaskocher" }, -- 35
	{ P .. "jug_water_01a", "Wasserkanister" },
	{ P .. "radio_01a", "Radio" },
	{ P .. "speaker_01a", "Lautsprecher" },
	{ P .. "speaker_portable_01a", "Musikbox" },
	{ P .. "guitar_amp_02a", "Verstärker" }, -- 40
	{ P .. "guitar_electric_01a", "E-Gitarre" },
	{ P .. "guitar_case_01a", "Gitarrenkoffer" },
	{ P .. "crate_beer_logger_01a", "Bierkiste" },
	{ P .. "firewood_pile_01a", "Feuerholz" },
	{ P .. "log_01a", "Baumstamm" }, -- 45
	{ P .. "garden_ornament_flamingo_01a", "Flamingo" },
	{ P .. "gnome_01a", "Gartenzwerg" },
	{ P .. "gnome_02a", "Gartenzwerg" },
	{ P .. "surfboard_01a", "Surfbrett" },
	{ P .. "surfboard_02a", "Longboard" }, -- 50
	{ P .. "inflatable_flamingo_01a", "Schwimmflamingo" },
	{ P .. "fishing_tacklebox_01a", "Angelkasten" },
	{ P .. "fishing_bucket_01a", "Angeleimer" },
	{ P .. "rod_tripod_01a", "Rutenständer", role = "fish" },
	{ P .. "beach_shower_01a", "Outdoor-Dusche", hidden = true, gone = true }, -- 55
	{ P .. "coolbox_04b", "Kühlbox", role = "fridge", words = "left" }, -- open, bottles on ice; the game itself hands out a Patriot beer here, so there is nothing of ours at it
	{ P .. "torch_tiki_01a", "Tiki-Fackel" },
	{ P .. "parasol_03a_lights", "Sonnenschirm mit Lichtern" }, -- up to version 20 an awning on the wall
	{ P .. "towels_hanging_01b", "Handtücher" },
	{ P .. "gym_mat_01a", "Yogamatte", role = "mat" }, -- 60
	{ P .. "fan_misting_01a", "Nebelventilator" },
	{ P .. "tool_generator_01a", "Stromgenerator" },
	{ P .. "equipment_diving_01a", "Tauchausrüstung" }, -- putting it on is the game's own
	{ P .. "tank_scuba_01b", "Pressluftflasche" },
	{ P .. "fin_diving_01a", "Flossen" }, -- 65
	{ P .. "book_travel_01c", "Reisetagebuch", role = "diary" },
	{ P .. "fairylight_01d", "Lichterkette", wall = true, span = { 0.05, 1.43 } },
	{ P .. "festoonlight_01b", "Lichterkette mit Birnen", wall = true, span = { 0.05, 3.99 } },
	{ P .. "trophy_fish_01a", "Fischtrophäe", places = 5 },
	{ P .. "trophy_deer_antler_02a", "Geweih", places = 5 }, -- 70
	{ P .. "trophy_generic_03a", "Goldene Reisetrophäe", places = 27 },
	{ P .. "magazine_hunting_01a", "Campingkatalog", role = "catalog" },
	{ P .. "dog_bowl_01a", "Futternapf", role = "bowl" },
	{ P .. "map_vintage_01a", "Landkarte", role = "map" },
	{ P .. "table_side_small_01a", "Kleiner Tisch", top = 0.45 }, -- 75
	{ P .. "sign_neon_open_04a", "Besucherschild", role = "sign", wall = true, span = { -0.3, 0.3 } }, -- the small one; the others of its kind flood the camp with red light
	{ P .. "sign_no_trespass_01a", "Besucherschild", role = "sign", wall = true, span = { -0.2, 0.2 }, hidden = true }, -- the other side of the one above
	{ P .. "table_plastic_folding_01a", "Campingtisch", top = 0.75 },
	{ P .. "festoonlight_01c", "Kurze Lichterkette mit Birnen", wall = true, span = { 0.05, 1.97 } },
	{ P .. "fish_rod_display_01a", "Angelruten", hidden = true, gone = true }, -- 80
	{ P .. "rod_rack_02a", "Rutenhalter", hidden = true, gone = true },
	{ P .. "fishingnet_crate_01a", "Netzkiste", hidden = true, gone = true },
	{ P .. "bucket_chum_01a", "Ködereimer" },
	{ P .. "dog_bed_01a", "Tierbett" },
	{ P .. "washing_basket_01a", "Wäschekorb" }, -- 85
	{ P .. "water_container_01a", "Campingdusche", role = "shower" },
	-- The workout corner: what one really takes along for camping, and no more (the user's wish: no gym on the campground).
	-- The game itself offers its workout at kettlebells that stand upright: 26, 40 and 62 pounds, the last once you are strong enough.
	{ P .. "weight_bell_01a", "Kettlebell" }, -- 87
	{ P .. "weight_bell_01c", "Kettlebell" },
	{ P .. "dumbbell_01a", "Kurzhantel", role = "curls" }, -- the game has nothing to do at them: camp_life_curls
	{ P .. "weight_bell_01e", "Kettlebell" }, -- 90
	{ P .. "coolbox_01a", "eCola-Kühlbox", role = "fridge" }, -- the same without alcohol: here the game hands out an eCola
	-- Up to version 53 these rode along on the camper ("Ausbau"); what is fixed to it now comes from the workshop (camp_life_mounts), these are for the camp.
	{ P .. "solarpanel_03a", "Solarpanel", hidden = true, gone = true }, -- 92; it belongs on the roof, the workshop puts it there
	{ P .. "satellite_dish_04a", "Satellitenschüssel", hidden = true, gone = true }, -- the same: up on the roof
	{ P .. "scrap_truck_wheel_01a", "LKW-Ersatzrad" },
	{ P .. "jerrycan_01a", "Reservekanister" }, -- 95
	{ P .. "toolbox_02a", "Werkzeugkiste" },
	{ P .. "crate_plastic_08a", "Transportkiste" },
	{ P .. "luggage_06a", "Reisetasche" },
	{ P .. "inflatable_alligator_01a", "Schwimmalligator" },
	{ P .. "flagpole_wall_us_01a", "Flagge: USA", wall = true, span = { -0.06, 0.06 } }, -- 100
	{ P .. "flagpole_wall_leonida_state_01a", "Flagge: Leonida", wall = true, span = { -0.06, 0.06 } },
	-- The workshop: at its tool chest you change the camper.
	{ P .. "tool_drawer_01b", "Werkzeugwagen", role = "workshop" }, -- 102
	{ P .. "car_jack_02a", "Wagenheber" },
	{ P .. "axle_stand_01a", "Unterstellbock" },
	{ P .. "compressor_02a", "Kompressor" }, -- 105
	{ P .. "tyre_new_01b", "Reifenstapel" },
	{ P .. "engine_hoist_01a", "Motorkran" },
	{ P .. "car_engine_block_new_01a", "Motorblock" },
	{ P .. "oil_drain_tank_01a", "Altölwagen" },
	{ P .. "worklight_01a", "Baustrahler" }, -- 110
	{ P .. "tool_bench_01a", "Werkbank mit Lochwand" },
}
-- What you buy for the camp, one by one; it then counts for every camper. The order is stored in saves: only ever add at
-- the end. A long list gets a second page. Furniture that is in none of them (fires, chairs, wood) is free.
-- note: said on its page as well, so that nobody expects more than there is.
local EXT = {
	{ name = "Kühlbox", price = 250, has = { 56, 91, 23, 24, 25, 26 } },
	{ name = "Kleiderschrank", price = 600, has = { 31, 32, 33 } },
	{ name = "Waffenschrank", price = 2500, has = { 27, 28, 29, 30 } },
	{ name = "Angelset", price = 600, has = { 54, 52, 53, 83, 80, 81, 82 } },
	{ name = "Campingdusche", price = 400, has = { 86, 85, 59, 55 } },
	{ name = "Sonnenschirm und Liegen", price = 600, has = { 58, 11, 15 } }, -- the side table stands between the loungers
	{ name = "Tisch und Stühle", price = 500, has = { 12, 13, 14, 9 } }, -- the plastic chairs stand round the table and nowhere else
	{ name = "Zelt und Pavillon", price = 900, has = { 16, 17, 18, 19 } },
	{ name = "Grill und Kocher", price = 700, has = { 20, 21, 22, 35, 36 } },
	{ name = "Licht und Strom", price = 300, has = { 34, 57, 61, 62, 68, 79 } },
	{ name = "Musik", price = 1200, has = { 37, 38, 39, 40, 41, 42 } },
	{ name = "Deko", price = 400, has = { 43, 46, 47, 48, 49, 50, 51, 99, 100, 101 } }, -- the mat too, if you bought it before the workout corner came
	{ name = "Tauchausrüstung", price = 1500, has = { 63, 64, 65 } },
	{ name = "Workout-Ecke", price = 180, has = { 60, 87, 88, 89, 90 },
		note = "Auf der Yogamatte kannst du meditieren, das füllt den Fokus. An den Kettlebells trainierst du wie im Fitnessstudio, mit den Kurzhanteln die Arme." },
	{ name = "Werkstatt", price = 4500, has = { 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 94, 95, 96, 97, 98 }, -- 15
		note = "Am Werkzeugwagen baust du deinen Camper um, auch den Wohnwagen: Lack und Folien, Räder, Höhe, Leistung und alles, was aufs Dach passt. Es bleibt dran, wenn du losfährst." },
}
for i, e in EXT do for _, f in e.has do (FURN[f] :: any).ext = i end end
-- { furniture, metres right of the camper's middle, metres ahead of it, how it is turned, height over the ground }
-- turned: a number (radians), or { x, y }: it faces that point. OUT: it faces away from the camper.
local OUT = math.pi / 2
-- Laid out with the real sizes of things (werkzeug/messung): what is against the camper leaves its doors free, the fire is
-- about three metres from it and never under the pavilion. For a thing on the wall the height is the highest it may hang.
-- Written down for the right side; on the left it is the mirror image, so the doors on both sides count (only the Journey has
-- any on the left, at -0.6 to 0.3 and at 1.4 to 2.3). The workout corner is beside the mat.
local CAMPS = {
	["0x2559BA9E0E35B891"] = { -- Trotter: party camp -- vise-validate: model-hash
		{ 56, 1.62, -1.3, 0 }, { 27, 1.72, -2.4, OUT }, { 31, 1.65, -3.4, OUT }, { 76, 1.31, 1.35, OUT, 1.75 },
		{ 1, 4.3, -1.9, 0 }, { 5, 4.3, -0.2, { 4.3, -1.9 } }, { 5, 2.95, -0.9, { 4.3, -1.9 } }, { 5, 2.95, -3.0, { 4.3, -1.9 } }, { 6, 5.8, -1.0, { 4.3, -1.9 } },
		{ 18, 4.5, 2.9, 0 }, { 13, 4.5, 2.9, OUT }, { 9, 5.4, 2.4, { 4.5, 2.4 } }, { 9, 5.4, 3.4, { 4.5, 3.4 } }, { 9, 3.6, 2.4, { 4.5, 2.4 } }, { 9, 3.6, 3.4, { 4.5, 3.4 } },
		{ 34, 4.5, 3.3, 0, 0.75 }, { 35, 4.6, 2.5, 0, 0.75 }, { 74, 4.45, 2.9, 0, 0.75 },
		{ 58, 4.6, -5.6, 0 }, { 11, 3.7, -5.6, math.pi }, { 11, 5.5, -5.6, math.pi }, { 60, 7.8, 2.6, OUT },
		{ 16, 8.1, -4.9, { 4.3, -1.9 } }, { 20, 2.4, 1.9, OUT }, { 38, 1.7, 2.6, OUT }, { 40, 7.2, 0.0, -OUT }, { 41, 7.2, 0.6, -OUT, 0.48 },
		{ 43, 3.5, 0.6, 0 }, { 44, 5.8, -3.3, 0.4 }, { 46, 6.6, 4.5, -0.6 },
		{ 85, 1.75, -5.2, 0 }, { 86, 1.55, -6.4, 0 }, { 63, 1.75, 3.6, OUT }, { 65, 2.2, 4.1, 0.4 },
		{ 54, 7.6, -1.6, 0.4 }, { 52, 6.9, -1.9, 0.5 }, { 83, 6.9, -1.3, 0 }, { 53, 8.6, -0.5, 0 },
		{ 75, 5.50, -2.15, 0 }, { 66, 5.50, -2.15, OUT, 0.45 }, { 75, 3.55, 0.0, 0 }, { 72, 3.55, 0.0, OUT, 0.45 },
		{ 73, 5.2, 0.5, 0 }, { 84, 6.1, 0.4, 0.2 },
		{ 87, 8.75, 1.60, 0 }, { 88, 9.35, 1.60, 0 }, { 90, 9.95, 1.60, 0 }, { 89, 8.80, 3.02, 0 }, { 89, 8.80, 3.50, 0 },
		{ 67, 1.31, -2.3, OUT, 2.6 }, { 67, 1.31, -0.82, OUT, 2.6 }, { 67, 1.31, 0.66, OUT, 2.6 }, { 68, 1.31, -6.4, OUT, 2.6 },
		 { 99, 10.1, 4, 0.6 }, { 100, 1.31, 3.1, OUT, 1.6 }, { 101, 1.31, -6.5, OUT, 1.6 },
		{ 102, 10, -2.2, -OUT }, { 105, 10.05, -3.32, -OUT }, { 103, 10.05, -3.88, -OUT }, { 106, 9.95, -0.42, -OUT }, { 104, 10.1, -4.32, -OUT }, { 95, 10.12, -1.08, -OUT }, { 107, 10.8, -5.6, 0 }, { 108, 10.8, -6.343, 0, 0.95 },
	},
	["0x071F190F26C024CC"] = { -- Moocher: beach camp -- vise-validate: model-hash
		{ 56, 1.65, -1.2, 0 }, { 33, 1.65, -3.2, OUT }, { 29, 1.7, -2.3, OUT }, { 76, 1.35, 1.9, OUT, 1.75 },
		{ 4, 4.2, -1.4, 0 }, { 7, 3.0, -0.4, { 4.2, -1.4 } }, { 7, 4.4, 0.3, { 4.2, -1.4 } }, { 7, 5.8, -0.6, { 4.2, -1.4 } },
		{ 18, 4.5, 3.4, 0 }, { 13, 4.5, 3.4, OUT }, { 9, 5.4, 2.9, { 4.5, 2.9 } }, { 9, 5.4, 3.9, { 4.5, 3.9 } }, { 9, 3.6, 2.9, { 4.5, 2.9 } }, { 9, 3.6, 3.9, { 4.5, 3.9 } },
		{ 74, 4.45, 3.4, 0, 0.75 }, { 34, 4.5, 3.85, 0, 0.75 }, { 39, 4.6, 2.95, OUT, 0.75 },
		{ 58, 4.4, -5.0, 0 }, { 11, 3.5, -5.0, math.pi }, { 11, 5.3, -5.0, math.pi }, { 15, 4.4, -4.3, 0 }, { 49, 1.62, 2.9, OUT }, { 50, 1.62, 3.5, OUT },
		{ 51, 7.2, -4.5, 0.7 }, { 42, 5.9, 0.9, 0.9 }, { 44, 5.6, -2.7, 0.3 }, { 16, 8.6, -1.9, { 4.2, -1.4 } }, { 21, 2.6, 1.05, OUT }, { 60, 7.5, 3.6, OUT },
		{ 85, 1.8, -4.8, 0 }, { 86, 1.6, -6.0, 0 }, { 63, 1.75, 0.7, OUT }, { 65, 1.8, 0.0, 0.4 },
		{ 54, 7.5, 0.6, 0.4 }, { 52, 6.8, 0.3, 0.5 }, { 83, 6.8, 0.9, 0 }, { 53, 7.6, 1.6, 0 },
		{ 75, 5.65, -1.55, 0 }, { 66, 5.65, -1.55, OUT, 0.45 }, { 75, 3.7, 0.5, 0 }, { 72, 3.7, 0.5, OUT, 0.45 },
		{ 73, 5.0, 1.25, 0 }, { 84, 4.2, 1.35, 0.2 },
		{ 87, 8.45, 2.60, 0 }, { 88, 9.05, 2.60, 0 }, { 90, 9.65, 2.60, 0 }, { 89, 8.50, 4.02, 0 }, { 89, 8.50, 4.50, 0 },
		{ 67, 1.35, -1.9, OUT, 2.6 }, { 67, 1.35, -0.42, OUT, 2.6 }, { 67, 1.35, 1.06, OUT, 2.6 }, { 68, 1.35, -6.0, OUT, 2.6 },
		 { 99, 10.1, 4, 0.6 }, { 100, 1.35, 3.4, OUT, 1.6 }, { 101, 1.35, -6.2, OUT, 1.6 },
		{ 102, 8.8, -6.6, math.pi }, { 105, 7.68, -6.65, math.pi }, { 103, 7.12, -6.65, math.pi }, { 106, 10.58, -6.55, math.pi }, { 104, 6.68, -6.7, math.pi }, { 95, 9.92, -6.72, math.pi }, { 107, 10.4, -5, 0 }, { 108, 10.4, -5.743, 0, 0.95 },
	},
	["0x21D5061307A28EDC"] = { -- Journey: fishing camp -- vise-validate: model-hash
		{ 24, 1.55, -3.15, -OUT }, { 28, 1.6, -1.62, OUT }, { 32, 1.7, 0.88, OUT }, { 76, 1.25, -1.9, OUT, 1.6 },
		{ 4, 4.2, 0.1, 0 }, { 8, 3.0, 1.2, { 4.2, 0.1 } }, { 8, 3.0, -1.0, { 4.2, 0.1 } }, { 45, 5.9, 0.1, 0 },
		{ 18, 4.3, -4.1, 0 }, { 12, 4.3, -4.45, OUT }, { 12, 4.3, -3.75, OUT }, -- two folding tables in a row: one alone is only 70 by 56 centimetres
		{ 9, 5.05, -4.45, { 4.3, -4.45 } }, { 9, 5.05, -3.75, { 4.3, -3.75 } }, { 9, 3.55, -4.45, { 4.3, -4.45 } }, { 9, 3.55, -3.75, { 4.3, -3.75 } },
		{ 34, 4.25, -4.05, 0, 0.75 }, { 37, 4.35, -4.5, 0, 0.75 }, { 74, 4.3, -3.6, 0, 0.75 },
		{ 58, 4.7, 4.4, 0 }, { 11, 3.8, 4.4, math.pi }, { 11, 5.6, 4.4, math.pi }, { 22, 2.2, 3.9, OUT }, { 36, 1.5, 2.95, 0 },
		{ 44, 4.6, 2.0, 0.3 }, { 16, 7.6, -4.6, { 4.2, 0.1 } }, { 60, 8.0, 3.2, OUT },
		{ 52, 7.1, -0.3, 0.5 }, { 83, 7.1, 0.3, 0 }, { 53, 7.0, 1.0, 0 }, { 54, 7.4, -1.4, 0.4 },
		{ 85, 2.1, -5.1, 0 }, { 86, 1.35, -5.0, 0 }, { 63, 1.75, 5.4, OUT }, { 65, 2.4, 5.6, 0.4 }, { 47, 1.55, 2.6, OUT }, { 43, 2.3, -3.3, 0.2 },
		{ 75, 2.85, 0.1, 0 }, { 66, 2.85, 0.1, OUT, 0.45 }, { 75, 3.8, 1.75, 0 }, { 72, 3.8, 1.75, OUT, 0.45 },
		{ 73, 2.4, 2.3, 0 }, { 84, 3.1, 2.3, 0.2 },
		{ 87, 8.95, 2.20, 0 }, { 88, 9.55, 2.20, 0 }, { 90, 10.15, 2.20, 0 }, { 89, 9.00, 3.62, 0 }, { 89, 9.00, 4.10, 0 },
		{ 67, 1.25, -2.6, OUT, 2.5 }, { 67, 1.25, -1.12, OUT, 2.5 }, { 67, 1.25, 0.36, OUT, 2.5 }, { 79, 1.25, -2.4, OUT, 2.1 }, { 79, 1.25, -0.38, OUT, 2.1 },
		 { 99, 10.3, 4.1, 0.6 }, { 100, 1.25, 2.3, OUT, 1.6 }, { 101, 1.25, -3.4, OUT, 1.6 },
		{ 102, 10, -4, OUT }, { 105, 9.95, -2.88, OUT }, { 103, 9.95, -2.32, OUT }, { 106, 10.05, -5.78, OUT }, { 104, 9.9, -1.88, OUT }, { 95, 9.88, -5.12, OUT }, { 107, 8.6, -1.6, 0 }, { 108, 8.6, -2.343, 0, 0.95 },
	},
	["0x2D3AD15FD56BCBC0"] = { -- Voyager, the caravan: family camp; its doors are at 0.9 to 1.6 and at -3.2 to -2.5 -- vise-validate: model-hash
		{ 56, 1.6, 0.1, 0 }, { 30, 1.6, -1.0, OUT }, { 31, 1.6, -1.8, OUT }, { 76, 1.25, -1.3, OUT, 1.75 },
		{ 18, 4.1, -3.9, 0 }, { 13, 4.1, -3.9, 0 }, { 9, 4.1, -2.9, { 4.1, -3.9 } }, { 9, 4.1, -4.9, { 4.1, -3.9 } },
		{ 34, 4.4, -3.9, 0, 0.75 }, { 37, 3.7, -3.9, 0, 0.75 }, { 74, 4.05, -3.85, 0, 0.75 },
		{ 1, 4.6, 0.6, 0 }, { 8, 4.6, 2.2, { 4.6, 0.6 } }, { 7, 6.2, 0.9, { 4.6, 0.6 } }, { 7, 3.1, 0.2, { 4.6, 0.6 } },
		{ 58, 4.9, 5.0, 0 }, { 11, 4.0, 5.0, math.pi }, { 11, 5.8, 5.0, math.pi }, { 21, 1.85, 3.1, OUT },
		{ 47, 1.55, 2.2, OUT }, { 48, 1.55, 4.0, OUT }, { 46, 2.6, 5.4, OUT }, { 44, 5.9, -0.9, 0.2 }, { 17, 9.2, -4.9, { 4.6, 0.6 } }, { 60, 8.3, 3.6, OUT },
		{ 52, 7.2, 0.5, 0.5 }, { 83, 7.2, 1.1, 0 }, { 53, 8.2, 2.0, 0 }, { 54, 7.3, 2.3, 0.4 },
		{ 85, 2.2, -4.9, 0 }, { 86, 1.45, -5.0, 0 }, { 63, 1.75, 4.8, OUT }, { 65, 2.4, 4.6, 0.4 },
		{ 75, 4.9, -0.9, 0 }, { 66, 4.9, -0.9, OUT, 0.45 }, { 75, 5.4, 2.3, 0 }, { 72, 5.4, 2.3, OUT, 0.45 },
		{ 73, 6.3, 2.3, 0 }, { 84, 6.3, -2.0, 0.2 },
		{ 87, 9.25, 2.60, 0 }, { 88, 9.85, 2.60, 0 }, { 90, 10.45, 2.60, 0 }, { 89, 9.30, 4.02, 0 }, { 89, 9.30, 4.50, 0 },
		{ 67, 1.25, -0.9, OUT, 2.6 }, { 67, 1.25, 0.58, OUT, 2.6 }, { 79, 1.25, -2.2, OUT, 2.4 }, { 79, 1.25, -0.18, OUT, 2.4 },
		 { 99, 10.6, 4.6, 0.6 }, { 100, 1.25, 3.3, OUT, 1.6 }, { 101, 1.25, -4.5, OUT, 1.6 },
		{ 102, 9.2, 0, math.pi }, { 105, 8.08, -0.05, math.pi }, { 106, 10.98, 0.05, math.pi }, { 107, 5.4, -6.6, 0 }, { 108, 5.4, -7.343, 0, 0.95 },
	},
}
return { FURN = FURN, CAMPS = CAMPS, EXT = EXT }
