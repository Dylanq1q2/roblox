--!strict
local E = require(game:GetService("ReplicatedStorage").Shared.Encounter)
local Landscape = require(script.Parent.Landscape)
local S = require(script.Parent.Session)
local players = game:GetService("Players")
local Combat = require(game:GetService("ReplicatedStorage").Shared.Combat)
local Inventory = require(script.Parent.Inventory)
local guards: { [Player]: Combat.Guard } = {}
local combos: { [Player]: { mob: Part, time: number, step: number } } = {}
local C = {}
local active: { [Part]: number } = {}
local cooldown: { [Player]: number } = {}
players.PlayerRemoving:Connect(function(p)
	cooldown[p] = nil
	guards[p] = nil
	combos[p] = nil
end)
local summoned = false
local wave = 0
local function spawnMob(name: string, pos: Vector3, color: Color3, boss: boolean)
	local mob = Instance.new("Part")
	mob.Name = name
	mob.Size = if boss then Vector3.new(8, 10, 6) else Vector3.new(4, 4, 3)
	mob.Anchored = true
	mob.CanCollide = false
	mob.Color = color
	mob.Position = pos + Vector3.yAxis * (mob.Size.Y / 2)
	mob.Parent = workspace
	for _, side in { -1, 1 } do
		local eye = Instance.new("Part")
		eye.Size = Vector3.new(0.7, 0.4, 0.4)
		eye.Material = Enum.Material.Neon
		eye.Color = Color3.fromRGB(90, 255, 214)
		eye.Anchored = false
		eye.CanCollide = false
		eye.CFrame = mob.CFrame * CFrame.new(side, 0.6, -mob.Size.Z / 2)
		eye.Parent = mob
		local joint = Instance.new("WeldConstraint", eye)
		joint.Part0 = mob
		joint.Part1 = eye
	end
	local count = 0
	for _, player in players:GetPlayers() do
		if player:GetAttribute("Playing") then count += 1 end
	end
	active[mob] = E.hp(boss, count)
	local tag = Instance.new("BillboardGui", mob)
	tag.Size = UDim2.fromOffset(160, 28)
	tag.StudsOffset = Vector3.new(0, mob.Size.Y / 2 + 1, 0)
	tag.MaxDistance = 45
	local label = Instance.new("TextLabel", tag)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.25
	label.BackgroundColor3 = Color3.fromRGB(28, 19, 32)
	label.TextColor3 = Color3.fromRGB(255, 215, 179)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	local maximum = active[mob]
	local bar = Instance.new("Frame", tag)
	bar.BorderSizePixel = 0
	bar.Position = UDim2.fromScale(0, 0.88)
	bar.BackgroundColor3 = Color3.fromHex("53E4CA")
	local function refresh()
		bar.Size = UDim2.fromScale(active[mob] / maximum, 0.12)
		label.Text = name .. "  •  " .. active[mob] .. " PV"
	end
	mob:GetAttributeChangedSignal("HP"):Connect(refresh)
	refresh()
end

local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
remote.OnServerEvent:Connect(function(p, action)
	if action ~= "Punch" and action ~= "Block" and action ~= "Dodge" then return end
	local now = workspace:GetServerTimeNow()
	if now < (cooldown[p] or 0) then
		return
	end
	local h = S.body(p)
	if not h or not h.RootPart then
		return
	end
	local root = h.RootPart
	if action ~= "Punch" then
		cooldown[p] = now + 0.12
		local guard, energy = Combat.defend(action, now, p:GetAttribute("Energia"), guards[p])
		if guard then
			guards[p] = guard
			p:SetAttribute("Energia", energy)
			p:SetAttribute("GuardUntil", guard.expires)
			p:SetAttribute("GuardReady", guard.ready)
			p:SetAttribute("GuardKind", action)
			if action == "Dodge" then
				local direction = if h.MoveDirection.Magnitude > 0 then h.MoveDirection else -root.CFrame.LookVector
				root:ApplyImpulse(direction * root.AssemblyMass * 32)
			end
		end
		return
	end
	cooldown[p] = now + 0.42
	local closest = math.huge
	local target: Part? = nil
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { h.Parent :: Instance }
	params.RespectCanCollide = true
	for mob in active do
		local delta = mob.Position - root.Position
		local distance = delta.Magnitude
		if
			distance < closest
			and E.inReach(distance, root.CFrame.LookVector:Dot(delta.Unit), mob.Name == "Guardián")
			and not workspace:Raycast(root.Position, delta, params)
		then
			target = mob
			closest = distance
		end
	end
	if not target then
		return
	end
	local last = combos[p]
	local step, power = Combat.combo(if last and last.mob == target then last.step else 0,
		if last then now - last.time else math.huge)
	combos[p] = { mob = target, time = now, step = step }
	local damage = math.min(power, active[target])
	active[target] -= damage
	remote:FireClient(p, "Hit", target.Name, active[target], damage, step)
	if active[target] <= 0 then
		if target.Name == "Guardián" then
			workspace:SetAttribute("Core", true)
		elseif Inventory.trade(p, {}, "Baya") then
			p:SetAttribute("Aviso", "+ Baya")
		end
		active[target] = nil
		target:Destroy()
	else
		target:SetAttribute("HP", active[target])
	end
end)
function C.clear()
	for mob in active do
		mob:Destroy()
	end
	table.clear(active)
	table.clear(cooldown)
	table.clear(guards)
	table.clear(combos)
	summoned = false
	wave = 0
