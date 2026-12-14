--!strict
local player = game:GetService("Players").LocalPlayer
local Style = require(script.Parent.Style)
local Bag = require(game:GetService("ReplicatedStorage").Shared.Bag)
local tween = game:GetService("TweenService")

return function(ui: Frame, action: RemoteEvent)
	local belt = Instance.new("Frame", ui)
	belt.BackgroundTransparency = 1
	belt.AnchorPoint = Vector2.new(0.5, 1)
	belt.Position = UDim2.new(0.5, 0, 1, -46)
	belt.Size = UDim2.fromOffset(336, 34)
	belt.Visible = false
	local slots: { TextButton } = {}
	for i = 1, 5 do
		local slot = Instance.new("TextButton", belt)
		slot.Position = UDim2.fromOffset((i - 1) * 68, 0)
		slot.Size = UDim2.fromOffset(64, 34)
		slot.TextSize = 11
		slot.TextWrapped = true
		slot.TextColor3 = Color3.fromHex("FFF4D9")
		Instance.new("UICorner", slot)
		Style.button(slot, "143A4F", "63BEBD")
		slot.Activated:Connect(function()
			action:FireServer("Slot", i)
		end)
		slots[i] = slot
	end
	local toast = Instance.new("TextLabel", ui)
	toast.Size = UDim2.fromOffset(236, 32)
	toast.AnchorPoint = Vector2.new(0.5, 0.5)
	toast.TextSize = 15
	toast.Font = Enum.Font.GothamBlack
	toast.BackgroundColor3 = Color3.fromHex("081E2C")
	toast.BackgroundTransparency = 0.12
	toast.Visible = false
	toast.ZIndex = 5
	Instance.new("UICorner", toast)
	local untilTime = 0
	local function show(message: string, tint: string)
		if not belt.Visible then return end
		untilTime = os.clock() + 1
		toast.Text = message
		toast.TextColor3 = Color3.fromHex(tint)
		toast.Position = UDim2.fromScale(0.5, 0.57)
		toast.Visible = true
		if not Style.reduced then
			tween:Create(toast, TweenInfo.new(0.3), { Position = UDim2.fromScale(0.5, 0.52) }):Play()
		end
	end
	action.OnClientEvent:Connect(function(event, name, hp, damage, step)
		if event == "Hit" then
			if hp == 0 then
				show(name .. " vencido", "FFDA70")
				if toast.Visible then Style.burst(toast) end
			else
				show("−" .. damage .. " PV   ·   Combo ×" .. step, if step == 3 then "FFDA70" else "FFF4D9")
			end
		elseif event == "Pickup" then
			show("+1   " .. name, "67F5BE")
		end
	end)
	return function(visible: boolean)
		belt.Visible = visible
		if not visible or os.clock() >= untilTime then toast.Visible = false end
		if not visible then return end
		for i, slot in slots do
			local item = player:GetAttribute("Slot" .. i)
			local count = player:GetAttribute("Count" .. i) or 1
			local usable = item ~= nil and Bag.food[item] ~= nil
			slot.Interactable = usable
			slot.BackgroundColor3 = Color3.fromHex(if usable then "147157" else "143A4F")
			slot.Text = if item then i .. " · " .. count .. "\n" .. item else tostring(i)
		end
	end
end
