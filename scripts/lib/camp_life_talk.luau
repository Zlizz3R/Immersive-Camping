-- Immersive Camping: conversations. Each is a tree: somebody says something, you choose one of two to four answers, they react, and so on
-- until one of the endings. Ways may lead back; an answer once given is not offered again in the same conversation. No dice.
-- The trees are made from text by _Werkzeug/stimmen/texte/baeume.py:
-- tree = { start = node, nodes = { name = node } }
-- A place with words and a gate is said, and then it goes on by itself.
-- node = { say = { { English, German, who else says it } }, back = the same for coming back, ans = { { English, German, to, when, cost } },
--   act = { what happens on the way }, gate = { { when, to } }, ends = what comes of it, next = where the next visit begins, with = who comes along then }
local tr = require("camp_life_text")
local HOLD_S = 24 -- the last words stay on the screen while you think, shown anew this often

return function(api: any): any
	local M: any = {}
	local open: any = nil -- the conversation in the window
	local hold = 0

	local function node(t: any, name: string): any return t.tree.nodes[name] end
	-- when: "dog", "!dog", "money:100", more than one with "&"
	function M.can(t: any, when: string?): boolean
		if not when or when == "" then return true end
		for _, one in string.split(when, "&") do
			local no = string.sub(one, 1, 1) == "!"
			local f = string.split(if no then string.sub(one, 2) else one, ":")
			local so = if f[1] == "back" then t.again == true else t.can(f[1], f[2]) == true -- back: they are at this place not for the first time
		if so == no then return false end
		end
		return true
	end
	local function resolve(t: any, to: string): string
		for _ = 1, 12 do
			local n = node(t, to)
			if not n or not n.gate or n.say then break end
			for _, g in n.gate do if M.can(t, g[1]) then to = g[2] break end end
		end
		return to
	end
	local function onward(t: any, n: any): string? -- from a place where something is said and nobody waits for an answer
		for _, g in n.gate do if M.can(t, g[1]) then return g[2] end end
		return nil
	end
	local function words(t: any, line: any): string
		local text = if tr.german() then line[2] else line[1]
		return if t.fill then t.fill(text) else text
	end
	local function price(t: any, a: any): string
		return if a[5] == nil or a[5] == "" then "" elseif a[5] == "snack" then tr(" (1 Snack)") else string.format(" ($%d)", if t.cost then t.cost(a[5]) else tonumber(a[5]) or 0)
	end
	-- What you may answer now: { words, number, its line }. One that was given is gone.
	function M.answers(t: any): { any }
		local n, out = node(t, t.node), {}
		for _, all in { false, true } do
			for i, a in n.ans or {} do
				if (all or not t.used[t.node .. "/" .. i]) and M.can(t, a[4]) then table.insert(out, { words = words(t, a) .. price(t, a), i = i, a = a, off = a[5] ~= nil and a[5] ~= "" and not t.afford(a[5]) }) end
			end
			if #out > 0 then break end -- a tree that has run dry, which the tests rule out: all of them once more
		end
		return out
	end
	local function speak(t: any, name: string, again: boolean, done: (boolean) -> ())
		local n = node(t, name)
		local list, out = if again and n.back then n.back else n.say or {}, {}
		for k, line in list do
			local h, sex = t.h, t.sex
			if line[3] and t.other then h, sex = t.other(line[3]) end
			if not h or not api.exists(h) then continue end
			local e = api.voice.entry(h, sex, string.format("%s_%s_%s%d", t.id, name, if again and n.back then "b" else "", k), { words(t, { line[1], line[1] }), words(t, { line[2], line[2] }) })
			e.start = function() if t.face then t.face(h) end end
			table.insert(out, e)
		end
		t.last = if #out > 0 then out[#out] else nil
		if #out == 0 then done(true) return end
		api.voice.tell(out, done)
	end
	local show: (any) -> ()
	local go: (any, string) -> ()
	local function choose(t: any, r: any)
		if t.here and not t.here() or t.ended then return end
		if r.a[5] and r.a[5] ~= "" and not t.pay(r.a[5]) then show(t) return end
		local to = node(t, resolve(t, r.a[3]))
		if not to or not to.ends then t.used[t.node .. "/" .. r.i] = true end -- a goodbye is always possible, also the second time on a day
		t.path = (t.path or 0) + 1
		api.voice.show(nil) -- the words that stayed while you were thinking
		go(t, r.a[3])
	end
	-- The window: only a hint while they speak, then the answers.
	show = function(t: any)
		if open ~= t then return end
		local function shut() if open == t then M.shut() end end
		if not t.said then api.window.talk(t.name, nil, { skip = function() api.voice.skip() end, shut = shut }) return end
		local rows = {}
		for _, r in M.answers(t) do table.insert(rows, { r.words, function() choose(t, r) end, r.off }) end
		api.window.talk(t.name, rows, { shut = shut })
		hold = 0
	end
	go = function(t: any, to: string)
		to = resolve(t, to)
		local n = node(t, to)
		if not n then api.log("talk: " .. t.id .. " has no " .. to) M.shut() return end
		local again = t.been[to] == true
		t.node, t.said, t.been[to], t.again = to, false, true, again
		api.log("talk " .. t.id .. ": " .. to)
		for _, a in n.act or {} do t.step(a) end
		if n.ends then
			t.ended = true
			if t.mark then t.mark(to, n) end -- written down at once, whatever happens to the last words
			if open == t then M.shut() end
			local over = false
			speak(t, to, again, function()
				if over then return end
				over = true
				t.over(n, to)
			end)
			return
		end
		show(t)
		speak(t, to, again, function(whole: boolean)
			if t.node ~= to or t.ended or not whole and open ~= t then return end -- interrupted: they say it once more when you come back
			local next_ = if n.gate then onward(t, n) else nil
			if next_ then go(t, next_) return end
			t.said = true
			show(t)
		end)
	end

	-- t: h, sex, name (of who speaks), id (the tree's, for the sounds), tree, start; can(what, how much), afford(cost), pay(cost), step(what),
	-- mark(node's name, node) and over(node, its name) at the end; if wanted other(id) -> h, sex; fill(text), face(h), here()
	function M.new(t: any): any
		t.used, t.been, t.ended, t.said, t.node = t.used or {}, {}, false, false, t.start or t.tree.start
		return t
	end
	-- They begin by themselves, without the window.
	function M.begin(t: any) if not t.begun then t.begun = true go(t, t.node) end end
	-- You turn to them, for the first time or again.
	function M.open(t: any)
		if t.ended then return end
		open = t
		if not t.begun then M.begin(t) return end
		if not t.said and api.voice.who() ~= t.h then
			local name = t.node -- they were interrupted: once more
			show(t)
			speak(t, name, false, function()
				if t.node ~= name or t.ended then return end
				local next_ = if node(t, name).gate then onward(t, node(t, name)) else nil
				if next_ then go(t, next_) return end
				t.said = true
				show(t)
			end)
			return
		end
		if t.face then t.face(t.h) end
		show(t)
	end
	function M.shut()
		local t = open
		open = nil
		if not t then return end
		if t.said then api.voice.show(nil) end
		if api.window.talking() then api.window.close() end
	end
	function M.current(): any return open end
	function M.tick(dt: number)
		local t = open
		if not t then return end
		if t.here and not t.here() then M.shut() return end
		if not t.said or t.ended then return end
		hold -= dt
		if hold <= 0 and t.last then
			hold = HOLD_S
			api.voice.show(t.last, HOLD_S + 3)
		end
	end
	return M
end
