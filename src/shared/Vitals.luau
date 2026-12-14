--!strict
local V = {}
function V.tick(food: number, water: number, energy: number, mind: number, run: boolean, dark: boolean)
	local sprint = run and energy >= 10
	return math.max(0, food - 0.14),
		math.max(0, water - (if sprint then 0.44 else 0.2)),
		math.clamp(energy + (if sprint then -10 else 4), 0, 100),
		math.clamp(mind + (if dark then -0.5 else 0.18), 0, 100),
		if sprint then 24 elseif energy < 10 or mind < 15 then 10 else 16
end
function V.exposure(temp: number,wet: number,heat: number,rain: boolean,dark: boolean,fire: boolean,roof: boolean): (number,number)
	local moisture = math.clamp(wet + (if fire then -8 elseif roof then -3 elseif rain then 3 else -1),0,100)
	local target = 26+heat-(if dark then 12 else 0)-0.07*moisture
	if roof then target = (target+24)*0.5 end
	if fire then target = math.max(target,28) end
	return temp+(target-temp)*0.085,moisture
end
function V.warning(f: number,w: number,e: number,t: number): string
	if w<25 then return "Busca agua" end
	if f<25 then return "Busca comida" end
	if t<13 then return "Frío · busca fuego" end
	if t>37 then return "Calor · busca sombra" end
	if e<12 then return "Fatiga" end
	if f>=75 and w>=70 then return "Saciado" end
	return "Estable"
end
return V
