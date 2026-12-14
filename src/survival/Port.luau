--!strict
local Session = require(script.Parent.Session)
local Landscape = require(script.Parent.Landscape)
local Inventory = require(script.Parent.Inventory)
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local P = {}
local dock = require(script.Parent.Dock)
P.waitGroup = dock.waitGroup
function P.deploy(p: Player)
	p:SetAttribute("Queued", false)
	p:SetAttribute("Playing", true)
	p:SetAttribute("Loading", false)
	p:SetAttribute("Result", nil)
	p:SetAttribute("LastNights", nil)
	p:SetAttribute("Lives",Match.lives[workspace:GetAttribute("Difficulty") or 2])
	p:SetAttribute("Aviso", "Sobrevive y activa la baliza")
	Session.start(p)
	local active = true
	local rescuePoint: Vector3? = nil
	local marker: Part? = nil
	local death: RBXScriptConnection? = nil
	local function move(character: Model)
		local h = character:WaitForChild("Humanoid", 10)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not active or not p.Parent or p.Character ~= character or not p:GetAttribute("Playing")
			or not root or not h or not h:IsA("Humanoid") or h.Health <= 0 then
			return
		end
		local spawnPoint = rescuePoint or Landscape.floor(0,0) or Vector3.new(0,12,0)
		rescuePoint = nil
		character:PivotTo(CFrame.new(spawnPoint + Vector3.yAxis * 5))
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
				p:SetAttribute("LastNights", if workspace:GetAttribute("SecondsLeft") == 0 then 5
					else math.max(0, (workspace:GetAttribute("Cycle") or 1) - 1))
				p:SetAttribute("Playing", false)
				p:SetAttribute("Buying",true)
				local at = h.RootPart and h.RootPart.Position or character:GetPivot().Position
				local ground = Landscape.floor(at.X,at.Z,at.Y+6)
				if not ground or ground.Y<0 then ground=Vector3.new(0,12,0) end
				local beacon=Instance.new("Part")
				beacon.Name="Auxilio"
				beacon.Anchored,beacon.CanCollide,beacon.CanQuery=true,false,false
				beacon.Position,beacon.Size=ground+Vector3.yAxis*2,Vector3.new(1,4,1)
				beacon.Color,beacon.Material=Color3.fromHex("8CFFCC"),Enum.Material.Neon
				beacon.Parent=workspace.Isla
				marker=beacon
				local prompt=Instance.new("ProximityPrompt",beacon)
				prompt.ObjectText=p.DisplayName
				prompt.ActionText="Reanimar · 1 vendaje"
				prompt.HoldDuration=1
				prompt.Triggered:Connect(function(ally)
					local body=Session.body(ally)
					if not active or not p.Parent or not body or not body.RootPart or marker~=beacon then return end
					if not Match.canRescue((body.RootPart.Position-beacon.Position).Magnitude,ally==p,
						ally:GetAttribute("Playing")==true,not p:GetAttribute("Playing")) then return end
					if not Inventory.trade(ally,{Vendaje=1},nil) then return end
					marker=nil
					beacon:Destroy()
					rescuePoint=ground
					p:SetAttribute("Playing",true)
					p:SetAttribute("Buying",false)
					p:SetAttribute("LastNights",nil)
					p:SetAttribute("Hambre",50)
					p:SetAttribute("Agua",50)
					p:SetAttribute("Correr",false)
					ally:SetAttribute("Rescued",true)
					if p.Character and p.Character~=character then task.spawn(move,p.Character) end
				end)
			end
		end)
	end
	local connection = p.CharacterAdded:Connect(move)
	if p.Character then
		task.spawn(move, p.Character)
	end
	return function()
		active = false
		if marker then marker:Destroy() end
		connection:Disconnect()
		if death then death:Disconnect() end
	end
end
return P
