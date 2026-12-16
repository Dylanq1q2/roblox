--!strict
local player = game:GetService("Players").LocalPlayer
local Style = require(script.Parent.Style)
local Combat = require(game:GetService("ReplicatedStorage").Shared.Combat)
local badge = require(script.Parent.Badge)
local tween = game:GetService("TweenService")

type Rect = { x: number, y: number, w: number, h: number }

return function(
	ui: Frame,
	action: RemoteEvent,
	onHold: ((number) -> ())?,
	onHit: ((number) -> ())?
)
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
		slot.TextSize,slot.Font = 13,Enum.Font.GothamBlack
		slot.TextWrapped = true
		slot.TextColor3 = Color3.fromHex("FFF4D9")
		Instance.new("UICorner", slot)
		Style.surface(slot, "143A4F")
		Style.edge(slot, "63BEBD", 1.5)
		slot.Activated:Connect(function()
			if onHold then
				onHold(i)
			end
			action:FireServer("Slot", i)
		end)
		slots[i] = slot
	end
	local toast = Instance.new("TextLabel", ui)
	toast.Size = UDim2.fromOffset(300, 38)
	toast.AnchorPoint = Vector2.new(0.5, 0.5)
	toast.TextSize = 14
	toast.TextWrapped = true
	toast.Font = Enum.Font.GothamBlack
	toast.BackgroundColor3 = Color3.fromHex("081E2C")
	toast.BackgroundTransparency = 0.12
	toast.Visible = false
	toast.Active = false
	toast.ZIndex = 5
	Instance.new("UICorner", toast)
	local untilTime = 0
	local function show(message: string, tint: string, duration: number?)
		if player:GetAttribute("Playing") ~= true then
			return
		end
		untilTime = os.clock() + (duration or 1)
		toast.Text = message
		toast.TextColor3 = Color3.fromHex(tint)
		toast.Position = UDim2.fromScale(0.5, 0.57)
		toast.Visible = true
		if not Style.reduced then
			tween:Create(toast, TweenInfo.new(0.3), { Position = UDim2.fromScale(0.5, 0.52) }):Play()
		end
	end
	action.OnClientEvent:Connect(function(event, a, b, c, d)
		if event == "Hit" then
			if onHit then
				onHit(d)
			end
			if b == 0 then
				show(a .. " vencido", "FFDA70")
				if toast.Visible then
					Style.burst(toast)
				end
			else
				show("−" .. c .. " PV   ·   Combo ×" .. d, if d == 3 then "FFDA70" else "FFF4D9")
			end
		elseif event == "Pickup" then
			show("+1   " .. a, "67F5BE")
		elseif event == "Defense" then
			local outcome = c :: Combat.Outcome
			local tint = if outcome == "Dodge"
				then "68DAFF"
				elseif outcome == "Block" then "C7A1FF"
				else "FF9275"
			show(Combat.statNotice(d, b, outcome, a), tint, 1.4)
		elseif event == "Boss" then
			show("⚡ ¡" .. tostring(a or "Guardián") .. " despertó! Véncelo por el núcleo", "FFDA70", 3.2)
			if toast.Visible then
				Style.burst(toast)
			end
		elseif event == "Core" then
			show("💠 ¡Núcleo obtenido por " .. tostring(a or "el equipo") .. "! Pon la baliza", "53E4CA", 3.5)
			if toast.Visible then
				Style.burst(toast)
			end
		elseif event == "Miss" then
			show(if a then "Acércate más y apunta al enemigo" else "Sin objetivo cerca", "FFD36E", 1.0)
		elseif event == "Toast" and type(a) == "string" then
			show(a, if type(b) == "string" then b else "FFD36E", if type(c) == "number" then c else 1.8)
		end
	end)
	return function(visible: boolean, heldSlot: number?, beltRect: Rect?)
		if beltRect then
			belt.AnchorPoint = Vector2.zero
			belt.Position = UDim2.fromOffset(beltRect.x, beltRect.y)
			belt.Size = UDim2.fromOffset(beltRect.w, beltRect.h)
		end
		belt.Visible = visible
		toast.Visible = visible and os.clock() < untilTime
		if not visible then
			return
		end
		local activeSlot = heldSlot or 1
		for i, slot in slots do
			local item = player:GetAttribute("Slot" .. i)
			local count = player:GetAttribute("Count" .. i) or 1
			slot.Interactable = item ~= nil
			badge(slot,i,item,count,i==activeSlot,true)
		end
	end
end
