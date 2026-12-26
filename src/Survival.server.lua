local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local combat = Instance.new("RemoteEvent")
combat.Name = "SurvivalCombat"
combat.Parent = ReplicatedStorage
local infectedFolder = Instance.new("Folder")
infectedFolder.Name = "Infected"
infectedFolder.Parent = Workspace
local lootFolder = Instance.new("Folder")
lootFolder.Name = "Supplies"
lootFolder.Parent = Workspace

local stations = {
	Vector3.new(-100, 2, -90), Vector3.new(95, 2, -85),
	Vector3.new(-95, 2, 90), Vector3.new(100, 2, 92),
	Vector3.new(0, 2, -110), Vector3.new(0, 2, 120),
}
local lootTypes = {"Food", "Water", "Bandage", "Ammo"}
local nextAttack = {}

local function createTool(name, tip, color)
	local tool = Instance.new("Tool")
	tool.Name = name
	tool.ToolTip = tip
	tool.CanBeDropped = false
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = name == "Rusty Pistol" and Vector3.new(0.5, 0.7, 1.5) or Vector3.new(0.35, 1.4, 0.35)
	handle.Color = color
	handle.CanCollide = false
	handle.Parent = tool
	return tool
end

local function spawnSupply(position, lootType)
	local crate = Instance.new("Part")
	crate.Name = lootType .. " supply"
	crate.Size = Vector3.new(2, 1.3, 2)
	crate.Position = position
	crate.Anchored = true
	crate.Material = Enum.Material.WoodPlanks
	crate.Color = Color3.fromRGB(111, 85, 55)
	crate.Parent = lootFolder
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Collect " .. lootType
	prompt.ObjectText = "Scavenged supplies"
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 10
	prompt.Parent = crate
	prompt.Triggered:Connect(function(player)
		if not crate.Parent or not player.Character or not player.Character.PrimaryPart then return end
		if (player.Character.PrimaryPart.Position - crate.Position).Magnitude > 13 then return end
		if lootType == "Bandage" then
			player:SetAttribute("Bandages", (player:GetAttribute("Bandages") or 0) + 1)
		elseif lootType == "Food" or lootType == "Water" then
			local stock = lootType == "Food" and "Rations" or "Canteens"
			player:SetAttribute(stock, (player:GetAttribute(stock) or 0) + 1)
		else
			player:SetAttribute("Ammo", (player:GetAttribute("Ammo") or 0) + 8)
		end
		crate:Destroy()
		task.delay(50, function() spawnSupply(position, lootType) end)
	end)
end

