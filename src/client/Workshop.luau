--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage").Shared
local plans = require(shared.Plans)
local items = require(shared.ItemDisplay)
local style = require(script.Parent.Style)
type Button = (Instance,string,number,number,number,()->())->TextButton
return function(menu: Frame,button: Button,choose: (number)->())
	local list = Instance.new("ScrollingFrame",menu)
	list.Name="Workshop"
	list.Size = UDim2.fromScale(1,1)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ZIndex,list.Visible,list.ScrollBarThickness = 9,false,5
	style.card(list)
	local build = false
	local entries: {TextButton} = {}
	for i,name in plans.names do
		local item = items[name]
		local category = if item then item.category elseif i>=18 and i<=26 then "Estaciones" elseif i<=13 then "Base" else "Campamento"
		local icon = if item then item.icon elseif i==14 then "🔥" elseif i==15 then "📦" elseif i>=18 and i<=26 then "⚙" else "⌂"
		local entry = button(list,icon.."  "..name.."  ·  "..category.."  ·  Nv. "..(plans.level[i] or 1),8,0,344,function()
			choose(i)
			list.Visible = false
		end)
		entry.TextSize,entry.ZIndex = 13,10
		entries[i]=entry
	end
	local function open(kind: boolean)
		if list.Visible and kind==build then list.Visible=false return end
		menu.Equipment.Visible=false
		build=kind
		local y = 6
		for i,entry in entries do
			entry.Visible = plans.build(i)==kind
			if entry.Visible then
				entry.Position = UDim2.fromOffset(8,y)
				y += 36
			end
		end
		list.CanvasPosition = Vector2.zero
		list.Visible = true
	end
	button(menu,"Recetas",86,-42,80,function() open(false) end)
	button(menu,"Construir",170,-42,84,function() open(true) end)
	menu:GetPropertyChangedSignal("Visible"):Connect(function() list.Visible=false end)
	local bar = style.meter(menu,"FFD36E")
	return function(notice: TextButton)
		local deadline = player:GetAttribute("CraftEnd")
		if deadline then
			notice.Text = "Fabricando · "..(player:GetAttribute("CraftName") or "")
			style.fill(bar,1-(deadline-workspace:GetServerTimeNow())/(player:GetAttribute("CraftDuration") or 1))
		else style.fill(bar,0) end
		return list.Visible
	end
end
