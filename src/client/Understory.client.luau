--!strict
-- Non-interactive detail is drawn only around the local explorer.
local player = game:GetService("Players").LocalPlayer
local sunset = Instance.new("ColorCorrectionEffect")
sunset.Name = "LuzDelAlba"
sunset.Saturation = 0.09
sunset.TintColor = Color3.fromHex("FFF5E9")
sunset.Parent = game:GetService("Lighting")
local function updatePortLight()
	sunset.Enabled = workspace:GetAttribute("Phase") == "Puerto" and not workspace:GetAttribute("ReservedRound")
end
workspace:GetAttributeChangedSignal("Phase"):Connect(updatePortLight)
workspace:GetAttributeChangedSignal("ReservedRound"):Connect(updatePortLight)
updatePortLight()
local Style = require(script.Parent.Style)
local Events = require(game:GetService("ReplicatedStorage").Shared.Events)
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = {workspace.Terrain}

local scene = Instance.new("Folder")
scene.Name = "Sotobosque"
local function detail(size: Vector3): Part
	local part = Instance.new("Part")
	part.Size,part.Anchored,part.CastShadow = size,true,false
	part.CanCollide,part.CanQuery,part.CanTouch = false,false,false
	part.Material = Enum.Material.Grass
	part.Parent = scene
	return part
end

local function emitter(size: Vector3,texture: string): (Part,ParticleEmitter)
	local box = detail(size)
	box.Transparency = 1
	local fx = Instance.new("ParticleEmitter")
	fx.Enabled = false
	fx.Texture = "rbxasset://textures/particles/"..texture
	fx.EmissionDirection = Enum.NormalId.Bottom
	fx.Parent = box
	return box,fx
end
local ceiling,rain = emitter(Vector3.new(46,1,46),"SquareParticle.png")
rain.Lifetime = NumberRange.new(0.55)
rain.Speed = NumberRange.new(55,61)
rain.Size = NumberSequence.new(0.11)
rain.Squash = NumberSequence.new(-1.7)
rain.Orientation = Enum.ParticleOrientation.VelocityParallel
rain.Transparency = NumberSequence.new(0.5)
rain.Color = ColorSequence.new(Color3.fromHex("BDE7FF"))
local mist,flies = emitter(Vector3.new(70,7,70),"sparkles_main.dds")
flies.Speed,flies.Lifetime = NumberRange.new(0.3,1),NumberRange.new(2,4)
flies.SpreadAngle = Vector2.new(180,180)
flies.LightEmission = 1
flies.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.4,0.12),NumberSequenceKeypoint.new(1,1)})
flies.Size = NumberSequence.new(0.55)
flies.Color = ColorSequence.new(Color3.fromHex("FFF499"))

local pool: {Part} = {}
local used = 0
local function blade(cf: CFrame,size: Vector3,color: string)
	used += 1
	local part = pool[used]
	if not part then
		part = detail(size)
		Instance.new("SpecialMesh",part).MeshType = Enum.MeshType.Sphere
		pool[used] = part
	end
	part.Size,part.CFrame,part.Color = size,cf,Color3.fromHex(color)
	part.Parent = scene
end
local function populate(x: number,z: number,level: number)
	used = 0
	local radius = level - 1
	local seed = workspace:GetAttribute("IslandSeed") or 0
	if radius>0 then
		for i=x-radius,x+radius do
			for j=z-radius,z+radius do
				local rng = Random.new(seed+i*1009+j*73)
				for _=1,2 do
					local px,pz = i*16+rng:NextNumber(-8,8),j*16+rng:NextNumber(-8,8)
					local hit = workspace:Raycast(Vector3.new(px,160,pz),Vector3.new(0,-160,0),filter)
					if not hit or hit.Normal.Y<0.7 then continue end
					local dark = hit.Material==Enum.Material.LeafyGrass
					if not dark and hit.Material~=Enum.Material.Grass and hit.Material~=Enum.Material.Mud then continue end
					local base = CFrame.new(hit.Position)*CFrame.Angles(0,rng:NextNumber(0,6.28),0)
					local h = rng:NextNumber(0.6,1.3)
					for k=1,3 do
						local pose = base*CFrame.Angles(0,k*2.094,0)*CFrame.Angles(0,0,0.9)*CFrame.new(0,h*0.76,0)
						blade(pose,Vector3.new(0.2,h*2,0.64),if dark then "944DB5" elseif k==1 then "ADD455" else "50954C")
					end
					if rng:NextNumber()<0.45 then
						blade(base*CFrame.new(0,h*0.83,0),Vector3.new(0.51,0.52,0.51),if dark then "FF82F2" else "FFAC31")
					end
				end
			end
		end
	end
	for i=used+1,#pool do pool[i].Parent = nil end
end

local lastX,lastZ,lastLevel = 0,0,0
while task.wait(0.32) do
	local character = player.Character
	local level = Style.quality
	if not player:GetAttribute("Playing") or not character then
		if scene.Parent then
			rain:Clear()
			flies:Clear()
			scene.Parent = nil
			lastLevel = 0
		end
		continue
	end
	scene.Parent = workspace
	local pos = character:GetPivot().Position
	local x,z = math.round(pos.X/16),math.round(pos.Z/16)
	if x~=lastX or z~=lastZ or level~=lastLevel then
		populate(x,z,level)
		lastX,lastZ,lastLevel = x,z,level
	end
	ceiling.Position,mist.Position = pos+Vector3.yAxis*21,pos
	local weather = workspace:GetAttribute("Weather") or ""
	local wet = Events.wet(weather)
	rain.Rate = (if weather=="Tormenta" then 92 else 48)*level
	rain.Enabled = wet and player:GetAttribute("Biome")~="Cuevas" and not player:GetAttribute("Sheltered") and not Style.reduced
	flies.Rate = 4*level
	flies.Enabled = not wet and not Style.reduced and level>1 and workspace:GetAttribute("Phase")=="Noche"
end
