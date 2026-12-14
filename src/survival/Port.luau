--!strict
local Session = require(script.Parent.Session)
local Landscape = require(script.Parent.Landscape)
local P = {}
local dock = require(script.Parent.Dock)
P.waitGroup = dock.waitGroup
function P.deploy(p: Player)
	p:SetAttribute("Queued", false)
	p:SetAttribute("Playing", true)
	p:SetAttribute("Loading", false)
	p:SetAttribute("Result", nil)
	p:SetAttribute("LastNights", nil)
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
		local spawnPoint = Landscape.floor(0,0) or Vector3.new(0,12,0)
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
