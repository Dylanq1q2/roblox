--!strict
local server = game:GetService("ServerScriptService")
if not require(server.Deployment)(true) then return end
local Crossing = require(server.Crossing)
local remote = Instance.new("RemoteEvent")
remote.Name = "Action"
remote.Parent = game:GetService("ReplicatedStorage")
workspace:SetAttribute("PartyCapacity", 4)
workspace:SetAttribute("Phase", "Puerto")
workspace:SetAttribute("SeparateLobby", true)
require(server.Progress)
require(server.Roles)
local dock = require(server.Dock)
local destination = server:GetAttribute("SurvivalPlaceId")

local enabled = not game:GetService("RunService"):IsStudio()
	and type(destination) == "number" and destination > 0 and destination ~= game.PlaceId
	and workspace:GetAttribute("TestPersistence") == true and game.GameId ~= 0
	and server:GetAttribute("EnableTravel") == true
if enabled then
	local players = game:GetService("Players")
	local voyage = require(game:GetService("ReplicatedStorage").Shared.Voyage)
	local function restore(player: Player)
		local data = player:GetJoinData()
		if data.SourceGameId == game.GameId and data.SourcePlaceId == destination
			and voyage.admits(data.TeleportData, player.UserId, nil) then
			Crossing.restore(player, data.TeleportData)
		end
	end
	players.PlayerAdded:Connect(restore)
	for _, p in players:GetPlayers() do task.spawn(restore, p) end
	Crossing.advertise()
end

local function cancel(player: Player, message: string)
	if player.Parent and player:GetAttribute("Loading") then
		player:SetAttribute("Loading", false)
		player:SetAttribute("Result", message)
	end
end

while true do
	local group = dock.waitGroup()
	if not enabled then
		local message = if game:GetService("RunService"):IsStudio()
			then "Usa survival.rbxlx para jugar en local" else "Los viajes aún no están disponibles."
		for _, player in group do cancel(player, message) end
		continue
	end
	-- Snapshot settings before the next crew takes the dock.
	task.spawn(Crossing.send, destination, group, Crossing.manifest(group), nil, function(p: Player)
		cancel(p, "Error de viaje. Vuelve a jugar")
	end)
end
