--!strict
export type Rect = { x: number, y: number, w: number, h: number }
export type Layout = {
	narrow: boolean,
	touch: boolean,
	hud: Rect,
	barStep: number,
	barHeight: number,
	sprintY: number,
	sprintH: number,
	condition: Rect,
	clock: Rect,
	status: Rect,
	role: Rect,
	toggle: Rect,
	attack: Rect,
	dodge: Rect,
	block: Rect,
	ping: Rect,
	belt: Rect,
	objective: Rect,
	objectiveFull: Rect,
	skip: Rect,
	buildBar: Rect,
}

return function(width: number, height: number, touch: boolean): Layout
	local narrow = width < 640

	local hud: Rect
	local barStep: number
	local barHeight: number
	local sprintY: number
	local sprintH: number
	local condition: Rect
	if touch then
		hud = { x = 8, y = 6, w = 186, h = 166 }
		barStep = 21
		barHeight = 19
		sprintY = 133
		sprintH = 27
		condition = { x = 0, y = 169, w = 186, h = 25 }
	else
		hud = { x = 8, y = 6, w = 186, h = 184 }
		barStep = 23
		barHeight = 20
		sprintY = 146
		sprintH = 32
		condition = { x = 0, y = 188, w = 186, h = 32 }
	end

	local toggle: Rect = { x = width - 112, y = 6, w = 104, h = 32 }
	local attack: Rect
	local dodge: Rect
	local block: Rect
	local ping: Rect
	if touch then
		ping = { x = width - 112, y = 44, w = 104, h = 32 }
		block = { x = width - 116, y = height - 248, w = 108, h = 38 }
		dodge = { x = width - 116, y = height - 204, w = 108, h = 38 }
		attack = { x = width - 116, y = height - 160, w = 108, h = 44 }
	else
		attack = { x = width - 112, y = if narrow then 156 else 46, w = 104, h = 32 }
		dodge = { x = width - 112, y = if narrow then 194 else 84, w = 104, h = 32 }
		block = { x = width - 112, y = if narrow then 232 else 122, w = 104, h = 32 }
		ping = { x = if narrow then 198 else width - 112, y = if narrow then 156 else 160, w = 104, h = 32 }
	end

	local clock: Rect
	local status: Rect
	local role: Rect
	if narrow then
		local rightBound = width - 120
		local maxCenterW = math.max(120, rightBound - 198)
		clock = { x = 198, y = 42, w = math.min(202, maxCenterW), h = 32 }
		status = { x = 198, y = 78, w = math.min(240, maxCenterW), h = 32 }
		role = { x = 198, y = 114, w = math.min(190, maxCenterW), h = 32 }
	else
		clock = { x = math.round(width / 2 - 101), y = 6, w = 202, h = 32 }
		status = { x = math.round(width / 2 - 120), y = 42, w = 240, h = 32 }
		role = { x = math.round(width / 2 - 95), y = 80, w = 190, h = 32 }
	end

	local belt: Rect
	local objective: Rect
	local objectiveFull: Rect
	local skip: Rect
	local buildBar: Rect
	if touch then
		local rightLimit = width - 120
		local avail = rightLimit - 8
		belt = {
			x = math.max(8, math.min(math.round(width / 2 - 168), math.floor(rightLimit - 336))),
			y = height - 80,
			w = 336,
			h = 34,
		}
		local skipW = 69
		local gap = 5
		local objW = math.min(322, avail - skipW - gap)
		local totalW = objW + gap + skipW
		local objX = math.max(8, math.min(math.round(width / 2 - totalW / 2), math.floor(rightLimit - totalW)))
		objective = { x = objX, y = height - 42, w = objW, h = 32 }
		skip = { x = objX + objW + gap, y = height - 42, w = skipW, h = 32 }
		local fullW = math.min(352, avail)
		objectiveFull = {
			x = math.max(8, math.min(math.round(width / 2 - fullW / 2), math.floor(rightLimit - fullW))),
			y = height - 42,
			w = fullW,
			h = 32,
		}
		buildBar = {
			x = math.max(4, math.min(math.round(width / 2 - 180), math.floor(width - 116 - 360))),
			y = height - 110,
			w = 360,
			h = 64,
		}
	else
		belt = { x = math.round(width / 2 - 168), y = height - 80, w = 336, h = 34 }
		objective = { x = math.round(width / 2 - 198), y = height - 42, w = 322, h = 32 }
		objectiveFull = { x = math.round(width / 2 - 176), y = height - 42, w = 352, h = 32 }
		skip = { x = math.round(width / 2 + 129), y = height - 42, w = 69, h = 32 }
		buildBar = { x = math.round(width / 2 - 180), y = height - 110, w = 360, h = 64 }
	end

	return {
		narrow = narrow,
		touch = touch,
		hud = hud,
		barStep = barStep,
		barHeight = barHeight,
		sprintY = sprintY,
		sprintH = sprintH,
		condition = condition,
		clock = clock,
		status = status,
		role = role,
		toggle = toggle,
		attack = attack,
		dodge = dodge,
		block = block,
		ping = ping,
		belt = belt,
		objective = objective,
		objectiveFull = objectiveFull,
		skip = skip,
		buildBar = buildBar,
	}
end
