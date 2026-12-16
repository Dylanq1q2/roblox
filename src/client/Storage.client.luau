--!strict
local player = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
player:SetAttribute("StorageOpen", false)
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action", 15)
if not remote or not remote:IsA("RemoteEvent") then return end
local badge = require(script.Parent.Badge)
local View = require(game:GetService("ReplicatedStorage").Shared.StorageView)
local style = require(script.Parent.Style)
local screen = Instance.new("ScreenGui")
screen.Name, screen.ResetOnSpawn, screen.DisplayOrder = "Storage", false, 4
screen.Parent = player:WaitForChild("PlayerGui")
local dim = style.veil(screen)
local panel = Instance.new("Frame", screen)
panel.SelectionGroup = true
panel:GetPropertyChangedSignal("Visible"):Connect(function() dim.Enabled = panel.Visible end)
panel.Visible = false
panel.Size, panel.AnchorPoint, panel.Position = UDim2.fromOffset(370, 316), Vector2.one / 2, UDim2.fromScale(0.5, 0.5)
style.card(panel)
local scale = Instance.new("UIScale", panel)
local box: Part? = nil
local deposit = true
local shown: { [number]: string } = {}
local connections: { RBXScriptConnection } = {}
local noticeUntil = 0
local function closeBox()
	if not box then return end
	for _, connection in connections do connection:Disconnect() end
	table.clear(connections)
	table.clear(shown)
	panel.Visible = false
	box = nil
	player:SetAttribute("StorageOpen", false)
end
local function button(x: number, y: number, width: number, height: number, text: string)
	local b = Instance.new("TextButton", panel)
	b.Position, b.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, height)
	b.Text, b.TextSize, b.TextWrapped, b.TextColor3 = text, 12, true, Color3.new(1, 1, 1)
	style.button(b, "23576A", "47C4BC")
	return b
end
local tabDeposit = button(8, 8, 146, 34, "Guardar en cofre")
tabDeposit.Name = "TabDeposit"
tabDeposit.Modal = true
local tabTake = button(158, 8, 146, 34, "Sacar del cofre")
tabTake.Name = "TabTake"
button(310, 8, 52, 34, "× Salir").Activated:Connect(closeBox)
local hintLabel = Instance.new("TextLabel", panel)
hintLabel.Name = "HintLabel"
hintLabel.Position, hintLabel.Size = UDim2.fromOffset(8, 45), UDim2.fromOffset(354, 18)
hintLabel.BackgroundTransparency = 1
hintLabel.Font = Enum.Font.GothamBold
hintLabel.TextSize = 12
hintLabel.TextColor3 = Color3.fromHex("FFE493")
hintLabel.Text = ""
local footer = Instance.new("TextLabel", panel)
footer.Name = "Capacity"
footer.Position, footer.Size = UDim2.fromOffset(8, 259), UDim2.fromOffset(354, 43)
footer.BackgroundColor3 = Color3.fromHex("102D2E")
footer.BorderSizePixel = 0
footer.Font, footer.TextSize, footer.TextColor3 = Enum.Font.GothamBold, 13, Color3.fromHex("B8F3DE")
style.compass(footer, 25, 21, 28)

local function notice(message: string)
	hintLabel.Text = message
	noticeUntil = os.clock() + 2
end
local function hint()
	if os.clock() < noticeUntil then return end
	hintLabel.Text = if deposit then "Tu mochila · Elige un objeto para guardar 1" else "Cofre del equipo · Elige un objeto para sacar 1"
end

