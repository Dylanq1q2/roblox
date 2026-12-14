--!strict
local Zones = {}
export type Zone = { tint: string, heat: number, fear: number, speed: number, hint: string }
local biomes: {[string]: Zone} = {}
local function add(id: string,tint: string,heat: number,fear: number,speed: number,hint: string)
	biomes[id] = {tint=tint,heat=heat,fear=fear,speed=speed,hint=hint}
end
add("Playa","FFF0CE",3,0,1,"Busca cocos y lugares de pesca")
add("Bosque tropical","E2FFE7",0,0,1,"El claro del centro admite construcciones")
add("Pantano","CBEDCB",-2,0.12,0.76,"El barro ralentiza la marcha")
add("Montañas","DDE5FF",-7,0,0.95,"La galería se abre al este")
add("Cuevas","9CAAE4",-4,0.32,1,"Sigue la luz de los cristales")
add("Volcán","FFB893",18,0.1,1,"Evita el cráter y bebe agua")
add("Bosque corrupto","E2ADFF",-1,0.48,1,"La corrupción consume cordura")
add("Ruinas ancestrales","FFDEA3",0,-0.2,1,"Lee las marcas de menor a mayor")
Zones.names={"Playa","Bosque tropical","Pantano","Montañas","Cuevas","Volcán","Bosque corrupto","Ruinas ancestrales"}
Zones.list = biomes
function Zones.rune(step: number, value: number): number
	return if value == step+1 then value else 0
end
return Zones
