--!strict
local layout = require(game:GetService("ReplicatedStorage").Shared.PortLayout)
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local Style = require(script.Parent.Style)
local player = game:GetService("Players").LocalPlayer

return function(ui: Frame, remote: RemoteEvent)
	local open = false
	local errorText = ""
	local function control(parent: Instance, text: string, y: number, click: (() -> ())?)
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromOffset(290, 40)
		button.Position = UDim2.fromOffset(15, y)
		button.Text = text
		button.TextWrapped = true
		button.Font = Enum.Font.GothamBold
		button.TextSize = 15
		button.TextColor3 = Color3.fromHex("FFF4D9")
		button.BackgroundColor3 = Color3.fromHex("107568")
		button.ZIndex = 12
		button.Parent = parent
		Instance.new("UICorner", button)
		if click then button.Activated:Connect(click) else
			button.BackgroundTransparency = 1
			button.Selectable = false
		end
		return button
	end
	local play = control(ui, "▶   JUGAR", 0, function()
		open = true
		errorText = ""
	end)
	play.Size = UDim2.fromOffset(190, 48)
	Style.button(play, "56F2B1", "BBFFCE")
	play.TextSize = 23
	play.TextColor3 = Color3.fromHex("072D31")
	local sheet = Instance.new("Frame")
	sheet.BackgroundColor3 = Color3.fromHex("0B1926")
	sheet.Size = UDim2.fromOffset(320, 338)
	sheet.AnchorPoint = Vector2.new(0.5, 0.5)
	sheet.Position = UDim2.fromScale(0.5, 0.5)
	sheet.Visible = false
	sheet.Active = true
	sheet.ZIndex = 10
	sheet.Parent = ui
	Instance.new("UICorner", sheet)
	Style.card(sheet)
	local title = control(sheet, "Crear partida", 8, nil)
	local detail = control(sheet, "", 51, nil)
	local dock,capacity,difficulty,mode = 1,4,2,1
	local function option(x: number,y: number,width: number,fn: ()->())
		local button=control(sheet,"",y,fn)
		button.Position,button.Size=UDim2.fromOffset(x,y),UDim2.fromOffset(width,34)
		button.TextSize=12
		return button
	end
	local pier=option(15,96,92,function() dock=dock%3+1 errorText="" end)
	local limit=option(112,96,90,function() capacity=2+(capacity-1)%3 end)
	local level=option(207,96,98,function() difficulty=difficulty%3+1 end)
	local kind=option(15,136,135,function() mode=3-mode end)
	local pin=Instance.new("TextBox",sheet)
	pin.Text,pin.PlaceholderText="","Código opcional"
	pin.Position,pin.Size=UDim2.fromOffset(155,136),UDim2.fromOffset(150,34)
	pin.ZIndex,pin.TextSize,pin.TextColor3,pin.BackgroundColor3=12,13,Color3.new(1,1,1),Color3.fromHex("091F30")
	local function options(): Match.Booking
		return {dock=dock,capacity=capacity,difficulty=difficulty,mode=mode,code=pin.Text}
	end
	local first = control(sheet, "", 184, function()
		errorText = ""
		remote:FireServer(if player:GetAttribute("Queued") then "Start" else "Solo",options())
	end)
	local join = control(sheet, "", 232, function()
		errorText = ""
		remote:FireServer("Join",options())
	end)
	local back = control(sheet, "", 280, function()
		if player:GetAttribute("Queued") then remote:FireServer("Leave") end
		open = false
		errorText = ""
	end)
	Style.button(first, "118060", "63FDD1")
	Style.button(join, "2961AF", "72DBFF")
	Style.button(back, "234152", "5488A0")
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 21
	title.TextColor3 = Color3.fromHex("FFE493")
	local lastResults = false
	remote.OnClientEvent:Connect(function(message: string,index: number?)
		if index then dock=index end
		open = true
		errorText = if message == "Open" then "" else message
	end)
	return function(playing: boolean, popup: boolean): boolean
		local loading = player:GetAttribute("Loading")
		local queued = player:GetAttribute("Queued") == true
		local available = workspace:GetAttribute("BoardOpen") == true
		local results = (player:GetAttribute("ResultsUntil") or 0) > workspace:GetServerTimeNow()
		if playing or loading or popup or not available or queued then open = false end
		dock = player:GetAttribute("Pier") or dock
		local size = workspace:GetAttribute("CrewSize"..dock) or 0
		local max = if size>0 then workspace:GetAttribute("Capacity"..dock) or 4 else capacity
		local captain = player:GetAttribute("Captain") == true
		local positions = layout(ui.Size.X.Offset, ui.Size.Y.Offset)
		play.Position = UDim2.fromOffset(positions.play, positions.playY)
		sheet.Visible = not playing and (open or queued or loading == true or results)
		play.Visible = available and not playing and not popup and not sheet.Visible
		if results and not lastResults and (player:GetAttribute("PrizeXP") or 0) > 0 then
			Style.burst(detail)
		end
		lastResults = results
		local locked = loading or results
		for _,b in {pier,limit,level,kind,pin} do b.Visible=not locked and not queued end
		if queued or loading then pin.Text="" end
		pier.Text="Muelle "..dock
		limit.Text=max.." plazas"
		limit.Interactable=size==0
		level.Text=Match.difficulty[difficulty]
		kind.Text=Match.modes[mode]
		pin.PlaceholderText=if size==0 then "6 cifras o público" elseif workspace:GetAttribute("Private"..dock) then "Código privado" else "Grupo público"
		first.Visible = not locked and available and (not queued or (captain and size >= 2))
		join.Visible = not locked and not queued and size < max
		back.Visible = not locked
		title.Text = if loading then "Preparando viaje…" elseif results then player:GetAttribute("Result") or "Resultados"
			elseif queued then "Tripulación · " .. size .. "/"..max else "CREAR PARTIDA"
		detail.Text = if loading then "THE WILDLANDS   ·   " .. (workspace:GetAttribute("MapProgress") or 0) .. "%"
			elseif results then string.format("%d noches · +%d monedas · +%d XP", player:GetAttribute("LastNights") or 0,
				player:GetAttribute("PrizeCoins") or 0, player:GetAttribute("PrizeXP") or 0)
				.. (if player:GetAttribute("MissionCompleted") then "\nMisión diaria · 25 XP incluidos" else "")
			elseif errorText ~= "" then errorText
			elseif not available then "Esperando a que termine la partida local"
			elseif size == 0 then "Elige cómo quieres explorar la isla"
			else (workspace:GetAttribute("Captain"..dock) or "").." · "..Match.difficulty[workspace:GetAttribute("Difficulty"..dock) or 2]
				.." · "..Match.modes[workspace:GetAttribute("Mode"..dock) or 1]
		first.Text = if queued then "Iniciar expedición" else "Individual · INICIAR YA"
		join.Text = if size == 0 then "Cooperativo · Crear grupo" else "Unirse al grupo · " .. size .. "/"..max
		back.Text = if queued then "Abandonar grupo" else "Volver"
		return sheet.Visible
	end
end
