--!strict
local Events = {}
function Events.weather(seed: number, cycle: number): string
	return ({ "Lluvia", "Niebla", "Aurora", "Luna roja", "Despejado" })[(seed + cycle * 3) % 5 + 1]
end
function Events.change(value: number, restore: boolean): number
	return math.clamp(value + (if restore then -12 else 9), 0, 100)
end
return Events
