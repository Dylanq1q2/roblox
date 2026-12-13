--!strict
local P = require(game:GetService("ReplicatedStorage").Shared.Profile)
local memory: { [number]: P.Data } = {}
local store: GlobalDataStore? = nil
if workspace:GetAttribute("TestPersistence") == true and game.GameId ~= 0 then
	store = game:GetService("DataStoreService"):GetDataStore("Wildlands_Test_v1")
end
local G = {}
local function show(p: Player, data: P.Data)
	memory[p.UserId] = data
	p:SetAttribute("Coins", data.coins)
	p:SetAttribute("XP", data.xp)
	p:SetAttribute("Wins", data.wins)
	p:SetAttribute("Best", data.best)
end
local function retry(fn: () -> any): (boolean, any)
	for i = 1, 3 do
		local ok, value = pcall(fn)
		if ok then
			return true, value
		end
		task.wait(i)
	end
	return false, nil
end
function G.load(p: Player)
	local db = store
	local data = memory[p.UserId] or P.new()
	if db then
		local ok, saved = retry(function()
			return db:GetAsync(tostring(p.UserId))
		end)
		if not ok or (saved ~= nil and saved.version ~= 1) then
			p:SetAttribute("Result", "Error de lectura")
			return
		end
		if saved then
			data = saved
		end
	end
	show(p, data)
	p:SetAttribute("Ready", true)
end
function G.finish(p: Player, id: string, won: boolean, nights: number, anger: number)
	local data = memory[p.UserId]
	if not data or not p:GetAttribute("Ready") then
		return
	end
	local function apply(old: P.Data?): P.Data
		return P.award(old or P.new(), id, won, nights, anger)
	end
	local db = store
	if db then
		local ok, saved = retry(function()
			return db:UpdateAsync(tostring(p.UserId), apply)
		end)
		if not ok then
			p:SetAttribute("Result", "Error al guardar")
			return
		end
		show(p, saved)
	else
		show(p, apply(data))
	end
end
local players = game:GetService("Players")
players.PlayerAdded:Connect(G.load)
for _, p in players:GetPlayers() do
	task.spawn(G.load, p)
end
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
remote.OnServerEvent:Connect(function(p, action)
	if
		action ~= "Supply"
		or not p:GetAttribute("Ready")
		or p:GetAttribute("Queued")
		or p:GetAttribute("Playing")
		or p:GetAttribute("Supply")
		or p:GetAttribute("Buying")
	then
		return
	end
	local data = memory[p.UserId]
	if not data or data.coins < 20 then
		return
	end
	p:SetAttribute("Buying", true)
	local id = game:GetService("HttpService"):GenerateGUID(false)
	local db = store
	local updated = P.buy(data, id)
	if db then
		local ok, saved = retry(function()
			return db:UpdateAsync(tostring(p.UserId), function(old)
				return P.buy(old or P.new(), id)
			end)
		end)
		if not ok then
			p:SetAttribute("Buying", false)
			return
		end
		updated = saved
	end
	show(p, updated)
	p:SetAttribute("Supply", table.find(updated.recent, id) ~= nil)
	p:SetAttribute("Buying", false)
end)
return G
