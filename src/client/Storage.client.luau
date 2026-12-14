--!strict
local player = game:GetService("Players").LocalPlayer
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action",15)
if not remote or not remote:IsA("RemoteEvent") then return end
local style = require(script.Parent.Style)
local screen = Instance.new("ScreenGui")
screen.Name,screen.ResetOnSpawn,screen.DisplayOrder = "Storage",false,4
screen.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame",screen)
panel.Size,panel.AnchorPoint,panel.Position = UDim2.fromOffset(370,300),Vector2.one/2,UDim2.fromScale(0.5,0.5)
style.card(panel)
local scale = Instance.new("UIScale",panel)
local box: Part? = nil
local deposit = true
local function button(x: number,y: number,width: number,text: string,fn: ()->())
	local b = Instance.new("TextButton",panel)
	b.Position,b.Size = UDim2.fromOffset(x,y),UDim2.fromOffset(width,40)
	b.Text,b.TextSize,b.TextWrapped,b.TextColor3 = text,12,true,Color3.new(1,1,1)
	style.button(b,"23576A","47C4BC")
	b.Activated:Connect(fn)
	return b
end
local heading = button(8,8,296,"",function() deposit=not deposit end)
button(310,8,52,"Salir",function() box=nil end)
local slots = {}
for i=1,25 do
	slots[i] = button(8+(i-1)%5*71,56+math.floor((i-1)/5)*48,66,"",function()
		if box then remote:FireServer("Box",box,i,deposit) end
	end)
end
panel.Visible=false
remote.OnClientEvent:Connect(function(kind,part)
	if kind=="OpenBox" then box=part end
end)
while task.wait(0.2) do
	local chest = box
	local char = player.Character
	if not chest or not chest.Parent or not char or not player:GetAttribute("Playing") or (char:GetPivot().Position-chest.Position).Magnitude>11 then
		panel.Visible=false
		box=nil
		continue
	end
	panel.Visible=true
	scale.Scale=math.min(1,screen.AbsoluteSize.X/380,screen.AbsoluteSize.Y/310)
	heading.Text=if deposit then "Guardar 1 · Cambiar a retirar ⇄" else "Retirar 1 · Cambiar a guardar ⇄"
	for i,slot in slots do
		slot.Visible=i<=(if deposit then player:GetAttribute("Capacity") or 20 else 20)
		slot.Text=(if deposit then player:GetAttribute("Slot"..i) else chest:GetAttribute("Stack"..i)) or "—"
	end
end
