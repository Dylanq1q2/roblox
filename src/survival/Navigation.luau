--!strict
local service = game:GetService("PathfindingService")
local landscape = require(script.Parent.Landscape)
local tween = game:GetService("TweenService")
local paths: {[Part]: {ready: number,points: {PathWaypoint},index: number}} = setmetatable({}, {__mode="k"}) :: any
local mask = RaycastParams.new()
mask.RespectCanCollide = true
mask.FilterType = Enum.RaycastFilterType.Include
local inFlight = 0
local flat = Vector3.new(1,0,1)

return function(mob: Part,target: Vector3,speed: number)
	local origin = mob.Position
	mask.FilterDescendantsInstances = {workspace.Terrain,workspace.Isla}
	local delta = (target-origin)*flat
	if delta.Magnitude<0.6 then return end
	local state = paths[mob]
	if not state then
		state = {ready=0,points={},index=1}
		paths[mob]=state
	end
	local straight = delta.Unit*math.min(delta.Magnitude,speed)
	local probe = origin+straight
	local floor = landscape.floor(probe.X,probe.Z,origin.Y+6)
	if not floor or floor.Y<0.5 or math.abs(floor.Y+mob.Size.Y/2-origin.Y)>4
		or workspace:Raycast(origin,straight,mask) or state.points[state.index] then
		if os.clock()>=state.ready and inFlight<2 then
			state.ready=os.clock()+4
			inFlight+=1
			local cache=state
			task.spawn(function()
				local path = service:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
				local ok = pcall(function() path:ComputeAsync(origin,target) end)
				inFlight-=1
				if ok and mob.Parent and path.Status==Enum.PathStatus.Success then
					cache.points,cache.index=path:GetWaypoints(),2
				end
				path:Destroy()
			end)
		end
		local nextPoint = state.points[state.index]
		if not nextPoint then return end
		delta=(nextPoint.Position-origin)*flat
		if delta.Magnitude<1 then state.index+=1 return end
		if delta.Magnitude<=speed then state.index+=1 end
		probe=origin+delta.Unit*math.min(delta.Magnitude,speed)
		floor=landscape.floor(probe.X,probe.Z,origin.Y+6)
	end
	if not floor or floor.Y<0.5 then return end
	local dest = floor+Vector3.yAxis*(mob.Size.Y/2)
	if math.abs(dest.Y-origin.Y)>5 or workspace:Raycast(origin,dest-origin,mask) then return end
	tween:Create(mob,TweenInfo.new(0.94,Enum.EasingStyle.Linear),{CFrame=CFrame.lookAt(dest,dest+delta)}):Play()
end
