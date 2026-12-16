--!strict
local R = require(game:GetService("ReplicatedStorage").Shared.Roles)
local Outfits = require(game:GetService("ReplicatedStorage").Shared.Outfits)
local Appearance = require(script.Parent.Appearance)
local players = game:GetService("Players")
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
local function near(p: Player): BasePart?
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	return if h and h.Health > 0 then h.RootPart else nil
end
remote.OnServerEvent:Connect(function(p, action)
	if p:GetAttribute("Loading") then return end
	if action ~= "Skill" and action ~= "Role" and action ~= "Pet" and action ~= "Outfit" then return end
	local root = near(p)
	if not root or not p:GetAttribute("Ready") then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now < (p:GetAttribute("MenuTime") or 0) then
		return
	end
	p:SetAttribute("MenuTime", now + 0.2)
	local role = p:GetAttribute("Role") or "Superviviente"
	if not p:GetAttribute("Playing") then
		if workspace:GetAttribute("ReservedRound") then return end
		if action == "Role" then
			p:SetAttribute("Role", R.next(role))
			Appearance.apply(p)
		end
		if action == "Outfit" then
			p:SetAttribute("OutfitMode", Outfits.nextMode(p:GetAttribute("OutfitMode")))
			Appearance.apply(p)
		end
		if action == "Pet" then
			p:SetAttribute("Pet", not p:GetAttribute("Pet"))
		end
		return
	end
	if action ~= "Skill" or now < (p:GetAttribute("Cooldown") or 0) then
		return
	end
	local mastery = p:GetAttribute(if role=="Médico" then "MedicXP" else "XP"..role) or 0
	p:SetAttribute("Cooldown", now + 30 - math.min(5,math.floor(mastery/5)))
	if role == "Médico" then
		for _, ally in players:GetPlayers() do
			local other = near(ally)
			if other and ally:GetAttribute("Playing") and (other.Position - root.Position).Magnitude <= 25 then
				local h = other.Parent and other.Parent:FindFirstChildOfClass("Humanoid")
				if h then
					h.Health = math.min(h.MaxHealth, h.Health + 25)
				end
			end
		end
	elseif role == "Explorador" then
		p:SetAttribute("Reveal", now + 10)
	else
		p:SetAttribute("Energia", 100)
	end
end)
return R
