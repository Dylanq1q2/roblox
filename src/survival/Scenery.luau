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
	local lamp = part(parent,"Farol",base,v(1,1.6,1),"FFB951",neon)
	part(parent,"Bronce",base*cf(0,0.9,0),v(1.4,0.25,1.4),"383647",Enum.Material.Metal)
	local light = Instance.new("PointLight",lamp)
	light.Range,light.Color,light.Brightness = 18,hex("FFAA54"),1.4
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
		sail.Anchored,sail.CanCollide,sail.Material = true,false,Enum.Material.Fabric
		sail.Size = v(0.3,if side==1 then 14 else 10,8)
		sail.CFrame = base*cf(4*side,if side==1 then 11 else 9,0)*rot(0,-side*math.pi/2,0)
		sail.Color = hex(if side==1 then "FFE8AF" else "E4573F")
		sail.Parent = boat
	end
	lantern(boat,base*cf(-8,3,0))
end
function S.harbor()
	local harbor = Instance.new("Model",workspace)
	harbor.Name = "Puerto del Alba"
	local base = cf(0,2.5,568)
	harbor.WorldPivot = base
	workspace.Terrain.WaterColor = hex("21B4B5")
	for _,side in {-1,1} do
		local market = base*cf(side*31,0,0)
		part(harbor,"Plaza",market*cf(0,-0.6,0),v(22,1.2,42),"BB814E",planks,true)
		part(harbor,"Pasarela",base*cf(side*14,-0.5,-35),v(10,1,29),"A5683C",planks,true)
		for _,z in {-46,-26,-8,15} do
			local c = base*cf(side*18,0,z)
			pole(harbor,c.Position-v(0,5,0),c.Position+v(0,6,0),1.2,"743E2D")
			lantern(harbor,c*cf(0,6.6,0))
		end
		S.boat(harbor,base*cf(side*25,-2.5,-39)*rot(0,side*1.45,0))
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
				part(harbor,"Toldo",market*cf(i*2,10,s*3.4)*rot(s*0.35,0,0),v(2,0.45,7.5),cloth,Enum.Material.Fabric)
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
	for _,x in {-8,8} do
		pole(harbor,v(x,0,552),v(x,16,552),1.6,"804931")
	end
	local sign = part(harbor,"Pórtico",cf(0,12,552),v(21,4,1),"173C48",planks)
	local face = Instance.new("SurfaceGui",sign)
	face.Face = Enum.NormalId.Back
	face.CanvasSize = Vector2.new(840,160)
	local text = Instance.new("TextLabel",face)
	text.Size,text.BackgroundTransparency = UDim2.fromScale(1,1),1
	text.Text,text.TextSize,text.Font,text.TextColor3 = "PUERTO DEL ALBA",76,Enum.Font.GothamBlack,hex("FFE6A1")
end
return S
