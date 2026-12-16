--!strict
local ItemDisplay = require("./ItemDisplay")

export type Visual = {
	shape: string,
	primary: string,
	secondary: string,
	size: { number },
	glow: boolean,
}

export type PlanInfo = {
	icon: string,
	summary: string,
}

local H = {}

local visuals: { [string]: Visual } = {
	Coco = { shape = "fruit", primary = "8B5232", secondary = "5FA652", size = { 0.62, 0.62, 0.62 }, glow = false },
	Mango = { shape = "fruit", primary = "FFA134", secondary = "5FA652", size = { 0.48, 0.56, 0.44 }, glow = false },
	Baya = { shape = "fruit", primary = "DB2D4D", secondary = "4E9E46", size = { 0.38, 0.38, 0.38 }, glow = false },
	["Plátano"] = { shape = "fruit", primary = "F5D142", secondary = "8B7A2C", size = { 0.28, 0.68, 0.28 }, glow = false },
	Calabaza = { shape = "fruit", primary = "E87A24", secondary = "4A7D3A", size = { 0.72, 0.58, 0.72 }, glow = false },
	Semillas = { shape = "leaf", primary = "98DD63", secondary = "C6A97A", size = { 0.42, 0.24, 0.42 }, glow = false },
	Hongo = { shape = "fruit", primary = "B751E0", secondary = "F5E0B8", size = { 0.52, 0.46, 0.52 }, glow = false },
	Madera = { shape = "log", primary = "835232", secondary = "BA8A5E", size = { 0.38, 0.38, 1.05 }, glow = false },
	Tabla = { shape = "log", primary = "A87246", secondary = "835232", size = { 0.52, 0.16, 1.05 }, glow = false },
	Corteza = { shape = "log", primary = "6E472B", secondary = "9C734B", size = { 0.44, 0.22, 0.78 }, glow = false },
	Ladrillo = { shape = "rock", primary = "B35F3B", secondary = "8A4528", size = { 0.52, 0.32, 0.74 }, glow = false },
	Piedra = { shape = "rock", primary = "7D8591", secondary = "5A616C", size = { 0.54, 0.46, 0.54 }, glow = false },
	Arcilla = { shape = "rock", primary = "B35F3B", secondary = "8C4A2D", size = { 0.5, 0.42, 0.5 }, glow = false },
	Hierro = { shape = "rock", primary = "9EA8B3", secondary = "626C78", size = { 0.52, 0.44, 0.52 }, glow = false },
	["Carbón"] = { shape = "rock", primary = "2D3138", secondary = "545963", size = { 0.48, 0.42, 0.48 }, glow = false },
	Cobre = { shape = "rock", primary = "D17B47", secondary = "8F4E27", size = { 0.5, 0.42, 0.5 }, glow = false },
	Obsidiana = { shape = "rock", primary = "302042", secondary = "7045A3", size = { 0.5, 0.52, 0.5 }, glow = false },
	Lingote = { shape = "log", primary = "C7D3DF", secondary = "7D8B99", size = { 0.34, 0.22, 0.72 }, glow = false },
	Sal = { shape = "rock", primary = "F0F4F8", secondary = "CBD6E2", size = { 0.42, 0.34, 0.42 }, glow = false },
	Resina = { shape = "crystal", primary = "F59F1B", secondary = "B86A0B", size = { 0.38, 0.48, 0.38 }, glow = true },
	Cristal = { shape = "crystal", primary = "39EEF5", secondary = "198B9E", size = { 0.34, 0.82, 0.34 }, glow = true },
	Esencia = { shape = "crystal", primary = "D253F2", secondary = "6E2894", size = { 0.4, 0.68, 0.4 }, glow = true },
	Reliquia = { shape = "crystal", primary = "FFB02D", secondary = "8C5B14", size = { 0.46, 0.64, 0.46 }, glow = true },
	["Núcleo de baliza"] = { shape = "crystal", primary = "53E4CA", secondary = "FFFFFF", size = { 0.54, 0.54, 0.54 }, glow = true },
	Runa = { shape = "crystal", primary = "73FFDA", secondary = "1C4959", size = { 0.46, 0.58, 0.2 }, glow = true },
	Prisma = { shape = "crystal", primary = "70E7FF", secondary = "53E4CA", size = { 0.42, 0.78, 0.42 }, glow = true },
	Lente = { shape = "crystal", primary = "9AE8FF", secondary = "5A7A8C", size = { 0.48, 0.48, 0.18 }, glow = false },
	Circuito = { shape = "crystal", primary = "48C78E", secondary = "F5C84B", size = { 0.5, 0.38, 0.14 }, glow = true },
	["Batería"] = { shape = "crystal", primary = "4CD4B0", secondary = "243A4A", size = { 0.36, 0.58, 0.36 }, glow = true },
	Perla = { shape = "fruit", primary = "F2F6FF", secondary = "A8D8EA", size = { 0.4, 0.4, 0.4 }, glow = true },
	Fibra = { shape = "leaf", primary = "78C249", secondary = "4B8A32", size = { 0.58, 0.16, 0.52 }, glow = false },
	["Hoja de palma"] = { shape = "leaf", primary = "4D9931", secondary = "82C041", size = { 0.88, 0.12, 0.52 }, glow = false },
	Hierba = { shape = "leaf", primary = "5EB34C", secondary = "98DD63", size = { 0.52, 0.22, 0.46 }, glow = false },
	Junco = { shape = "log", primary = "7FA84B", secondary = "4E6E2E", size = { 0.18, 0.18, 1.15 }, glow = false },
	Abono = { shape = "rock", primary = "5C432B", secondary = "7FB34F", size = { 0.5, 0.36, 0.5 }, glow = false },
	Cuerda = { shape = "rope", primary = "C6A97A", secondary = "8E7147", size = { 0.48, 0.28, 0.48 }, glow = false },
	Cable = { shape = "rope", primary = "D17B47", secondary = "384857", size = { 0.46, 0.24, 0.46 }, glow = false },
	Tela = { shape = "rope", primary = "E8DEC8", secondary = "B8AA92", size = { 0.54, 0.18, 0.48 }, glow = false },
	Tejido = { shape = "rope", primary = "73D2DE", secondary = "3B6978", size = { 0.54, 0.18, 0.48 }, glow = false },
	Recipiente = { shape = "cup", primary = "B35F3B", secondary = "8A4528", size = { 0.42, 0.54, 0.42 }, glow = false },
	["Agua limpia"] = { shape = "cup", primary = "B35F3B", secondary = "4FD8FF", size = { 0.42, 0.54, 0.42 }, glow = false },
	["Agua turbia"] = { shape = "cup", primary = "7E6A52", secondary = "708758", size = { 0.42, 0.54, 0.42 }, glow = false },
	Zumo = { shape = "cup", primary = "E8F1F5", secondary = "FF9C3D", size = { 0.38, 0.54, 0.38 }, glow = false },
	["Infusión"] = { shape = "cup", primary = "B35F3B", secondary = "6EE09A", size = { 0.42, 0.5, 0.42 }, glow = false },
	Sopa = { shape = "cup", primary = "9E6B43", secondary = "F59638", size = { 0.54, 0.34, 0.54 }, glow = false },
	Guiso = { shape = "cup", primary = "9E6B43", secondary = "D9594C", size = { 0.54, 0.34, 0.54 }, glow = false },
	["Festín"] = { shape = "cup", primary = "D4A44A", secondary = "FF8E53", size = { 0.6, 0.36, 0.6 }, glow = false },
	Conserva = { shape = "cup", primary = "A8B5C2", secondary = "FF9F43", size = { 0.4, 0.48, 0.4 }, glow = false },
	Asado = { shape = "fruit", primary = "8A5434", secondary = "F2B56B", size = { 0.54, 0.36, 0.44 }, glow = false },
	Filete = { shape = "fruit", primary = "F29D6B", secondary = "FFF0DB", size = { 0.56, 0.24, 0.42 }, glow = false },
	Pastel = { shape = "fruit", primary = "E8983C", secondary = "FFE3A3", size = { 0.56, 0.32, 0.56 }, glow = false },
	Aceite = { shape = "cup", primary = "E0B84C", secondary = "7A562B", size = { 0.36, 0.56, 0.36 }, glow = false },
	Elixir = { shape = "cup", primary = "8DF2E0", secondary = "C26BFF", size = { 0.36, 0.56, 0.36 }, glow = true },
	["Tónico"] = { shape = "cup", primary = "FFE27A", secondary = "58D68D", size = { 0.36, 0.56, 0.36 }, glow = true },
	Vendaje = { shape = "med", primary = "F4F7FA", secondary = "F05668", size = { 0.48, 0.3, 0.34 }, glow = false },
	["Bálsamo"] = { shape = "med", primary = "E8FAF0", secondary = "38C98E", size = { 0.44, 0.34, 0.44 }, glow = false },
	Antorcha = { shape = "torch", primary = "78482B", secondary = "FFA838", size = { 0.22, 1.28, 0.22 }, glow = true },
	["Faro portátil"] = { shape = "torch", primary = "344B5E", secondary = "88F7FF", size = { 0.34, 0.84, 0.34 }, glow = true },
	["Caña"] = { shape = "rod", primary = "7A5230", secondary = "53E4CA", size = { 0.14, 1.85, 0.14 }, glow = false },
	Lisa = { shape = "fish", primary = "8DB6CC", secondary = "4F7891", size = { 0.24, 0.36, 0.85 }, glow = false },
	Trucha = { shape = "fish", primary = "76A87A", secondary = "E89B6C", size = { 0.26, 0.38, 0.9 }, glow = false },
	["Pez lunar"] = { shape = "fish", primary = "7BDFF2", secondary = "B892FF", size = { 0.22, 0.62, 0.72 }, glow = true },
}

