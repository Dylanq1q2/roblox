--!strict
return function(width: number, height: number, playing: boolean, open: boolean, compactRail: boolean?): number
	local needed = if compactRail and width > height then 560 elseif not playing then 384 elseif open then 560 elseif width < 600 then 480 else 650
	-- Preserve generous hit areas on desktop without squeezing short screens.
	local base = if open then math.clamp(math.min(width / 770, height / 490), 1, 2)
		else math.clamp(math.min(width / 1280, height / 700), 1, 1.65)
	return math.min(base, width / needed, height / 348)
end
