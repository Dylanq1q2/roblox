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
	local height = P.support(x,z,function(px,pz)
		local hit = workspace:Raycast(Vector3.new(px,root.Position.Y+12,pz),-Vector3.yAxis*32,filter)
		if not hit or hit.Instance ~= workspace.Terrain or hit.Material == Enum.Material.Water then return nil end
		return hit.Position.Y
	end)
	local at = Vector3.new(x,height or 0,z)
	local key = tostring(workspace:GetAttribute("Round")) .. ":" .. x .. ":" .. z
	if not height or not P.canPlace(at.Magnitude, (at-root.Position).Magnitude, x*x+z*z>=144, not occupied[key]) then
		p:SetAttribute("Aviso","Busca suelo libre y estable")
		return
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
	local d = P.shape[i - 7]
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.new(d[1], d[2], d[3])
	part.CFrame = CFrame.new(x, height+d[4], z)
		* CFrame.Angles(0, r * math.pi / 2, 0)
		* CFrame.Angles(if i == 12 then math.rad(26) else 0, 0, 0)
	part.Material = Enum.Material.WoodPlanks
	part.Color = Color3.fromRGB(151, 97, 54)
	part.Parent = workspace.Isla.Structures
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
			if not P.canRemove(user == p, user:GetAttribute("Playing") == true,
				part:GetAttribute("Stored") == true, (h.RootPart.Position - part.Position).Magnitude, i) then
				return
			end
			occupied[key] = nil
			part:Destroy()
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
		end
	elseif i == 15 then
		local stored: string? = nil
		interact(part, "Guardar / retirar madera", function(user)
			if stored then
				if I.trade(user, {}, stored) then
					stored = nil
					part:SetAttribute("Stored", false)
				end
			elseif I.trade(user, { Madera = 1 }, nil) then
				stored = "Madera"
				part:SetAttribute("Stored", true)
			end
		end)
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
