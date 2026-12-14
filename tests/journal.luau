--!strict
local P=require("../src/shared/Profile")
local trip: P.Trip={role="Médico",zones={"Zone1","Zone2"},rescued=true}
local d=P.record(P.new(),"a",false,5,0,100,trip)
assert(P.valid(d) and d.xp==185 and d.coins==50)
assert(P.record(d,"a",false,5,0,100,trip)==d)
local b=P.record(d,"b",false,5,0,101,trip)
assert(b.coins==160 and b.journal and b.journal.visited==2 and b.journal.nights==10)
local c=P.record(b,"c",false,1,0,101,trip)
assert(c.coins==170)
local nextWeek=P.record(c,"d",false,1,0,109,trip)
assert(nextWeek.journal and nextWeek.journal.nights==1)
