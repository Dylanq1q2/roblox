--!strict
local catalog = require(game:GetService("ReplicatedStorage").Shared.ItemDisplay)
local style = require(script.Parent.Style)
local hex = Color3.fromHex

local short: {[string]: string} = {
	["Hoja de palma"]="Palma", ["Agua limpia"]="Agua", ["Agua turbia"]="Turbia",
	["Núcleo de baliza"]="Núcleo", ["Pez lunar"]="Pez lunar", ["Faro portátil"]="Faro",
}
local rarity: {[string]: string} = {["Poco común"]="75D694", Raro="6CBDFC", Ancestral="D7A3FF"}

-- Inventory artwork uses local shapes. The same item looks identical on the belt.
local function draw(parent: Frame, entry: catalog.Entry)
	local icon = Instance.new("Frame",parent)
	icon.Size,icon.Position = UDim2.fromOffset(24,22),UDim2.new(0.5,-12,0.35,-11)
	icon.BackgroundTransparency,icon.ZIndex = 1,parent.ZIndex
	local function piece(x: number,y: number,w: number,h: number,a: number,color: string,round: number?)
		local part = Instance.new("Frame",icon)
		part.Position,part.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
		part.Rotation,part.BackgroundColor3,part.ZIndex = a,hex(color),parent.ZIndex
		style.round(part,round or 2)
		return part
	end
	local id = entry.id
	if id=="coconut" then
		piece(2,4,19,17,-16,"935136",10)
		piece(2,2,19,12,-16,"E5965C",10)
		piece(3,3,17,10,-16,"FFFFDA",10)
		piece(6,5,11,6,-16,"A25A39",8)
	elseif id=="log" or id=="board" then
		for i=0,1 do
			local y = 4+i*8
			piece(3,y,18,7,-24,"A15D38")
			piece(4,y,15,2,-24,"E19C61")
			piece(1,y+3,7,7,0,"FFCE81",6)
			piece(3,y+5,3,3,0,"B06539")
		end
	elseif id=="fiber" or id=="frond" then
		for i=0,2 do
			piece(3+i*5,2,6,16,10+i*20,({"53B96C","ABE675","72D56B"})[i+1],6)
		end
		piece(5,9,2,12,25,"E6DB83")
		piece(2,14,9,3,18,"CD8640")
	elseif id=="stone" or id=="clay" then
		local rock = piece(3,5,18,15,-18,if id=="stone" then "77869D" else "BC6A4D",5)
		style.edge(rock,"A8B5C9",1)
		piece(5,4,12,9,-18,if id=="stone" then "B7C7D6" else "E99870",4)
		piece(5,6,8,2,-18,"F6EEDA")
	elseif id=="mango" or id=="berry" then
		piece(4,4,16,17,28,if id=="mango" then "FF9A32" else "D84163",12)
		piece(6,7,4,7,30,"FFDA7D",4)
		piece(11,2,10,5,-27,"87DC6D",6)
	elseif id=="water" then
		piece(5,6,14,15,0,"33B6D7",6)
		piece(8,3,8,6,0,"89E3F8")
		piece(7,1,10,4,0,"CF9657")
		piece(7,9,3,8,0,"C9FFFF")
	elseif id=="core" or id=="rune" or id=="seal" then
		style.eye(icon,12,11,22)
	elseif id=="steel" then
		piece(2,7,21,10,-16,"7498AB")
		piece(2,6,20,5,-16,"DCECF5")
	elseif id=="bandage" or id=="salve" then
		piece(2,4,20,16,0,"F3EDD8",5)
		piece(9,6,6,12,0,"DD454A")
		piece(6,9,12,6,0,"DD454A")
	elseif id=="rope" then
		for i=1,3 do
			local ring=piece(2+i*2,2+i*2,19-i*4,19-i*4,0,"684023",10)
			style.edge(ring,"FFCD73",2)
		end
		piece(16,14,8,3,38,"F0B85A")
	else
		style.label(icon,"Symbol",entry.icon,19,"FFF4DC")
	end
end

return function(button: TextButton, index: number, item: string?, count: number, selected: boolean, belt: boolean?, uses: number?)
	local previous = button:FindFirstChild("Badge")
	local entry = if item then catalog[item] else nil
	local rim = button:FindFirstChildOfClass("UIStroke")
	if rim then
		rim.Color = hex(if selected then "FFDA88" elseif entry then rarity[entry.tier] or "63BCAB" else "35615E")
		rim.Thickness = if selected then 2.2 else 1.2
	end
	button.BackgroundColor3 = hex(if selected then "23564F" elseif entry then "143D40" else "0A242A")
	button.Text = if not entry and index <= 5 then tostring(index) else ""
	button.TextColor3 = hex(if selected then "FFDF98" else "729C99")
	if not entry then
		if previous then previous:Destroy() end
		return
	end
	local quantity = if uses then tostring(uses).."u" else "×"..count
	if previous and previous:GetAttribute("Item") == item then
		local qty = previous:FindFirstChild("Count")
		if qty and qty:IsA("TextLabel") then qty.Text = quantity end
		return
	end
	if previous then previous:Destroy() end
	local holder=Instance.new("Frame",button)
	holder.Name,holder.ZIndex,holder.BackgroundTransparency = "Badge",button.ZIndex+1,1
	holder.Size=UDim2.fromScale(1,1)
	holder:SetAttribute("Item",item)
	draw(holder,entry)
	local qty=style.label(holder,"Count",quantity,10,"FFF2CB")
	qty.TextXAlignment,qty.TextYAlignment=Enum.TextXAlignment.Right,Enum.TextYAlignment.Top
	qty.Position=UDim2.fromOffset(-2,2)
	qty.TextStrokeTransparency=0.25
	local caption=style.label(holder,"Item",short[entry.name] or entry.name,10,"F4F7E5")
	caption.Position,caption.Size=UDim2.new(0,2,1,-14),UDim2.new(1,-4,0,13)
	caption.TextTruncate=Enum.TextTruncate.AtEnd
	if belt then
		local key=style.label(holder,"Number",tostring(index),11,"AACEC2")
		key.TextXAlignment,key.TextYAlignment=Enum.TextXAlignment.Left,Enum.TextYAlignment.Top
		key.Position=UDim2.fromOffset(4,2)
	end
end
