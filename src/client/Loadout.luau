--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage").Shared
local bag = require(shared.Bag)
local catalog = require(shared.ItemDisplay)
local style = require(script.Parent.Style)
local input = game:GetService("UserInputService")
type Button = (Instance,string,number,number,number,()->())->TextButton
return function(menu: Frame, slots: {TextButton}, action: RemoteEvent, button: Button, selected: ()->number, pick: (number)->())
	local gear = Instance.new("Frame",menu)
	gear.Name = "Equipment"
	gear.Size = UDim2.fromScale(1,1)
	gear.ZIndex = 6
	gear.Active = true
	gear.Visible = false
	style.card(gear)
	local function control(x: number,y: number,w: number,fn: ()->())
		local b = button(gear,"",x,y,w,fn)
		b.TextSize,b.ZIndex = 12,7
		return b
	end
	local portrait = Instance.new("ViewportFrame",gear)
	portrait.Size = UDim2.fromOffset(137,149)
	portrait.Position = UDim2.fromOffset(8,8)
	portrait.BackgroundColor3,portrait.ZIndex = Color3.fromHex("091F30"),7
	local camera = Instance.new("Camera",portrait)
	camera.CFrame,camera.FieldOfView = CFrame.lookAt(Vector3.new(2,1,-9),Vector3.zero),42
	portrait.CurrentCamera = camera
	local world = Instance.new("WorldModel",portrait)
	local function refresh()
		world:ClearAllChildren()
		local char = player.Character
		if not char then return end
		local original = char.Archivable
		char.Archivable = true
		local copy = char:Clone()
		char.Archivable = original
		if not copy then return end
		for _,node in copy:GetDescendants() do
			if node:IsA("BaseScript") or node:IsA("ModuleScript") then node:Destroy() end
		end
		copy:PivotTo(CFrame.new())
		copy.Parent = world
	end
	local gearButtons = {}
	local labels = {"Cabeza","Torso","Piernas","Pies","Bolsa","Accesorio","Útil"}
	for i=1,#bag.slots do
		gearButtons[i] = control(152,8+(i-1)*35,208,function()
			action:FireServer("Slot",i,"Unequip")
		end)
	end
	local inspect = control(8,163,137,function() action:FireServer("Slot",selected()) end)
	inspect.TextWrapped = true
	control(8,200,137,function() action:FireServer("Slot",selected(),"Give") end).Text = "Dar al más cercano"
	local search = Instance.new("TextBox",gear)
	search.PlaceholderText,search.Text = "Buscar objeto",""
	search.Position,search.Size = UDim2.fromOffset(8,254),UDim2.fromOffset(138,32)
	search.BackgroundColor3,search.TextColor3 = Color3.fromHex("102031"),Color3.new(1,1,1)
	search.TextSize,search.ZIndex = 14,7
	local categories = {"Todo","Natural","Alimentos","Bebidas","Exploración","Equipo","Medicina","Agricultura","Procesados","Construcción","Ancestrales"}
	local category = 1
	local filter = control(152,254,111,function() category=category%#categories+1 end)
	control(267,254,93,function() gear.Visible=false end).Text="Ver bolsa"
	local toggle = button(menu,"Equipo",0,-42,82,function()
		menu.Workshop.Visible=false
		gear.Visible = not gear.Visible
		if gear.Visible then refresh() else world:ClearAllChildren() end
	end)
	menu:GetPropertyChangedSignal("Visible"):Connect(function()
		gear.Visible = false
		world:ClearAllChildren()
	end)
	local held: InputObject? = nil
	local source = 0
	for i,slot in slots do
		slot.InputBegan:Connect(function(event)
			if not gear.Visible and (event.UserInputType==Enum.UserInputType.Touch or event.UserInputType==Enum.UserInputType.MouseButton1) then
				source,held = i,event
			end
		end)
	end
	input.InputEnded:Connect(function(event)
		if not held or (event~=held and not (held.UserInputType==Enum.UserInputType.MouseButton1 and event.UserInputType==held.UserInputType)) then return end
		held = nil
		if not menu.Visible or gear.Visible or not player:GetAttribute("Slot"..source) then return end
		local pos = Vector2.new(event.Position.X,event.Position.Y)-game:GetService("GuiService"):GetGuiInset()
		for i,slot in slots do
			local diff = pos-slot.AbsolutePosition
			if i~=source and slot.Visible and diff.X>=0 and diff.Y>=0 and diff.X<slot.AbsoluteSize.X and diff.Y<slot.AbsoluteSize.Y then
				action:FireServer("Slot",source,i)
				pick(i)
				return
			end
		end
	end)
	return function()
		local capacity = player:GetAttribute("Capacity") or 20
		local step = if capacity>20 then 35 else 43
		local term = string.lower(search.Text)
		local group = categories[category]
		toggle.Text = if gear.Visible then "Mochila" elseif term~="" or category>1 then "Filtro ●" else "Equipo"
		filter.Text = group
		for i,slot in slots do
			local item = player:GetAttribute("Slot"..i)
			local match = item and (category==1 or catalog[item].category==group) and string.find(string.lower(item),term,1,true)
			slot.Visible = i<=capacity and not gear.Visible and (not item or match~=nil and match~=false)
			slot.Size = UDim2.fromOffset(68,step-3)
			slot.Position = UDim2.fromOffset(8+(i-1)%5*71,8+math.floor((i-1)/5)*step)
		end
		for i,key in bag.slots do
			local name = player:GetAttribute("Gear"..key)
			gearButtons[i].Text = labels[i].." · "..(name or "—")..(if name and i==7 then " "..player:GetAttribute("ToolUses").."/15" else "")
		end
		local name = player:GetAttribute("Slot"..selected())
		local item = name and bag.equipment[name]
		local old = item and player:GetAttribute("Gear"..item.slot)
		inspect.Text = if item then "Equipar "..name.."\nArmadura "..(if old then bag.equipment[old].armor else 0).." → "..item.armor else name or "Elige un objeto"
		inspect.Interactable = item~=nil
		return gear.Visible
	end
end
