--!strict
local shared = game:GetService("ReplicatedStorage").Shared
local H = require(shared.Harvest)
local Events = require(shared.Events)
local I = require(script.Parent.Inventory)
local map = require(script.Parent.Landscape)
local v,cf = Vector3.new,CFrame.new
local Harvest = {}
local function use(part: Part,prompt: ProximityPrompt,run: (Player)->())
	local ready = 0
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player)
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not h or h.Health<=0 or not h.RootPart or not player:GetAttribute("Playing") or not prompt.Parent
			or not ((h.RootPart.Position-part.Position).Magnitude<=10) or os.clock()<ready then return end
		ready = os.clock()+0.3
		run(player)
	end)
end
function Harvest.plot(plot: Part,inside: boolean)
	plot.Material,plot.Color = Enum.Material.Ground,Color3.fromHex("613728")
	if inside then
		local glass = Instance.new("Part")
		glass.Material,glass.Transparency,glass.Anchored,glass.CanCollide=Enum.Material.Glass,0.72,true,false
		glass.Size,glass.CFrame = v(6,5,6),plot.CFrame*cf(0,2.7,0)
		glass.Parent=plot
	end
	local fruit = Instance.new("Part",plot)
	fruit.Shape,fruit.Anchored,fruit.CanCollide,fruit.Transparency=Enum.PartType.Ball,true,false,1
	local age,watered,fed = -1,false,false
	local prompt = Instance.new("ProximityPrompt",plot)
	local function refresh()
		prompt.ActionText = if age<0 then "Sembrar · 1 semilla" elseif age>=60 then "Cosechar"
			elseif not watered and not inside then "Regar · 1 agua limpia" elseif not fed then "Abonar" else "Creciendo"
		prompt.ObjectText = if age<0 then plot.Name else "Calabaza · "..math.floor(age*100/60).."%"
		local size = 0.6+math.floor(age/15)*0.55
		fruit.Transparency=if age<0 then 1 else 0
		fruit.Color=Color3.fromHex(if age>=60 then "FFA12D" else "71B54E")
		fruit.Size=v(size,size*0.8,size)
		fruit.CFrame=plot.CFrame*cf(0,0.3+size*0.4,0)
	end
	use(plot,prompt,function(p)
		if age<0 then
			if I.trade(p,{Semillas=1},nil) then age=0 end
		elseif age>=60 then
			if I.trade(p,{},"Calabaza") then age,watered,fed=-1,false,false end
		elseif not watered and not inside then
			watered=I.trade(p,{["Agua limpia"]=1},nil)
		elseif not fed then
			fed=I.trade(p,{Abono=1},nil)
		end
		refresh()
	end)
	refresh()
	task.spawn(function()
		while plot.Parent do
			task.wait(1)
			if not plot.Parent then return end
			if age>=0 and age<60 then
				watered = watered or Events.wet(workspace:GetAttribute("Weather"))
				age=H.grow(age,watered,inside,fed)
				refresh()
			end
		end
	end)
end

function Harvest.fishing(world: Folder,seed: number)
	for i,location in {v(102,0,112),v(0,0,400),v(-400,0,0)} do
		local step = if i==1 then v(0,0,2) else -location.Unit*2
		for n=1,80 do
			local point = location+step*n
			local pos = map.floor(point.X,point.Z)
			if not pos or pos.Y<1 then continue end
			local rod = Instance.new("Part")
			rod.Name,rod.Size,rod.Anchored,rod.CanCollide="Pesca",v(0.65,5,0.65),true,false
			rod.Position,rod.Color,rod.Material=pos+v(0,2.45,0),Color3.fromHex("43DACB"),Enum.Material.Neon
			rod.Parent=world
			local prompt=Instance.new("ProximityPrompt",rod)
			local cast: Player? = nil
			local start,attempt = 0,0
			local key = seed+i
			local function reset()
				cast=nil
				prompt.ObjectText=if i==1 then "Lago" else "Costa"
				prompt.ActionText="Pescar · equipa caña"
				rod.Color=Color3.fromHex("43DACB")
			end
			reset()
			use(rod,prompt,function(player)
				if player:GetAttribute("GearTool")~="Caña" then player:SetAttribute("Aviso","Equipa una caña") return end
				if cast then
					if cast~=player then return end
					local catch = H.fish(key,attempt,i==1,os.clock()-start)
					if catch and I.trade(player,{},catch) then
						I.tool(player,"Caña")
						player:SetAttribute("Caught"..i,true)
						player:SetAttribute("Aviso","+ "..catch)
					else player:SetAttribute("Aviso",if catch then "Mochila llena" else "Demasiado pronto") end
					reset()
					return
				end
				attempt+=1
				local id = attempt
				cast,start=player,os.clock()
				prompt.ObjectText,prompt.ActionText=player.Name,"Espera el destello dorado"
				task.delay(H.bite(key,id),function()
					if not rod.Parent or id~=attempt or not cast then return end
					prompt.ActionText="¡Recoge ahora!"
					rod.Color=Color3.fromHex("FFD23D")
					task.wait(1.8)
					if rod.Parent and id==attempt then reset() end
				end)
			end)
			break
		end
	end
end
return Harvest
