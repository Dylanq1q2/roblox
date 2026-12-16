--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage").Shared
local plans = require(shared.Plans)
local handItems = require(shared.HandItems)
local style = require(script.Parent.Style)

type Button = (Instance, string, number, number, number, () -> ()) -> TextButton

return function(
	menu: Frame,
	button: Button,
	choose: (number, boolean) -> (),
	craftNow: (number, number) -> ()
)
	local panel = Instance.new("Frame", menu)
	panel.Name = "Workshop"
	panel.Position = UDim2.fromOffset(276, 42)
	panel.Size = UDim2.fromOffset(258, 270)
	panel.BackgroundColor3 = Color3.fromHex("091A28")
	panel.ZIndex = 3
	Instance.new("UICorner", panel)
	style.edge(panel, "2B6878", 1)

	local tabMode: string = "Ready" -- "Ready" | "Items" | "Build"
	local currentId = 1
	local currentQty = 1
	local resetScroll = false

	local function tabBtn(label: string, x: number, mode: string)
		local b = button(panel, label, x, 6, 78, function()
			tabMode = mode
			resetScroll = true
		end)
		b.Size = UDim2.fromOffset(78, 26)
		b.TextSize = 11
		b.ZIndex = 4
		return b
	end

	local tabs = {
		Ready = tabBtn("★ Inicio", 6, "Ready"),
		Items = tabBtn("⚒️ Objetos", 90, "Items"),
		Build = tabBtn("🏗️ Base", 174, "Build"),
	}

	local list = Instance.new("ScrollingFrame", panel)
	list.Position = UDim2.fromOffset(6, 36)
	list.Size = UDim2.fromOffset(246, 114)
	list.BackgroundColor3 = Color3.fromHex("071521")
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.ZIndex = 4
	Instance.new("UICorner", list)

	local entries: { TextButton } = {}
	for i, name in plans.names do
		local info = handItems.planInfo(name)
		local entry = button(list, info.icon .. "  " .. name, 4, 0, 234, function()
			currentId = i
			currentQty = 1
		end)
		entry.Size = UDim2.fromOffset(234, 30)
		entry.TextSize = 12
		entry.TextXAlignment = Enum.TextXAlignment.Left
		entry.ZIndex = 5
		entries[i] = entry
	end

	local card = Instance.new("Frame", panel)
	card.Position = UDim2.fromOffset(6, 154)
	card.Size = UDim2.fromOffset(246, 110)
	card.BackgroundColor3 = Color3.fromHex("0E2536")
	card.ZIndex = 4
	Instance.new("UICorner", card)
	style.edge(card, "53E4CA", 1)

	local detailTitle = Instance.new("TextLabel", card)
	detailTitle.Position = UDim2.fromOffset(8, 5)
	detailTitle.Size = UDim2.fromOffset(230, 18)
	detailTitle.BackgroundTransparency = 1
	detailTitle.Font = Enum.Font.GothamBlack
	detailTitle.TextSize = 13
	detailTitle.TextColor3 = Color3.fromHex("FFE493")
	detailTitle.TextXAlignment = Enum.TextXAlignment.Left
	detailTitle.ZIndex = 5

	local detailDesc = Instance.new("TextLabel", card)
	detailDesc.Position = UDim2.fromOffset(8, 23)
	detailDesc.Size = UDim2.fromOffset(230, 24)
	detailDesc.BackgroundTransparency = 1
	detailDesc.Font = Enum.Font.Gotham
	detailDesc.TextSize = 10
	detailDesc.TextWrapped = true
	detailDesc.TextColor3 = Color3.fromHex("B9D8E5")
	detailDesc.TextXAlignment = Enum.TextXAlignment.Left
	detailDesc.ZIndex = 5

	local costLabel = Instance.new("TextLabel", card)
	costLabel.Position = UDim2.fromOffset(8, 48)
	costLabel.Size = UDim2.fromOffset(230, 22)
	costLabel.BackgroundTransparency = 1
	costLabel.Font = Enum.Font.GothamBold
	costLabel.TextSize = 11
	costLabel.TextWrapped = true
	costLabel.TextColor3 = Color3.fromHex("FFF4D9")
	costLabel.TextXAlignment = Enum.TextXAlignment.Left
	costLabel.ZIndex = 5

	local qtyBtn = button(card, "×1", 8, 72, 46, function()
		if not plans.build(currentId) then
			currentQty = currentQty % 5 + 1
		end
	end)
	qtyBtn.Size = UDim2.fromOffset(46, 32)
	qtyBtn.TextSize = 12
	qtyBtn.ZIndex = 5

	local actionBtn = button(card, "🔨 FABRICAR", 58, 72, 180, function()
		if plans.build(currentId) then
			choose(currentId, true)
		else
			craftNow(currentId, currentQty)
		end
	end)
	actionBtn.Size = UDim2.fromOffset(180, 32)
	actionBtn.TextSize = 13
	actionBtn.ZIndex = 5
	style.button(actionBtn, "65E2B1", "75FFD3")

	local bar = style.meter(actionBtn, "FFD36E")
	bar.ZIndex = 6

	local function countItem(name: string): number
		local total = 0
		for i = 1, 25 do
			if player:GetAttribute("Slot" .. i) == name then
				total += player:GetAttribute("Count" .. i) or 1
			end
		end
		return total
	end

	local function nearStation(stationName: string?): boolean
		if not stationName then
			return true
		end
		local island = workspace:FindFirstChild("Isla")
		local structures = island and island:FindFirstChild("Structures")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not structures or not root or not root:IsA("BasePart") then
			return false
		end
		for _, part in structures:GetChildren() do
			if part:IsA("BasePart") and part.Name == stationName and (part.Position - root.Position).Magnitude <= 16 then
				return true
			end
		end
		return false
	end

	local function hasMaterials(id: number, qty: number): boolean
		for k, n in plans.cost[id] do
			local have = if id == 17 and workspace:GetAttribute("Core") then 1 else countItem(k)
			if have < n * qty then
				return false
			end
		end
		return true
	end

	local controller = {}

	function controller.select(id: number)
		if plans.valid(id) then
			currentId = id
			currentQty = 1
			tabMode = if plans.build(id) then "Build" else "Items"
			resetScroll = true
		end
	end

	function controller.canPlaceNow(id: number): boolean
		return plans.valid(id) and plans.build(id) and hasMaterials(id, 1)
	end

	function controller.update(notice: TextButton)
		for mode, b in tabs do
			b.BackgroundColor3 = Color3.fromHex(if tabMode == mode then "197268" else "17414A")
		end

		local buildFilter: boolean? = if tabMode == "Build" then true elseif tabMode == "Items" then false else nil
		-- Sorting compares the same recipes many times. Count each stack once per update.
		local amounts: {[string]:number} = {}
		local stations: {[string]:boolean} = {}
		local readyNow: {[number]:boolean} = {}
		local function canMake(id: number): boolean
			if readyNow[id] ~= nil then return readyNow[id] end
			local station = plans.station[id]
			if station and stations[station] == nil then stations[station] = nearStation(station) end
			local ready = not station or stations[station]
			for key, cost in plans.cost[id] do
				if amounts[key] == nil then amounts[key] = countItem(key) end
				if amounts[key] < cost and not (id == 17 and workspace:GetAttribute("Core")) then ready = false end
			end
			readyNow[id] = ready
			return ready
		end
		local ordered = handItems.sortPlans(
			plans.names,
			buildFilter,
			tabMode == "Ready",
			canMake,
			plans.build,
			function(id: number)
				return plans.level[id] or 1
			end,
			workspace:GetAttribute("Core") == true
		)

		if not table.find(ordered,currentId) and ordered[1] then
			currentId,currentQty = ordered[1],1
		end
		local shown: {[number]:boolean} = {}
		local y = 4
		for _, id in ordered do
			local entry = entries[id]
			shown[id] = true
			local name = plans.names[id]
			local info = handItems.planInfo(name)
			local ready = canMake(id)
			local tag = if ready then "✓ Listo" else "Nv." .. (plans.level[id] or 1)
			entry.Text = "  " .. info.icon .. "   " .. name .. "     ·    " .. tag
			entry.TextColor3 = Color3.fromHex(if ready then "75FFD3" else "FFF4D9")
			entry.BackgroundColor3 = Color3.fromHex(if id == currentId then "236859" else "112F37")
			entry.Position = UDim2.fromOffset(4, y)
			entry.Visible = true
			y += 33
		end

		for id, entry in entries do entry.Visible = shown[id] == true end
		if resetScroll then
			list.CanvasPosition = Vector2.new(0,math.max(0,entries[currentId].Position.Y.Offset-40))
			resetScroll = false
		end
		local name = plans.names[currentId]
		local info = handItems.planInfo(name)
		local isBuild = plans.build(currentId)
		local station = plans.station[currentId]
		local stationOk = nearStation(station)
		local qty = if isBuild then 1 else currentQty
		local materialsOk = hasMaterials(currentId, qty)

		detailTitle.Text = info.icon .. "  " .. string.upper(name)
		detailDesc.Text = info.summary .. (if station then " · 📍 " .. station else " · ✋ A mano")

		local parts = {}
		for k, n in plans.cost[currentId] do
			local need = n * qty
			local have = if currentId == 17 and workspace:GetAttribute("Core") then 1 else countItem(k)
			table.insert(parts, string.format("%s %d/%d", k, have, need))
		end
		table.sort(parts)
		costLabel.Text = table.concat(parts, "  +  ")
		costLabel.TextColor3 = Color3.fromHex(if materialsOk then "98F5C4" else "FFAB98")

		local deadline = player:GetAttribute("CraftEnd")
		local crafting = deadline ~= nil
		qtyBtn.Visible = not isBuild
		qtyBtn.Text = "×" .. currentQty
		actionBtn.Position = UDim2.fromOffset(if isBuild then 8 else 58, 72)
		actionBtn.Size = UDim2.fromOffset(if isBuild then 230 else 180, 32)
		actionBtn.Interactable = not crafting and materialsOk and stationOk and not (currentId == 17 and workspace:GetAttribute("Beacon") == true)
		actionBtn.BackgroundColor3 = Color3.fromHex(if actionBtn.Interactable then "65E2B1" else "213F46")
		actionBtn.TextColor3 = Color3.fromHex(if actionBtn.Interactable then "0B302D" else "CFDEDA")
		if bar.Parent and bar.Parent:IsA("Frame") then bar.Parent.Visible = crafting end
		actionBtn.Text = if crafting
			then "🔨 Fabricando…"
			elseif currentId==17 and workspace:GetAttribute("Beacon") then "Baliza activa"
			elseif not stationOk and station then "📍 Acércate a " .. station
			elseif not materialsOk then "Faltan materiales"
			elseif isBuild then "🏗️ CONSTRUIR"
			else "🔨 FABRICAR"

		if type(deadline) == "number" then
			notice.Text = "🔨 Fabricando · " .. (player:GetAttribute("CraftName") or "")
			style.fill(bar, 1 - (deadline - workspace:GetServerTimeNow()) / (player:GetAttribute("CraftDuration") or 1))
		else
			style.fill(bar, 0)
		end
	end

	return controller
end