end
local sight = RaycastParams.new()
sight.RespectCanCollide = true
sight.FilterType = Enum.RaycastFilterType.Include
function C.tick(n: number, dark: boolean, second: number)
	sight.FilterDescendantsInstances = { workspace.Isla, workspace.Terrain }
	if not summoned and E.awake(n, dark, workspace:GetAttribute("Hostility") or 0) then
		summoned = true
		spawnMob("Guardián", Landscape.floor(24,0) or Vector3.new(24,12,0), Color3.fromRGB(63, 36, 95), true)
	end
	if dark and wave ~= n then
		wave = n
		local seen: { [string]: boolean } = {}
		for _, tile in workspace.Isla:GetChildren() do
			if
				not table.find({ "Playa", "Bosque tropical", "Pantano" }, tile.Name)
				or not tile:IsA("BasePart")
				or seen[tile.Name]
			then
				continue
			end
			seen[tile.Name] = true
			local kind = if tile.Name == "Pantano"
				then "Sombra"
				elseif tile.Name == "Playa" then "Cangrejo"
				else "Acechador"
			spawnMob(kind, tile.Position, tile.Color:Lerp(Color3.new(), 0.55), false)
		end
	end
	for mob in active do
		if not dark and mob.Name ~= "Guardián" then
			active[mob] = nil
			mob:Destroy()
			continue
		end
		local distance = math.huge
		local target: Player? = nil
		local delta = Vector3.zero
		for _, p in players:GetPlayers() do
			local h = S.body(p)
			if not h or not h.RootPart then
				continue
			end
			local diff = (h.RootPart.Position - mob.Position) * Vector3.new(1, 0, 1)
			if diff.Magnitude < distance then
				distance = diff.Magnitude
				target = p
				delta = diff
			end
		end
		if not target then
			continue
		end
		if distance > 6 then
			local pos = mob.Position + delta.Unit * math.min(distance - 5, if mob.Name == "Cangrejo" then 3 else 6)
			local floor = Landscape.floor(pos.X,pos.Z,mob.Position.Y+8)
			if not floor or floor.Y < 0 then continue end
			pos = floor + Vector3.yAxis * mob.Size.Y/2
			local goal = CFrame.lookAt(pos, pos + delta)
			game:GetService("TweenService")
				:Create(mob, TweenInfo.new(0.9, Enum.EasingStyle.Linear), { CFrame = goal })
				:Play()
		elseif second % 2 == 0 and not workspace:Raycast(mob.Position, delta, sight) then
			local h = S.body(target)
			local now = workspace:GetServerTimeNow()
			local guard = guards[target]
			if mob.Name == "Sombra" then
				target:SetAttribute("Cordura", math.max(0, (target:GetAttribute("Cordura") or 100) - Combat.damage(8, now, guard)))
			elseif h then
				h:TakeDamage(Combat.damage(
					(if mob.Name == "Guardián" then 10 else 4)
						* (if workspace:GetAttribute("Weather") == "Luna roja" then 1.5 else 1) * (1-math.min(60,target:GetAttribute("Armadura") or 0)/100), now, guard
				))
			end
		end
	end
end
return C
