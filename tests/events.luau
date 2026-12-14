--!strict
local E = require("../src/shared/Events")
local seen: {[string]: boolean} = {}
for i=1,11 do
	local event = E.weather(37,i)
	assert(not seen[event] and event==E.weather(37,i))
	seen[event] = true
end
assert(E.wet("Tormenta") and E.wet("Lluvia") and not E.wet("Niebla"))
