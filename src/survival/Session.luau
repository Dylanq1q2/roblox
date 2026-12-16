--!strict
local Roles = require(game:GetService("ReplicatedStorage").Shared.Roles)
local build = require(script.Parent.Build)
local Inventory = require(script.Parent.Inventory)
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local Island = require(storage.Shared.Island)
local Zones = require(storage.Shared.Zones)
local Events = require(storage.Shared.Events)
local V = require(storage.Shared.Vitals)
local remote = Instance.new("RemoteEvent")
remote.Name = "Action"
remote.Parent = storage
local Guide = require(storage.Shared.FirstSteps)
local S = {}
local last: { [Player]: number } = {}
local lastHold: { [Player]: number } = {}
Players.PlayerRemoving:Connect(function(p)
	last[p] = nil
	lastHold[p] = nil
end)

function S.prepare(p: Player)
	Inventory.reset(p)
	for _, key in Guide.flags do
		p:SetAttribute(key, false)
	end
	p:SetAttribute("ArrivalReward", false)
	p:SetAttribute("Sheltered", false)
	for i = 1, 8 do
		p:SetAttribute("Zone" .. i, nil)
	end
	p:SetAttribute("Rescued", false)
	p:SetAttribute("CraftEnd", nil)
	p:SetAttribute("Cooldown", 0)
	p:SetAttribute("Reveal", 0)
	for _, k in { "Hambre", "Agua", "Energia", "Cordura" } do
		p:SetAttribute(k, 100)
	end
	p:SetAttribute("Temperature", 26)
	p:SetAttribute("Moisture", 0)
	p:SetAttribute("Condition", "Estable")
	p:SetAttribute("Armadura", 0)
	p:SetAttribute("Correr", false)
	p:SetAttribute("HeldSlot", 1)
end

function S.grantSupply(p: Player)
	if p:GetAttribute("Playing") and p:GetAttribute("Supply") then
		Inventory.trade(p, {}, "Agua limpia")
		Inventory.trade(p, {}, "Vendaje")
		p:SetAttribute("Supply", false)
	end
end

function S.start(p: Player)
	S.prepare(p)
	S.grantSupply(p)
end

function S.body(p: Player): Humanoid?
	if not p:GetAttribute("Playing") then
		return nil
	end
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	return if h and h.Health > 0 and h.RootPart then h else nil
end

remote.OnServerEvent:Connect(function(p, action, arg, target, rotation, quantity)
	if action ~= "Ping" and action ~= "Plan" and action ~= "Slot" and action ~= "Correr" and action ~= "Hold" then return end
	local h = S.body(p)
	if not h or not p:GetAttribute("Agua") then
		return
	end
	if action == "Hold" then
		if os.clock() - (lastHold[p] or -1) < 0.05 then
			return
		end
		lastHold[p] = os.clock()
		if typeof(arg) == "number" and arg % 1 == 0 and arg >= 1 and arg <= 5 then
			p:SetAttribute("HeldSlot", arg)
		end
		return
	end
	if os.clock() - (last[p] or -1) < 0.12 then
		return
	end
	last[p] = os.clock()
	if action=="Ping" and h.RootPart and os.clock()>=(p:GetAttribute("NextPing") or 0) then
		p:SetAttribute("NextPing",os.clock()+5)
		for _,ally in Players:GetPlayers() do
			if ally:GetAttribute("Playing") then remote:FireClient(ally,"Ping",p.DisplayName,h.RootPart.Position) end
		end
	end
	if h and h.RootPart and action == "Plan" then
		build(p, h.RootPart, arg, target, rotation, quantity)
	end
	if h and action == "Slot" then
		Inventory.use(p, h, arg, target)
	end
	if action == "Correr" then
		p:SetAttribute("Correr", not p:GetAttribute("Correr"))
	end
end)

