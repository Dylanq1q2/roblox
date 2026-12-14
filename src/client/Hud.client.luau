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
local portLayout = require(storage.Shared.PortLayout)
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
Style.card(hud)
local condition = button(hud,"",0,188,186,function() end)
condition.Selectable = false
condition.TextSize = 11
local bars: { [string]: Frame } = {}
local labels: { [string]: TextLabel } = {}
for i, k in { "Salud", "Hambre", "Agua", "Energia", "Cordura", "Armadura" } do
	local bar = panel(hud, 8, 6 + (i - 1) * 23, 170, 20)
	local fill = panel(bar, 0, 0, 170, 20)
	fill.BackgroundColor3 = Color3.fromHex(({ "BA3846", "976A20", "147096", "287447", "81529C", "537285" })[i])
	Style.surface(fill, fill.BackgroundColor3:ToHex())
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
local menu = panel(ui, 0, 0, 368, 296)
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -8, 0, 48)
Style.card(menu)
menu.Visible = false
local toggle = button(ui, "Mochila", 0, 6, 104, function()
	menu.Visible = not menu.Visible
end)
toggle.Position = UDim2.new(1, -112, 0, 6)
local selected = 1
local items = require(storage.Shared.ItemDisplay)
local bagRules = require(storage.Shared.Bag)
local hintsUntil = 0
local badge = require(script.Parent.Badge)
local slots: { TextButton } = {}
for i = 1, 25 do
	local b = button(menu, "", 8 + ((i - 1) % 5) * 71, 8 + math.floor((i - 1) / 5) * 43, 68, function()
		if player:GetAttribute("Slot" .. i) then
			hintsUntil = os.clock() + 4
			selected = i
		else
			action:FireServer("Slot", selected, i)
			selected = i
		end
	end)
	b.TextWrapped = true
	b.TextSize = 12
	b.Size = UDim2.fromOffset(68, 40)
	Style.edge(b, "47809A", 1)
	slots[i] = b
end
local loadout = require(script.Parent.Loadout)(menu,slots,action,button,function() return selected end,function(i: number) selected=i end)
button(menu, "Usar", 8, 184, 54, function()
	action:FireServer("Slot", selected)
end)
button(menu, "Soltar 1", 66, 184, 68, function()
	action:FireServer("Slot", selected, "Soltar")
end)
local notice = button(menu, "", 8, 248, 352, function() end)
notice.TextSize = 12
notice.TextWrapped = true
notice.Selectable = false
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
local plan, rotation, quantity = 1, 0, 1
local workshop = require(script.Parent.Workshop)(menu,button,function(i: number)
	hintsUntil = 0
	plan,quantity=i,1
end)
local ghost = Instance.new("Part")
ghost.Anchored = true
ghost.CanCollide = false
ghost.CanQuery = false
ghost.Transparency = 0.5
ghost.Color = Color3.fromHex("53E4CA")
local function change(step: number)
	hintsUntil = 0
	quantity=1
	plan = (plan - 1 + step) % #plans.names + 1