for index, station in ipairs(stations) do
	for slot = 1, 3 do
		local kind = lootTypes[(index + slot - 2) % #lootTypes + 1]
		spawnSupply(station + Vector3.new(slot * 6 - 12, -1.35, 14), kind)
	end
end

local function infectedPart(model, name, size, position, color, root)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.Parent = model
	if root then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
	end
	return part
end

local function spawnInfected(station)
	if #infectedFolder:GetChildren() >= 24 then return end
	local model = Instance.new("Model")
	model.Name = "Wanderer"
	local position = station + Vector3.new(math.random(-25, 25), 0, math.random(-25, 25))
	local root = infectedPart(model, "HumanoidRootPart", Vector3.new(2, 2, 1), position, Color3.fromRGB(72, 91, 66))
	root.Transparency = 1
	root.CanCollide = true
	infectedPart(model, "Torso", Vector3.new(2, 2, 1), position, Color3.fromRGB(92, 102, 82), root)
	infectedPart(model, "Head", Vector3.new(1.1, 1.1, 1.1), position + Vector3.new(0, 1.6, 0), Color3.fromRGB(124, 155, 100), root)
	infectedPart(model, "Left Arm", Vector3.new(0.7, 2, 0.7), position + Vector3.new(-1.4, 0, 0), Color3.fromRGB(124, 155, 100), root)
	infectedPart(model, "Right Arm", Vector3.new(0.7, 2, 0.7), position + Vector3.new(1.4, 0, 0), Color3.fromRGB(124, 155, 100), root)
	infectedPart(model, "Left Leg", Vector3.new(0.8, 2, 0.8), position + Vector3.new(-0.5, -1.9, 0), Color3.fromRGB(48, 57, 63), root)
	infectedPart(model, "Right Leg", Vector3.new(0.8, 2, 0.8), position + Vector3.new(0.5, -1.9, 0), Color3.fromRGB(48, 57, 63), root)
	local humanoid = Instance.new("Humanoid")
	humanoid.RequiresNeck = false
	humanoid.MaxHealth = 65
	humanoid.Health = 65
	humanoid.WalkSpeed = 9
	humanoid.Parent = model
	model.PrimaryPart = root
	model.Parent = infectedFolder
	root:SetNetworkOwner(nil)
	local lastHit = 0
	humanoid.Died:Connect(function()
		task.delay(2, function() model:Destroy() end)
		task.delay(30, function() spawnInfected(station) end)
	end)
	task.spawn(function()
		while model.Parent and humanoid.Health > 0 do
			local target, distance = nil, 75
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				local human = character and character:FindFirstChildOfClass("Humanoid")
				local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
				if human and human.Health > 0 and playerRoot then
					local gap = (playerRoot.Position - root.Position).Magnitude
					if gap < distance then target, distance = human, gap end
				end
			end
			if target and target.Parent and target.Parent.PrimaryPart then
				humanoid:MoveTo(target.Parent.PrimaryPart.Position)
				if distance < 4.5 and os.clock() - lastHit > 1.5 then
					local params = RaycastParams.new()
					params.FilterDescendantsInstances = {model}
					params.FilterType = Enum.RaycastFilterType.Exclude
					local hit = Workspace:Raycast(root.Position, target.Parent.PrimaryPart.Position - root.Position, params)
					if hit and hit.Instance:IsDescendantOf(target.Parent) then
						lastHit = os.clock()
						target:TakeDamage(9)
					end
				end
			else
				humanoid:MoveTo(station + Vector3.new(math.random(-20, 20), 0, math.random(-20, 20)))
			end
			task.wait(1)
		end
	end)
end

for _, station in ipairs(stations) do
	for _ = 1, 2 do spawnInfected(station) end
end

local function attack(player, kind, direction)
	if typeof(kind) ~= "string" or typeof(direction) ~= "Vector3" then return end
	if direction.Magnitude < 0.9 or direction.Magnitude > 1.1 then return end
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not human or human.Health <= 0 or not root then return end
	if kind == "UseBandage" or kind == "Eat" or kind == "Drink" then
		local stock = kind == "UseBandage" and "Bandages" or (kind == "Eat" and "Rations" or "Canteens")
		local current = player:GetAttribute(stock) or 0
		if current <= 0 then return end
		if kind == "UseBandage" and human.Health >= human.MaxHealth then return end
		player:SetAttribute(stock, current - 1)
		if kind == "UseBandage" then
			human.Health = math.min(human.MaxHealth, human.Health + 35)
		else
			local stat = kind == "Eat" and "Food" or "Water"
			player:SetAttribute(stat, math.min(100, (player:GetAttribute(stat) or 0) + 40))
		end
		return
	end
	if kind ~= "Rusty Pistol" and kind ~= "Hatchet" then return end
	if not character:FindFirstChild(kind) then return end
	local now = os.clock()
	local cooldown = kind == "Rusty Pistol" and 0.45 or 0.7
	if now - (nextAttack[player] or 0) < cooldown then return end
	nextAttack[player] = now
	if kind == "Rusty Pistol" then
		local ammo = player:GetAttribute("Ammo") or 0
		if ammo <= 0 then return end
		player:SetAttribute("Ammo", ammo - 1)
	end
	local range = kind == "Rusty Pistol" and 100 or 7
	local origin = root.Position + Vector3.new(0, 1.5, 0)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}
	params.FilterType = Enum.RaycastFilterType.Exclude
	local result = Workspace:Raycast(origin, direction * range, params)
	if result then
		local target = result.Instance:FindFirstAncestorOfClass("Model")
		local victim = target and target.Parent == infectedFolder and target:FindFirstChildOfClass("Humanoid")
		if victim and victim.Health > 0 then victim:TakeDamage(kind == "Rusty Pistol" and 32 or 26) end
	end
end

combat.OnServerEvent:Connect(attack)

local function initializePlayer(player)
	player:SetAttribute("Food", 75)
	player:SetAttribute("Water", 75)
	player:SetAttribute("Ammo", 12)
	player:SetAttribute("Bandages", 2)
	player:SetAttribute("Rations", 1)
	player:SetAttribute("Canteens", 1)
	local function onCharacter(character)
		local human = character:WaitForChild("Humanoid")
		task.wait(0.2)
		createTool("Hatchet", "Close-range: click to swing", Color3.fromRGB(104, 104, 104)).Parent = player:WaitForChild("Backpack")
		createTool("Rusty Pistol", "Click to fire; scavenged ammo", Color3.fromRGB(53, 55, 57)).Parent = player.Backpack
		human.Died:Connect(function() nextAttack[player] = nil end)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
	task.spawn(function()
		while player.Parent do
			task.wait(12)
			if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
				local human = player.Character:FindFirstChildOfClass("Humanoid")
				if human.Health > 0 then
					for _, stat in ipairs({"Food", "Water"}) do
						player:SetAttribute(stat, math.max(0, (player:GetAttribute(stat) or 0) - 2))
					end
					if player:GetAttribute("Food") == 0 or player:GetAttribute("Water") == 0 then human:TakeDamage(5) end
				end
			end
		end
	end)
end
Players.PlayerAdded:Connect(initializePlayer)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(initializePlayer, player) end
Players.PlayerRemoving:Connect(function(player) nextAttack[player] = nil end)
