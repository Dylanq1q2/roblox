--!strict
local Island = { size = 16 }
export type Tile = { x: number, z: number, biome: string, item: string?, angle: number }
local loot: { [string]: { string } } = {
	Playa = { "Coco", "Piedra", "Hoja de palma" },
	["Bosque tropical"] = { "Madera", "Fibra", "Mango", "Baya", "Corteza", "Resina" },
	Pantano = { "Hongo", "Arcilla", "Cristal" },
}

function Island.generate(seed: number): { Tile }
	assert(seed % 1 == 0 and seed >= 1 and seed < 2147483647)
	-- Park–Miller keeps Studio and the standalone CLI on the same sequence.
	local state = seed
	local function roll(): number
		state = state * 48271 % 2147483647
		return state / 2147483647
	end
	roll()
	local coast, inlet = roll() * 6.28, roll() * 6.28
	local sx, sz = 5 * math.cos(inlet), 5 * math.sin(inlet)
	local tiles: { Tile } = {}
	local remaining = { Playa = 3, ["Bosque tropical"] = 3, Pantano = 3 } :: { [string]: number }
	for x = -13, 13 do
		for z = -13, 13 do
			local a = math.atan2(z, x)
			local radius = 11 + math.sin(3 * a + coast) + 0.8 * math.cos(5 * a - inlet)
			local depth = radius - math.sqrt(x * x + z * z)
			if depth < 0 then
				continue
			end
			local biome = "Bosque tropical"
			if depth < 2 then
				biome = "Playa"
			elseif (x - sx) ^ 2 + (z - sz) ^ 2 < 13 then
				biome = "Pantano"
			end
			local item: string? = nil
			-- Reserve the first three eligible nodes per biome for distinct drops.
			if math.max(math.abs(x), math.abs(z)) > 1 and (remaining[biome] > 0 or roll() < 0.46) then
				local pool = loot[biome]
				if remaining[biome] > 0 then
					item = pool[remaining[biome]]
					remaining[biome] -= 1
				else
					item = pool[math.floor(roll() * #pool) + 1]
				end
			end
			table.insert(tiles, { x = x, z = z, biome = biome, item = item, angle = roll() * 6.28 })
		end
	end
	return tiles
end
return Island
