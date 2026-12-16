--!strict
local Bag = require("../src/shared/Bag")
local View = require("../src/shared/StorageView")

local chest: Bag.Bag = { { name = "Coco", count = 1 } }
local first: Bag.Bag = {}
local second: Bag.Bag = { { name = "Piedra", count = 1 } }
local late: Bag.Bag = {}
local slots = View.new()
local pack = View.new()
local coconut = assert(View.update(slots, 1, chest[1]))
local stone = assert(View.update(pack, 1, second[1]))
local name, count, uses = View.read(coconut)
assert(name == "Coco" and count == 1 and not uses)

-- Three clients see a coconut. A takes it, B deposits a stone, C taps the old view.
assert(View.transfer(chest, first, slots, 1, coconut) == "Moved")
assert(not View.update(slots, 1, chest[1]))
assert(View.transfer(second, chest, pack, 1, stone) == "Moved")
local replacement = assert(View.update(slots, 1, chest[1]))
assert(View.transfer(chest, late, slots, 1, coconut) == "Changed")
assert(not next(late) and not next(second) and first[1].name == "Coco" and chest[1].name == "Piedra")

-- Even an identical refill gets a new revision. Unrelated slots remain usable.
assert(View.transfer(chest, second, slots, 1, replacement) == "Moved")
assert(not View.update(slots, 1, chest[1]))
local returned = assert(View.update(pack, 1, second[1]))
assert(View.transfer(second, chest, pack, 1, stone) == "Changed")
assert(View.transfer(second, chest, pack, 1, returned) == "Moved")
local refill = assert(View.update(slots, 1, chest[1]))
assert(refill ~= replacement and View.transfer(chest, late, slots, 1, replacement) == "Changed")
chest[2] = { name = "Piedra", count = 2 }
local pair = assert(View.update(slots, 2, chest[2]))
assert(pair ~= refill and View.update(slots, 1, chest[1]) == refill)
assert(View.transfer(chest, late, slots, 1, pair) == "Changed")
assert(View.transfer(chest, late, slots, 2, pair) == "Moved")
assert(View.transfer(chest, late, slots, 2, pair) == "Changed")
assert(View.update(slots, 2, chest[2]) ~= pair)
assert(late[1].count == 1 and chest[2].count == 1)

-- A moved or worn tool cannot be swapped out under a pending deposit.
second[25] = { name = "Caña", count = 1, uses = 7 }
local tool = assert(View.update(pack, 25, second[25]))
assert(View.transfer(second, chest, pack, 25, tool) == "Changed")
second[-5] = { name = "Mochila", count = 1 }
second[25] = { name = "Caña", count = 1, uses = 6 }
local worn = assert(View.update(pack, 25, second[25]))
local toolName, _, remaining = View.read(worn)
assert(toolName == "Caña" and remaining == 6)
assert(View.transfer(second, chest, pack, 25, tool) == "Changed")
assert(View.transfer(second, chest, pack, 25, worn) == "Moved")
assert(chest[3].uses == 6 and not second[25])

for _, index in { -1, 0, 1.5, 21, math.huge, 0/0 } do
	assert(View.transfer(chest, first, slots, index, refill) == "Changed")
end
assert(View.transfer(chest, first, slots, 1, nil) == "Changed")
assert(View.transfer(chest, first, slots, 1, {}) == "Changed")
assert(not View.read("Coco ×1"))
for i = 1, 20 do first[i] = { name = "Coco", count = 10 } end
assert(View.transfer(chest, first, slots, 1, refill) == "Full")
assert(chest[1].count == 1 and first[1].count == 10 and not first[21])
print("Cofre compartido, reposición, desgaste y transferencias desde vistas obsoletas verificados")
