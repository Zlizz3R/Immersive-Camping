-- Immersive Camping: the campers themselves, for the app on the phone. Which ones there are and what they cost; buying one, registering
-- one you found, having yours brought or mended, a new one for a wreck, selling. Where each one stands, its camp and its paint
-- stay with the main script. There is one driver, so one thing is under way at a time; nothing appears or goes under your eyes,
-- and only what has arrived is paid for.
--
-- What is needed beyond the old save lies in a save entry of its own, because "Camp Life" is nearly full: the campers bought
-- after the first one of each kind, the names, the favourite places and today's free deliveries.
local tr = require("camp_life_text")
local BLOB = "Camp Life Camper"
-- In the order of CAMPERS. fee: what the game itself takes for registering that model. A caravan can't be registered in the
-- game; its fee is ours, as much as the cheapest car's.
local ABOUT = {
	{ short = "Journey", kind = "Wohnmobil", fee = 4250, ad = "Riecht nach Abenteuer. Und nach Vorbesitzer." },
	{ short = "Moocher", kind = "Wohnmobil", fee = 10750, ad = "Viel Platz, viel Teppich, viel Charakter." },
	{ short = "Voyager", kind = "Wohnwagen", fee = 1400, ad = "Kein Motor, also auch kein Motorschaden." },
	{ short = "Trotter", kind = "Wohnmobil", fee = 30900, ad = "Das Schlachtschiff. Einparken lernt man mit der Zeit." },
}
local REPLACE_PRICE, SOLD_FOR = 500, 0.5 -- a new one for a wreck; what the dealer gives back of the price
local FREE_A_DAY = 3 -- deliveries; then a hundred dollars and the way, as Scooter Bros takes it
local TRIES, NEAR_M = 30, 45

