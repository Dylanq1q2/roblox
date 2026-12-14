--!strict
local player = game:GetService("Players").LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local action = storage:WaitForChild("Action") :: RemoteEvent
local screen = Instance.new("ScreenGui")
screen.Name = "Wildlands"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")
local ui = Instance.new("Frame", screen)
ui.BackgroundTransparency = 1
local scale = Instance.new("UIScale", ui)
local layout = require(storage.Shared.Layout)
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
local bars: { [string]: Frame } = {}
local labels: { [string]: TextLabel } = {}
for i, k in { "Salud", "Hambre", "Agua", "Energia", "Cordura", "Armadura" } do
	local bar = panel(hud, 8, 6 + (i - 1) * 23, 170, 20)
	local fill = panel(bar, 0, 0, 170, 20)
	fill.BackgroundColor3 = Color3.fromHex(({ "BA3846", "976A20", "147096", "287447", "81529C", "537285" })[i])
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 13
	l.Parent = bar
	bars[k], labels[k] = fill, l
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
local menu = panel(ui, 0, 0, 368, 288)
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -8, 0, 48)
menu.Visible = false
local toggle = button(ui, "Mochila", 0, 6, 104, function()
	menu.Visible = not menu.Visible
end)
toggle.Position = UDim2.new(1, -112, 0, 6)
local selected = 1
local slots: { TextButton } = {}
for i = 1, 20 do
	local b = button(menu, "", 8 + ((i - 1) % 5) * 71, 8 + math.floor((i - 1) / 5) * 43, 68, function()
		if player:GetAttribute("Slot" .. i) then
			selected = i
		else
			action:FireServer("Slot", selected, i)
			selected = i
		end
	end)
	b.TextWrapped = true
	b.TextSize = 12
	b.Size = UDim2.fromOffset(68, 40)
	slots[i] = b
end
button(menu, "Usar", 8, 184, 100, function()
	action:FireServer("Slot", selected)
end)
button(menu, "Descartar", 114, 184, 106, function()
	action:FireServer("Slot", selected, "Soltar")
end)
local notice = button(menu, "", 8, 248, 352, function() end)
game:GetService("UserInputService").InputBegan:Connect(function(input, used)
	if used then
		return
	end
	local n = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
	if n >= 1 and n <= 5 then
		action:FireServer("Slot", n)
	end
	if input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.ButtonY then
		menu.Visible = not menu.Visible
	end
end)
local plans = require(storage.Shared.Plans)
local plan, rotation = 1, 0
local ghost = Instance.new("Part")
ghost.Anchored = true
ghost.CanCollide = false
ghost.CanQuery = false
ghost.Transparency = 0.5
ghost.Color = Color3.fromHex("53E4CA")
local function change(step: number)
	plan = (plan - 1 + step) % #plans.names + 1
end
button(menu, "‹", 8, 216, 36, function()
	change(-1)
end)
button(menu, "›", 316, 216, 44, function()
	change(1)
end)
button(menu, "Girar", 228, 184, 132, function()
	rotation = (rotation + 1) % 4
end)
local recipe = button(menu, "", 46, 216, 268, function()
	action:FireServer("Plan", plan, ghost.Position, rotation)
end)
recipe.TextSize = 12
local function preview()
	if not menu.Visible or plan <= 7 then
		ghost.Parent = nil
	end
	if not menu.Visible then
		return
	end
	local cost = {}
	for k, n in plans.cost[plan] do
		table.insert(cost, n .. " " .. k)
	end
	recipe.Text = plans.names[plan] .. " · " .. table.concat(cost, " + ")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if plan > 7 and root and root:IsA("BasePart") then
		local pos = root.Position + root.CFrame.LookVector * 11
		local d = plans.shape[plan - 7]
		ghost.Size = Vector3.new(d[1], d[2], d[3])
		ghost.CFrame = CFrame.new(plans.snap(pos.X), d[4], plans.snap(pos.Z))
			* CFrame.Angles(0, rotation * math.pi / 2, 0)
			* CFrame.Angles(if plan == 12 then math.rad(26) else 0, 0, 0)
		ghost.Parent = workspace
	end
