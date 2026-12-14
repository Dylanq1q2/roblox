--!strict
local Plans = require(game:GetService("ReplicatedStorage").Shared.Plans)
local Inventory = require(script.Parent.Inventory)
local Craft = {}
function Craft.nearby(p: Player,root: BasePart,i: number): boolean
	local station = Plans.station[i]
	if not station then return true end
	for _,part in workspace.Isla.Structures:GetChildren() do
		if part:IsA("BasePart") and part.Name==station and (part.Position-root.Position).Magnitude<=16 then return true end
	end
	p:SetAttribute("Aviso","Acércate a "..station)
	return false
end
function Craft.begin(p: Player,root: BasePart,i: number,n: any)
	if not Plans.batch(n) or p:GetAttribute("CraftEnd") or not Craft.nearby(p,root,i) then return end
	local round = workspace:GetAttribute("Round")
	local duration = Plans.duration(i)
	local name = Plans.names[i]
	for k=1,n do
		p:SetAttribute("CraftName",name.."  "..k.."/"..n)
		p:SetAttribute("CraftDuration",duration)
		p:SetAttribute("CraftEnd",workspace:GetServerTimeNow()+duration)
		task.wait(duration)
		if workspace:GetAttribute("Round")~=round or not p.Parent then return end
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if not p:GetAttribute("Playing") or not h or h.Health<=0 or h.RootPart~=root or not Craft.nearby(p,root,i) then break end
		if not Inventory.trade(p,Plans.cost[i],name) then
			p:SetAttribute("Aviso","Faltan materiales o espacio")
			break
		end
		p:SetAttribute("Crafted",true)
		p:SetAttribute("Aviso","+ "..name)
	end
	p:SetAttribute("CraftEnd",nil)
end
return Craft
