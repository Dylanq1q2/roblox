--!strict
local player = game:GetService("Players").LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local screen = Instance.new("ScreenGui")
screen.Name = "Wildlands"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")
local startup = Instance.new("TextLabel", screen)
startup.Size = UDim2.fromScale(0.82, 0.16)
startup.AnchorPoint = Vector2.new(0.5, 0.5)
startup.Position = UDim2.fromScale(0.5, 0.5)
startup.BackgroundColor3 = Color3.fromHex("0B1926")
startup.TextColor3 = Color3.fromHex("FFF4D9")
startup.Font = Enum.Font.GothamBold
startup.TextSize = 17
startup.TextWrapped = true
startup.ZIndex = 20
startup.Text = "Preparando el puerto…"
local function channel(name: string): RemoteEvent
	local event = storage:WaitForChild(name, 10)
	if not event or not event:IsA("RemoteEvent") then
		startup.Text = if game:GetService("RunService"):IsStudio()
			then "Falta " .. name .. ". Detén Play, abre survival.rbxlx actualizado y vuelve a probar."
			else "No se pudo conectar al puerto. Vuelve a entrar."
		error("THE WILDLANDS · Falta ReplicatedStorage." .. name)
	end
	return event
end
local action = channel("Action")
local board = channel("Board")
local ui = Instance.new("Frame", screen)
ui.BackgroundTransparency = 1
local scale = Instance.new("UIScale", ui)
local Style = require(script.Parent.Style)
local dim = Style.veil(screen)
local Outfits = require(storage.Shared.Outfits)
local firstPerson = require(script.Parent.FirstPerson)(ui)
local portLayout = require(storage.Shared.PortLayout)
local islandLayout = require(storage.Shared.IslandLayout)
local layout = require(storage.Shared.Layout)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local function applyRect(gui: GuiObject, rect: { x: number, y: number, w: number, h: number })
	gui.Position = UDim2.fromOffset(rect.x, rect.y)
	gui.Size = UDim2.fromOffset(rect.w, rect.h)
end
local function panel(parent: Instance, x: number, y: number, w: number, h: number)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(w, h)
	frame.BackgroundColor3 = Color3.fromHex("0B1926")
	frame.BackgroundTransparency = 0.14
	frame.Parent = parent
	Instance.new("UICorner", frame)
	return frame
end
local function button(parent: Instance, label: string, x: number, y: number, w: number, callback: () -> ())
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 32)
	b.Position = UDim2.fromOffset(x, y)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.BackgroundColor3 = Color3.fromHex("17414A")
	b.TextColor3 = Color3.fromHex("FFF4D9")
	b.Text = label
	b.Parent = parent
	Instance.new("UICorner", b)
	b.Activated:Connect(callback)
	return b
end
local hud = panel(ui, 8, 6, 186, 184)
Style.card(hud)
local condition = button(hud,"",0,188,186,function() end)
condition.Selectable = false
condition.TextSize = 11
condition.TextWrapped = true
condition.BackgroundColor3 = Color3.fromHex("0B292D")
local barOrder = { "Salud", "Hambre", "Agua", "Energia", "Cordura", "Armadura" }
local barFrames: { [string]: Frame } = {}
local bars: { [string]: Frame } = {}
local labels: { [string]: TextLabel } = {}
local values: { [string]: TextLabel } = {}
for i, k in barOrder do
	local bar = panel(hud, 8, 6 + (i - 1) * 23, 170, 20)
	bar.BackgroundTransparency = 1
	local track = panel(bar,86,7,54,7)
	track.BackgroundColor3,track.BackgroundTransparency = Color3.fromHex("071D24"),0
	local fill = panel(track, 0, 0, 54, 7)
	fill.BackgroundTransparency = 0
	fill.Size = UDim2.fromScale(1,1)
	fill.BackgroundColor3 = Color3.fromHex(({ "FF7664", "FFC16C", "60D6FF", "88EF93", "CA9FFF", "C9DFE5" })[i])
	Style.surface(fill, fill.BackgroundColor3:ToHex())
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(0,86,1,0)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.Parent = bar
	local number = Style.label(bar,"Value","",12,"E7F7DF")
	number.TextXAlignment = Enum.TextXAlignment.Right
	values[k] = number
	barFrames[k], bars[k], labels[k] = bar, fill, l
end
local function run()
	action:FireServer("Correr")
