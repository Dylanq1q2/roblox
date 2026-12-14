--!strict
local P = {}
P.names = {
	"Cuerda",
	"Tabla",
	"Tela",
	"Recipiente",
	"Antorcha",
	"Vendaje",
	"Agua limpia",
	"Cimiento",
	"Pared",
	"Puerta",
	"Ventana",
	"Escalera",
	"Tejado",
	"Fogata",
	"Cofre",
	"Colector",
	"Baliza",
}
P.cost = {
	{ Fibra = 2 },
	{ Madera = 1 },
	{ Fibra = 1, Corteza = 1 },
	{ Arcilla = 1 },
	{ Resina = 1, Madera = 1 },
	{ Tela = 1 },
	{ Recipiente = 1 },
	{ Tabla = 1 },
	{ Madera = 1 },
	{ Tabla = 1 },
	{ Tabla = 1 },
	{ Madera = 1 },
	{ ["Hoja de palma"] = 1 },
	{ Piedra = 1, Madera = 1 },
	{ Tabla = 1 },
	{ Arcilla = 1 },
	{ ["Núcleo de baliza"] = 1 },
} :: { { [string]: number } }
function P.valid(i: any): boolean
	return typeof(i) == "number" and i % 1 == 0 and i >= 1 and i <= #P.names
end
function P.snap(n: number): number
	return math.round(n / 8) * 8
end
-- width, height, depth, elevation
P.shape = {
	{ 8, 1, 8, 0.5 },
	{ 8, 7, 1, 3.5 },
	{ 5, 7, 1, 3.5 },
	{ 8, 6, 1, 3 },
	{ 6, 1, 8, 2 },
	{ 8, 1, 8, 7 },
	{ 3, 2, 3, 1 },
	{ 4, 3, 3, 1.5 },
	{ 4, 2, 4, 1 },
	{ 2, 10, 2, 5 },
}
function P.support(x: number,z: number, probe: (number,number)->number?): number?
	local center = probe(x,z)
	if not center or center < 1 then return nil end
	for _,dx in {-3.5,3.5} do
		for _,dz in {-3.5,3.5} do
			local height = probe(x+dx,z+dz)
			if not height or height<1 or math.abs(height-center)>1 then return nil end
		end
	end
	return center
end
function P.canPlace(radius: number, distance: number, ground: boolean, free: boolean): boolean
	return radius >= 12 and distance <= 17 and ground and free
end
function P.canRemove(owner: boolean, playing: boolean, stored: boolean, distance: number, plan: number): boolean
	return owner and playing and not stored and distance <= 10 and P.valid(plan) and plan > 7 and plan < 17
end
return P
