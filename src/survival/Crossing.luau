--!strict
-- Server only. Both places use the same group transfer and retry policy.
local players = game:GetService("Players")
local http = game:GetService("HttpService")
local teleport = game:GetService("TeleportService")
local shared = game:GetService("ReplicatedStorage").Shared
local V = require(shared.Voyage)
local Roles = require(shared.Roles)
local Outfits = require(shared.Outfits)
local C = {}

local function directory(lobby: number): MemoryStoreSortedMap
	return game:GetService("MemoryStoreService"):GetSortedMap("Wildlands_Test_Lobbies_v1_" .. lobby)
end

function C.advertise()
	if game.PrivateServerId ~= "" then return end
	local active = true
	task.spawn(function()
		while active do
			local free = players.MaxPlayers - #players:GetPlayers()
			local ok = pcall(function() directory(game.PlaceId):SetAsync(game.JobId, free, 45, free) end)
			if not ok then warn("No se pudo anunciar el puerto") end
			task.wait(20)
		end
	end)
	game:BindToClose(function()
		active = false
		pcall(function() directory(game.PlaceId):RemoveAsync(game.JobId) end)
	end)
end

function C.findPort(lobby: number, origin: string, count: number): string?
	local ok, rooms = pcall(function()
		return directory(lobby):GetRangeAsync(Enum.SortDirection.Descending, 16)
	end)
	return if ok then V.destination(rooms, origin, count) else nil
end

export type Choice = {role: string, pet: boolean, outfit: string}
export type Payload = V.Manifest & {choices: {[string]: Choice}, attempt: number}

function C.restore(p: Player, payload: any)
	local choices = payload.choices
	local choice = if type(choices) == "table" then choices[tostring(p.UserId)] else nil
	if type(choice) ~= "table" then return end
	if table.find(Roles.names, choice.role) then p:SetAttribute("Role", choice.role) end
	p:SetAttribute("Pet", choice.pet == true)
	p:SetAttribute("OutfitMode", if Outfits.validMode(choice.outfit) then choice.outfit else "Auto")
	if p.Character then task.spawn(require(script.Parent.Appearance).apply, p, p.Character) end
end

function C.manifest(group: {Player}): Payload
	local data: Payload = {
		trip = http:GenerateGUID(false), origin = game.JobId, crew = {}, choices = {}, attempt = 0,
		difficulty = workspace:GetAttribute("Difficulty") or 2, mode = workspace:GetAttribute("Mode") or 1,
	}
	for _, p in group do
		table.insert(data.crew, p.UserId)
		data.choices[tostring(p.UserId)] = {
			role = p:GetAttribute("Role") or "Superviviente",
			pet = p:GetAttribute("Pet") == true,
			outfit = p:GetAttribute("OutfitMode") or "Auto",
		}
	end
	return data
end

function C.send(place: number, group: {Player}, data: Payload, publicJob: string?, onFailure: (Player) -> ())
	local reserved = http:GenerateGUID(false)
	local pending: {[Player]: boolean} = {}
	for _, p in group do
		if p.Parent == players then pending[p] = true end
	end
	local failed: {[Player]: boolean} = {}
	local flooded = false
	local removed = players.PlayerRemoving:Connect(function(p) pending[p] = nil end)
	local init = teleport.TeleportInitFailed:Connect(function(p, result, _, destination, options)
		if destination ~= place or not p:IsA("Player") or not pending[p] or not options or not options:IsA("TeleportOptions") then return end
		local info = options:GetTeleportData()
		if type(info) ~= "table" or info.trip ~= data.trip or info.attempt ~= data.attempt then return end
		failed[p] = true
		if result == Enum.TeleportResult.Flooded then flooded = true end
	end)
	local function waitingForTransfer(): boolean
		for p in pending do
			if not failed[p] then return true end
		end
		return false
	end

	for attempt = 1, 3 do
		local batch: {Player} = {}
		for p in pending do table.insert(batch, p) end
		if #batch == 0 then break end
		table.clear(failed)
		flooded = false
		data.attempt = attempt
		local ok = pcall(function()
			local options = Instance.new("TeleportOptions")
			if publicJob then options.ServerInstanceId = publicJob else options.ReservedServerId = reserved end
			options:SetTeleportData(data)
			teleport:TeleportAsync(place, batch, options)
		end)
		if ok then
			local deadline = os.clock() + 30
			while waitingForTransfer() and os.clock() < deadline do
				task.wait(0.25)
			end
			-- A timeout is not proof of failure. Never start overlapping transfers.
			if waitingForTransfer() then break end
		end
		if not next(pending) then break end
		-- Change a stale public target only if nobody has left for it.
		if publicJob then
			local together = true
			for _, p in group do
				if not pending[p] then together = false break end
			end
			if together then publicJob = nil end
		end
		if attempt < 3 then task.wait(if flooded then 15 else 2) end
	end
	init:Disconnect()
	removed:Disconnect()
	for p in pending do
		if p.Parent == players then onFailure(p) end
	end
end

return C
