--!strict
local Events = require(game:GetService("ReplicatedStorage").Shared.Events)
local Inventory = require(script.Parent.Inventory)
local Island = require(game:GetService("ReplicatedStorage").Shared.Island)
local action = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
local v = Vector3.new
local rgb = Color3.fromRGB
local ground: { [string]: { material: Enum.Material, color: Color3 } } = {
	Playa = { material = Enum.Material.Sand, color = rgb(244, 207, 139) },
	["Bosque tropical"] = { material = Enum.Material.Grass, color = rgb(67, 145, 77) },
	Pantano = { material = Enum.Material.Mud, color = rgb(62, 95, 71) },
}

local function block(
	parent: Instance,
	name: string,
	cf: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

local function resource(tile: Part, base: CFrame, item: string)
	-- Decorative foliage does not block movement.
	local wood, leaf = Enum.Material.Wood, Enum.Material.Grass
	local root: Part
	if item == "Coco" or item == "Madera" or item == "Mango" then
		local palm = item == "Coco"
		local h = if palm then 12 else 16
		root = block(tile, item, base * CFrame.new(0, h / 2, 0), v(2, h, 2), rgb(115, 72, 43), wood)
		for i = 1, 6 do
			local branch = base * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(3, h + i % 2, 0)
			block(
				root,
				"Copa",
				branch * CFrame.Angles(0, 0, -0.28),
				if palm then v(9, 1, 3) else v(8, 6, 7),
				rgb(28 + i * 6, 110 + i * 9, 67),
				leaf
			)
			if item ~= "Madera" then
				block(
					root,
					item,
					branch * CFrame.new(-1, if palm then -2 else -3, 0),
					v(1, 1, 1),
					if palm then rgb(120, 76, 45) else rgb(255, 157, 30),
					wood
				)
			end
		end
	elseif item == "Baya" then
		root = block(tile, item, base * CFrame.new(0, 1, 0), v(4, 2, 4), rgb(45, 124, 68), leaf)
		for i = 1, 5 do
			block(
				root,
				"Fruto",
				base * CFrame.Angles(0, i * 1.257, 0) * CFrame.new(1.4, 2, 0),
				v(0.7, 0.7, 0.7),
				rgb(219, 45, 77),
				leaf
			)
		end
	elseif item == "Resina" or item == "Corteza" then
		root = block(tile, item, base * CFrame.new(0, 1, 0), v(2, 2, 5), rgb(95, 65, 41), wood)
		if item == "Resina" then
			block(root, "Ámbar", base * CFrame.new(0, 2, 0), v(1, 1, 2), rgb(245, 159, 27), Enum.Material.Neon)
		end
	elseif item == "Fibra" or item == "Hoja de palma" then
		root = block(tile, item, base * CFrame.new(0, 1, 0), v(1, 2, 1), rgb(77, 153, 49), leaf)
		for i = 1, 5 do
			block(
				root,
				"Hoja",
				base * CFrame.Angles(0, i * 1.257, 0) * CFrame.new(1, 1, 0) * CFrame.Angles(0, 0, 0.7),
				v(4, 0.4, 1),
				rgb(130, 192, 65),
				leaf
			)
		end
	elseif item == "Hongo" then
		root = block(tile, item, base * CFrame.new(0, 1, 0), v(1, 2, 1), rgb(245, 224, 184), wood)
		block(root, "Sombrero", base * CFrame.new(0, 2, 0), v(3, 1, 3), rgb(183, 81, 224), Enum.Material.Neon)
	elseif item == "Cristal" then
		root = block(
			tile,
			item,
			base * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, 0.3),
			v(2, 5, 2),
			rgb(57, 238, 245),
			Enum.Material.Neon
		)
	else
		root = block(
			tile,
			item,
			base * CFrame.new(0, 0.7, 0) * CFrame.Angles(0.3, 0, 0.2),
			v(4, 2, 3),
			if item == "Arcilla" then rgb(179, 95, 59) else rgb(125, 133, 145),
			Enum.Material.Slate
		)
	end

	local anchor = Instance.new("Attachment")
	anchor.Parent = root
	anchor.WorldCFrame = base * CFrame.new(0, 2, 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = item
	prompt.ActionText = "Recoger"
	prompt.HoldDuration = 0.4
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	local claimed = false
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		local body = character and character:FindFirstChildOfClass("Humanoid")
		local pivot = character and character:FindFirstChild("HumanoidRootPart")
		if claimed or not body or body.Health <= 0 or not pivot or not pivot:IsA("BasePart") then
			return
		end
		if (pivot.Position - anchor.WorldPosition).Magnitude > prompt.MaxActivationDistance then
			return
		end
		if not Inventory.trade(player, {}, item) then
			player:SetAttribute("Aviso", "Mochila llena")
			return
		end
		claimed = true
		action:FireClient(player, "Pickup", item)
		player:SetAttribute("Aviso", "+ " .. item)
		root:Destroy()
		if item == "Madera" or item == "Mango" or item == "Coco" then
			workspace:SetAttribute("Hostility", Events.change(workspace:GetAttribute("Hostility") or 0, false))
			local plant = Instance.new("ProximityPrompt", tile)
			plant.ActionText = "Replantar · 1 fibra"
			plant.RequiresLineOfSight = false
			plant.Triggered:Connect(function(user)
				local h = user.Character and user.Character:FindFirstChildOfClass("Humanoid")
				if
					not plant.Parent
					or not h
					or h.Health <= 0
					or not h.RootPart
					or (h.RootPart.Position - base.Position).Magnitude > 10
				then
					return
				end
				if not Inventory.trade(user, { Fibra = 1 }, nil) then
					return
				end
				plant:Destroy()
				workspace:SetAttribute("Hostility", Events.change(workspace:GetAttribute("Hostility"), true))
				resource(tile, base, item)
			end)
		end
	end)
end

return function()
	local seed = workspace:GetAttribute("IslandSeed") or Random.new():NextInteger(1, 2147483646)
	local tiles = Island.generate(seed)
	workspace:SetAttribute("IslandSeed", seed)
	local spawnPoint = workspace:WaitForChild("Spawn") :: SpawnLocation
	spawnPoint.Transparency = 1
	spawnPoint.CanCollide = false
	local sea = workspace.Terrain
	sea.WaterColor = rgb(20, 178, 180)
	sea:FillBlock(CFrame.new(0, -16, 0), v(1024, 24, 1024), Enum.Material.Water)
	local world = Instance.new("Folder")
	world.Name = "Isla"
	for _, cell in tiles do
		local base = CFrame.new(cell.x * Island.size, 0, cell.z * Island.size)
		local style = ground[cell.biome]
		local tile = block(
			world,
			cell.biome,
			base * CFrame.new(0, -4, 0),
			v(Island.size, 8, Island.size),
			style.color,
			style.material
		)
		tile.CanCollide = true
		tile:SetAttribute("Ground", true)
		if cell.item then
			resource(tile, base * CFrame.Angles(0, cell.angle, 0), cell.item)
		end
	end
	world.Parent = workspace
end