end
local clock = button(ui, "", 0, 6, 202, function() end)
clock.Position = UDim2.new(0.5, -101, 0, 6)
local status = button(ui, "", 0, 42, 240, function() end)
status.Position = UDim2.new(0.5, -120, 0, 42)
local rules = require(storage.Shared.Rules)
local port = button(ui, "", 0, 6, 364, function() end)
port.Position = UDim2.new(0.5, -182, 0, 6)
local objective = button(ui, "", 0, 0, 352, function() end)
objective.Position = UDim2.new(0.5, -176, 1, -42)
local score = button(ui, "", 0, 42, 320, function() end)
score.Position = UDim2.new(0.5, -160, 0, 42)
local roleButton = button(ui, "", 0, 80, 190, function()
	action:FireServer(if player:GetAttribute("Playing") then "Skill" else "Role")
end)
roleButton.Position = UDim2.new(0.5, -95, 0, 80)
local petButton = button(ui, "", 0, 118, 190, function()
	action:FireServer("Pet")
end)
petButton.Position = UDim2.new(0.5, -95, 0, 118)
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
	petButton.Text = if player:GetAttribute("Pet") then "Luciérnaga · Sí" else "Luciérnaga · No"
	local char = player.Character
	if playing and char and player:GetAttribute("Pet") then
		pet.Position = char:GetPivot().Position + Vector3.new(2, 2 + math.sin(now * 3), 1)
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
	if menu.Visible or not player:GetAttribute("Playing") or os.clock() - lastPunch < 0.44 then
		return
	end
	lastPunch = os.clock()
	action:FireServer("Punch")
	local char = player.Character
	local arm = char and (char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm"))
	local torso = char and char:FindFirstChild("Torso")
	local joint = (arm and arm:FindFirstChild("RightShoulder")) or (torso and torso:FindFirstChild("Right Shoulder"))
	if joint and joint:IsA("Motor6D") then
		local rest = joint.C0
		local tween = game:GetService("TweenService")
		local pose = rest * CFrame.Angles(if torso then 0 else math.rad(90), 0, if torso then math.rad(90) else 0)
		tween
			:Create(joint, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { C0 = pose })
			:Play()
	end
end
local attack = button(ui, "Puños", 0, 46, 104, punch)
attack.Position = UDim2.new(1, -112, 0, 46)
game:GetService("UserInputService").InputBegan:Connect(function(input, used)
	if
		not used
		and (
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.F
			or input.KeyCode == Enum.KeyCode.ButtonR2
		)
	then
		punch()
	end
end)
local hitUntil = 0
action.OnClientEvent:Connect(function(event, name, hp)
	if event == "Hit" then
		hitUntil = os.clock() + 0.8
		attack.Text = if hp == 0 then "¡Vencido!" else "−1 · " .. hp .. " HP"
	end
end)
local supply = button(ui, "", 0, 156, 244, function()
	action:FireServer("Supply")
end)
supply.Position = UDim2.new(0.5, -122, 0, 156)
while task.wait(0.2) do
	local playing = player:GetAttribute("Playing") == true
	local size = screen.AbsoluteSize
	local factor = math.max(0.1, layout(size.X, size.Y, playing, menu.Visible))
	scale.Scale = factor
	ui.Size = UDim2.fromOffset(size.X / factor, size.Y / factor)
	local narrow = playing and size.X < 600
	clock.Position = if narrow then UDim2.fromOffset(196, 42) else UDim2.new(0.5, -101, 0, 6)
	status.Position = if narrow then UDim2.fromOffset(196, 78) else UDim2.new(0.5, -120, 0, 42)
	roleButton.Position = if narrow then UDim2.fromOffset(196, 114) else UDim2.new(0.5, -95, 0, 80)
	roleButton.Visible = not menu.Visible
	updateRole(playing)
	objective.Visible = playing and not menu.Visible
	objective.Text = "Vidas "
		.. (player:GetAttribute("Lives") or 0)
		.. " · "
		.. (
			if workspace:GetAttribute("Beacon")
				then "Baliza activa · espera al amanecer"
				elseif workspace:GetAttribute("Core") then "Construye la baliza desde la mochila"
				else "Vence al Guardián en la noche 5"
		)
	supply.Visible = not playing
	supply.Text = if player:GetAttribute("Supply") then "Kit listo" else "Agua y vendaje · 20 monedas"
	port.Visible = not playing
	score.Visible = not playing
	score.Text = string.format(
		"%d monedas · %d XP · %d victorias · récord %d",
		player:GetAttribute("Coins") or 0,
		player:GetAttribute("XP") or 0,
		player:GetAttribute("Wins") or 0,
		player:GetAttribute("Best") or 0
	)
	hud.Visible = playing and not menu.Visible
	toggle.Visible = playing
	attack.Visible = playing and not menu.Visible
	attack.Position = if narrow then UDim2.new(1, -112, 0, 156) else UDim2.new(1, -112, 0, 46)
	if os.clock() > hitUntil then
		attack.Text = if os.clock() - lastPunch < 0.44 then "…" else "Puños"
	end
	clock.Visible = playing and not menu.Visible
	status.Visible = playing and not menu.Visible
	if not playing then
		menu.Visible = false
	end
	port.Text = (player:GetAttribute("Result") or "Puerto")
		.. " · "
		.. (
			if player:GetAttribute("Queued")
				then "Salida en " .. (workspace:GetAttribute("Boarding") or 10)
				elseif workspace:GetAttribute("Phase") == "Puerto" then "Embarca en el mostrador verde"
				else "Partida en curso"
		)
	local anger = workspace:GetAttribute("Hostility") or 0
	status.Text = (workspace:GetAttribute("Weather") or "") .. " · " .. rules.hostility(anger) .. " " .. anger .. "%"
	local left = workspace:GetAttribute("SecondsLeft") or 0
	clock.Text = string.format(
		"%s %d   %02d:%02d",
		workspace:GetAttribute("Phase") or "",
		workspace:GetAttribute("Cycle") or 1,
		math.floor(left / 60),
		left % 60
	)
	preview()
	for i, b in slots do
		b.Text = player:GetAttribute("Slot" .. i) or tostring(i)
		b.BackgroundColor3 = Color3.fromHex(if selected == i then "287D74" else "17414A")
	end
	notice.Text = player:GetAttribute("Aviso") or "Elige un objeto y un espacio libre para moverlo"
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	for k, bar in bars do
		local value = if k == "Salud" then (if h then h.Health else 0) else player:GetAttribute(k) or 0
		bar.Size = UDim2.fromScale(math.clamp(value / 100, 0, 1), 1)
		labels[k].Text = (if k == "Energia" then "Energía" else k) .. "  " .. math.ceil(value)
	end
	local running = playing and player:GetAttribute("Correr")
	sprint.Text = if running then "Caminar" else "Correr"
	local camera = workspace.CurrentCamera
	if camera then
		camera.FieldOfView = if running then 76 else 70
	end
end
