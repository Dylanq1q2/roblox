--!strict
local B = require(game:GetService("ReplicatedStorage").Shared.Bag)
local I = {}
local bags: { [Player]: B.Bag } = {}
game:GetService("Players").PlayerRemoving:Connect(function(p)
	bags[p] = nil
end)
local function sync(p: Player)
	for i = 1, 20 do
		p:SetAttribute("Slot" .. i, bags[p][i])
	end
end
function I.reset(p: Player)
	bags[p] = {}
	sync(p)
end
function I.trade(p: Player, cost: B.Cost, item: string?): boolean
	if not p:GetAttribute("Playing") or not bags[p] or not B.trade(bags[p], cost, item) then
		return false
	end
	sync(p)
	return true
end
local function valid(n: any): boolean
	return typeof(n) == "number" and n % 1 == 0 and n >= 1 and n <= 20
end
function I.use(p: Player, h: Humanoid, slot: any, target: any)
	local bag = bags[p]
	if not bag or not valid(slot) then
		return
	end
	local item = bag[slot]
	if not item then
		return
	end
	if valid(target) then
		bag[slot], bag[target] = bag[target], item
	elseif target == "Soltar" then
		bag[slot] = nil
	elseif target == nil and B.food[item] then
		local bonus = B.food[item]
		p:SetAttribute("Hambre", math.min(100, p:GetAttribute("Hambre") + bonus[1]))
		p:SetAttribute("Agua", math.min(100, p:GetAttribute("Agua") + bonus[2]))
		if item == "Vendaje" then
			h.Health = math.min(100, h.Health + 35)
		end
		bag[slot] = nil
	end
	sync(p)
end
return I
