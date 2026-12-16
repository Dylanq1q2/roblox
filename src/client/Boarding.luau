--!strict
local layout = require(game:GetService("ReplicatedStorage").Shared.PortLayout)
local Match = require(game:GetService("ReplicatedStorage").Shared.Match)
local Style = require(script.Parent.Style)
local players = game:GetService("Players")
local player = players.LocalPlayer
local input = game:GetService("UserInputService")
local hex = Color3.fromHex

return function(ui: Frame, remote: RemoteEvent)
	local open, errorText = false, ""
	local dock, capacity, difficulty, mode = 1, 4, 2, 1
	local function control(parent: GuiObject, name: string, text: string, x: number, y: number, w: number, h: number, click: () -> ())
		local b = Instance.new("TextButton")
		b.Name, b.Text, b.TextSize = name, text, 14
		b.Position, b.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
		b.TextColor3, b.ZIndex, b.Parent = hex("F6F4DB"), 12, parent
		b.Activated:Connect(click)
		return b
	end
	local play = control(ui,"Play","▶   JUGAR",0,0,190,48,function()
		open, errorText = true, ""
	end)
	Style.button(play,"FFCA78","FFF0B7")
	play.TextSize, play.TextColor3 = 23, hex("113435")
	local sheet = Instance.new("Frame",ui)
	sheet.Name, sheet.Visible, sheet.Active = "Boarding", false, true
	sheet.AnchorPoint, sheet.ZIndex = Vector2.one / 2, 10
	sheet.SelectionGroup = true
	Style.card(sheet)
	Style.eye(sheet,36,32,40)
	local title = Style.label(sheet,"Title","",20,"FFF0CA")
	title.Position, title.Size = UDim2.fromOffset(66,8), UDim2.fromOffset(276,25)
	title.Font, title.TextXAlignment = Enum.Font.GothamBlack, Enum.TextXAlignment.Left
	local subtitle = Style.label(sheet,"Subtitle","",12,"89E3C0")
	subtitle.Position, subtitle.Size = UDim2.fromOffset(67,34), UDim2.fromOffset(276,17)
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	local detail = Style.label(sheet,"Details","",13,"CBDFD8")
	detail.TextWrapped = true
	local progress = Style.meter(sheet,"68EDC6")
	local function option(name: string,x: number,y: number,width: number,fn: ()->())
		local button = control(sheet,name,"",x,y,width,37,function()
			errorText = ""
			fn()
		end)
		Style.button(button,"1F514E","437C71")
		button.TextSize = 13
		return button
	end
	local level = option("Difficulty",16,65,161,function() difficulty=difficulty%3+1 end)
	local kind = option("Mode",183,65,161,function() mode=3-mode end)
	local pier = option("Dock",16,112,96,function() dock=dock%3+1 end)
	local limit = option("Capacity",118,112,88,function() capacity=2+(capacity-1)%3 end)
	local pin = Instance.new("TextBox",sheet)
	pin.Name, pin.Text, pin.ClearTextOnFocus = "Code","",false
	pin.Position, pin.Size = UDim2.fromOffset(212,112), UDim2.fromOffset(132,37)
	pin.Font, pin.ZIndex, pin.TextSize = Enum.Font.GothamBold,12,12
	pin.TextColor3,pin.PlaceholderColor3,pin.BackgroundColor3 = hex("FFF0C2"),hex("A8CBC2"),hex("081F26")
	Style.round(pin,8)
	Style.edge(pin,"4E8B7E",1)
	pin:GetPropertyChangedSignal("Text"):Connect(function()
		pin.Text = string.sub(string.gsub(pin.Text,"%D",""),1,6)
		errorText = ""
	end)
	local function options(solo: boolean): Match.Booking
		local existing = not solo and (workspace:GetAttribute("CrewSize"..dock) or 0) > 0
		return {dock=dock,capacity=capacity,code=if solo then "" else pin.Text,
			difficulty=if existing then workspace:GetAttribute("Difficulty"..dock) or 2 else difficulty,
			mode=if existing then workspace:GetAttribute("Mode"..dock) or 1 else mode}
	end
	local first = control(sheet,"Solo","",16,192,328,44,function()
		errorText = ""
		remote:FireServer(if player:GetAttribute("Queued") then "Start" else "Solo",options(true))
	end)
	local join = control(sheet,"Join","",16,244,328,40,function()
		if #pin.Text > 0 and #pin.Text ~= 6 then errorText = "El código debe tener 6 cifras." return end
		errorText = ""
		remote:FireServer("Join",options(false))
	end)
	local function leave()
		if player:GetAttribute("Queued") then remote:FireServer("Leave") end
		open, errorText = false, ""
	end
	local back = control(sheet,"Back","",16,292,328,34,leave)
	Style.button(first,"FFC775","FFF0BB")
	first.TextSize, first.TextColor3 = 17,hex("103033")
	Style.button(join,"107260","78E4B7")
	Style.button(back,"173B3D","406960")
	local roster = Style.label(sheet,"Crew","",15,"F1F4DB")
	roster.Position, roster.Size = UDim2.fromOffset(16,60), UDim2.fromOffset(328,116)
	roster.BackgroundColor3,roster.BackgroundTransparency = hex("081F26"),0.15
	roster.LineHeight = 1.35
	Style.round(roster,10)
	local lastResults, active = false, ""
	remote.OnClientEvent:Connect(function(message: string,index: number?)
		if index then dock=index end
		open, errorText = true, if message == "Open" then "" else message
	end)
	input.InputBegan:Connect(function(key,used)
		if not used and key.KeyCode == Enum.KeyCode.ButtonB and open then leave() end
	end)
	return function(playing: boolean, popup: boolean, compact: boolean, expanded: boolean): boolean
		local loading = player:GetAttribute("Loading") == true
		local awaiting = player:GetAttribute("AwaitingRescue") == true
		local ending = player:GetAttribute("Ending") == true
		local queued = player:GetAttribute("Queued") == true
		local available = workspace:GetAttribute("BoardOpen") == true
		local remaining = (player:GetAttribute("ResultsUntil") or 0) - workspace:GetServerTimeNow()
		local results = remaining > 0
		local summary = loading or results or ending or awaiting
		if playing or popup or not available or queued or summary then open = false end
		dock = player:GetAttribute("Pier") or dock
		local size = workspace:GetAttribute("CrewSize"..dock) or 0
		local max = if size>0 then workspace:GetAttribute("Capacity"..dock) or 4 else capacity
		local captain = player:GetAttribute("Captain") == true
		local positions = layout(ui.Size.X.Offset,ui.Size.Y.Offset,compact)
		play.Size = UDim2.fromOffset(if compact then 190 else 236,if compact then 48 else 56)
		play.Position = UDim2.fromOffset(positions.play - (if compact then 0 else 23),positions.playY - (if compact then 0 else 10))
		sheet.Visible = not playing and (open or queued or summary)
		play.Visible = available and not playing and not popup and not sheet.Visible and not expanded
		local state = if play.Visible then "port" elseif not sheet.Visible then "hidden" elseif summary then "summary"
			elseif queued then (if captain and size>=2 then "captain" else "waiting") else "booking"
		if active ~= state then
			active = state
			if state == "port" then Style.focus(play)
			elseif state == "waiting" then Style.focus(back)
			elseif state == "booking" or state == "captain" then Style.focus(first) end
		end
		if not sheet.Visible then lastResults = false return false end
		sheet.Size = UDim2.fromOffset(360,if summary then 128 else 338)
		sheet.Position = if awaiting and not ending then UDim2.new(0.5,0,1,-78) else UDim2.fromScale(0.5,0.5)
		if results and not lastResults and (player:GetAttribute("PrizeXP") or 0)>0 then Style.burst(detail) end
		lastResults = results
		for _,b in {pier,limit,level,kind,pin} do b.Visible=open end
		if queued or loading then pin.Text="" end
		pier.Text = "Muelle "..dock.."  ›"
		limit.Text,limit.Interactable = max.." plazas",size==0
		limit.TextColor3 = hex(if size==0 then "F6F4DB" else "ACC9C0")
		level.Text = Match.difficulty[difficulty].." · "..Match.lives[difficulty].." vidas"
		kind.Text = Match.modes[mode].."   ›"
		pin.PlaceholderText = if size==0 then "Código opcional" elseif workspace:GetAttribute("Private"..dock) then "6 cifras" else "Grupo público"
		pin.TextEditable = size==0 or workspace:GetAttribute("Private"..dock)==true
		if not pin.TextEditable then pin.Text="" end
		first.Visible = not summary and available and (not queued or (captain and size>=2))
		join.Visible,back.Visible = open,not summary
		join.Interactable = size < max
		roster.Visible = queued and not summary
		if roster.Visible then
			local names = {}
			for _,p in players:GetPlayers() do
				if p:GetAttribute("Pier") == dock then table.insert(names,(if p:GetAttribute("Captain") then "◆   " else "")..p.DisplayName) end
			end
			roster.Text = table.concat(names,"\n")
		end
		title.Text = if loading and ending then "Regreso al puerto" elseif loading then "Preparando el viaje"
			elseif results then player:GetAttribute("Result") or "Resultados"
			elseif ending then "Fin de la expedición" elseif awaiting then "Esperando rescate"
			elseif queued then "Tripulación   "..size.."/"..max else "Nueva expedición"
		subtitle.Text = if results then "Regreso al puerto en "..math.ceil(remaining).." s"
			elseif summary then "THE WILDLANDS" elseif queued then "MUELLE "..dock.."    ·    "..Match.difficulty[options(false).difficulty].."    ·    "..Match.modes[options(false).mode]
			else "Elige la dificultad y el tipo de viaje"
		detail.Size = UDim2.fromOffset(328,if summary then 55 elseif queued then 38 else 36)
		detail.Position = UDim2.fromOffset(16,if summary then 58 elseif queued then 242 else 152)
		detail.TextColor3 = hex(if errorText ~= "" and not summary then "FFB69F" else "D5EAE1")
		detail.Text = if loading and ending then "Buscando otro puerto para el grupo…"
			elseif loading and workspace:GetAttribute("SeparateLobby") then "Reservando una isla para tu grupo…"
			elseif loading and workspace:GetAttribute("ReservedRound") and not workspace:FindFirstChild("Isla") then "Reuniendo a la tripulación…"
			elseif loading then "Explorando la isla   ·   "..(workspace:GetAttribute("MapProgress") or 0).."%"
			elseif results then string.format("%d noches    ·    +%d monedas    ·    +%d XP",player:GetAttribute("LastNights") or 0,
				player:GetAttribute("PrizeCoins") or 0, player:GetAttribute("PrizeXP") or 0)
				.. (if player:GetAttribute("MissionCompleted") then "\nMisión diaria · 25 XP incluidos" else "")
			elseif ending then "Preparando el regreso al puerto…"
			elseif awaiting then "Estás viendo a un compañero. Puede reanimarte con un vendaje en tu señal de auxilio."
			elseif errorText ~= "" then errorText
			elseif queued then (if size<2 then "Esperando a un compañero en el muelle…" elseif captain then "Tu grupo está listo." else "El líder decide cuándo zarpar.")
			elseif size == 0 then (if #pin.Text>0 then "Comparte las 6 cifras solo con tu grupo." else "Sin código, cualquiera puede unirse a tu grupo.")
			else (workspace:GetAttribute("Captain"..dock) or "").." · "..Match.difficulty[options(false).difficulty].." · "..Match.modes[options(false).mode]
		if progress.Parent and progress.Parent:IsA("Frame") then progress.Parent.Visible=results or loading end
		Style.fill(progress, if results then remaining/6 else (workspace:GetAttribute("MapProgress") or 0)/100)
		first.Text = if queued then "Zarpar con el equipo" else "Jugar solo"
		join.Text = if size==0 then "Con amigos  ·  Crear grupo" elseif size>=max then "Muelle lleno  ·  Elige otro" else "Unirse al grupo  ·  "..size.."/"..max
		back.Text = if queued then "Abandonar grupo" else "Volver"
		return true
	end
end