end
button(menu, "‹", 8, 216, 36, function()
	change(-1)
end)
button(menu, "›", 316, 216, 44, function()
	change(1)
end)
button(menu, "Dividir", 138, 184, 64, function()
	action:FireServer("Slot", selected, "Split")
end)
button(menu, "Ordenar", 206, 184, 78, function()
	action:FireServer("Slot", selected, "Sort")
end)
local amount = button(menu, "Girar", 288, 184, 72, function()
	if plans.build(plan) then rotation = (rotation + 1) % 4 else quantity=quantity%5+1 end
end)
local recipe = button(menu, "", 46, 216, 268, function()
	if plans.build(plan) and not ghost.Parent then return end
	action:FireServer("Plan", plan, ghost.Position, rotation,quantity)
end)
recipe.TextSize = 11
recipe.TextWrapped = true
local surface = RaycastParams.new()
surface.FilterType = Enum.RaycastFilterType.Include
local function preview()
	if menu.Visible then
		local equipped = loadout()
		if workshop(notice) or equipped then ghost.Parent=nil return end
	end
	if not menu.Visible or not plans.build(plan) then
		ghost.Parent = nil
	end
	if not menu.Visible then
		return
	end
	local cost = {}
	local enough = true
	for k, n in plans.cost[plan] do
		local have = 0
		n *= quantity
		for i = 1, 25 do
			if player:GetAttribute("Slot" .. i) == k then have += player:GetAttribute("Count" .. i) or 1 end
		end
		if plan == 17 and workspace:GetAttribute("Core") then have = 1 end
		if have < n then enough = false end
		table.insert(cost, k .. " " .. have .. "/" .. n)
	end
	amount.Text = if plans.build(plan) then "Girar" else "×"..quantity
	local item = items[plans.names[plan]]
	local label = if item then item.name else "⌂ "..plans.names[plan]
	local station = plans.station[plan] or "A mano"
	recipe.Text = label.." · "..station.." · "..string.format("%.1f s",plans.duration(plan)*quantity).."\n"..table.concat(cost," + ")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if plans.build(plan) and root and root:IsA("BasePart") then
		local pos = root.Position + root.CFrame.LookVector * 11
		local d = plans.shape[plan - 7]
		ghost.Size = Vector3.new(d[1], d[2], d[3])
		ghost.CFrame = CFrame.new(plans.snap(pos.X), d[4], plans.snap(pos.Z))
			* CFrame.Angles(0, rotation * math.pi / 2, 0)
			* CFrame.Angles(if plan == 12 then math.rad(26) else 0, 0, 0)
		local island = workspace:FindFirstChild("Isla")
		if not island then
			ghost.Parent = nil
			return
		end
		local x,z = ghost.Position.X,ghost.Position.Z
		surface.FilterDescendantsInstances = { island, workspace.Terrain }
		local center = workspace:Raycast(Vector3.new(x,root.Position.Y+12,z),-Vector3.yAxis*32,surface)
		local height: number? = nil
		if center and center.Instance:GetAttribute("Structure") then
			height = plans.stack(plan,center.Instance.Name,center.Position.Y)
		elseif plan~=13 then
			height = plans.support(x,z,function(px,pz)
			local hit = workspace:Raycast(Vector3.new(px,root.Position.Y+12,pz),-Vector3.yAxis*32,surface)
			if not hit or hit.Instance ~= workspace.Terrain or hit.Material == Enum.Material.Water then return nil end
			return hit.Position.Y
			end)
		end
		local at = Vector3.new(x,height or root.Position.Y-3,z)
		ghost.CFrame += Vector3.yAxis * (at.Y-(if plan==13 then d[4]-d[2]/2 else 0))
		local ground = height ~= nil and x*x+z*z>=144
		local free = plan ~= 17 or not workspace:GetAttribute("Beacon")
		local allowed = enough and plans.canPlace(at.Magnitude, (at - root.Position).Magnitude, ground, free)
		ghost.Color = Color3.fromHex(if allowed then "53E4CA" else "F45757")
		notice.Text = if allowed then "Listo para construir" elseif not enough then "Faltan materiales" else "Busca suelo libre"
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
port.Font = Enum.Font.GothamBlack
port.TextColor3 = Color3.fromHex("62F8CD")
Style.card(port)
local objective = button(ui, "", 0, 0, 352, function() end)
objective.Position = UDim2.new(0.5, -176, 1, -42)
local score = button(ui, "", 0, 42, 360, function() end)
score.TextSize = 12
score.Position = UDim2.new(0.5, -180, 0, 42)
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
local function defend(kind: string)
	if player:GetAttribute("Playing") and not menu.Visible then action:FireServer(kind) end
