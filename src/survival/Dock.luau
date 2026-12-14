--!strict
local Players = game:GetService("Players")
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local port = workspace:WaitForChild("Spawn") :: SpawnLocation
port.Position = Vector3.new(0, 3, 568)
port.Transparency = 1
port.CanCollide = false
local function plank(x: number, y: number, z: number, w: number, h: number, d: number)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.WoodPlanks
	p.Color = Color3.fromRGB(142, 90, 54)
	p.Size = Vector3.new(w, h, d)
	p.Position = Vector3.new(x, y, 568 + z)
	p.Parent = workspace
	return p
end
workspace.Terrain:FillBlock(CFrame.new(0,-16,568),Vector3.new(896,32,240),Enum.Material.Water)
plank(0, 2, 0, 42, 1, 42)
for _, x in { -20, 20 } do
	for _, z in { -19, 0, 19 } do
		plank(x, 0, z, 2, 12, 2)
	end
end
require(script.Parent.Scenery).harbor()
local terminal = plank(0, 4, -10, 5, 3, 3)
terminal.Color = Color3.fromRGB(43, 194, 163)
local prompt = Instance.new("ProximityPrompt", terminal)
prompt.ActionText = "Jugar"
prompt.ObjectText = "Expedición · 1 a 4"
prompt.RequiresLineOfSight = false
prompt.MaxActivationDistance = 18
prompt.Enabled = false
local remote = Instance.new("RemoteEvent")
remote.Name = "Board"
remote.Parent = game:GetService("ReplicatedStorage")
local queue: { Player } = {}
local nextRequest: { [Player]: number } = {}
local departing: { Player }? = nil
local Dock = {}

local function refresh()
	workspace:SetAttribute("CrewSize", #queue)
	workspace:SetAttribute("Captain", if queue[1] then queue[1].Name else "")
	for i, player in queue do
		player:SetAttribute("Captain", i == 1)
	end
end

local function leave(player: Player)
	local index = table.find(queue, player)
	if index then
		table.remove(queue, index)
		player:SetAttribute("Queued", false)
		player:SetAttribute("Captain", false)
		refresh()
	end
end

Players.PlayerRemoving:Connect(function(player)
	nextRequest[player] = nil
	leave(player)
end)

local function nearby(player: Player): boolean
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0 and h.RootPart ~= nil and (h.RootPart.Position - terminal.Position).Magnitude <= 35
end

prompt.Triggered:Connect(function(player)
	if prompt.Enabled and nearby(player) then remote:FireClient(player, "Open") end
end)

remote.OnServerEvent:Connect(function(player, command)
	if typeof(command) ~= "string" or os.clock() < (nextRequest[player] or 0) then return end
	nextRequest[player] = os.clock() + 0.3
	if not Match.allowed(command, #queue, table.find(queue, player)) then return end
	if command == "Leave" then leave(player) return end
	if not prompt.Enabled or (player:GetAttribute("ResultsUntil") or 0) > workspace:GetServerTimeNow() then return end
	if not player:GetAttribute("Ready") or player:GetAttribute("Buying") or player:GetAttribute("Playing")
		or player:GetAttribute("Loading") or not nearby(player) then
		remote:FireClient(player, "Acércate al muelle con tu perfil listo")
		return
	end
	if command == "Join" then
		table.insert(queue, player)
		player:SetAttribute("Queued", true)
		refresh()
		return
	end
	local group = if command == "Solo" then { player } else queue
	for _, member in group do
		if not nearby(member) then
			remote:FireClient(player, "Reúne al equipo en el muelle")
			return
		end
	end
	prompt.Enabled = false
	workspace:SetAttribute("BoardOpen", false)
	if group == queue then queue = {} end
	for _, member in group do
		member:SetAttribute("Queued", false)
		member:SetAttribute("Captain", false)
		member:SetAttribute("Loading", true)
	end
	refresh()
	departing = group
end)

function Dock.waitGroup(): { Player }
	prompt.Enabled = true
	workspace:SetAttribute("BoardOpen", true)
	repeat task.wait(0.1) until departing
	local group = departing :: { Player }
	departing = nil
	return group
end
return Dock
