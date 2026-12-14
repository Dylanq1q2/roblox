--!strict
local P = require("../src/shared/Profile")
assert(P.valid(P.new()) and not P.valid(nil) and not P.valid("bad"))
local data = P.claim(P.new(), "Daily", 30, 1)
for i = 1, 80 do data = P.award(data, tostring(i), true, 5, 0) end
assert(P.valid(data) and #data.recent == 64)
assert(P.award(data, "80", true, 5, 0) == data)
for _, value in { -1, 0/0, math.huge, 2.5 } do
	local bad = table.clone(data)
	bad.coins = value
	assert(not P.valid(bad))
end
local corrupt: any = table.clone(data)
corrupt.days = { Unknown = 3 }
assert(not P.valid(corrupt))
corrupt.days = nil
corrupt.recent = { [2] = "gap" }
assert(not P.valid(corrupt))
corrupt.recent = {}
corrupt.version = 2
assert(not P.valid(corrupt))
print("Perfiles y límite de historial verificados")
