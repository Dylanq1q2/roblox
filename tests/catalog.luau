--!strict
local B = require("../src/shared/Bag")
local entries = require("../src/shared/ItemDisplay")
local ids: {[string]: boolean} = {}
assert(#B.items >= 60)
for _,name in B.items do
	local item = entries[name]
	assert(item and not ids[item.id] and item.name==name and #item.source>0)
	ids[item.id]=true
	local bag: B.Bag = {}
	for i=1,B.maximum(name)+1 do assert(B.trade(bag,{},name)) end
	assert(bag[2].count==1 and bag[1].count==B.maximum(name))
end
print(#B.items,"entradas con identificadores y límites comprobados")
