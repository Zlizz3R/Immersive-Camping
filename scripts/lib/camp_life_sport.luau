-- Immersive Camping: the workout corner. So far there is one thing to do in it: meditating on the yoga mat. The weights and the bag
-- are only there to look at, until what the game does in a gym has been listened to. The diving gear in the camp is the
-- game's own: it offers to put it on by itself.
local CLIP = "ambient@scenarios@sit@ground@meditate@%s_a@average@base" -- male or female
local FOCUS_EVERY_S, FOCUS_STEP = 5, 10.0 -- Focus while you sit there

return function(api: any): any
	local M: any = {}
	local try, tell, log = api.try, api.tell, api.log
	local sitting: any = nil -- { ped, item, dict, t, next }

	function M.sitting(): boolean return sitting ~= nil end
	-- Up again, whatever happened: it never leaves you held.
	function M.get_up()
		local s = sitting
		sitting = nil
		if not s then return end
		api.set_busy(false)
		if not api.exists(s.ped) then return end
		api.clips.stop(s.ped)
		try("TASK::CLEAR_PED_TASKS", "h,b,b->", s.ped, true, false)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", s.ped, false)
	end
	function M.sit(item: any)
		if sitting or api.is_busy() or not item.obj or not api.exists(item.obj) then return end
		local ped = api.me()
		local _, _, z = api.pos(ped)
		local dict = string.format(CLIP, if try("PED::IS_PED_MALE", "h->b", ped) == true then "male" else "female")
		sitting = { ped = ped, item = item, dict = dict, t = 0, next = FOCUS_EVERY_S }
		api.set_busy(true)
		try("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, item.x, item.y, z, false, false, false, 0.0)
		try("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, item.h)
		try("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
		local how = api.clips.play(ped, dict, "base", { loop = true, blend_in = 0.5 })
		if how == "unavailable" then
			log("the clip does not play: " .. dict)
			M.get_up()
			tell("Das geht hier gerade nicht.")
			return
		end
		log("meditate: " .. how)
	end

	function M.tick(dt: number)
		local s = sitting
		if not s then return end
		if s.ped ~= api.me() or not s.item.obj or not api.exists(s.item.obj) or api.wanted()
			or try("ENTITY::IS_ENTITY_DEAD", "h->b", s.ped) == true then M.get_up() return end
		s.t += dt
		if s.t >= s.next then
			s.next += FOCUS_EVERY_S
			try("PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER", "h,i32,f32,b,b->", s.ped, 0, FOCUS_STEP, true, false)
			if s.next == FOCUS_EVERY_S * 2 then api.quiet("Du kommst zur Ruhe. Dein Fokus füllt sich.", 5) end
		end
	end
	function M.clear() M.get_up() end
	return M
end
