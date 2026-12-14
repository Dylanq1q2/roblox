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
return E
