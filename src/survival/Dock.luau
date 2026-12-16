--!strict
local Players = game:GetService("Players")
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local preview = workspace:FindFirstChild("VistaPreviaPuerto")
if preview then preview:Destroy() end
local port = workspace:WaitForChild("Spawn") :: SpawnLocation
port.Position = Vector3.new(0, 3, 568)
port.Size = Vector3.new(5, 1, 4)
port.Transparency = 1
port.CanCollide = false
port.Duration = 0
workspace.Terrain:FillBlock(CFrame.new(0,-16,568),Vector3.new(896,32,240),Enum.Material.Water)
local scenery = require(script.Parent.Scenery)
local harbor = scenery.harbor()
local function plank(name: string, x: number, y: number, z: number, w: number, h: number, d: number)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.WoodPlanks
	p.Color = Color3.fromRGB(142, 90, 54)
	p.Size = Vector3.new(w, h, d)
	p.Position = Vector3.new(x, y, 568 + z)
	p.Parent = harbor
	return p
end
plank("Plataforma", 0, 2, 0, 42, 1, 42)
for _, x in { -20, 20 } do
	for _, z in { -19, 0, 19 } do
		plank("Pilar", x, 0, z, 2, 12, 2)
	end
end
local terminal = plank("Muelle 1", 0, 3.8, -12, 4.8, 2.6, 2.5)
terminal.Color = Color3.fromHex("164B47")
local chart = plank("Carta de navegación",0,5.2,-12,5.2,0.28,2.9)
chart.Color = Color3.fromHex("D7AF75")
scenery.compass(terminal,terminal.CFrame*CFrame.new(0,0,1.3),1.03)
local signGui = Instance.new("BillboardGui", terminal)
signGui.Size = UDim2.fromOffset(140, 27)
signGui.StudsOffset = Vector3.new(0, 3.3, 0)
signGui.MaxDistance = 38
local signText = Instance.new("TextLabel", signGui)
signText.Size = UDim2.fromScale(1, 1)
signText.BackgroundColor3 = Color3.fromHex("0F3432")
signText.BackgroundTransparency = 0.14
signText.TextColor3 = Color3.fromHex("62F8CD")
signText.Font = Enum.Font.GothamBlack
signText.TextSize = 14
signText.Text = "EMBARCADERO"
Instance.new("UICorner", signText)
local prompt = Instance.new("ProximityPrompt", terminal)
prompt.ActionText = "Jugar"
prompt.ObjectText = "Expedición · 1 a 4"
prompt.RequiresLineOfSight = false
prompt.MaxActivationDistance = 7
prompt.Enabled = false
local remote = Instance.new("RemoteEvent")
remote.Name = "Board"
remote.Parent = game:GetService("ReplicatedStorage")
type Crew = {members:{Player},settings:Match.Booking}
local crews: {[number]:Crew} = {}
local requests: {[Player]:number} = {}
local departing: {Player}? = nil
local Dock = {}
local triggers: {ProximityPrompt} = {}
local function setOpen(open: boolean)
	for _, trigger in triggers do trigger.Enabled = open end
	workspace:SetAttribute("BoardOpen",open)
end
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
	return h~=nil and h.Health>0 and h.RootPart~=nil and (h.RootPart.Position-terminal.Position).Magnitude<=85
end
for i=1,3 do
	local sign=terminal
	local trigger=prompt
	if i>1 then
		sign=plank("Muelle "..i,if i==2 then -14 else 14,4,-35,4,3,3)
		sign.Color=Color3.fromHex("164B47")
		scenery.compass(sign,sign.CFrame*CFrame.new(0,0,1.55),1.04)
		trigger=prompt:Clone()
		trigger.Parent=sign
	end
	table.insert(triggers,trigger)
	trigger.ObjectText="Muelle "..i
	trigger.Triggered:Connect(function(player)
		if prompt.Enabled and nearby(player) then remote:FireClient(player,"Open",i) end
	end)
end
remote.OnServerEvent:Connect(function(player,command,options)
	if command=="Leave" then
		if player:GetAttribute("Queued") then remove(player) end
		return
	end
	if type(command)~="string" or os.clock()<(requests[player] or 0) then return end
	requests[player]=os.clock()+0.4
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
	if not Match.allowed(command,#members,index) then
		if command=="Join" and #members>=4 then remote:FireClient(player,"Grupo completo") end
		return
	end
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
		if member.Parent ~= Players or not member:GetAttribute("Ready") or member:GetAttribute("Buying")
			or member:GetAttribute("Loading") or member:GetAttribute("Playing") or not nearby(member) then
			remote:FireClient(player,"Reúne al equipo en el muelle")
			return
		end
	end
	if command=="Start" and crew then settings=crew.settings crews[i]=nil end
	workspace:SetAttribute("Difficulty",settings.difficulty)
	workspace:SetAttribute("Mode",settings.mode)
	setOpen(false)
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
	setOpen(true)
	repeat task.wait(0.1) until departing
	local group = departing :: {Player}
	departing=nil
	return group
end
return Dock
