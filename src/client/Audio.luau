--!strict
local service = game:GetService("SoundService")
local player = game:GetService("Players").LocalPlayer
local Audio = {}
local channels: {[string]:SoundGroup} = {}
for group,level in {Music=0.25,Effects=0.5,Interface=0.5} do
	local channel=Instance.new("SoundGroup")
	channel.Name,channel.Volume=group,level
	channel.Parent=service
	channels[group]=channel
end
function Audio.volume(group: string,step: boolean): number
	local channel=channels[group]
	if step then channel.Volume=(math.round(channel.Volume*4)+1)%5/4 end
	return math.round(channel.Volume*100)
end
local sounds: {[string]:Sound} = {}
local function register(id: string,name: string,channel: string,volume: number)
	local sound=Instance.new("Sound")
	sound.Name,sound.SoundId,sound.SoundGroup=id,"rbxasset://sounds/"..name,channels[channel]
	sound.Volume,sound.Parent=volume,service
	sounds[id]=sound
end
register("Select","volume_slider.ogg","Interface",0.26)
register("Reward","volume_slider.ogg","Interface",0.57)
register("Craft","action_get_up.mp3","Effects",0.37)
register("Gather","action_jump_land.mp3","Effects",0.4)
register("Impact","action_jump_land.mp3","Effects",0.58)
register("Rain","impact_water.mp3","Effects",0.18)
register("Note","volume_slider.ogg","Music",0.24)
function Audio.play(id: string,pitch: number)
	local cue=sounds[id]
	cue.PlaybackSpeed=pitch
	cue.TimePosition=0
	cue:Play()
end
-- Original intervals for a sparse temporary chime score.
local patterns: {[string]:{number}}={
	Port={0,7,12,16,14,7,4,7},Island={0,4,9,7,4,0,2,7},
	Night={-5,0,3,-2,-5,2,3,7},Event={0,7,3,12,7,10,5,3},Boss={-7,0,-7,1,-7,3,1,0},
}
task.spawn(function()
	local n=0
	while true do
		local playing=player:GetAttribute("Playing")
		local weather=workspace:GetAttribute("Weather")
		local key=if not playing then "Port" elseif workspace:FindFirstChild("Guardián") then "Boss"
			elseif workspace:GetAttribute("Phase")=="Noche" then "Night"
			elseif weather=="Eclipse" or weather=="Erupción" then "Event" else "Island"
		local speed=if key=="Boss" then 0.41 else 0.82
		if n%8<4 or key=="Boss" or (workspace:GetAttribute("Hostility") or 0)>60 then
			Audio.play("Note",0.76*2^(patterns[key][n%8+1]/12))
		end
		if n%4==0 and playing and (weather=="Lluvia" or weather=="Tormenta") then Audio.play("Rain",0.65) end
		n+=1
		task.wait(speed)
	end
end)
return Audio