end
local dodge = button(ui, "Esquiva", 0, 0, 104, function() defend("Dodge") end)
local block = button(ui, "Bloqueo", 0, 0, 104, function() defend("Block") end)
game:GetService("UserInputService").InputBegan:Connect(function(input, used)
	if used then return end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonL1 then defend("Dodge") end
	if input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonR1 then defend("Block") end
end)
Style.button(attack, "B43E41", "FF9275")
Style.button(dodge, "21699E", "68DAFF")
Style.button(block, "5C4E99", "C7A1FF")
Style.button(toggle, "166556", "65FFBC")
Style.button(roleButton, "175178", "72D8FF")
Style.button(petButton, "584799", "CCAEFF")
Style.button(sprint, "146758", "4BDBAA")
Style.button(recipe, "16735B", "55E5BD")
local xpBar = Style.meter(score, "F8DA65")
local hostilityBar = Style.meter(status, "FF846A")
local feedback = require(script.Parent.Feedback)(ui, action)
local ping = button(ui,"Señalar · G",0,0,104,function() action:FireServer("Ping") end)
game:GetService("UserInputService").InputBegan:Connect(function(key,used)
	if not used and (key.KeyCode==Enum.KeyCode.G or key.KeyCode==Enum.KeyCode.DPadUp) then action:FireServer("Ping") end
end)
local hitUntil = 0
action.OnClientEvent:Connect(function(event, name, hp, damage, step)
	if event == "Hit" then
		hitUntil = os.clock() + 0.8
		attack.Text = if hp == 0 then "¡Vencido!" else "−" .. damage .. " · " .. hp .. " PV ×" .. step
	end
end)
local profile = require(storage.Shared.Profile)
local tabs = { "Daily", "Spin", "Chest", "Supply", "Premium" }
local titles: { [string]: string } =
	{ Daily = "Racha", Spin = "Ruleta", Chest = "Cofre", Supply = "Tienda", Premium = "Robux" }
local descriptions: { [string]: string } = {
	Daily = "Días consecutivos · 10 a 40 monedas\nEl premio aumenta durante siete días.",
	Spin = "Un giro gratis al día · seis premios con la misma probabilidad",
	Chest = "Cofre del puerto\n10 monedas y 25 XP cada día",
	Supply = "Kit de expedición\nAgua limpia y vendaje para tu próxima salida",
	Premium = "Vista previa · Compras desactivadas\n\nMochila extra   79 R$\nMaratón   99 R$\nVIP   399 R$",
}
local rail = panel(ui, 8, 84, 108, 226)
local popup = panel(ui, 0, 0, 350, 260)
popup.AnchorPoint = Vector2.new(0.5, 0.5)
popup.Position = UDim2.fromScale(0.5, 0.5)
popup.Visible = false
Style.card(popup)
Style.card(rail)
local treasure = require(script.Parent.Treasure)(popup)
local tab = "Daily"
local title = button(popup, "", 12, 10, 277, function() end)
local detail = button(popup, "", 12, 48, 326, function() end)
detail.TextWrapped = true
detail.BackgroundTransparency = 1
title.TextColor3 = Color3.fromHex("FFE493")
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
button(popup, "×", 296, 10, 42, close)
local claim = button(popup, "", 12, 216, 326, function()
	if not busy and tab ~= "Premium" and tab ~= "Guide" and tab ~= "Mission" and tab ~= "Settings" then
		action:FireServer(tab)
	end
end)
Style.button(claim, "16755D", "75FFD3")
result.TextColor3 = Color3.fromHex("FFDF76")
local icons: { [string]: string } = { Daily = "🔥", Spin = "🎯", Chest = "🎁", Supply = "🛒", Premium = "◆" }
local buttons: { [string]: TextButton } = {}
for i, key in tabs do
	local b = button(rail, "", 6, 6 + (i - 1) * 44, 96, function()
		tab = key
		result.Text = ""
		popup.Visible = true
	end)
	b.Size = UDim2.fromOffset(96, 38)
	b.TextSize = 13
	Style.button(b, ({ "A74426", "7645B4", "A36714", "1765A1", "255E53" })[i],
			({ "FF9873", "D99AFF", "FFDF76", "73DCFF", "80DCC7" })[i])
	buttons[key] = b
