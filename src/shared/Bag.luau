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
	"Hierro",
	"Carbón",
	"Cobre",
	"Obsidiana",
	"Perla",
	"Esencia",
	"Reliquia",
	"Hierba",
	"Semillas",
	"Plátano",
	"Junco",
	"Sal",
	"Agua turbia",
	"Calabaza",
	"Lisa",
	"Trucha",
	"Pez lunar",
	"Ladrillo",
	"Lingote",
	"Cable",
	"Lente",
	"Circuito",
	"Batería",
	"Runa",
	"Abono",
	"Zumo",
	"Infusión",
	"Asado",
	"Filete",
	"Sopa",
	"Conserva",
	"Bálsamo",
	"Elixir",
	"Sombrero",
	"Chaleco",
	"Pantalón",
	"Botas",
	"Mochila",
	"Amuleto",
	"Cesta",
	"Caña",
	"Coraza",
	"Faro portátil",
	"Diadema",
	"Escarpines",
	"Tónico",
	"Guiso",
	"Pastel",
	"Aceite",
	"Tejido",
	"Prisma",
	"Festín",
}
B.food = {
	["Coco"]={12,35},
	["Mango"]={28,12},
	["Baya"]={15,5},
	["Hongo"]={20,0},
	["Agua limpia"]={0,55},
	["Vendaje"]={0,0},
	["Plátano"]={20,9},
	["Agua turbia"]={0,28},
	["Calabaza"]={23,7},
	["Lisa"]={13,0},
	["Trucha"]={19,0},
	["Pez lunar"]={40,10},
	["Zumo"]={14,48},
	["Infusión"]={8,45},
	["Asado"]={39,6},
	["Filete"]={48,8},
	["Sopa"]={54,32},
	["Conserva"]={50,10},
	["Bálsamo"]={0,0},
	["Elixir"]={0,12},
	["Tónico"]={0,12},
	["Guiso"]={55,16},
	["Pastel"]={60,6},
	["Festín"]={95,75},
} :: {[string]: {number}}
B.equipment = {
	["Antorcha"]={slot="Accessory",armor=0},
	["Sombrero"]={slot="Head",armor=4},
	["Chaleco"]={slot="Torso",armor=10},
	["Pantalón"]={slot="Legs",armor=6},
	["Botas"]={slot="Feet",armor=4},
	["Mochila"]={slot="Pack",armor=0},
	["Amuleto"]={slot="Accessory",armor=8},
	["Cesta"]={slot="Tool",armor=0},
	["Caña"]={slot="Tool",armor=0},
	["Coraza"]={slot="Torso",armor=22},
	["Faro portátil"]={slot="Accessory",armor=5},
	["Diadema"]={slot="Head",armor=15},
	["Escarpines"]={slot="Feet",armor=9},
} :: {[string]: {slot:string,armor:number}}
function B.maximum(name: string): number
	return if B.equipment[name] or name=="Núcleo de baliza" then 1 else 10
end
export type Stack = { name: string, count: number, uses: number? }
export type Bag = { [number]: Stack }
export type Cost = { [string]: number }
B.limit = 10

-- Negative keys hold equipped stacks, positive keys hold carried ones.
B.slots = {"Head","Torso","Legs","Feet","Pack","Accessory","Tool"}
function B.capacity(bag: Bag): number
	return if bag[-5] then 25 else 20
end
function B.equip(bag: Bag,index: number): boolean
	local stack = bag[index]
	if not stack then return false end
	if index<0 then
		if index==-5 then
			for i=21,25 do if bag[i] then return false end end
		end
		for i=1,(if index==-5 then 20 else B.capacity(bag)) do
			if not bag[i] then bag[i]=stack
				bag[index]=nil
				return true end
		end
		return false
	end
	local gear = B.equipment[stack.name]
	if not gear then return false end
	local slot = -(table.find(B.slots,gear.slot) :: number)
	bag[index],bag[slot] = bag[slot],stack
	return true
end
function B.wear(bag: Bag): boolean
	local tool = bag[-7]
	if not tool then return false end
	local left = (tool.uses or 15)-1
	if left<=0 then bag[-7]=nil else bag[-7]={name=tool.name,count=1,uses=left} end
	return true
end
local function insert(bag: Bag, item: string): boolean
	local empty: number? = nil
	for i = 1, B.capacity(bag) do
		local stack = bag[i]
		if not stack then
			empty = empty or i
		elseif stack.name == item and stack.count < B.maximum(item) then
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
	for i = 1, B.capacity(bag) do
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
	for i = 1, B.capacity(bag) do
		if bag[i] then table.insert(sorted, bag[i]) end
	end
	table.sort(sorted, function(a, b) return a.name < b.name end)
	for i=1,B.capacity(bag) do bag[i]=nil end
	for _, stack in sorted do
		if stack.uses then
			for i=1,B.capacity(bag) do
				if not bag[i] then
					bag[i]=stack
					break
				end
			end
			continue
		end
		for _ = 1, stack.count do
			assert(insert(bag, stack.name))
		end
	end
end

function B.transfer(from: Bag,to: Bag,index: number): boolean
	local stack = from[index]
	if not stack or index<=0 or from==to then return false end
	if stack.uses then
		for i=1,B.capacity(to) do
			if not to[i] then
				to[i]=stack
				from[index]=nil
				return true
			end
		end
		return false
	end
	if not insert(to,stack.name) then return false end
	B.take(from,index)
	return true
end
function B.trade(bag: Bag, cost: Cost, output: string?): boolean
	-- Stacks are replaced, never mutated, so a failed trade leaves all counts intact.
	local nextBag = table.clone(bag)
	for name, n in cost do
		local remaining = n
		for i = 1, B.capacity(bag) do
			while remaining > 0 and nextBag[i] and nextBag[i].name == name do
				B.take(nextBag, i)
				remaining -= 1
			end
		end
		if remaining > 0 then return false end
	end
	if output and not insert(nextBag, output) then return false end
	for i = 1, B.capacity(bag) do bag[i] = nextBag[i] end
	return true
end
return B
