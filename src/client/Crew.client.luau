--!strict
local players=game:GetService("Players")
local player=players.LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("Action",15)
if not remote or not remote:IsA("RemoteEvent") then return end
local function marker(parent: BasePart)
	local tag=Instance.new("BillboardGui",parent)
	tag.Size,tag.StudsOffset,tag.AlwaysOnTop=UDim2.fromOffset(160,28),Vector3.yAxis*4,true
	local text=Instance.new("TextLabel",tag)
	text.BackgroundTransparency,text.Size,text.TextSize=0.25,UDim2.fromScale(1,1),13
	text.BackgroundColor3,text.TextColor3,text.Font=Color3.fromHex("142939"),Color3.fromHex("71FFD5"),Enum.Font.GothamBold
	return text
end
remote.OnClientEvent:Connect(function(event,name,pos)
	if event~="Ping" or not player:GetAttribute("Playing") then return end
	local anchor=Instance.new("Part")
	anchor.Transparency,anchor.Anchored,anchor.CanQuery,anchor.CanCollide,anchor.CanTouch=1,true,false,false,false
	anchor.Position=pos+Vector3.yAxis*4
	anchor.Parent=workspace
	marker(anchor).Text="▼ "..name.." · aquí"
	game:GetService("Debris"):AddItem(anchor,5)
end)
local labels: {[Player]:TextLabel}={}
while task.wait(0.5) do
	for ally,label in labels do
		if not ally.Parent or not ally:GetAttribute("Playing") or not player:GetAttribute("Playing") or not label.Parent then
			if label.Parent then label.Parent:Destroy() end
			labels[ally]=nil
		end
	end
	if not player:GetAttribute("Playing") then continue end
	for _,ally in players:GetPlayers() do
		if ally==player or not ally:GetAttribute("Playing") then continue end
		local h=ally.Character and ally.Character:FindFirstChildOfClass("Humanoid")
		if h and h.RootPart then
			local label=labels[ally] or marker(h.RootPart)
			labels[ally]=label
			label.Text=ally.DisplayName.." · "..math.ceil(h.Health).." PV"
		end
	end
end
