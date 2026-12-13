--!strict
local V = require("../src/shared/Vitals")
local f,w,e,m,s = V.tick(0,0,10,1,true,true)
assert(f==0 and w==0 and e==0 and m==0.5 and s==24)
local _,_,energy,mind,speed = V.tick(100,100,0,100,true,false)
assert(energy==4 and mind==100 and speed==10)
local B=require("../src/shared/Bag")
local bag:B.Bag={}
for _,item in B.items do assert(B.trade(bag,{},item)) end
assert(#bag==20 and not B.trade(bag,{},"Fibra"))
assert(not B.trade(bag,{Fibra=2},"Cuerda") and bag[3]=="Fibra")
assert(B.trade(bag,{Fibra=1},"Cuerda") and bag[3]=="Cuerda")
local P=require("../src/shared/Plans")
assert(#P.shape==10 and #P.cost==17 and not P.valid(0/0) and P.snap(9)==8)
assert(B.trade({"Fibra","Fibra"},P.cost[1],P.names[1]))
local E=require("../src/shared/Encounter")
assert(not E.awake(4,true,80) and E.awake(5,true,0) and E.awake(1,false,81))
assert(E.hp(true,4)>E.hp(true,1))
