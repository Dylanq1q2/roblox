--!strict
local P = {}
export type Data = { version: number, coins: number, xp: number, wins: number, best: number, recent: { string } }
function P.new(): Data
	return { version = 1, coins = 0, xp = 0, wins = 0, best = 0, recent = {} }
end
function P.award(data: Data, id: string, won: boolean, nights: number, anger: number): Data
	assert(data.version == 1)
	if table.find(data.recent, id) then
		return data
	end
	local nextData = table.clone(data)
	nextData.recent = table.clone(data.recent)
	table.insert(nextData.recent, id)
	if #nextData.recent > 64 then
		table.remove(nextData.recent, 1)
	end
	nextData.wins += if won then 1 else 0
	nextData.best = math.max(data.best, nights)
	nextData.coins += math.floor((nights * 10 + (if won then 50 else 0)) * (1 + anger / 200))
	nextData.xp += nights * 25 + (if won then 100 else 0)
	return nextData
end
function P.buy(data: Data, id: string): Data
	if data.coins < 20 or table.find(data.recent, id) then
		return data
	end
	local updated = P.award(data, id, false, 0, 0)
	updated.coins -= 20
	return updated
end
return P
