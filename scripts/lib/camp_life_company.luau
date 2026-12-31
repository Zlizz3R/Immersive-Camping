-- Immersive Camping: company. Animals you adopt, and visits at the camp: wild animals, strays, other campers, a ranger.
-- An adopted animal belongs to the camp like the furniture: it fades in when the camp stands and fades out when you drive off.
-- What it thinks of you, what it does by itself and what happens when it is hurt is in camp_life_pets.
-- Petting and feeding a dog or cat is the game's own (its animal prompts work on them).

-- The order is stored in saves: only ever add at the end (and to camp_life_shelter). All of them wait in the shelters;
-- stray and wild ones also come to the camp by themselves.
local KINDS = {
	{ "crm_dog_retrieverlabrador_m_00", "Labrador" }, { "crm_dog_shepherdgerman_m_00", "Schäferhund" },
	{ "crm_dog_shepherdaustralian_m_00", "Australian Shepherd" }, { "crm_dog_collieborder_m_00", "Border Collie" },
	{ "crm_dog_boxer_m_00", "Boxer" }, { "crm_dog_chihuahua_m_00", "Chihuahua" },
	{ "crm_dog_pinscherdoberman_m_00", "Dobermann" }, { "crm_dog_bulldogfrench_m_00", "Französische Bulldogge" },
	{ "crm_dog_maltese_m_00", "Malteser" }, { "crm_dog_terrierbullpitamerican_m_00", "Pitbull" },
	{ "crm_dog_rottweiler_m_00", "Rottweiler" }, { "crm_dog_poodlestandard_m_00", "Pudel" },
	{ "crm_dog_terrieryorkshire_m_00", "Yorkshire Terrier" }, { "crm_dog_foxhoundamerican_m_00", "Foxhound" },
	{ "crm_dog_malinoisbelgian_m_00", "Malinois" }, { "crm_dog_catahoulacur_m_00", "Catahoula" },
	{ "crm_dog_carolina_m_00", "Carolina Dog" }, { "crm_dog_dachshund_m_00", "Dackel" },
	{ "crm_cat_shorthairamerican_m_00", "Katze" }, { "crm_cat_feral_m_00", "Straßenkatze" },
	{ "crm_dog_boxerstray_m_00", "Boxer", stray = true }, { "crm_dog_bulldogfrenchstray_m_00", "Französische Bulldogge", stray = true },
	{ "crm_dog_carolinastray_m_00", "Carolina Dog", stray = true }, { "crm_dog_catahoulacurstray_m_00", "Catahoula", stray = true },
	{ "crm_dog_chihuahuastray_m_00", "Chihuahua", stray = true }, { "crm_dog_collieborderstray_m_00", "Border Collie", stray = true },
	{ "crm_dog_foxhoundamericanstray_m_00", "Foxhound", stray = true }, { "crm_dog_retrieverlabradorstray_m_00", "Labrador", stray = true },
	{ "crm_dog_rottweilerstray_m_00", "Rottweiler", stray = true }, { "crm_dog_shepherdgermanstray_m_00", "Schäferhund", stray = true },
	{ "crm_dog_terrierbullpitamericanstray_m_00", "Pitbull", stray = true }, { "crm_dog_terrieryorkshirestray_m_00", "Yorkshire Terrier", stray = true },
	{ "crm_raccoon_northern_m_00", "Waschbär", wild = true }, { "crm_opossum_virginia_m_00", "Opossum", wild = true },
	{ "crm_fox_redamerican_m_00", "Fuchs", wild = true }, { "crm_rabbit_cottontaileastern_m_00", "Kaninchen", wild = true },
	{ "crm_armadillo_ninebanded_m_00", "Gürteltier", wild = true }, { "crm_goat_alpine_f_00", "Ziege", wild = true },
	{ "crr_tortoise_gopher_m_00", "Schildkröte", wild = true },
	{ "crm_fox_gray_m_00", "Graufuchs", wild = true }, { "crm_skunk_spottedeastern_m_00", "Stinktier" },
	{ "crm_bobcat_florida_m_00", "Rotluchs" }, { "crr_iguana_green_m_00", "Leguan" }, { "crm_squirrel_grayeastern_m_00", "Eichhörnchen", wild = true },
	{ "crm_boar_wild_m_00", "Wildschwein" }, { "crm_rat_brown_m_00", "Ratte" }, { "crm_panther_florida_m_00", "Florida-Panther" },
	{ "crm_bear_blackamerican_m_00", "Schwarzbär" },
}
-- Those that go for somebody when you tell them to: the big dogs that guard, and the wild ones with teeth.
local FIERCE = { [2] = true, [7] = true, [10] = true, [11] = true, [15] = true, [29] = true, [30] = true, [31] = true, [42] = true, [45] = true, [47] = true, [48] = true }
local SIGHT_M, SIGHT_STEP = 25, 2.5 -- how far ahead somebody is looked for whom the game does not name
-- How they look in the window as long as there is no photo: { fur, ears, second colour, more }. A stray looks like its breed.
local function rgb(n: number): { number } return { n // 65536, n // 256 % 256, n % 256, 1 } end
local LOOKS: { [number]: any } = {
	[1] = { 0xE2BE82, "flop", 0xCEA464, { muzzle = 0xF0D6A4 } },
	[2] = { 0xA8743F, "point", 0x3C302A, { mask = 0x4A382E, ear = 0x5A4230 } },
	[3] = { 0x8C93A0, "flop", 0x5B6270, { blaze = 0xF2EFEA, muzzle = 0xE6DED2 } },
	[4] = { 0x2A2A30, "flop", 0x1D1D22, { blaze = 0xF4F2EE, muzzle = 0xF4F2EE } },
	[5] = { 0xB97A42, "flop", 0x9C6231, { blaze = 0xF1ECE4, muzzle = 0x3A2C26 } },
	[6] = { 0xD9A868, "bat", 0xF0DCBC, {} },
	[7] = { 0x26242A, "point", 0xA0622E, { muzzle = 0xA0622E } },
	[8] = { 0xC9A071, "bat", 0x6B5546, { blaze = 0xEFE6D8 } },
	[9] = { 0xF5F2EC, "flop", 0xE4DDD0, {} },
	[10] = { 0x8E95A3, "flop", 0x747B8A, { blaze = 0xF1EFEC, muzzle = 0xF1EFEC } },
	[11] = { 0x25232A, "flop", 0x1B1A1F, { muzzle = 0xA8662F } },
	[12] = { 0xE7DCCB, "flop", 0xCFC0A8, { ear = 0xC4B296 } },
	[13] = { 0xB98446, "point", 0x55606E, { muzzle = 0xD8AC72 } },
	[14] = { 0xC08A54, "flop", 0x8A5A32, { blaze = 0xF6F1E8, muzzle = 0xF6F1E8 } },
	[15] = { 0xB98650, "point", 0x2E2724, { muzzle = 0x2E2724, ear = 0x3A302A } },
	[16] = { 0x9AA2A8, "flop", 0x5F5148, { mask = 0x4F4A4C } },
	[17] = { 0xD8A35E, "point", 0xF0D9B0, {} },
	[18] = { 0x8A4F2B, "flop", 0x6E3C1F, { muzzle = 0xA9683C } },
	[19] = { 0x96969E, "point", 0xD8D8DC, { eye = 0x9CCB5A, nose = 0xDC8282, whiskers = true } },
	[20] = { 0xB07A45, "point", 0xEBD6B6, { eye = 0xE0B84A, nose = 0xB46A5A, whiskers = true, mask = 0x8C5E34 } },
	[33] = { 0x8A8A92, "round", 0xE4E2DE, { mask = 0x2E2E36, whiskers = true } },
	[34] = { 0xBDB9B2, "round", 0xF4F1EC, { ear = 0x3A3638, nose = 0xE08A8A, whiskers = true } },
	[35] = { 0xD9702E, "point", 0xF6EEE2, { whiskers = true } },
	[36] = { 0xA88A68, "long", 0xE9DFD0, { nose = 0xD98A86, whiskers = true } },
	[37] = { 0xB59A86, "bat", 0xD9C3B0, { ear = 0x9C8270, shut = true } },
	[38] = { 0xEDE8DE, "flop", 0xCFC6B6, { ear = 0xB8A890, shut = true } },
	[39] = { 0x8A8F56, "none", 0xB9B377, { shut = true } },
	[40] = { 0x8E8B88, "point", 0xD8CFC4, { whiskers = true } },
	[41] = { 0x24242A, "round", 0xF2F0EA, { blaze = 0xF2F0EA, whiskers = true } },
	[42] = { 0xB58A5C, "point", 0xEADBC4, { eye = 0xB8D45A, whiskers = true } },
	[43] = { 0x5FA04A, "none", 0x9CCB6A, { eye = 0xF0C04A } },
	[44] = { 0x8F8A84, "round", 0xEDE8E0, { whiskers = true } },
	[45] = { 0x4A4038, "point", 0x6A5C50, { nose = 0xB08A86, shut = true } },
	[46] = { 0x7C6652, "round", 0xB8A48E, { nose = 0xD98A86, whiskers = true } },
	[47] = { 0xC09A6C, "round", 0xEFE0C8, { eye = 0xB8D45A, whiskers = true } },
	[48] = { 0x26242A, "round", 0x8A6A4C, { muzzle = 0x8A6A4C } },
}
local NAMES = require("camp_life_pet_names").list -- their numbers are stored too
local STRAYS: { number }, WILD: { number } = { 20 }, {}
for i, k in KINDS do
	if (k :: any).stray then table.insert(STRAYS, i) elseif (k :: any).wild then table.insert(WILD, i) end
end
local ONLY_WATCH = { { "crm_deer_whitetailed_f_00", "Ein Reh" }, { "crm_deer_whitetailed_m_00", "Ein Hirsch" }, { "crm_skunk_spottedeastern_m_00", "Ein Stinktier" } }
local CAMPERS = { "a_m_x_aa_camperrvpark_casual_mixed_mid_00", "a_f_x_aa_camperrvpark_casual_mixed_mid_00",
	"a_m_x_aa_hiker_casual_mixed_mid_00", "a_f_x_aa_hiker_casual_mixed_mid_00", "a_m_x_aa_ruralhippie_casual_mixed_low_00" }
local tr = require("camp_life_text")
local Options = require("camp_life_options").now
local has_coats, COATS = pcall(require, "camp_life_coats") -- the coats of dogs and cats, with their photos
if not has_coats then COATS = {} end
-- The game has only two kinds of cats, but many looks: in the shelters each look is a kind of its own. { kind, name, its coats }
local CATS: { any } = {
	{ 19, "Bengalkatze", { 1, 3, 4, 5 } }, { 19, "Silbertiger", { 2 } }, { 19, "Russisch Blau", { 7, 8, 9 } }, { 19, "Siamkatze", { 6 } }, { 19, "Maine Coon", { 11, 12, 13 } },
	{ 19, "Langhaarkatze", { 10, 14, 15, 18 } }, { 19, "Ragdoll", { 16, 17 } }, { 19, "Kostümkatze", { 19, 20, 21 } },
	{ 20, "Straßentiger", { 2, 5, 6 } }, { 20, "Straßenkatze", { 3, 4, 7 } }, { 20, "Glückskatze", { 1, 8 } },
}
local CATS_EACH = 2 -- so many wait in each coat
local ANY_COAT, FADE_S = "31979dc0", 0.7 -- the first coat has the same number for every breed
local PETS_MAX, FIRST_S, BETWEEN_S = 4, 150, 300 -- seconds of real time until the first visit, and between two
local STOP_M, TALK_M = 2.2, 3.2 -- how near an official comes to you, and from where you can answer: always more than the first
local NONE = string.rep("\0", 16)

return function(api: any): any
	local M: any = { kinds = KINDS, names = NAMES }
	-- Not every name in the list is in every version of the game: what it does not know neither waits in a shelter nor comes by.
	local known: { [string]: boolean } = {}
	local function real(model: string): boolean
		if known[model] == nil then known[model] = api.try("STREAMING::IS_MODEL_VALID", "u64->b", vise.mm3_64(model)) ~= false end
		return known[model]
	end
	local function one_of(list: { number }): number
		local i = list[math.random(#list)]
		for _ = 1, 12 do if real(KINDS[i][1]) then break end i = list[math.random(#list)] end
		return i
	end
	local Shelter = require("camp_life_shelter")(api)
	local try, dist, tell, log, show = api.try, api.dist, api.tell, api.log, api.show
	local live: { [any]: any } = {} -- pet record -> { h, where, follow, t, tries }
	local job: any = nil -- the one being made
	local visit: any = nil -- { kind, h, x, y, z, t, stage, ... }
	local wait, camp_of, ranger_done = FIRST_S, nil, false
	local gone: { any } = {} -- leaving visitors
	local fades: { any }, coats: { any } = {}, {} -- fading in or out; waiting for a coat
	local Pets: any
	local Guests: any = nil -- the campers who visit, and those who stay; made below

	-- ---- making and steering ------------------------------------------------------------------------------------------

	local function ours(h: string): boolean
		if visit and (visit.h == h or visit.mate == h) then return true end
		for _, l in live do if l.h == h then return true end end
		for _, g in gone do if g.h == h then return true end end
		return Pets.has(h) or Guests.mine(h)
	end
	local function closest(x: number, y: number, z: number, r: number): string?
		local out = buffer.create(16)
		if try("PED::GET_CLOSEST_PED", "v3,f32,b,b,buf,b,b,b,b->b", x, y, z, r, true, true, out, false, false, false, false) ~= true then return nil end
		local h = buffer.readstring(out, 0, 16)
		return if h ~= NONE and h ~= api.me() and api.exists(h) then h else nil
	end
	-- An animal the game makes comes hidden and without its coat.
	local function dress(h: string, name: string, kind: number?, coat: number?)
		try("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, true)
		try("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, 255, false)
		if not kind then return end
		local list = COATS[kind]
		local one = if list then list[coat or 0] or list[math.random(math.min(3, #list))] else nil
		local ok, req = pcall(api.N, "VISE::_REQUEST_MODEL_OUTFIT", "u64,u32->h", vise.mm3_64(name), tonumber(if one then one[1] else ANY_COAT, 16))
		if ok and type(req) == "string" and req ~= NONE then table.insert(coats, { h = h, req = req, t = 0, name = name })
		else log("no coat for " .. name .. ": " .. tostring(if ok then "refused" else req)) end
	end
	local ROOMY = { crm_bear_blackamerican_m_00 = true, crm_boar_wild_m_00 = true, crm_panther_florida_m_00 = true }
	local function make(name: string, x: number, y: number, z: number, h: number, done: (string?, boolean?) -> (), visitor: string?, kind: number?, coat: number?)
		job = { visitor = visitor, kind = kind, coat = coat, stranger = visitor == "ranger" or visitor == "cop" or visitor == "passer", model = vise.mm3_64(name), name = name, x = x, y = y, z = z, h = h, done = done, t = 0, asked = false }
	end
	local function tick_job(dt: number)
		local j = job
		if not j then return end
		j.t += dt
		if not j.asked then
			if j.visitor and not api.unseen(j.x, j.y, j.z) then job = nil j.done(nil, true) return end -- you turned round meanwhile
			if try("VISE::_CREATE_PED", "u64,v3,f32->i32", j.model, j.x, j.y, j.z, j.h) == 1 then j.asked, j.t = true, 0
			elseif j.t > 5 then job = nil log("the game did not take " .. j.name) j.done(nil) end
			return
		end
		local p = closest(j.x, j.y, j.z, 2.5)
		if p and not ours(p) and api.plain(api.model_of(p)) == api.plain(j.model) then
			job = nil
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", p, true, true)
			try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", p, true)
			local group = if j.stranger then 0 else try("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", api.me())
			if type(group) == "number" and group ~= 0 then try("PED::SET_PED_RELATIONSHIP_GROUP_HASH", "h,u32->", p, group) end
			dress(p, j.name, j.kind, j.coat)
			j.done(p)
		elseif j.t > 8 then
			job = nil
			log("did not appear: " .. j.name)
			j.done(nil)
		end
	end
	local function delete(h: string?)
		if h and api.exists(h) then
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(h))
		end
	end
	local function fade(h: string, out: boolean)
		table.insert(fades, { h = h, out = out, t = 0 })
		try("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, if out then 255 else 0, false)
	end
	-- Every tick: what fades, and the coats that have come.
	function M.fades(dt: number)
		tick_job(dt) -- not every half second: a wild animal nobody lays claim to is gone again before that (measured on 27 December)
		Pets.frame(dt)
		if M.petmenu then M.petmenu.tick(dt) end
		Guests.frame(dt)
		for i = #fades, 1, -1 do
			local f = fades[i]
			f.t += dt
			local share = math.min(1, f.t / FADE_S)
			if not api.exists(f.h) then table.remove(fades, i) continue end
			try("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", f.h, math.floor(255 * (if f.out then 1 - share else share)), false)
			if share >= 1 then
				table.remove(fades, i)
				if f.out then delete(f.h) end
			end
		end
		for i = #coats, 1, -1 do
			local c = coats[i]
			c.t += dt
			local ready = try("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", c.req) == true
			if not ready and c.t < 8 then continue end
			table.remove(coats, i)
			if ready and api.exists(c.h) then try("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", c.h, c.req, false) end
			try("MISC::_RELEASE_OUTFIT_REQUEST", "h->", c.req)
			log("coat of " .. c.name .. (if ready then " is on" else " did not come"))
		end
	end
	local ON_FOOT_M = 9
	local beside: string? = nil -- the camper of the last camp
	local function walk(h: string, x: number, y: number, z: number, pace: number)
		-- "By any means" is by car as well: whoever had a long way to go got into the camper and drove off with it. So a long way is
		-- walked to a place beside the camper, as far beside it as need be: that command knows only feet.
		-- Also when the camp has just been packed up: the camper still stands there. When you drive it yourself, nobody can take it.
		local c = api.camp()
		if c then beside = c.camper end
		if beside and api.exists(beside) and beside ~= api.current_vehicle() then
			local ax, ay = api.pos(h)
			if dist(ax, ay, 0, x, y, 0) > ON_FOOT_M then
				local ok, ox, oy, oz = pcall(api.N, "ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", beside, x, y, z)
				if ok and oz then
					try("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY", "h,h,v3,f32,i32,f32,b,b,b,b,b->", h, beside, ox, oy, oz, pace, -1, 1.0, true, false, false, false, false)
					return
				end
			end
		end
		try("TASK::TASK_GO_TO_COORD_ANY_MEANS", "h,v3,f32,h,b,u32,f32->", h, x, y, z, pace, NONE, false, 0, -1.0)
	end
	local function roam(h: string, x: number, y: number, z: number, r: number)
		try("TASK::TASK_WANDER_IN_AREA", "h,v3,f32,f32,f32,b->", h, x, y, z, r, 1.0, 5.0, false)
	end
	local function kind_of(h: string): number?
		local m = api.plain(api.model_of(h))
		for i, k in KINDS do if api.plain(vise.mm3_64(k[1])) == m then return i end end
		return nil
	end

	-- ---- the animals you adopted ----------------------------------------------------------------------------------------

	-- A name of the list is kept as its number. The ones you typed yourself, up to version 34, are kept as they are.
	local function name_of(p: any): string return if type(p.name) == "string" then p.name else NAMES[p.name] or "Tier" end
	M.name_of = name_of
	-- Its coat. One that came to the camp had none written down up to version 47: it gets one by its number, always the same.
	local function coat_of(p: any): number?
		local list = COATS[p.kind]
		if not list then return nil end
		if p.coat and list[p.coat] then return p.coat end
		return math.abs(p.seed or (if type(p.name) == "number" then p.name else 0)) % math.min(3, #list) + 1
	end
	-- The coat an animal wears just now.
	local function worn_coat(kind: number, h: string): number?
		local now = try("PED::_GET_EQUIPPED_OUTFIT_FOR_PED", "h->u32", h)
		for i, c in COATS[kind] or {} do if tonumber(c[1], 16) == now then return i end end
		return nil
	end
	local function kind_name(p: any): string
		local coat = coat_of(p)
		for _, c in CATS do if c[1] == p.kind and coat and table.find(c[3], coat) then return c[2] end end
		return KINDS[p.kind][2]
	end
	local function full(quiet: boolean?): boolean
		if #api.st().pets < PETS_MAX then return false end
		if quiet then return true end
		tell(string.format(tr("Mehr als %d Tiere kannst du nicht haben."), PETS_MAX))
		return true
	end
	-- p: kind, name, coat and the number its story comes from. h: the animal itself when it stands there; it stays then.
	-- fee: what the shelter takes for it, once it is written down as yours.
	local function adopt(p: any, h: string?, fee: number?): boolean
		local pets = api.st().pets
		if full() then return false end
		table.insert(pets, p)
		if not api.keep() then table.remove(pets) tell("Das ließ sich nicht speichern.") return false end
		if fee and not api.pay(fee) then table.remove(pets) api.keep() return false end
		Pets.new(p, h ~= nil)
		if h and api.exists(h) then
			live[p] = { h = h, follow = not M.home(), t = 0, tries = 0, fresh = true }
			if visit and visit.h == h then visit = nil wait = BETWEEN_S end
			try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
			try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
			Pets.born(p, live[p])
		end
		api.diary.animal(p.kind, if type(p.name) == "number" then p.name else 0)
		api.quiet(name_of(p) .. " gehört jetzt zu dir.", 6) -- the log only
		return true
	end
	local function has_name(name: string): boolean
		for _, p in api.st().pets do if name_of(p) == name then return true end end
		return false
	end
	-- One that came to the camp costs a snack and nothing else.
	local function feed_first(kind: number, h: string, coat: number?)
		if api.st().snacks < 1 then tell("Du hast keine Snacks, um es anzulocken.") return end
		if full() then return end
		api.st().snacks -= 1
		api.keep()
		local one: any
		for _ = 1, 8 do
			one = Shelter.about(kind, -math.random(Shelter.stories))
			if not has_name(one.called) then break end
		end
		local p = { kind = kind, name = one.name, seed = one.seed, coat = coat or worn_coat(kind, h) }
		if adopt(p, h) and live[p] and live[p].h then live[p].fresh = false Pets.from_hand(p, live[p]) end
	end
	local function from_shelter(kind: number, one: any)
		if full() then return end
		if one.again and one.no then
			tell(string.format(tr("Das Tierheim gibt dir %s gerade nicht."), one.called))
			api.window.stay()
			return
		end
		local money = api.bank(one.fee)
		if money < one.fee then
			tell(if money < 0 then "Das Konto ist gerade nicht erreichbar." else string.format(tr("Die Gebühr beträgt $%d. So viel hast du gerade nicht."), one.fee))
			api.window.stay()
			return
		end
		if one.again then
			if adopt(one.p, nil, one.fee) then Pets.taken(one.p, one.again) end
			return
		end
		adopt({ kind = kind, name = one.name, coat = one.coat, seed = one.seed }, nil, one.fee)
	end
	-- They come to the bowl.
	function M.call(item: any)
		if not item then return end
		for i, p in api.st().pets do
			local l = live[p]
			if l and l.h and api.exists(l.h) then Pets.call(l, item.x + 0.5 * (i % 2 * 2 - 1), item.y + 0.4 * (i // 3 * 2 - 1), item.z) end
		end
	end
	-- To browse: who waits in the shelters today. Every kind is there; the single animals change with the day.
	function M.browse()
		if full() then return end
		local tabs: { any } = { { "Hunde", items = {} }, { "Katzen", items = {} }, { "Streuner", items = {} }, { "Wildtiere", items = {} } }
		local dogs = {} -- by name, for the strays
		for i, k in KINDS do
			local l = LOOKS[i] or dogs[k[2]]
			if not l then continue end
			dogs[k[2]] = l
			if not real(k[1]) then continue end
			local look: any = { fur = rgb(l[1]), ears = l[2], second = rgb(l[3]) }
			for name, v in l[4] do look[name] = if type(v) == "number" then rgb(v) else v end
			local function ones(only: { number }?, what: string?): { any }
				local all, free, yours = Shelter.today(i, if COATS[i] then #COATS[i] else 0, if only then CATS_EACH else nil), {}, {}
				if only then
					local some = {}
					for _, one in all do if table.find(only, one.coat) then table.insert(some, one) end end
					all = some
				end
				for _, p in api.st().pets do if p.kind == i and p.seed then yours[p.seed] = true end end
				local function card(one: any)
					one.line, one.what, one.sex = string.format("%s, %s, %s", one.years, tr(what or k[2]), Shelter.sex(i)), what or k[2], Shelter.sex(i)
					one.place, one.tag = tr(one.home), "$" .. one.fee
					local c = if one.coat then COATS[i][one.coat] else nil
					if c then one.picture = { string.format("lib/camp_life_tiere_%d.jpg", c[3]), (c[4] * 409 + 2) / 2048, (c[5] * 204 + 2) / 1024, (c[4] * 409 + 407) / 2048, (c[5] * 204 + 202) / 1024 } end
				end
				for _, b in Pets.again(i) do -- back from you; it waits in front
					if only and not table.find(only, coat_of(b.p) or only[1]) then continue end
					local one = table.clone(Shelter.about(i, b.p.seed or 1))
					one.p, one.again, one.no, one.coat, one.called = b.p, b.again, b.no, coat_of(b.p), name_of(b.p)
					one.text = tr(if b.no then "Ist wieder hier und braucht erst einmal Ruhe." else "Ist wieder hier. Erinnert sich an dich.")
					card(one)
					yours[one.seed] = true
					table.insert(free, one)
				end
				for _, one in all do
					card(one)
					if not yours[one.seed] and not has_name(one.called) then table.insert(free, one) end
				end
				return if #free > 0 then free else all
			end
			local function take(one: any) from_shelter(i, one) end
			if COATS[i] and (i == 19 or i == 20) then
				for _, c in CATS do if c[1] == i then table.insert(tabs[2].items, { c[2], look, ones = function() return ones(c[3], c[2]) end, fn = take }) end end
			else table.insert(tabs[if i <= 18 then 1 elseif i <= 20 then 2 elseif (k :: any).stray then 3 else 4].items, { k[2], look, ones = ones, fn = take }) end
		end
		api.window.cards("Tierheime", tabs, "Aufnehmen", function(one: any): boolean return not full(true) and not (one.again and one.no) and api.bank(one.fee) >= one.fee end)
	end
	function M.menu(item: any)
		local rows, pets = {}, api.st().pets
		if #pets == 0 then M.browse() return end
		table.insert(rows, { "Zum Fressen rufen", function() M.call(item) end })
		for _, p in pets do
			table.insert(rows, { name_of(p) .. " (" .. tr(if Pets.away(p) then "weggelaufen" else kind_name(p)) .. ")", function() M.pet_menu(p) end })
		end
		if #pets < PETS_MAX then table.insert(rows, { "Tier aufnehmen", M.browse }) end
		show(rows, "Deine Tiere", nil, "pass")
	end
	-- What the shelter wrote about it. The ones of older saves have no number: only what is said about their kind.
	function M.page(p: any): { string }
		local breed, one = kind_name(p), if p.seed then Shelter.about(p.kind, p.seed) else nil
		return { api.upper(name_of(p)), if one then string.format("%s, %s.\n%s\n\n%s", tr(breed), one.years, one.from, one.text) else tr(breed) .. ".\n\n" .. tr(Shelter.line(p.kind)) }
	end
	function M.follow(p: any, l: any, yes: boolean)
		l.follow, l.t, l.fresh = yes, 0, true
		Pets.told(l, yes)
		api.quiet(name_of(p) .. (if yes then " kommt mit." else " bleibt hier."), 3)
	end
	-- Setting them on somebody. Only those that walk with you, never during a mission, and never on your visitors or your own people.
	function M.pack(): { any } -- { p, l }
		local list = {}
		if api.on_mission() then return list end
		for _, p in api.st().pets do
			local l = live[p]
			if l and l.follow and l.h and FIERCE[p.kind] and api.exists(l.h) and not Pets.away(p) then table.insert(list, { p = p, l = l }) end
		end
		return list
	end
	local function fair(h: string?): boolean
		if not h or h == NONE or h == api.me() or not api.exists(h) or ours(h) or try("PED::IS_PED_HUMAN", "h->b", h) ~= true then return false end
		if try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) == true then return false end
		local group = try("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", h)
		return group == nil or group ~= try("PED::GET_PED_RELATIONSHIP_GROUP_HASH", "h->u32", api.me())
	end
	-- The person you look at; true: the game itself says so.
	function M.victim(): (string?, boolean)
		local out = buffer.create(16)
		for _, name in { "PLAYER::GET_PLAYER_TARGET_ENTITY", "PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT" } do
			if try(name, "i32,buf->b", 0, out) == true then
				local h = buffer.readstring(out, 0, 16)
				if fair(h) then return h, true end
			end
		end
		local ok, cx, cy, cz = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
		local ok_r, pitch, _, yaw = pcall(api.N, "CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
		if not ok or not ok_r or type(cx) ~= "number" or type(yaw) ~= "number" then return nil, false end
		local px, py, pz = api.pos(api.me())
		local from = dist(px, py, pz, cx, cy, cz) + 2
		for d = from, from + SIGHT_M, SIGHT_STEP do
			local h = closest(cx - math.sin(yaw) * math.cos(pitch) * d, cy + math.cos(yaw) * math.cos(pitch) * d, cz + math.sin(pitch) * d, 1.3 + d * 0.03)
			if h and fair(h) then
				local x, y, z = api.pos(h)
				if not api.clear_line or api.clear_line(cx, cy, cz, x, y, z + 0.4, 1) then return h, false end
				return nil, false
			end
		end
		return nil, false
	end
	-- Whom you look at, also our own visitors. The game says so while you hold the button for it.
	function M.person(): string?
		local out = buffer.create(16)
		for _, name in { "PLAYER::GET_PLAYER_TARGET_ENTITY", "PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT" } do
			if try(name, "i32,buf->b", 0, out) == true then
				local h = buffer.readstring(out, 0, 16)
				if h ~= NONE and h ~= api.me() and api.exists(h) and try("PED::IS_PED_HUMAN", "h->b", h) == true and try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) ~= true then return h end
			end
		end
		return nil
	end
	local fed: { [string]: boolean }, asked: { [string]: boolean }, asked_at = {}, {}, -1e9
	local function hand_over(h: string, name: string, more: () -> ())
		if api.st().snacks < 1 then return end
		api.st().snacks -= 1
		api.keep()
		fed[h] = true
		tell(string.format(tr("%s freut sich über den Snack."), name), 4)
		more()
	end
	-- What there is to say to that person: { { words, what it does } }, four at the most. Visitors at the camp, those who live there, and anybody else on foot.
	function M.rows_for(h: string): { any }
		local rows: { any } = {}
		local v = visit
		local snack = api.st().snacks > 0 and not fed[h]
		if v and v.stage == "here" and not v.g and (h == v.h or h == v.mate) then
			if v.talk and not v.talk.ended then table.insert(rows, { "Reden", function() if visit == v then v.talked, v.t = true, math.min(v.t, 20) api.talk.open(v.talk) end end }) end
			local name = if v.w then "Ranger " .. v.w.name elseif v.kind == "cop" then tr("Die Polizei") else tr("Die Person")
			if snack and v.kind ~= "cop" then table.insert(rows, { "Snack anbieten", function() hand_over(h, name, function() v.t = math.min(v.t, 20) if v.w then api.rangers.pleased(v.w) end end) end }) end
			if v.kind == "passer" then table.insert(rows, { "Verabschieden", function() if visit == v then api.city.say(v, "bye") leave(v) end end }) end
			return rows
		end
		local g = Guests.about(h)
		if g then
			if g.words then table.insert(rows, { g.words, g.talk }) end
			if snack then table.insert(rows, { "Snack anbieten", function() hand_over(h, g.name, function() g.wait() api.deeds.run("praise", { id = g.id, name = g.name, node = "" }) end) end }) end
			if not g.stays then table.insert(rows, { "Verabschieden", g.bye }) end
			return rows
		end
		if ours(h) or api.on_mission() or api.wanted() or try("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", h, false, false, false) == true then return rows end
		-- beside a stranger the game greets and insults with its own buttons, so there is room for one line: come along, or else where it is nice
		local c = api.camp()
		local x, y = api.pos(h)
		if not c or dist(x, y, 0, c.x, c.y, 0) > 90 then return rows end
		if (v or job or asked[h .. "camp"]) and not asked[h] and vise.time.clock() - asked_at > 45 then
			table.insert(rows, { "Nach einem schönen Platz fragen", function()
				asked[h], asked_at = true, vise.time.clock()
				if math.random() < 0.3 then tell("Die Person kennt sich hier leider auch nicht aus.", 4) return end
				local new, i = api.tip({})
				if new and i then tell(string.format(tr("Die Person schwärmt von %s und zeigt es dir auf der Karte."), tr(api.places[i][1])), 6) else tell("Alle Plätze, die der Person einfallen, kennst du schon.", 5) end
			end })
		end
		if not v and not job and not asked[h .. "camp"] then
			table.insert(rows, { "Ins Camp einladen", function()
				asked[h .. "camp"] = true
				if visit or job or not api.camp() or not api.exists(h) then return end
				if math.random() < 0.25 then tell("Die Person hat gerade keine Zeit.", 4) return end
				local px, py, pz = api.pos(h)
				try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
				try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, true)
				visit = { kind = "passer", h = h, x = px, y = py, z = pz, t = 0, stage = "coming", said = false, guest = true, name = if try("PED::IS_PED_MALE", "h->b", h) == true then "a_m_" else "a_f_" }
				log("visit: somebody you asked comes along")
				tell("Die Person kommt mit ins Camp.", 4)
			end })
		end
		return rows
	end
	function M.sic(h: string) for _, one in M.pack() do Pets.attack(one.p, one.l, h) end end
	function M.call_off() for p, l in live do Pets.call_off(p, l) end end
	-- For the app: all of them, how it stands with you, and their photos.
	function M.list(): { any }
		local out = {}
		for _, p in api.st().pets do
			local l, coat = live[p], coat_of(p)
			local c = if coat then COATS[p.kind][coat] else nil
			table.insert(out, { name = name_of(p), kind = tr(kind_name(p)), word = Pets.word(p, l), tier = Pets.tier(p), away = Pets.away(p), page = function() return M.page(p) end,
				photo = if c then { string.format("lib/camp_life_tiere_%d.jpg", c[3]), (c[4] * 409 + 2) / 2048, (c[5] * 204 + 2) / 1024, (c[4] * 409 + 407) / 2048, (c[5] * 204 + 202) / 1024 } else nil })
		end
		return out
	end
	function M.pet_menu(p: any)
		local function there(): any return if table.find(api.st().pets, p) then live[p] else nil end
		local l = there()
		local rows = Pets.rows(p, l, there)
		if l and l.h and (l.follow or Pets.comes(p, l)) then
			table.insert(rows, { if l.follow then "Bleib hier" else "Komm mit", function()
				local now = there()
				if now then M.follow(p, now, not now.follow) end
			end })
		end
		table.insert(rows, { "Steckbrief", function()
			local page: any, coat = M.page(p), coat_of(p)
			local c = if coat then COATS[p.kind][coat] else nil
			if c then page.picture = { string.format("lib/camp_life_tiere_%d.jpg", c[3]), (c[4] * 409 + 2) / 2048, (c[5] * 204 + 2) / 1024, (c[4] * 409 + 407) / 2048, (c[5] * 204 + 202) / 1024 } end
			api.window.book({ page })
		end })
		if not Pets.away(p) then table.insert(rows, { "Abgeben", function()
			show({ { string.format(tr("%s wirklich abgeben"), name_of(p)), function()
				local i = table.find(api.st().pets, p)
				if not i then return end
				table.remove(api.st().pets, i)
				api.keep()
				Pets.gone(p)
				if live[p] and live[p].h then -- it walks off and is gone once you don't see it
					local x, y, z = api.at_offset(live[p].h, 0, 60, 0)
					walk(live[p].h, x, y, z, 1.5)
					table.insert(gone, { h = live[p].h, t = 0 })
				end
				live[p] = nil
				api.quiet(name_of(p) .. " hat ein neues Zuhause.")
			end }, { "Doch nicht", function() end } })
		end }) end
		table.insert(rows, { "Zurück", function() end })
		show(rows, name_of(p), Pets.word(p, l), "pass")
	end

	-- Where the animals belong: at their bed or bowl in the camp, else a little beside the fire.
	function M.home(): any
		local c = api.camp()
		if not c then return nil end
		for _, f in { 84, 73 } do
			for _, item in c.list do if item.f == f and item.obj then return { x = item.x, y = item.y, z = c.floor, h = c.camper } end end
		end
		local x, y = api.at_offset(c.camper, 6.4, 0.6, 0)
		return { x = x, y = y, z = c.floor, h = c.camper }
	end
	local function vanish(l: any)
		if l.h and api.exists(l.h) then fade(l.h, true) end
		l.h, l.follow, l.t, l.act = nil, false, 0, nil
	end
	-- The camp goes: they go with it, except the one that walks with you; that one goes when you drive.
	function M.dissolve()
		for _, l in live do if not l.follow then vanish(l) end end
		Guests.dissolve()
	end
	local function tick_pets(dt: number)
		local home, px, py, pz = M.home(), api.pos(api.me())
		Pets.tick(dt)
		local pets = table.clone(api.st().pets) -- one may be lost on the way
		for p, l in live do if not table.find(pets, p) then vanish(l) live[p] = nil end end
		for i, p in pets do
			local l = live[p]
			if not l then l = { h = nil, follow = false, t = 0, tries = 0 } live[p] = l end
			if Pets.away(p) then vanish(l) continue end
			if l.h and not api.exists(l.h) then l.h = nil end
			if l.h and Pets.harm(p, l) then continue end
			if l.h then
				local x, y, z = api.pos(l.h)
				local far = dist(px, py, pz, x, y, z)
				if l.follow and (far > 60 or api.driving()) or not l.follow and (not home or far > 90) then
					if l.follow or api.driving() or not Pets.slips(p, l) then vanish(l) end
					continue
				end
				if Pets.steer(p, l, dt) then continue end
				l.t -= dt
				if not l.fresh and l.t > 0 then continue end
				if l.follow then
					if l.fresh or far > 5 then
						try("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY", "h,h,v3,f32,i32,f32,b,b,b,b,b->", l.h, api.me(), 0.8 + i * 0.4, -1.2, 0, 2.0, -1, 0.75, true, false, false, false, false)
					end
					l.t = 10
				elseif dist(x, y, 0, home.x, home.y, 0) > 14 then walk(l.h, home.x, home.y, home.z, 1.5) l.t = 6
				else roam(l.h, home.x, home.y, home.z, 5.0) l.t = 45 end
				l.fresh = false
			elseif home and not job and l.tries < 6 and dist(px, py, pz, home.x, home.y, home.z) < 60 then
				-- Beside the furniture. What the game finds no room for there, a bear above all, comes from out of sight and walks in.
				local x, y, z
				if l.tries == 0 and not ROOMY[KINDS[p.kind][1]] and not Pets.walks_in(p) then x, y, z = api.free_spot(home.x, home.y, i)
				else x, y, z = api.hidden_spot(home.x, home.y, home.z, 12, 26 + l.tries * 5) end
				if not (x and y and z) then continue end -- you look everywhere just now
				l.tries += 1
				make(KINDS[p.kind][1], x, y, z + 0.5, api.heading(home.h) + i, function(h)
					if not h then return end
					if live[p] ~= l or not table.find(api.st().pets, p) or not M.home() then delete(h) return end
					l.h, l.fresh, l.tries = h, true, 0
					Pets.born(p, l)
					fade(h, false)
					log(name_of(p) .. " is here")
				end, nil, p.kind, coat_of(p))
			elseif home and dist(px, py, pz, home.x, home.y, home.z) > 90 then l.tries = 0 -- a new visit
			end
		end
		Pets.done()
	end

	-- ---- visits at the camp -----------------------------------------------------------------------------------------------

	local function leave(v: any)
		if visit == v then visit = nil end
		wait = BETWEEN_S * (0.8 + math.random() * 0.8)
		if v.g then Guests.leave(v.g, v.x, v.y, v.z) return end
		for i, h in { v.h or "", v.mate or "" } do
			if #h == 16 and api.exists(h) then
				walk(h, v.x + i, v.y, v.z, if v.kind == "animal" or v.kind == "stray" then 2.0 else 1.0)
				table.insert(gone, { h = h, t = 0, w = if i == 1 then v.w else nil, ranger = v.w ~= nil })
			end
		end
	end
	-- A ranger you hurt defends himself or runs. The body stays where it is.
	local function let_go(h: string) try("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(h)) end
	local function strike_back(h: string, w: any)
		try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", h, false)
		if w == nil or api.rangers.fights(w) then try("TASK::TASK_COMBAT_PED", "h,h,i32,i32,i32,i32->", h, api.me(), 0, 0, -1, 0)
		else try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", h, api.me(), 0, "0x0000000000000000") end
	end
	local function dead(h: string): boolean return try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true) == true end
	api.lucia = api.lucia or function(): boolean return try("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) == 0xD058819F end
	api.talk, api.deeds = require("camp_life_talk")(api), require("camp_life_deeds")(api)
	api.give_pet = function(kind: number): boolean
		if #api.st().pets >= PETS_MAX or not KINDS[kind] then return false end
		local one: any
		for _ = 1, 8 do
			one = Shelter.about(kind, -math.random(Shelter.stories))
			if not has_name(one.called) then break end
		end
		return adopt({ kind = kind, name = one.name, seed = one.seed }, nil)
	end
	local sent: any = nil -- whom somebody has sent to you: { kind, tries }
	api.send = function(kind: string)
		local c = api.camp()
		if kind == "ranger" and c and api.city.here(c.x, c.y) then kind = "cop" end
		sent, ranger_done = { kind = kind, tries = 0 }, false
	end
	Guests = require("camp_life_guests")(api, { angry = function(h: string) table.insert(gone, { h = h, t = 0, angry = true }) end, walk = walk, roam = roam, delete = delete, fade = fade, let_go = let_go, dead = dead, closest = closest, real = real,
		making = function(): boolean return job ~= nil end,
		official = function(): boolean return visit ~= nil and visit.stage == "here" and (visit.kind == "ranger" or visit.kind == "cop" or visit.kind == "passer") end,
		make = function(name: string, x: number, y: number, z: number, h: number, done: (string?, boolean?) -> ()) make(name, x, y, z, h, done, "camper") end,
		pets = function(): { string }
			local list = {}
			for _, l in live do if l.h and api.exists(l.h) then table.insert(list, l.h) end end
			return list
		end }, api.guest_lines) -- other lines only in the tests
	api.guest_name, api.guest_node = Guests.name, Guests.node
	-- true: something has happened to the rangers here, the visit is over
	local function ranger_fate(v: any): boolean
		for i, h in { v.h, v.mate or "" } do
			if #h ~= 16 or not api.exists(h) then continue end
			local died = dead(h)
			if not died and not api.rangers.hurt_by_you(h) then continue end
			local other = if i == 1 then v.mate else v.h
			visit, wait = nil, BETWEEN_S * 2
			ranger_done = true
			if died then
				api.rangers.died(if i == 1 then v.w else nil, api.rangers.by_you(h))
				let_go(h)
			else
				if i == 1 then api.rangers.attacked(v.w) api.rangers.say(v.w, h, "hurt") end
				strike_back(h, if i == 1 then v.w else nil)
				table.insert(gone, { h = h, t = 0, w = if i == 1 then v.w else nil, ranger = true, angry = true })
			end
			if other and api.exists(other) then
				strike_back(other, nil)
				table.insert(gone, { h = other, t = 0, w = if i == 1 then nil else v.w, ranger = true, angry = true })
			end
			return true
		end
		return false
	end
	-- Which wild animal comes to a camp at x, y: near a place of the app one that lives there, in town only raccoons and opossums,
	-- anywhere else any of them. Its model, its number in KINDS, and what to call it when it is none of those.
	function M.wild_one(x: number, y: number, town: boolean): (string, number?, string?)
		local lives = if town then nil else api.reviews.wild(x, y)
		if lives then
			local m = lives[math.random(#lives)]
			for _, o in ONLY_WATCH do if o[1] == m then return m, nil, o[2] end end
			for i, k in KINDS do if k[1] == m then return m, i, nil end end
		end
		local i = if town then #ONLY_WATCH + math.random(2) else math.random(#ONLY_WATCH + #WILD)
		if i <= #ONLY_WATCH then return ONLY_WATCH[i][1], nil, ONLY_WATCH[i][2] end
		local w = WILD[i - #ONLY_WATCH]
		if not real(KINDS[w][1]) then w = one_of(WILD) end
		return KINDS[w][1], w, nil
	end
	-- Whoever is here because of you looks at you, wherever you go: the game's turn is done once and then forgotten.
	local function face(v: any, dt: number)
		v.turn, v.look = (v.turn or 0) - dt, (v.look or 0) - dt
		local look = v.look <= 0 -- the head does the rest: the body leaves up to 30 degrees
		if look then v.look = 4 end
		local turned = false
		local px, py = api.pos(api.me())
		for _, h in { v.h or "", v.mate or "" } do
			if #h ~= 16 or not api.exists(h) then continue end
			local x, y = api.pos(h)
			local d = dist(px, py, 0, x, y, 0)
			if look and d < 15 then try("TASK::TASK_LOOK_AT_ENTITY", "h,h,i32,b,i32,u64->", h, api.me(), 6000, false, 0, 0) end
			if d < 0.3 or v.turn > 0 then continue end
			local off = (math.atan2(-(px - x), py - y) - api.heading(h) + math.pi) % (2 * math.pi) - math.pi
			if math.abs(off) > 0.35 then
				try("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", h, api.me(), -1, 0, 0, 0)
				turned = true
			end
		end
		if turned then v.turn = 1.2 end
	end
	-- true: a ranger or the police stand before you and wait for an answer; what the camp has to offer keeps quiet meanwhile.
	function M.calls(): boolean
		local v = visit
		if not v or v.stage ~= "here" or v.kind ~= "ranger" and v.kind ~= "cop" or not v.h or not api.exists(v.h) then return false end
		if v.talk and v.talk.ended then return false end
		local open = if v.w then v.w.due and not v.w.settled else not v.settled
		if v.talked and not open then return false end
		local px, py, pz = api.pos(api.me())
		local x, y, z = api.pos(v.h)
		return dist(px, py, pz, x, y, z) < (if v.mate then 5.5 else TALK_M) + 0.4
	end
	-- They come from where you can't see them, and only then.
	function M.start(kind: string): boolean
		local c = api.camp()
		if not c or visit or job then return false end
		local x, y, z = api.hidden_spot(c.x, c.y, c.floor, 28, 60)
		if not (x and y and z) then return false end
		local v: any = { kind = kind, x = x, y = y, z = z, t = 0, stage = "coming", said = false }
		local name
		local town = api.city.here(c.x, c.y)
		if kind == "stray" then
			v.pet = one_of(STRAYS)
			name = KINDS[v.pet][1]
		elseif kind == "animal" then
			name, v.pet, v.words = M.wild_one(c.x, c.y, town)
		elseif kind == "camper" then
			v.who = Guests.pick()
			if not v.who then return false end -- nobody who would come to you
			name = Guests.model(v.who.ids[1])
		elseif kind == "cop" or kind == "passer" then name = api.city.model(kind)
		else
			v.w = api.rangers.visitor(c.x, c.y, api.wild())
			if not v.w then return false end
			name = v.w.model
		end
		v.name = name
		if v.pet and COATS[v.pet] then v.coat = math.random(math.min(3, #COATS[v.pet])) end
		visit = v
		make(name, x, y, z + 0.5, 0, function(h, seen)
			if visit ~= v or not api.camp() then delete(h) if visit == v then visit = nil end return end
			if not h then
				visit = nil
				wait = if seen then 2 else 60
				if v.w and not seen then api.rangers.no_model = true end -- the other model then
				return
			end
			v.h = h
			log("visit: " .. kind .. " " .. name)
			if v.w then api.rangers.dress(v.w, h) end
			if v.who then v.g = Guests.begin(v.who, h) end
			if v.w and v.w.pair and api.unseen(x + 1.2, y, z) then
				make(name, x + 1.2, y, z + 0.5, 0, function(m)
					if not m then return end
					if visit == v then v.mate = m else delete(m) end
				end, "ranger")
			end
		end, kind, v.pet, v.coat)
		return true
	end
	-- What the player does without in the settings does not come.
	local KIND = { animal = "animals", stray = "animals", camper = "campers", ranger = "rangers", cop = "rangers", passer = "passers" }
	local function welcome(kind: string): boolean return Options.visitors and (Options :: any)[KIND[kind]] ~= false end
	local function choose_kind(): string?
		local hour = api.hour()
		local night = hour >= 21 or hour < 6
		local w = if night then { animal = 55, stray = 25, ranger = 10, camper = 10 } else { animal = 12, stray = 25, ranger = 0, camper = 45 }
		local mood = api.deeds.mood() -- it gets around how you treat people
		w.camper *= if mood > 0 then 1.6 elseif mood < 0 then 0.4 else 1
		if vise.storage.get("no_visits") then w.camper = 0 end -- the sign says so; animals and the ranger can't read it
		local c = api.camp()
		w.ranger = if ranger_done or not c then 0 else api.rangers.weight(c.x, c.y, api.wild(), night)
		w.passer, w.cop = 0, 0
		if c and api.city.here(c.x, c.y) then
			w.animal = if night then 30 else 5
			if api.wild() then w.ranger, w.camper = 0, 0 end -- on a camp site in town they come as well
			w.passer, w.cop = api.city.weights(night, api.wild(), vise.storage.get("no_visits") == true, ranger_done)
		end
		for k in KIND do if not welcome(k) then w[k] = 0 end end
		if w.animal + w.stray + w.ranger + w.camper + w.passer + w.cop <= 0 then return nil end
		local r = math.random() * (w.animal + w.stray + w.ranger + w.camper + w.passer + w.cop)
		for _, k in { "animal", "stray", "ranger", "camper", "passer", "cop" } do
			r -= w[k]
			if r < 0 then return k end
		end
		return "animal"
	end
	-- For the conversation with somebody official or a passer-by: do they still stand there, and what is done once it is over.
	local function here(v: any): () -> boolean return function(): boolean return visit == v and v.stage == "here" and api.exists(v.h) end end
	local function over(v: any): () -> ()
		return function()
			if visit ~= v then return end
			if v.kind ~= "passer" then ranger_done = true end
			leave(v)
		end
	end
	local function tick_visit(dt: number)
		for i = #gone, 1, -1 do
			local g = gone[i]
			g.t += dt
			if not api.exists(g.h) then table.remove(gone, i)
			elseif g.ranger and dead(g.h) then
				api.rangers.died(g.w, api.rangers.by_you(g.h))
				let_go(g.h)
				table.remove(gone, i)
			elseif g.ranger and not g.angry and api.rangers.hurt_by_you(g.h) then
				g.angry, g.t = true, 0
				if g.w then api.rangers.attacked(g.w) api.rangers.say(g.w, g.h, "hurt") end
				strike_back(g.h, g.w)
			elseif g.angry then
				if g.t > 90 then
					local x, y, z = api.pos(g.h)
					if api.unseen(x, y, z) then delete(g.h) table.remove(gone, i) elseif g.t > 240 then let_go(g.h) table.remove(gone, i) end
				end
			elseif g.t > 12 then
				local x, y, z = api.pos(g.h)
				if api.unseen(x, y, z) or g.t > 240 then delete(g.h) table.remove(gone, i)
				elseif g.t > (g.more or 30) then -- still in sight: further away
					g.more = g.t + 25
					local px, py = api.pos(api.me())
					local d = math.max(1, dist(x, y, 0, px, py, 0))
					walk(g.h, x + (x - px) / d * 60, y + (y - py) / d * 60, z, 1.0)
				end
			end
		end
		local c = api.camp()
		if not c or c.camper ~= camp_of then -- another camp, or none
			if visit then leave(visit) end
			camp_of, wait, ranger_done = if c then c.camper else nil, FIRST_S, false
			api.city.new_camp()
			return
		end
		local px, py, pz = api.pos(api.me())
		local quiet = api.on_mission() or api.wanted()
		if not visit then
			if quiet or api.busy() or dist(px, py, pz, c.x, c.y, c.z) > 25 then return end
			wait -= dt * Options.often
			if sent and not welcome(sent.kind) then sent = nil end
			if sent then wait = math.min(wait, 20) end
			if wait <= 0 then
				local kind = if sent then sent.kind else choose_kind()
				if not kind then wait = 30 return end -- nobody who may
				local comes = M.start(kind)
				wait = if comes then 30 else 2
				if sent then
					sent.tries += 1
					if comes and visit then visit.sent = true if visit.w then visit.w.sent = true end end
					if comes or sent.tries > 15 then sent = nil end
				end
			end
			return
		end
		local v = visit
		if not v.h then return end
		if v.w and ranger_fate(v) then return end
		if v.g and Guests.struck(v.g) then visit, wait = nil, BETWEEN_S * 2 return end
		if (v.kind == "cop" or v.kind == "passer" or v.kind == "camper") and api.exists(v.h) and (dead(v.h) or api.rangers.hurt_by_you(v.h)) then
			-- not ours any more: the game's police and its people know what to do
			visit, wait = nil, BETWEEN_S * 2
			if v.kind == "cop" then ranger_done = true end
			if not dead(v.h) then
				try("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", v.h, false)
				if v.kind == "cop" then try("TASK::TASK_COMBAT_PED", "h,h,i32,i32,i32,i32->", v.h, api.me(), 0, 0, -1, 0)
				else try("TASK::TASK_FLEE_PED", "h,h,i32,u64->", v.h, api.me(), 0, "0x0000000000000000") end
			end
			let_go(v.h)
			return
		end
		if quiet or not api.exists(v.h) or try("PED::IS_PED_DEAD_OR_DYING", "h,b->b", v.h, true) == true or dist(px, py, pz, c.x, c.y, c.z) > 70 then leave(v) return end
		local person = v.kind == "camper" or v.kind == "ranger" or v.kind == "cop" or v.kind == "passer"
		if v.g and v.stage == "here" then
			local now = Guests.visit(v.g, dt, api.busy())
			if now == "goes" then leave(v) elseif now == "stays" then visit, wait = nil, BETWEEN_S end
			return
		end
		if not (person and v.stage == "here" and api.busy()) then v.t += dt end -- while you choose, nobody loses patience
		if person and v.stage == "here" then face(v, dt) end
		local x, y, z = api.pos(v.h)
		if v.stage == "coming" then
			local tx, ty, tz = px, py, pz
			if not person then tx, ty, tz = api.at_offset(c.camper, 7.0, 1.0, 0) end
			local d = dist(x, y, 0, tx, ty, 0)
			if d < (if v.w and api.rangers.heat() >= 85 then 5 elseif person then STOP_M else 4) then
				v.stage, v.t = "here", 0
				api.diary.visit(v.kind, if v.w then v.w.no else v.pet)
				if person then
					try("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", v.h, api.me(), -1, 0, 0, 0)
					api.quiet(v.kind .. " is at the camp")
					if v.w then
						if v.mate then try("TASK::TASK_TURN_PED_TO_FACE_ENTITY", "h,h,i32,f32,f32,f32->", v.mate, api.me(), -1, 0, 0, 0) end
						v.talk = api.rangers.meet(v.w, v.h, here(v), over(v))
						return
					end
					if v.kind == "cop" or v.kind == "passer" then v.talk = api.city.meet(v, here(v), over(v)) return end
					if v.g then Guests.arrive(v.g) return end
				else
					roam(v.h, tx, ty, tz, 4.0)
					api.quiet((if v.kind == "stray" then "Ein Streuner ist am Camp: " else "Tierbesuch am Camp: ") .. (v.words or KINDS[v.pet][2]) .. ".")
				end
			elseif v.t > 120 then leave(v)
			elseif not v.go or v.t - v.go > 2.5 then v.go = v.t walk(v.h, tx, ty, tz, 1.0) if v.mate then walk(v.mate, tx + 3, ty + 2, tz, 1.0) end if v.g then Guests.coming(v.g, tx, ty, tz) end end
		elseif v.t > 40 and not v.reminded and (v.kind == "cop" and not v.settled or v.w and v.w.due and not v.w.settled) then
			v.reminded = true
			if v.w then api.rangers.say(v.w, v.h, "remind") else api.city.say(v, "remind") end
		elseif v.t > (if v.kind == "ranger" or v.kind == "cop" then 75 elseif person then 120 else 100) then
			if v.w or v.kind == "cop" or v.kind == "passer" then
				if v.kind ~= "passer" then ranger_done = true end
				local art, stars = (if v.w then api.rangers else api.city).leaves(v.w or v)
				local function star()
					if stars == 0 then return end
					if try("PLAYER::GET_MAX_WANTED_LEVEL", "->i32") == 0 then log("no star will come: something keeps the highest wanted level at 0, for example \"never wanted\" in a trainer") end
					try("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", api.me(), stars)
				end
				if v.w then api.rangers.say(v.w, v.h, art, star) else api.city.say(v, art, star) end
			end
			leave(v)
		end
	end
	-- ---- for the main script ----------------------------------------------------------------------------------------------

	-- An animal's words are on its head, not in the air above it: a little over the middle of its body, by its size.
	local heads: { [any]: number } = {}
	local function head_of(h: string): number
		local m = api.model_of(h)
		if not heads[m] then
			local lo, hi = buffer.create(16), buffer.create(16)
			try("MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", m, lo, hi)
			heads[m] = math.clamp(buffer.readf32(hi, 8) * 0.35, 0.02, 0.2)
		end
		return heads[m]
	end
	-- at(key, x, y, z, how near, words, what it does, the one its words go with, a place for them instead, how far above its middle)
	function M.wants(at: any)
		for i, p in api.st().pets do
			local l = live[p]
			if l and l.h and api.exists(l.h) then
				local x, y, z = api.pos(l.h)
				at("pet" .. i, x, y, z, 1.7, name_of(p), function() M.pet_menu(p) end, l.h, nil, head_of(l.h))
			end
		end
		Guests.wants(at)
		api.deeds.wants(at)
		local v = visit
		if v and v.h and v.stage == "here" and not v.g and api.exists(v.h) then
			local x, y, z = api.pos(v.h)
			if v.talk then
				if not v.talk.ended then
					local words = if v.talked then "Weiterreden" elseif v.kind == "cop" then "Mit der Polizei reden" elseif v.w then string.format(tr("Mit Ranger %s reden"), v.w.name) else "Reden"
					at("visit", x, y, z, if v.mate then 5.5 else TALK_M, words, function()
						if visit ~= v then return end
						v.talked, v.t = true, math.min(v.t, 20)
						api.talk.open(v.talk)
					end, v.h)
				end
			elseif v.pet then at("visit", x, y, z, 2.6, "Füttern und aufnehmen", function() if visit == v then feed_first(v.pet, v.h, v.coat) end end, v.h, nil, head_of(v.h)) end
		end
		-- a stray anywhere in the world
		if #api.st().pets < PETS_MAX then
			local x, y, z = api.at_offset(api.me(), 0, 1.6, -0.4)
			local h = closest(x, y, z, 1.5)
			if h and not ours(h) then
				local k = kind_of(h)
				if k and (KINDS[k].stray or k == 20) then
					local ax, ay, az = api.pos(h)
					at("stray", ax, ay, az, 2.6, "Streuner füttern und aufnehmen", function() if api.exists(h) then feed_first(k, h) end end, h, nil, head_of(h))
				end
			end
		end
	end
	function M.tick(dt: number) tick_pets(dt) tick_visit(dt) Guests.tick(dt) api.talk.tick(dt) api.deeds.tick(dt) api.rangers.tick(dt, ours) end
	-- Everything away: another save, or the script ends.
	function M.clear()
		for _, l in live do delete(l.h) end
		api.talk.shut()
		Guests.clear()
		api.deeds.clear()
		for _, f in fades do if f.out then delete(f.h) end end
		for _, c in coats do try("MISC::_RELEASE_OUTFIT_REQUEST", "h->", c.req) end
		fades, coats = {}, {}
		if visit then delete(visit.h) delete(visit.mate) end
		for _, g in gone do delete(g.h) end
		Pets.clear()
		M.petmenu.clear()
		live, visit, job, gone, camp_of = {}, nil, nil, {}, nil
	end
	-- The number of the story takes two signs in the save, 0 to z; the save is nearly full.
	local SIGNS = "0123456789abcdefghijklmnopqrstuvwxyz"
	local function short(n: number): string
		local d, out = math.abs(n), ""
		repeat out, d = string.sub(SIGNS, d % 36 + 1, d % 36 + 1) .. out, d // 36 until d == 0
		return (if n < 0 then "-" else "") .. out
	end
	local function long(text: string?): number?
		local minus, signs = string.match(text or "", "^(%-?)(%w%w?%w?)$")
		local n = tonumber(signs or "", 36)
		return if n and minus == "-" then -n else n
	end
	-- kind.name.coat.number of the story; what is not known at the end is left out, as in saves from before.
	function M.encode(pets: { any }): string
		local out = {}
		for _, p in pets do
			table.insert(out, p.kind .. "." .. (if type(p.name) == "string" then "~" .. p.name else tostring(p.name))
				.. (if p.coat or p.seed then "." .. (p.coat or "") else "") .. (if p.seed then "." .. short(p.seed) else ""))
		end
		return table.concat(out, ":")
	end
	function M.decode(text: string): { any }
		local pets = {}
		if text ~= "" then for _, t in string.split(text, ":") do
			local f = string.split(t, ".")
			local k, n = tonumber(f[1]), if string.sub(f[2] or "", 1, 1) == "~" then string.sub(f[2], 2) else tonumber(f[2])
			if k and n and KINDS[k] and #pets < PETS_MAX then table.insert(pets, { kind = k, name = n, coat = tonumber(f[3] or ""), seed = long(f[4]) }) end
		end end
		return pets
	end
	Pets = require("camp_life_pets")(api, { shelter = Shelter, id = function(p: any): string return M.encode({ p }) end, read = function(text: string): any return M.decode(text)[1] end,
		name = name_of, home = M.home, live = function(): any return live end, walk = walk, delete = delete })
	api.pets = Pets
	M.petmenu = require("camp_life_petmenu")(api, { live = function(): any return live end, comes = Pets.comes, stroke = Pets.stroke, praise = Pets.praise, scold = Pets.scold, follow = M.follow,
			name = name_of, pack = M.pack, victim = M.victim, person = M.person, rows_for = M.rows_for, sic = M.sic, attacks = Pets.attacks, call_off = M.call_off,
		pets = function(p: any): boolean return p.kind <= 32 end }) -- dogs and cats
	M.mine = ours -- for other mods: hands off
	M.livings = function(): any return live end -- for the tests
	M.guests = Guests
	M.next_visit = function(s: number) wait = s end -- for the tests
	return M
end
