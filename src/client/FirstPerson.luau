--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Outfits = require(Shared:WaitForChild("Outfits"))
local HandItems = require(Shared:WaitForChild("HandItems"))
local Encounter = require(Shared:WaitForChild("Encounter"))
local Style = require(script.Parent.Style)

local player = Players.LocalPlayer
local FP = {}

local function hex(code: string): Color3
	return Color3.fromHex(code)
end

local function makeLimb(parent: Instance, name: string, size: Vector3, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

local function buildPropModel(itemName: string): (Model, BasePart)
	local visual = HandItems.forItem(itemName)
	local model = Instance.new("Model")
	model.Name = "HeldProp"
	local size = Vector3.new(visual.size[1], visual.size[2], visual.size[3])
	local mat = if visual.glow
		then Enum.Material.Neon
		elseif visual.shape == "rock" then Enum.Material.Slate
		elseif visual.shape == "log" or visual.shape == "rod" or visual.shape == "torch" then Enum.Material.Wood
		else Enum.Material.SmoothPlastic
	local main = makeLimb(model, "Main", size, hex(visual.primary), mat)
	if visual.shape == "fruit" then
		local mesh = Instance.new("SpecialMesh", main)
		mesh.MeshType = Enum.MeshType.Sphere
		local leaf = makeLimb(model, "Detail", Vector3.new(0.24, 0.1, 0.16), hex(visual.secondary), Enum.Material.Grass)
		leaf.CFrame = main.CFrame * CFrame.new(0, size.Y * 0.45, 0) * CFrame.Angles(0, 0, 0.35)
	elseif visual.shape == "torch" then
		main.Material = Enum.Material.Wood
		local head = makeLimb(model, "Flame", Vector3.new(size.X * 1.45, 0.28, size.Z * 1.45), hex(visual.secondary), Enum.Material.Neon)
		head.CFrame = main.CFrame * CFrame.new(0, size.Y * 0.52, 0)
		local light = Instance.new("PointLight", head)
		light.Color = hex(visual.secondary)
		light.Range = if itemName == "Faro portátil" then 36 else 22
		light.Brightness = 1.6
	elseif visual.shape == "cup" or visual.shape == "med" then
		local top = makeLimb(model, "Detail", Vector3.new(size.X * 0.85, size.Y * 0.28, size.Z * 0.85), hex(visual.secondary), if visual.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic)
		top.CFrame = main.CFrame * CFrame.new(0, size.Y * 0.38, 0)
	elseif visual.shape == "fish" then
		local tail = makeLimb(model, "Tail", Vector3.new(0.12, size.Y * 0.85, 0.28), hex(visual.secondary), Enum.Material.SmoothPlastic)
		tail.CFrame = main.CFrame * CFrame.new(0, 0, size.Z * 0.55)
	elseif visual.shape == "crystal" then
		local core = makeLimb(model, "Core", size * 0.55, hex(visual.secondary), Enum.Material.Neon)
		core.CFrame = main.CFrame
	end
	model.PrimaryPart = main
	return model, main
end

return function(ui: Frame)
	-- Retícula central discreta para primera persona
	local reticle = Instance.new("Frame", ui)
	reticle.Name = "Reticle"
	reticle.AnchorPoint = Vector2.new(0.5, 0.5)
	reticle.Position = UDim2.fromScale(0.5, 0.5)
	reticle.Size = UDim2.fromOffset(7, 7)
	reticle.BackgroundColor3 = hex("FFF4D9")
	reticle.BackgroundTransparency = 0.25
	reticle.Visible = false
	reticle.ZIndex = 2
	Instance.new("UICorner", reticle).CornerRadius = UDim.new(1, 0)
	local reticleStroke = Style.edge(reticle, "53E4CA", 1.5)

	local handsModel: Model? = nil
	local leftHand: Part? = nil
	local leftSleeve: Part? = nil
	local rightHand: Part? = nil
	local rightSleeve: Part? = nil
	local propModel: Model? = nil
	local currentItem: string? = nil
	local currentOutfitId = ""
	local bobPhase = 0
	local swingUntil = 0
	local swingDuration = 0.24
	local swingStep = 1
	local consumeUntil = 0
	local equipTime = 0
	local harvesting = false
	local hitFlashUntil = 0
	local inAttackReach = false
	local lastReachCheck = 0
	local reachParams = RaycastParams.new()
	reachParams.FilterType = Enum.RaycastFilterType.Exclude
	reachParams.RespectCanCollide = false
	local lastAllySync = 0
	local lastSubject: Humanoid? = nil
	local harborCharacter: Model? = nil

	local function destroyProp()
		if propModel then
			propModel:Destroy()
			propModel = nil
		end
	end

	local function destroyHands()
		destroyProp()
		if handsModel then
			handsModel:Destroy()
			handsModel = nil
			leftHand, leftSleeve, rightHand, rightSleeve = nil, nil, nil, nil
		end
	end

	local function ensureHands(outfit: Outfits.Outfit)
		if handsModel and handsModel.Parent and currentOutfitId == outfit.id then
			return
		end
		destroyHands()
		currentOutfitId = outfit.id
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local model = Instance.new("Model")
		model.Name = "FirstPersonHands"
		model.Parent = cam
		local skin = hex(outfit.skin)
		local shirt = hex(outfit.shirt)
		leftHand = makeLimb(model, "LeftHand", Vector3.new(0.36, 0.36, 0.92), skin, Enum.Material.SmoothPlastic)
		leftSleeve = makeLimb(model, "LeftSleeve", Vector3.new(0.42, 0.42, 0.55), shirt, Enum.Material.Fabric)
		rightHand = makeLimb(model, "RightHand", Vector3.new(0.36, 0.36, 0.92), skin, Enum.Material.SmoothPlastic)
		rightSleeve = makeLimb(model, "RightSleeve", Vector3.new(0.42, 0.42, 0.55), shirt, Enum.Material.Fabric)
		handsModel = model
	end

	local function heldItemName(): string?
		local rawSlot = player:GetAttribute("HeldSlot")
		local slot = if type(rawSlot) == "number" and rawSlot >= 1 and rawSlot <= 5 then rawSlot else 1
		local direct = player:GetAttribute("Slot" .. slot)
		if type(direct) == "string" and direct ~= "" then
			return direct
		end
		local tool = player:GetAttribute("GearTool")
		if type(tool) == "string" and tool ~= "" then
			return tool
		end
		local acc = player:GetAttribute("GearAccessory")
		if type(acc) == "string" and acc ~= "" then
			return acc
		end
		return nil
	end

	local function syncProp(itemName: string?)
		if itemName == currentItem and (itemName == nil or (propModel and propModel.Parent)) then
			return
		end
		currentItem = itemName
		equipTime = os.clock()
		destroyProp()
		if not itemName or not handsModel or not handsModel.Parent then
			return
		end
		local built = buildPropModel(itemName)
		built.Parent = handsModel
		propModel = built
	end

	local function setOutfitVisibility(character: Model?, hidden: boolean)
		if not character then
			return
		end
		local folder = character:FindFirstChild("WildlandsOutfit")
		if not folder then
			return
		end
		local value = if hidden then 1 else 0
		for _, node in folder:GetDescendants() do
			if node:IsA("BasePart") then
				node.LocalTransparencyModifier = value
			end
		end
	end

	local function syncAllies()
		local now = os.clock()
		if now - lastAllySync < 0.35 then
			return
		end
		lastAllySync = now
		for _, ally in Players:GetPlayers() do
			if ally == player then
				continue
			end
			local char = ally.Character
			if not char or not char.Parent then
				continue
			end
			local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
			if not hand or not hand:IsA("BasePart") then
				continue
			end
			local existing = hand:FindFirstChild("AllyHeldProp")
			if ally:GetAttribute("Playing") ~= true then
				if existing then
					existing:Destroy()
				end
				continue
			end
			local rawSlot = ally:GetAttribute("HeldSlot")
			local slot = if type(rawSlot) == "number" and rawSlot >= 1 and rawSlot <= 5 then rawSlot else 1
			local item = ally:GetAttribute("Slot" .. slot) or ally:GetAttribute("GearTool") or ally:GetAttribute("GearAccessory")
			local shown = if existing then existing:GetAttribute("ItemName") else nil
			if item ~= shown then
				if existing then
					existing:Destroy()
				end
				if type(item) == "string" and item ~= "" then
					local prop, main = buildPropModel(item)
					prop.Name = "AllyHeldProp"
					prop:SetAttribute("ItemName", item)
					local offset = CFrame.new(0, -hand.Size.Y * 0.4, -0.35) * CFrame.Angles(-math.pi / 2, 0, 0)
					local anchorCF = hand.CFrame * offset
					for _, part in prop:GetDescendants() do
						if part:IsA("BasePart") then
							local rel = main.CFrame:ToObjectSpace(part.CFrame)
							part.Anchored = false
							part.Massless = true
							part.CFrame = anchorCF * rel
							local weld = Instance.new("WeldConstraint")
							weld.Part0 = hand
							weld.Part1 = part
							weld.Parent = part
						end
					end
					prop.Parent = hand
				end
			end
		end
	end

	ProximityPromptService.PromptButtonHoldBegan:Connect(function(_, promptPlayer)
		if promptPlayer == player then
			harvesting = true
		end
	end)
	ProximityPromptService.PromptButtonHoldEnded:Connect(function(_, promptPlayer)
		if promptPlayer == player then
			harvesting = false
		end
	end)

	-- Animación de brazos en 3.ª persona compatible con AnimationConstraint y respaldo Motor6D
	RunService.PreSimulation:Connect(function()
		local now = os.clock()
		if now >= swingUntil and not harvesting then
			return
		end
		local char = player.Character
		if not char then
			return
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator and (animator :: any).EvaluationThrottled then
			return
		end
		local angle = 0
		if now < swingUntil then
			local p = 1 - (swingUntil - now) / swingDuration
			angle = math.sin(p * math.pi) * (if swingStep == 3 then 1.45 else 1.15)
		elseif harvesting then
			angle = math.abs(math.sin(now * 9)) * 0.9
		end
		local useLeft = now < swingUntil and swingStep == 2
		local armName = if useLeft then "LeftUpperArm" else "RightUpperArm"
		local jointName = if useLeft then "LeftShoulder" else "RightShoulder"
		local arm = char:FindFirstChild(armName)
		local joint = arm and (arm:FindFirstChildWhichIsA("AnimationConstraint") or arm:FindFirstChild(jointName))
		if not joint then
			local torso = char:FindFirstChild("Torso")
			joint = torso and torso:FindFirstChild(if useLeft then "Left Shoulder" else "Right Shoulder")
		end
		if joint and (joint:IsA("AnimationConstraint") or joint:IsA("Motor6D")) then
			local constraint = joint :: any
			constraint.Transform = CFrame.Angles(-angle, 0, 0) * constraint.Transform
		end
	end)

	local showHands = false
	RunService.RenderStepped:Connect(function(dt: number)
		local playing = player:GetAttribute("Playing") == true
		if not playing or not showHands then
			inAttackReach = false
			if os.clock() >= hitFlashUntil then
				reticle.Size = UDim2.fromOffset(7, 7)
				reticle.BackgroundColor3 = hex("FFF4D9")
				reticleStroke.Color = hex("53E4CA")
			end
			if handsModel and handsModel.Parent then
				handsModel.Parent = nil
			end
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local outfit = Outfits.resolve(player:GetAttribute("OutfitMode"), player:GetAttribute("Role"))
		ensureHands(outfit)
		if not handsModel or not leftHand or not leftSleeve or not rightHand or not rightSleeve then
			return
		end
		if handsModel.Parent ~= cam then
			handsModel.Parent = cam
		end
		syncProp(heldItemName())

		local now = os.clock()
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if now - lastReachCheck >= 0.08 then
			lastReachCheck = now
			inAttackReach = false
			if char and root and root:IsA("BasePart") then
				reachParams.FilterDescendantsInstances = { char }
				local result = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 14, reachParams)
				if result and result.Instance then
					local hit = result.Instance
					local mob: BasePart? = nil
					if hit:GetAttribute("Creature") == true and hit:IsA("BasePart") then
						mob = hit
					elseif hit.Parent and hit.Parent:GetAttribute("Creature") == true and hit.Parent:IsA("BasePart") then
						mob = hit.Parent
					end
					if mob then
						local delta = mob.Position - root.Position
						local dist = delta.Magnitude
						if dist > 0.001 then
							local facing = root.CFrame.LookVector:Dot(delta / dist)
							inAttackReach = Encounter.inReach(dist, facing, mob.Name == "Guardián")
						end
					end
				end
			end
		end
		local speed = if root and root:IsA("BasePart") then Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude else 0
		local bobScale = if Style.reduced then 0.25 else 1
		bobPhase += dt * (2.2 + speed * 0.42)
		local bobX = math.cos(bobPhase * 0.5) * math.min(0.05, speed * 0.003) * bobScale
		local bobY = math.sin(bobPhase) * math.min(0.05, speed * 0.003 + 0.01) * bobScale
		local raise = math.clamp((now - equipTime) / 0.16, 0, 1)
		local raiseDrop = (1 - raise) * -0.45

		local guardUntil = player:GetAttribute("GuardUntil") or 0
		local guarding = guardUntil > workspace:GetServerTimeNow()
		local guardKind = player:GetAttribute("GuardKind")

		local leftCF = CFrame.new(-0.78 + bobX, -0.68 + bobY, -1.25) * CFrame.Angles(0.18, 0.14, -0.08)
		local rightCF = CFrame.new(0.78 + bobX, -0.66 + bobY + raiseDrop, -1.25) * CFrame.Angles(0.2, -0.14, 0.08)

		if guarding and guardKind == "Block" then
			leftCF = CFrame.new(-0.44, -0.28, -0.95) * CFrame.Angles(0.65, 0.55, 0.4)
			rightCF = CFrame.new(0.44, -0.28, -0.95) * CFrame.Angles(0.65, -0.55, -0.4)
		elseif guarding and guardKind == "Dodge" then
			leftCF *= CFrame.new(-0.18, -0.05, 0.1) * CFrame.Angles(0, 0, 0.25)
			rightCF *= CFrame.new(-0.18, -0.05, 0.1) * CFrame.Angles(0, 0, 0.25)
		end

		if now < swingUntil then
			local p = 1 - (swingUntil - now) / swingDuration
			local arc = math.sin(p * math.pi)
			if swingStep == 2 then
				leftCF *= CFrame.new(0.28 * arc, 0.12 * arc, -0.58 * arc) * CFrame.Angles(-0.95 * arc, -0.42 * arc, 0.2 * arc)
			elseif swingStep == 3 then
				rightCF *= CFrame.new(-0.24 * arc, 0.2 * arc, -0.72 * arc) * CFrame.Angles(-1.15 * arc, 0.35 * arc, -0.2 * arc)
				leftCF *= CFrame.new(0.18 * arc, 0.12 * arc, -0.4 * arc) * CFrame.Angles(-0.7 * arc, -0.25 * arc, 0.15 * arc)
			else
				rightCF *= CFrame.new(-0.26 * arc, 0.12 * arc, -0.58 * arc) * CFrame.Angles(-0.95 * arc, 0.36 * arc, -0.15 * arc)
			end
		elseif harvesting then
			local chop = math.sin(now * 10) * 0.5 + 0.5
			rightCF *= CFrame.new(-0.14 * chop, 0.14 * chop, -0.34 * chop) * CFrame.Angles(-0.78 * chop, 0.2 * chop, 0)
		elseif now < consumeUntil then
			local eat = math.sin((1 - (consumeUntil - now) / 0.28) * math.pi)
			rightCF *= CFrame.new(-0.42 * eat, 0.34 * eat, 0.18 * eat) * CFrame.Angles(0.65 * eat, 0.45 * eat, 0)
		end

		local base = cam.CFrame
		leftHand.CFrame = base * leftCF
		leftSleeve.CFrame = base * leftCF * CFrame.new(0, 0, 0.45)
		rightHand.CFrame = base * rightCF
		rightSleeve.CFrame = base * rightCF * CFrame.new(0, 0, 0.45)

		if propModel and propModel.PrimaryPart then
			local hold = base * rightCF * CFrame.new(-0.04, 0.16, -0.48) * CFrame.Angles(0.25, -0.25, 0)
			local primary = propModel.PrimaryPart
			local primaryCF = primary.CFrame
			for _, part in propModel:GetDescendants() do
				if part:IsA("BasePart") then
					local rel = primaryCF:ToObjectSpace(part.CFrame)
					part.CFrame = hold * rel
				end
			end
		end

		if now < hitFlashUntil then
			reticle.Size = UDim2.fromOffset(12, 12)
			reticle.BackgroundColor3 = hex("FFD36E")
			reticleStroke.Color = hex("FFD36E")
		elseif inAttackReach then
			reticle.Size = UDim2.fromOffset(10, 10)
			reticle.BackgroundColor3 = hex("FF9275")
			reticleStroke.Color = hex("FF9275")
		else
			reticle.Size = UDim2.fromOffset(7, 7)
			reticle.BackgroundColor3 = hex("FFF4D9")
			reticleStroke.Color = hex("53E4CA")
		end
	end)

	function FP.swing(step: number?)
		swingStep = step or 1
		swingDuration = if swingStep == 3 then 0.30 else 0.24
		swingUntil = os.clock() + swingDuration
	end

	function FP.hit()
		hitFlashUntil = os.clock() + 0.2
		if not Style.reduced then
			reticle.Size = UDim2.fromOffset(14, 14)
			TweenService:Create(reticle, TweenInfo.new(0.18), { Size = UDim2.fromOffset(7, 7) }):Play()
		end
	end

	function FP.consume()
		consumeUntil = os.clock() + 0.28
	end

	function FP.update(playing: boolean, modalOpen: boolean, placing: boolean)
		local character = player.Character
		local subject = character and character:FindFirstChildOfClass("Humanoid")
		local observing = player:GetAttribute("AwaitingRescue") == true
		if observing then
			for _, ally in Players:GetPlayers() do
				local h = ally.Character and ally.Character:FindFirstChildOfClass("Humanoid")
				if ally ~= player and ally:GetAttribute("Playing") and h and h.Health > 0 then
					subject = h
					break
				end
			end
		end
		local first = playing and not observing and subject ~= nil and subject.Health > 0
		local targetMode = if first then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
		local camera = workspace.CurrentCamera
		-- Classic keeps the previous zoom. Enforce a third-person floor outside a live run.
		if player.CameraMode ~= targetMode or lastSubject ~= subject or player.CameraMinZoomDistance ~= (if first then 0.5 else 10) then
			player.CameraMaxZoomDistance = 28
			player.CameraMinZoomDistance = if first then 0.5 else 10
			player.CameraMode = targetMode
			lastSubject = subject
			if camera and subject then
				camera.CameraType = Enum.CameraType.Custom
				camera.CameraSubject = subject
			end
		end
		-- Face the gate once per new lobby character, then leave orbit control to the player.
		if camera and character and character ~= harborCharacter and subject and subject.RootPart
			and subject.Health > 0 and not playing and not observing and not player:GetAttribute("Ending")
			and not player:GetAttribute("Loading") and not workspace:GetAttribute("ReservedRound") then
			local target = subject.RootPart.Position + Vector3.yAxis * 1.5
			local spawnPoint = workspace:FindFirstChild("Spawn")
			if spawnPoint and spawnPoint:IsA("SpawnLocation") and (target - spawnPoint.Position).Magnitude < 20 then
				harborCharacter = character
				camera.CameraType = Enum.CameraType.Scriptable
				camera.Focus = CFrame.new(target)
				camera.CFrame = CFrame.lookAt(target + Vector3.new(0, 3.2, 12), target)
				RunService.RenderStepped:Once(function()
					if camera.CameraType == Enum.CameraType.Scriptable then
						camera.CameraType = Enum.CameraType.Custom
					end
				end)
			end
		end
		showHands = first and not modalOpen and not placing
		reticle.Visible = first and not modalOpen
		setOutfitVisibility(character, first)
		if not first then
			harvesting = false
			destroyHands()
		else
			syncAllies()
		end
	end

	return FP
end
