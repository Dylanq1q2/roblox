--!strict
if not game:GetService("RunService"):IsStudio() then return end
local players = game:GetService("Players")
local p = players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local action = rs:WaitForChild("Action") :: RemoteEvent
local board = rs:WaitForChild("Board") :: RemoteEvent
local qa = rs:WaitForChild("QAStorage") :: RemoteEvent
local booking = {dock=1, capacity=4, difficulty=2, mode=1, code=""}
local saved: string? = nil
local prompts = game:GetService("ProximityPromptService")
local visible: {[ProximityPrompt]: boolean} = {}
prompts.PromptShown:Connect(function(prompt) visible[prompt] = true end)
prompts.PromptHidden:Connect(function(prompt) visible[prompt] = nil end)
board.OnClientEvent:Connect(function(message) qa:FireServer("Error", tostring(message)) end)
action.OnClientEvent:Connect(function(kind, _, _, status)
	if kind == "BoxResult" then qa:FireServer(status) end
end)
qa.OnClientEvent:Connect(function(command: string, target: Part?)
	if command == "Join" or command == "Leave" or command == "Start" then
		board:FireServer(command, booking)
	elseif command == "Build" then
		action:FireServer("Plan", 15, Vector3.new(0,12,16), 0, 1)
	elseif command == "Store" then
		action:FireServer("Box", target, 1, true, p:GetAttribute("Stack1"))
	elseif command == "Save" and target then
		saved = target:GetAttribute("Stack1")
		if saved then qa:FireServer("Saved", saved) end
	elseif command == "Take" then
		action:FireServer("Box", target, 1, false, saved)
	elseif command == "Held" then
		for _, ally in players:GetPlayers() do
			local prop = ally.Character and ally.Character:FindFirstChild("AllyHeldProp", true)
			if ally ~= p and prop and prop:GetAttribute("ItemName") == "Coco" then qa:FireServer("Held") end
		end
	elseif command == "Rescue" then
		local marker = target or workspace.Isla:WaitForChild("Auxilio", 5)
		assert(marker and marker:IsA("Part"))
		local prompt = marker:WaitForChild("ProximityPrompt", 5)
		assert(prompt and prompt:IsA("ProximityPrompt"))
		local camera = assert(workspace.CurrentCamera)
		local mode = camera.CameraType
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, marker.Position)
		task.wait(0.6)
		if not visible[prompt] then
			camera.CameraType = mode
			qa:FireServer("Error", "Auxilio oculto")
			return
		end
		prompt:InputHoldBegin()
		task.wait(prompt.HoldDuration + 0.5)
		if prompt.Parent then prompt:InputHoldEnd() end
		camera.CameraType = mode
	elseif command == "Active" then
		local camera = workspace.CurrentCamera
		if camera and p.Character and camera.CameraSubject == p.Character:FindFirstChildOfClass("Humanoid")
			and p.CameraMode == Enum.CameraMode.LockFirstPerson and p:GetAttribute("Playing") then
			qa:FireServer("Active")
		end
	elseif command == "Spectate" then
		local camera = workspace.CurrentCamera
		local h = camera and camera.CameraSubject
		local ally = h and h.Parent and h.Parent:IsA("Model") and players:GetPlayerFromCharacter(h.Parent)
		if ally and ally ~= p and ally:GetAttribute("Playing") and p.CameraMode == Enum.CameraMode.Classic
			and p:GetAttribute("AwaitingRescue") and not p:GetAttribute("Queued") then qa:FireServer("Observing") end
	elseif command == "Disconnect" then
		game:GetService("StudioTestService"):LeaveTest()
	end
end)
qa:FireServer("Ready")
