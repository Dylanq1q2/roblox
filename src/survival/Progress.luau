--!strict
local P = require(game:GetService("ReplicatedStorage").Shared.Profile)
local memory: { [number]: P.Data } = {}
local store: GlobalDataStore? = nil
if workspace:GetAttribute("TestPersistence") == true and game.GameId ~= 0 then
	store = game:GetService("DataStoreService"):GetDataStore("Wildlands_Test_v1")
end
local G = {}
local persisted: { [number]: boolean } = {}
local function checked(userId: number, old: any): P.Data
	if old == nil and not persisted[userId] then return P.new() end
	assert(P.valid(old), "Perfil ausente o incompatible")
	return old
end
local function show(p: Player, data: P.Data)
	memory[p.UserId] = data
	p:SetAttribute("Coins", data.coins)
	p:SetAttribute("XP", data.xp)
	p:SetAttribute("Wins", data.wins)
	p:SetAttribute("Best", data.best)
	local j: {[string]:number}=data.journal or {}
	p:SetAttribute("JournalWeek",j.week or 0)
	p:SetAttribute("Weekly",j.nights or 0)
	p:SetAttribute("Visited",j.visited or 0)
	p:SetAttribute("Rescues",j.rescues or 0)
	p:SetAttribute("Title",if (j.visited or 0)>=8 then "Cartógrafo" elseif (j.rescues or 0)>0 then "Socorrista" elseif data.wins>0 then "Navegante" else "Grumete")
	for _,role in {"Superviviente","Médico","Explorador"} do
		p:SetAttribute(if role=="Médico" then "MedicXP" else "XP"..role,j["Role"..role] or 0)
	end
	p:SetAttribute("Streak", data.streak or 0)
	for key, day in data.days or {} do
		p:SetAttribute(key .. "Day", day)
	end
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
		local options = Instance.new("DataStoreGetOptions")
		options.UseCache = false
		local ok, saved = retry(function()
			return db:GetAsync(tostring(p.UserId), options)
		end)
		if not p.Parent then return end
		if not ok or (saved ~= nil and not P.valid(saved)) then
			p:SetAttribute("Result", "No se pudo leer tu progreso. Vuelve a entrar.")
			return
		end
		if saved == nil and persisted[p.UserId] then
			p:SetAttribute("Result", "Perfil no disponible")
			return
		end
		if saved then
			persisted[p.UserId] = true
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
	local day = math.floor(os.time() / 86400)
	local trip: P.Trip = {role=p:GetAttribute("Role") or "Superviviente",rescued=p:GetAttribute("Rescued")==true,zones={}}
	for i=1,8 do
		if p:GetAttribute("Zone"..i) then table.insert(trip.zones,"Zone"..i) end
	end
	local function apply(old: P.Data?): P.Data
		return P.record(checked(p.UserId, old), id, won, nights, anger, day,trip)
	end
	local db = store
	if db then
		local ok, saved = retry(function()
			return db:UpdateAsync(tostring(p.UserId), apply)
		end)
		if not ok or not P.valid(saved) then
			p:SetAttribute("Result", "Error al guardar")
			return
		end
		persisted[p.UserId] = true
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
local random = Random.new()
local last: { [Player]: number } = {}
players.PlayerRemoving:Connect(function(p)
	last[p] = nil
	if store then memory[p.UserId] = nil end
end)
remote.OnServerEvent:Connect(function(p, kind)
	if workspace:GetAttribute("ReservedRound") then return end
	if kind ~= "Daily" and kind ~= "Spin" and kind ~= "Chest" and kind ~= "Supply" then
		return
	end
	local data = memory[p.UserId]
	if
		not data
		or not p:GetAttribute("Ready")
		or p:GetAttribute("Queued")
		or p:GetAttribute("Loading")
		or p:GetAttribute("Playing")
		or p:GetAttribute("Buying")
		or os.clock() < (last[p] or 0)
	then
		return
	end
	last[p] = os.clock() + 0.6
	local day = math.floor(os.time() / 86400)
	local index = random:NextInteger(1, #P.wheel)
	local id = game:GetService("HttpService"):GenerateGUID(false)
	if kind == "Supply" and (workspace:GetAttribute("SeparateLobby") or p:GetAttribute("Supply")) then
		return
	end
	local function apply(old: P.Data?): P.Data
		local current = old or P.new()
		if kind == "Supply" then
			return P.buy(current, id)
		end
		return P.claim(current, kind, day, index)
	end
	if apply(data) == data then
		return
	end
	p:SetAttribute("Buying", true)
	local db = store
	local before = data
	local updated = apply(data)
	if db then
		local ok, saved = retry(function()
			return db:UpdateAsync(tostring(p.UserId), function(old)
				before = checked(p.UserId, old)
				return apply(before)
			end)
		end)
		if not ok or not P.valid(saved) then
			p:SetAttribute("Buying", false)
			remote:FireClient(p, "Reward", kind, "Error al guardar. Inténtalo otra vez.", 0)
			return
		end
		persisted[p.UserId] = true
		updated = saved
	end
	show(p, updated)
	p:SetAttribute("Buying", false)
	if kind == "Supply" then
		p:SetAttribute("Supply", table.find(updated.recent, id) ~= nil)
		return
	end
	local gain = updated.coins - before.coins
	local text = if gain > 0
		then "+" .. gain .. " monedas" .. (if kind == "Chest" then "  ·  +25 XP" else "")
		else "Ya reclamado"
	remote:FireClient(p, "Reward", kind, text, if gain > 0 and kind == "Spin" then index else 0)
end)
return G
