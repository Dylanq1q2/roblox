--!strict
local server = game:GetService("ServerScriptService")
local shared = game:GetService("ReplicatedStorage").Shared
local players = game:GetService("Players")
local Crossing = require(script.Parent.Crossing)
local Voyage = require(shared.Voyage)
local lobby = server:GetAttribute("LobbyPlaceId")
local origin = ""
local Travel = {}
Travel.enabled = server:GetAttribute("EnableTravel") == true and not game:GetService("RunService"):IsStudio()

function Travel.arrive(): { Player }
	assert(type(lobby) == "number" and lobby > 0 and lobby ~= game.PlaceId, "Falta el lugar del puerto")
	assert(workspace:GetAttribute("TestPersistence") == true and game.GameId ~= 0, "Falta el almacén de prueba")
	workspace:SetAttribute("ReservedRound", true)
	local expected: Voyage.Manifest? = nil
	local closed = false
	local admitted: { [Player]: boolean } = {}
	local function accept(player: Player)
		if admitted[player] then return end
		local data = player:GetJoinData()
		local payload = data.TeleportData
		if closed or game.PrivateServerId == "" or game.PrivateServerOwnerId ~= 0
			or data.SourcePlaceId ~= lobby or data.SourceGameId ~= game.GameId
			or not Voyage.admits(payload, player.UserId, expected) then
			player:Kick("Entra desde el embarcadero del puerto")
			return
		end
		if not expected then
			expected = payload
			origin = payload.origin
			workspace:SetAttribute("Difficulty", payload.difficulty)
			workspace:SetAttribute("Mode", payload.mode)
		end
		admitted[player] = true
		player:SetAttribute("Loading", true)
		Crossing.restore(player, payload)
	end
	players.PlayerAdded:Connect(accept)
	for _, player in players:GetPlayers() do task.spawn(accept, player) end
	local limit = os.clock() + 30
	local group: { Player } = {}
	repeat
		task.wait(0.2)
		table.clear(group)
		for player in admitted do
			if player.Parent and player:GetAttribute("Ready") then table.insert(group, player) end
		end
	until (expected and #group == #(expected :: Voyage.Manifest).crew) or os.clock() >= limit
	closed = true
	for player in admitted do
		if player.Parent and not table.find(group, player) then player:Kick("No se pudo cargar tu perfil") end
	end
	return group
end

function Travel.returnToPort(group: { Player })
	local crew: {Player} = {}
	for _, player in group do
		if player.Parent == players then
			player:SetAttribute("Loading", true)
			table.insert(crew, player)
		end
	end
	if #crew == 0 then return end
	local room = Crossing.findPort(lobby, origin, #crew)
	Crossing.send(lobby, crew, Crossing.manifest(crew), room, function(player)
		player:SetAttribute("Loading", false)
		player:SetAttribute("Ending", false)
		player:SetAttribute("Result", "Error de regreso. Vuelve a entrar al juego.")
	end)
end
return Travel
