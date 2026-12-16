--!strict
export type Positions = { controls: number, mission: number, missionY: number, motion: number, motionY: number, play: number, playY: number }
return function(width: number, height: number, compactRail: boolean?): Positions
	local wide = width >= 760 and height >= 424
	local portrait = compactRail and width < 560
	local left = if portrait then width/2 - 95 elseif compactRail then width - 216 else 128
	return {
		controls = if wide then width - 216 else left,
		mission = if portrait then width/2 - 154 elseif compactRail then 8 elseif wide then width - 232 else left,
		missionY = if compactRail then 48 elseif wide then 202 else 254,
		motion = if portrait then width/2 + 52 elseif compactRail then 214 elseif wide then width - 216 else left,
		motionY = if compactRail then 48 elseif wide then 252 else 302,
		play = if wide or compactRail then width / 2 - 95 else left,
		playY = if wide or compactRail then height - 76 else 198,
	}
end
