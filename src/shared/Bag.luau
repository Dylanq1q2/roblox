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
export type Bag = { [number]: string }
export type Cost = { [string]: number }
function B.trade(bag: Bag, cost: Cost, output: string?): boolean
	local nextBag = table.clone(bag)
	for name, n in cost do
		for _ = 1, n do
			local found = false
			for i = 1, 20 do
				if nextBag[i] == name then
					nextBag[i] = nil
					found = true
					break
				end
			end
			if not found then
				return false
			end
		end
	end
	if output then
		local slot = 1
		while nextBag[slot] do
			slot += 1
		end
		if slot > 20 then
			return false
		end
		nextBag[slot] = output
	end
	for i = 1, 20 do
		bag[i] = nextBag[i]
	end
	return true
end
return B
