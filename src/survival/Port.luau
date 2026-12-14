--!strict
local Players = game:GetService("Players")
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local Session = require(script.Parent.Session)
local port = workspace:WaitForChild("Spawn") :: SpawnLocation
port.Position = Vector3.new(0, 3, 278)
port.Transparency = 1
port.CanCollide = false
local function plank(x: number, y: number, z: number, w: number, h: number, d: number)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.WoodPlanks
	p.Color = Color3.fromRGB(142, 90, 54)
	p.Size = Vector3.new(w, h, d)
	p.Position = Vector3.new(x, y, 278 + z)
	p.Parent = workspace
	return p
end
plank(0, 2, 0, 42, 1, 42)
for _, x in { -20, 20 } do
	for _, z in { -19, 0, 19 } do
		plank(x, 0, z, 2, 12, 2)
	end
end
local terminal = plank(0, 4, -10, 5, 3, 3)
terminal.Color = Color3.fromRGB(43, 194, 163)
local prompt = Instance.new("ProximityPrompt", terminal)
prompt.ActionText = "Embarcar"
prompt.ObjectText = "Expedición · 1 a 4"
prompt.RequiresLineOfSight = false
prompt.MaxActivationDistance = 18
prompt.Enabled = false
local P = {}
local queue: { Player } = {}
local function enter(p: Player)
	if p:GetAttribute("Buying") or not p:GetAttribute("Ready") then
		return
	end
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 or not h.RootPart or (h.RootPart.Position - terminal.Position).Magnitude > 20 then
		return
	end
	if table.find(queue, p) or not Match.canJoin(#queue, prompt.Enabled) then
		return
	end
	table.insert(queue, p)
	p:SetAttribute("Queued", true)
end
prompt.Triggered:Connect(enter)
Players.PlayerRemoving:Connect(function(p)
	local i = table.find(queue, p)
	if i then
		table.remove(queue, i)
	end
end)
function P.waitGroup(): { Player }
	prompt.Enabled = true
	repeat
		task.wait(0.3)
	until #queue > 0
	while true do
		for i = 10, 1, -1 do
			workspace:SetAttribute("Boarding", i)
			task.wait(1)
			if #queue == 0 then
				break
			end
		end
		if #queue > 0 then
			break
		end
		workspace:SetAttribute("Boarding", nil)
		repeat task.wait(0.3) until #queue > 0
	end
	prompt.Enabled = false
	workspace:SetAttribute("Boarding", nil)
	local group = queue
	queue = {}
	return group
end
function P.deploy(p: Player)
	p:SetAttribute("Queued", false)
	p:SetAttribute("Playing", true)
	p:SetAttribute("Result", nil)
	p:SetAttribute("Lives", 3)
	p:SetAttribute("Aviso", "Sobrevive y activa la baliza")
	Session.start(p)
	local active = true
	local death: RBXScriptConnection? = nil
	local function move(character: Model)
		local h = character:WaitForChild("Humanoid", 10)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not active or not p.Parent or p.Character ~= character or not p:GetAttribute("Playing")
			or not root or not h or not h:IsA("Humanoid") or h.Health <= 0 then
			return
		end
		character:PivotTo(CFrame.new(0, 5, 0))
		if death then death:Disconnect() end
		death = h.Died:Once(function()
			if not active or p.Character ~= character or not p:GetAttribute("Playing") then
				return
			end
			local lives = p:GetAttribute("Lives")
			if lives > 0 then
				p:SetAttribute("Lives", lives - 1)
				p:SetAttribute("Agua", 75)
				p:SetAttribute("Hambre", 75)
			else
				p:SetAttribute("Playing", false)
			end
		end)
	end
	local connection = p.CharacterAdded:Connect(move)
	if p.Character then
		task.spawn(move, p.Character)
	end
	return function()
		active = false
		connection:Disconnect()
		if death then death:Disconnect() end
	end
end
return P
