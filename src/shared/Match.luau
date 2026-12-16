--!strict
local M = {}
function M.clock(seconds: number, pace: number): (number, number)
	return math.min(1200, math.floor(seconds * pace)), math.floor(seconds)
end

function M.canRescue(distance: number,self: boolean,medic: boolean,down: boolean): boolean
	return distance<=10 and not self and medic and down
end

-- Lives count remaining respawns. A downed explorer keeps only completed nights.
function M.afterDeath(lives: number, cycle: number, dawn: boolean): (number, number?)
	if lives > 0 then return lives - 1, nil end
	return 0, if dawn then 5 else math.clamp(cycle - 1, 0, 4)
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
M.difficulty = {"Fácil","Normal","Difícil"}
M.lives = {5,3,2}
M.damage = {0.6,1,1.4}
M.modes = {"Expedición","Vigilia"}
export type Booking = {dock: number, capacity: number, difficulty: number, mode: number, code: string}
local function within(n: any, low: number,high: number): boolean
	return type(n)=="number" and n%1==0 and n>=low and n<=high
end
function M.valid(value: any): boolean
	return type(value)=="table" and within(value.dock,1,3) and within(value.capacity,2,4)
		and within(value.difficulty,1,3) and within(value.mode,1,2) and type(value.code)=="string"
		and (value.code=="" or (#value.code==6 and string.match(value.code,"^%d+$")~=nil))
end
function M.allowed(command: string, count: number, index: number?): boolean
	if command == "Solo" then return index == nil end
	if command == "Join" then return not index and M.canJoin(count, true) end
	if command == "Leave" then return index ~= nil end
	return command == "Start" and index == 1 and count >= 2 and count <= 4
end
return M
