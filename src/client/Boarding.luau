--!strict
local layout = require(game:GetService("ReplicatedStorage").Shared.PortLayout)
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
	sheet.Size = UDim2.fromOffset(320, 248)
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
	local first = control(sheet, "", 98, function()
		errorText = ""
		remote:FireServer(if player:GetAttribute("Queued") then "Start" else "Solo")
	end)
	local join = control(sheet, "", 146, function()
		errorText = ""
		remote:FireServer("Join")
	end)
	local back = control(sheet, "", 194, function()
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
	remote.OnClientEvent:Connect(function(message: string)
		open = true
		errorText = if message == "Open" then "" else message
	end)
	return function(playing: boolean, popup: boolean): boolean
		local loading = player:GetAttribute("Loading")
		local queued = player:GetAttribute("Queued") == true
		local available = workspace:GetAttribute("BoardOpen") == true
		local results = (player:GetAttribute("ResultsUntil") or 0) > workspace:GetServerTimeNow()
		if playing or loading or popup or not available or queued then open = false end
		local size = workspace:GetAttribute("CrewSize") or 0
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
		first.Visible = not locked and available and (not queued or (captain and size >= 2))
		join.Visible = not locked and not queued and size < 4
		back.Visible = not locked
		title.Text = if loading then "Preparando viaje…" elseif results then player:GetAttribute("Result") or "Resultados"
			elseif queued then "Tripulación · " .. size .. "/4" else "CREAR PARTIDA"
		detail.Text = if loading then "THE WILDLANDS   ·   " .. (workspace:GetAttribute("MapProgress") or 0) .. "%"
			elseif results then string.format("%d noches · +%d monedas · +%d XP", player:GetAttribute("LastNights") or 0,
				player:GetAttribute("PrizeCoins") or 0, player:GetAttribute("PrizeXP") or 0)
				.. (if player:GetAttribute("MissionCompleted") then "\nMisión diaria · 25 XP incluidos" else "")
			elseif errorText ~= "" then errorText
			elseif not available then "Esperando a que termine la partida local"
			elseif size == 0 then "Elige cómo quieres explorar la isla"
			else "Líder · " .. (workspace:GetAttribute("Captain") or "") .. (if size == 1 then " · Esperando compañía" else "")
		first.Text = if queued then "Iniciar expedición" else "Individual · Iniciar ya"
		join.Text = if size == 0 then "Cooperativo · Crear grupo" else "Unirse al grupo · " .. size .. "/4"
		back.Text = if queued then "Abandonar grupo" else "Volver"
		return sheet.Visible
	end
end
