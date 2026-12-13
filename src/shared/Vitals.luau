--!strict
local V = {}
function V.tick(food: number, water: number, energy: number, mind: number, run: boolean, dark: boolean)
	local sprint = run and energy >= 10
	return math.max(0, food - 0.18),
		math.max(0, water - (if sprint then 0.5 else 0.24)),
		math.clamp(energy + (if sprint then -10 else 4), 0, 100),
		math.clamp(mind + (if dark then -0.5 else 0.18), 0, 100),
		if sprint then 24 elseif energy < 10 or mind < 15 then 10 else 16
end
return V
