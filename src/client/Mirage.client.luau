--!strict
local player = game:GetService("Players").LocalPlayer
local tween = game:GetService("TweenService")
local offset = require(game:GetService("ReplicatedStorage").Shared.Mirage)
local style = require(script.Parent.Style)
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={workspace.Terrain}
local beat=0
local function appear(at: Vector3,eye: Vector3)
	local model = Instance.new("Model")
	model.Name="Eco"
	local base=CFrame.lookAt(at,Vector3.new(eye.X,at.Y,eye.Z))
	local function piece(x: number,y: number,z: number,w: number,h: number,color: string)
		local part=Instance.new("Part")
		part.Size,part.CFrame=Vector3.new(w,h,w),base*CFrame.new(x,y,z)
		part.Anchored=true
		Instance.new("SpecialMesh",part).MeshType=Enum.MeshType.Sphere
		part.CanCollide,part.CanQuery,part.CanTouch,part.CastShadow=false,false,false,false
		part.Color,part.Transparency=Color3.fromHex(color),1
		part.Material=Enum.Material.Neon
		part.Parent=model
		tween:Create(part,TweenInfo.new(0.82,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,0,true),{Transparency=0.28}):Play()
	end
	piece(0,3,0,2.4,6.6,"130E21")
	piece(0,6,0,1.8,2,"130E21")
	for _,side in {-1,1} do piece(side*0.34,6,-0.86,0.28,0.16,"73FFDA") end
	model.Parent=workspace
	game:GetService("Debris"):AddItem(model,1.8)
end
while task.wait(9) do
	if not player:GetAttribute("Playing") then beat=0 continue end
	beat+=1
	local angle=offset(workspace:GetAttribute("IslandSeed") or 1,player.UserId,beat,player:GetAttribute("Cordura") or 100,style.reduced)
	local cam=workspace.CurrentCamera
	if not angle or not cam then continue end
	local frame=cam.CFrame
	local spot=(frame*CFrame.Angles(0,angle,0)*CFrame.new(0,0,-34)).Position
	local hit=workspace:Raycast(spot+Vector3.yAxis*32,-Vector3.yAxis*75,filter)
	if hit and hit.Material~=Enum.Material.Water then appear(hit.Position,frame.Position) end
end
