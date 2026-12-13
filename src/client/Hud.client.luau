--!strict
local player = game:GetService("Players").LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local action = storage:WaitForChild("Action") :: RemoteEvent
local ui = Instance.new("ScreenGui")
ui.Name = "Wildlands"
ui.ResetOnSpawn = false
ui.Parent = player:WaitForChild("PlayerGui")
local function panel(parent: Instance,x:number,y:number,w:number,h:number)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromOffset(x,y)
	frame.Size = UDim2.fromOffset(w,h)
	frame.BackgroundColor3 = Color3.fromHex("0B1926")
	frame.BackgroundTransparency = 0.14
	frame.Parent = parent
	Instance.new("UICorner",frame)
	return frame
end
local function button(parent:Instance,label:string,x:number,y:number,w:number,callback:()->())
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w,32)
	b.Position = UDim2.fromOffset(x,y)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.BackgroundColor3 = Color3.fromHex("17414A")
	b.TextColor3 = Color3.fromHex("FFF4D9")
	b.Text = label
	b.Parent = parent
	Instance.new("UICorner",b)
	b.Activated:Connect(callback)
	return b
end
local hud = panel(ui,8,6,186,184)
local bars: {[string]:Frame} = {}
local labels: {[string]:TextLabel} = {}
for i,k in {"Salud","Hambre","Agua","Energía","Cordura","Armadura"} do
	local bar = panel(hud,8,6+(i-1)*23,170,20)
	local fill = panel(bar,0,0,170,20)
	fill.BackgroundColor3 = Color3.fromHex(({"BA3846","976A20","147096","287447","81529C","537285"})[i])
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1,1)
	l.TextColor3 = Color3.new(1,1,1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 13
	l.Parent = bar
	bars[k],labels[k] = fill,l
end
local function run() action:FireServer("Correr") end
local sprint = button(hud,"Correr",8,146,170,run)
game:GetService("ContextActionService"):BindAction("Sprint",function(_,state)
	if state == Enum.UserInputState.Begin then run() end
	return Enum.ContextActionResult.Sink
end,false,Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3)
local menu = panel(ui,0,0,368,288)
menu.AnchorPoint=Vector2.new(1,0)
menu.Position=UDim2.new(1,-8,0,48)
menu.Visible=false
local toggle = button(ui,"Mochila",0,6,104,function() menu.Visible=not menu.Visible end)
toggle.Position=UDim2.new(1,-112,0,6)
local selected = 1
local slots: {TextButton} = {}
for i=1,20 do
	local b = button(menu,"",8+((i-1)%5)*71,8+math.floor((i-1)/5)*43,68,function()
		if player:GetAttribute("Slot"..i) then selected=i
		else action:FireServer("Slot",selected,i) selected=i end
	end)
	b.TextWrapped=true
	b.TextSize=12
	b.Size=UDim2.fromOffset(68,40)
	slots[i]=b
end
button(menu,"Usar",8,184,100,function() action:FireServer("Slot",selected) end)
button(menu,"Descartar",114,184,106,function() action:FireServer("Slot",selected,"Soltar") end)
local notice = button(menu,"",8,248,352,function() end)
game:GetService("UserInputService").InputBegan:Connect(function(input,used)
	if used then return end
	local n=input.KeyCode.Value-Enum.KeyCode.One.Value+1
	if n>=1 and n<=5 then action:FireServer("Slot",n) end
	if input.KeyCode==Enum.KeyCode.B or input.KeyCode==Enum.KeyCode.ButtonY then menu.Visible=not menu.Visible end
end)
while task.wait(0.2) do
	for i,b in slots do
		b.Text=player:GetAttribute("Slot"..i) or tostring(i)
		b.BackgroundColor3=Color3.fromHex(if selected==i then "287D74" else "17414A")
	end
	notice.Text=player:GetAttribute("Aviso") or "Elige un objeto y un espacio libre para moverlo"
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	for k,bar in bars do
		local value = if k == "Salud" then (if h then h.Health else 0) else player:GetAttribute(k) or 0
		bar.Size = UDim2.fromScale(math.clamp(value/100,0,1),1)
		labels[k].Text = k.."  "..math.ceil(value)
	end
	local running = player:GetAttribute("Correr")
	sprint.Text = if running then "Caminar" else "Correr"
	local camera = workspace.CurrentCamera
	if camera then camera.FieldOfView = if running then 76 else 70 end
end