function S.tick(dark: boolean)
	for _, p in Players:GetPlayers() do
		local h = S.body(p)
		if not h or not h.RootPart then
			continue
		end
		if not p:GetAttribute("Agua") then
			S.start(p)
		end
		if not p:GetAttribute("ArrivalReward") and Guide.nextStep(function(key: string)
			return p:GetAttribute(key)==true
		end,workspace:GetAttribute("Cycle") or 0)==8 and Inventory.trade(p,{},"Vendaje") then
			p:SetAttribute("ArrivalReward",true)
			remote:FireClient(p,"Pickup","Vendaje · primer refugio")
		end
		local moving = h.RootPart.AssemblyLinearVelocity.Magnitude > 1
		local f, w, e, m, speed = V.tick(
			p:GetAttribute("Hambre"),
			p:GetAttribute("Agua"),
			p:GetAttribute("Energia"),
			p:GetAttribute("Cordura"),
			moving and p:GetAttribute("Correr"),
			dark
		)
		local pos = h.RootPart.Position
		local biome = Island.zone(workspace:GetAttribute("IslandSeed"),pos.X,pos.Y,pos.Z)
		local zone = Zones.list[biome]
		p:SetAttribute("Biome",biome)
		local zoneId = table.find(Zones.names,biome)
		if zoneId and pos.Y>0 and pos.X^2+pos.Z^2<420^2 and not p:GetAttribute("Zone"..zoneId) then
			p:SetAttribute("Zone"..zoneId,true)
		end
		m = math.clamp(m-zone.fear,0,100)
		speed *= zone.speed
		local feet = p:GetAttribute("GearFeet")
		if feet then speed += if feet=="Botas" then 2 else 4 end
		local accessory = p:GetAttribute("GearAccessory")
		local light = h.RootPart:FindFirstChild("TrailLight") :: PointLight?
		if accessory=="Antorcha" or accessory=="Faro portátil" then
			local lamp = light or Instance.new("PointLight",h.RootPart)
			lamp.Name,lamp.Range,lamp.Color = "TrailLight",if accessory=="Antorcha" then 22 else 44,Color3.fromHex("FFCF80")
		elseif light then light:Destroy() end
		if pos.X^2+(pos.Z+200)^2<400 then h:TakeDamage(6) end
		local weather = workspace:GetAttribute("Weather")
		if weather=="Eclipse" then m = math.max(0,m-0.26) end
		if weather=="Viento" and moving then e = math.max(0,e-2) end
		if weather=="Erupción" and biome=="Volcán" then w = math.max(0,w-0.48) end
		local fire,roof = false,false
		for _,part in workspace.Isla.Structures:GetChildren() do
			if not part:IsA("BasePart") then continue end
			local diff = part.Position-pos
			if part.Name=="Fogata" and diff.Magnitude<13 then fire = true end
			if part.Name=="Tejado" and diff.Y>0 and diff.Y<12 and math.max(math.abs(diff.X),math.abs(diff.Z))<4 then roof = true end
		end
		p:SetAttribute("Sheltered",roof)
		local temp,wet = V.exposure(p:GetAttribute("Temperature"),p:GetAttribute("Moisture"),zone.heat,
			Events.wet(weather) or h:GetState()==Enum.HumanoidStateType.Swimming,dark,fire,roof)
		local state = V.warning(f,w,e,temp)
		if temp<13 then speed *= 0.84 e = math.max(0,e-3) end
		if temp>37 then w = math.max(0,w-0.32) end
		if state=="Saciado" and not moving then e = math.min(100,e+3) end
		if fire and not moving then
			m = math.min(100,m+1.4)
			h.Health = math.min(h.MaxHealth,h.Health+0.65)
			state = "Descanso"
		end
		p:SetAttribute("Temperature",temp)
		p:SetAttribute("Moisture",wet)
		p:SetAttribute("Condition",state)
		if Events.wet(weather) then
			w = math.min(100, w + 0.45)
		end
		if weather == "Aurora" then
			m = math.min(100, m + 0.6)
		end
		p:SetAttribute("Hambre", f)
		p:SetAttribute("Agua", w)
		p:SetAttribute("Energia", e)
		p:SetAttribute("Cordura", m)
		if e < 10 then
			p:SetAttribute("Correr", false)
		end
		h.WalkSpeed = Roles.speed(p:GetAttribute("Role") or "Superviviente", speed)
		if p:GetAttribute("Role") == "Superviviente" then
			e = math.min(100, e + 1)
			p:SetAttribute("Energia", e)
		end
		if p:GetAttribute("Role") == "Médico" then
			h.Health = math.min(100, h.Health + 0.25)
		end
		if p:GetAttribute("Pet") then
			p:SetAttribute("Cordura", math.min(100, m + 0.1))
		end
		if f * w == 0 then
			h:TakeDamage(2)
		end
	end
end
return S
