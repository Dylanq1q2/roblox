--!strict
local V = require("../src/shared/Voyage")
assert(V.correctPlace(100, 10, 100, 10, 20, true))
assert(V.correctPlace(100, 20, 100, 10, 20, false))
assert(not V.correctPlace(100, 10, 100, 10, 20, false))
assert(not V.correctPlace(101, 10, 100, 10, 20, true))
assert(not V.correctPlace(100, 10, 100, 10, 10, true))
local invalid: {any} = {0, -1, 0.5, math.huge, 0/0, "20", 9007199254740992}
for _, bad in invalid do
	assert(not V.correctPlace(100, 10, 100, 10, bad, true))
end
local function make(ids: {number}): V.Manifest
	return {trip = "abc", origin = "old", crew = ids, difficulty = 2, mode = 1}
end
local crew = make({10, 20, 30, 40})
assert(V.admits(make({20}), 20, nil))
for _, id in crew.crew do assert(V.admits(make(crew.crew), id, crew)) end
assert(not V.admits(crew, 50, crew))
assert(not V.admits(make({10, 10}), 10, nil))
assert(not V.admits(make({10, 20, 30, 40, 50}), 10, nil))
assert(not V.admits(make({10, 20, 30, 50}), 10, crew))
assert(not V.admits(make({10, 0}), 10, nil))
assert(not V.admits(make({10, 2.5}), 10, nil))
assert(not V.admits(nil, 10, nil))
local other = make(crew.crew)
other.trip = "different"
assert(not V.admits(other, 20, crew))
other.trip, other.mode = "abc", 2
assert(not V.admits(other, 20, crew))
other.mode, other.difficulty = 1, 4
assert(not V.admits(other, 20, nil))
local malformed: any = make({10})
malformed.crew.extra = 50
assert(not V.admits(malformed, 10, nil))
local rooms = {{key="old", value=10}, {key="small", value=1}, {key="other", value=3}}
assert(V.destination(rooms, "old", 1) == "small")
assert(V.destination(rooms, "old", 3) == "other")
assert(V.destination(rooms, "old", 4) == nil)
assert(V.destination({}, "old", 1) == nil)
print("Viajes individuales y de grupo, admisión y selección de otro puerto verificados")
