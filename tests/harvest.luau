--!strict
local H = require("../src/shared/Harvest")
assert(H.grow(0,false,false,true)==0 and H.grow(58,true,true,true)==60)
assert(H.grow(1,false,true,false)==3)
local unique: {[string]:boolean} = {}
for i=1,8 do
	local waitTime = H.bite(42,i)
	assert(not H.fish(42,i,true,waitTime-0.1) and not H.fish(42,i,false,waitTime+2))
	for _,lake in {true,false} do
		local fish = H.fish(42,i,lake,waitTime+0.5)
		assert(fish)
		unique[fish]=true
	end
end
assert(unique.Lisa and unique.Trucha and unique["Pez lunar"])