local slots: { TextButton } = {}
-- Remember what was under the pointer, even if a teammate changes it
-- between touch-down and release, or a second finger switches tabs.
type Press = { chest: Part?, deposit: boolean, token: string? }
local presses: { [InputObject]: Press } = setmetatable({}, { __mode = "k" }) :: any
for i = 1, 25 do
	local slot = button(8 + (i - 1) % 5 * 71, 66 + math.floor((i - 1) / 5) * 48, 66, 40, "")
	slot.Name = "Slot" .. i
	slots[i] = slot
	slot.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonA then
			presses[input] = { chest = box, deposit = deposit, token = shown[i] }
		end
	end)
	slot.Activated:Connect(function(input)
		local press = presses[input]
		presses[input] = nil
		local token = shown[i]
		if press and (press.chest ~= box or press.deposit ~= deposit or press.token ~= token) then
			notice("La ranura cambió. Vuelve a elegir.")
		elseif box and token then
			remote:FireServer("Box", box, i, deposit, token)
		end
	end)
end

local function render()
	local chest = box
	if not chest then return end
	local capacity = player:GetAttribute("Capacity") or 20
	local limit = if deposit then capacity else 20
	local carried, stored = 0, 0
	for i, slot in slots do
		local bagToken = player:GetAttribute("Stack" .. i)
		local chestToken = chest:GetAttribute("Stack" .. i)
		if bagToken then carried += 1 end
		if chestToken then stored += 1 end
		slot.Visible = i <= limit
		local token = if deposit then bagToken else chestToken
		if not slot.Visible or type(token) ~= "string" then
			shown[i] = nil
			badge(slot,i,nil,0,false)
			continue
		end
		local name, count, uses = View.read(token)
		if not name or not count then
			shown[i] = nil
			slot.Text = ""
			continue
		end
		shown[i] = token
		badge(slot,i,name,count,false,false,uses)
	end
	footer.Visible = limit == 20
	footer.Text = `Mochila  {carried}/{capacity}      ·      Cofre  {stored}/20`
end
local function selectTab(store: boolean)
	deposit = store
	noticeUntil = 0
	tabDeposit.BackgroundColor3 = Color3.fromHex(if deposit then "187462" else "173B47")
	tabTake.BackgroundColor3 = Color3.fromHex(if not deposit then "187462" else "173B47")
	hint()
	render()
end
tabDeposit.Activated:Connect(function() selectTab(true) end)
tabTake.Activated:Connect(function() selectTab(false) end)
local function refresh(attribute: string)
	if attribute == "Capacity" or string.sub(attribute, 1, 5) == "Stack" then render() end
end
local function resize()
	scale.Scale = math.min(1, screen.AbsoluteSize.X / 380, screen.AbsoluteSize.Y / 326)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
UserInputService.InputBegan:Connect(function(input, used)
	if not used and panel.Visible and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.ButtonB) then
		task.defer(closeBox)
	end
end)
remote.OnClientEvent:Connect(function(kind, part, storing, result)
	if kind == "BoxResult" and box and part == box and storing == deposit then
		if result == "Changed" then
			notice("La ranura cambió. Vuelve a elegir.")
		elseif result == "Full" then
			notice(if deposit then "El cofre está lleno." else "Tu mochila está llena.")
		end
		return
	end
	if kind == "OpenBox" and typeof(part) == "Instance" and part:IsA("Part") and part.Parent then
		local char = player.Character
		local h = char and char:FindFirstChildOfClass("Humanoid")
		if player:GetAttribute("Playing") == true and h ~= nil and h.Health > 0 then
			closeBox()
			box = part
			table.insert(connections, player.AttributeChanged:Connect(refresh))
			table.insert(connections, part.AttributeChanged:Connect(refresh))
			selectTab(true)
			resize()
			panel.Visible = true
			style.focus(tabDeposit)
			player:SetAttribute("StorageOpen", true)
		end
	end
end)
player:GetAttributeChangedSignal("Playing"):Connect(function()
	if player:GetAttribute("Playing") ~= true then
		closeBox()
	end
end)
while task.wait(0.2) do
	local chest = box
	if not chest then continue end
	local char = player.Character
	local h = char and char:FindFirstChildOfClass("Humanoid")
	if not chest.Parent or not h or h.Health <= 0 or not h.RootPart or player:GetAttribute("Playing") ~= true or (h.RootPart.Position - chest.Position).Magnitude > 11 then
		closeBox()
	else
		hint()
	end
end
