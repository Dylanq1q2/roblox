--!strict
local Rules = require("../src/shared/Rules")
local function check(time: number, cycle: number, phase: string, remaining: number)
	local c, p, r = Rules.phase(time)
	assert(c == cycle and p == phase and r == remaining, tostring(time))
end
for n = 1, 5 do
	local t = (n - 1) * 240
	check(t, n, "Día", 150)
	check(t + 149, n, "Día", 1)
	check(t + 150, n, "Atardecer", 15)
	check(t + 165, n, "Noche", 75)
	check(t + 239, n, "Noche", 1)
end
check(1200, 5, "Fin del ciclo", 0)
for i, label in { "Tranquila", "Inquieta", "Agresiva", "Corrupta", "Despertar" } do
	assert(Rules.hostility(i * 20) == label)
	assert(Rules.hostility(i * 20 - 19) == label)
end
print("36 comprobaciones correctas")
assert(Rules.hour(0) == 6 and Rules.hour(150) == 17 and Rules.hour(165) == 19 and Rules.hour(240) == 6)
