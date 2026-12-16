--!strict
local V = {}

export type Manifest = {
	trip: string,
	origin: string,
	crew: {number},
	difficulty: number,
	mode: number,
}
export type Room = {key: string, value: number}

local function validId(value: any): boolean
	return type(value) == "number" and value > 0 and value <= 9007199254740991 and value % 1 == 0
end

-- A packaged pair must not silently run against a different place or universe.
function V.correctPlace(universe: number, place: number, expected: any, lobby: any, island: any, inLobby: boolean): boolean
	return validId(expected) and validId(lobby) and validId(island) and lobby ~= island
		and universe == expected and place == (if inLobby then lobby else island)
end

-- Only the server checks the source universe, place and reserved server.
-- The first valid arrival fixes the roster and settings for the whole round.
function V.admits(data: any, userId: number, expected: Manifest?): boolean
	if type(data) ~= "table" or type(data.trip) ~= "string" or data.trip == ""
		or type(data.origin) ~= "string" or data.origin == "" or type(data.crew) ~= "table"
		or (data.mode ~= 1 and data.mode ~= 2)
		or (data.difficulty ~= 1 and data.difficulty ~= 2 and data.difficulty ~= 3) then
		return false
	end
	local crew = data.crew
	local n = #crew
	if n < 1 or n > 4 then return false end
	if expected and (data.trip ~= expected.trip or data.origin ~= expected.origin
		or data.mode ~= expected.mode or data.difficulty ~= expected.difficulty or n ~= #expected.crew) then
		return false
	end
	local seen: {[number]: boolean} = {}
	for index, id in crew do
		if type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > n
			or type(id) ~= "number" or id <= 0 or id % 1 ~= 0 or seen[id]
			or (expected and expected.crew[index] ~= id) then return false end
		seen[id] = true
	end
	for i = 1, n do
		if crew[i] == nil then return false end
	end
	return seen[userId] == true
end

function V.destination(rooms: {Room}, origin: string, size: number): string?
	if size < 1 or size > 4 or size % 1 ~= 0 then return nil end
	for _, room in rooms do
		if type(room.key) == "string" and room.key ~= "" and room.key ~= origin
			and type(room.value) == "number" and room.value >= size then
			return room.key
		end
	end
	return nil
end

return table.freeze(V)
