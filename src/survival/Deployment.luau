--!strict
local server = game:GetService("ServerScriptService")
local players = game:GetService("Players")
local voyage = require(game:GetService("ReplicatedStorage").Shared.Voyage)

-- Only packaged private builds carry these three attributes. Keep local Play
-- and hand-configured test places independent from this offline packaging step.
return function(inLobby: boolean): boolean
	local expected = server:GetAttribute("BetaUniverseId")
	if expected == nil then return true end
	server:SetAttribute("EnableTravel",false)
	workspace:SetAttribute("TestPersistence",false)
	if game:GetService("RunService"):IsStudio() then return true end
	if not voyage.correctPlace(game.GameId, game.PlaceId, expected, server:GetAttribute("LobbyPlaceId"),
		server:GetAttribute("SurvivalPlaceId"), inLobby) then
		local function reject(p: Player)
			p:Kick("Este destino no está configurado. Entra por el Puerto del Alba.")
		end
		players.PlayerAdded:Connect(reject)
		for _, p in players:GetPlayers() do task.spawn(reject,p) end
		warn("THE WILDLANDS · Comprueba el universo y los lugares del paquete de prueba.")
		return false
	end
	workspace:SetAttribute("TestPersistence",true)
	server:SetAttribute("EnableTravel",true)
	return true
end
