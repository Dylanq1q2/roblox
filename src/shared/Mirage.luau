--!strict
return function(seed: number,id: number,beat: number,mind: number,reduced: boolean): number?
	if reduced or mind>=35 then return nil end
	local value = (seed%997 + id%997*43 + beat*131)%997
	if value%100>=45-mind then return nil end
	return (if value%2==0 then -1 else 1)*(0.42+value%23/100)
end
