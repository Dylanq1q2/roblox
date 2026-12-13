--!strict
local P=require(game:GetService("ReplicatedStorage").Shared.Profile)
local memory:{[number]:P.Data}={}
local store:GlobalDataStore?=nil
if workspace:GetAttribute("TestPersistence")==true and game.GameId~=0 then
	store=game:GetService("DataStoreService"):GetDataStore("Wildlands_Test_v1")
end
local G={}
local function show(p:Player,data:P.Data)
	memory[p.UserId]=data
	p:SetAttribute("Coins",data.coins)
	p:SetAttribute("XP",data.xp)
	p:SetAttribute("Wins",data.wins)
	p:SetAttribute("Best",data.best)
end
local function retry(fn:()->any): (boolean,any)
	for i=1,3 do
		local ok,value=pcall(fn)
		if ok then return true,value end
		task.wait(i)
	end
	return false,nil
end
function G.load(p:Player)
	local db=store
	local data=memory[p.UserId] or P.new()
	if db then
		local ok,saved=retry(function() return db:GetAsync(tostring(p.UserId)) end)
		if not ok or (saved~=nil and saved.version~=1) then
			p:SetAttribute("Result","Error de lectura")
			return
		end
		if saved then data=saved end
	end
	show(p,data)
	p:SetAttribute("Ready",true)
end
function G.finish(p:Player,id:string,won:boolean,nights:number,anger:number)
	local data=memory[p.UserId]
	if not data or not p:GetAttribute("Ready") then return end
	local function apply(old:P.Data?):P.Data
		return P.award(old or P.new(),id,won,nights,anger)
	end
	local db=store
	if db then
		local ok,saved=retry(function() return db:UpdateAsync(tostring(p.UserId),apply) end)
		if not ok then p:SetAttribute("Result","Error al guardar") return end
		show(p,saved)
	else show(p,apply(data)) end
end
local players=game:GetService("Players")
players.PlayerAdded:Connect(G.load)
for _,p in players:GetPlayers() do task.spawn(G.load,p) end
return G
