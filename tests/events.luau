--!strict
local E = require("../src/shared/Events")
for level=0,4 do
	assert(E.stage(level*20+1)==level and E.stage((level+1)*20)==level)
end
assert(E.forecast(2,1,100)=="Luna roja" and E.forecast(2,1,75)=="Eclipse")
local seen: {[string]: boolean} = {}
for i=1,11 do
	local event = E.weather(37,i)
	assert(not seen[event] and event==E.weather(37,i))
	seen[event] = true
end
assert(E.wet("Tormenta") and E.wet("Lluvia") and not E.wet("Niebla"))
