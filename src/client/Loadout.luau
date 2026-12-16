--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage").Shared
local bag = require(shared.Bag)
local catalog = require(shared.ItemDisplay)
local style = require(script.Parent.Style)
local input = game:GetService("UserInputService")
type Button = (Instance, string, number, number, number, () -> ()) -> TextButton

return function(
	menu: Frame,
	slots: { TextButton },
	action: RemoteEvent,
	button: Button,
	selected: () -> number,
	pick: (number) -> ()
)
	local gear = Instance.new("Frame", menu)
	gear.Name = "Equipment"
	gear.Position = UDim2.fromOffset(0, 38)
	gear.Size = UDim2.new(1, 0, 1, -38)
	gear.ZIndex = 8
	gear.Active = true
	gear.Visible = false
	gear.BackgroundColor3 = Color3.fromHex("0B232B")
	Instance.new("UICorner", gear)

	local function control(x: number, y: number, w: number, fn: () -> ())
		local b = button(gear, "", x, y, w, fn)
		b.TextSize, b.ZIndex = 12, 9
		return b
	end

	local portrait = Instance.new("ViewportFrame", gear)
	portrait.Size = UDim2.fromOffset(150, 162)
	portrait.Position = UDim2.fromOffset(14, 8)
	portrait.BackgroundColor3, portrait.ZIndex = Color3.fromHex("091F30"), 9
	Instance.new("UICorner", portrait)
	style.edge(portrait, "53E4CA", 1)
	local camera = Instance.new("Camera", portrait)
	camera.CFrame, camera.FieldOfView = CFrame.lookAt(Vector3.new(2.2, 1.1, -8.5), Vector3.zero), 42
	portrait.CurrentCamera = camera
	local world = Instance.new("WorldModel", portrait)

	local function refresh()
		world:ClearAllChildren()
		local char = player.Character
		if not char then
			return
		end
		local original = char.Archivable
		char.Archivable = true
		local copy = char:Clone()
		char.Archivable = original
		if not copy then
			return
		end
		for _, node in copy:GetDescendants() do
			if node:IsA("BaseScript") or node:IsA("ModuleScript") then
				node:Destroy()
			elseif node:IsA("BasePart") then
				node.LocalTransparencyModifier = 0
			end
		end
		copy:PivotTo(CFrame.new())
		copy.Parent = world
	end

	local gearButtons = {}
	local labels = { "🧢 Cabeza", "🦺 Torso", "👖 Piernas", "🥾 Pies", "🎒 Bolsa", "📿 Accesorio", "🎣 Útil" }
	for i = 1, #bag.slots do
		gearButtons[i] = control(176, 8 + (i - 1) * 33, 354, function()
			action:FireServer("Slot", i, "Unequip")
		end)
		gearButtons[i].Size = UDim2.fromOffset(354, 29)
	end

	local inspect = control(14, 176, 150, function()
		action:FireServer("Slot", selected())
	end)
	inspect.Size = UDim2.fromOffset(150, 34)
	inspect.TextWrapped = true

	local giveBtn = control(14, 214, 150, function()
		action:FireServer("Slot", selected(), "Give")
	end)
	giveBtn.Size = UDim2.fromOffset(150, 28)
	giveBtn.Text = "🤝 Dar al más cercano"

	local search = Instance.new("TextBox", gear)
	search.PlaceholderText, search.Text = "🔍 Buscar objeto", ""
	search.Position, search.Size = UDim2.fromOffset(14, 246), UDim2.fromOffset(150, 28)
	search.BackgroundColor3, search.TextColor3 = Color3.fromHex("102031"), Color3.new(1, 1, 1)
	search.TextSize, search.ZIndex = 12, 9
	Instance.new("UICorner", search)

	local categories = {
		"Todo",
		"Natural",
		"Alimentos",
		"Bebidas",
		"Exploración",
		"Equipo",
		"Medicina",
		"Agricultura",
		"Procesados",
		"Construcción",
		"Ancestrales",
	}
	local category = 1
	local filter = control(176, 246, 174, function()
		category = category % #categories + 1
	end)
	filter.Size = UDim2.fromOffset(174, 28)

	local backBtn = control(356, 246, 174, function()
		gear.Visible = false
	end)
	backBtn.Size = UDim2.fromOffset(174, 28)
	backBtn.Text = "🎒 Volver a mochila"
	style.button(backBtn, "16735B", "55E5BD")

	local toggle = button(menu, "🛡️ Equipo", 370, 6, 124, function()
		gear.Visible = not gear.Visible
		if gear.Visible then
			refresh()
		else
			world:ClearAllChildren()
		end
	end)
	toggle.Size = UDim2.fromOffset(124, 28)
	toggle.TextSize = 12
	toggle.ZIndex = 10
	style.button(toggle,"1A4D49","69A28F")
	gear:GetPropertyChangedSignal("Visible"):Connect(function()
		if gear.Visible then style.focus(gearButtons[1]) elseif menu.Visible then style.focus(toggle) end
	end)

	menu:GetPropertyChangedSignal("Visible"):Connect(function()
		gear.Visible = false
		world:ClearAllChildren()
	end)

	local held: InputObject? = nil
	local source = 0
	for i, slot in slots do
		slot.InputBegan:Connect(function(event)
			if
				not gear.Visible
				and (event.UserInputType == Enum.UserInputType.Touch or event.UserInputType == Enum.UserInputType.MouseButton1)
			then
				source, held = i, event
			end
		end)
	end
	input.InputEnded:Connect(function(event)
		if
			not held
			or (
				event ~= held
				and not (held.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == held.UserInputType)
			)
		then
			return
		end
		held = nil
		if not menu.Visible or gear.Visible or not player:GetAttribute("Slot" .. source) then
			return
		end
		local pos = Vector2.new(event.Position.X, event.Position.Y)
		for i, slot in slots do
			local diff = pos - slot.AbsolutePosition
			if
				i ~= source
				and slot.Visible
				and diff.X >= 0
				and diff.Y >= 0
				and diff.X < slot.AbsoluteSize.X
				and diff.Y < slot.AbsoluteSize.Y
			then
				action:FireServer("Slot", source, i)
				pick(i)
				return
			end
		end
	end)

	return function()
		local capacity = player:GetAttribute("Capacity") or 20
		local rows = if capacity > 20 then 5 else 4
		local stepY = if rows == 5 then 39 else 48
		local slotH = if rows == 5 then 35 else 44
		local term = string.lower(search.Text)
		local group = categories[category]
		toggle.Text = if gear.Visible then "🎒 Bolsa y Taller" elseif term ~= "" or category > 1 then "🔍 Filtro ●" else "🛡️ Equipo"
		filter.Text = "Categoría · " .. group
		for i, slot in slots do
			local item = player:GetAttribute("Slot" .. i)
			local match = item
				and (category == 1 or (catalog[item] and catalog[item].category == group))
				and string.find(string.lower(item), term, 1, true)
			slot.Visible = i <= capacity and not gear.Visible and (not item or match ~= nil and match ~= false)
			slot.Size = UDim2.fromOffset(48, slotH)
			slot.Position = UDim2.fromOffset(10 + ((i - 1) % 5) * 51, 42 + math.floor((i - 1) / 5) * stepY)
		end
		for i, key in bag.slots do
			local name = player:GetAttribute("Gear" .. key)
			gearButtons[i].Text = labels[i]
				.. " · "
				.. (name or "Vacío")
				.. (if name and i == 7 then " (" .. (player:GetAttribute("ToolUses") or 0) .. "/15)" else "")
		end
		local name = player:GetAttribute("Slot" .. selected())
		local item = name and bag.equipment[name]
		local old = item and player:GetAttribute("Gear" .. item.slot)
		inspect.Text = if item
			then "Equipar " .. name .. "\n+" .. (item.armor - (if old then bag.equipment[old].armor else 0)) .. " armadura"
			else name or "Elige un objeto"
		inspect.Interactable = item ~= nil
		return gear.Visible
	end
end
