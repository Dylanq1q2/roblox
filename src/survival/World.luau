--!strict
local Events = require(game:GetService("ReplicatedStorage").Shared.Events)
local Inventory = require(script.Parent.Inventory)
local Island = require(game:GetService("ReplicatedStorage").Shared.Island)
local action = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
local v = Vector3.new
local rgb = Color3.fromRGB
local Scenery = require(script.Parent.Scenery)
local Landscape = require(script.Parent.Landscape)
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
	p.CanTouch = false
	if name ~= "Cristal" and name ~= "Resina" and name ~= "Corteza" then
		Instance.new("SpecialMesh",p).MeshType = Enum.MeshType.Sphere
	end
	p.Parent = parent
	return p
end

local function resource(tile: Part, base: CFrame, item: string)
	-- Decorative foliage does not block movement.
	local wood, leaf = Enum.Material.Wood, Enum.Material.Grass
	local root: Part
	if item == "Coco" or item == "Madera" or item == "Mango" then
		root = Scenery.tree(tile,base,item,tile.Name=="Bosque corrupto")
	elseif item == "Baya" or item == "Semillas" or item=="Plátano" then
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
	elseif item == "Fibra" or item == "Hoja de palma" or item=="Hierba" or item=="Junco" then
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
	elseif item == "Cristal" or item=="Esencia" or item=="Reliquia" then
		root = block(
			tile,
			item,
			base * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, 0.3),
			v(2, 5, 2),
			if item=="Esencia" then rgb(210,83,242) elseif item=="Reliquia" then rgb(255,176,45) else rgb(57,238,245),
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
	prompt.HoldDuration = if item=="Madera" then 1.15 elseif item=="Hierro" or item=="Obsidiana" then 1.6 else 0.4
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	tile:SetAttribute("Resource",item)
	tile:SetAttribute("Harvested",false)
	local claimed = false
	local holds: {[Player]: number} = setmetatable({}, {__mode="k"}) :: any
	prompt.PromptButtonHoldBegan:Connect(function(player)
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if player:GetAttribute("Playing") and h and h.RootPart and (h.RootPart.Position-anchor.WorldPosition).Magnitude <= prompt.MaxActivationDistance + 4 then
			holds[player] = os.clock()
		end
	end)
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		local body = character and character:FindFirstChildOfClass("Humanoid")
		local pivot = character and character:FindFirstChild("HumanoidRootPart")
		if claimed or not tile.Parent or not player:GetAttribute("Playing") or not body or body.Health <= 0 or not pivot or not pivot:IsA("BasePart") then
			return
		end
		local began = holds[player]
		holds[player] = nil
		if not began or os.clock()-began < prompt.HoldDuration*0.75 or os.clock()-began>prompt.HoldDuration+3 then return end
		if not ((pivot.Position - anchor.WorldPosition).Magnitude <= prompt.MaxActivationDistance) then
			return
		end
		if not Inventory.trade(player, {}, item) then
			player:SetAttribute("Aviso", "Mochila llena")
			return
		end
		claimed = true
		if player:GetAttribute("GearTool")=="Cesta" and Inventory.trade(player,{},item) then Inventory.tool(player,"Cesta") end
		tile:SetAttribute("Harvested",true)
		player:SetAttribute("Gathered",true)
		local count = (workspace:GetAttribute("Harvests") or 0)+1
		workspace:SetAttribute("Harvests",count)
		if count>=12 and count%4==0 then workspace:SetAttribute("Hostility",math.min(100,workspace:GetAttribute("Hostility")+4)) end
		if item~="Madera" and item~="Coco" and item~="Mango" then
			task.delay(155,function()
				if tile.Parent and tile:GetAttribute("Harvested") and not tile:FindFirstChildOfClass("Part") then
					resource(tile,base,item)
				end
			end)
		end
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
					not plant.Parent or not user:GetAttribute("Playing")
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
	local preview = workspace:FindFirstChild("VistaPreviaPuerto")
	if preview then preview:Destroy() end
	local seed = workspace:GetAttribute("IslandSeed") or Random.new():NextInteger(1, 2147483646)
	local tiles = Island.generate(seed)
	workspace:SetAttribute("IslandSeed", seed)
	local spawnPoint = workspace:WaitForChild("Spawn") :: SpawnLocation
	spawnPoint.Transparency = 1
	spawnPoint.CanCollide = false
	Landscape.generate(seed)
	local world = Instance.new("Folder")
	world.Name = "Isla"
	world.Parent = workspace
	Instance.new("Folder",world).Name = "Structures"
	local count = 0
	local seen: {[string]: boolean} = {}
	for _, cell in tiles do
		if cell.height < 1 or (not cell.item and seen[cell.biome]) then continue end
		local x,z = cell.x * Island.size, cell.z * Island.size
		local pos = Landscape.floor(x,z)
		if not pos or pos.Y < 0.6 then continue end
		seen[cell.biome] = true
		local tile = block(world,cell.biome,CFrame.new(pos),v(0.5,0.5,0.5),rgb(95,102,120),Enum.Material.Slate)
		tile.Transparency = 1
		tile.CanQuery = false
		tile.CanTouch = false
		if cell.item then
			resource(tile, CFrame.new(pos)*CFrame.Angles(0,cell.angle,0), cell.item)
		end
		count += 1
		if count % 32 == 0 then task.wait() end
	end
	workspace:SetAttribute("Sanctuary",false)
	require(script.Parent.Landmarks)(world)
	require(script.Parent.Harvest).fishing(world,seed)
	workspace:SetAttribute("MapProgress",100)
	return function(weather: string,cycle: number)
		if weather=="Renacimiento" then
			for _,tile in world:GetChildren() do
				if tile:IsA("Part") and tile:GetAttribute("Harvested") then
					local plant = tile:FindFirstChildOfClass("ProximityPrompt")
					if plant then plant:Destroy() end
					resource(tile,tile.CFrame,tile:GetAttribute("Resource"))
				end
			end
		elseif weather=="Meteoritos" then
			for i=1,3 do
				local a = seed+cycle+i*2.1
				local pos = Landscape.floor(68*math.cos(a),68*math.sin(a))
				if pos and pos.Y>1 then
					local tile = block(world,"Impacto",CFrame.new(pos),v(1,1,1),rgb(46,27,64),Enum.Material.Basalt)
					resource(tile,tile.CFrame,"Cristal")
				end
			end
		elseif weather=="Erupción" then
			workspace:SetAttribute("Hostility",Events.change(workspace:GetAttribute("Hostility"),false))
		end
	end
end
