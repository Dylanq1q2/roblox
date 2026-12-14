--!strict
local P = {}
export type Data = {
	journal: {[string]:number}?,
	days: { [string]: number }?,
	streak: number?,
	version: number,
	coins: number,
	xp: number,
	wins: number,
	best: number,
	recent: { string },
}
local function natural(n: any): boolean
	return type(n) == "number" and n >= 0 and n % 1 == 0 and n <= 9007199254740991
end

function P.valid(value: any): boolean
	if type(value) ~= "table" or value.version ~= 1 or type(value.recent) ~= "table" then return false end
	for _, key in { "coins", "xp", "wins", "best" } do
		if not natural(value[key]) then return false end
	end
	if value.streak ~= nil and not natural(value.streak) then return false end
	if value.journal~=nil then
		if type(value.journal)~="table" then return false end
		for k,v in value.journal do
			if type(k)~="string" or #k>50 or not natural(v) then return false end
		end
	end
	if value.days ~= nil then
		if type(value.days) ~= "table" then return false end
		for key, day in value.days do
			if key ~= "Daily" and key ~= "Chest" and key ~= "Spin" and key ~= "Mission" then return false end
			if not natural(day) then return false end
		end
	end
	local count = 0
	for key, id in value.recent do
		if not natural(key) or key < 1 or key > 64 or type(id) ~= "string" or id == "" then return false end
		count += 1
	end
	for i = 1, count do
		if value.recent[i] == nil then return false end
	end
	return true
end

function P.level(xp: number): number
	return math.clamp(1 + math.floor(xp / 200), 1, 100)
end
function P.progress(xp: number): number
	return if P.level(xp) == 100 then 1 else xp % 200 / 200
end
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
function P.finish(data: Data, id: string, won: boolean, nights: number, anger: number, day: number): Data
	local updated = P.award(data, id, won, nights, anger)
	local days: { [string]: number } = data.days or {}
	if updated ~= data and nights >= 3 and (days.Mission or -1) < day then
		local copy = table.clone(days)
		copy.Mission = day
		updated.days = copy
		updated.xp += 25
	end
	return updated
end
export type Trip = {role:string, zones:{string}, rescued:boolean}
function P.record(data: Data,id: string,won: boolean,nights: number,anger: number,day: number,trip: Trip): Data
	local updated=P.finish(data,id,won,nights,anger,day)
	if updated==data then return data end
	local journal: {[string]:number}=table.clone(data.journal or {})
	updated.journal=journal
	local week=math.floor((day+3)/7)
	if (journal.week or 0)<week then
		journal.week=week
		journal.nights=0
	end
	local prev=journal.nights or 0
	if journal.week==week then
		journal.nights=prev+nights
		if prev<10 and journal.nights>=10 then updated.coins+=60 end
	end
	for _,zone in trip.zones do
		if not journal[zone] then
			journal[zone]=1
			journal.visited=(journal.visited or 0)+1
			updated.xp+=10
		end
	end
	if trip.rescued then
		journal.rescues=(journal.rescues or 0)+1
		updated.xp+=15
	end
	local key="Role"..trip.role
	journal[key]=(journal[key] or 0)+nights
	return updated
end
function P.buy(data: Data, id: string): Data
	if data.coins < 20 or table.find(data.recent, id) then
		return data
	end
	local updated = P.award(data, id, false, 0, 0)
	updated.coins -= 20
	return updated
end
P.wheel = { 5, 10, 15, 20, 25, 50 }
function P.claim(data: Data, kind: string, day: number, index: number): Data
	if kind ~= "Daily" and kind ~= "Spin" and kind ~= "Chest" then
		return data
	end
	local days: { [string]: number } = data.days or {}
	if (days[kind] or -1) >= day then
		return data
	end
	local updated = table.clone(data)
	local copy = table.clone(days)
	copy[kind] = day
	updated.days = copy
	if kind == "Daily" then
		local streak = if days.Daily == day - 1 then (data.streak or 0) + 1 else 1
		updated.streak = streak
		updated.coins += 10 + 5 * ((streak - 1) % 7)
	elseif kind == "Spin" then
		updated.coins += P.wheel[index]
	else
		updated.xp += 25
		updated.coins += 10
	end
	return updated
end
return P
