--!strict
local P = require("../src/shared/Profile")
assert(P.progress(0) == 0 and P.progress(150) == 0.75)
assert(P.progress(200) == 0 and P.progress(19800) == 1)
local short = P.finish(P.new(), "a", false, 2, 0, 100)
assert(short.xp == 50 and not short.days)
local earned = P.finish(short, "b", false, 3, 0, 100)
assert(P.valid(earned) and earned.xp == 150 and earned.days and earned.days.Mission == 100)
assert(P.finish(earned, "b", false, 3, 0, 101) == earned)
local same = P.finish(earned, "c", true, 5, 0, 100)
assert(same.xp == 375 and P.finish(same, "d", false, 3, 0, 101).xp == 475)

-- Ruta de progreso del servidor. Las noches semanales se acumulan, la misión exige una sola salida.
local trip: P.Trip = { role = "Superviviente", zones = {}, rescued = false }
local day = 20000
local start = P.claim(P.new(), "Daily", day, 1)
local first = P.record(start, "1", false, 2, 0, day, trip)
local second = P.record(first, "2", false, 1, 0, day, trip)
assert(second.xp == 75 and second.days and second.days.Mission == nil)
local third = P.record(second, "3", false, 3, 0, day, trip)
assert(third.xp == 175 and third.days and third.days.Mission == day and third.days.Daily == day)
local fourth = P.record(third, "4", false, 4, 0, day, trip)
assert(fourth.xp == 275 and fourth.journal and fourth.journal.nights == 10)
assert(fourth.coins == third.coins + 40 + 60) -- Premio semanal independiente
assert(P.record(fourth, "4", false, 4, 0, day + 1, trip) == fourth)
local tomorrow = P.record(fourth, "5", false, 3, 0, day + 1, trip)
assert(tomorrow.xp == 375 and tomorrow.days and tomorrow.days.Mission == day + 1)
local delayed = P.record(tomorrow, "6", false, 3, 0, day, trip)
assert(P.valid(delayed) and delayed.xp == 450 and delayed.days and delayed.days.Mission == day + 1)
print("Nivel, progreso y misión diaria sin premios duplicados verificados")
