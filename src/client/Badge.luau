--!strict
local colors: {[string]: string} = {
	Natural="60D39A",Procesados="D2AB82",Alimentos="FF9462",Bebidas="66DDFF",Medicina="FF6A88",
	["Exploración"]="FDCC5A",Equipo="BE9AFE",Ancestrales="6BFFE0",Agricultura="98DD63",
	["Construcción"]="F0B471",
}
return function(parent: TextButton, category: string, id: string)
	local holder = Instance.new("Frame",parent)
	holder.Name="Badge"
	holder.Size,holder.Position=UDim2.fromOffset(17,17),UDim2.fromOffset(4,3)
	holder.BackgroundTransparency=1
	local function mark(x: number,y: number,w: number,h: number,angle: number,color: string)
		local line=Instance.new("Frame",holder)
		line.Position,line.Size=UDim2.fromOffset(x,y),UDim2.fromOffset(w,h)
		line.Rotation,line.BackgroundColor3,line.BorderSizePixel=angle,Color3.fromHex(color),0
		Instance.new("UICorner",line).CornerRadius=UDim.new(0,2)
	end
	local color=colors[category] or "F5CE7D"
	if category=="Medicina" then
		mark(5,1,5,14,0,color)
		mark(1,5,14,5,0,color)
	elseif category=="Natural" or category=="Agricultura" then
		mark(3,3,10,9,-30,color)
		mark(6,5,2,11,40,"E1FFCE")
	elseif id=="rope" then
		for i=0,2 do mark(2,2+i*4,12,3,15,color) end
	elseif category=="Alimentos" then
		mark(2,4,12,11,10,color)
		mark(7,1,7,3,-30,"99EC66")
	else
		mark(3,3,10,10,45,color)
		mark(7,6,3,4,45,"143046")
	end
end
