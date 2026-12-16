--!strict
local S = {}
local v,cf,rot,hex = Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local wood,planks,leaf,neon = Enum.Material.Wood,Enum.Material.WoodPlanks,Enum.Material.Grass,Enum.Material.Neon
local function part(parent: Instance,name: string,c: CFrame,size: Vector3,color: string,material: Enum.Material,solid: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored,p.CanCollide,p.CanTouch = true,solid==true,false
	p.Name,p.Size,p.CFrame = name,size,c
	p.Color,p.Material = hex(color),material
	p.Parent = parent
	return p
end
local function oval(node: Part)
	local mesh=Instance.new("SpecialMesh")
	mesh.MeshType=Enum.MeshType.Sphere
	mesh.Parent=node
end
local function pole(parent: Instance,a: Vector3,b: Vector3,w: number,color: string): Part
	local p = part(parent,"Tronco",cf((a+b)/2,b)*rot(0,math.pi/2,0),v((a-b).Magnitude,w,w),color,wood)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function lantern(parent: Instance,base: CFrame)
	local lamp = part(parent,"Farol",base,v(0.75,1,0.75),"E99D51",neon)
	for _,side in {-1,1} do
		part(parent,"Bronce",base*cf(0,side*0.58,0),v(1.12,0.2,1.12),"41312C",Enum.Material.Metal)
	end
	local light = Instance.new("PointLight",lamp)
	light.Range,light.Color,light.Brightness = 12,hex("FFAA54"),0.85
end

-- The same leaf compass marks the harbor, the chart table and the extraction beacon.
function S.compass(parent: Instance,base: CFrame,radius: number)
	local dial = part(parent,"Brújula",base*rot(0,math.pi/2,0),v(0.12,2,2)*radius,"103D3D",wood)
	dial.Shape = Enum.PartType.Cylinder
	local rim = part(dial,"Aro",base*cf(0,0,-0.05*radius)*rot(0,math.pi/2,0),v(0.1,2.14,2.14)*radius,"D29652",Enum.Material.Metal)
	rim.Shape = Enum.PartType.Cylinder
	for i=0,3 do
		local petal = base*rot(0,0,i*math.pi/2)*cf(0,0.49*radius,0.09*radius)*rot(0,0,-0.36)
		oval(part(dial,"Hoja",petal,v(0.34,0.76,0.12)*radius,if i==0 then "FFD17B" else "53DEAD",Enum.Material.SmoothPlastic))
	end
	for _,node in dial:GetDescendants() do
		if node:IsA("BasePart") then node.CanQuery = false end
	end
	dial.CanQuery = false
end
function S.tree(parent: Instance,base: CFrame,item: string,corrupt: boolean): Part
	local palm = item=="Coco"
	local size = 0.8+0.33*math.abs(base.LookVector.X)
	local height = (if palm then 14 else 19)*size
	local bend = if palm or corrupt then 3.2 else 1.2
	local mid,top = base*cf(bend,height*0.52,0),base*cf(bend*0.6,height,0)
	local trunk = pole(parent,(base*cf(0,-0.6,0)).Position,mid.Position,2.1*size,if corrupt then "422C54" else "835232")
	trunk.Name = item
	pole(trunk,mid.Position,top.Position,1.55*size,"976342")
	if corrupt and not palm then
		for _,side in {-1,1} do
			local eye = mid*cf(side*0.49,-0.36,0.9*size)*rot(0,0,side*0.3)
			oval(part(trunk,"Mirada",eye,v(0.67,0.24,0.26),"53DBB9",neon))
		end
	end
	for i=1,6 do
		local c = top*rot(0,i*math.pi/3,0)
		local color = if corrupt then (if i%2==0 then "8B4BA8" else "613C83") elseif i%2==0 then "499753" else "1E7459"
		if palm then
			local blade = part(trunk,"Fronda",c*cf(3,0,0)*rot(0,0,0.14),v(6,0.65,2.5)*size,color,leaf)
			oval(blade)
			oval(part(trunk,"Punta",c*cf(6,-1.1,0)*rot(0,0,-0.73),v(5,0.42,1.7)*size,color,leaf))
		else
			local crown = part(trunk,"Copa",c*cf(i%3+1,i%3*1.6,0),v(9,6,8)*size,color,leaf)
			oval(crown)
			if i==3 then pole(trunk,(c*cf(3,-1,0)).Position,(c*cf(3,-8,0)).Position,0.18,"417238") end
		end
		if item~="Madera" and i%2==0 then
			part(trunk,item,c*cf(1.1,if palm then -1 else -3,0),v(1.3,1.6,1.3),if palm then "91502D" else "FFA134",wood).Shape = Enum.PartType.Ball
		end
	end
	return trunk
end

function S.boat(parent: Instance,base: CFrame)
	local boat = Instance.new("Model",parent)
	boat.Name = "Velero del alba"
	boat.WorldPivot = base
	for i=-2,2 do
		local row = base*cf(0,0.6+math.abs(i)*0.43,i*1.6)*rot(-i*0.18,0,0)
		part(boat,"Casco",row,v(23-math.abs(i)*2,1.3,2),if i%2==0 then "664033" else "A7653D",planks,true)
	end
	pole(boat,base.Position,(base*cf(0,19,0)).Position,0.58,"71462D")
	for _,side in {-1,1} do
		local sail = Instance.new("WedgePart")
		sail.Anchored,sail.CanCollide,sail.Material = true,false,Enum.Material.SmoothPlastic
		sail.Size = v(0.3,if side==1 then 14 else 10,8)
		sail.CFrame = base*cf(4*side,if side==1 then 11 else 9,0)*rot(0,-side*math.pi/2,0)
		sail.Color = hex(if side==1 then "FFE8AF" else "E4573F")
		sail.Parent = boat
	end
	lantern(boat,base*cf(-8,3,0))
end
local function headland(harbor: Model,side: number)
	-- Kept outside the procedurally generated terrain (z <= 448).
	local base = cf(side*66,0,486)
	for i=-2,2 do
		local h = (if side==1 then 32 else 23) - 7*math.abs(i) + 3*math.sin(4*i)
		local ledge = base*cf(i*18,0,i*i*3)*rot(0,i*0.65,0)
		part(harbor,"Basalto",ledge*cf(0,h/2-2,0),v(24,h+4,23),"34585A",Enum.Material.Slate)
		part(harbor,"Musgo",ledge*cf(0,h,0),v(25,2.4,24),"327454",leaf)
		for j=-1,1 do
			local crown = ledge*cf(j*7,h+2+j%2,3*math.cos(j*2))
			oval(part(harbor,"Dosel",crown,v(16,9,15),if j==0 then "3E905E" else "215F50",leaf))
		end
	end
	if side == 1 then
		for j=-1,1 do
			local fall = base*cf(j*2,15,12)
			local stream = part(harbor,"Cascada",fall,v(2.1,31,1.4),if j==0 then "8CE4D7" else "5CBDBB",Enum.Material.SmoothPlastic)
			stream.Transparency = 0.13
			oval(part(harbor,"Espuma",fall*cf(j*1.7,-14,2),v(9,3,7),"C8F6E2",Enum.Material.SmoothPlastic))
		end
	else
		S.tree(harbor,base*cf(-4,25,0),"Coco",false)
	end
end

local function arch(harbor: Model)
	local base = cf(0,12.4,549)
	local sign = part(harbor,"Pórtico",base,v(21,3.55,1.2),"104442",planks)
	for _,side in {-1,1} do
		local x = side*9.5
		local post = base*cf(x,0,-0.8)
		pole(harbor,post.Position-v(0,12,0),post.Position+v(0,3,0),1.3,"69432B")
		for _,y in {-8.6,-3.3,2.5} do
			part(harbor,"Abrazo",post*cf(0,y,0),v(1.6,0.48,1.6),"DB994C",Enum.Material.Metal)
		end
		lantern(harbor,post*cf(0,3.6,0))
		part(harbor,"Filete",base*cf(0,side*1.75,0),v(21.5,0.2,1.35),"E0AB64",wood)
		part(harbor,"Riostra",post*cf(-side*1.55,-3,0)*rot(0,0,side*0.73),v(0.65,5,0.72),"885134",wood)
		local a,b = post.Position+v(0,2,0),v(side*21,10,554)
		pole(harbor,a,b,0.09,"915633")
		pole(harbor,b-v(0,10,0),b+v(0,0.8,0),0.44,"6F422C")
		for i=1,5 do
			local pos = a:Lerp(b,i/6)
			local cloth = cf(pos)*rot(0,-side*0.46,-side*0.33)*cf(0,-1.05,0)
			part(harbor,"Banderín",cloth,v(1.52,2.12,0.08),({"CB563D","FFBD60","1D9E85","FFE5AB","CB563D"})[i],Enum.Material.SmoothPlastic)
		end
	end
	local face = Instance.new("SurfaceGui",sign)
	face.Face = Enum.NormalId.Back
	face.CanvasSize = Vector2.new(960,160)
	face.LightInfluence = 0
	local text = Instance.new("TextLabel",face)
	text.Size,text.BackgroundTransparency = UDim2.fromScale(1,1),1
	text.Text,text.TextSize,text.Font,text.TextColor3 = "PUERTO DEL ALBA",83,Enum.Font.GothamBlack,hex("FFF0BF")
	S.compass(harbor,base*cf(0,2.65,0.84),1.65)
end

function S.harbor(): Model
	local harbor = Instance.new("Model",workspace)
	harbor.Name = "Puerto del Alba"
	local base = cf(0,2.5,568)
	harbor.WorldPivot = base
	workspace.Terrain.WaterColor = hex("21B4B5")
	workspace.Terrain.WaterTransparency = 0.36
	workspace.Terrain.WaterWaveSize = 0.16
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 17.4
	lighting.OutdoorAmbient = hex("9097A5")
	lighting.ColorShift_Top = hex("331B0B")
	lighting.FogColor = hex("B9D7D2")
	lighting.FogEnd = 900
	arch(harbor)
	-- Two jade eyes, visible through the gate before the first expedition.
	local sentinel = cf(0,4,464)
	part(harbor,"Vigía",sentinel,v(14,11,9),"213A43",Enum.Material.Slate)
	oval(part(harbor,"Copa",sentinel*cf(0,6,0),v(19,5,14),"216051",leaf))
	for _,side in {-1,1} do
		part(harbor,"Mirada",sentinel*cf(side*2.9,1,4.6)*rot(0,0,side*0.28),v(3,0.72,0.25),"44DFB0",neon)
		part(harbor,"Risco",sentinel*cf(side*8,-2,0)*rot(0,0,-side*0.4),v(7,8,7),"36545A",Enum.Material.Slate)
		oval(part(harbor,"Dosel",sentinel*cf(side*6,5,0),v(10,5,8),"33795D",leaf))
		headland(harbor,side)
		local market = base*cf(side*31,0,0)
		part(harbor,"Plaza",market*cf(0,-0.6,0),v(22,1.2,42),"BB814E",planks,true)
		part(harbor,"Pasarela",base*cf(side*14,-0.5,-35),v(10,1,29),"A5683C",planks,true)
		for _,z in {-46,-26,-8,15} do
			local c = base*cf(side*18,0,z)
			pole(harbor,c.Position-v(0,5,0),c.Position+v(0,6,0),1.2,"743E2D")
			lantern(harbor,c*cf(0,6.6,0))
		end
		S.boat(harbor,base*cf(side*29,-2.5,-41)*rot(0,side*0.56,0))
		local planter = base*cf(side*13,0,-11)
		part(harbor,"Jardinera",planter,v(5,2.5,5),"77482F",planks,true)
		part(harbor,"Borde",planter*cf(0,1.2,0),v(5.3,0.35,5.3),"C48A52",wood)
		S.tree(harbor,planter*cf(0,1,0)*rot(0,if side==1 then 2.45 else 0.68,0),"Coco",false)
		for i=1,8 do
			local c = planter*rot(0,i*math.pi/4,0)*cf(1.7,1.8,0)*rot(0,0,0.6)
			oval(part(harbor,"Bromelia",c,v(3.2,0.46,1.1),if i%3==0 then "E87845" else "3A9567",leaf))
		end
		for _,z in {-16,16} do
			local c = market*cf(2*side,0,z)
			part(harbor,"Jardinera",c,v(6,2,6),"D5AC68",Enum.Material.Sand,true)
			S.tree(harbor,c*rot(0,z*0.1,0),"Coco",false)
		end
		for _,x in {-7,7} do
			for _,z in {-5,5} do
				local foot = (market*cf(x,0,z)).Position
				pole(harbor,foot,foot+v(0,10,0),0.7,"764326")
			end
		end
		for i=-4,4 do
			local cloth = if i%2==0 then "FFF1C9" elseif side==1 then "D44934" else "137D85"
			for _,s in {-1,1} do
				part(harbor,"Toldo",market*cf(i*2,10,s*3.4)*rot(s*0.35,0,0),v(2,0.45,7.5),cloth,Enum.Material.SmoothPlastic)
			end
		end
		part(harbor,"Mostrador",market*cf(-side*5,1.6,0),v(3,3.2,10),"A3653D",planks,true)
		for j=-1,1 do
			local c = market*cf(-side*5,4,j*3)
			local keg = part(harbor,"Barril",c*rot(0,0,math.pi/2),v(1.8,2,2),"75412D",wood)
			keg.Shape = Enum.PartType.Cylinder
			for i=1,3 do
				part(harbor,"Fruta",c*cf(i*0.5-1,1.1,i%2*0.6-0.3),v(1,1,1),({"FFC83F","C83946","81BF53"})[j+2],leaf).Shape=Enum.PartType.Ball
			end
		end
	end
	part(harbor,"Camino",base*cf(0,0.028,-7),v(6,0.05,26),"1C5854",Enum.Material.SmoothPlastic)
	for _,side in {-1,1} do
		part(harbor,"Orla",base*cf(2.8*side,0.06,-7),v(0.1,0.05,26),"F3BF73",Enum.Material.SmoothPlastic)
	end
	S.compass(harbor,base*cf(0,0.12,-4)*rot(-math.pi/2,0,0),1.75)
	return harbor
end
return S
