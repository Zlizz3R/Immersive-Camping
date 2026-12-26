-- Immersive Camping: the photos of the campers for the dealer in the phone app, taken in the game with werkzeug\aufnahmen\camperfotos.py.
-- [the name of the model, or its number as in CAMPERS] = { the sheet camp_life_camper_N.jpg, column, row }, counted from 0 like the
-- animals: u1 = (column * 409 + 2) / 2048, v1 = (row * 204 + 2) / 1024, u2 = (column * 409 + 407) / 2048, v2 = (row * 204 + 202) / 1024.
return {
	-- Osprey Journey '78
	["journey"] = { 1, 0, 0 },
	["0x21D5061307A28EDC"] = { 1, 0, 0 }, -- vise-validate: model-hash
	-- Willard Moocher '83
	["moocher"] = { 1, 1, 0 },
	["0x071F190F26C024CC"] = { 1, 1, 0 }, -- vise-validate: model-hash
	-- Voyager Wohnanhänger
	["voyager"] = { 1, 2, 0 },
	["0x2D3AD15FD56BCBC0"] = { 1, 2, 0 }, -- vise-validate: model-hash
	-- Willard Trotter '95
	["trotter"] = { 1, 3, 0 },
	["0x2559BA9E0E35B891"] = { 1, 3, 0 }, -- vise-validate: model-hash
}
