--!strict
export type Outfit = {
	id: string,
	name: string,
	role: string?,
	skin: string,
	shirt: string,
	vest: string,
	pants: string,
	boots: string,
	pack: string,
	hair: string,
	hat: string?,
	glow: string,
}

local O = {}

O.modes = { "Auto", "Guardabosques", "Rastreador", "Socorrista", "Náufrago" }

O.catalog = {
	Guardabosques = {
		id = "Guardabosques",
		name = "Guardabosques",
		role = "Superviviente",
		skin = "E5B895",
		shirt = "4F7D55",
		vest = "B07D46",
		pants = "4E4840",
		boots = "2F241C",
		pack = "6B3E26",
		hair = "3B2618",
		hat = nil,
		glow = "FFB347",
	},
	Rastreador = {
		id = "Rastreador",
		name = "Rastreador",
		role = "Explorador",
		skin = "DDA883",
		shirt = "B59B6D",
		vest = "6E472B",
		pants = "3F4E3A",
		boots = "2A211B",
		pack = "5B432C",
		hair = "5A331D",
		hat = "7A5636",
		glow = "62F8CD",
	},
	Socorrista = {
		id = "Socorrista",
		name = "Socorrista",
		role = "Médico",
		skin = "E8BE9E",
		shirt = "2E6F73",
		vest = "E8DEC8",
		pants = "263545",
		boots = "1F2833",
		pack = "3A5363",
		hair = "2C221E",
		hat = "2E6F73",
		glow = "75FFD3",
	},
	["Náufrago"] = {
		id = "Náufrago",
		name = "Náufrago",
		role = nil,
		skin = "D9A17C",
		shirt = "2C8C99",
		vest = "D9C39A",
		pants = "8C7355",
		boots = "3B2D23",
		pack = "7D6040",
		hair = "241C18",
		hat = "DEC07A",
		glow = "FFD36E",
	},
} :: { [string]: Outfit }

local byRole: { [string]: string } = {
	Superviviente = "Guardabosques",
	Explorador = "Rastreador",
	["Médico"] = "Socorrista",
}

function O.validMode(mode: any): boolean
	return type(mode) == "string" and table.find(O.modes, mode) ~= nil
end

function O.nextMode(mode: any): string
	local index = if type(mode) == "string" then table.find(O.modes, mode) or 1 else 1
	return O.modes[index % #O.modes + 1]
end

function O.resolve(mode: any, role: any): Outfit
	if type(mode) == "string" and mode ~= "Auto" and O.catalog[mode] then
		return O.catalog[mode]
	end
	local id = if type(role) == "string" then byRole[role] or "Guardabosques" else "Guardabosques"
	return O.catalog[id]
end

function O.label(mode: any): string
	if type(mode) ~= "string" or mode == "" or mode == "Auto" then
		return "Según clase"
	end
	local entry = O.catalog[mode]
	return if entry then entry.name else "Según clase"
end

return table.freeze(O)
