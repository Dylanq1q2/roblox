--!strict
local Guide = require("../src/shared/FirstSteps")
local flags: {[string]:boolean} = {}
local function has(k: string): boolean return flags[k]==true end
for i,k in Guide.flags do
	assert(Guide.nextStep(has,3)==i)
	flags[k]=true
end
assert(Guide.nextStep(has,1)==7)
flags.MadeWall=false
assert(Guide.nextStep(has,2)==8)
flags.MadeRoof=false
assert(Guide.nextStep(has,2)==5)
local function two(_: string) return 2 end
for step,recipe in {[3]=1,[4]=14,[5]=9,[6]=13} do
	local _,item,id = Guide.hint(step,two)
	assert(not item and id==recipe)
end
local _,needed = Guide.hint(3,function(_) return 1 end)
assert(needed=="Fibra")
local _,fruit = Guide.hint(1,function(_) return 0 end)
assert(fruit=="Fruta")
local eatHint,eatWanted = Guide.hint(2,function(name: string) return if name=="Coco" or name=="Plátano" then 1 else 0 end)
assert(eatWanted==nil and string.find(eatHint,"Toca tu fruta")~=nil)

local function zero(_: string): number
	return 0
end
local missingFruitHint, missingFruit, missingFruitId = Guide.hint(2, zero)
assert(missingFruitHint ~= "" and missingFruit == "Fruta" and missingFruitId == nil)

local missingWood4Hint, missingWood4, missingWood4Id = Guide.hint(4, zero)
assert(missingWood4Hint ~= "" and missingWood4 == "Madera" and missingWood4Id == nil)

local missingStoneHint, missingStone, missingStoneId = Guide.hint(4, function(name: string): number
	return if name == "Madera" then 1 else 0
end)
assert(missingStoneHint ~= "" and missingStone == "Piedra" and missingStoneId == nil)

local missingWood5Hint, missingWood5, missingWood5Id = Guide.hint(5, zero)
assert(missingWood5Hint ~= "" and missingWood5 == "Madera" and missingWood5Id == nil)

local missingPalmHint, missingPalm, missingPalmId = Guide.hint(6, zero)
assert(missingPalmHint ~= "" and missingPalm == "Hoja de palma" and missingPalmId == nil)

local waitHint, waitItem, waitId = Guide.hint(7, zero)
assert(waitHint ~= "" and waitItem == nil and waitId == nil)
local giftHint, giftItem, giftId = Guide.hint(8, zero)
assert(giftHint ~= "" and giftItem == nil and giftId == nil and giftHint ~= waitHint)

local function beltZero(_: string): number
	return 0
end
local function beltOne(name: string): number
	return if name == "Mango" then 1 else 0
end
local function packFruit(name: string): number
	return if name == "Mango" or name == "Plátano" then 1 else 0
end

local bagHint, bagItem, bagId = Guide.hint(2, packFruit, beltZero)
assert(bagHint == "👆 Toca aquí · come fruta en Mochila" and bagItem == nil and bagId == nil)

local beltHint, beltItem, beltId = Guide.hint(2, packFruit, beltOne)
assert(beltHint == "Toca tu fruta abajo para comer" and beltItem == nil and beltId == nil)

local noneHint, noneItem, noneId = Guide.hint(2, zero, beltZero)
assert(noneHint == "Busca una fruta para comer" and noneItem == "Fruta" and noneId == nil)

print("Guía · objetivos en distinto orden, refugio compartido y amanecer")
