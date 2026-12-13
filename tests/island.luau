--!strict
local Island = require("../src/shared/Island")
local previous = ""
for seed = 1, 100 do
	local tiles = Island.generate(seed)
	local copy = Island.generate(seed)
	assert(#tiles == #copy)
	local available: { [number]: boolean } = {}
	local biomes: { [string]: boolean } = {}
	local drops: { [string]: boolean } = {}
	local layout = {}
	for i, t in tiles do
		local c = copy[i]
		assert(t.x == c.x and t.z == c.z and t.item == c.item and t.biome == c.biome and t.angle == c.angle)
		local key = t.x * 100 + t.z
		assert(not available[key])
		available[key] = true
		biomes[t.biome] = true
		if t.item then
			assert(math.max(math.abs(t.x), math.abs(t.z)) > 1)
			drops[t.item] = true
			table.insert(layout, tostring(key) .. t.item)
		end
	end
	assert(biomes.Playa and biomes.Pantano and biomes["Bosque tropical"])
	for _, name in { "Coco", "Piedra", "Hoja de palma", "Madera", "Fibra", "Mango", "Hongo", "Arcilla", "Cristal" } do
		assert(drops[name], name .. " missing on " .. seed)
	end
	local signature = table.concat(layout, ",")
	assert(signature ~= previous)
	previous = signature
	assert(available[0])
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
end
print("100 islas reproducibles y conectadas")
