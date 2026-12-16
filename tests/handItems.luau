--!strict
local Bag = require("../src/shared/Bag")
local Plans = require("../src/shared/Plans")
local HandItems = require("../src/shared/HandItems")

for _, name in Bag.items do
	local visual = HandItems.forItem(name)
	assert(visual.shape ~= "" and #visual.size == 3 and visual.primary ~= "", name)
end

for _, name in Plans.names do
	local info = HandItems.planInfo(name)
	assert(info.icon ~= "" and info.summary ~= "", name)
end

local ordered = HandItems.sortPlans(
	Plans.names,
	nil,
	true,
	function(id: number)
		return id == 1 or id == 14
	end,
	Plans.build,
	function(id: number)
		return Plans.level[id] or 1
	end,
	false
)
assert(ordered[1] == 1 and ordered[2] == 14)

local function levelOf(id: number): number
	return Plans.level[id] or 1
end

local buildOnly = HandItems.sortPlans(
	Plans.names,
	true,
	true,
	function(id: number)
		return id == 1 or id == 14
	end,
	Plans.build,
	levelOf,
	false
)
assert(buildOnly[1] == 14 and table.find(buildOnly, 1) == nil)
for _, id in buildOnly do
	assert(Plans.build(id), Plans.names[id])
end

local itemsOnly = HandItems.sortPlans(
	Plans.names,
	false,
	true,
	function(id: number)
		return id == 1 or id == 14
	end,
	Plans.build,
	levelOf,
	false
)
assert(itemsOnly[1] == 1 and table.find(itemsOnly, 14) == nil)
for _, id in itemsOnly do
	assert(not Plans.build(id), Plans.names[id])
end

local allBuilds = HandItems.sortPlans(
	Plans.names,
	true,
	false,
	function(_)
		return false
	end,
	Plans.build,
	levelOf,
	false
)
local allItems = HandItems.sortPlans(
	Plans.names,
	false,
	false,
	function(_)
		return false
	end,
	Plans.build,
	levelOf,
	false
)
assert(#allBuilds + #allItems == #Plans.names)
assert(table.find(allBuilds, 26) ~= nil and table.find(allItems, 65) ~= nil)

local function beaconHighLevel(id: number): number
	return if id == 17 then 5 else (Plans.level[id] or 1)
end
local withoutCore = HandItems.sortPlans(
	Plans.names,
	true,
	true,
	function(_)
		return false
	end,
	Plans.build,
	beaconHighLevel,
	false
)
assert(table.find(withoutCore, 17) == nil)

local withCoreIncluded = HandItems.sortPlans(
	Plans.names,
	true,
	true,
	function(_)
		return false
	end,
	Plans.build,
	beaconHighLevel,
	true
)
assert(table.find(withCoreIncluded, 17) ~= nil)

local withCoreReady = HandItems.sortPlans(
	Plans.names,
	true,
	true,
	function(id: number)
		return id == 17
	end,
	Plans.build,
	beaconHighLevel,
	true
)
assert(withCoreReady[1] == 17)

print("Modelos 3D en mano y ordenación de recetas verificados")
