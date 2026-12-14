--!strict
local B = require("../src/shared/Bag")
local a: B.Bag = {}
local b: B.Bag = {}
assert(B.trade(a,{},"Mochila") and B.equip(a,1) and B.capacity(a)==25)
a[25] = {name="Cesta",count=1}
assert(not B.equip(a,-5) and B.equip(a,25))
assert(B.wear(a) and B.equip(a,-7))
B.sort(a)
assert(B.transfer(a,b,1) and b[1].uses==14)
assert(B.equip(a,-5) and B.capacity(a)==20)
assert(B.equip(b,1))
for i=1,14 do assert(B.wear(b)) end
assert(not B.wear(b))
