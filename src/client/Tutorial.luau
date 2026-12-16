--!strict
local player = game:GetService("Players").LocalPlayer
local Guide = require(game:GetService("ReplicatedStorage").Shared.FirstSteps)
local Style = require(script.Parent.Style)
local Audio = require(script.Parent.Audio)
local function count(name: string): number
	local n = 0
	for i=1,25 do
		if player:GetAttribute("Slot"..i)==name then n+=player:GetAttribute("Count"..i) or 0 end
	end
	return n
end
local function beltCount(name: string): number
	local n = 0
	for i=1,5 do
		if player:GetAttribute("Slot"..i)==name then n+=player:GetAttribute("Count"..i) or 0 end
	end
	return n
end
type Rect = { x: number, y: number, w: number, h: number }
local function marker(): (BillboardGui, TextLabel)
	local flag = Instance.new("BillboardGui")
	flag.Size,flag.StudsOffset = UDim2.fromOffset(164,28),Vector3.yAxis*6
	flag.AlwaysOnTop,flag.Enabled,flag.ResetOnSpawn = true,false,false
	flag.Parent = player:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel",flag)
	label.Name = "Hint"
	label.Size = UDim2.fromScale(1,1)
	label.Font,label.TextSize = Enum.Font.GothamBlack,12
	label.TextColor3,label.BackgroundColor3 = Color3.fromHex("FFE493"),Color3.fromHex("133442")
	Instance.new("UICorner",label)
	Style.edge(label,"FFC34C",1)
	return flag, label
end
local function matches(resource: any, wanted: string): boolean
	if wanted == "Fruta" then
		return resource == "Mango" or resource == "Coco" or resource == "Baya" or resource == "Plátano"
	end
	return resource == wanted
end
local function closest(wanted: string): (BasePart?,number)
	local island = workspace:FindFirstChild("Isla")
	local character = player.Character
	local best: BasePart? = nil
	local distance = 500
	if island and character then
		local pos = character:GetPivot().Position
		for _,node in island:GetChildren() do
			if node:IsA("BasePart") and matches(node:GetAttribute("Resource"), wanted) and not node:GetAttribute("Harvested") then
				local d = (node.Position-pos).Magnitude
				if d<distance then best,distance=node,d end
			end
		end
	end
	return best,math.round(distance)
end
return function(goal: TextButton,skip: TextButton,open: (number?, string?)->())
	local flag, label = marker()
	local skipped,started,last,refresh = false,0,0,0
	local plan: number? = nil
	local bar = Style.meter(goal,"FFCB58")
	goal.TextWrapped = true
	Style.button(skip,"3E414A","947D6C")
	skip.Activated:Connect(function() skipped=true end)
	goal.Activated:Connect(function()
		if skip.Visible then
			if last==2 then
				if count("Mango")+count("Coco")+count("Baya")+count("Plátano")>0 then
					open(nil,"Fruta")
				end
			elseif plan~=nil then
				open(plan,nil)
			end
		elseif workspace:GetAttribute("Core")==true and workspace:GetAttribute("Beacon")~=true then
			open(17,nil)
		end
	end)
	player:GetAttributeChangedSignal("Playing"):Connect(function()
		started,last,refresh = os.clock(),0,0
		if player:GetAttribute("ArrivalReward") then skipped=true end
	end)
	return function(goalRect: Rect?, fullRect: Rect?, skipRect: Rect?)
		if player:GetAttribute("ArrivalReward") then skipped = true end
		local active = goal.Visible and not skipped and not workspace:GetAttribute("Core") and not player:GetAttribute("ArrivalReward")
		skip.Visible = active
		if active then
			if goalRect then
				goal.Size = UDim2.fromOffset(goalRect.w,goalRect.h)
				goal.Position = UDim2.fromOffset(goalRect.x,goalRect.y)
			else
				goal.Size = UDim2.fromOffset(322,32)
				goal.Position = UDim2.new(0.5,-198,1,-42)
			end
			if skipRect then
				skip.Size = UDim2.fromOffset(skipRect.w,skipRect.h)
				skip.Position = UDim2.fromOffset(skipRect.x,skipRect.y)
			end
		else
			if fullRect then
				goal.Size = UDim2.fromOffset(fullRect.w,fullRect.h)
				goal.Position = UDim2.fromOffset(fullRect.x,fullRect.y)
			else
				goal.Size = UDim2.fromOffset(352,32)
				goal.Position = UDim2.new(0.5,-176,1,-42)
			end
		end
		goal.TextSize = if active then 12 else 14
		goal.TextColor3 = Color3.fromHex(if active then "FFE493" else "FFF4D9")
		if bar.Parent and bar.Parent:IsA("Frame") then bar.Parent.Visible=active end
		if not flag.Parent then
			local playerGui = player:FindFirstChild("PlayerGui")
			if playerGui then
				flag.Parent = playerGui
			end
		end
		if not active then flag.Enabled=false flag.Adornee=nil return end
		local step = Guide.nextStep(function(k: string) return player:GetAttribute(k)==true end,workspace:GetAttribute("Cycle") or 1)
		local msg,wanted,id = Guide.hint(step,count,beltCount)
		plan = id
		if step==1 and os.clock()-started<4 then msg="¡Bienvenido! Sigue los pasos abajo" end
		goal.Text = string.format("%d/7 · %s",math.min(step,7),msg)
		if last~=step then
			if last>0 and step>last then
				Audio.play("Reward",1+step*0.1)
				Style.burst(goal)
			end
			last,refresh=step,0
			Style.fill(bar,(step-1)/7)
		end
		if not wanted then flag.Enabled=false flag.Adornee=nil refresh=0 return end
		if os.clock()>=refresh or not flag.Adornee or not flag.Adornee.Parent then
			refresh=os.clock()+0.85
			local target,d = closest(wanted)
			flag.Adornee=target
			label.Text = "▼ " .. tostring(if target then target:GetAttribute("Resource") or wanted else wanted) .. " (" .. d .. " m)"
		end
		local camera,target = workspace.CurrentCamera,flag.Adornee
		flag.Enabled = target~=nil
		if camera and target and target:IsA("BasePart") then
			local _,inView = camera:WorldToViewportPoint(target.Position)
			if not inView then
				local direction = camera.CFrame:PointToObjectSpace(target.Position)
				goal.Text ..= if direction.X<0 then "   ◀" else "   ▶"
			end
		end
	end
end
