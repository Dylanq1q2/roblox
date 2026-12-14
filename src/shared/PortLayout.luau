--!strict
export type Positions = { controls: number, mission: number, missionY: number, motionY: number, play: number, playY: number }
return function(width: number, height: number): Positions
	local wide = width >= 760 and height >= 424
	return {
		controls = if wide then width - 216 else 128,
		mission = if wide then width - 232 else 128,
		missionY = if wide then 202 else 254,
		motionY = if wide then 252 else 302,
		play = if wide then width / 2 - 95 else 128,
		playY = if wide then height - 76 else 198,
	}
end
