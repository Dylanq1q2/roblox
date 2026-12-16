--!strict
local B = require(game:GetService("ReplicatedStorage").Shared.Bag)
local View = require(game:GetService("ReplicatedStorage").Shared.StorageView)
local I = {}
local bags: { [Player]: B.Bag } = {}
local views: { [Player]: View.State } = {}
game:GetService("Players").PlayerRemoving:Connect(function(p)
	bags[p] = nil
	views[p] = nil
end)
local function sync(p: Player)
	local bag = bags[p]
	local armor = 0
	for i,slot in B.slots do
		local item = bag[-i]
		if item then armor += B.equipment[item.name].armor end
		p:SetAttribute("Gear"..slot,if item then item.name else nil)
	end
	p:SetAttribute("ToolUses",if bag[-7] then bag[-7].uses or 15 else 0)
	p:SetAttribute("Capacity",B.capacity(bag))
	p:SetAttribute("Armadura",armor)
	for i = 1, 25 do
		local stack = bag[i]
		p:SetAttribute("Stack" .. i, View.update(views[p], i, stack))
		p:SetAttribute("Slot" .. i, if stack then stack.name else nil)
		p:SetAttribute("Count" .. i, if stack then stack.count else nil)
	end
end
function I.reset(p: Player)
	bags[p] = {}
	views[p] = views[p] or View.new()
	sync(p)
end
function I.trade(p: Player, cost: B.Cost, item: string?): boolean
	if not p:GetAttribute("Playing") or not bags[p] or not B.trade(bags[p], cost, item) then
		return false
	end
	sync(p)
	return true
end
function I.tool(p: Player,name: string): boolean
	local bag = bags[p]
	if not bag or not bag[-7] or bag[-7].name~=name then return false end
	B.wear(bag)
	sync(p)
	return true
end
function I.exchange(p: Player, storage: B.Bag, chestView: View.State, index: number, deposit: boolean, expected: string): View.Result
	local bag = bags[p]
	if not bag or not p:GetAttribute("Playing") then return "Changed" end
	local result = if deposit then View.transfer(bag, storage, views[p], index, expected)
		else View.transfer(storage, bag, chestView, index, expected)
	if result == "Moved" then sync(p) end
	return result
end
local function valid(n: any,limit: number): boolean
	return typeof(n) == "number" and n % 1 == 0 and n >= 1 and n <= limit
end
function I.use(p: Player, h: Humanoid, slot: any, target: any)
	local bag = bags[p]
	if not bag then return end
	if target=="Unequip" and valid(slot,#B.slots) then
		if B.equip(bag,-slot) then sync(p) else p:SetAttribute("Aviso","Libera espacio primero") end
		return
	end
	local limit = B.capacity(bag)
	if not valid(slot,limit) then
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
	elseif target=="Give" then
		if not h.RootPart then return end
		local best: Player? = nil
		local range = 10
		for other in bags do
			local body = other.Character and other.Character:FindFirstChildOfClass("Humanoid")
			if other~=p and other:GetAttribute("Playing") and body and body.Health>0 and body.RootPart then
				local dist = (body.RootPart.Position-h.RootPart.Position).Magnitude
				if dist<range then best=other range=dist end
			end
		end
		if best and B.transfer(bag,bags[best],slot) then
			sync(best)
			p:SetAttribute("Aviso","Entregado a "..best.Name)
			best:SetAttribute("Aviso","+ "..item.." de "..p.Name)
		else p:SetAttribute("Aviso","Falta espacio o compañero cercano") end
	elseif target==nil and B.equipment[item] then
		B.equip(bag,slot)
	elseif valid(target,limit) then
		bag[slot], bag[target] = bag[target], stack
	elseif target == "Soltar" then
		B.take(bag, slot)
	elseif target == nil and B.food[item] then
		local bonus = B.food[item]
		p:SetAttribute("Hambre", math.min(100, p:GetAttribute("Hambre") + bonus[1]))
		p:SetAttribute("Agua", math.min(100, p:GetAttribute("Agua") + bonus[2]))
		if bonus[1]>0 then p:SetAttribute("Ate",true) end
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
