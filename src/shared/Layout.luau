--!strict
return function(width: number, height: number, playing: boolean, open: boolean): number
	local needed = if not playing or open then 384 elseif width < 600 then 480 else 650
	return math.min(1, width / needed, height / 348)
end
