--!strict
local shared = game:GetService("ReplicatedStorage").Shared
local Events = require(shared.Events)
local Rules = require(shared.Rules)
local Match = require(shared.Match)
local Creatures = require(script.Parent.Creatures)
local Session = require(script.Parent.Session)
local Progress = require(script.Parent.Progress)
require(script.Parent.Roles)
local Port = require(script.Parent.Port)
local generateWorld = require(script.Parent.World)
local lighting = game:GetService("Lighting")
local fixedSeed = workspace:GetAttribute("IslandSeed")
local round = 0
while true do
	round += 1
	workspace:SetAttribute("Round", round)
	workspace:SetAttribute("IslandSeed", fixedSeed)
	workspace:SetAttribute("Hostility", 0)
	workspace:SetAttribute("Core", false)
	workspace:SetAttribute("Beacon", false)
	workspace:SetAttribute("Phase", "Puerto")
	lighting.ClockTime = 12
	lighting.FogEnd = 900
	generateWorld()
	local group = Port.waitGroup()
	local cleanups = {}
	for _, p in group do
		table.insert(cleanups, Port.deploy(p))
	end
	local matchId = game:GetService("HttpService"):GenerateGUID(false)
	local start = workspace:GetServerTimeNow()
	local previous = -1
	local elapsed, second = 0, 0
	local pace = if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("FastTest") == true
		then 5
		else 1
	local result: string? = nil
	repeat
		elapsed, second = Match.clock(workspace:GetServerTimeNow() - start, pace)
		local cycle, phase, left = Rules.phase(elapsed)
		local weather = Events.weather(workspace:GetAttribute("IslandSeed"), cycle)
		workspace:SetAttribute("Weather", weather)
		lighting.FogEnd = if weather == "Niebla" then 92 else 900
		workspace:SetAttribute("Cycle", cycle)
		workspace:SetAttribute("Phase", phase)
		workspace:SetAttribute("SecondsLeft", left)
		lighting.ClockTime = Rules.hour(elapsed)
		lighting.OutdoorAmbient = if phase == "Noche"
			then Color3.fromRGB(66, 83, 127)
			else Color3.fromRGB(161, 157, 150)
		if second ~= previous then
			if left > 0 then
				Session.tick(phase == "Noche")
			end
			Creatures.tick(cycle, phase == "Noche", second)
			previous = second
		end
		local alive = 0
		for _, p in group do
			if p.Parent and p:GetAttribute("Playing") then
				alive += 1
			end
		end
		result = Match.result(alive, left == 0, workspace:GetAttribute("Beacon"))
		if not result then
			task.wait(0.25)
		end
	until result
	for _, cleanup in cleanups do
		cleanup()
	end
	for _, p in group do
		if not p.Parent then
			continue
		end
		local outcome = if p:GetAttribute("Playing") then result else "Derrota"
		p:SetAttribute("Buying", true)
		p:SetAttribute("Playing", false)
		p:SetAttribute("Correr", false)
		require(script.Parent.Inventory).reset(p)
		p:SetAttribute("Result", outcome)
		p:SetAttribute("LastNights", math.floor(elapsed / Rules.period))
		p:SetAttribute("LastAnger", workspace:GetAttribute("Hostility"))
	end
	local anger = workspace:GetAttribute("Hostility")
	Creatures.clear()
	workspace.Isla:Destroy()
	for _, p in group do
		if not p.Parent then
			continue
		end
		Progress.finish(
			p,
			matchId,
			p:GetAttribute("Result") == "Victoria",
			math.floor(elapsed / Rules.period),
			anger
		)
		p:SetAttribute("Buying", false)
		task.spawn(function()
			if p.Parent then
				p:LoadCharacterAsync()
			end
		end)
	end
end
