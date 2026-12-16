--!strict
local Events = require(game:GetService("ReplicatedStorage").Shared.Events)
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local E = require(game:GetService("ReplicatedStorage").Shared.Encounter)
local Landscape = require(script.Parent.Landscape)
local move = require(script.Parent.Navigation)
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
local function spawnMob(name: string, pos: Vector3)
	local boss = name=="Guardián"
	local mob = Instance.new("Part")
	mob.Name = name
	mob.Size = if boss then Vector3.new(8, 10, 6) else Vector3.new(4, 4, 3)
	mob.Anchored = true
	mob.CanCollide = false
	mob.Color = Color3.fromHex(E.kinds[name].color)
	Instance.new("SpecialMesh",mob).MeshType=Enum.MeshType.Sphere
	mob:SetAttribute("Home",pos)
	mob:SetAttribute("State","Patrol")
	mob:SetAttribute("Creature", true)
	mob.Position = pos + Vector3.yAxis * (mob.Size.Y / 2)
	mob.Parent = workspace
	local function limb(offset: CFrame,size: Vector3,color: Color3)
		local node=Instance.new("Part")
		node.Size,node.Color=size,color
		Instance.new("SpecialMesh",node).MeshType=Enum.MeshType.Sphere
		node.CanCollide,node.CanTouch,node.Massless=false,false,true
		node.CFrame=mob.CFrame*offset
		local joint=Instance.new("WeldConstraint",node)
		joint.Part0,joint.Part1=mob,node
		node.Parent=mob
	end
	for _, side in { -1, 1 } do
		local dark = mob.Color:Lerp(Color3.new(),0.32)
		if name=="Cangrejo" then
			for i=-1,1 do limb(CFrame.new(side*2,-1,i)*CFrame.Angles(0,i*0.4,-side*0.53),Vector3.new(3,0.65,0.5),dark) end
			limb(CFrame.new(side*2.6,0,-2),Vector3.new(2.4,1.7,1.5),mob.Color)
		elseif name=="Murciélago" or name=="Espíritu" then
			limb(CFrame.new(side*3,1,0)*CFrame.Angles(0,0,side*0.46),Vector3.new(5,1.6,0.5),mob.Color)
		else
			local scale = if boss then 2.3 else 1
			limb(CFrame.new(Vector3.new(side*1.95,-0.5,0)*scale)*CFrame.Angles(0,0,side*0.3),Vector3.new(1.3,3,1.4)*scale,dark)
			limb(CFrame.new(Vector3.new(side,1.8,0)*scale)*CFrame.Angles(0,0,-side*0.45),Vector3.new(0.64,2,0.6)*scale,Color3.fromHex("B7B98D"))
		end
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
	mob:SetAttribute("Maximum",maximum)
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
			p:SetAttribute("GuardKind", action)
			p:SetAttribute("GuardUntil", guard.expires)
			p:SetAttribute("GuardReady", guard.ready)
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
		for mob in active do
			if (mob.Position - root.Position).Magnitude <= 14 then
				remote:FireClient(p, "Miss", true)
				break
			end
		end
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
			for _, player in players:GetPlayers() do
				if player:GetAttribute("Playing") == true then
					remote:FireClient(player, "Core", p.DisplayName)
				end
			end
		elseif Inventory.trade(p, {}, E.kinds[target.Name].loot) then
			p:SetAttribute("Aviso", "+ "..E.kinds[target.Name].loot)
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
		spawnMob("Guardián", Landscape.floor(24,0) or Vector3.new(24,12,0))
		for _, player in players:GetPlayers() do
			if player:GetAttribute("Playing") == true then
				remote:FireClient(player, "Boss", "Guardián")
			end
		end
	end
	if dark and wave ~= n then
		wave = n
		local sites = {
			{"Cangrejo",0,300},{"Acechador",48,-48},{"Sombra",162,68},
			{"Espíritu",-44,62},{"Murciélago",-173,0},{"Bestia",175,152},
			{"Entidad",-32,-149},{"Observador",157,-82},{"Centinela",-106,140},
		}
		local stage = Events.stage(workspace:GetAttribute("Hostility"))
		if stage>=2 then table.insert(sites,{"Espíritu",36,42}) end
		if stage>=3 then table.insert(sites,{"Observador",-46,-34}) end
		if stage>=4 then table.insert(sites,{"Bestia",74,-20}) end
		for _,site in sites do
			local floor = Landscape.floor(site[2],site[3],if site[1]=="Murciélago" then 20 else nil)
			if floor and floor.Y>0 then spawnMob(site[1],floor) end
		end
	end
	for mob in active do
		if not dark and mob.Name ~= "Guardián" then
			active[mob] = nil
			mob:Destroy()
			continue
		end
		local kind = E.kinds[mob.Name]
		local target: Player? = nil
		local destination = mob:GetAttribute("Home")
		local distance = kind.sense*(1+0.14*Events.stage(workspace:GetAttribute("Hostility")))
		for _,p in players:GetPlayers() do
			local body = S.body(p)
			if body and body.RootPart then
				local candidate = body.RootPart.Position
				local d = (candidate-mob.Position).Magnitude
				if d<distance then target,distance,destination=p,d,candidate end
			end
		end
		local enraged = E.enraged(mob.Name,active[mob],mob:GetAttribute("Maximum"))
		local reach = kind.reach+(if enraged then 1 else 0)
		if not target then
			local patrol = destination+Vector3.new(math.sin(second/6)*12,2,math.cos(second/6)*12)
			mob:SetAttribute("State","Patrol")
			move(mob,patrol,3)
		elseif distance>reach or workspace:Raycast(mob.Position,destination-mob.Position,sight) then
			mob:SetAttribute("State","Pursuit")
			move(mob,destination,math.min(distance-2,kind.speed+(if enraged then 3 else 0)))
		elseif second%2==1 then
			mob:SetAttribute("State","Warning")
			mob.Color=Color3.fromHex(if enraged then "FC6146" else "EAA751")
		elseif mob:GetAttribute("State")=="Warning" then
			mob:SetAttribute("State","Recover")
			local now = workspace:GetServerTimeNow()
			local raw = kind.attack*Match.damage[workspace:GetAttribute("Difficulty") or 2]*(if enraged then 1.4 else 1)
				*(if workspace:GetAttribute("Weather")=="Luna roja" then 1.5 else 1)
			local reduced, outcome = Combat.outcome(raw, now, guards[target])
			local h = S.body(target)
			if kind.effect ~= "Salud" or h ~= nil then
				local applied = reduced
				if kind.effect ~= "Salud" then
					target:SetAttribute(kind.effect, math.max(0, (target:GetAttribute(kind.effect) or 0) - applied))
				elseif h then
					applied = reduced * (1 - math.min(60, target:GetAttribute("Armadura") or 0) / 100)
					if applied > 0 then
						h:TakeDamage(applied)
					end
				end
				remote:FireClient(target, "Defense", mob.Name, math.ceil(applied), outcome, kind.effect)
			end
		end
		if mob:GetAttribute("State")~="Warning" then
			mob.Color = if enraged then Color3.fromHex("912E58") else Color3.fromHex(kind.color)
		end
	end
end
return C
