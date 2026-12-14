--!strict
local Island = require(game:GetService("ReplicatedStorage").Shared.Island)
local terrain = workspace.Terrain
local E = Island.extent
local Landscape = {}
local materials: {[string]: Enum.Material} = {
	Playa = Enum.Material.Sand, Pantano = Enum.Material.Mud, ["Montañas"] = Enum.Material.Rock,
	["Volcán"] = Enum.Material.Basalt, ["Bosque corrupto"] = Enum.Material.LeafyGrass,
	["Ruinas ancestrales"] = Enum.Material.Ground,
}
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = {terrain}
filter.IgnoreWater = true
function Landscape.floor(x: number,z: number,top: number?): Vector3?
	local hit = workspace:Raycast(Vector3.new(x,top or 160,z),Vector3.new(0,-200,0),filter)
	return if hit then hit.Position else nil
end
local function region(seed: number, ox: number, oz: number)
	local size = 32
	local bottom = -32
	local columns = {}
	local highest = 4
	for i = 1,size do
		local row = {}
		for k = 1,size do
			local x,z = ox+i*4-2, oz+k*4-2
			local h,b = Island.sample(seed,x,z)
			highest = math.max(highest,math.ceil(h/4)*4)
			local material = materials[b] or Enum.Material.Grass
			if b == "Bosque tropical" and math.min(math.abs(x-10*math.sin(z/28)),math.abs(z-9*math.sin(x/35)))<4 then
				material = Enum.Material.Ground
			end
			if x*x+(z+200)^2 < 400 then material = Enum.Material.CrackedLava end
			row[k] = { h=h, material=material }
		end
		columns[i] = row
	end
	local mats, density = {}, {}
	for i = 1,size do
		local planes, values = {}, {}
		for j = 1,(highest-bottom)/4 do
			local y = bottom+(j-1)*4
			local row, levels = {}, {}
			for k = 1,size do
				local col = columns[i][k]
				local fill = math.clamp((col.h-y)/4,0,1)
				if ox <= -112 and Island.cavity(ox+i*4-2,y+2,oz+k*4-2) then fill = 0 end
				if y < 0 and fill < 0.5 then
					row[k],levels[k] = Enum.Material.Water,1
				else
					row[k],levels[k] = if fill > 0 then col.material else Enum.Material.Air,fill
				end
			end
			planes[j],values[j] = row,levels
		end
		mats[i],density[i] = planes,values
	end
	terrain:WriteVoxels(Region3.new(Vector3.new(ox,bottom,oz),Vector3.new(ox+128,highest,oz+128)),4,mats,density)
end
function Landscape.generate(seed: number)
	terrain.WaterColor = Color3.fromRGB(20,178,180)
	terrain.WaterTransparency = 0.38
	terrain.WaterWaveSize = 0.16
	local start = os.clock()
	local n = 0
	for x = -E,E-1,128 do
		for z = -E,E-1,128 do
			region(seed,x,z)
			n += 1
			workspace:SetAttribute("MapProgress",math.floor(90*n/49))
			task.wait()
		end
	end
	workspace:SetAttribute("TerrainMs", math.floor(1000*(os.clock()-start)))
end
function Landscape.clear()
	terrain:FillBlock(CFrame.new(0,64,0), Vector3.new(2*E,192,2*E), Enum.Material.Air)
	workspace:SetAttribute("MapProgress",0)
end
return Landscape
