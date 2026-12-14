--!strict
local bag = require("../src/shared/Bag")
local items = require("../src/shared/ItemDisplay")
for _, name in bag.items do
	assert(items[name] and items[name].icon ~= "" and items[name].hint ~= "", name)
end
local scale = require("../src/shared/Layout")
local port = require("../src/shared/PortLayout")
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
	local gameScale = scale(w, h, true, false)
	assert(w / gameScale >= 480 - 0.01 and h / gameScale - 80 >= 264)
end
print("Distribución del puerto y accesos rápidos en siete tamaños verificada")
