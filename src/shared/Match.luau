--!strict
local M = {}
function M.clock(seconds: number, pace: number): (number, number)
	return math.min(1200, math.floor(seconds * pace)), math.floor(seconds)
end

function M.canRescue(distance: number,self: boolean,medic: boolean,down: boolean): boolean
	return distance<=10 and not self and medic and down
end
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
export type Command = "Solo" | "Join" | "Leave" | "Start"
function M.allowed(command: string, count: number, index: number?): boolean
	if command == "Solo" then return index == nil end
	if command == "Join" then return not index and M.canJoin(count, true) end
	if command == "Leave" then return index ~= nil end
	return command == "Start" and index == 1 and count >= 2 and count <= 4
end
return M
