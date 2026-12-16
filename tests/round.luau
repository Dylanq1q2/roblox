--!strict
local Rules = require("../src/shared/Rules")
local Profile = require("../src/shared/Profile")
local Encounter = require("../src/shared/Encounter")
local Match = require("../src/shared/Match")
local Bag = require("../src/shared/Bag")
local Events = require("../src/shared/Events")
local Vitals = require("../src/shared/Vitals")
for _, lives in Match.lives do
	local remaining = lives
	for _ = 1, lives do
		local nextLives, nights = Match.afterDeath(remaining, 3, false)
		assert(nextLives == remaining - 1 and nights == nil)
		remaining = nextLives
	end
	local none, completed = Match.afterDeath(remaining, 3, false)
	assert(none == 0 and completed == 2)
	assert(Match.result(1, false, false) == nil and Match.result(0, false, false) == "Derrota")
end
local _, finalNights = Match.afterDeath(0, 5, true)
assert(finalNights == 5)
for _, pace in { 1, 5 } do
	local dawn = 1200 / pace
	local elapsed, second = Match.clock(dawn + 2.5, pace)
	assert(elapsed == 1200 and second == dawn + 2)
	assert(Match.clock(dawn - 1, pace) == 1200 - pace)
end
for _, count in { 1, 4 } do
	local summoned, beacon = false, false
	local boss = 0
	local food, water, energy, mind = 100, 100, 100, 100
	local stock: Bag.Bag = {}
	for i = 1, 8 do
		assert(Bag.trade(stock, {}, "Coco"))
	end
	for i = 1, 6 do
		assert(Bag.trade(stock, {}, "Mango"))
	end
	local nights = 0
	for second = 0, 1200 do
		local cycle, phase, left = Rules.phase(second)
		local dark = phase == "Noche"
		if dark and left == 75 then
			nights += 1
		end
		if left > 0 then
			food, water, energy, mind = Vitals.tick(food, water, energy, mind, false, dark)
			if Events.weather(42, cycle) == "Lluvia" then
				water = math.min(100, water + 0.45)
			end
			if food < 20 or water < 25 then
				local item = if food < 20 then "Mango" else "Coco"
				assert(Bag.trade(stock, { [item] = 1 }, nil))
				food = math.min(100, food + Bag.food[item][1])
				water = math.min(100, water + Bag.food[item][2])
			end
			assert(food > 0 and water > 0)
		end
		if not summoned and Encounter.awake(cycle, dark, 0) then
			summoned = true
			boss = Encounter.hp(true, count)
		end
		if boss > 0 then
			boss = math.max(0, boss - count)
			beacon = boss == 0
		end
		local outcome = Match.result(count, left == 0, beacon)
		if second < 1200 then
			assert(not outcome)
		else
			assert(outcome == "Victoria")
		end
	end
	local data = Profile.award(Profile.new(), "test", true, nights, 0)
	assert(data.wins == 1 and data.best == 5 and beacon)
end
print("Simulaciones de reglas · 1200 segundos con 1 y 4 participantes")
