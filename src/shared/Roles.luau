--!strict
local R = {}
R.names = { "Superviviente", "Explorador", "Médico" }
function R.next(role: string): string
	return R.names[(table.find(R.names, role) or 0) % #R.names + 1]
end
function R.speed(role: string, speed: number): number
	return if role == "Explorador" then speed + 3 else speed
end
return R
