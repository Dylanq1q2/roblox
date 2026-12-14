--!strict
local Z = require("../src/shared/Zones")
local count = 0
for _,zone in Z.list do
	count += 1
	assert(zone.speed>0 and #zone.tint==6 and #zone.hint>0)
end
assert(count==8 and Z.rune(0,2)==0 and Z.rune(2,1)==0)
assert(Z.rune(Z.rune(Z.rune(0,1),2),3)==3)
