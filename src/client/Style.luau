--!strict
local Tween = game:GetService("TweenService")
local hex = Color3.fromHex
local Audio = require(script.Parent.Audio)
local Style = { reduced = false, quality = 2 }

function Style.edge(item: GuiObject, color: string, thickness: number)
	local line = Instance.new("UIStroke")
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.Color = hex(color)
	line.Thickness = thickness
	line.Transparency = 0.32
	line.Parent = item
	return line
end

function Style.surface(item: GuiObject, color: string)
	item.BackgroundColor3 = hex(color)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(hex("FFFFFF"), hex("BAC9DF"))
	shade.Parent = item
end

function Style.card(item: GuiObject)
	Style.surface(item, "123448")
	Style.edge(item, "53E4CA", 1.5)
end

function Style.button(item: TextButton, color: string, rim: string)
	Style.surface(item, color)
	local edge = Style.edge(item, rim, 1.5)
	item.Font = Enum.Font.GothamBlack
	local function focus(active: boolean)
		edge.Transparency = if active then 0 else 0.32
		edge.Thickness = if active then 2.5 else 1.5
	end
	item.SelectionGained:Connect(function() focus(true) end)
	item.SelectionLost:Connect(function() focus(false) end)
	item.MouseEnter:Connect(function() focus(true) end)
	item.MouseLeave:Connect(function() focus(false) end)
	local scale = Instance.new("UIScale", item)
	item.Activated:Connect(function()
		Audio.play("Select",1.3)
		if Style.reduced then return end
		scale.Scale = 0.96
		Tween:Create(scale, TweenInfo.new(0.19, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)
end

function Style.meter(parent: GuiObject, color: string): Frame
	local track = Instance.new("Frame")
	track.BackgroundColor3 = hex("071C2B")
	track.BorderSizePixel = 0
	track.Size = UDim2.new(1, -12, 0, 5)
	track.Position = UDim2.new(0, 6, 1, -6)
	track.Parent = parent
	Instance.new("UICorner", track)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(0, 1)
	bar.BorderSizePixel = 0
	bar.BackgroundColor3 = hex(color)
	bar.Parent = track
	Instance.new("UICorner", bar)
	return bar
end

function Style.fill(bar: Frame, fraction: number)
	local amount = math.clamp(fraction, 0, 1)
	if bar:GetAttribute("Goal") == amount then return end
	bar:SetAttribute("Goal", amount)
	local size = UDim2.fromScale(amount, 1)
	if Style.reduced then bar.Size = size else
		Tween:Create(bar, TweenInfo.new(0.18), { Size = size }):Play()
	end
end

function Style.burst(parent: GuiObject)
	if Style.reduced then return end
	for i = 1, 14 do
		local angle = i * math.pi / 7
		local spark = Instance.new("Frame")
		spark.AnchorPoint = Vector2.one * 0.5
		spark.BackgroundColor3 = hex(if i % 2 == 0 then "FFE173" else "53E4CA")
		spark.BorderSizePixel = 0
		spark.Size = UDim2.fromOffset(6, 10)
		spark.Position = UDim2.fromScale(0.5, 0.5)
		spark.ZIndex = 18
		spark.Parent = parent
		Tween:Create(spark, TweenInfo.new(0.65, Enum.EasingStyle.Quad), {
			Position = UDim2.new(0.5, 125 * math.cos(angle), 0.5, 58 * math.sin(angle)),
			Rotation = i * 65, BackgroundTransparency = 1,
		}):Play()
		game:GetService("Debris"):AddItem(spark, 0.7)
	end
end
return Style
