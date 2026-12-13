--!strict
local Session = require(script.Parent.Session)
local previous = -1
local generateWorld = require(script.Parent.World)
generateWorld()
local Rules = require(game:GetService("ReplicatedStorage").Shared.Rules)
local lighting = game:GetService("Lighting")
local start = workspace:GetServerTimeNow()
while true do
	local elapsed = math.floor(workspace:GetServerTimeNow() - start)
	local cycle, phase, left = Rules.phase(elapsed)
	workspace:SetAttribute("Cycle", cycle)
	workspace:SetAttribute("Phase", phase)
	workspace:SetAttribute("SecondsLeft", left)
	lighting.ClockTime = if phase == "Noche" then 0 elseif phase == "Atardecer" then 18 else 10
	if left == 0 then break end
	if elapsed ~= previous then Session.tick(phase == "Noche") previous = elapsed end
	task.wait(0.25)
end
