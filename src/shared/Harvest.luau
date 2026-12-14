--!strict
local H = {}
function H.grow(age: number,wet: boolean,inside: boolean,boost: boolean): number
	if not wet and not inside then return age end
	return math.min(60,age+(if inside then 2 else 1)+(if boost then 2 else 0))
end
function H.bite(seed: number,attempt: number): number
	return 2+((seed%73+attempt*37)%70)/20
end
function H.fish(seed: number,attempt: number,lake: boolean,elapsed: number): string?
	local since = elapsed-H.bite(seed,attempt)
	if since<0 or since>1.8 then return nil end
	if (seed+attempt*3)%8==0 then return "Pez lunar" end
	return if lake then "Trucha" else "Lisa"
end
return H
