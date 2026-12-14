--!strict
local offset=require("../src/shared/Mirage")
local n=0
for beat=1,100 do
	assert(not offset(42,1,beat,35,false) and not offset(42,1,beat,0,true))
	local a=offset(42,1,beat,5,false)
	if a then
		n+=1
		assert(math.abs(a)<0.7 and offset(42,1,beat,5,false)==a)
	end
end
assert(n>0 and n<60)
