--!strict
local B = {}
B.items = {
	"Madera",
	"Piedra",
	"Fibra",
	"Hoja de palma",
	"Arcilla",
	"Resina",
	"Corteza",
	"Cristal",
	"Coco",
	"Mango",
	"Baya",
	"Hongo",
	"Agua limpia",
	"Vendaje",
	"Cuerda",
	"Tabla",
	"Tela",
	"Recipiente",
	"Antorcha",
	"Núcleo de baliza",
}
B.food =
	{ Coco = { 12, 35 }, Mango = { 28, 12 }, Baya = { 15, 5 }, Hongo = { 20, 0 }, ["Agua limpia"] = { 0, 55 }, Vendaje = {
		0,
		0,
	} }
export type Stack = { name: string, count: number }
export type Bag = { [number]: Stack }
export type Cost = { [string]: number }
B.limit = 10

local function insert(bag: Bag, item: string): boolean
	local empty: number? = nil
	for i = 1, 20 do
		local stack = bag[i]
		if not stack then
			empty = empty or i
		elseif stack.name == item and stack.count < B.limit then
			bag[i] = { name = item, count = stack.count + 1 }
			return true
		end
	end
	if not empty then return false end
	bag[empty] = { name = item, count = 1 }
	return true
end

function B.take(bag: Bag, slot: number)
	local stack = bag[slot]
	if stack.count == 1 then
		bag[slot] = nil
	else
		bag[slot] = { name = stack.name, count = stack.count - 1 }
	end
end

function B.split(bag: Bag, slot: number): boolean
	local stack = bag[slot]
	if not stack or stack.count < 2 then return false end
	for i = 1, 20 do
		if not bag[i] then
			local half = math.floor(stack.count / 2)
			bag[i] = { name = stack.name, count = half }
			bag[slot] = { name = stack.name, count = stack.count - half }
			return true
		end
	end
	return false
end

function B.sort(bag: Bag)
	local sorted: Bag = {}
	for i = 1, 20 do
		if bag[i] then table.insert(sorted, bag[i]) end
	end
	table.sort(sorted, function(a, b) return a.name < b.name end)
	table.clear(bag)
	for _, stack in sorted do
		for _ = 1, stack.count do
			assert(insert(bag, stack.name))
		end
	end
end

function B.trade(bag: Bag, cost: Cost, output: string?): boolean
	-- Stacks are replaced, never mutated, so a failed trade leaves all counts intact.
	local nextBag = table.clone(bag)
	for name, n in cost do
		local remaining = n
		for i = 1, 20 do
			while remaining > 0 and nextBag[i] and nextBag[i].name == name do
				B.take(nextBag, i)
				remaining -= 1
			end
		end
		if remaining > 0 then return false end
	end
	if output and not insert(nextBag, output) then return false end
	for i = 1, 20 do bag[i] = nextBag[i] end
	return true
end
return B
