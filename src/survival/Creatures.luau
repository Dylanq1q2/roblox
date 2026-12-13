--!strict
local E = require(game:GetService("ReplicatedStorage").Shared.Encounter)
local S = require(script.Parent.Session)
local players = game:GetService("Players")
local C = {}
local active: { [Part]: number } = {}
local cooldown: { [Player]: number } = {}
players.PlayerRemoving:Connect(function(p)
	cooldown[p] = nil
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
	active[mob] = E.hp(boss, #players:GetPlayers())
	local prompt = Instance.new("ProximityPrompt", mob)
	prompt.ActionText = "Repeler"
	prompt.ObjectText = name .. " · " .. active[mob]
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 16
	prompt.Triggered:Connect(function(p)
		local h = S.body(p)
		if not active[mob] or not h or not h.RootPart or (mob.Position - h.RootPart.Position).Magnitude > 16 then
			return
		end
		if os.clock() < (cooldown[p] or 0) then
			return
		end
		cooldown[p] = os.clock() + 0.45
		active[mob] -= 1
		prompt.ObjectText = name .. " · " .. active[mob]
		if active[mob] <= 0 then
			active[mob] = nil
			mob:Destroy()
			if boss then
				workspace:SetAttribute("Core", true)
			end
		end
	end)
end
function C.clear()
	for mob in active do
		mob:Destroy()
	end
	table.clear(active)
	table.clear(cooldown)
	summoned = false
	wave = 0
end
function C.tick(n: number, dark: boolean, second: number)
	if not summoned and E.awake(n, dark, workspace:GetAttribute("Hostility") or 0) then
		summoned = true
		spawnMob("Guardián", Vector3.new(32, 0, 0), Color3.fromRGB(63, 36, 95), true)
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
			spawnMob(kind, tile.Position * Vector3.new(1, 0, 1), tile.Color:Lerp(Color3.new(), 0.55), false)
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
			local goal = CFrame.lookAt(pos, pos + delta)
			game:GetService("TweenService")
				:Create(mob, TweenInfo.new(0.9, Enum.EasingStyle.Linear), { CFrame = goal })
				:Play()
		elseif second % 2 == 0 then
			local h = S.body(target)
			if mob.Name == "Sombra" then
				target:SetAttribute("Cordura", math.max(0, (target:GetAttribute("Cordura") or 100) - 8))
			elseif h then
				h:TakeDamage(
					(if mob.Name == "Guardián" then 10 else 4)
						* (if workspace:GetAttribute("Weather") == "Luna roja" then 1.5 else 1)
				)
			end
		end
	end
end
return C
