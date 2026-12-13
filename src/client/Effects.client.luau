--!strict
local player = game:GetService("Players").LocalPlayer
local tween = game:GetService("TweenService")
local lighting = game:GetService("Lighting")
local effect = Instance.new("ColorCorrectionEffect", lighting)
local cue = Instance.new("Sound", game:GetService("SoundService"))
cue.SoundId = "rbxasset://sounds/electronicpingshort.wav"
cue.Volume = 0.25
local function update()
	local active = player:GetAttribute("Playing")
	local stress = if active then math.clamp((40 - (player:GetAttribute("Cordura") or 100)) / 40, 0, 1) else 0
	local night = active and workspace:GetAttribute("Phase") == "Noche"
	local red = night and workspace:GetAttribute("Weather") == "Luna roja"
	local tint = if red
		then Color3.fromRGB(255, 154, 145)
		elseif night then Color3.fromRGB(174, 209, 255)
		else Color3.new(1, 1, 1)
	tween
		:Create(effect, TweenInfo.new(0.7), { TintColor = tint, Saturation = -stress * 0.8, Contrast = stress * 0.2 })
		:Play()
end
workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	update()
	if player:GetAttribute("Playing") then
		cue.PlaybackSpeed = if workspace:GetAttribute("Phase") == "Noche" then 0.55 else 1.25
		cue:Play()
	end
end)
player:GetAttributeChangedSignal("Playing"):Connect(update)
player:GetAttributeChangedSignal("Cordura"):Connect(update)
player:GetAttributeChangedSignal("Aviso"):Connect(function()
	if player:GetAttribute("Playing") then
		cue.PlaybackSpeed = 1.6
		cue:Play()
	end
end)
update()
