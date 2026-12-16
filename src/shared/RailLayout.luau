--!strict
local R = {}
R.top, R.step, R.size, R.pad = 84, 40, 38, 6
R.columnStep = 100
function R.position(index: number, columns: number): (number, number)
	return R.pad + (index - 1) % columns * R.columnStep, R.pad + math.floor((index - 1) / columns) * R.step
end
function R.height(count: number): number
	return R.pad * 2 + (count - 1) * R.step + R.size
end
return table.freeze(R)
