--!strict
local players = game:GetService("Players")
players.CharacterAutoLoads = false
if not require(script.Parent.Deployment)(false) then return end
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
local Travel = require(script.Parent.Travel)
workspace:SetAttribute("ReservedRound", Travel.enabled)
if Travel.enabled then
	-- The shared HUD expects this channel, but islands never accept bookings.
	local board = Instance.new("RemoteEvent")
	board.Name = "Board"
	board.Parent = game:GetService("ReplicatedStorage")
else
	Port.open()
end
local lighting = game:GetService("Lighting")
local fixedSeed = workspace:GetAttribute("IslandSeed")
local round = 0
while true do
	round += 1
	workspace:SetAttribute("Round", round)
	workspace:SetAttribute("IslandSeed", fixedSeed)
	workspace:SetAttribute("Hostility", 0)
	workspace:SetAttribute("Harvests",0)
	workspace:SetAttribute("Core", false)
	workspace:SetAttribute("Beacon", false)
	workspace:SetAttribute("Phase", "Puerto")
	workspace:SetAttribute("Weather","Despejado")
	workspace:SetAttribute("Cycle",0)
	workspace.GlobalWind = Vector3.new(7,0,3)
	lighting.ClockTime = 17.4
	lighting.OutdoorAmbient = Color3.fromRGB(144, 151, 165)
	lighting.FogEnd = 900
	local group = if Travel.enabled then Travel.arrive() else Port.waitGroup()
	if #group == 0 then break end
	if workspace:GetAttribute("Mode")==2 then workspace:SetAttribute("Hostility",61) end
	task.wait(0.5)
	local applyWeather = generateWorld()
	local cleanups = {}
	local spawnPoint = Port.islandSpawn()
	for _, p in group do
		if p.Parent then table.insert(cleanups, Port.deploy(p, spawnPoint)) end
	end
	local matchId = game:GetService("HttpService"):GenerateGUID(false)
	local start = workspace:GetServerTimeNow()
	local previous = -1
	local elapsed, second = 0, 0
	local pace = if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("FastTest") == true
		then 5
		else 1
	local result: string? = nil
	local weather = "Despejado"
	repeat
		elapsed, second = Match.clock(workspace:GetServerTimeNow() - start, pace)
		local cycle, phase, left = Rules.phase(elapsed)
		if workspace:GetAttribute("Cycle") ~= cycle then
			if cycle>1 and (workspace:GetAttribute("Harvests") or 0)<5 then
				workspace:SetAttribute("Hostility",math.max(0,workspace:GetAttribute("Hostility")-6))
			end
			workspace:SetAttribute("Harvests",0)
			weather = Events.forecast(workspace:GetAttribute("IslandSeed"),cycle,workspace:GetAttribute("Hostility"))
			applyWeather(weather,cycle)
			workspace.GlobalWind = Vector3.new(if weather=="Viento" or weather=="Tormenta" then 55 else 7,0,3)
		end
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
	for _, p in group do
		if p.Parent then p:SetAttribute("Ending", true) end
	end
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
		if p:GetAttribute("LastNights") == nil then
			p:SetAttribute("LastNights", math.floor(elapsed / Rules.period))
		end
		p:SetAttribute("LastAnger", workspace:GetAttribute("Hostility"))
	end
	local anger = workspace:GetAttribute("Hostility")
	Creatures.clear()
	for _, p in group do
		if not p.Parent then
			continue
		end
		local previousMission = p:GetAttribute("MissionDay")
		local coins, xp = p:GetAttribute("Coins"), p:GetAttribute("XP")
		Progress.finish(
			p,
			matchId,
			p:GetAttribute("Result") == "Victoria",
			p:GetAttribute("LastNights"),
			anger
		)
		p:SetAttribute("MissionCompleted", p:GetAttribute("MissionDay") ~= previousMission)
		p:SetAttribute("PrizeCoins", p:GetAttribute("Coins") - coins)
		p:SetAttribute("PrizeXP", p:GetAttribute("XP") - xp)
	end
	-- Keep the island under the crew until everyone has seen their result.
	local untilTime = workspace:GetServerTimeNow() + 6
	for _, p in group do
		if p.Parent then p:SetAttribute("ResultsUntil", untilTime) end
	end
	task.wait(6)
	if Travel.enabled then
		Travel.returnToPort(group)
		break
	end
	for _, p in group do
		if p.Parent then Port.returnLocal(p) end
	end
	workspace.Isla:Destroy()
	require(script.Parent.Landscape).clear()
end
