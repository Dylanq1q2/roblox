--!strict
local Style = require(script.Parent.Style)
local profile = require(game:GetService("ReplicatedStorage").Shared.Profile)
local player = game:GetService("Players").LocalPlayer
local hex = Color3.fromHex

-- Keep the harbor gate and the player's silhouette unobstructed.
return function(port: TextButton, score: TextButton, mission: TextButton)
	port.Name, score.Name, mission.Name = "Expedition", "Profile", "Mission"
	for _, label in {port,score} do
		label.AutoButtonColor, label.Selectable, label.Interactable = false, false, false
		label.Text = ""
	end
	port.AnchorPoint = Vector2.new(0.5, 0)
	port.Position = UDim2.new(0.5,0,0,12)
	port.Size = UDim2.fromOffset(274,62)
	Style.eye(port,36,31,44)
	local heading = Style.label(port,"Brand","WILDLANDS",26,"FFF0CA")
	heading.Font = Enum.Font.GothamBlack
	heading.Position, heading.Size = UDim2.fromOffset(62,20), UDim2.fromOffset(196,33)
	local kicker = Style.label(port,"Overline","T  H  E",11,"8EF4CA")
	kicker.Size, kicker.Position = UDim2.fromOffset(196,16), UDim2.fromOffset(62,7)
	for _, x in {82,190} do
		local rule = Instance.new("Frame", port)
		rule.Size,rule.Position = UDim2.fromOffset(48,1), UDim2.fromOffset(x,15)
		rule.BackgroundColor3,rule.BorderSizePixel = hex("DBAD68"),0
	end
	Style.card(score)
	local level = Style.label(score,"Level","",14,"FFF0D0")
	local gold = Style.label(score,"Balance","",14,"FFCF7C")
	local stats = Style.label(score,"Records","",11,"BDDCD4")
	level.TextXAlignment, gold.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	level.Font, gold.Font = Enum.Font.GothamBlack, Enum.Font.GothamBlack
	local track = Style.meter(score,"65ECC4")
	local missionText = Style.label(mission,"Objective","Sobrevive 3 noches",13,"FFEFCE")
	missionText.Size, missionText.Position = UDim2.new(1,0,0,20), UDim2.fromOffset(0,23)
	local function update(compact: boolean, expanded: boolean, done: boolean, outcome: string?)
		local xp, coins = player:GetAttribute("XP") or 0, player:GetAttribute("Coins") or 0
		local message = outcome and outcome ~= "Derrota" and outcome ~= "Victoria" and outcome ~= ""
		port.Visible = not expanded and (not compact or message == true)
		port.Size = UDim2.fromOffset(if message then 338 else 274,62)
		port.Position = UDim2.new(0.5,0,0,if compact then 54 else 12)
		heading.Text = if message then outcome or "" else "WILDLANDS"
		heading.Size = UDim2.fromOffset(if message then 262 else 196, if message then 50 else 33)
		heading.Position = UDim2.fromOffset(62,if message then 6 else 20)
		heading.TextSize,heading.TextWrapped = if message then 13 else 26,true
		kicker.Visible = not message
		for _,node in port:GetChildren() do
			if node.Name == "Frame" and node:IsA("Frame") then node.Visible = not message end
		end
		score.Position = if compact then UDim2.new(1,-214,0,6) else UDim2.fromOffset(16,12)
		score.Size = UDim2.fromOffset(if compact then 206 else 224, if compact then 36 else 62)
		level.Position, level.Size = UDim2.fromOffset(12,if compact then 3 else 6), UDim2.fromOffset(89,22)
		gold.Position, gold.Size = UDim2.new(1,-124,0,if compact then 3 else 6), UDim2.fromOffset(111,22)
		level.Text = "NIVEL  "..profile.level(xp)
		gold.Text = "◆  "..coins.." monedas"
		stats.Visible = not compact
		stats.Size,stats.Position = UDim2.new(1,0,0,18), UDim2.fromOffset(0,28)
		stats.Text = string.format("%d XP   ·   %d victorias   ·   Récord %d", xp, player:GetAttribute("Wins") or 0, player:GetAttribute("Best") or 0)
		Style.fill(track, profile.progress(xp))
		missionText.Visible = not compact
		missionText.Text = if done then "Premio recibido" else "Sobrevive 3 noches seguidas"
		mission.TextYAlignment = if compact then Enum.TextYAlignment.Center else Enum.TextYAlignment.Top
		mission.TextSize = if compact then 12 else 13
		mission.Text = if compact then (if done then "✓ Misión completada" else "Misión · 3 noches · +25 XP")
			else (if done then "\n✓  MISIÓN COMPLETADA" else "\nMISIÓN DIARIA    +25 XP")
	end
	return update
end
