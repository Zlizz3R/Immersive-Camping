-- Immersive Camping: the names the shelters give their animals. Saves keep the number of a name, counted through all the groups in
-- this order: only ever add a new group at the end, never a name in the middle.
-- { whom it suits, names, sex = "m" or "f" when it suits only one }. Whom: a group of animals below, a nature (camp_life_shelter), or "any".
local GROUPS: { any } = {
	{ "old", "Bello Luna Rocky Sunny Keks Balu Mochi Pepper Lola K\u{E4}pt'n Zimt Kr\u{FC}mel" }, -- the ones you could pick up to version 34
	{ "any", "Mango Biscuit Scout Ziggy Nacho Taco Waffles Pickles Churro Cosmo Rio Gizmo Banjo Rusty Nugget Peanut Noodle Bagel Pretzel Toffee Maple Clover Domino Jazz Disco Tango Pixel Turbo Sprocket Button Pogo Fidget Bongo Coconut Papaya Marlin Skipper Harbor Sandy Dusty Smokey Cricket Pebbles Tumbleweed" },
	{ "any", "Otis Dexter Elvis Gus Milo Arlo Hector Rufus Vinnie Leroy Clyde Earl Floyd Chester Cooper Archie Barney Wally Ernie Stanley", sex = "m" },
	{ "any", "Dolly Betty Mabel Olive Penny Rosie Stella Loretta Peggy Wanda", sex = "f" },
	{ "warm", "Buddy Teddy Honey Lucky Happy Charlie Benny Cuddles Muffin Pancake Marshmallow Cupcake Hugs Smiley Snuggles Butterscotch Puddin Dumpling" },
	{ "shy", "Whisper Shadow Misty Casper Ghost Echo Pebble Fable Willow Hush Feather Mystery Murmur Twilight Velvet Bluebell Drizzle" },
	{ "stubborn", "Judge Diesel Boss Grumps Mule Cactus Nope Anvil Concrete Bouncer Tollbooth Thistle Pepperoni Overtime Union" },
	{ "stubborn", "Duke Baron Murphy Kaiser Colonel Mister Sir Senator", sex = "m" },
	{ "bold", "Titan Major Ranger Ajax Hunter Captain Blaze Maverick Sergeant Rebel Storm Rowdy Thunder Sheriff Viper Danger Cannonball" },
	{ "bold", "Bruno Rex Samson Maximus Conan Hercules Magnus", sex = "m" },
	{ "cheeky", "Bandit Loki Rascal Trouble Jinx Joker Chaos Pirate Dodger Riot Mischief Havoc Swindler Ruckus Alibi Bail Snitch Loophole Felony Shenanigan" },
	{ "calm", "Buddha Mellow Snooze Moose Zen Siesta Pillow Hank Slowpoke Sunday Porch Hammock Decaf Lullaby Breezy Driftwood Dude Sleepy Couch" },
	{ "dog", "Fetch Barkley Woofer Biscotti Wags Sniffer Digger Roamer Ruffles Bones Tracker Frisbee Slobber Chewy Hotdog Stick Zoomie Doggo Sarge Bolt Spike Patches" },
	{ "tiny", "Tank Goliath Brutus Behemoth Atlas Titus Colossus Mammoth Crusher Bulldozer Peewee Monster Rhino" },
	{ "cat", "Whiskers Mittens Tabby Tiger Marmalade Velcro Socks Smudge Sphinx Pharaoh Cleo Sushi Tuna Anchovy Salem Midnight Duchess Majesty Claws Nine Boots Tom" },
	{ "raccoon", "Zorro Sly Trashcan Dumpster Midway Ringo Snatch Pockets Lefty Burglar Fingers Recycler" },
	{ "opossum", "Lazarus Swoon Drama Zombie Coma Possy Marsup Encore Graveyard Oscar" },
	{ "fox", "Foxtrot Ember Copper Russet Amber Tod Vixie Flicker Cinder Paprika Saffron Kitsu" },
	{ "rabbit", "Thistledown Parsley Cottontail Hopper Carrot Dandelion Binky Fluff Radish Lettuce Twitch Turnip" },
	{ "armadillo", "Armando Dillon Rollo Shelly Tanky Hardhat Cannon Bumper Plates Texas" },
	{ "goat", "Gertrude Dolores Heidi Bertha Gouda Feta Brie Clementine Trudy Prudence Mozzarella Ricotta", sex = "f" },
	{ "tortoise", "Methuselah Sheldon Rapid Flash Speedy Gramps Moses Tortellini Nitro Blitz Hurry Express" },
	{ "skunk", "Rosewater Perfume Stinky Rosebud Pew Fragrance Lavender Cologne Flower Limburger" },
	{ "bobcat", "Bobby Bob Lynx Tuft Sabre Sierra Everglade Comet Shiloh" },
	{ "iguana", "Iggy Draco Spiky Godfrey Jurassic Fossil Sunstone Basil Lime Guacamole Keylime Dino" },
	{ "squirrel", "Acorn Walnut Hazel Pecan Cashew Almond Pistachio Chippy Chestnut Macadamia" },
	{ "boar", "Hamlet Bacon Truffles Porkchop Hogan Snuffles Barbecue Chorizo Hamilton Tusk" },
	{ "rat", "Cheddar Stilton Nibbles Scamper Pipsqueak Squeak Crumbs Subway Parmesan Swiss" },
	{ "panther", "Sable Onyx Calusa Swamp Cypress Tamiami Phantom Leonida Prowler Zephyr" },
	{ "bear", "Grizz Bruin Honeypot Huckle Bearnard Kodiak Grumbles Hibernate Berry Smores Barley" },
}
-- The groups of animals by their number in camp_life_company; no group: only the names for all of them.
local OF: { [number]: { string } } = { [19] = { "cat" }, [20] = { "cat" }, [33] = { "raccoon" }, [34] = { "opossum" }, [35] = { "fox" }, [36] = { "rabbit" }, [37] = { "armadillo" }, [38] = { "goat" },
	[39] = { "tortoise" }, [40] = { "fox" }, [41] = { "skunk" }, [42] = { "bobcat", "cat" }, [43] = { "iguana" }, [44] = { "squirrel" }, [45] = { "boar" }, [46] = { "rat" }, [47] = { "panther" }, [48] = { "bear" } }
for i = 1, 32 do if not OF[i] then OF[i] = { "dog" } end end
for _, i in { 6, 8, 9, 13, 18, 22, 25, 32 } do OF[i] = { "tiny", "dog" } end -- big names for the small ones

local list: { string }, from: { any } = {}, {}
for _, g in GROUPS do
	local first = #list + 1
	for name in string.gmatch(g[2], "%S+") do table.insert(list, name) end
	table.insert(from, { whom = g[1], sex = g.sex, first = first, n = #list - first + 1 })
end

local M: any = { list = list }
-- The number of a name for an animal of this kind and nature. roll(n): 1 to n. sex: "m" or "f".
function M.pick(roll: (number) -> number, kind: number, nature: string, sex: string): number
	local r, whom = roll(10), "any"
	local groups = OF[kind]
	if groups and r <= 4 then whom = groups[roll(#groups)] elseif r <= 7 then whom = nature end
	local n = 0
	local function suits(g: any): boolean return g.whom == whom and (not g.sex or g.sex == sex) end
	for _, g in from do if suits(g) then n += g.n end end
	if n == 0 then whom = "any" for _, g in from do if suits(g) then n += g.n end end end
	local k = roll(n)
	for _, g in from do if suits(g) then if k <= g.n then return g.first + k - 1 end k -= g.n end end
	return 13
end
return M
