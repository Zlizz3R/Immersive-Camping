-- Immersive Camping: the first page of the camping catalogue, there only when GitHub has a newer version. It is looked for when you open the
-- catalogue and at no other time; loaded when you press its button; in place from the next start of the game. The work is done by
-- the plugin immersive-camping-update.asi, which says so in "camp_life:update_says". Without the plugin there is never such a page.
local tr = require("camp_life_text")
local ASK_S = 0.2 -- so often it is asked while something is under way
local LETTERS = 200 -- of news on the page: with more the book would make two of it
local WHY: { [string]: string } = { net = "Keine Verbindung zu GitHub.", file = "Die Datei kam beschädigt an.", disk = "Die Dateien ließen sich nicht schreiben." }

-- version: the one that runs
return function(api: any, version: string): any
	local M: any = {}
	local now: any = nil -- { state, share, version, en, de, why }, as it was said last
	local wait, drawn = 0, ""
	vise.events.on("camp_life:update_says", function(p: any) if type(p) == "table" and type(p.state) == "string" then now = p end end)
	local function ask(q: string) wait = ASK_S pcall(vise.events.emit, "camp_life:update", { q = q }) end
	local function key(): string return if now then now.state .. tostring(now.share) else "" end
	local function news(): string -- a line for each thing that is new, as many as there is room for
		local out, n = {}, 0
		for _, line in string.split((if tr.german() and now.de ~= "" then now.de else now.en) or "", "\n") do
			n += select(2, string.gsub(line, "[^\x80-\xBF%s]", "")) + 1 -- counted as in the book (camp_life_window)
			if line == "" or n > LETTERS then break end
			table.insert(out, "• " .. line)
		end
		return if #out > 0 then table.concat(out, "\n\n") else "Es gibt eine neue Version."
	end

	function M.look() ask("look " .. version) end
	-- The page, or nil. again: opens the catalogue anew after its button.
	function M.page(again: () -> ()): any
		local s = now and now.state
		drawn = key()
		local head = "UPDATE " .. tostring(now and now.version)
		local function go() ask("load") again() end
		if s == "offered" then return { head, news(), "Installieren", go, tag = "Neu" }
		elseif s == "loading" then return { head, "Wird geladen ...", tag = string.format("%d %%", now.share or 0) }
		elseif s == "ready" then return { head, "Fertig. Ab dem nächsten Spielstart ist sie da.", tag = "Geladen", good = true }
		elseif s == "failed" then return { head, WHY[now.why] or WHY.net, "Noch einmal", go, tag = "Hat nicht geklappt" } end
		return nil
	end
	-- Shown by itself once for each version, after that it waits in front of the others.
	function M.unseen(): boolean return now ~= nil and now.state == "offered" and vise.storage.get("update_seen") ~= now.version end
	function M.seen() if now and now.version then vise.storage.set("update_seen", now.version) end end
	-- In every tick while the catalogue is open; true: the page is another one now.
	function M.tick(dt: number): boolean
		if now and (now.state == "looking" or now.state == "loading") then
			wait -= dt
			if wait <= 0 then ask("say") end
		end
		return key() ~= drawn
	end
	return M
end
