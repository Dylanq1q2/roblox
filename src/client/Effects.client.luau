--!strict
local player = game:GetService("Players").LocalPlayer
local tween = game:GetService("TweenService")
local lighting = game:GetService("Lighting")
local shared = game:GetService("ReplicatedStorage").Shared
local Events = require(shared.Events)
local Zones = require(shared.Zones)
local clouds = Instance.new("Clouds",workspace.Terrain)
local rays = Instance.new("SunRaysEffect",lighting)
rays.Intensity,rays.Spread = 0.065,0.65
local haze = Instance.new("Atmosphere",lighting)
haze.Color,haze.Decay = Color3.fromHex("BDDCEA"),Color3.fromHex("6886AC")
local sky = lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky",lighting)
sky.StarCount = 3200
lighting.GlobalShadows = true
lighting.ShadowSoftness = 0.47
local Style = require(script.Parent.Style)
local effect = Instance.new("ColorCorrectionEffect", lighting)
local Audio = require(script.Parent.Audio)
local event = game:GetService("ReplicatedStorage"):WaitForChild("Action",15)
if event and event:IsA("RemoteEvent") then
	event.OnClientEvent:Connect(function(kind,_,value,extra)
		if kind=="Reward" and type(value)=="string" and string.sub(value,1,1)=="+" then Audio.play("Reward",1.85) end
		if kind=="Hit" then Audio.play("Impact",if value==0 then 0.7 else 1.1) end
		if kind=="Pickup" then Audio.play("Gather",1.23) end
		if kind=="Defense" then
			if extra=="Dodge" then
				Audio.play("Select",1.6)
			elseif extra=="Block" then
				Audio.play("Impact",1.5)
			else
				Audio.play("Impact",0.65)
			end
		end
		if kind=="Boss" then Audio.play("Impact",0.55) end
		if kind=="Core" then Audio.play("Reward",1.5) end
	end)
end
local function update()
	rays.Enabled = Style.quality>1
	lighting.GlobalShadows = Style.quality>1
	local active = player:GetAttribute("Playing")
	local stress = if active and not Style.reduced then math.clamp((40 - (player:GetAttribute("Cordura") or 100)) / 40, 0, 1) else 0
	local night = active and workspace:GetAttribute("Phase") == "Noche"
	local weather = if active then workspace:GetAttribute("Weather") or "Despejado" else "Despejado"
	local biome = if active then player:GetAttribute("Biome") or "" else ""
	local anger = if active then (workspace:GetAttribute("Hostility") or 0)/100 else 0
	local wet = Events.wet(weather)
	local dusk = active and workspace:GetAttribute("Phase")=="Atardecer"
	local red = night and weather == "Luna roja"
	local tint = if red
		then Color3.fromRGB(255, 154, 145)
		elseif weather=="Eclipse" then Color3.fromHex("9587BB")
		elseif weather=="Aurora" then Color3.fromHex("99FFD7")
		elseif weather=="Erupción" then Color3.fromHex("FFAE8D")
		elseif dusk then Color3.fromHex("FFBC98")
		elseif night then Color3.fromRGB(174, 209, 255)
		else Color3.new(1, 1, 1)
	if Zones.list[biome] then tint = tint:Lerp(Color3.fromHex(Zones.list[biome].tint),if biome=="Cuevas" then 0.8 else 0.25) end
	tint = tint:Lerp(Color3.fromHex("C889EE"),anger*0.25)
	local transition = TweenInfo.new(1.6)
	local density = if weather=="Niebla" then 0.63 elseif biome=="Pantano" then 0.44 elseif wet then 0.36 else 0.22
	tween:Create(haze,transition,{Density=density+anger*0.08,Haze=if wet then 3 else 1.1}):Play()
	tween:Create(clouds,transition,{Cover=if wet then 0.91 elseif night then 0.12 else 0.36,Density=if wet then 0.77 else 0.4}):Play()
	tween:Create(lighting,transition,{Brightness=if night or weather=="Eclipse" then 1 elseif wet then 1.6 else 2.7,
		ColorShift_Top=if dusk then Color3.fromHex("FF9761") else Color3.fromHex("C9DCF0")}):Play()
	tween
		:Create(effect, TweenInfo.new(0.7), { TintColor = tint, Saturation = -stress * 0.8, Contrast = stress * 0.2 })
		:Play()
end
workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	update()
	if player:GetAttribute("Playing") then
		Audio.play("Select",if workspace:GetAttribute("Phase")=="Noche" then 0.55 else 1.25)
	end
end)
player:GetAttributeChangedSignal("Playing"):Connect(update)
for _,key in {"Biome"} do player:GetAttributeChangedSignal(key):Connect(update) end
for _,key in {"Weather","Hostility"} do workspace:GetAttributeChangedSignal(key):Connect(update) end
local function canopy()
	local stage = Events.stage(if player:GetAttribute("Playing") then workspace:GetAttribute("Hostility") or 0 else 0)
	workspace.Terrain:SetMaterialColor(Enum.Material.LeafyGrass,Color3.fromHex("773F91"))
	workspace.Terrain:SetMaterialColor(Enum.Material.Grass,Color3.fromHex("66994E"):Lerp(Color3.fromHex("735187"),stage/4))
end
workspace:GetAttributeChangedSignal("Hostility"):Connect(canopy)
player:GetAttributeChangedSignal("Playing"):Connect(canopy)
canopy()
local previous = 0
player:GetAttributeChangedSignal("Cordura"):Connect(function()
	local band = math.floor((player:GetAttribute("Cordura") or 100)/5)
	if band~=previous then previous=band update() end
end)
player:GetAttributeChangedSignal("Aviso"):Connect(function()
	local text=player:GetAttribute("Aviso") or ""
	if string.sub(text,1,10)=="Construido" then Audio.play("Craft",0.77) end
end)
player:GetAttributeChangedSignal("Crafted"):Connect(function()
	if player:GetAttribute("Crafted") then Audio.play("Craft",1.2) end
end)
update()
