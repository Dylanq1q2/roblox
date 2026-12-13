--!strict
local Rules = {}
Rules.capacity = 4
Rules.nights = 5
Rules.day = 150
Rules.dusk = 15
Rules.night = 75
Rules.period = Rules.day + Rules.dusk + Rules.night

function Rules.phase(elapsed: number): (number, string, number)
	assert(elapsed >= 0)
	local cycle = math.floor(elapsed / Rules.period) + 1
	local offset = elapsed % Rules.period
	if cycle > Rules.nights then
		return Rules.nights, "Fin del ciclo", 0
	elseif offset < Rules.day then
		return cycle, "Día", Rules.day - offset
	elseif offset < Rules.day + Rules.dusk then
		return cycle, "Atardecer", Rules.day + Rules.dusk - offset
	end
	return cycle, "Noche", Rules.period - offset
end

function Rules.hostility(value: number): string
	local percent = math.clamp(math.floor(value), 0, 100)
	if percent <= 20 then
		return "Tranquila"
	end
	if percent <= 40 then
		return "Inquieta"
	end
	if percent <= 60 then
		return "Agresiva"
	end
	if percent <= 80 then
		return "Corrupta"
	end
	return "Despertar"
end

function Rules.hour(t: number): number
	local s = t % Rules.period
	if s < 150 then
		return 6 + s * 11 / 150
	end
	if s < 165 then
		return 17 + (s - 150) * 2 / 15
	end
	return (19 + (s - 165) * 11 / 75) % 24
end

return table.freeze(Rules)
