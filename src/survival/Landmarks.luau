--!strict
local Zones = require(game:GetService("ReplicatedStorage").Shared.Zones)
local Landscape = require(script.Parent.Landscape)
local Inventory = require(script.Parent.Inventory)
local v,cf,hex = Vector3.new,CFrame.new,Color3.fromHex

local function interact(part: BasePart, title: string, callback: (Player,ProximityPrompt)->())
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = title
	prompt.MaxActivationDistance = 11
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	local nextUse = 0
	prompt.Triggered:Connect(function(p)
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if not prompt.Enabled or not part:IsDescendantOf(workspace) or not p:GetAttribute("Playing")
			or not h or h.Health <= 0 or not h.RootPart or os.clock()<nextUse
			or not ((h.RootPart.Position-part.Position).Magnitude<=11) then return end
		nextUse = os.clock()+0.45
		callback(p,prompt)
	end)
end

return function(world: Folder)
	local scenes = Instance.new("Folder",world)
	scenes.Name = "Hitos"
	local function piece(name: string, at: CFrame, size: Vector3, color: string, material: Enum.Material, solid: boolean): Part
		local part = Instance.new("Part")
		part.Name,part.Size,part.CFrame = name,size,at
		part.Material,part.Color = material,hex(color)
		part.Anchored,part.CanCollide,part.CanTouch = true,solid,false
		part.Parent = scenes
		return part
	end
	local function light(part: Part, reach: number)
		local lamp = Instance.new("PointLight",part)
		lamp.Color,lamp.Range,lamp.Brightness = part.Color,reach,1.8
	end
	local rock,glow,wood = Enum.Material.Slate,Enum.Material.Neon,Enum.Material.WoodPlanks
	local function cache(at: Vector3, reward: string)
		local box = piece("Alijo",cf(at+v(0,1,0)),v(4,2,2.6),"794229",wood,true)
		local lid = piece("Sello",box.CFrame*cf(0,1,0),v(4.2,0.35,2.8),"FFC75E",Enum.Material.Metal,false)
		interact(box,"Abrir alijo",function(player,prompt)
			if not Inventory.trade(player,{},reward) then player:SetAttribute("Aviso","Mochila llena") return end
			prompt.Enabled = false
			player:SetAttribute("Aviso","+ "..reward)
			lid.CFrame *= cf(0,1,1)*CFrame.Angles(1.2,0,0)
		end)
	end
	local center = Landscape.floor(-103,159)
	if center then
		local runes: {Part} = {}
		local step = 0
		for i,number in {2,1,3} do
			local base = cf(center+v((i-2)*12,0,0))
			for j=0,2 do
				piece("Grada",base*cf(0,0.5+j,0),v(10-2*j,1,10-2*j),"536861",rock,true)
			end
			piece("Monolito",base*cf(0,8,0),v(4,10,3),"395253",rock,true)
			local rune = piece("Glifo",base*cf(0,6,-1.7),v(2.6,2.6,0.5),"F4AB53",glow,false)
			runes[number] = rune
			for n=1,number do
				piece("Marca",rune.CFrame*cf((n-(number+1)/2)*0.66,0,-0.32),v(0.3,1.6,0.2),"182A37",rock,false)
			end
			interact(rune,"Pulsar "..string.rep("I",number),function(p)
				if step==3 then return end
				step = Zones.rune(step,number)
				for k,r in runes do r.Color = hex(if k<=step then "52FFE0" else "F4AB53") end
				workspace:SetAttribute("Hostility",math.clamp(workspace:GetAttribute("Hostility")+(if step==3 then -24 elseif step==0 then 5 else 0),0,100))
				if step==3 then
					cache(center+v(0,0,-12),"Cristal")
					workspace:SetAttribute("Sanctuary",true)
					light(rune,22)
				end
				p:SetAttribute("Aviso","Santuario · "..step.."/3")
			end)
		end
		piece("Dintel",cf(center+v(0,14,0)),v(31,2,5),"556758",rock,true)
	end
	local chamber = Landscape.floor(-183,0,20)
	if chamber then
		cache(chamber,"Cristal")
		for i=1,8 do
			local a = i*math.pi/4
			local pt = Landscape.floor(-185+math.cos(a)*12,math.sin(a)*11,20)
			if pt then
				local crystal = piece("Geoda",cf(pt+v(0,2,0))*CFrame.Angles(0,a,0.36),v(2,7,2),"5DF1FE",glow,false)
				if i%3==0 then light(crystal,16) end
			end
		end
	end
	local vent = Landscape.floor(0,-200)
	if vent then
		local lava = piece("Caldera",cf(vent+v(0,1,0))*CFrame.Angles(0,0,math.pi/2),v(3,31,31),"FF6727",glow,false)
		lava.Shape = Enum.PartType.Cylinder
		light(lava,48)
		local smoke = Instance.new("Smoke",lava)
		smoke.Size,smoke.RiseVelocity,smoke.Opacity = 25,15,0.52
		smoke.Color = hex("503748")
	end
	for _,x in {-1,1} do
		local shore = Landscape.floor(x*316,0)
		if shore and shore.Y>0 then cache(shore,"Vendaje") end
	end
	-- A spring feeds the lake at its western edge.
	for i=-2,2 do
		local z = 112+i*5
		local ledge = Landscape.floor(61,z)
		if ledge then
			local h = 21-math.abs(i)*3
			piece("Risco",cf(61,h/2-3,z),v(10,h+6,6),"526575",rock,true)
			if math.abs(i)<=1 then
				local fall = piece("Salto",cf(67,h/2-1,z),v(2,h+2,5),"76EAE8",Enum.Material.Glass,false)
				fall.Transparency = 0.32
				local spray = Instance.new("Smoke",piece("Espuma",cf(67,0,z),v(4,0.6,6),"E4FFFC",glow,false))
				spray.Size,spray.RiseVelocity,spray.Opacity = 4,3,0.18
			end
		end
	end
end
