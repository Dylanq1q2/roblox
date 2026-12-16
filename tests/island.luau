--!strict
local Island = require("../src/shared/Island")
local Plans = require("../src/shared/Plans")
local landmarks = {
	{ -103, 159 },
	{ -183, 0 },
	{ 0, -200 },
	{ -316, 0 },
	{ 316, 0 },
	{ 61, 112 },
}
local previous = ""
for seed = 1, 100 do
	local tiles = Island.generate(seed)
	local copy = Island.generate(seed)
	assert(#tiles == #copy)
	local heights: {[number]: number} = {}
	local available: { [number]: boolean } = {}
	local biomes: { [string]: boolean } = {}
	local drops: { [string]: boolean } = {}
	local layout = {}
	for i, t in tiles do
		local c = copy[i]
		assert(t.x == c.x and t.z == c.z and t.item == c.item and t.biome == c.biome and t.angle == c.angle and t.height == c.height)
		local key = t.x * 100 + t.z
		assert(not available[key])
		heights[key] = t.height
		available[key] = true
		biomes[t.biome] = true
		if t.item then
			assert(math.max(math.abs(t.x), math.abs(t.z)) > 1)
			drops[t.item] = true
			table.insert(layout, tostring(key) .. t.item)
		end
	end
	assert(biomes.Playa and biomes.Pantano and biomes["Bosque tropical"])
	for _, name in { "Coco", "Piedra", "Hoja de palma", "Madera", "Fibra", "Mango", "Hongo", "Arcilla", "Cristal","Semillas","Hierro","Cobre","Carbón","Obsidiana","Reliquia","Junco","Esencia","Hierba","Perla","Agua turbia","Plátano","Sal" } do
		assert(drops[name], name .. " missing on " .. seed)
	end
	local signature = table.concat(layout, ",")
	assert(signature ~= previous)
	previous = signature
	assert(available[0] and #tiles > 1050)
	assert(biomes["Montañas"] and biomes["Volcán"] and biomes["Bosque corrupto"] and biomes["Ruinas ancestrales"])
	assert(Island.sample(seed,0,0)==12 and Island.sample(seed,24,0)==12)
	assert(Island.sample(seed,0,-175)>80 and Island.sample(seed,102,112)<0)
	assert(Island.zone(seed,-180,16,0)=="Cuevas")
	assert(Island.sample(seed,-360,214)>0)
	local queue = { 0 }
	available[0] = nil
	local index = 1
	while index <= #queue do
		for _, offset in { -100, 100, -1, 1 } do
			local key = queue[index] + offset
			if available[key] then
				available[key] = nil
				table.insert(queue, key)
			end
		end
		index += 1
	end
	assert(#queue == #tiles)
	local reached: {[number]: boolean} = {[0]=true}
	local land = {0}
	for step = 1,#tiles do
		local key = land[step]
		if not key then break end
		for _, offset in {-100,100,-1,1} do
			local nextKey = key+offset
			local h = heights[nextKey]
			if h and h>=1 and math.abs(h-heights[key])<=12 and not reached[nextKey] then
				reached[nextKey] = true
				table.insert(land,nextKey)
			end
		end
	end
	local accessible: {[string]: boolean} = {}
	for _,t in tiles do
		if reached[t.x*100+t.z] then accessible[t.biome] = true end
	end
	for biome in biomes do assert(accessible[biome],biome.." sin ruta "..seed) end
	assert(reached[-700] and reached[200] and reached[-200])
	local probe = function(px: number, pz: number): number?
		return Island.sample(seed, px, pz)
	end
	local validBeaconSpots = 0
	for gx = -24, 24, 8 do
		for gz = -24, 24, 8 do
			if gx * gx + gz * gz >= 144 and Plans.support(gx, gz, probe) == 12 then
				local clear = true
				for _, mark in landmarks do
					local dx, dz = gx - mark[1], gz - mark[2]
					if math.sqrt(dx * dx + dz * dz) <= 40 then
						clear = false
						break
					end
				end
				if clear then
					validBeaconSpots += 1
				end
			end
		end
	end
	assert(validBeaconSpots >= 4, "Sin punto accesible de Baliza en semilla " .. seed)
end
print("100 islas reproducibles y conectadas")