end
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
Style.button(info, "19425B", "5596A2")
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
Style.button(mission, "493B2D", "FFC34C")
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
local function lobby(playing: boolean)
	local waiting = player:GetAttribute("Queued")
	if playing or waiting or player:GetAttribute("Loading") then
		close()
	end
	local open = popup.Visible
	mission.Visible = false
	motion.Visible = false
	if boarding(playing, open) or (not playing and workspace:GetAttribute("ReservedRound")) then
		port.Visible = workspace:GetAttribute("ReservedRound") == true and not player:GetAttribute("Loading")
		score.Visible = false
		roleButton.Visible = false
		petButton.Visible = false
		rail.Visible = false
		info.Visible = false
		return
	end
	info.Visible = not playing and not waiting and not open
	local positions = portLayout(ui.Size.X.Offset, ui.Size.Y.Offset)
	info.Position = UDim2.fromOffset(positions.controls, 156)
	if not playing then
		roleButton.Position = UDim2.fromOffset(positions.controls, 80)
		petButton.Position = UDim2.fromOffset(positions.controls, 118)
	end
	mission.Visible, motion.Visible = info.Visible, info.Visible
	mission.Position = UDim2.fromOffset(positions.mission, positions.missionY)
	motion.Position = UDim2.fromOffset(positions.controls, positions.motionY)
	motion.Text = "Ajustes · sonido y detalle"
	local nights = player:GetAttribute("LastNights")
	info.Text = if nights then "Resultados y guía" else "Cómo jugar"
	rail.Visible = not playing and not waiting and not open
	if playing then
		return
	end
	local day = math.floor(workspace:GetServerTimeNow() / 86400)
	mission.Text = if (player:GetAttribute("MissionDay") or -1) >= day then "✓  MISIÓN COMPLETADA\n+25 XP obtenidos"
		else "MISIÓN DIARIA   ·   +25 XP\nSobrevive 3 noches seguidas"
	for key, b in buttons do
		local free = key ~= "Premium" and key ~= "Supply" and (player:GetAttribute(key .. "Day") or -1) < day
		b.Visible = key ~= "Supply" or not workspace:GetAttribute("SeparateLobby")
		b.Text = icons[key] .. " " .. titles[key] .. (if free then "  ●" else "")
	end
	if not open then
		return
	end
	port.Visible = false
	score.Visible = false
	roleButton.Visible = false
	petButton.Visible = false
	settings.Visible=tab=="Settings"
	local rolling = tab == "Spin"
	wheel.Visible = rolling
	pointer.Visible = rolling
	title.Text = titles[tab] .. "   ·   " .. (player:GetAttribute("Coins") or 0) .. " monedas"
	treasure(tab == "Chest", (player:GetAttribute("ChestDay") or -1) >= day, false)
	detail.Size = UDim2.fromOffset(326, if rolling or tab == "Chest" then 40 else 128)
	descriptions.Guide = (if nights then string.format("%s · %d noches · %d%% de hostilidad\n",
		player:GetAttribute("Result") or "Expedición", nights, player:GetAttribute("LastAnger") or 0) else "")
		.. "Elige clase y embarca en el mostrador verde.\nRecoge cocos y mangos. Abre la mochila para comer o fabricar.\nVence al Guardián y construye la baliza para escapar al amanecer de la quinta noche."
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
	claim.Visible = tab ~= "Premium" and tab ~= "Guide" and tab ~= "Mission" and tab ~= "Settings"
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
	port.Visible = not playing
	score.Visible = not playing
	score.Text = string.format(
		"Nv. %d · %d monedas · %d XP · %d victorias · récord %d",
		profile.level(player:GetAttribute("XP") or 0),
		player:GetAttribute("Coins") or 0,
		player:GetAttribute("XP") or 0,
		player:GetAttribute("Wins") or 0,
		player:GetAttribute("Best") or 0
	)
	hud.Visible = playing and not menu.Visible
	toggle.Visible = playing
	attack.Visible = playing and not menu.Visible
	attack.Position = if narrow then UDim2.new(1, -112, 0, 156) else UDim2.new(1, -112, 0, 46)
	dodge.Visible, block.Visible = attack.Visible, attack.Visible
	ping.Visible = attack.Visible
	ping.Position = if narrow then UDim2.fromOffset(196,156) else UDim2.new(1,-112,0,160)
	dodge.Position = UDim2.new(1, -112, 0, if narrow then 194 else 84)
	block.Position = UDim2.new(1, -112, 0, if narrow then 232 else 122)
	local now = workspace:GetServerTimeNow()
	local cd = math.ceil((player:GetAttribute("GuardReady") or 0) - now)
	local guarding = (player:GetAttribute("GuardUntil") or 0) > now
	local kind = player:GetAttribute("GuardKind")
	dodge.Text = if guarding and kind == "Dodge" then "¡Esquiva!" elseif cd > 0 then tostring(cd) else "Esquiva · 25"
	block.Text = if guarding and kind == "Block" then "¡Bloqueo!" elseif cd > 0 then tostring(cd) else "Bloqueo · 15"
	if os.clock() > hitUntil then
		attack.Text = if os.clock() - lastPunch < 0.44 then "…" else "Puños"
	end
	clock.Visible = playing and not menu.Visible
	status.Visible = playing and not menu.Visible
	if not playing then
		menu.Visible = false
	end
	port.Text = (player:GetAttribute("Result") or "THE WILDLANDS")
		.. " · "
		.. (
			if player:GetAttribute("Queued")
				then "Reuniendo grupo"
				elseif workspace:GetAttribute("Phase") == "Puerto" then "Puerto tropical"
				else "Partida en curso"
		)
	lobby(playing)
	local anger = workspace:GetAttribute("Hostility") or 0
	status.TextSize = 12
	status.Text = (player:GetAttribute("Biome") or "") .. " · " .. rules.hostility(anger) .. " " .. anger .. "%"
	clock.TextSize = 12
	Style.fill(xpBar, profile.progress(player:GetAttribute("XP") or 0))
	Style.fill(hostilityBar, anger / 100)
	feedback(playing and not menu.Visible)
	local left = workspace:GetAttribute("SecondsLeft") or 0
	clock.Text = string.format(
		"%s %d   %02d:%02d  ·  %s",
		workspace:GetAttribute("Phase") or "",
		workspace:GetAttribute("Cycle") or 1,
		math.floor(left / 60),
		left % 60, workspace:GetAttribute("Weather") or ""
	)
	if not playing then
		ghost.Parent=nil
		if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=70 end
		continue
	end
	for i, b in slots do
		local item = player:GetAttribute("Slot" .. i)
		local count = player:GetAttribute("Count" .. i) or 1
		local entry = item and items[item]
		if b:GetAttribute("ShownItem")~=item then
			local old=b:FindFirstChild("Badge")
			if old then old:Destroy() end
			if entry then badge(b,entry.category,entry.id) end
			b:SetAttribute("ShownItem",item)
		end
		b.Text = if entry then "  ×" .. count .. "\n" .. item else item or tostring(i)
		b.TextColor3 = Color3.fromHex(if entry and entry.tier == "Raro" then "8DDCFF"
			elseif entry and entry.tier == "Poco común" then "A6FFBC" else "FFF4D9")
		b.BackgroundColor3 = Color3.fromHex(if selected == i then "287D74" else "17414A")
	end
	notice.Text = player:GetAttribute("Aviso") or "Elige un objeto y un espacio libre para moverlo"
	preview()
	local selectedItem = player:GetAttribute("Slot" .. selected)
	if menu.Visible and selectedItem and items[selectedItem] and os.clock() < hintsUntil then
		local item = items[selectedItem]
		local food = bagRules.food[selectedItem]
		local hint = if food and selectedItem ~= "Vendaje" then "+" .. food[1] .. " hambre · +" .. food[2] .. " agua" else item.hint
		notice.Text = selectedItem .. " · " .. item.tier .. "\n" .. hint
	end
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	for k, bar in bars do
		local value = if k == "Salud" then (if h then h.Health else 0) else player:GetAttribute(k) or 0
		Style.fill(bar, value / 100)
		labels[k].TextColor3 = Color3.fromHex(if k ~= "Armadura" and value < 20 then "FFAB98" else "FFF4D9")
		labels[k].Text = (if k == "Energia" then "Energía" else k) .. "  " .. math.ceil(value)
	end
	condition.Text = string.format("%d°C · %d%% · %s",player:GetAttribute("Temperature") or 26,
		player:GetAttribute("Moisture") or 0, player:GetAttribute("Condition") or "")
	local running = playing and player:GetAttribute("Correr")
	sprint.Text = if running then "Caminar" else "Correr"
	local camera = workspace.CurrentCamera
	if camera then
		camera.FieldOfView = if running then 76 else 70
	end
end
