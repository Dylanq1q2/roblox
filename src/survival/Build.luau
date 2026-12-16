--!strict
local P = require(game:GetService("ReplicatedStorage").Shared.Plans)
local I = require(script.Parent.Inventory)
local Craft = require(script.Parent.Craft)
local occupied: { [string]: boolean } = {}
workspace:GetAttributeChangedSignal("Round"):Connect(function()
	table.clear(occupied)
end)
local function interact(part: Part, name: string, fn: (Player) -> ())
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = name
	prompt.Parent = part
	prompt.Triggered:Connect(function(p)
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if
			p:GetAttribute("Playing")
			and h
			and h.Health > 0
			and h.RootPart
			and (h.RootPart.Position - part.Position).Magnitude <= 10
		then
			fn(p)
		end
	end)
end
return function(p: Player, root: BasePart, i: any, pos: any, r: any, quantity: any)
	if not P.valid(i) then
		return
	end
	local name = P.names[i]
	if not P.build(i) then
		Craft.begin(p,root,i,quantity or 1)
		return
	end
	if not Craft.nearby(p,root,i) then return end
	if
		typeof(pos) ~= "Vector3"
		or not (pos.Magnitude < 500)
		or typeof(r) ~= "number"
		or not (r % 1 == 0 and r >= 0 and r < 4)
	then
		return
	end
	local x, z = P.snap(pos.X), P.snap(pos.Z)
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances = { workspace.Isla, workspace.Terrain }
	local parent: BasePart? = nil
	local center = workspace:Raycast(Vector3.new(x,root.Position.Y+12,z),-Vector3.yAxis*32,filter)
	local height: number? = nil
	if center and center.Instance:IsA("BasePart") and center.Instance.Parent==workspace.Isla.Structures then
		parent = center.Instance
		height = P.stack(i,center.Instance.Name,center.Position.Y)
	elseif i~=13 then
		height = P.support(x,z,function(px,pz)
		local hit = workspace:Raycast(Vector3.new(px,root.Position.Y+12,pz),-Vector3.yAxis*32,filter)
		if not hit or hit.Instance ~= workspace.Terrain or hit.Material == Enum.Material.Water then return nil end
		return hit.Position.Y
		end)
	end
	local at = Vector3.new(x,height or 0,z)
	local key = tostring(workspace:GetAttribute("Round")) .. ":" .. x .. ":" .. z .. ":" .. math.round((height or 0)*10)
	if not height or not P.canPlace(at.Magnitude, (at-root.Position).Magnitude, x*x+z*z>=144, not occupied[key]) then
		p:SetAttribute("Aviso", if x * x + z * z < 144 then "Aléjate un poco del centro"
			elseif i == 13 and not height then "Apunta encima de una pared o pilar"
			else "Busca suelo libre y estable")
		return
	end
	local d = P.shape[i - 7]
	local offset = if i==13 then d[2]/2 else d[4]
	local pose = CFrame.new(x,height+offset,z)*CFrame.Angles(0,r*math.pi/2,0)
		*CFrame.Angles(if i==12 then math.rad(26) else 0,0,0)
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Include
	overlap.FilterDescendantsInstances = {workspace.Isla}
	for _,obstacle in workspace:GetPartBoundsInBox(pose,Vector3.new(d[1],d[2],d[3])-Vector3.one*0.08,overlap) do
		if obstacle~=parent and (obstacle.CanCollide or obstacle.Parent==workspace.Isla.Structures) then
			p:SetAttribute("Aviso","Espacio ocupado")
			return
		end
	end
	if i == 17 then
		if not workspace:GetAttribute("Core") or workspace:GetAttribute("Beacon") then
			return
		end
		workspace:SetAttribute("Beacon", true)
	elseif not I.trade(p, P.cost[i], nil) then
		p:SetAttribute("Aviso", "Faltan materiales")
		return
	end
	occupied[key] = true
	if parent then parent:SetAttribute("Supported",true) end
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.new(d[1], d[2], d[3])
	part.CFrame = pose
	part.Material = Enum.Material.WoodPlanks
	part.Color = Color3.fromRGB(151, 97, 54)
	part.Parent = workspace.Isla.Structures
	part:SetAttribute("Structure",true)
	part:SetAttribute("Health",100)
	if i==14 then p:SetAttribute("MadeFire",true) end
	if i==9 or i==10 or i==11 or i==31 then p:SetAttribute("MadeWall",true) end
	if i==13 then p:SetAttribute("MadeRoof",true) end
	if i==27 or i==28 then require(script.Parent.Harvest).plot(part,i==28) end
	if i==29 then
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromHex("FFBD70")
		Instance.new("PointLight",part).Range = 35
	elseif i==30 then
		part.Material = Enum.Material.Fabric
		part.Color = Color3.fromHex("287290")
		interact(part,"Descansar",function(user)
			user:SetAttribute("Energia",100)
		end)
	end
	if i>=18 and i<=26 then
		part.Material = if i>=20 then Enum.Material.Metal else Enum.Material.WoodPlanks
		part.Color = Color3.fromHex(if i>=24 then "245062" elseif i>=20 then "7E6351" else "926138")
		local label = Instance.new("BillboardGui",part)
		label.Size,label.StudsOffset,label.MaxDistance = UDim2.fromOffset(168,25),Vector3.yAxis*4,24
		local text = Instance.new("TextLabel",label)
		text.Size,text.Text = UDim2.fromScale(1,1),"Nv. "..P.level[i].." · "..name
		text.TextColor3,text.BackgroundColor3,text.Font = Color3.fromHex("53E4CA"),Color3.fromHex("102031"),Enum.Font.GothamBold
	end
	if i ~= 17 then
		local remove = Instance.new("ProximityPrompt")
		remove.ActionText = "Desmontar"
		remove.ObjectText = name .. " · sin devolución"
		remove.KeyboardKeyCode = Enum.KeyCode.X
		remove.GamepadKeyCode = Enum.KeyCode.DPadDown
		remove.HoldDuration = 2
		remove.UIOffset = Vector2.new(0, 70)
		remove.Parent = part
		remove.Triggered:Connect(function(user)
			local h = user.Character and user.Character:FindFirstChildOfClass("Humanoid")
			if not h or h.Health <= 0 or not h.RootPart or not part.Parent then return end
			if part:GetAttribute("Supported") then
				user:SetAttribute("Aviso", "Quita primero lo que apoya encima")
				return
			end
			if not P.canRemove(user == p, user:GetAttribute("Playing") == true,
				part:GetAttribute("Stored") == true, (h.RootPart.Position - part.Position).Magnitude, i) then
				if user ~= p then
					user:SetAttribute("Aviso", "Solo quien lo construyó puede desmontarlo")
				elseif part:GetAttribute("Stored") then
					user:SetAttribute("Aviso", "Vacía el cofre primero")
				end
				return
			end
			occupied[key] = nil
			if parent and parent.Parent then parent:SetAttribute("Supported",false) end
			part:Destroy()
		end)
	end
	if i==8 or i==9 or i==11 or i==13 or i==31 then
		interact(part,"Reparar / reforzar · 1 piedra",function(user)
			if part.Material==Enum.Material.Slate and part:GetAttribute("Health")>=200 then return end
			if I.trade(user,{Piedra=1},nil) then
				part.Material = Enum.Material.Slate
				part.Color = Color3.fromHex("778790")
				part:SetAttribute("Health",200)
			end
		end)
	end
	if i == 10 then
		interact(part, "Abrir / cerrar", function()
			part.CanCollide = not part.CanCollide
			part.Transparency = if part.CanCollide then 0 else 0.8
		end)
	elseif i == 11 then
		part.Material = Enum.Material.Glass
		part.Transparency = 0.55
	elseif i == 14 or i == 17 then
		part.Material = Enum.Material.Neon
		part.Color = if i == 14 then Color3.fromRGB(255, 131, 45) else Color3.fromRGB(40, 255, 200)
		local light = Instance.new("PointLight", part)
		light.Color = part.Color
		light.Range = 28
		if i == 14 then
			Instance.new("Fire", part)
		else
			part.Material = Enum.Material.WoodPlanks
			part.Color = Color3.fromHex("124240")
			local scenery = require(script.Parent.Scenery)
			for i = 0, 3 do
				scenery.compass(part,pose*CFrame.Angles(0,i*math.pi/2,0)*CFrame.new(0,3.55,1.05),0.84)
			end
			local crown = Instance.new("Part")
			crown.Name = "Núcleo"
			crown.Anchored, crown.CanCollide, crown.CanTouch, crown.CanQuery = true,false,false,false
			crown.Size = Vector3.one * 1.65
			crown.CFrame = pose * CFrame.new(0,6.45,0) * CFrame.Angles(0.78,0,0.62)
			crown.Material, crown.Color = Enum.Material.Neon, light.Color
			crown.Parent = part
			light.Parent = crown
		end
	elseif i == 15 then
		require(script.Parent.Storage).attach(part)
	elseif i == 16 then
		local ready = 0
		interact(part, "Recoger agua", function(user)
			if os.clock() >= ready and I.trade(user, {}, "Agua limpia") then
				ready = os.clock() + (if require(game:GetService("ReplicatedStorage").Shared.Events).wet(workspace:GetAttribute("Weather")) then 15 else 60)
			end
		end)
	end
	p:SetAttribute("Aviso", "Construido · " .. name)
end
