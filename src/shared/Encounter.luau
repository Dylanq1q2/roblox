--!strict
local E = {}
function E.hp(boss: boolean, count: number): number
	return (if boss then 12 else 3) + math.max(0, count - 1) * (if boss then 5 else 1)
end
function E.awake(night: number, dark: boolean, anger: number): boolean
	return (night >= 5 and dark) or anger > 80
end
function E.inReach(distance: number, facing: number, boss: boolean): boolean
	return distance <= (if boss then 10 else 8) and (distance <= 3 or facing >= 0.25)
end
export type Kind = {color: string, speed: number, attack: number, reach: number, sense: number, effect: string, loot: string}
local kinds: {[string]:Kind} = {}
local function add(name: string,color: string,speed: number,attack: number,reach: number,sense: number,effect: string,loot: string)
	kinds[name]={color=color,speed=speed,attack=attack,reach=reach,sense=sense,effect=effect,loot=loot}
end
add("Cangrejo","CF5034",4,4,6,75,"Salud","Baya")
add("Acechador","254455",8,4,6,160,"Salud","Mango")
add("Sombra","4A2F75",6,8,7,90,"Cordura","Hongo")
add("Espíritu","1B967A",5,12,8,70,"Energia","Hierba")
add("Murciélago","446B94",9,3,6,42,"Salud","Cristal")
add("Bestia","5C6727",4,8,6,80,"Salud","Arcilla")
add("Entidad","AD3529",5,8,8,65,"Agua","Obsidiana")
add("Observador","673F85",3,6,8,115,"Cordura","Esencia")
add("Centinela","88704D",4,7,6,55,"Salud","Reliquia")
add("Guardián","412564",7,10,7,1000,"Salud","Núcleo de baliza")
E.kinds = kinds
function E.enraged(name: string,hp: number,maximum: number): boolean
	return name=="Guardián" and hp*2<=maximum
end
return E
