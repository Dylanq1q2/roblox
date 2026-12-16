--!strict
if not game:GetService("RunService"):IsStudio() then return end
local sts = game:GetService("StudioTestService")
local args = sts:GetTestArgs()
if args ~= "QAStorage2" and args ~= "QAStorage4" then return end
local size = if args == "QAStorage2" then 2 else 4
local stage = "init"
local diagnostics: {string} = {}
local done = false
local function finish(result: string)
	if done then return end
	done = true
	sts:EndTest(result .. " " .. table.concat(diagnostics,"; "))
end
task.delay(100, function() finish("Timeout " .. stage) end)
local function waitFor(name: string, check: () -> boolean, seconds: number?)
	stage = name
	local limit = os.clock() + (seconds or 10)
	repeat
		task.wait(0.1)
		if check() then return end
	until os.clock() > limit
	error(name)
end
local function run()
	local players = game:GetService("Players")
	local rs = game:GetService("ReplicatedStorage")
	local inv = require(game.ServerScriptService.Main.Inventory)
	local qa = Instance.new("RemoteEvent")
	qa.Name = "QAStorage"
	local ready: {[Player]: boolean} = {}
	local saved: {[Player]: string} = {}
	local rejected: {[Player]: number} = {}
	local observing: {[Player]: boolean} = {}
	local active: {[Player]: boolean} = {}
	local held: {[Player]: boolean} = {}
	qa.OnServerEvent:Connect(function(p, status, token)
		if status == "Error" then table.insert(diagnostics,p.Name .. " " .. tostring(token))
		elseif status == "Ready" then ready[p] = true
		elseif status == "Saved" then saved[p] = token
		elseif status == "Changed" then rejected[p] = (rejected[p] or 0) + 1
		elseif status == "Active" then active[p] = true
		elseif status == "Held" then held[p] = true
		elseif status == "Observing" then observing[p] = true end
	end)
	qa.Parent = rs
	waitFor("clients", function()
		local group = players:GetPlayers()
		if #group ~= size then return false end
		for _,p in group do
			if not ready[p] or not p:GetAttribute("Ready") or not p.Character or not p.Character.PrimaryPart then return false end
		end
		return true
	end, 45)
	local group = players:GetPlayers()
	local a,b = group[1],group[2]
	local c,d = group[size-1],group[size]
	task.wait(1.5)
	for i,p in group do
		assert(p.Character):PivotTo(CFrame.new((i-(size+1)/2)*4,8,563))
	end
	task.wait(1)
	local function join(p: Player)
		qa:FireClient(p,"Join")
		waitFor("join " .. p.Name, function() return p:GetAttribute("Queued") == true end)
	end
	for _,p in group do join(p) end
	assert(a:GetAttribute("Captain"))
	qa:FireClient(a,"Leave")
	waitFor("new leader",function() return b:GetAttribute("Captain") == true end)
	task.wait(0.6)
	join(a)
	assert(workspace:GetAttribute("CrewSize1") == size)
	qa:FireClient(b,"Start")
	waitFor("island",function()
		for _,p in group do
			if not p:GetAttribute("Playing") or not p.Character then return false end
		end
		return true
	end, 20)
	task.wait(1)
	for i,p in group do
		assert(p.Character):PivotTo(CFrame.new((i-(size+1)/2)*3,18,10))
	end
	assert(inv.trade(c,{},"Tabla"))
	task.wait(0.8)
	qa:FireClient(c,"Build")
	local structures = workspace.Isla.Structures
	task.wait(1)
	local info = tostring(c:GetAttribute("Aviso")) .. " " .. tostring(assert(c.Character):GetPivot().Position)
	waitFor("build " .. info, function() return structures:FindFirstChild("Cofre") ~= nil end)
	local box = structures.Cofre
	assert(box:IsA("Part"))
	assert(inv.trade(a,{},"Coco") and inv.trade(b,{},"Piedra"))
	waitFor("held coconut",function()
		qa:FireClient(b,"Held")
		return held[b] == true
	end)
	qa:FireClient(a,"Store",box)
	waitFor("store coconut",function() return box:GetAttribute("Stored") == true end)
	assert(not a:GetAttribute("Slot1"))
	local old = box:GetAttribute("Stack1")
	task.wait(0.45)
	qa:FireAllClients("Save",box)
	waitFor("snapshot",function() return saved[c] == old and saved[d] == old and saved[a] == old end)
	for _,p in {c,d} do qa:FireClient(p,"Take",box) end
	waitFor("one winner",function()
		return not box:GetAttribute("Stored") and (rejected[c] or 0) + (rejected[d] or 0) == 1
	end)
	local function coconuts(): number
		local total = 0
		for _,p in group do
			for i=1,20 do
				if p:GetAttribute("Slot"..i) == "Coco" then total += p:GetAttribute("Count"..i) end
			end
		end
		return total
	end
	assert(coconuts() == 1)
	local previous = rejected[a] or 0
	task.wait(0.45)
	qa:FireClient(b,"Store",box)
	waitFor("replace",function() return box:GetAttribute("Stored") == true end)
	local stone = box:GetAttribute("Stack1")
	assert(stone ~= old and not b:GetAttribute("Slot1"))
	qa:FireClient(a,"Take",box)
	waitFor("stale",function() return rejected[a] == previous + 1 end)
	assert(box:GetAttribute("Stack1") == stone and a:GetAttribute("Slot1") ~= "Piedra" and coconuts() == 1)
	local function die()
		local model = assert(d.Character)
		assert(model:FindFirstChildOfClass("Humanoid")).Health = 0
		return model
	end
	local function down()
		observing[d] = nil
		die()
		waitFor("down",function() return workspace.Isla:FindFirstChild("Auxilio") ~= nil end)
		waitFor("observer",function()
			qa:FireClient(d,"Spectate")
			return observing[d] == true
		end)
	end
	d:SetAttribute("Lives",1)
	local oldCharacter = die()
	waitFor("camp",function()
		local model = d.Character
		return model ~= nil and model ~= oldCharacter and model.PrimaryPart ~= nil
			and (model:GetPivot().Position - workspace.Isla.Campamento.Position).Magnitude < 10
			and d:GetAttribute("Lives") == 0 and d:GetAttribute("Playing") == true
	end, 15)
	task.wait(1)
	assert(a.Character):PivotTo(CFrame.new(8,18,0))
	assert(d.Character):PivotTo(CFrame.new(14,18,0))
	task.wait(0.8)
	down()
	local marker = workspace.Isla.Auxilio
	local at = marker.Position
	task.wait(1)
	qa:FireClient(a,"Rescue",marker)
	waitFor("missing bandage",function() return a:GetAttribute("Aviso") == "Necesitas 1 vendaje para reanimar" end)
	assert(marker.Parent and inv.trade(a,{},"Vendaje") and inv.trade(a,{},"Vendaje"))
	local bandage = if a:GetAttribute("Slot1") == "Vendaje" then "Count1" else "Count2"
	assert(a:GetAttribute(bandage) == 2)
	local wall = Instance.new("Part")
	wall.Name = "TestWall"
	wall.Anchored = true
	wall.Size = Vector3.new(1,10,8)
	wall.Position = at:Lerp(assert(a.Character):GetPivot().Position, 0.5)
	wall.Parent = structures
	task.wait(1)
	qa:FireClient(a,"Rescue",marker)
	waitFor("wall",function() return a:GetAttribute("Aviso") == "Acércate sin obstáculos para reanimar" end)
	assert(marker.Parent and a:GetAttribute(bandage) == 2 and not d:GetAttribute("Playing"))
	wall:Destroy()
	task.wait(1)
	qa:FireClient(a,"Rescue",marker)
	waitFor("revive",function()
		if not d:GetAttribute("Playing") or d:GetAttribute("AwaitingRescue") or marker.Parent then return false end
		qa:FireClient(d,"Active")
		return active[d] == true and d.Character ~= nil and (d.Character:GetPivot().Position - at).Magnitude < 6
	end)
	assert(a:GetAttribute(bandage) == 1 and a:GetAttribute("Rescued"))
	down()
	qa:FireClient(d,"Disconnect")
	waitFor("cleanup",function() return #players:GetPlayers() == size-1 and not workspace.Isla:FindFirstChild("Auxilio") end)
	for _,p in players:GetPlayers() do assert(p:GetAttribute("Playing")) end
end
local ok, failure = pcall(run)
finish(if ok then `PASS {size} players, leader, ally, contention, stale, camp, observer, wall, rescue, cleanup` else "FAIL " .. stage .. " " .. tostring(failure))
