--!strict
local B = require("../src/shared/Bag")
local bag: B.Bag = {}
for i = 1, 200 do assert(B.trade(bag, {}, "Madera")) end
assert(not B.trade(bag, {}, "Madera") and not B.split(bag, 1))
assert(not B.trade(bag, { Madera = 1 }, "Tabla") and bag[1].count == 10)
assert(B.trade(bag, { Madera = 19 }, nil))
assert(not bag[1] and bag[2].count == 1)
assert(B.split(bag, 3) and bag[1].count == 5 and bag[3].count == 5)
B.sort(bag)
assert(bag[1].count == 10 and bag[19].count == 1 and not bag[20])
assert(B.trade(bag, { Madera = 181 }, "Tabla"))
assert(bag[1].name == "Tabla" and not bag[2])
print("Pilas, separación, orden y costes atómicos verificados")
