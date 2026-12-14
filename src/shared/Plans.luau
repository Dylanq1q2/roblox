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
P.station = {} :: {[number]: string}
P.level = {} :: {[number]: number}
local function add(name: string,cost: {[string]:number},level: number,station: string?,shape: {number}?)
	table.insert(P.names,name)
	table.insert(P.cost,cost)
	P.level[#P.names]=level
	if station then P.station[#P.names]=station end
	if shape then table.insert(P.shape,shape) end
end
local bench = {5,3,3,1.5}
local kiln = {4,5,4,2.5}
add("Mesa de trabajo",{Tabla=2,Cuerda=1},2,nil,bench)
add("Cocina",{Piedra=2,Tabla=1},2,"Mesa de trabajo",bench)
add("Horno",{Piedra=3,Arcilla=1},3,"Mesa de trabajo",kiln)
add("Fundición",{Ladrillo=2,Piedra=1},3,"Horno",kiln)
add("Investigación",{Lingote=1,Tabla=2},4,"Fundición",bench)
add("Alquimia",{Lente=1,Recipiente=1},4,"Investigación",bench)
add("Generador",{Cable=2,Lingote=1},5,"Investigación",kiln)
add("Laboratorio",{Circuito=1,Lente=1},5,"Generador",bench)
add("Estación ancestral",{Runa=1,["Batería"]=1},6,"Laboratorio",kiln)
add("Parcela",{Madera=1,Fibra=1},1,nil,{6,0.6,6,0.3})
add("Invernadero",{Tabla=2,Lente=1},4,"Mesa de trabajo",{6,0.6,6,0.3})
add("Farol",{Antorcha=1,Tabla=1},2,nil,{1,5,1,2.5})
add("Cama",{Tela=1,Tabla=1},2,nil,{4,1.6,6,0.8})
add("Pilar",{Tabla=1},2,nil,{1,7,1,3.5})
P.lastBuild = #P.names
add("Ladrillo",{Arcilla=1},3,"Horno")
add("Lingote",{Hierro=1,["Carbón"]=1},3,"Fundición")
add("Cable",{Cobre=1},4,"Investigación")
add("Lente",{Cristal=1},4,"Investigación")
add("Circuito",{Cable=1,Lingote=1},5,"Generador")
add("Batería",{Circuito=1,["Carbón"]=1},5,"Generador")
add("Runa",{Reliquia=1,Esencia=1},5,"Laboratorio")
add("Abono",{Corteza=1,Hongo=1},1)
add("Zumo",{Mango=1,Baya=1},1)
add("Infusión",{Hierba=1,["Agua turbia"]=1},1,"Fogata")
add("Asado",{Hongo=1},1,"Fogata")
add("Filete",{Lisa=1},1,"Fogata")
add("Sopa",{Calabaza=1,["Agua limpia"]=1},2,"Cocina")
add("Conserva",{Sal=1,Mango=1},2,"Cocina")
add("Bálsamo",{Hierba=1,Aceite=1},2,"Mesa de trabajo")
add("Elixir",{Esencia=1,Hierba=1},4,"Alquimia")
add("Sombrero",{["Hoja de palma"]=1,Fibra=1},1)
add("Chaleco",{Tela=1,Cuerda=1},2,"Mesa de trabajo")
add("Pantalón",{Tela=1,Fibra=1},1)
add("Botas",{Corteza=1,Tela=1},1)
add("Mochila",{Tela=2,Cuerda=1},2,"Mesa de trabajo")
add("Amuleto",{Perla=1,Cuerda=1},2,"Mesa de trabajo")
add("Cesta",{Fibra=2,Madera=1},1)
add("Caña",{Junco=1,Cuerda=1},1)
add("Coraza",{Lingote=1,Obsidiana=1},3,"Fundición")
add("Faro portátil",{["Batería"]=1,Lente=1},5,"Laboratorio")
add("Diadema",{Prisma=1,Lingote=1},6,"Estación ancestral")
add("Escarpines",{Tejido=1,Obsidiana=1},4,"Investigación")
add("Tónico",{Hierba=1,["Plátano"]=1},2,"Cocina")
add("Guiso",{Trucha=1,Sal=1},2,"Cocina")
add("Pastel",{Calabaza=1,["Plátano"]=1},3,"Horno")
add("Aceite",{Coco=1},1,"Fogata")
add("Tejido",{Tela=1,Resina=1},2,"Mesa de trabajo")
add("Prisma",{Runa=1,Cristal=1},6,"Estación ancestral")
add("Festín",{["Pez lunar"]=1,Calabaza=1},2,"Cocina")
add("Agua limpia",{["Agua turbia"]=1},1,"Fogata")
function P.build(index: number): boolean
	return index>=8 and index<=P.lastBuild
end
function P.duration(index: number): number
	return if P.build(index) then 0 else (P.level[index] or 1)*0.45
end
function P.batch(n: any): boolean
	return type(n)=="number" and n%1==0 and n>=1 and n<=5
end
function P.stack(i: number,base: string,top: number): number?
	if not P.build(i) or i==8 or i==17 then return nil end
	if i==13 then
		if base=="Pared" or base=="Pilar" or base=="Puerta" or base=="Ventana" then return top end
		return nil
	end
	if base=="Cimiento" or base=="Tejado" then return top end
	return nil
end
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
	return owner and playing and not stored and distance <= 10 and P.valid(plan) and P.build(plan) and plan~=17
end
return P
