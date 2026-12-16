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
	shade.Color = ColorSequence.new(hex("FFFFFF"), hex("BFDBD8"))
	shade.Parent = item
end

function Style.round(item: GuiObject, radius: number)
	local corner = item:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", item)
	corner.CornerRadius = UDim.new(0, radius)
	item.BorderSizePixel = 0
end

function Style.card(item: GuiObject)
	Style.round(item, 14)
	Style.surface(item, "133B3C")
	item.BackgroundTransparency = 0.045
	Style.edge(item, "73C4A8", 1.4)
end

function Style.label(parent: GuiObject, name: string, value: string, size: number, tint: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name, label.Text, label.TextSize = name, value, size
	label.TextColor3, label.Font = hex(tint), Enum.Font.GothamBold
	label.BackgroundTransparency = 1
	label.Size, label.ZIndex = UDim2.fromScale(1,1), parent.ZIndex + 1
	label.Parent = parent
	return label
end

-- Original tide-eye insignia, built at the UI's native scale.
function Style.eye(parent: GuiObject, x: number, y: number, size: number)
	local holder = Instance.new("Frame")
	holder.Name = "OjoDeLaMarea"
	holder.Size, holder.Position = UDim2.fromOffset(size, size), UDim2.fromOffset(x, y)
	holder.AnchorPoint, holder.BackgroundTransparency = Vector2.one / 2, 1
	holder.ZIndex, holder.Parent = parent.ZIndex + 1, parent
	local function leaf(cx: number, cy: number, w: number, h: number, angle: number, color: string, z: number)
		local part = Instance.new("Frame", holder)
		part.AnchorPoint = Vector2.one / 2
		part.Size, part.Position = UDim2.fromScale(w,h), UDim2.fromScale(cx,cy)
		part.Rotation, part.BackgroundColor3, part.ZIndex = angle, hex(color), holder.ZIndex + z
		Style.round(part, size)
	end
	for _, side in {-1,1} do
		leaf(0.5+side*0.21,0.44,0.54,0.14,side*27,"60EEBD",1)
		leaf(0.5+side*0.21,0.65,0.47,0.08,-side*24,"35BFA9",1)
		leaf(0.5+side*0.30,0.25,0.28,0.09,side*-44,"63E9AF",1)
	end
	leaf(0.5,0.53,0.37,0.37,0,"09282C",2)
	leaf(0.5,0.53,0.24,0.24,0,"FFCE7A",3)
	leaf(0.5,0.53,0.075,0.20,0,"133338",4)
	leaf(0.5,0.14,0.065,0.18,0,"FFCE7A",1)
	return holder
end

function Style.focus(button: GuiButton?)
	local input = game:GetService("UserInputService")
	local gui = game:GetService("GuiService")
	if not button then
		gui.SelectedObject = nil
	elseif input.PreferredInput == Enum.PreferredInput.Gamepad or gui.SelectedObject then
		task.defer(function()
			local node: Instance? = button
			while node and node:IsA("GuiObject") do
				if not node.Visible or not node.Interactable then return end
				node = node.Parent
			end
			if node and node:IsA("ScreenGui") and node.Enabled then gui.SelectedObject = button end
		end)
	end
end

function Style.veil(screen: ScreenGui)
	local dim = Instance.new("ScreenGui")
	dim.Name, dim.ResetOnSpawn = screen.Name .. "Shade", false
	dim.ScreenInsets = Enum.ScreenInsets.None
	dim.DisplayOrder, dim.Enabled = screen.DisplayOrder - 1, false
	local plane = Instance.new("Frame", dim)
	plane.Size, plane.BackgroundColor3 = UDim2.fromScale(1, 1), hex("03171D")
	plane.BackgroundTransparency, plane.BorderSizePixel = 0.38, 0
	dim.Parent = screen.Parent
	screen.Destroying:Once(function() dim:Destroy() end)
	return dim
end

-- A small four-leaf compass, rendered locally without uploaded textures.
function Style.compass(parent: GuiObject, x: number, y: number, size: number)
	local dial = Instance.new("Frame")
	dial.Name = "Brujula"
	dial.AnchorPoint = Vector2.one * 0.5
	dial.Position = UDim2.fromOffset(x, y)
	dial.Size = UDim2.fromOffset(size, size)
	dial.BackgroundColor3 = hex("102D2E")
	dial.BorderSizePixel = 0
	dial.ZIndex = parent.ZIndex + 1
	dial.Parent = parent
	Instance.new("UICorner", dial).CornerRadius = UDim.new(1, 0)
	Style.edge(dial, "E9C188", 1)
	for i = 0, 3 do
		local angle = math.rad(i * 90)
		local blade = Instance.new("Frame")
		blade.Size = UDim2.fromScale(0.18, 0.37)
		blade.AnchorPoint = Vector2.one * 0.5
		blade.Position = UDim2.fromScale(0.5 + 0.24 * math.sin(angle), 0.5 - 0.24 * math.cos(angle))
		blade.Rotation = i * 90 + 22
		blade.BackgroundColor3 = hex(if i == 0 then "FFD184" else "70E3BE")
		blade.BorderSizePixel = 0
		blade.ZIndex = dial.ZIndex + 1
		blade.Parent = dial
		Instance.new("UICorner", blade).CornerRadius = UDim.new(1, 0)
	end
end

function Style.button(item: TextButton, color: string, rim: string)
	Style.round(item, 9)
	Style.surface(item, color)
	local edge = Style.edge(item, rim, 1.5)
	item.Font = Enum.Font.GothamBlack
	local function focus(active: boolean)
		edge.Transparency = if active then 0 else 0.32
		edge.Thickness = if active then 2.5 else 1.5
		edge.Color = if active then hex("FFF1C3") else hex(rim)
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
