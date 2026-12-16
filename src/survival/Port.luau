--!strict
local Session = require(script.Parent.Session)
local Appearance = require(script.Parent.Appearance)
local Landscape = require(script.Parent.Landscape)
local Inventory = require(script.Parent.Inventory)
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local players = game:GetService("Players")
local action = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
local P = {}
local portSpawn = workspace:WaitForChild("Spawn") :: SpawnLocation

local function spawnAt(p: Player, location: SpawnLocation, rescue: Vector3?)
	p.RespawnLocation = location
	task.spawn(function()
		if p.Parent ~= players or p.RespawnLocation ~= location then return end
		local ok = pcall(function() p:LoadCharacterAsync() end)
		if p.Parent ~= players or p.RespawnLocation ~= location then return end
		if not ok then
			p:Kick("No se pudo cargar el personaje. Vuelve a entrar.")
		elseif rescue and p.Character and p:GetAttribute("Playing") then
			-- CharacterAdded fires before the engine finishes placing the rig.
			p.Character:PivotTo(CFrame.new(rescue + Vector3.yAxis * 5))
		end
	end)
end

function P.returnLocal(p: Player)
	p:SetAttribute("Buying", false)
	p:SetAttribute("Ending", false)
	spawnAt(p, portSpawn)
end

function P.open()
	local function join(p: Player)
		p.CharacterAdded:Connect(function(character)
			if p.RespawnLocation ~= portSpawn then return end
			local h = character:WaitForChild("Humanoid", 10)
			if not h or not h:IsA("Humanoid") then return end
			h.Died:Once(function()
				task.wait(players.RespawnTime)
				if p.Parent and p.Character == character and p.RespawnLocation == portSpawn then
					spawnAt(p, portSpawn)
				end
			end)
		end)
		spawnAt(p, portSpawn)
	end
	players.PlayerAdded:Connect(join)
	for _, p in players:GetPlayers() do join(p) end
end

function P.waitGroup(): {Player}
	return require(script.Parent.Dock).waitGroup()
end

function P.islandSpawn(): SpawnLocation
	local point = Instance.new("SpawnLocation")
	point.Name = "Campamento"
	point.Size = Vector3.new(4, 1, 4)
	point.Anchored, point.Neutral, point.Enabled = true, true, true
	point.CanCollide, point.CanTouch, point.CanQuery = false, false, false
	point.Transparency, point.Duration = 1, 0
	point.Position = (Landscape.floor(0,0) or Vector3.new(0,12,0)) + Vector3.yAxis
	point.Parent = workspace.Isla
	return point
end

