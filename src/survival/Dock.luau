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
type Crew = {members:{Player},settings:Match.Booking}
local crews: {[number]:Crew} = {}
local requests: {[Player]:number} = {}
local departing: {Player}? = nil
local Dock = {}
local function publish(i: number)
	local crew=crews[i]
	local leader=crew and crew.members[1]
	workspace:SetAttribute("CrewSize"..i,if crew then #crew.members else 0)
	workspace:SetAttribute("Captain"..i,if leader then leader.Name else "")
	if not crew then return end
	workspace:SetAttribute("Capacity"..i,crew.settings.capacity)
	workspace:SetAttribute("Private"..i,crew.settings.code~="")
	workspace:SetAttribute("Mode"..i,crew.settings.mode)
	workspace:SetAttribute("Difficulty"..i,crew.settings.difficulty)
	for _,player in crew.members do player:SetAttribute("Captain",player==leader) end
end
local function remove(player: Player)
	local dock=player:GetAttribute("Pier")
	local crew=dock and crews[dock]
	if not crew then return end
	local index=table.find(crew.members,player)
	if index then table.remove(crew.members,index) end
	player:SetAttribute("Queued",false)
	player:SetAttribute("Captain",false)
	player:SetAttribute("Pier",nil)
	if #crew.members==0 then crews[dock]=nil end
	publish(dock)
end
Players.PlayerRemoving:Connect(function(player)
	requests[player]=nil
	remove(player)
end)
local function nearby(player: Player): boolean
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return h~=nil and h.Health>0 and h.RootPart~=nil and (h.RootPart.Position-terminal.Position).Magnitude<=56
end
for i=1,3 do
	local sign=terminal
	local trigger=prompt
	if i>1 then
		sign=plank(if i==2 then -14 else 14,4,-35,4,3,3)
		sign.Color=Color3.fromHex(if i==2 then "F7AC44" else "8775E8")
		trigger=prompt:Clone()
		trigger.Parent=sign
		trigger.Enabled=true
	end
	trigger.ObjectText="Muelle "..i
	trigger.Triggered:Connect(function(player)
		if prompt.Enabled and nearby(player) then remote:FireClient(player,"Open",i) end
	end)
end
remote.OnServerEvent:Connect(function(player,command,options)
	if type(command)~="string" or os.clock()<(requests[player] or 0) then return end
	requests[player]=os.clock()+0.4
	if command=="Leave" then remove(player) return end
	if not prompt.Enabled or (player:GetAttribute("ResultsUntil") or 0)>workspace:GetServerTimeNow() then return end
	if not player:GetAttribute("Ready") or player:GetAttribute("Buying") or player:GetAttribute("Playing")
		or player:GetAttribute("Loading") or not nearby(player) then
		remote:FireClient(player,"Acércate al muelle con tu perfil listo")
		return
	end
	if not Match.valid(options) then remote:FireClient(player,"Usa seis cifras o deja el código vacío") return end
	local i=options.dock
	local crew=crews[i]
	local members=if crew then crew.members else {}
	local index=table.find(members,player)
	if player:GetAttribute("Queued") and not index then return end
	if not Match.allowed(command,#members,index) then return end
	local settings: Match.Booking = {dock=i,capacity=options.capacity,difficulty=options.difficulty,mode=options.mode,code=options.code}
	if command=="Join" then
		if crew then
			if #members>=crew.settings.capacity then remote:FireClient(player,"Grupo completo") return end
			if crew.settings.code~=settings.code then remote:FireClient(player,"Código incorrecto") return end
		else
			crews[i]={members=members,settings=settings}
		end
		table.insert(members,player)
		player:SetAttribute("Queued",true)
		player:SetAttribute("Pier",i)
		publish(i)
		return
	end
	local group = if command=="Solo" then {player} else members
	for _,member in group do
		if not nearby(member) then remote:FireClient(player,"Reúne al equipo en el muelle") return end
	end
	if command=="Start" and crew then settings=crew.settings crews[i]=nil end
	workspace:SetAttribute("Difficulty",settings.difficulty)
	workspace:SetAttribute("Mode",settings.mode)
	prompt.Enabled=false
	workspace:SetAttribute("BoardOpen",false)
	for _,member in group do
		member:SetAttribute("Captain",false)
		member:SetAttribute("Queued",false)
		member:SetAttribute("Pier",nil)
		member:SetAttribute("Loading",true)
	end
	publish(i)
	departing=group
end)

function Dock.waitGroup(): {Player}
	prompt.Enabled=true
	workspace:SetAttribute("BoardOpen",true)
	repeat task.wait(0.1) until departing
	local group = departing :: {Player}
	departing=nil
	return group
end
return Dock
