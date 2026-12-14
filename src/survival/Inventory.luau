--!strict
local B = require(game:GetService("ReplicatedStorage").Shared.Bag)
local I = {}
local bags: { [Player]: B.Bag } = {}
game:GetService("Players").PlayerRemoving:Connect(function(p)
	bags[p] = nil
end)
local function sync(p: Player)
	for i = 1, 20 do
		local stack = bags[p][i]
		p:SetAttribute("Slot" .. i, if stack then stack.name else nil)
		p:SetAttribute("Count" .. i, if stack then stack.count else nil)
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
	if target == "Sort" then
		B.sort(bag)
		sync(p)
		return
	end
	local stack = bag[slot]
	if not stack then
		return
	end
	local item = stack.name
	if target == "Split" then
		B.split(bag, slot)
	elseif valid(target) then
		bag[slot], bag[target] = bag[target], stack
	elseif target == "Soltar" then
		B.take(bag, slot)
	elseif target == nil and B.food[item] then
		local bonus = B.food[item]
		p:SetAttribute("Hambre", math.min(100, p:GetAttribute("Hambre") + bonus[1]))
		p:SetAttribute("Agua", math.min(100, p:GetAttribute("Agua") + bonus[2]))
		p:SetAttribute("Ate",true)
		if item=="Agua turbia" then p:SetAttribute("Cordura",math.max(0,p:GetAttribute("Cordura")-12)) end
		if item=="Elixir" then p:SetAttribute("Cordura",100) end
		if item=="Tónico" then p:SetAttribute("Energia",100) end
		if item == "Vendaje" or item=="Bálsamo" then
			h.Health = math.min(100, h.Health + (if item=="Vendaje" then 35 else 50))
		end
		B.take(bag, slot)
	end
	sync(p)
end
return I
