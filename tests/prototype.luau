--!strict
local V = require("../src/shared/Vitals")
local f,w,e,m,s = V.tick(0,0,10,1,true,true)
assert(f==0 and w==0 and e==0 and m==0.5 and s==24)
local _,_,energy,mind,speed = V.tick(100,100,0,100,true,false)
assert(energy==4 and mind==100 and speed==10)
