--!strict
local bag = require("../src/shared/Bag")
local items = require("../src/shared/ItemDisplay")
for _, name in bag.items do
	assert(items[name] and items[name].icon ~= "" and items[name].hint ~= "", name)
end
local scale = require("../src/shared/Layout")
local port = require("../src/shared/PortLayout")
local rail = require("../src/shared/RailLayout")
local island = require("../src/shared/IslandLayout")
local expectedRailHeights = { 50, 90, 130, 170, 210, 250 }
for count = 1, 6 do
	assert(rail.height(count) == expectedRailHeights[count], "RailLayout.height " .. tostring(count))
end
for _, size in { {320, 568}, {568, 320}, {620, 348}, {759, 424}, {760, 424}, {1280, 720}, {1920, 1080} } do
	local w, h = size[1], size[2]
	local factor = scale(w, h, false, false)
	local width, height = w / factor, h / factor
	local p = port(width, height)
	assert(p.controls > 116 and p.controls + 190 <= width)
	assert(p.mission + 222 <= width and p.motionY + 32 <= height)
	assert(p.playY + 48 <= height and p.playY >= 190)
	assert(p.play + 190 <= p.mission or p.playY + 48 < p.missionY)
	assert(p.missionY + 42 < p.motionY)
	assert(rail.top + rail.height(6) <= height)
	local gameScale = scale(w, h, true, false)
	assert(w / gameScale >= 480 - 0.01 and h / gameScale - 80 >= 264)
	local openScale = scale(w, h, true, true)
	assert(w / openScale >= 560 - 0.01 and h / openScale >= 348 - 0.01)
	assert(544 * openScale <= w + 0.01 and 320 * openScale <= h + 0.01)
end
for _, size in { {480, 320}, {568, 320}, {750, 381}, {760, 424}, {1024, 768} } do
	local w, h = size[1], size[2]
	local factor = scale(w, h, false, false, true)
	local width, height = w / factor, h / factor
	local p = port(width, height, true)
	local right = 8 + 108 + rail.columnStep * 2
	assert(right < p.controls and p.controls + 190 <= width)
	assert(p.mission + 222 <= width and p.motionY + 32 <= height)
	assert(p.playY > rail.top + rail.height(2) and p.play + 190 <= width)
	assert(p.play == width / 2 - 95 and p.playY + 48 <= height)
	assert(width - 368 > 120 and p.mission + 200 <= p.motion and p.motion + 102 <= right)
	assert(p.motionY + 32 <= rail.top and p.missionY + 32 <= rail.top)
	-- Keep the lower half of the touch screen clear beneath the left panel.
	assert(rail.top + rail.height(2) <= height / 2 + 0.01)
	for i = 1, 6 do
		local x, y = rail.position(i, 3)
		assert(x == 6 + (i - 1) % 3 * 100 and y == (if i <= 3 then 6 else 46))
		assert(8 + x + 96 <= right and y + rail.size <= rail.height(2))
		local oldX, oldY = rail.position(i, 1)
		assert(oldX == rail.pad and oldY == rail.pad + (i - 1) * rail.step)
	end
end

type Rect = { x: number, y: number, w: number, h: number }
local function overlaps(a: Rect, b: Rect): boolean
	return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end
local function assertInside(r: Rect, width: number, height: number, label: string)
	assert(r.x >= 0 and r.y >= 0 and r.x + r.w <= width and r.y + r.h <= height, label)
end

local islandSizes = {
	{320, 568},
	{480, 320},
	{568, 320},
	{620, 348},
	{640, 360},
	{667, 375},
	{750, 381},
	{759, 424},
	{760, 424},
	{1024, 768},
	{1280, 720},
	{1920, 1080},
}
for _, touch in { false, true } do
	for _, size in islandSizes do
		local w, h = size[1], size[2]
		local factor = scale(w, h, true, false)
		local width, height = w / factor, h / factor
		local tag = string.format("%dx%d touch=%s", w, h, tostring(touch))
		local l = island(width, height, touch)
		assert(l.narrow == (width < 640) and l.touch == touch, tag)

		local hudBottom = l.hud.y + l.condition.y + l.condition.h
		local hudGroup: Rect = {
			x = l.hud.x,
			y = l.hud.y,
			w = math.max(l.hud.w, l.condition.x + l.condition.w),
			h = l.condition.y + l.condition.h,
		}
		local rects: { { name: string, rect: Rect } } = {
			{ name = "hud+condition", rect = hudGroup },
			{ name = "clock", rect = l.clock },
			{ name = "status", rect = l.status },
			{ name = "role", rect = l.role },
			{ name = "toggle", rect = l.toggle },
			{ name = "ping", rect = l.ping },
			{ name = "attack", rect = l.attack },
			{ name = "dodge", rect = l.dodge },
			{ name = "block", rect = l.block },
			{ name = "belt", rect = l.belt },
			{ name = "objective", rect = l.objective },
			{ name = "skip", rect = l.skip },
		}
		for _, entry in rects do
			assertInside(entry.rect, width, height, tag .. " " .. entry.name)
		end
		assertInside(l.objectiveFull, width, height, tag .. " objectiveFull")
		assertInside(l.buildBar, width, height, tag .. " buildBar")

		for i = 1, #rects do
			for j = i + 1, #rects do
				assert(
					not overlaps(rects[i].rect, rects[j].rect),
					string.format("%s overlap %s vs %s", tag, rects[i].name, rects[j].name)
				)
			end
		end
		for _, other in {
			{ name = "belt", rect = l.belt },
			{ name = "hud+condition", rect = hudGroup },
			{ name = "attack", rect = l.attack },
			{ name = "dodge", rect = l.dodge },
			{ name = "block", rect = l.block },
			{ name = "ping", rect = l.ping },
			{ name = "toggle", rect = l.toggle },
			{ name = "clock", rect = l.clock },
			{ name = "status", rect = l.status },
			{ name = "role", rect = l.role },
		} do
			assert(not overlaps(l.objectiveFull, other.rect), tag .. " objectiveFull vs " .. other.name)
		end

		for _, other in {
			{ name = "hud+condition", rect = hudGroup },
			{ name = "clock", rect = l.clock },
			{ name = "status", rect = l.status },
			{ name = "toggle", rect = l.toggle },
			{ name = "objective", rect = l.objective },
			{ name = "objectiveFull", rect = l.objectiveFull },
			{ name = "skip", rect = l.skip },
		} do
			assert(not overlaps(l.buildBar, other.rect), tag .. " buildBar vs " .. other.name)
		end

		if touch then
			assert(hudBottom <= 206, tag .. " hudBottom=" .. tostring(hudBottom))
			assert(l.attack.h >= 38 and l.dodge.h >= 38 and l.block.h >= 38, tag .. " touch button height")
			local jumpZone: Rect = { x = width - 116, y = height - 116, w = 116, h = 116 }
			for _, entry in {
				{ name = "belt", rect = l.belt },
				{ name = "objective", rect = l.objective },
				{ name = "objectiveFull", rect = l.objectiveFull },
				{ name = "skip", rect = l.skip },
				{ name = "attack", rect = l.attack },
				{ name = "dodge", rect = l.dodge },
				{ name = "block", rect = l.block },
				{ name = "ping", rect = l.ping },
				{ name = "toggle", rect = l.toggle },
				{ name = "buildBar", rect = l.buildBar },
			} do
				assert(not overlaps(entry.rect, jumpZone), tag .. " jumpZone vs " .. entry.name)
			end
		end
	end
end

print("Distribución del puerto, accesos rápidos, isla y zona del joystick táctil verificadas")
