--!strict
local M = {}
function M.result(alive: number, dawn: boolean, beacon: boolean): string?
	if alive == 0 then
		return "Derrota"
	end
	if dawn and beacon then
		return "Victoria"
	end
	return nil
end
function M.canJoin(n: number, waiting: boolean): boolean
	return waiting and n < 4
end
return M
