--!strict
local Players = game:GetService("Players")
local Outfits = require(game:GetService("ReplicatedStorage").Shared.Outfits)

local A = {}

local function hex(code: string): Color3
	return Color3.fromHex(code)
end

local function clearAvatarExtras(character: Model)
	for _, child in character:GetChildren() do
		if
			child:IsA("Accessory")
			or child:IsA("Shirt")
			or child:IsA("Pants")
			or child:IsA("ShirtGraphic")
			or child:IsA("CharacterMesh")
		then
			child:Destroy()
		end
	end
end

local function makePart(
	folder: Folder,
	target: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: string,
	material: Enum.Material,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = hex(color)
	part.Material = material
	if shape then
		part.Shape = shape
	end
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CFrame = target.CFrame * offset
	part.Parent = folder
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = target
	weld.Part1 = part
	weld.Parent = part
	return part
end

local function buildProps(character: Model, outfit: Outfits.Outfit)
	local old = character:FindFirstChild("WildlandsOutfit")
	if old then
		old:Destroy()
	end
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local head = character:FindFirstChild("Head")
	if not torso or not torso:IsA("BasePart") or not head or not head:IsA("BasePart") then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "WildlandsOutfit"
	folder.Parent = character

	-- Chaleco de campo y cinturón
	local vestSize = torso.Size + Vector3.new(0.16, -0.1, 0.16)
	makePart(folder, torso, "Chaleco", vestSize, CFrame.new(0, 0.04, 0), outfit.vest, Enum.Material.SmoothPlastic)
	makePart(
		folder,
		torso,
		"Cinturon",
		Vector3.new(torso.Size.X + 0.18, 0.24, torso.Size.Z + 0.18),
		CFrame.new(0, -torso.Size.Y * 0.42, 0),
		outfit.boots,
		Enum.Material.Leather
	)
	makePart(
		folder,
		torso,
		"Hebilla",
		Vector3.new(0.32, 0.22, 0.08),
		CFrame.new(0, -torso.Size.Y * 0.42, -(torso.Size.Z / 2 + 0.09)),
		"F2C75C",
		Enum.Material.Metal
	)

	if outfit.id == "Socorrista" then
		makePart(
			folder,
			torso,
			"CruzV",
			Vector3.new(0.18, 0.56, 0.08),
			CFrame.new(0.38, 0.22, -(torso.Size.Z / 2 + 0.09)),
			"53E4CA",
			Enum.Material.SmoothPlastic
		)
		makePart(
			folder,
			torso,
			"CruzH",
			Vector3.new(0.56, 0.18, 0.08),
			CFrame.new(0.38, 0.22, -(torso.Size.Z / 2 + 0.09)),
			"53E4CA",
			Enum.Material.SmoothPlastic
		)
	end

	-- Mochila de expedición con saco enrollado y farol luminoso
	local packZ = torso.Size.Z / 2 + 0.52
	makePart(
		folder,
		torso,
		"MochilaCampo",
		Vector3.new(1.55, 1.75, 0.85),
		CFrame.new(0, 0.05, packZ),
		outfit.pack,
		Enum.Material.SmoothPlastic
	)
	makePart(
		folder,
		torso,
		"TapaMochila",
		Vector3.new(1.6, 0.35, 0.9),
		CFrame.new(0, 0.82, packZ),
		outfit.vest,
		Enum.Material.SmoothPlastic
	)
	local roll = makePart(
		folder,
		torso,
		"SacoEnrollado",
		Vector3.new(1.86, 0.52, 0.52),
		CFrame.new(0, 1.16, packZ),
		"41877A",
		Enum.Material.SmoothPlastic,
		Enum.PartType.Cylinder
	)
	roll.CastShadow = false
	local badge = CFrame.new(0, 0.16, packZ + 0.455)
	makePart(folder, torso, "Insignia", Vector3.new(0.48,0.48,0.08),
		badge * CFrame.Angles(0,0,math.pi/4), "EAB55E", Enum.Material.Metal)
	makePart(folder, torso, "Jade", Vector3.new(0.31,0.31,0.08),
		badge * CFrame.new(0,0,0.045) * CFrame.Angles(0,0,math.pi/4), "28836E", Enum.Material.SmoothPlastic)
	for _, side in { -1, 1 } do
		makePart(folder, torso, "Ceñidor", Vector3.new(0.14,0.56,0.56),
			CFrame.new(side*0.52,1.16,packZ), outfit.boots, Enum.Material.Leather, Enum.PartType.Cylinder)
		makePart(folder, torso, "Tira", Vector3.new(0.14,1.66,0.07),
			CFrame.new(side*0.52,0.08,packZ+0.45), outfit.boots, Enum.Material.Leather)
		makePart(
			folder,
			torso,
			"Correa",
			Vector3.new(0.2, 1.25, 0.14),
			CFrame.new(side * 0.45, 0.1, -(torso.Size.Z / 2 + 0.08)),
			outfit.boots,
			Enum.Material.Leather
		)
	end
	local lamp = makePart(
		folder,
		torso,
		"FarolMochila",
		Vector3.new(0.36, 0.52, 0.36),
		CFrame.new(0.84, -0.32, packZ + 0.12),
		outfit.glow,
		Enum.Material.Neon
	)
	makePart(
		folder,
		torso,
		"TapaFarol",
		Vector3.new(0.42, 0.12, 0.42),
		CFrame.new(0.84, -0.02, packZ + 0.12),
		"2F241C",
		Enum.Material.Metal
	)
	local light = Instance.new("PointLight")
	light.Color = hex(outfit.glow)
	light.Range = 8
	light.Brightness = 0.65
	light.Parent = lamp

	-- Mangas en brazos superiores
	for _, armName in { "LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm" } do
		local arm = character:FindFirstChild(armName)
		if arm and arm:IsA("BasePart") then
			makePart(
				folder,
				arm,
				"Manga",
				Vector3.new(arm.Size.X + 0.08, arm.Size.Y * 0.62, arm.Size.Z + 0.08),
				CFrame.new(0, arm.Size.Y * 0.18, 0),
				outfit.shirt,
				Enum.Material.SmoothPlastic
			)
		end
	end

	-- Botas en piernas inferiores
	for _, legName in { "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" } do
		local leg = character:FindFirstChild(legName)
		if leg and leg:IsA("BasePart") then
			makePart(
				folder,
				leg,
				"Bota",
				Vector3.new(leg.Size.X + 0.1, leg.Size.Y * 0.65, leg.Size.Z + 0.14),
				CFrame.new(0, -leg.Size.Y * 0.2, -0.03),
				outfit.boots,
				Enum.Material.Leather
			)
		end
	end

	-- Pelo estilizado y sombrero opcional
	makePart(
		folder,
		head,
		"CabelloTop",
		Vector3.new(head.Size.X + 0.14, 0.42, head.Size.Z + 0.14),
		CFrame.new(0, head.Size.Y * 0.44, 0.04),
		outfit.hair,
		Enum.Material.SmoothPlastic
	)
	makePart(
		folder,
		head,
		"CabelloNuca",
		Vector3.new(head.Size.X + 0.1, head.Size.Y * 0.65, 0.3),
		CFrame.new(0, 0.05, head.Size.Z * 0.44),
		outfit.hair,
		Enum.Material.SmoothPlastic
	)
	if outfit.hat then
		if outfit.id == "Socorrista" then
			makePart(
				folder,
				head,
				"Gorra",
				Vector3.new(head.Size.X + 0.18, 0.46, head.Size.Z + 0.18),
				CFrame.new(0, head.Size.Y * 0.48, 0),
				outfit.hat,
				Enum.Material.Fabric
			)
			makePart(
				folder,
				head,
				"Visera",
				Vector3.new(head.Size.X + 0.12, 0.1, 0.65),
				CFrame.new(0, head.Size.Y * 0.3, -head.Size.Z * 0.62),
				outfit.boots,
				Enum.Material.Fabric
			)
		else
			local brim = makePart(
				folder,
				head,
				"AlaSombrero",
				Vector3.new(0.14, 2.35, 2.35),
				CFrame.new(0, head.Size.Y * 0.44, 0) * CFrame.Angles(0, 0, math.pi / 2),
				outfit.hat,
				Enum.Material.Fabric,
				Enum.PartType.Cylinder
			)
			brim.CastShadow = false
			makePart(
				folder,
				head,
				"CopaSombrero",
				Vector3.new(head.Size.X + 0.08, 0.65, head.Size.Z + 0.08),
				CFrame.new(0, head.Size.Y * 0.72, 0),
				outfit.hat,
				Enum.Material.Fabric
			)
			makePart(
				folder,
				head,
				"CintaSombrero",
				Vector3.new(head.Size.X + 0.12, 0.14, head.Size.Z + 0.12),
				CFrame.new(0, head.Size.Y * 0.52, 0),
				outfit.boots,
				Enum.Material.Leather
			)
		end
	end
end

local function applyBodyColors(character: Model, outfit: Outfits.Outfit)
	local colors = character:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", character)
	local skin, shirt, pants = hex(outfit.skin), hex(outfit.shirt), hex(outfit.pants)
	colors.HeadColor3 = skin
	colors.LeftArmColor3 = skin
	colors.RightArmColor3 = skin
	colors.TorsoColor3 = shirt
	colors.LeftLegColor3 = pants
	colors.RightLegColor3 = pants
end

function A.apply(player: Player, targetCharacter: Model?)
	local character = targetCharacter or player.Character
	if not character then
		return
	end
	local deadline = os.clock() + 3
	while not character.Parent and os.clock() < deadline do
		if not player.Parent then
			return
		end
		task.wait()
	end
	if not character.Parent then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid", 5) :: Humanoid?
		if not humanoid or not character.Parent then
			return
		end
	end
	local outfit = Outfits.resolve(player:GetAttribute("OutfitMode"), player:GetAttribute("Role"))
	player:SetAttribute("OutfitId", outfit.id)

	if not character:GetAttribute("BlockyReady") and not character:GetAttribute("ApplyingOutfit") then
		character:SetAttribute("ApplyingOutfit", true)
		clearAvatarExtras(character)
		local desc = Instance.new("HumanoidDescription")
		desc.Head = 0
		desc.Torso = 0
		desc.LeftArm = 0
		desc.RightArm = 0
		desc.LeftLeg = 0
		desc.RightLeg = 0
		desc.BodyTypeScale = 0
		desc.ProportionScale = 0
		desc.HeightScale = 1
		desc.WidthScale = 1
		desc.DepthScale = 1
		desc.HeadScale = 1
		desc.HeadColor = hex(outfit.skin)
		desc.LeftArmColor = hex(outfit.skin)
		desc.RightArmColor = hex(outfit.skin)
		desc.TorsoColor = hex(outfit.shirt)
		desc.LeftLegColor = hex(outfit.pants)
		desc.RightLegColor = hex(outfit.pants)
		pcall(function()
			(humanoid :: any):ApplyDescriptionResetAsync(desc)
		end)
		character:SetAttribute("ApplyingOutfit", nil)
		if not character.Parent or player.Character ~= character then
			return
		end
		character:SetAttribute("BlockyReady", true)
	end

	clearAvatarExtras(character)
	applyBodyColors(character, outfit)
	buildProps(character, outfit)
end

local function hook(player: Player)
	if player:GetAttribute("OutfitMode") == nil then
		player:SetAttribute("OutfitMode", "Auto")
	end
	player.CharacterAdded:Connect(function(char)
		task.defer(A.apply, player, char)
	end)
	player.CharacterAppearanceLoaded:Connect(function(char)
		task.defer(A.apply, player, char)
	end)
	if player.Character then
		task.defer(A.apply, player, player.Character)
	end
end

Players.PlayerAdded:Connect(hook)
for _, player in Players:GetPlayers() do
	hook(player)
end

return A
