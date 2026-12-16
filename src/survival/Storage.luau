--!strict
local Bag = require(game:GetService("ReplicatedStorage").Shared.Bag)
local View = require(game:GetService("ReplicatedStorage").Shared.StorageView)
local inventory = require(script.Parent.Inventory)
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Action") :: RemoteEvent
type Chest = { bag: Bag.Bag, view: View.State }
local boxes: {[Instance]: Chest} = {}
local last: {[Player]: number} = setmetatable({}, {__mode="k"}) :: any
local Storage = {}
local function near(p: Player, box: Part): boolean
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	return p:GetAttribute("Playing")==true and h~=nil and h.Health>0 and h.RootPart~=nil
		and (h.RootPart.Position-box.Position).Magnitude<=11
end
function Storage.attach(box: Part)
	boxes[box] = { bag = {}, view = View.new() }
	box.Destroying:Once(function() boxes[box]=nil end)
	local prompt = Instance.new("ProximityPrompt",box)
	prompt.ActionText = "Almacén común"
	prompt.Triggered:Connect(function(player)
		if boxes[box] and near(player,box) then remote:FireClient(player,"OpenBox",box) end
	end)
end
remote.OnServerEvent:Connect(function(p,kind,box,slot,deposit,expected)
	if kind~="Box" or typeof(box)~="Instance" or not box:IsA("Part") or not boxes[box]
		or not box.Parent or not near(p,box) or type(deposit)~="boolean"
		or type(expected)~="string" or #expected>128
		or type(slot)~="number" or slot%1~=0 or slot<1 or slot>(if deposit then 25 else 20)
		or os.clock()<(last[p] or 0) then return end
	last[p]=os.clock()+0.16
	local chest = boxes[box]
	local result = inventory.exchange(p, chest.bag, chest.view, slot, deposit, expected)
	if result ~= "Moved" then
		remote:FireClient(p, "BoxResult", box, deposit, result)
		return
	end
	for i=1,20 do
		box:SetAttribute("Stack"..i, View.update(chest.view, i, chest.bag[i]))
	end
	box:SetAttribute("Stored",next(chest.bag)~=nil)
end)
return Storage
