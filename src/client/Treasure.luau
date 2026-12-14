--!strict
local Style = require(script.Parent.Style)
local tween = game:GetService("TweenService")
return function(parent: Frame)
	local function piece(container: GuiObject, x: number, y: number, w: number, h: number, color: string)
		local part = Instance.new("Frame")
		part.Size = UDim2.fromOffset(w, h)
		part.Position = UDim2.fromOffset(x, y)
		part.BorderSizePixel = 0
		part.Parent = container
		Instance.new("UICorner", part).CornerRadius = UDim.new(0, 4)
		Style.surface(part, color)
		return part
	end
	local base = piece(parent, 125, 122, 100, 40, "AB4C26")
	Style.edge(base, "FFCC55", 3)
	for _, x in { 10, 78 } do piece(base, x, 0, 12, 40, "FFCA50") end
	local lid = piece(base, -3, -18, 106, 22, "F38B32")
	Style.edge(lid, "FFE581", 3)
	piece(lid, 42, 12, 22, 18, "FFEA75")
	piece(lid, 50, 16, 6, 9, "552F2A")
	base.Visible = false
	local opened = false
	return function(visible: boolean, claimed: boolean, celebrate: boolean)
		base.Visible = visible
		if not visible then return end
		if opened == claimed and not celebrate then return end
		opened = claimed
		local goal = { Position = UDim2.fromOffset(-3, if claimed then -38 else -18), Rotation = if claimed then -9 else 0 }
		if celebrate and not Style.reduced then
			tween:Create(lid, TweenInfo.new(0.42, Enum.EasingStyle.Back), goal):Play()
		else
			lid.Position, lid.Rotation = goal.Position, goal.Rotation
		end
	end
end
