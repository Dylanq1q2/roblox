--!strict
local Island = { size = 16, radius = 326, extent = 448 }
export type Tile = { x: number, z: number, biome: string, item: string?, angle: number, height: number }
local function ramp(v: number): number
	local x = math.clamp(v, 0, 1)
	return x*x*(3-2*x)
end
local function length(x: number, z: number): number
	return math.sqrt(x*x+z*z)
end
function Island.river(seed: number, x: number): number
	return 112 + 19 * math.sin(x/47 + seed%19)
end
function Island.coast(seed: number, x: number, z: number): number
	local a = math.atan2(z,x)
	return Island.radius + 22*math.sin(3*a+seed%31) + 15*math.cos(7*a-seed%17)
		+ 10*math.noise(x/60,z/60,seed%251+0.5) - length(x,z)
end

-- Heights and coordinates are in studs. The waterline is always zero.
function Island.sample(seed: number, x: number, z: number): (number, string)
	local d = length(x,z)
	if d < 48 then return 12, "Bosque tropical" end
	local depth = Island.coast(seed,x,z)
	local key = seed%251 + 0.37
	local noise = math.noise(x/68,z/68,key)
	local ridge = math.noise(x/26,z/26,key)
	if depth < 0 then
		local islet = math.min(length(x+360,z-214)-41,length(x-362,z+210)-45,length(x+206,z+357)-32)
		return math.max(-22,depth*0.36,-islet*0.52+noise*5), "Playa"
	end
	local vent = length(x,z+200)
	local peak = length(x+180,z)
	local lake = length(x-102,z-112)
	local creek = math.abs(z-Island.river(seed,x))
	local jungle = 18 + noise*23 + ridge*6
	local hill = math.max(0,94-peak*0.82+noise*16)
	local cone = math.max(0,132-vent*0.92+ridge*5) - math.max(0,28-vent)*1.45
	local height = math.max(jungle,hill,cone)
	local biome = "Bosque tropical"
	if vent < 122 then biome = "Volcán"
	elseif peak < 106 then biome = "Montañas"
	elseif length(x-172,z+89)<86 then biome = "Bosque corrupto"
	elseif length(x+103,z-159)<70 then
		biome = "Ruinas ancestrales"
		height = 18 + (height-18)*ramp((length(x+103,z-159)-35)/35)
	elseif length(x-143,z-121)<97 then
		biome = "Pantano"
		height = math.min(height,5+noise*8)
	end
	-- A branching trail and an east-facing gallery give a gentle approach to the ridge.
	local path = math.min(math.abs(x-10*math.sin(z/28)), math.abs(z-9*math.sin(x/35)))
	if x < -85 and x > -143 and math.abs(z)<18 then path = 0 end
	local trail = ramp((path-4)/18)
	if peak > 58 and vent > 86 then
		local weight = trail + (1-trail)*(1-ramp(math.min(peak-58,vent-86)/22))
		height = 12+(height-12)*weight
	end
	if x >= -124 and x <= -65 and math.abs(z)<14 then height = 12 end
	height = 12+(height-12)*ramp((d-48)/44)
	if depth < 46 then biome = "Playa" end
	height = math.min(height,depth*(if x < -215 then 0.88 else 0.32)+math.max(0,depth-38)*0.95)
	local channel = math.min(lake-37,if x >= 102 then creek-10 else 999)
	if channel < 22 then height = math.min(height,-7 + math.max(0,channel)*0.8) end
	return math.max(-12,height),biome
end
function Island.cavity(x: number, y: number, z: number): boolean
	if x < -209 or x > -112 or y < 12 then return false end
	local span = if x < -164 then 19 else 11
	return (z/span)^2 + ((y-14)/span)^2 < 1
end
function Island.zone(seed: number,x: number,y: number,z: number): string
	if Island.cavity(x,y,z) and x < -124 then return "Cuevas" end
	local _, biome = Island.sample(seed,x,z)
	return biome
end
local loot: { [string]: {string} } = {
	Playa = {"Coco","Piedra","Hoja de palma","Perla","Sal","Coco"},
	["Bosque tropical"] = {"Madera","Fibra","Mango","Baya","Corteza","Resina","Semillas","Plátano","Madera"},
	Pantano = {"Hongo","Arcilla","Cristal","Junco","Hierba","Agua turbia"},
	["Montañas"] = {"Piedra","Cristal","Hierro","Cobre"},
	["Volcán"] = {"Obsidiana","Cristal","Carbón"},
	["Bosque corrupto"] = {"Resina","Hongo","Esencia"},
	["Ruinas ancestrales"] = {"Corteza","Piedra","Reliquia"},
}
local starter: {[number]: string} = {
	[-202]="Fibra", [-201]="Fibra", [-200]="Madera", [-199]="Coco", [-198]="Mango",
	[198]="Piedra",[199]="Madera",[200]="Madera",[201]="Hoja de palma",[202]="Coco",
	[-102]="Corteza",[102]="Baya",[-98]="Resina",[98]="Arcilla",[2]="Hongo",
}
function Island.generate(seed: number): {Tile}
	assert(seed%1==0 and seed>=1 and seed<2147483647)
	local state = seed
	local function roll(): number
		state = state * 48271 % 2147483647
		return state / 2147483647
	end
	local tiles: {Tile} = {}
	for x = -24,24 do
		for z = -24,24 do
			local px,pz = x*Island.size,z*Island.size
			if Island.coast(seed,px,pz) <= 0 then continue end
			local height,biome = Island.sample(seed,px,pz)
			local item = starter[x*100+z]
			if not item and height > 2 and length(px,pz)>52 and roll() < 0.27 then
				local pool = loot[biome]
				item = pool[math.floor(roll()*#pool)+1]
			end
			table.insert(tiles,{x=x,z=z,height=height,biome=biome,item=item,angle=roll()*6.28})
		end
	end
	-- Reserve one accessible candidate per regional material before random surplus.
	local indices: {[string]:number} = {}
	for _,tile in tiles do
		local pool = loot[tile.biome]
		local nextIndex = (indices[tile.biome] or 0)+1
		if tile.height>3 and pool[nextIndex] and math.max(math.abs(tile.x),math.abs(tile.z))>3 then
			tile.item = pool[nextIndex]
			indices[tile.biome] = nextIndex
		end
	end
	return tiles
end
return Island
