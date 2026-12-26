-- Immersive Camping: the doors, the beds and the wheel of a camper. Measured in the game for the Working Campers mod.
-- Doors by the game's numbers, with the bones they hang on and their handles.
return {
	DOORS = {
		{ id = 0, bone = "door_dside_f", handle = "handle_dside_f" }, { id = 1, bone = "door_dside_r", handle = "handle_dside_r" },
		{ id = 2, bone = "door_pside_f", handle = "handle_pside_f" }, { id = 3, bone = "door_pside_r", handle = "handle_pside_r" },
		{ id = 5, bone = "boot" },
	},
	-- more than one way in: the one you stand at counts
	ENTRIES = { ["0x2D3AD15FD56BCBC0"] = { [2] = true, [3] = true } }, -- Voyager -- vise-validate: model-hash
	-- where a handle without a bone is: metres back from the hinge, and up from the camper's middle
	HANDLE = {
		["0x2559BA9E0E35B891"] = { 1.0, 0.8 }, -- Trotter -- vise-validate: model-hash
		["0x071F190F26C024CC"] = { 0.6, 0.6 }, -- Moocher -- vise-validate: model-hash
		["0x2D3AD15FD56BCBC0"] = { 0.5, 0.7 }, -- Voyager -- vise-validate: model-hash
	},
	-- x, y, z of the mattress, h the way you lie, p how far you are tipped back; sx, sy, sz, sh: where you get up
	-- at: where the words hang, near the edge: the game lets a point be used from 1.5 metres and shows it from 3
	-- eye: a bunk, without room to sit up: from where you are seen in it, what is looked at, and how wide
	BEDS = {
		["0x2559BA9E0E35B891"] = { x = -0.28, y = -6.15, z = 0.43, h = 0.0, sx = 0.16, sy = -4.13, sz = 0.752, sh = 3.102, at = { 0.0, -4.75, 0.95 } }, -- vise-validate: model-hash
		["0x071F190F26C024CC"] = { x = 0.402, y = -4.624, ly = -4.90, z = 0.695, h = 1.435, p = 1.59, sx = -0.023, sy = -3.784, sz = 1.061, sh = 3.253, at = { 0.0, -4.25, 1.20 } }, -- vise-validate: model-hash
		["0x2D3AD15FD56BCBC0"] = { x = 0.0, y = -3.90, z = 0.42, h = 1.571, narrow = true, eye = { -0.45, -2.75, 1.15, 0.45, -3.95, 0.35, 65 }, sx = 0.20, sy = -2.85, sz = 0.420, sh = 2.713 }, -- vise-validate: model-hash
		-- Journey: the mattress is ours (camp_life_lounge); seat: you go to bed from the armchair and wake up in it. z: a person's
		-- middle above the mattress, as standing: the clip itself lies down.
		["0x21D5061307A28EDC"] = { x = 0.38, y = -2.20, z = 1.39, h = 0.0, seat = true, eye = { -0.20, -1.25, 1.55, 0.35, -2.65, 0.45, 72 } }, -- vise-validate: model-hash
	},
	-- the closet: where you stand in front of it, and its door, for the prompt. You are shown there, looking to the front, where
	-- the aisle leaves the camera its two metres.
	-- Its words must be in front of the door, not behind it: what the camera can't see, the game does not offer.
	CLOSETS = {
		["0x2559BA9E0E35B891"] = { x = 0.05, y = -3.05, dx = -0.28, dy = -3.25, dz = 1.15 }, -- vise-validate: model-hash
		["0x071F190F26C024CC"] = { x = -0.05, y = -2.40, dx = -0.60, dy = -2.60, dz = 1.35 }, -- vise-validate: model-hash
		["0x2D3AD15FD56BCBC0"] = { x = 0.15, y = -2.50, dx = -0.30, dy = -2.90, dz = 0.95 }, -- vise-validate: model-hash
	},
	-- the fridge that is built in: where you stand, and its door
	FRIDGES = {
		["0x2559BA9E0E35B891"] = { x = 0.05, y = -2.80, dx = 0.36, dy = -2.95, dz = 1.10 }, -- vise-validate: model-hash
		["0x071F190F26C024CC"] = { x = 0.00, y = -2.70, dx = 0.48, dy = -2.88, dz = 1.20 }, -- vise-validate: model-hash
		["0x2D3AD15FD56BCBC0"] = { x = 0.05, y = -1.60, dx = 0.46, dy = -1.75, dz = 0.80 }, -- vise-validate: model-hash
	},
	-- where you stand after getting up from the wheel
	STAND = {
		["0x071F190F26C024CC"] = { x = -0.433, y = 1.578, z = 1.070, h = 3.059 }, -- vise-validate: model-hash
		["0x2559BA9E0E35B891"] = { x = 0.0, y = 1.907, z = 0.786, h = 3.162 }, -- vise-validate: model-hash
	},
}
