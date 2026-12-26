local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local combat = ReplicatedStorage:WaitForChild("SurvivalCombat")

local screen = Instance.new("ScreenGui")
screen.Name = "SurvivalHUD"
screen.ResetOnSpawn = false
screen.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(310, 150)
panel.Position = UDim2.new(0, 18, 1, -170)
panel.BackgroundColor3 = Color3.fromRGB(26, 37, 33)
panel.BackgroundTransparency = 0.12
panel.Parent = screen
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel
local text = Instance.new("TextLabel")
text.Size = UDim2.new(1, -20, 1, -16)
text.Position = UDim2.fromOffset(10, 8)
text.BackgroundTransparency = 1
text.TextColor3 = Color3.fromRGB(237, 238, 215)
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextYAlignment = Enum.TextYAlignment.Top
text.TextSize = 17
text.Font = Enum.Font.GothamMedium
text.Parent = panel
local headline = Instance.new("TextLabel")
headline.Size = UDim2.fromOffset(340, 42)
headline.Position = UDim2.new(0.5, -170, 0, 18)
headline.BackgroundColor3 = Color3.fromRGB(26, 37, 33)
headline.BackgroundTransparency = 0.12
headline.TextColor3 = Color3.fromRGB(240, 226, 178)
headline.Font = Enum.Font.GothamBold
headline.TextSize = 19
headline.Text = "LAST LIGHT  |  OUTPOST"
headline.Parent = screen
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 9)
titleCorner.Parent = headline

local function refresh()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local health = humanoid and math.ceil(humanoid.Health) or 0
	text.Text = string.format("HEALTH  %d     FOOD  %d     WATER  %d\nAMMO  %d     BANDAGES  %d\nRATIONS  %d     CANTEENS  %d\n1 / 2 equip  •  Click attack  •  E loot\nF bandage  •  G eat  •  H drink", health, player:GetAttribute("Food") or 0, player:GetAttribute("Water") or 0, player:GetAttribute("Ammo") or 0, player:GetAttribute("Bandages") or 0, player:GetAttribute("Rations") or 0, player:GetAttribute("Canteens") or 0)
end
for _, stat in ipairs({"Food", "Water", "Ammo", "Bandages", "Rations", "Canteens"}) do player:GetAttributeChangedSignal(stat):Connect(refresh) end
local function onCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.HealthChanged:Connect(refresh)
	refresh()
	character.ChildAdded:Connect(function(child)
		if not child:IsA("Tool") then return end
		child.Activated:Connect(function()
			local root = character:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local aim = mouse.Hit.Position - (root.Position + Vector3.new(0, 1.5, 0))
			if aim.Magnitude > 0 then combat:FireServer(child.Name, aim.Unit) end
		end)
	end)
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then onCharacter(player.Character) end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then
		local count = player:GetAttribute("Bandages") or 0
		if count > 0 then combat:FireServer("UseBandage", Vector3.new(0, 0, -1)) end
	elseif input.KeyCode == Enum.KeyCode.G then
		combat:FireServer("Eat", Vector3.new(0, 0, -1))
	elseif input.KeyCode == Enum.KeyCode.H then
		combat:FireServer("Drink", Vector3.new(0, 0, -1))
	end
end)
refresh()