return function(api: any): any
	local M: any = { free_a_day = FREE_A_DAY, replace_price = REPLACE_PRICE }
	local try, dist, log = api.try, api.dist, api.log
	local order: any = nil -- { k = "buy", "swap", "bring" or "mend", slot, model, price, free, wait, tries, patience, load }
	local selling: { [string]: boolean } = {} -- fetched as soon as you are away
	local written: string? = nil

	local function st(): any return api.st() end
	local function is_own(slot: string): boolean return string.sub(slot, 1, 3) == "own" end
	local function is_van(slot: string): boolean return string.find(slot, "van", 1, true) ~= nil end
	local function away(x: number, y: number, z: number): number
		local px, py, pz = api.pos(api.me())
		return dist(px, py, pz, x, y, z)
	end
	local function money(n: number): string
		local s = string.format("%d", math.abs(n))
		local dot = if tr.german() then "." else ","
		return (if n < 0 then "-$" else "$") .. (if #s > 6 then string.sub(s, 1, -7) .. dot .. string.sub(s, -6, -4) .. dot .. string.sub(s, -3) elseif #s > 3 then string.sub(s, 1, -4) .. dot .. string.sub(s, -3) else s)
	end
	M.money, M.is_own, M.is_van = money, is_own, is_van

	-- ---- the models -----------------------------------------------------------------------------------------------------------

	local models: { [string]: any } = {}
	for i, c in api.campers do
		local a: any = ABOUT[i]
		models[c.model] = { no = i, model = c.model, name = c.name, price = c.price, fee = a.fee, total = c.price + a.fee, short = a.short, kind = a.kind, van = a.kind == "Wohnwagen", ad = a.ad, own = 0, kept = 0 }
	end
	function M.model(model: string): any return models[model] end
	-- Every model there is, the cheapest first; own: how many of it are bought, kept: how many you only found.
	function M.models(): { any }
		local list = {}
		for _, m in models do
			m.own, m.kept = 0, 0
			for _, n in api.slots do
				if st()[n].model == m.model then if is_own(n) then m.own += 1 else m.kept += 1 end end
			end
			table.insert(list, m)
		end
		table.sort(list, function(a, b) return a.total < b.total end)
		return list
	end
	-- How many more of that kind can be bought.
	function M.room(van: boolean): number
		local n = 0
		for _, slot in api.slots do if is_own(slot) and is_van(slot) == van and st()[slot].model == "" then n += 1 end end
		return n
	end
	-- What the dealer tells about a model; the game is asked for its length and seats, so nothing of it is made up.
	local facts: { [string]: any } = {}
	function M.facts(model: string): any
		local f = facts[model]
		if f then return f end
		f = { bed = api.bed_known(model) }
		local lo, hi = buffer.create(16), buffer.create(16)
		if pcall(api.N, "MISC::GET_MODEL_DIMENSIONS", "u64,buf,buf->", model, lo, hi) then
			local l = buffer.readf32(hi, 4) - buffer.readf32(lo, 4)
			if l == l and l > 3 and l < 25 then f.length = l end
		end
		local seats = try("VEHICLE::GET_VEHICLE_MODEL_NUMBER_OF_SEATS", "u64->i32", model)
		if type(seats) == "number" and seats > 0 and seats < 20 then f.seats = seats end
		local x, back, front, n = 0, 0, 0, 0 -- the camp it comes with: how far it reaches beside the camper
		for _, e in api.standard[model] or {} do
			n += 1
			x, back, front = math.max(x, e[2]), math.min(back, e[3]), math.max(front, e[3])
		end
		f.wide, f.deep, f.things = math.ceil(front - back + 1), math.ceil(x - 1.2 + 1), n
		if f.length then facts[model] = f end -- else it is asked again next time
		return f
	end

	-- ---- yours --------------------------------------------------------------------------------------------------------------------

	local function name_of(slot: string): string
		local s = st()[slot]
		return st().names[slot] or if models[s.model] then models[s.model].short else "Camper"
	end
	M.name_of = name_of
	-- Every camper that is kept: { slot, model, name, own, lost, x, y, z, d, here = it is in the world, job, selling }.
	function M.mine(): { any }
		local list = {}
		for _, n in api.slots do
			local s = st()[n]
			if s.model == "" then continue end
			local h = api.live(n).h
			local x, y, z = s.x, s.y, s.z
			if h and api.exists(h) then x, y, z = api.pos(h) else h = nil end
			table.insert(list, { slot = n, model = s.model, name = name_of(n), called = st().names[n] ~= nil, own = is_own(n), van = is_van(n), lost = s.lost == 1, camp = s.camp == 1, reg = s.reg ~= nil,
				x = x, y = y, z = z, d = away(x, y, z), h = h, used = s.used, job = if order and order.slot == n then order.k else nil, selling = selling[n] == true })
		end
		table.sort(list, function(a, b) return if a.own ~= b.own then a.own else a.used > b.used end)
		return list
	end
	function M.one(slot: string): any
		for _, c in M.mine() do if c.slot == slot then return c end end
		return nil
	end
	function M.order(): any return order end
	function M.rename(slot: string, text: string)
		text = string.gsub(text, "[^%w \x80-\xFF%-]", "")
		st().names[slot] = if text ~= "" then text else nil
		api.keep()
	end

	-- ---- money ---------------------------------------------------------------------------------------------------------------------

	local function today(): number
		return ((try("CLOCK::GET_CLOCK_YEAR", "->i32") or 0) * 12 + (try("CLOCK::GET_CLOCK_MONTH", "->i32") or 0)) * 31 + (try("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32") or 0)
	end
	function M.free_left(): number
		local f = st().free
		if f.day ~= today() then f.day, f.used = today(), 0 end
		return math.max(0, FREE_A_DAY - f.used)
	end
	-- What it costs to have this one brought: dollars, and whether it is one of the free ones.
	function M.quote(slot: string): (number, boolean)
		if M.free_left() > 0 then return 0, true end
		local s = st()[slot]
		return math.floor(100 + away(s.x, s.y, s.z) * 0.11 + 0.5), false
	end
	-- How broken one is, 0 to 1, and what a workshop takes for it: the prices of the game's own.
	function M.damage(h: string?): (number, any)
		if not h or not api.exists(h) then return 0, nil end
		local function share(name: string): number
			local v = try(name, "h->f32", h)
			return if type(v) == "number" and v == v then math.clamp(v, 0, 1) else 1
		end
		local d = { engine = share("VEHICLE::GET_VEHICLE_ENGINE_HEALTH"), body = share("VEHICLE::GET_VEHICLE_BODY_HEALTH"), tyres = 0 }
		for i = 0, 7 do if try("VEHICLE::IS_VEHICLE_TYRE_BURST", "h,i32,b->b", h, i, false) == true then d.tyres += 1 end end
		local all = (1 - d.engine) * 0.5 + (1 - d.body) * 0.5 + d.tyres * 0.03
		return (if all < 0.03 then 0 else math.min(all, 1)), d
	end
	function M.mend_price(slot: string): number
		local d = M.damage(api.live(slot).h)
		return if d == 0 then 0 else math.floor(math.clamp(160 + d * (if is_van(slot) then 9000 else 24000) * 0.0145, 160, 2770) + 0.5)
	end

	-- ---- messages ------------------------------------------------------------------------------------------------------------------

	-- The game's own card for a message on the phone; it shows about forty signs and cuts the rest.
	local badge: any = nil
	local function card(text: string)
		text = tr(text)
		log("message: " .. text)
		if badge == nil then
			local ok, key = pcall(vise.gameui.picture_load, "lib/camp_life_icon.png", "camp_life_card")
			badge = if ok and type(key) == "string" then key else false
		end
		local ok, id = pcall(vise.gameui.notice, "card", "Immersive Camping", text, if badge then badge else nil, 5)
		if not ok or type(id) ~= "number" then pcall(vise.subtitle.show, text, 5000) end
	end
	M.card = card

	-- ---- a place for it --------------------------------------------------------------------------------------------------------------

	local function on_road(x: number, y: number, z: number): boolean return try("PATH::IS_POINT_ON_ROAD", "v3->b", x, y, z) == true end
	local degrees = false -- does the game tell the heading of a road in degrees? Known as soon as one is beyond a full turn
	-- No other car on it. ahead: this much room in front as well, so that a car can be backed up to a caravan.
	local function empty(x: number, y: number, z: number, h: number, half: number, ahead: number): boolean
		local at = -half
		while at <= half + ahead do
			for _, f in { 70, 0 } do
				local v = try("VEHICLE::GET_CLOSEST_VEHICLE", "v3,f32,u64,i32->h", x - math.sin(h) * at, y + math.cos(h) * at, z, 3.0, 0, f)
				if api.exists(v) then return false end
			end
			at += 2.5
		end
		return true
	end
	-- Level ground under all four corners of it: the height of the place, or nil.
	local function level(x: number, y: number, z: number, h: number, half: number, wide: number): number?
		local low, high = math.huge, -math.huge
		for _, a in { -half, 0, half } do for _, b in { -wide, wide } do
			local g = api.ground_z(x - math.sin(h) * a + math.cos(h) * b, y + math.cos(h) * a + math.sin(h) * b, z + 1)
			if not g then return nil end
			low, high = math.min(low, g), math.max(high, g)
		end end
		if high - low > 0.35 + half * 0.12 or math.abs(low - z) > 1.2 then return nil end
		return api.ground_z(x, y, z + 1)
	end
	-- Beside a road, from to to metres away and out of your sight: on the verge where it is level and free, else at the edge of the
	-- road. nil when this try found none; it is tried again a moment later.
	function M.spot(px: number, py: number, pz: number, from: number, to: number, model: string): (number?, number?, number?, number?)
		local half, wide, van = (M.facts(model).length or 9) / 2, 1.35, models[model].van
		for _ = 1, 5 do
			local a, d = math.random() * 2 * math.pi, from + math.random() * (to - from)
			local out, turn = buffer.create(16), buffer.create(16)
			if try("PATH::GET_CLOSEST_VEHICLE_NODE_WITH_HEADING", "v3,buf,buf,i32->b", px + math.cos(a) * d, py + math.sin(a) * d, pz, out, turn, 1) ~= true then continue end
			local nx, ny, nz, h = buffer.readf32(out, 0), buffer.readf32(out, 4), buffer.readf32(out, 8), buffer.readf32(turn, 0)
			if not (nx == nx and ny == ny and nz == nz and h == h) then continue end
			if math.abs(h) > 6.4 then degrees = true end
			if degrees then h = math.rad(h) end
			local rx, ry, edge = math.cos(h), math.sin(h), 0 -- to the right until the road ends
			while edge < 14 and on_road(nx + rx * (edge + 0.5), ny + ry * (edge + 0.5), nz) do edge += 0.5 end
			for _, side in if edge >= 14 then { 0 } else { edge + wide + 0.4, math.max(0, edge - wide - 0.35) } do
				local x, y = nx + rx * side, ny + ry * side
				local far = dist(x, y, 0, px, py, 0)
				if far < from * 0.6 or far > to * 1.5 or math.abs(nz - pz) > 25 or not api.unseen(x, y, nz) then continue end
				local g = level(x, y, nz, h, half, wide)
				local verge = side > edge
				if verge then
					if not g or on_road(x, y, nz) then continue end
					local bx, by, fx, fy = x + math.sin(h) * half, y - math.cos(h) * half, x - math.sin(h) * half, y + math.cos(h) * half
					local free = true -- no wall, no tree: looked along both sides, low and high
					for _, b in { -wide, wide } do for _, up in { 0.8, 2.4 } do
						if not api.clear_line(bx + rx * b, by + ry * b, g + up, fx + rx * b, fy + ry * b, g + up) then free = false end
					end end
					if not free then continue end
				end
				if empty(x, y, nz, h, half, if van then 7 else 0) then return x, y, g or nz, h end
			end
		end
		return nil
	end

	-- ---- what can be ordered -----------------------------------------------------------------------------------------------------------

	-- Each answers true, or false and why not, in words for the app.
	local function no_driver(): string?
		if order then return "Der Fahrer ist gerade unterwegs." end
		if api.wanted() then return "Nicht, solange dich die Polizei sucht." end
		if api.on_mission() then return "Nicht mitten in einem Auftrag." end
		return nil
	end
	local function enough(price: number): string?
		local credit = st().credit
		local have = api.bank(price - credit)
		if have < 0 then return "Das Konto ist gerade nicht erreichbar." end
		have += credit
		return if have < price then string.format(tr("Dir fehlen %s."), money(price - have)) else nil
	end
	-- Money back to you. What neither the account nor the pocket has room for stays with the dealer: it counts at the next
	-- purchase, and is handed over as soon as there is room.
	local function pay_out(amount: number)
		local left = api.give(amount)
		log(string.format("paid out %d, %d stay with the dealer", amount - left, left))
		st().credit += left
	end
	-- Up to version 53 there were things to fix to a camper ("Ausbau"). They are in the camp now, sold in the catalogue: what was paid for them comes back, once.
	local FITTED = { solar = 2400, boards = 900, luggage = 600, dish = 750, flamingo = 350, gator = 350, wheel = 800, cans = 250, stacks = 1600, horns = 400, flag_us = 200, flag_le = 200, lights = 500 }
	function M.refund()
		local sum = 0
		for _, n in api.slots do
			local t = vise.storage.get("mounts_" .. n)
			if type(t) == "table" and type(t.has) == "string" then
				for key in string.gmatch(t.has, "[%w_]+") do sum += FITTED[key] or 0 end
			end
			if t ~= nil then vise.storage.set("mounts_" .. n, nil) end
		end
		if sum == 0 then return end
		pay_out(sum)
		log("the fittings are no more, paid back " .. sum)
		api.tell(string.format(tr("Der Ausbau am Camper steht jetzt als Zubehör im Campingkatalog. Du bekommst %s zurück."), money(sum)), 9)
	end
	-- How a price is paid: the dealer's credit first, then the account, the rest in cash.
	function M.split(price: number): { credit: number, bank: number, cash: number, left: number }
		local b, p = api.purse()
		b, p = math.max(0, b), math.max(0, p)
		local credit = math.min(st().credit, price)
		local from_bank = math.min(b, price - credit)
		return { credit = credit, bank = from_bank, cash = price - credit - from_bank, left = b - from_bank }
	end
	function M.credit(): number return st().credit end
	local function begin(k: string, slot: string?, model: string, price: number, free: boolean?)
		order = { k = k, slot = slot, model = model, price = price, free = free, wait = 1, tries = 0, patience = 0, load = 0 }
		log(string.format("ordered: %s, %s, %d dollars", k, models[model].name, price))
	end
	-- Why a model can't be bought now; nil: it can.
	function M.why_not(model: string): string?
		local m = models[model]
		if M.room(m.van) == 0 then return if m.van then "Mehr Wohnwagen gehen nicht." else "Mehr Wohnmobile gehen nicht." end
		return no_driver() or enough(m.total)
	end
	function M.buy(model: string): (boolean, string)
		local why = M.why_not(model)
		if why then return false, why end
		begin("buy", nil, model, models[model].total)
		return true, "Gekauft! Er wird gerade gebracht."
	end
	function M.bring(slot: string): (boolean, string)
		local c = M.one(slot)
		if not c then return false, "Den gibt es nicht mehr." end
		if c.lost then return false, "Er ist Schrott." end
		if c.reg then return false, "Den bringt dir Scooter Bros." end
		if c.h and c.h == api.current_vehicle() then return false, "Du sitzt gerade drin." end
		if c.d < NEAR_M then return false, "Er steht gleich hier." end
		local price, free = M.quote(slot)
		local why = no_driver() or enough(price)
		if why then return false, why end
		selling[slot] = nil
		begin("bring", slot, c.model, price, free)
		return true, if free then string.format(tr("Bestellt. Heute noch %d frei."), M.free_left() - 1) else string.format(tr("Bestellt für %s."), money(price))
	end
	function M.swap(slot: string): (boolean, string)
		local c = M.one(slot)
		if not c or not c.own or not c.lost then return false, "Der fährt noch." end
		local why = no_driver() or enough(REPLACE_PRICE)
		if why then return false, why end
		begin("swap", slot, c.model, REPLACE_PRICE)
		return true, "Der Ersatz wird gebracht."
	end
	-- The workshop comes to it, once you don't look.
	function M.mend(slot: string): (boolean, string)
		local c, price = M.one(slot), M.mend_price(slot)
		if not c or price == 0 then return false, "Da ist nichts kaputt." end
		local why = no_driver() or enough(price)
		if why then return false, why end
		begin("mend", slot, c.model, price)
		return true, "Der Mechaniker kommt, sobald du weg bist."
	end
	-- One you found becomes yours for good, for the fee the game takes for that model.
	function M.register(slot: string): (boolean, string)
		local c = M.one(slot)
		if not c or c.own or c.reg then return false, "Er gehört dir schon." end
		if order and order.slot == slot then return false, "Er ist gerade unterwegs." end
		local new = nil
		for _, n in api.slots do if not new and is_own(n) and is_van(n) == c.van and st()[n].model == "" then new = n end end
		if not new then return false, if c.van then "Mehr Wohnwagen gehen nicht." else "Mehr Wohnmobile gehen nicht." end
		local fee = models[c.model].fee
		local why = enough(fee)
		if why then return false, why end
		if not api.pay(fee) then return false, "Die Bank hat nicht bezahlt." end
		api.move_slot(slot, new)
		api.diary.bought()
		log(slot .. " is registered, now " .. new)
		return true, "Zugelassen. Er gehört jetzt dir."
	end
	function M.sell_price(slot: string): number
		return if is_own(slot) and st()[slot].lost ~= 1 and not st()[slot].reg then math.floor(models[st()[slot].model].price * SOLD_FOR) else 0
	end
	local function gone(slot: string)
		selling[slot] = nil
		api.release(slot)
	end
	function M.sell(slot: string): (boolean, string)
		local c = M.one(slot)
		if not c then return false, "Den gibt es nicht mehr." end
		if c.job then return false, "Er ist gerade unterwegs." end
		if selling[slot] then selling[slot] = nil return true, "Du behältst ihn." end
		if not c.own or c.lost or c.reg then gone(slot) return true, "Er steht nicht mehr in deiner Liste." end
		if c.h and c.h == api.current_vehicle() then return false, "Steig erst aus." end
		selling[slot] = true
		return true, if c.h then "Er wird abgeholt, sobald du weg bist." else "Verkauft."
	end

	-- ---- the driver ----------------------------------------------------------------------------------------------------------------------

	local function delete(h: string)
		try("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
		try("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(h))
	end
	local function hidden(x: number, y: number, z: number): boolean -- it and what stands around it
		for _, o in { { 0, 0 }, { 8, 0 }, { -8, 0 }, { 0, 8 }, { 0, -8 } } do if not api.unseen(x + o[1], y + o[2], z) then return false end end
		return true
	end
	local function fail(why: string)
		order = nil
		card(why)
	end
	local function paid(j: any): boolean
		local credit = math.min(st().credit, j.price)
		if j.price > credit and not api.pay(j.price - credit) then return false end
		st().credit -= credit
		if j.free then M.free_left() st().free.used += 1 end
		return true
	end
	local function arrived(j: any, slot: string, x: number, y: number, z: number)
		order = nil
		api.keep()
		card(string.format(tr(if j.k == "buy" then "Glückwunsch! %s ist da, %s weg." elseif j.k == "swap" then "Ersatz für %s ist da, %s weg." else "%s steht bereit, %s weg."), name_of(slot), tr.far(away(x, y, z))))
		try("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", x, y, z, 0)
	end
	local function mend_step(j: any, h: string?)
		if not h then fail("Der Mechaniker findet ihn nicht.") return end
		local x, y, z = api.pos(h)
		if h == api.current_vehicle() or away(x, y, z) < 12 or not api.unseen(x, y, z) then return end
		if not paid(j) then order = nil return end
		try("VEHICLE::SET_VEHICLE_FIXED", "h->", h)
		try("VEHICLE::SET_VEHICLE_ENGINE_HEALTH", "h,f32->", h, 1.0) -- never below one: that sets it on fire
		try("VEHICLE::SET_VEHICLE_BODY_HEALTH", "h,f32->", h, 1.0)
		try("VEHICLE::SET_VEHICLE_PETROL_TANK_HEALTH", "h,f32->", h, 1.0)
		for i = 0, 7 do try("VEHICLE::SET_VEHICLE_TYRE_FIXED", "h,i32->", h, i) end
		order = nil
		card(string.format(tr("%s ist repariert."), name_of(j.slot)))
	end
	local function step(j: any)
		local mine = api.current_vehicle()
		local h = if j.slot then api.live(j.slot).h else nil
		if h and not api.exists(h) then h = nil end
		if j.slot and st()[j.slot].model ~= j.model then fail("Dein Camper ist nicht mehr da.") return end
		if j.k == "mend" then mend_step(j, h) return end
		if mine and api.speed(mine) > 8 or api.on_mission() then return end -- he waits until you stop somewhere
		if j.k == "bring" and h then
			if h == mine then fail("Du sitzt ja schon drin.") return end
			local x, y, z = api.pos(h)
			if not hidden(x, y, z) and j.patience < 60 then j.patience += 1 return end -- not under your eyes
		elseif try("STREAMING::HAS_MODEL_LOADED", "u64->b", j.model) ~= true then -- first its model: then it stands there at once
			try("STREAMING::REQUEST_MODEL", "u64->", j.model)
			j.load += 1
			if j.load > 40 then fail("Das hat nicht geklappt. Nichts bezahlt.") end
			return
		end
		j.tries += 1
		local px, py, pz = api.pos(api.me())
		local from, to = 35, 95
		if j.tries > 20 then from, to = 120, 260 elseif j.tries > 10 then from, to = 60, 160 end
		local x, y, z, turn = M.spot(px, py, pz, from, to, j.model)
		if not (x and y and z and turn) then
			if j.tries > TRIES then fail("Keine Straße hier. Nichts bezahlt.") end
			return
		end
		if j.k == "bring" and h then
			if not paid(j) then order = nil return end
			if not api.bring(j.slot, x, y, z, turn) then
				if j.price > 0 then pay_out(j.price) elseif j.free then st().free.used = math.max(0, st().free.used - 1) end
				fail("Das hat nicht geklappt. Nichts bezahlt.")
				return
			end
			arrived(j, j.slot, x, y, z)
			return
		end
		j.busy = true
		api.make(j.model, x, y, z, turn, function(new: string?, seen: boolean?)
			j.busy = false
			if order ~= j then if new then delete(new) end return end -- another save was loaded meanwhile
			if not new then
				j.lost = (j.lost or 0) + (if seen then 0 else 1)
				if j.lost > 2 then fail("Das hat nicht geklappt. Nichts bezahlt.") end
				return
			end
			if not paid(j) then order = nil delete(new) return end
			local slot = j.slot
			if slot then api.stand(slot, new)
			else
				slot = api.adopt(new, true)
				if not slot then
					pay_out(j.price)
					delete(new)
					fail("Das hat nicht geklappt. Nichts bezahlt.")
					return
				end
				api.stand(slot, new)
				api.diary.bought()
			end
			arrived(j, slot, x, y, z)
		end, function(): boolean return api.unseen(x, y, z) end)
	end
	local drip = 0
	function M.tick(dt: number)
		for slot in selling do
			local s, h = st()[slot], api.live(slot).h
			if s.model == "" then selling[slot] = nil continue end
			if h and api.exists(h) then
				local x, y, z = api.pos(h)
				if h == api.current_vehicle() or away(x, y, z) < 60 or not hidden(x, y, z) then continue end
				api.pack_if(h)
				delete(h)
			end
			local price, name = M.sell_price(slot), name_of(slot)
			gone(slot)
			local before = st().credit
			pay_out(price)
			local kept = st().credit - before
			card(string.format(tr("%s ist verkauft: %s."), name, money(price)) .. (if kept > 0 then " " .. string.format(tr("%s davon als Guthaben."), money(kept)) else ""))
			api.keep()
		end
		if st().credit > 0 then
			drip += dt
			if drip > 20 then
				drip = 0
				local left = api.give(st().credit)
				if left < st().credit then st().credit = left api.keep() end
			end
		end
		local j = order
		if not j or j.busy or api.making() then return end
		j.wait += dt
		if j.wait < 0.9 then return end
		j.wait = 0
		step(j)
	end

	-- ---- the save --------------------------------------------------------------------------------------------------------------------------

	function M.encode(): string
		local s, slots, names, favs = st(), {}, {}, {}
		for _, n in api.more_slots do if s[n].model ~= "" then table.insert(slots, n .. "," .. api.slot_text(s[n])) end end
		for _, n in api.slots do if s.names[n] and s[n].model ~= "" then table.insert(names, n .. "=" .. s.names[n]) end end
		for k in s.favs do table.insert(favs, k) end
		table.sort(favs)
		local text = table.concat({ "1", table.concat(slots, ":"), table.concat(names, ":"), table.concat(favs, "|"), string.format("%d,%d", s.free.day, s.free.used) }, ";")
		return if s.credit > 0 then string.format("%s;%d", text, s.credit) else text
	end
	function M.decode(text: string)
		local s = st()
		s.names, s.favs, s.free, s.credit = {}, {}, { day = 0, used = 0 }, 0
		local p = string.split(text, ";")
		if p[1] ~= "1" or #p < 5 then return end
		if p[2] ~= "" then for _, one in string.split(p[2], ":") do
			local f = string.split(one, ",")
			local n = table.remove(f, 1) :: string
			local v = if table.find(api.more_slots, n) then api.slot_read(f) else nil
			if v then s[n] = v end
		end end
		if p[3] ~= "" then for _, one in string.split(p[3], ":") do
			local n, name = string.match(one, "^(%w+)=(.+)$")
			if n and table.find(api.slots, n) then s.names[n] = name end
		end end
		if p[4] ~= "" then for _, k in string.split(p[4], "|") do s.favs[k] = true end end
		local d, used = string.match(p[5], "^(%d+),(%d+)$")
		s.free = { day = tonumber(d) or 0, used = tonumber(used) or 0 }
		s.credit = tonumber(p[6] or "") or 0 -- since version 31
	end
	-- After the save itself was read.
	function M.load()
		order, selling, facts = nil, {}, {}
		local _, text = api.save_get(BLOB)
		M.decode(if type(text) == "string" then text else "")
		written = if type(text) == "string" then text else nil
	end
	function M.keep(gen: number)
		local text = M.encode()
		if text == written or written == nil and text == "1;;;;0,0" then return end
		local ok, why = api.save_set(BLOB, gen, text)
		if ok then written = text else log("the campers are not kept: " .. tostring(why)) end
	end
	return M
end
