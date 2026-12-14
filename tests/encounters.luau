--!strict
local E = require("../src/shared/Encounter")
local B = require("../src/shared/Bag")
local count=0
for _,kind in E.kinds do
	assert(table.find(B.items,kind.loot) and kind.sense>kind.reach and kind.attack>0)
	count+=1
end
assert(count==10 and E.enraged("Guardián",6,12) and not E.enraged("Guardián",7,12))
