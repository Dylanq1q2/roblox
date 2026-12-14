--!strict
local Events = {}
Events.sky = {"Lluvia","Niebla","Aurora","Luna roja","Despejado","Tormenta","Eclipse","Erupción","Meteoritos","Renacimiento","Viento"}
function Events.wet(weather: string): boolean
	return weather=="Lluvia" or weather=="Tormenta"
end
function Events.weather(seed: number, cycle: number): string
	return Events.sky[(seed + cycle * 3 + math.floor(seed/11)*7) % #Events.sky + 1]
end
function Events.change(value: number, restore: boolean): number
	return math.clamp(value + (if restore then -12 else 9), 0, 100)
end
return Events
