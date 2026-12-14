--!strict
local server = game:GetService("ServerScriptService")
local roles = require(game:GetService("ReplicatedStorage").Shared.Roles)
local players = game:GetService("Players")
local teleport = game:GetService("TeleportService")
local lobby = server:GetAttribute("LobbyPlaceId")
local Travel = {}
Travel.enabled = server:GetAttribute("EnableTravel") == true and not game:GetService("RunService"):IsStudio()

function Travel.arrive(): { Player }
	assert(type(lobby) == "number" and lobby > 0 and lobby ~= game.PlaceId, "Falta el lugar del puerto")
	assert(workspace:GetAttribute("TestPersistence") == true and game.GameId ~= 0, "Falta el almacén de prueba")
	workspace:SetAttribute("ReservedRound", true)
	local expected: { number }? = nil
	local closed = false
	local admitted: { [Player]: boolean } = {}
	local function accept(player: Player)
		if admitted[player] then return end
		local data = player:GetJoinData()
		local payload = data.TeleportData
		local ids = if type(payload) == "table" then payload.crew else nil
		if closed or game.PrivateServerId == "" or game.PrivateServerOwnerId ~= 0
			or data.SourcePlaceId ~= lobby or data.SourceGameId ~= game.GameId
			or type(ids) ~= "table" or #ids < 1 or #ids > 4 or not table.find(ids, player.UserId)
			or (expected and not table.find(expected, player.UserId)) then
			player:Kick("Entra desde el embarcadero del puerto")
			return
		end
		if not expected then
			workspace:SetAttribute("Difficulty",if payload.difficulty==1 or payload.difficulty==3 then payload.difficulty else 2)
			workspace:SetAttribute("Mode",if payload.mode==2 then 2 else 1)
		end
		local choices = payload.choices
		local choice = if type(choices) == "table" then choices[tostring(player.UserId)] else nil
		if type(choice) == "table" and table.find(roles.names, choice.role) then
			player:SetAttribute("Role", choice.role)
			player:SetAttribute("Pet", choice.pet == true)
		end
		expected = expected or ids
		admitted[player] = true
		player:SetAttribute("Loading", true)
	end
	players.PlayerAdded:Connect(accept)
	for _, player in players:GetPlayers() do task.spawn(accept, player) end
	repeat task.wait(0.2) until expected
	local limit = os.clock() + 30
	local group: { Player } = {}
	repeat
		task.wait(0.2)
		table.clear(group)
		for player in admitted do
			if player.Parent and player:GetAttribute("Ready") then table.insert(group, player) end
		end
	until #group == #(expected :: { number }) or os.clock() >= limit
	closed = true
	for player in admitted do
		if player.Parent and not table.find(group, player) then player:Kick("No se pudo cargar tu perfil") end
	end
	return group
end

function Travel.returnToPort(group: { Player })
	local attempts: { [Player]: number } = {}
	local function send(player: Player)
		if not player.Parent then return end
		local count = attempts[player] or 0
		if count >= 3 then
			player:SetAttribute("Loading", false)
			player:SetAttribute("Result", "Vuelve a entrar desde el puerto")
			return
		end
		attempts[player] = count + 1
		player:SetAttribute("Loading", true)
		local ok = pcall(function() teleport:TeleportAsync(lobby, { player }) end)
		if not ok then task.delay(2, send, player) end
	end
	teleport.TeleportInitFailed:Connect(function(player)
		if attempts[player] then task.delay(2, send, player) end
	end)
	for _, player in group do task.spawn(send, player) end
end
return Travel
