--!strict
local V = require("../src/shared/Vitals")
local t,w = 26,0
for i=1,60 do t,w = V.exposure(t,w,0,true,true,false,false) end
assert(t<13 and w==100)
for i=1,30 do t,w = V.exposure(t,w,0,true,true,true,true) end
assert(w==0 and t>20 and V.warning(80,80,40,t)=="Saciado")
assert(V.warning(50,22,10,38)=="Busca agua")
