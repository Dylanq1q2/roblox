--!strict
local Bag = require(game:GetService("ReplicatedStorage").Shared.Bag)
local inventory = require(script.Parent.Inventory)
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
local boxes: {[Instance]: Bag.Bag} = {}
local last: {[Player]: number} = setmetatable({}, {__mode="k"}) :: any
local Storage = {}
local function near(p: Player, box: Part): boolean
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	return p:GetAttribute("Playing")==true and h~=nil and h.Health>0 and h.RootPart~=nil
		and (h.RootPart.Position-box.Position).Magnitude<=11
end
function Storage.attach(box: Part)
	boxes[box] = {}
	box.Destroying:Once(function() boxes[box]=nil end)
	local prompt = Instance.new("ProximityPrompt",box)
	prompt.ActionText = "Almacén común"
	prompt.Triggered:Connect(function(player)
		if boxes[box] and near(player,box) then remote:FireClient(player,"OpenBox",box) end
	end)
end
remote.OnServerEvent:Connect(function(p,kind,box,slot,deposit)
	if kind~="Box" or typeof(box)~="Instance" or not box:IsA("Part") or not boxes[box]
		or not box.Parent or not near(p,box) or type(deposit)~="boolean"
		or type(slot)~="number" or slot%1~=0 or slot<1 or slot>(if deposit then 25 else 20)
		or os.clock()<(last[p] or 0) then return end
	last[p]=os.clock()+0.16
	local bag=boxes[box]
	if not inventory.exchange(p,bag,slot,deposit) then return end
	for i=1,20 do
		local item = bag[i]
		box:SetAttribute("Stack"..i,if item then item.name.." ×"..item.count else nil)
	end
	box:SetAttribute("Stored",next(bag)~=nil)
end)
return Storage
