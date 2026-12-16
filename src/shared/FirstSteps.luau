--!strict
local Guide = {}
Guide.flags = {"Gathered","Ate","Crafted","MadeFire","MadeWall","MadeRoof"}
function Guide.nextStep(has: (string)->boolean, cycle: number): number
	for i,key in Guide.flags do
		-- A roof on a pillar or a teammate's wall is also a shelter.
		if key=="MadeWall" and has("MadeRoof") then continue end
		if not has(key) then return i end
	end
	return if cycle>=2 then 8 else 7
end
function Guide.hint(step: number, count: (string) -> number, beltCount: ((string) -> number)?): (string, string?, number?)
	if step == 1 then return "Recoge una fruta cercana", "Fruta", nil end
	if step == 2 then
		if count("Mango") + count("Coco") + count("Baya") + count("Plátano") == 0 then
			return "Busca una fruta para comer", "Fruta", nil
		end
		if beltCount ~= nil and beltCount("Mango") + beltCount("Coco") + beltCount("Baya") + beltCount("Plátano") == 0 then
			return "👆 Toca aquí · come fruta en Mochila", nil, nil
		end
		return "Toca tu fruta abajo para comer", nil, nil
	end
	if step == 3 then
		if count("Fibra") < 2 then return "Recoge fibra · " .. count("Fibra") .. "/2", "Fibra", nil end
		return "👆 Toca aquí · hacer Cuerda", nil, 1
	end
	if step == 4 or step == 5 then
		if count("Madera") == 0 then return "Recoge madera de un árbol", "Madera", nil end
		if step == 5 then return "👆 Toca aquí · poner Pared", nil, 9 end
		if count("Piedra") == 0 then return "Busca una piedra gris", "Piedra", nil end
		return "👆 Toca aquí · poner Fogata", nil, 14
	end
	if step == 6 then
		if count("Hoja de palma") == 0 then return "Busca una hoja de palma", "Hoja de palma", nil end
		return "👆 Toca aquí · poner Tejado", nil, 13
	end
	if step == 7 then return "¡Bien! Espera junto al fuego al día", nil, nil end
	return "Deja un hueco libre para tu regalo", nil, nil
end
return table.freeze(Guide)
