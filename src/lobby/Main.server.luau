--!strict
local server = game:GetService("ServerScriptService")
local teleport = game:GetService("TeleportService")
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

local function cancel(player: Player, message: string)
	if player.Parent and player:GetAttribute("Loading") then
		player:SetAttribute("Loading", false)
		player:SetAttribute("Result", message)
	end
end

teleport.TeleportInitFailed:Connect(function(player)
	cancel(player, "Error de viaje. Vuelve a jugar")
end)

while true do
	local group = dock.waitGroup()
	if game:GetService("RunService"):IsStudio() or type(destination) ~= "number" or destination <= 0
		or workspace:GetAttribute("TestPersistence") ~= true or game.GameId == 0
		or destination == game.PlaceId or server:GetAttribute("EnableTravel") ~= true then
		for _, player in group do cancel(player, "Usa survival.rbxlx para jugar en local") end
		continue
	end
	local options = Instance.new("TeleportOptions")
	options.ShouldReserveServer = true
	local ids = {}
	local choices = {}
	for _, player in group do
		table.insert(ids, player.UserId)
		choices[tostring(player.UserId)] = {
			role = player:GetAttribute("Role") or "Superviviente",
			pet = player:GetAttribute("Pet") == true,
		}
	end
	options:SetTeleportData({ crew = ids, choices = choices, difficulty=workspace:GetAttribute("Difficulty"), mode=workspace:GetAttribute("Mode") })
	local ok = pcall(function()
		teleport:TeleportAsync(destination, group, options)
	end)
	if not ok then
		for _, player in group do cancel(player, "No se pudo reservar. Reintenta") end
	end
end