function P.deploy(p: Player, point: SpawnLocation)
	p.RespawnLocation = point
	p:SetAttribute("Queued", false)
	p:SetAttribute("Result", nil)
	p:SetAttribute("LastNights", nil)
	p:SetAttribute("Lives",Match.lives[workspace:GetAttribute("Difficulty") or 2])
	p:SetAttribute("Aviso", "Sobrevive y activa la baliza")
	Session.prepare(p)
	p:SetAttribute("Playing", true)
	p:SetAttribute("Loading", false)
	Session.grantSupply(p)
	local active = true
	local marker: Part? = nil
	local death: RBXScriptConnection? = nil
	local leaving: RBXScriptConnection? = nil
	local function move(character: Model)
		local h = character:WaitForChild("Humanoid", 10)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if not active or not p.Parent or p.Character ~= character or not p:GetAttribute("Playing")
			or not root or not h or not h:IsA("Humanoid") or h.Health <= 0 then
			return
		end
		character:PivotTo(CFrame.new(point.Position + Vector3.yAxis * 4))
		task.spawn(Appearance.apply, p, character)
		if death then death:Disconnect() end
		death = h.Died:Once(function()
			if not active or p.Character ~= character or not p:GetAttribute("Playing") then
				return
			end
			local remaining, nights = Match.afterDeath(p:GetAttribute("Lives"), workspace:GetAttribute("Cycle") or 1,
				workspace:GetAttribute("SecondsLeft") == 0)
			p:SetAttribute("Lives", remaining)
			if nights == nil then
				p:SetAttribute("Agua", 75)
				p:SetAttribute("Hambre", 75)
				task.delay(players.RespawnTime, function()
					if active and p.Parent and p:GetAttribute("Playing") and p.Character == character then
						spawnAt(p, point)
					end
				end)
			else
				p:SetAttribute("LastNights", nights)
				p:SetAttribute("AwaitingRescue", true)
				p:SetAttribute("Playing", false)
				p:SetAttribute("Buying",true)
				local at = h.RootPart and h.RootPart.Position or character:GetPivot().Position
				local ground = Landscape.floor(at.X,at.Z,at.Y+6)
				if not ground or ground.Y<0 then ground=Vector3.new(0,12,0) end
				local beacon=Instance.new("Part")
				beacon.Name="Auxilio"
				beacon.Anchored,beacon.CanCollide,beacon.CanQuery=true,false,false
				beacon.Position,beacon.Size=ground+Vector3.yAxis*2,Vector3.new(1,4,1)
				beacon.Color,beacon.Material=Color3.fromHex("8CFFCC"),Enum.Material.Neon
				beacon.Parent=workspace.Isla
				marker=beacon
				local prompt=Instance.new("ProximityPrompt",beacon)
				prompt.ObjectText=p.DisplayName
				prompt.ActionText="Reanimar · 1 vendaje"
				prompt.HoldDuration=1
				-- The fallen avatar can obscure the prompt. Check the actual island
				-- from the rescuer's position when the hold completes.
				prompt.RequiresLineOfSight = false
				local sight = RaycastParams.new()
				sight.FilterType = Enum.RaycastFilterType.Include
				sight.FilterDescendantsInstances = { workspace.Isla, workspace.Terrain }
				sight.RespectCanCollide = true
				sight.IgnoreWater = true
				prompt.Triggered:Connect(function(ally)
					local body=Session.body(ally)
					if not active or not p.Parent or not body or not body.RootPart or marker~=beacon then return end
					local origin = body.RootPart.Position
					local direction = beacon.Position - origin
					if not Match.canRescue(direction.Magnitude,ally==p,
						ally:GetAttribute("Playing")==true,not p:GetAttribute("Playing")) then return end
					if workspace:Raycast(origin, direction, sight) then
						local message = "Acércate sin obstáculos para reanimar"
						ally:SetAttribute("Aviso", message)
						action:FireClient(ally, "Toast", message, "FFD36E", 1.8)
						return
					end
					if not Inventory.trade(ally,{Vendaje=1},nil) then
						ally:SetAttribute("Aviso", "Necesitas 1 vendaje para reanimar")
						action:FireClient(ally, "Toast", "⚠️ Necesitas 1 vendaje para reanimar", "FFD36E", 1.8)
						return
					end
					marker=nil
					beacon:Destroy()
					p:SetAttribute("AwaitingRescue",false)
					p:SetAttribute("Playing",true)
					p:SetAttribute("Buying",false)
					p:SetAttribute("LastNights",nil)
					p:SetAttribute("Hambre",50)
					p:SetAttribute("Agua",50)
					p:SetAttribute("Correr",false)
					ally:SetAttribute("Rescued",true)
					ally:SetAttribute("Aviso", "Reanimaste a " .. p.DisplayName)
					p:SetAttribute("Aviso", ally.DisplayName .. " te reanimó")
					action:FireClient(ally, "Toast", "♥ Reanimaste a " .. p.DisplayName, "67F5BE", 2.2)
					action:FireClient(p, "Toast", "♥ ¡" .. ally.DisplayName .. " te reanimó!", "67F5BE", 2.4)
					spawnAt(p, point, ground)
				end)
			end
		end)
	end
	local connection = p.CharacterAdded:Connect(move)
	leaving = p.AncestryChanged:Connect(function()
		if p:IsDescendantOf(players) then return end
		active = false
		if marker then
			marker:Destroy()
			marker = nil
		end
		connection:Disconnect()
		if death then death:Disconnect() end
		if leaving then leaving:Disconnect() end
	end)
	local body = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if p.Character and body and body.Health > 0 then
		task.spawn(move, p.Character)
	else
		spawnAt(p, point)
	end
	return function()
		active = false
		p:SetAttribute("AwaitingRescue",false)
		if marker then
			marker:Destroy()
			marker = nil
		end
		connection:Disconnect()
		if death then death:Disconnect() end
		if leaving then leaving:Disconnect() end
	end
end
return P