end
local sprint = button(hud, "Correr", 8, 146, 170, run)
game:GetService("ContextActionService"):BindAction("Sprint", function(_, state)
	if state == Enum.UserInputState.Begin then
		run()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
local menu = panel(ui, 0, 0, 544, 320)
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
Style.card(menu)
menu.Visible = false
local modalGuard = Instance.new("TextButton", menu)
modalGuard.Size = UDim2.fromScale(1, 1)
modalGuard.BackgroundTransparency = 1
modalGuard.Text = ""
modalGuard.Modal = true
modalGuard.Selectable = false
modalGuard.AutoButtonColor = false
modalGuard.ZIndex = 1
local menuTitle = Instance.new("TextLabel", menu)
Style.eye(menu,23,20,28)
menuTitle.Position = UDim2.fromOffset(43, 6)
menuTitle.Size = UDim2.fromOffset(260, 28)
menuTitle.BackgroundTransparency = 1
menuTitle.Font = Enum.Font.GothamBlack
menuTitle.TextSize = 15
menuTitle.TextColor3 = Color3.fromHex("62F8CD")
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Text = "MOCHILA Y TALLER"
local capacityLabel = Style.label(menu,"Capacity","",12,"F8D38D")
capacityLabel.Position,capacityLabel.Size = UDim2.fromOffset(278,6),UDim2.fromOffset(84,28)
menuTitle.ZIndex = 10
local closeMenu = button(menu, "×", 500, 6, 36, function()
	menu.Visible = false
	firstPerson.update(player:GetAttribute("Playing") == true, false, false)
end)
closeMenu.Size = UDim2.fromOffset(36, 28)
closeMenu.ZIndex,closeMenu.TextSize = 10,20
local placing = false
local heldSlot = 1
player:GetAttributeChangedSignal("HeldSlot"):Connect(function()
	local slot = player:GetAttribute("HeldSlot")
	if type(slot) == "number" and slot >= 1 and slot <= 5 then
		heldSlot = slot
	else
		heldSlot = 1
	end
end)
local lastDodgeUntil = 0
local function checkDodge()
	task.defer(function()
		if player:GetAttribute("GuardKind") ~= "Dodge" then
			return
		end
		local untilTime = player:GetAttribute("GuardUntil")
		if type(untilTime) ~= "number" or untilTime <= lastDodgeUntil or untilTime <= workspace:GetServerTimeNow() then
			return
		end
		lastDodgeUntil = untilTime
		local char = player.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if humanoid and root and root:IsA("BasePart") then
			local direction = if humanoid.MoveDirection.Magnitude > 0 then humanoid.MoveDirection.Unit else -root.CFrame.LookVector
			root:ApplyImpulse(direction * root.AssemblyMass * 28)
		end
	end)
end
player:GetAttributeChangedSignal("GuardUntil"):Connect(checkDodge)
player:GetAttributeChangedSignal("GuardKind"):Connect(checkDodge)
local toggle = button(ui, "🎒 Mochila", 0, 6, 104, function()
	if player:GetAttribute("StorageOpen") == true then
		return
	end
	placing = false
	menu.Visible = not menu.Visible
	firstPerson.update(player:GetAttribute("Playing") == true, menu.Visible, false)
end)
toggle.Position = UDim2.new(1, -112, 0, 6)
local selected = 1
menu.Name, menu.SelectionGroup = "Backpack", true
local items = require(storage.Shared.ItemDisplay)
local bagRules = require(storage.Shared.Bag)
local hintsUntil = 0
local badge = require(script.Parent.Badge)
local slots: { TextButton } = {}
for i = 1, 25 do
	local b = button(menu, "", 10 + ((i - 1) % 5) * 51, 42 + math.floor((i - 1) / 5) * 48, 48, function()
		if player:GetAttribute("Slot" .. i) then
			hintsUntil = os.clock() + 4
			selected = i
		else
			action:FireServer("Slot", selected, i)
			selected = i
		end
	end)
	b.TextWrapped = true
	b.TextSize = 10
	b.Size = UDim2.fromOffset(48, 44)
	b.ZIndex = 3
	Style.round(b,6)
	b.Name = "Slot"..i
	Style.edge(b, "47809A", 1)
	slots[i] = b
end
local pendingFocus = false
menu:GetPropertyChangedSignal("Visible"):Connect(function()
	if not menu.Visible then
		pendingFocus = false
		Style.focus(nil)
	else
		pendingFocus = pendingFocus or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	end
end)
local loadout = require(script.Parent.Loadout)(menu,slots,action,button,function() return selected end,function(i: number) selected=i end)
local useBtn = button(menu, "Usar", 10, 280, 78, function()
	local item = player:GetAttribute("Slot" .. selected)
	if type(item) == "string" and bagRules.food[item] then
		firstPerson.consume()
	end
	action:FireServer("Slot", selected)
end)
useBtn.Size = UDim2.fromOffset(78, 30)
useBtn.TextSize = 11
useBtn.ZIndex = 3
Style.button(useBtn, "16735B", "55E5BD")
local dropBtn = button(menu, "Soltar 1", 218, 280, 50, function()
	action:FireServer("Slot", selected, "Soltar")
end)
dropBtn.Size = UDim2.fromOffset(50, 30)
dropBtn.TextSize = 11
dropBtn.TextColor3 = Color3.fromHex("FFB997")
dropBtn.ZIndex = 3
local notice = button(menu, "", 10, 240, 258, function() end)
notice.Size = UDim2.fromOffset(258, 36)
notice.TextSize = 11
notice.TextWrapped = true
notice.Selectable = false
notice.ZIndex = 3
notice.BackgroundColor3 = Color3.fromHex("0A272D")
local plans = require(storage.Shared.Plans)
local plan, rotation, quantity = 1, 0, 1
local placeAllowed = false
local ghost = Instance.new("Part")
ghost.Anchored = true
ghost.CanCollide = false
ghost.CanQuery = false
ghost.Transparency = 0.45
ghost.Material = Enum.Material.ForceField
ghost.Color = Color3.fromHex("53E4CA")
local ghostOutline = Instance.new("SelectionBox", ghost)
ghostOutline.Adornee = ghost
ghostOutline.LineThickness = 0.06
ghostOutline.Color3 = Color3.fromHex("53E4CA")
local workshop = require(script.Parent.Workshop)(menu, button, function(i: number, startPlacing: boolean)
	hintsUntil = 0
	plan, quantity = i, 1
	if startPlacing then
		menu.Visible = false
		placing = true
		firstPerson.update(player:GetAttribute("Playing") == true, false, true)
	end
end, function(i: number, qty: number)
	action:FireServer("Plan", i, Vector3.zero, 0, qty)
end)
local buildBar = panel(ui, 0, 0, 360, 64)
buildBar.AnchorPoint = Vector2.new(0.5, 1)
buildBar.Position = UDim2.new(0.5, 0, 1, -86)
buildBar.Visible = false
Style.card(buildBar)
local buildNotice = button(buildBar, "", 8, 4, 344, function() end)
buildNotice.Size = UDim2.fromOffset(344, 22)
buildNotice.BackgroundTransparency = 1
buildNotice.Selectable = false
buildNotice.TextSize = 12
local function confirmBuild()
	if not placing or not ghost.Parent or not placeAllowed then
		return
	end
	action:FireServer("Plan", plan, ghost.Position, rotation, 1)
	placing = false
	ghost.Parent = nil
	firstPerson.update(player:GetAttribute("Playing") == true, menu.Visible, false)
end
local confirmBtn = button(buildBar, "✅ Colocar", 8, 28, 120, confirmBuild)
confirmBtn.Size = UDim2.fromOffset(120, 30)
confirmBtn.TextSize = 12
Style.button(confirmBtn, "16755D", "75FFD3")
local rotateBtn = button(buildBar, "🔄 Girar · R", 132, 28, 114, function()
	rotation = (rotation + 1) % 4
end)
rotateBtn.Size = UDim2.fromOffset(114, 30)
rotateBtn.TextSize = 12
local cancelBuildBtn = button(buildBar, "× Cancelar", 250, 28, 102, function()
	placing = false
	ghost.Parent = nil
	firstPerson.update(player:GetAttribute("Playing") == true, menu.Visible, false)
end)
cancelBuildBtn.Size = UDim2.fromOffset(102, 30)
cancelBuildBtn.TextSize = 12
Style.button(cancelBuildBtn, "7D2B38", "FF9275")
UserInputService.InputBegan:Connect(function(input, used)
	if used or not player:GetAttribute("Playing") or player:GetAttribute("StorageOpen") == true then
		return
	end
	local n = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
	if n >= 1 and n <= 5 and not menu.Visible and not placing then
		heldSlot = n
		action:FireServer("Hold", n)
		local item = player:GetAttribute("Slot" .. n)
		if type(item) == "string" and bagRules.food[item] then
			firstPerson.consume()
			action:FireServer("Slot", n)
		end
	end
	if input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.ButtonY then
		if placing then
			placing = false
			ghost.Parent = nil
		else
			menu.Visible = not menu.Visible
			if input.KeyCode == Enum.KeyCode.ButtonY and menu.Visible then pendingFocus = true end
		end
		firstPerson.update(player:GetAttribute("Playing") == true, menu.Visible, placing)
	elseif placing then
		if input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonX then
			rotation = (rotation + 1) % 4
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.ButtonB then
			placing = false
			ghost.Parent = nil
			firstPerson.update(player:GetAttribute("Playing") == true, menu.Visible, false)
		end
	end
end)
local splitBtn = button(menu, "½ Mitad", 92, 280, 56, function()
	action:FireServer("Slot", selected, "Split")
end)
splitBtn.Size = UDim2.fromOffset(56, 30)
splitBtn.TextSize = 11
splitBtn.ZIndex = 3
local sortBtn = button(menu, "✨ Ordenar", 152, 280, 62, function()
	action:FireServer("Slot", selected, "Sort")
end)
sortBtn.Size = UDim2.fromOffset(62, 30)
sortBtn.TextSize = 11
sortBtn.ZIndex = 3
local surface = RaycastParams.new()
surface.FilterType = Enum.RaycastFilterType.Include
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Include
local function updateGhost()
	if player:GetAttribute("Playing") ~= true or not placing or menu.Visible or player:GetAttribute("StorageOpen") == true or not plans.build(plan) then
		ghost.Parent = nil
		placeAllowed = false
		confirmBtn.Interactable = false
		return
	end
	local enough = true
	for k, n in plans.cost[plan] do
		local have = 0
		for i = 1, 25 do
			if player:GetAttribute("Slot" .. i) == k then have += player:GetAttribute("Count" .. i) or 1 end
		end
		if plan == 17 and workspace:GetAttribute("Core") then have = 1 end
		if have < n then enough = false end
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local island = workspace:FindFirstChild("Isla")
	if not root or not root:IsA("BasePart") or not island then
		ghost.Parent = nil
		placeAllowed = false
		confirmBtn.Interactable = false
		return
	end
	local cam = workspace.CurrentCamera
	local look = if cam then cam.CFrame.LookVector else root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then flat = root.CFrame.LookVector end
	flat = Vector3.new(flat.X, 0, flat.Z).Unit
	local d = plans.shape[plan - 7]
	ghost.Size = Vector3.new(d[1], d[2], d[3])
	surface.FilterDescendantsInstances = { island, workspace.Terrain }
	overlap.FilterDescendantsInstances = { island }
	local structures = island:FindFirstChild("Structures")

	local bestPose: CFrame = CFrame.new()
	local bestAllowed = false
	local bestReason = "⚠️ Busca terreno llano y libre"
	for _, dist in { 8, 11 } do
		local pos = root.Position + flat * dist
		local x, z = plans.snap(pos.X), plans.snap(pos.Z)
		local center = workspace:Raycast(Vector3.new(x, root.Position.Y + 12, z), -Vector3.yAxis * 32, surface)
		local parent: BasePart? = nil
		local height: number? = nil
		if center and center.Instance:IsA("BasePart") and (center.Instance:GetAttribute("Structure") or (structures and center.Instance.Parent == structures)) then
			parent = center.Instance
			height = plans.stack(plan, center.Instance.Name, center.Position.Y)
		elseif plan ~= 13 then
			height = plans.support(x, z, function(px, pz)
				local hit = workspace:Raycast(Vector3.new(px, root.Position.Y + 12, pz), -Vector3.yAxis * 32, surface)
				if not hit or hit.Instance ~= workspace.Terrain or hit.Material == Enum.Material.Water then return nil end
				return hit.Position.Y
			end)
		end
		local at = Vector3.new(x, height or root.Position.Y - 3, z)
		local pose = CFrame.new(x, d[4], z)
			* CFrame.Angles(0, rotation * math.pi / 2, 0)
			* CFrame.Angles(if plan == 12 then math.rad(26) else 0, 0, 0)
			+ Vector3.yAxis * (at.Y - (if plan == 13 then d[4] - d[2] / 2 else 0))
		local occupiedSpot = false
		if height ~= nil then
			for _, obstacle in workspace:GetPartBoundsInBox(pose, Vector3.new(d[1], d[2], d[3]) - Vector3.one * 0.08, overlap) do
				if obstacle ~= parent and (obstacle.CanCollide or (structures and obstacle.Parent == structures) or obstacle:GetAttribute("Structure")) then
					occupiedSpot = true
					break
				end
			end
		end
		local ground = height ~= nil and x * x + z * z >= 144
		local beaconBlocked = plan == 17 and workspace:GetAttribute("Beacon") == true
		local free = not beaconBlocked
		local allowed = enough and not occupiedSpot and plans.canPlace(at.Magnitude, (at - root.Position).Magnitude, ground, free)
		local reason = if allowed then "✅ Listo · Clic o toca Colocar"
			elseif beaconBlocked then "⚠️ La baliza ya está colocada"
			elseif not enough then "Faltan materiales"
			elseif x * x + z * z < 144 then "⚠️ Aléjate un poco del centro"
			elseif plan == 13 and height == nil then "⚠️ Apunta encima de una pared o pilar"
			elseif occupiedSpot then "⚠️ Espacio ocupado"
			else "⚠️ Busca terreno llano y libre"
		if allowed then
			bestPose, bestAllowed, bestReason = pose, true, reason
			break
		end
		bestPose, bestAllowed, bestReason = pose, false, reason
	end
	ghost.CFrame = bestPose
	placeAllowed = bestAllowed
	confirmBtn.Interactable = bestAllowed
	local tint = Color3.fromHex(if bestAllowed then "53E4CA" else "F45757")
	ghost.Color = tint
	ghostOutline.Color3 = tint
	buildNotice.Text = bestReason
	ghost.Parent = workspace
end
RunService.RenderStepped:Connect(updateGhost)
local clock = button(ui, "", 0, 6, 202, function() end)
clock.Position = UDim2.new(0.5, -101, 0, 6)
local status = button(ui, "", 0, 42, 240, function() end)
status.Position = UDim2.new(0.5, -120, 0, 42)
for _, readout in {clock,status} do
	readout.Interactable, readout.Selectable = false, false
	Style.card(readout)
end
clock.TextColor3,clock.Font = Color3.fromHex("FFE2A4"),Enum.Font.GothamBlack
local watch = Style.eye(status,16,14,20)
local rules = require(storage.Shared.Rules)
local port = button(ui, "", 0, 6, 364, function() end)
port.Position = UDim2.new(0.5, -182, 0, 6)
port.Font = Enum.Font.GothamBlack
port.TextColor3 = Color3.fromHex("FFE6B7")
port.TextSize = 15
port.Selectable = false
Style.card(port)

local objective = button(ui, "", 0, 0, 352, function() end)
objective.Position = UDim2.new(0.5, -176, 1, -42)
local skip = button(ui,"Saltar",0,0,69,function() end)
Style.button(objective,"0D3337","70C8A3")
skip.Visible = false
skip.Position = UDim2.new(0.5,129,1,-42)
local guide = require(script.Parent.Tutorial)(objective,skip,function(id: number?, pickKind: string?)
	if player:GetAttribute("StorageOpen") == true then
		return
	end
	local equip = menu:FindFirstChild("Equipment")
	if equip and equip:IsA("GuiObject") then equip.Visible = false end
	if pickKind == "Fruta" then
		for i = 1, 25 do
			local item = player:GetAttribute("Slot" .. i)
			if item == "Mango" or item == "Coco" or item == "Baya" or item == "Plátano" then
				selected = i
				hintsUntil = os.clock() + 4
				break
			end
		end
		placing = false
		menu.Visible = true
		firstPerson.update(player:GetAttribute("Playing") == true, true, false)
		return
	end
	if id then
		plan, quantity, hintsUntil = id, 1, 0
		workshop.select(id)
		if workshop.canPlaceNow(id) then
			menu.Visible = false
			placing = true
			firstPerson.update(true, false, true)
			return
		end
	end
	placing = false
	menu.Visible = true
	firstPerson.update(player:GetAttribute("Playing") == true, true, false)
end)
local score = button(ui, "", 0, 42, 360, function() end)
score.TextSize = 12
score.Selectable = false
score.Position = UDim2.new(0.5, -180, 0, 42)
local roleButton = button(ui, "", 0, 80, 190, function()
	action:FireServer(if player:GetAttribute("Playing") then "Skill" else "Role")
end)
roleButton.Position = UDim2.new(0.5, -95, 0, 80)
local skinButton = button(ui, "", 0, 118, 106, function()
	action:FireServer("Outfit")
end)
skinButton.TextSize = 12
local petButton = button(ui, "", 0, 118, 80, function()
	action:FireServer("Pet")
end)
petButton.TextSize = 12
petButton.Position = UDim2.new(0.5, 15, 0, 118)
local pet = Instance.new("Part")
pet.Shape = Enum.PartType.Ball
pet.Anchored = true
pet.CanCollide = false
pet.CanQuery = false
pet.Material = Enum.Material.Neon
pet.Color = Color3.fromRGB(100, 246, 188)
pet.Size = Vector3.one * 0.8
Instance.new("PointLight", pet)
local markers: { Highlight } = {}
local refresh = 0
local function updateRole(playing: boolean)
	local now = workspace:GetServerTimeNow()
	local role = player:GetAttribute("Role") or "Superviviente"
	local cd = math.ceil((player:GetAttribute("Cooldown") or 0) - now)
	roleButton.Text = if playing
		then (if cd > 0 then "Recarga · " .. cd else "Usar · " .. role)
		else "Clase · " .. role
	petButton.Visible = not playing
	skinButton.Visible = not playing
	petButton.Text = if player:GetAttribute("Pet") then "✨ Luz: Sí" else "✨ Luz: No"
	skinButton.Text = "👕 " .. Outfits.label(player:GetAttribute("OutfitMode"))
	local char = player.Character
	if playing and char and player:GetAttribute("Pet") then
		local pivot = char:GetPivot()
		pet.Position = pivot.Position + pivot.RightVector * 2.4 + Vector3.yAxis * (1.8 + math.sin(now * 3) * 0.3) - pivot.LookVector * 1.8
		pet.Parent = workspace
	else
		pet.Parent = nil
	end
	if now < refresh then
		return
	end
	refresh = now + 1
	for _, mark in markers do
		mark:Destroy()
	end
	table.clear(markers)
	local island = workspace:FindFirstChild("Isla")
	if playing and char and island and now < (player:GetAttribute("Reveal") or 0) then
		for _, tile in island:GetChildren() do
			if #markers>=Style.quality*6 then break end
			if tile:IsA("BasePart") and (tile.Position - char:GetPivot().Position).Magnitude < 44 then
				local resource = tile:FindFirstChildOfClass("Part")
				if resource then
					table.insert(markers, Instance.new("Highlight", resource))
				end
			end
		end
	end
end
local lastPunch = -1
local function punch()
	if menu.Visible or placing or player:GetAttribute("StorageOpen") == true or not player:GetAttribute("Playing") or os.clock() - lastPunch < 0.44 then
		return
	end
	lastPunch = os.clock()
	firstPerson.swing(1)
	action:FireServer("Punch")
end
local attack = button(ui, "Puños", 0, 46, 104, punch)
attack.Position = UDim2.new(1, -112, 0, 46)
UserInputService.InputBegan:Connect(function(input, used)
	if
		not used
		and player:GetAttribute("StorageOpen") ~= true
		and (
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.F
			or input.KeyCode == Enum.KeyCode.ButtonR2
		)
	then
		if placing then
			confirmBuild()
		else
			punch()
		end
	end
end)
local function defend(kind: string)
	if player:GetAttribute("Playing") and not menu.Visible and not placing and player:GetAttribute("StorageOpen") ~= true then action:FireServer(kind) end
end
local dodge = button(ui, "Esquiva", 0, 0, 104, function() defend("Dodge") end)
local block = button(ui, "Bloqueo", 0, 0, 104, function() defend("Block") end)
UserInputService.InputBegan:Connect(function(input, used)
	if used or placing or player:GetAttribute("StorageOpen") == true then return end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonL1 then defend("Dodge") end
	if input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonR1 then defend("Block") end
end)
Style.button(attack, "A04337", "FFA883")
Style.button(dodge, "16404F", "68B9CA")
Style.button(block, "263D50", "92A6CF")
Style.button(toggle, "166556", "65FFBC")
Style.button(roleButton, "174B47", "86BBA7")
Style.button(skinButton, "194440", "76A993")
Style.button(petButton, "194440", "76A993")
Style.button(sprint, "146758", "4BDBAA")

local hostilityBar = Style.meter(status, "FF846A")
local feedback = require(script.Parent.Feedback)(ui, action, function(slotIndex: number)
	heldSlot = slotIndex
	action:FireServer("Hold", slotIndex)
	local item = player:GetAttribute("Slot" .. slotIndex)
	if type(item) == "string" and bagRules.food[item] then
		firstPerson.consume()
	end
end, function(step: number)
	firstPerson.hit()
	if step >= 2 then
		firstPerson.swing(step)
	end
end)
local ping = button(ui,"Señalar",0,0,104,function()
	if player:GetAttribute("StorageOpen") ~= true then
		action:FireServer("Ping")
	end
end)
Style.button(ping,"13373D","4B817D")
UserInputService.InputBegan:Connect(function(key,used)
	if not used and player:GetAttribute("StorageOpen") ~= true and (key.KeyCode==Enum.KeyCode.G or key.KeyCode==Enum.KeyCode.DPadUp) then action:FireServer("Ping") end
end)
player:GetAttributeChangedSignal("StorageOpen"):Connect(function()
	if player:GetAttribute("Playing") == true and player:GetAttribute("StorageOpen") == true then
		menu.Visible = false
		placing = false
		ghost.Parent = nil
		firstPerson.update(true, true, false)
	end
end)
local hitUntil = 0
action.OnClientEvent:Connect(function(event, name, hp, damage, step)
	if event == "Hit" then
		hitUntil = os.clock() + 0.8
		attack.Text = if hp == 0 then "¡Vencido!" else "−" .. damage .. " · " .. hp .. " PV ×" .. step
	end
end)
local profile = require(storage.Shared.Profile)
local RailLayout = require(storage.Shared.RailLayout)
local tabs = { "Daily", "Spin", "Chest", "Supply" }
local titles: { [string]: string } =
	{ Daily = "Racha", Spin = "Ruleta", Chest = "Cofre", Supply = "Tienda" }
local descriptions: { [string]: string } = {
	Daily = "Días consecutivos · 10 a 40 monedas\nEl premio aumenta durante siete días.",
	Spin = "Un giro gratis al día · seis premios con la misma probabilidad",
	Chest = "Cofre del puerto\n10 monedas y 25 XP cada día",
	Supply = "Kit de expedición\nAgua limpia y vendaje para tu próxima salida",

}
local rail = panel(ui, 8, RailLayout.top, 108, RailLayout.height(#tabs + 1))
local popup = panel(ui, 0, 0, 350, 260)
popup.AnchorPoint = Vector2.new(0.5, 0.5)
popup.Position = UDim2.fromScale(0.5, 0.5)
popup.Visible = false
Style.card(popup)
rail.BackgroundTransparency = 1
popup.Name, popup.SelectionGroup = "Journal", true
local treasure = require(script.Parent.Treasure)(popup)
local tab = "Daily"
local title = button(popup, "", 12, 10, 277, function() end)
local detail = button(popup, "", 12, 48, 326, function() end)
detail.TextWrapped = true
detail.BackgroundTransparency = 1
title.TextColor3 = Color3.fromHex("FFE493")
title.Interactable, detail.Interactable = false, false
title.Font = Enum.Font.GothamBlack
local wheel = panel(popup, 125, 94, 100, 100)
wheel.BackgroundTransparency = 1
for i, value in profile.wheel do
	local a = (i - 1) * math.pi / 3
	local token = button(wheel, tostring(value), 34 + 39 * math.sin(a), 34 - 39 * math.cos(a), 32, function() end)
	token.BackgroundColor3 = Color3.fromHex(if i % 2 == 0 then "AD6829" else "196D69")
end
local pointer = button(popup, "▲", 159, 128, 32, function() end)
pointer.BackgroundTransparency = 1
local result = button(popup, "", 12, 184, 326, function() end)
result.BackgroundTransparency = 1
local busy = false
local function close()
	popup.Visible = false
end
local closeJournal = button(popup, "×", 296, 10, 42, close)
closeJournal.TextSize = 22
popup:GetPropertyChangedSignal("Visible"):Connect(function()
	if popup.Visible then Style.focus(closeJournal) end
end)
local claim = button(popup, "", 12, 216, 326, function()
	if not busy and tab ~= "Guide" and tab ~= "Mission" and tab ~= "Settings" then
		action:FireServer(tab)
	end
end)
Style.button(claim, "61E0AB", "A8F5C7")
claim.TextColor3 = Color3.fromHex("082D2D")
result.TextColor3 = Color3.fromHex("FFDF76")
local buttons: { [string]: TextButton } = {}
local stamps: {[string]: TextLabel} = {}
for i, key in tabs do
	local b = button(rail, "", RailLayout.pad, RailLayout.pad + (i - 1) * RailLayout.step, 96, function()
		tab = key
		result.Text = ""
		popup.Visible = true
	end)
	b.Size = UDim2.fromOffset(96, RailLayout.size)
	b.TextSize = 13
	b.Name = key
	Style.button(b, "103436", "568579")
	local stamp = Style.label(b,"Stamp",({"☀","●","◆","+"})[i],18,"FFE3A0")
	stamp.Position,stamp.Size = UDim2.fromOffset(7,5),UDim2.fromOffset(28,28)
	stamp.BackgroundColor3,stamp.BackgroundTransparency = Color3.fromHex("22524E"),0
	Style.round(stamp,7)
	stamps[key] = stamp
	buttons[key] = b
end
local SocialService = game:GetService("SocialService")
local inviting = false
local inviteLabel = "Invitar"
local invite: TextButton
invite = button(rail, inviteLabel, RailLayout.pad, RailLayout.pad + #tabs * RailLayout.step, 96, function()
	if inviting then return end
	inviting = true
	task.spawn(function()
		local shown = false
		if not RunService:IsStudio() then
			local ok, allowed = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
			shown = ok and allowed and pcall(SocialService.PromptGameInvite, SocialService, player)
		end
		if not shown then
			invite.Text = "No disponible"
			task.wait(2)
		end
		invite.Text = inviteLabel
		inviting = false
	end)
end)
invite.Size = UDim2.fromOffset(96, RailLayout.size)
invite.TextSize = 13
Style.button(invite, "126855", "74DFB8")
action.OnClientEvent:Connect(function(event, key, text, index)
	if event ~= "Reward" or tab ~= key then
		return
	end
	if index > 0 and Style.reduced then
		wheel.Rotation = -60 * (index - 1)
	elseif index > 0 then
		busy = true
		wheel.Rotation = 0
		local spin = game:GetService("TweenService"):Create(
			wheel,
			TweenInfo.new(1.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Rotation = 1080 - 60 * (index - 1) }
		)
		spin:Play()
		spin.Completed:Wait()
		busy = false
	end
	if tab == key then
		if string.sub(text, 1, 1) == "+" and popup.Visible then
			if key == "Chest" then treasure(true, true, true) end
			Style.burst(result)
		end
		if not Style.reduced and key == "Chest" and string.sub(text, 1, 1) == "+" then
			result.TextTransparency = 1
			result.Rotation = -8
			game:GetService("TweenService"):Create(result, TweenInfo.new(0.5, Enum.EasingStyle.Back),
				{ TextTransparency = 0, Rotation = 0 }):Play()
		end
		result.Text = text
	end
end)
local info = button(ui, "Guía", 0, 0, 190, function()
	tab = "Guide"
	result.Text = ""
	popup.Visible = true
end)
titles.Guide = "Expedición"
Style.button(info, "173B3D", "527A6A")
titles.Mission = "Misión diaria"

local mission = button(ui, "", 0, 0, 222, function()
	tab = "Mission"
	popup.Visible = true
	result.Text = ""
end)
mission.TextWrapped = true
mission.Size = UDim2.fromOffset(222, 42)
mission.TextSize = 13
mission.TextColor3 = Color3.fromHex("FFE493")
Style.button(mission, "213D36", "CCAE71")
local presentHarbor = require(script.Parent.Harbor)(port,score,mission)
local Audio = require(script.Parent.Audio)
local settings=panel(popup,12,46,326,207)
settings.ZIndex=4
settings.Visible=false
local names={"Música","Efectos","Interfaz"}
for i,key in {"Music","Effects","Interface","Motion","Quality"} do
	local option: TextButton
	local function update(step: boolean)
		if i<=3 then
			option.Text=names[i].." · "..Audio.volume(key,step).."%"
		elseif i==4 then
			if step then Style.reduced=not Style.reduced end
			option.Text=if Style.reduced then "Movimiento reducido" else "Movimiento completo"
		else
			if step then Style.quality=Style.quality%3+1 end
			option.Text="Detalle · "..({"Bajo","Medio","Alto"})[Style.quality]
		end
	end
	option=button(settings,"",8,5+(i-1)*40,310,function() update(true) end)
	option.ZIndex=5
	Style.button(option,"1A4B49","4A8777")
	update(false)
end
titles.Settings="Ajustes"
descriptions.Settings=""
local motion=button(ui,"Ajustes",0,0,190,function()
	tab="Settings"
	result.Text=""
	popup.Visible=true
end)
local boarding = require(script.Parent.Boarding)(ui, board)
Style.button(motion,"103436","507A71")
local expanded = false
local portMenu = button(ui, "Menú", 8, 6, 112, function()
	expanded = not expanded
end)
portMenu.Visible = false
portMenu.Name = "PortMenu"
local menuLines = Instance.new("Frame", portMenu)
menuLines.BackgroundTransparency = 1
menuLines.Position,menuLines.Size = UDim2.fromOffset(15,13), UDim2.fromOffset(16,14)
for i=0,2 do
	local line = Instance.new("Frame",menuLines)
	line.Position,line.Size = UDim2.fromOffset(0,i*6), UDim2.fromOffset(16,2)
	line.BorderSizePixel,line.BackgroundColor3=0,Color3.fromHex("8AE5BF")
end
portMenu.Size = UDim2.fromOffset(112, 40)
Style.button(portMenu, "164640", "88BBA2")
UserInputService.InputBegan:Connect(function(key,used)
	if used or key.KeyCode ~= Enum.KeyCode.ButtonB or player:GetAttribute("StorageOpen") then return end
	if popup.Visible then
		close()
	elseif expanded then
		expanded = false
	elseif menu.Visible then
		menu.Visible = false
		firstPerson.update(player:GetAttribute("Playing") == true, false, false)
	end
end)
local function lobby(playing: boolean, compactRail: boolean)
	if playing or player:GetAttribute("Queued") or player:GetAttribute("Loading") or player:GetAttribute("AwaitingRescue") or player:GetAttribute("Ending") then
		close()
	end
	local open = popup.Visible
	if not compactRail or playing or open then expanded = false end
	local sheet = boarding(playing, open, compactRail, expanded)
	local reserved = workspace:GetAttribute("ReservedRound") == true
	local idle = not sheet and not playing and not open and not reserved
	local show = idle and (not compactRail or expanded)
	dim.Enabled = menu.Visible or open or (sheet and not player:GetAttribute("AwaitingRescue")) or expanded
	mission.Visible, motion.Visible, info.Visible, rail.Visible = show,show,show,show
	portMenu.Visible = idle and compactRail
	portMenu.Text = if expanded then "×   Cerrar" else "      Menú"
	menuLines.Visible = not expanded
	score.Visible = idle
	if playing then return end
	roleButton.Visible, skinButton.Visible, petButton.Visible = show,show,show
	port.Visible = false
	if sheet then expanded = false return end
	local day = math.floor(workspace:GetServerTimeNow() / 86400)
	local done = (player:GetAttribute("MissionDay") or -1) >= day
	if not open then
		presentHarbor(compactRail, expanded, done, player:GetAttribute("Result"))
		if not show then return end
		local width, height = ui.Size.X.Offset,ui.Size.Y.Offset
		local positions = portLayout(width,height,compactRail)
		local portrait = compactRail and width < 560
		local top = if portrait then 190 elseif compactRail then 48 else 12
		local x = if compactRail then positions.controls else width-222
		local step = if compactRail then 38 else 47
		local w = if compactRail then 190 else 206
		roleButton.Position,roleButton.Size = UDim2.fromOffset(x,top),UDim2.fromOffset(w,step-6)
		skinButton.Position,skinButton.Size = UDim2.fromOffset(x,top+step),UDim2.fromOffset(w-84,step-6)
		petButton.Position,petButton.Size = UDim2.fromOffset(x+w-78,top+step),UDim2.fromOffset(78,step-6)
		info.Position,info.Size = UDim2.fromOffset(x,top+step*2),UDim2.fromOffset(w,step-6)
		info.Text = if player:GetAttribute("LastNights") then "Resultados y guía" else "Cómo jugar"
		mission.Position = if compactRail then UDim2.fromOffset(positions.mission,48) else UDim2.fromOffset(x,top+step*3+12)
		mission.Size = if compactRail then UDim2.fromOffset(200,32) else UDim2.fromOffset(w,54)
		motion.Size = if compactRail then UDim2.fromOffset(102,32) else UDim2.fromOffset(w,36)
		motion.Position = if compactRail then UDim2.fromOffset(positions.motion,48) else UDim2.fromOffset(x,top+step*3+74)
		motion.Text = if compactRail then "Ajustes" else "Ajustes de juego"
		rail.Position = UDim2.fromOffset(if portrait then width/2-154 elseif compactRail then 8 else 10,84)
		local count = 0
		local function place(b: TextButton)
			count += 1
			b.Position = if compactRail then UDim2.fromOffset(RailLayout.position(count,3)) else UDim2.fromOffset(6,6+(count-1)*47)
			b.Size = UDim2.fromOffset(if compactRail then 96 else 148,38)
		end
		for _,key in tabs do
			local b = buttons[key]
			local free = key ~= "Supply" and (player:GetAttribute(key.."Day") or -1) < day
			b.Visible = key ~= "Supply" or not workspace:GetAttribute("SeparateLobby")
			if b.Visible then place(b) end
			stamps[key].Visible = not compactRail
			b.Text = (if compactRail then "" else "      ") .. titles[key] .. (if free then "  •" else "")
			b.TextColor3 = Color3.fromHex(if free then "FFDB8F" else "D7EBDB")
		end
		place(invite)
		rail.Size = if compactRail then UDim2.fromOffset(308,RailLayout.height(2)) else UDim2.fromOffset(160,count*47)
		return
	end
	local nights = player:GetAttribute("LastNights")
	port.Visible = false
	score.Visible = false
	roleButton.Visible = false
	skinButton.Visible = false
	petButton.Visible = false
	settings.Visible=tab=="Settings"
	local rolling = tab == "Spin"
	wheel.Visible = rolling
	pointer.Visible = rolling
	title.Text = titles[tab] .. "   ·   " .. (player:GetAttribute("Coins") or 0) .. " monedas"
	treasure(tab == "Chest", (player:GetAttribute("ChestDay") or -1) >= day, false)
	detail.TextSize = if tab=="Guide" then 13 else 14
	detail.Size = UDim2.fromOffset(326, if rolling or tab == "Chest" then 40 elseif tab=="Guide" then 190 else 128)
	descriptions.Guide = (if nights then string.format("%s · %d noches · %d%% de hostilidad\n",
		player:GetAttribute("Result") or "Expedición", nights, player:GetAttribute("LastAnger") or 0) else "")
		.. "1. Pulsa JUGAR para salir solo o con tu grupo.\n\n2. Recoge fruta y tócala en la barra para comer.\n\n3. Abre la mochila y construye un refugio.\n\n4. Vence al Guardián y coloca la baliza. Sobrevive hasta el quinto amanecer."
	local weekly=if player:GetAttribute("JournalWeek")==math.floor((day+3)/7) then player:GetAttribute("Weekly") or 0 else 0
	descriptions.Mission = string.format("%s · %d/8 regiones · %d rescates\n\nDiaria · 3 noches seguidas (+25 XP)\nSemanal · %d/10 noches (+60 monedas)\n\nCada zona nueva suma 10 XP. Reanimar suma 15 XP por partida.",
		player:GetAttribute("Title") or "Grumete",player:GetAttribute("Visited") or 0, player:GetAttribute("Rescues") or 0, math.min(10,weekly))
	detail.Text = descriptions[tab]
		.. (if tab == "Daily" then "\n\nRacha registrada · " .. (player:GetAttribute("Streak") or 0) else "")
	result.Position = UDim2.fromOffset(12, if rolling then 188 else 172)
	result.Size = UDim2.fromOffset(326, 26)
	if tab == "Mission" then result.Text = if (player:GetAttribute("MissionDay") or -1) >= day then "✓ Completada" else "En curso" end
	local used = (player:GetAttribute(tab .. "Day") or -1) >= day
	claim.Interactable = not busy and not used and not player:GetAttribute("Buying") and not (tab == "Supply" and player:GetAttribute("Supply") == true)
	claim.Visible = tab ~= "Guide" and tab ~= "Mission" and tab ~= "Settings"
	claim.Text = if busy or player:GetAttribute("Buying")
		then "Un momento…"
		elseif tab == "Supply" then (if player:GetAttribute("Supply")
			then "Kit listo"
			elseif (player:GetAttribute("Coins") or 0) < 20 then "Necesitas 20 monedas"
			else "Comprar · 20 monedas")
		elseif used then "Reclamado · vuelve mañana (UTC)"
		elseif rolling then "Girar gratis"
		elseif tab == "Chest" then "Abrir cofre"
		else "Reclamar"
end
startup:Destroy()
while task.wait(0.2) do
	local playing = player:GetAttribute("Playing") == true
	local storageOpen = playing and player:GetAttribute("StorageOpen") == true
	if not playing then
		menu.Visible = false
		placing = false
		heldSlot = 1
	elseif storageOpen then
		menu.Visible = false
		placing = false
		ghost.Parent = nil
	end
	local size = screen.AbsoluteSize
	local touch = UserInputService.TouchEnabled
	local compactRail = not playing and (touch or size.X < 830 or size.Y < 445)
	local factor = math.max(0.1, layout(size.X, size.Y, playing, menu.Visible, compactRail))
	scale.Scale = factor
	ui.Size = UDim2.fromOffset(size.X / factor, size.Y / factor)
	local il = if playing then islandLayout(ui.Size.X.Offset, ui.Size.Y.Offset, touch) else nil
	if il then
		applyRect(hud, il.hud)
		for i, k in barOrder do
			barFrames[k].Position = UDim2.fromOffset(8, 6 + (i - 1) * il.barStep)
			barFrames[k].Size = UDim2.fromOffset(170, il.barHeight)
		end
		sprint.Position = UDim2.fromOffset(8, il.sprintY)
		sprint.Size = UDim2.fromOffset(170, il.sprintH)
		applyRect(condition, il.condition)
		applyRect(clock, il.clock)
		applyRect(status, il.status)
		applyRect(roleButton, il.role)
		applyRect(toggle, il.toggle)
		applyRect(attack, il.attack)
		applyRect(dodge, il.dodge)
		applyRect(block, il.block)
		applyRect(ping, il.ping)
		buildBar.AnchorPoint = Vector2.zero
		applyRect(buildBar, il.buildBar)
	else
		roleButton.Size = UDim2.fromOffset(190, 32)
	end
	roleButton.Visible = not menu.Visible and not placing and not storageOpen
	updateRole(playing)
	objective.Visible = playing and not menu.Visible and not placing and not storageOpen
	objective.Text = "Vidas "
		.. (player:GetAttribute("Lives") or 0)
		.. " · "
		.. (
			if workspace:GetAttribute("Beacon")
				then "Baliza activa · espera al amanecer"
				elseif workspace:GetAttribute("Core") then "Construye la baliza desde la mochila"
				else "Vence al Guardián en la noche 5"
		)
	if il then
		guide(il.objective, il.objectiveFull, il.skip)
	else
		guide()
	end
	if storageOpen then
		objective.Visible = false
		skip.Visible = false
	end
	port.Visible = not playing
	score.Visible = not playing
	hud.Visible = playing and not menu.Visible and not storageOpen
	toggle.Visible = playing and not menu.Visible and not storageOpen
	local combatVisible = playing and not menu.Visible and not placing and not storageOpen
	attack.Visible = combatVisible
	dodge.Visible = combatVisible
	block.Visible = combatVisible
	ping.Visible = combatVisible
	local now = workspace:GetServerTimeNow()
	local cd = math.ceil((player:GetAttribute("GuardReady") or 0) - now)
	local guarding = (player:GetAttribute("GuardUntil") or 0) > now
	local kind = player:GetAttribute("GuardKind")
	dodge.Text = if guarding and kind == "Dodge" then "¡Esquiva!" elseif cd > 0 then tostring(cd) else "Esquiva · 25"
	block.Text = if guarding and kind == "Block" then "¡Bloqueo!" elseif cd > 0 then tostring(cd) else "Bloqueo · 15"
	if os.clock() > hitUntil then
		attack.Text = if os.clock() - lastPunch < 0.44 then "…" else "Puños"
	end
	clock.Visible = playing and not menu.Visible and not storageOpen
	status.Visible = playing and not menu.Visible and not storageOpen
	firstPerson.update(playing, menu.Visible or storageOpen, placing)
	buildBar.Visible = playing and placing and not menu.Visible and not storageOpen
	lobby(playing, compactRail)
	local anger = workspace:GetAttribute("Hostility") or 0
	local slim = status.Size.X.Offset < 225
	watch.Visible = not slim
	status.TextSize = if slim then 11 else 12
	status.Text = (if slim then "" else "      "..(player:GetAttribute("Biome") or "Isla").." · ") .. rules.hostility(anger) .. " " .. anger .. "%"
	status.TextColor3 = Color3.fromHex(if anger >= 80 then "FF9A75" elseif anger >= 45 then "FFDB8B" else "BAF7D6")
	clock.TextSize = if slim then 11 else 13
	ping.Text = if touch then "Señalar" elseif UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "Señalar · ↑" else "Señalar · G"
	Style.fill(hostilityBar, anger / 100)
	feedback(playing and not menu.Visible and not placing and not storageOpen, heldSlot, if il then il.belt else nil)
	local left = workspace:GetAttribute("SecondsLeft") or 0
	clock.Text = string.format(
		if slim then "%s %d   %02d:%02d%s" else "%s %d   %02d:%02d  ·  %s",
		workspace:GetAttribute("Phase") or "",
		workspace:GetAttribute("Cycle") or 1,
		math.floor(left / 60),
		left % 60, if slim then "" else workspace:GetAttribute("Weather") or ""
	)
	if not playing then
		ghost.Parent=nil
		if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=70 end
		continue
	end
	if menu.Visible then
		local count = 0
		for i, b in slots do
			local item = player:GetAttribute("Slot" .. i)
			if item then count += 1 end
			badge(b,i,item,player:GetAttribute("Count" .. i) or 1,selected==i)
		end
		capacityLabel.Text = count.." / "..(player:GetAttribute("Capacity") or 20)
	end
	local selectedItem = player:GetAttribute("Slot" .. selected)
	useBtn.Interactable = selectedItem ~= nil and (bagRules.equipment[selectedItem] ~= nil or bagRules.food[selectedItem] ~= nil)
	useBtn.BackgroundColor3 = Color3.fromHex(if useBtn.Interactable then "16735B" else "26434A")
	dropBtn.Interactable = selectedItem ~= nil
	splitBtn.Interactable = (player:GetAttribute("Count"..selected) or 0) > 1
	useBtn.Text = if selectedItem and bagRules.equipment[selectedItem] then "🛡️ Equipar"
		elseif selectedItem == "Vendaje" or selectedItem == "Bálsamo" then "🩹 Curar"
		elseif selectedItem and bagRules.food[selectedItem] then (if items[selectedItem] and items[selectedItem].category == "Bebidas" then "Beber" else "Comer")
		else "Usar"
	notice.Text = if not selectedItem then "Elige un objeto para ver sus usos" else player:GetAttribute("Aviso") or "Elige un hueco para moverlo"
	if menu.Visible then
		local gear = loadout()
		if pendingFocus then
			pendingFocus = false
			game:GetService("GuiService").SelectedObject = if slots[selected].Visible then slots[selected] else closeMenu
		end
		if not gear then workshop.update(notice) end
	end
	if menu.Visible and selectedItem and items[selectedItem] and (os.clock() < hintsUntil or not player:GetAttribute("CraftEnd")) then
		local item = items[selectedItem]
		local food = bagRules.food[selectedItem]
		local hint = if food and selectedItem ~= "Vendaje" then "+" .. food[1] .. " hambre · +" .. food[2] .. " agua" else item.hint
		notice.Text = selectedItem .. " · " .. item.tier .. "\n" .. hint
	end
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local statIcons: { [string]: string } = {
		Salud = "❤️ Salud", Hambre = "🍖 Hambre", Agua = "💧 Agua",
		Energia = "⚡ Energía", Cordura = "🧠 Cordura", Armadura = "🛡️ Armadura",
	}
	for k, bar in bars do
		local value = if k == "Salud" then (if h then h.Health else 0) else player:GetAttribute(k) or 0
		Style.fill(bar, value / 100)
		labels[k].TextColor3 = Color3.fromHex(if k ~= "Armadura" and value < 20 then "FFAB98" else "FFF4D9")
		labels[k].Text = statIcons[k]
		values[k].Text = tostring(math.ceil(value))
		values[k].TextColor3 = labels[k].TextColor3
	end
	local thirst = player:GetAttribute("Agua") or 100
	local hunger = player:GetAttribute("Hambre") or 100
	condition.Text = if thirst < 25 then "Sed · Bebe agua o come coco"
		elseif hunger < 25 then "Hambre · Come una fruta"
		else string.format("%d°C · %d%% · %s", player:GetAttribute("Temperature") or 26,
			player:GetAttribute("Moisture") or 0, player:GetAttribute("Condition") or "")
	local running = playing and player:GetAttribute("Correr")
	sprint.Text = if running then "Caminar" else "Correr"
	local camera = workspace.CurrentCamera
	if camera then
		camera.FieldOfView = if running then 76 else 70
	end
end
