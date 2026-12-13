--!strict
local Events=require(game:GetService("ReplicatedStorage").Shared.Events)
local Creatures=require(script.Parent.Creatures)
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
	local weather=Events.weather(workspace:GetAttribute("IslandSeed"),cycle)
	workspace:SetAttribute("Weather",weather)
	lighting.FogEnd=if weather=="Niebla" then 92 else 900
	workspace:SetAttribute("Cycle", cycle)
	workspace:SetAttribute("Phase", phase)
	workspace:SetAttribute("SecondsLeft", left)
	lighting.ClockTime = Rules.hour(elapsed)
	lighting.OutdoorAmbient = if phase=="Noche" then Color3.fromRGB(66,83,127) else Color3.fromRGB(161,157,150)
	if left == 0 then break end
	if elapsed ~= previous then Session.tick(phase == "Noche") Creatures.tick(cycle,phase=="Noche",elapsed) previous = elapsed end
	task.wait(0.25)
end
