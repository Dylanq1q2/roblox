--!strict
local P = require("../src/shared/Plans")
local B = require("../src/shared/Bag")
local items = require("../src/shared/ItemDisplay")
local reached: {[string]: boolean} = {}
local used: {[string]: boolean} = {}
for _,name in B.items do
	if items[name].source~="Fabricación" then reached[name]=true end
end
assert(P.stack(13,"Pared",19)==19 and P.stack(9,"Tejado",20)==20)
assert(not P.stack(13,"Cofre",1) and not P.stack(17,"Tejado",0))
local recipes = 0
for i,name in P.names do
	if P.build(i) then assert(P.shape[i-7]) else
		assert(items[name] and P.duration(i)>0)
		recipes += 1
	end
	for input,n in P.cost[i] do
		assert(items[input] and n>0)
		used[input] = true
	end
end
for pass=1,25 do
	for i,name in P.names do
		local ok = P.station[i]==nil or reached[P.station[i]]
		for input in P.cost[i] do if not reached[input] then ok=false end end
		if ok then reached[name]=true end
	end
end
for _,name in P.names do assert(reached[name],name) end
for _,name in B.items do
	assert(reached[name] and (used[name] or B.food[name] or B.equipment[name] or name=="Semillas" or name=="Abono"),name)
end
assert(recipes>=40 and P.batch(5) and not P.batch(0/0) and not P.batch(1.5))
print(recipes,"recetas y",#P.shape,"piezas con dependencias alcanzables")