local gearVisual: Visual = { shape = "gear", primary = "8C6D46", secondary = "53E4CA", size = { 0.54, 0.42, 0.54 }, glow = false }

function H.forItem(name: string?): Visual
	if type(name) ~= "string" or name == "" then
		return gearVisual
	end
	return visuals[name] or gearVisual
end

local buildings: { [string]: PlanInfo } = {
	Cimiento = { icon = "🟫", summary = "Suelo plano para construir encima" },
	Pared = { icon = "🧱", summary = "Protege los lados de tu refugio" },
	Puerta = { icon = "🚪", summary = "Entrada que puedes abrir y cerrar" },
	Ventana = { icon = "🔲", summary = "Deja mirar afuera con resguardo" },
	Escalera = { icon = "📐", summary = "Sube a pisos altos y tejados" },
	Tejado = { icon = "🏠", summary = "Te cubre de la lluvia sobre pared" },
	Fogata = { icon = "🔥", summary = "Da calor, luz, descanso y cocina" },
	Cofre = { icon = "📦", summary = "Guarda hasta 20 objetos del grupo" },
	Colector = { icon = "💧", summary = "Junta agua limpia con la lluvia" },
	Baliza = { icon = "💠", summary = "Actívala con el núcleo para escapar" },
	["Mesa de trabajo"] = { icon = "⚒️", summary = "Desbloquea equipo y herramientas" },
	Cocina = { icon = "🍲", summary = "Prepara sopas, guisos y tónicos" },
	Horno = { icon = "🧱", summary = "Cuece ladrillos y pasteles" },
	["Fundición"] = { icon = "🔥", summary = "Funde hierro y arma corazas" },
	["Investigación"] = { icon = "🔬", summary = "Crea lentes, cables y mejoras" },
	Alquimia = { icon = "⚗️", summary = "Prepara elixires de cordura" },
	Generador = { icon = "⚡", summary = "Crea circuitos y baterías" },
	Laboratorio = { icon = "🔋", summary = "Crea faros portátiles y runas" },
	["Estación ancestral"] = { icon = "✧", summary = "Equipo y prismas ancestrales" },
	Parcela = { icon = "🌱", summary = "Cultiva calabazas con agua" },
	Invernadero = { icon = "🌿", summary = "Cultiva sin esperar lluvia" },
	Farol = { icon = "🏮", summary = "Ilumina el campamento de noche" },
	Cama = { icon = "🛏️", summary = "Descansa y recupera energía" },
	Pilar = { icon = "🏛️", summary = "Sostiene tejados sin paredes" },
}

function H.planInfo(name: string): PlanInfo
	local built = buildings[name]
	if built then
		return built
	end
	local item = ItemDisplay[name]
	if item then
		return { icon = item.icon, summary = item.hint }
	end
	return { icon = "⚒️", summary = "Objeto de fabricación" }
end

function H.sortPlans(
	names: { string },
	buildFilter: boolean?,
	basicsOnly: boolean,
	canMake: (number) -> boolean,
	isBuild: (number) -> boolean,
	levelOf: (number) -> number,
	coreReady: boolean
): { number }
	local list: { number } = {}
	for i = 1, #names do
		local built = isBuild(i)
		if buildFilter == nil or built == buildFilter then
			local ready = canMake(i)
			local level = levelOf(i)
			if not basicsOnly or ready or level <= 2 or (i == 17 and coreReady) then
				table.insert(list, i)
			end
		end
	end
	table.sort(list, function(a, b)
		local ra = canMake(a)
		local rb = canMake(b)
		if ra ~= rb then
			return ra
		end
		local la = levelOf(a)
		local lb = levelOf(b)
		if la ~= lb then
			return la < lb
		end
		return a < b
	end)
	return list
end

return table.freeze(H)
