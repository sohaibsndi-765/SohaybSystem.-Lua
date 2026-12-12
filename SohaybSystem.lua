local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ==========================================
-- 1. ڕەنگێ Rainbow و ناڤێ Sohayb ل سەر سەرێ تە ب تنێ
-- ==========================================
local rainbowColor = Color3.fromRGB(255, 0, 0)
local hue = 0

RunService.RenderStepped:Connect(function(dt)
	hue = (hue + dt * 0.25) % 1
	rainbowColor = Color3.fromHSV(hue, 1, 1)
end)

local function attachMySohaybTag(character: Model)
	task.spawn(function()
		local head = character:WaitForChild("Head", 10)
		if not head then return end

		local old = head:FindFirstChild("SohaybRainbowTag")
		if old then old:Destroy() end

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "SohaybRainbowTag"
		billboard.Size = UDim2.new(0, 180, 0, 36)
		billboard.StudsOffset = Vector3.new(0, 2.6, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = head

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Text = "Sohayb"
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextStrokeTransparency = 0.2
		label.Parent = billboard

		while character.Parent and head.Parent and billboard.Parent do
			label.TextColor3 = rainbowColor
			task.wait(0.05)
		end
	end)
end

-- ==========================================
-- 2. پانێلا سیستەمێ Sohayb
-- ==========================================
local gui = Instance.new("ScreenGui")
gui.Name = "SohaybSystemGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- شاشەیا ڕەش یا دەستپێکێ (3 چرکە)
local loadBg = Instance.new("Frame")
loadBg.Size = UDim2.new(1, 0, 1, 0)
loadBg.Position = UDim2.new(0, 0, 0, 0)
loadBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loadBg.BorderSizePixel = 0
loadBg.ZIndex = 20
loadBg.Parent = gui

local loadCenterText = Instance.new("TextLabel")
loadCenterText.Size = UDim2.new(0.8, 0, 0, 50)
loadCenterText.Position = UDim2.new(0.1, 0, 0.5, -25)
loadCenterText.BackgroundTransparency = 1
loadCenterText.Font = Enum.Font.GothamBlack
loadCenterText.TextSize = 24
loadCenterText.Text = "Load... Sohayb"
loadCenterText.ZIndex = 21
loadCenterText.Parent = loadBg

local bottomBadiniText = Instance.new("TextLabel")
bottomBadiniText.Size = UDim2.new(0.92, 0, 0, 36)
bottomBadiniText.Position = UDim2.new(0.04, 0, 1, -56)
bottomBadiniText.BackgroundTransparency = 1
bottomBadiniText.Font = Enum.Font.GothamBold
bottomBadiniText.TextSize = 15
bottomBadiniText.TextColor3 = Color3.fromRGB(235, 235, 240)
bottomBadiniText.TextWrapped = true
bottomBadiniText.Text = "چاڤەڕێ بە... سیستەمێ Sohayb دهێتە بارکرن"
bottomBadiniText.ZIndex = 21
bottomBadiniText.Parent = loadBg

task.spawn(function()
	while loadBg.Parent and loadBg.Visible do
		loadCenterText.TextColor3 = rainbowColor
		task.wait(0.05)
	end
end)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 82, 0, 32)
toggleBtn.Position = UDim2.new(0, 10, 0.5, -16)
toggleBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Text = "Sohayb"
toggleBtn.Visible = false
toggleBtn.Parent = gui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 245, 0, 270)
panel.Position = UDim2.new(0, 100, 0.5, -135)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 26)
title.Position = UDim2.new(0, 6, 0, 4)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Text = "Sohayb"
title.Parent = panel

task.spawn(function()
	while panel.Parent do
		title.TextColor3 = rainbowColor
		task.wait(0.05)
	end
end)

-- Fly Admin + Fly Speed
local flying = false
local flySpeed = 60
local bv: BodyVelocity? = nil
local bg: BodyGyro? = nil

local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(1, -12, 0, 28)
flyBtn.Position = UDim2.new(0, 6, 0, 34)
flyBtn.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 12
flyBtn.Text = "Fly Admin: نەچالاک"
flyBtn.Parent = panel

local flySpeedBox = Instance.new("TextBox")
flySpeedBox.Size = UDim2.new(0.62, -8, 0, 28)
flySpeedBox.Position = UDim2.new(0, 6, 0, 66)
flySpeedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
flySpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
flySpeedBox.Font = Enum.Font.Gotham
flySpeedBox.TextSize = 12
flySpeedBox.Text = "60"
flySpeedBox.PlaceholderText = "سرعا فلای"
flySpeedBox.ClearTextOnFocus = false
flySpeedBox.Parent = panel

local flySpeedBtn = Instance.new("TextButton")
flySpeedBtn.Size = UDim2.new(0.38, -6, 0, 28)
flySpeedBtn.Position = UDim2.new(0.62, 2, 0, 66)
flySpeedBtn.BackgroundColor3 = Color3.fromRGB(60, 45, 130)
flySpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flySpeedBtn.Font = Enum.Font.GothamBold
flySpeedBtn.TextSize = 11
flySpeedBtn.Text = "Fly Speed"
flySpeedBtn.Parent = panel

local function stopFly()
	flying = false
	flyBtn.Text = "Fly Admin: نەچالاک"
	if bv then bv:Destroy(); bv = nil end
	if bg then bg:Destroy(); bg = nil end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	stopFly()
	flying = true
	flyBtn.Text = "Fly Admin: چالاک"
	hum.PlatformStand = true

	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bv.Velocity = Vector3.zero
	bv.Parent = root

	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bg.P = 9e4
	bg.CFrame = root.CFrame
	bg.Parent = root
end

flySpeedBtn.MouseButton1Click:Connect(function()
	local val = tonumber(flySpeedBox.Text)
	if val and val > 0 then
		flySpeed = math.clamp(val, 10, 300)
	end
end)

flyBtn.MouseButton1Click:Connect(function()
	if flying then stopFly() else startFly() end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		if flying then stopFly() else startFly() end
	end
end)

RunService.RenderStepped:Connect(function()
	if flying and bv and bg then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			local moveDir = hum.MoveDirection
			local camLook = camera.CFrame.LookVector
			local vel = moveDir * flySpeed
			if moveDir.Magnitude > 0 then
				vel = (moveDir + Vector3.new(0, camLook.Y * 0.45, 0)).Unit * flySpeed
			end
			bv.Velocity = vel
			bg.CFrame = CFrame.lookAt(bv.Parent.Position, bv.Parent.Position + camLook)
		end
	end
end)

-- WalkSpeed
local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.62, -8, 0, 28)
speedBox.Position = UDim2.new(0, 6, 0, 100)
speedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.Gotham
speedBox.TextSize = 12
speedBox.Text = "16"
speedBox.PlaceholderText = "WalkSpeed"
speedBox.ClearTextOnFocus = false
speedBox.Parent = panel

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(0.38, -6, 0, 28)
speedBtn.Position = UDim2.new(0.62, 2, 0, 100)
speedBtn.BackgroundColor3 = Color3.fromRGB(45, 90, 160)
speedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBtn.Font = Enum.Font.GothamBold
speedBtn.TextSize = 12
speedBtn.Text = "Speed"
speedBtn.Parent = panel

local currentSpeed = 16

local function applySpeed()
	local val = tonumber(speedBox.Text)
	if val and val > 0 then
		currentSpeed = math.clamp(val, 4, 250)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = currentSpeed
		end
	end
end

speedBtn.MouseButton1Click:Connect(applySpeed)

-- Hitbox Size
local hitboxBox = Instance.new("TextBox")
hitboxBox.Size = UDim2.new(0.62, -8, 0, 28)
hitboxBox.Position = UDim2.new(0, 6, 0, 134)
hitboxBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
hitboxBox.TextColor3 = Color3.fromRGB(255, 255, 255)
hitboxBox.Font = Enum.Font.Gotham
hitboxBox.TextSize = 12
hitboxBox.Text = "2"
hitboxBox.PlaceholderText = "Size"
hitboxBox.ClearTextOnFocus = false
hitboxBox.Parent = panel

local hitboxBtn = Instance.new("TextButton")
hitboxBtn.Size = UDim2.new(0.38, -6, 0, 28)
hitboxBtn.Position = UDim2.new(0.62, 2, 0, 134)
hitboxBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
hitboxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hitboxBtn.Font = Enum.Font.GothamBold
hitboxBtn.TextSize = 12
hitboxBtn.Text = "Hitbox"
hitboxBtn.Parent = panel

local hitboxSizeVal = 2

local function updateAllHitboxes(sizeNum: number)
	hitboxSizeVal = math.clamp(sizeNum, 1, 40)
	local newSize = Vector3.new(hitboxSizeVal, hitboxSizeVal, hitboxSizeVal)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.Size = newSize
				root.Transparency = hitboxSizeVal > 2 and 0.65 or 1
				root.CanCollide = false
			end
		end
	end
end

hitboxBtn.MouseButton1Click:Connect(function()
	local val = tonumber(hitboxBox.Text)
	if val and val > 0 then
		updateAllHitboxes(val)
	end
end)

-- Move Player
local targetBox = Instance.new("TextBox")
targetBox.Size = UDim2.new(0.56, -8, 0, 28)
targetBox.Position = UDim2.new(0, 6, 0, 170)
targetBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 11
targetBox.Text = ""
targetBox.PlaceholderText = "ناڤێ پڵەیەری"
targetBox.ClearTextOnFocus = false
targetBox.Parent = panel

local movePlayerBtn = Instance.new("TextButton")
movePlayerBtn.Size = UDim2.new(0.44, -6, 0, 28)
movePlayerBtn.Position = UDim2.new(0.56, 2, 0, 170)
movePlayerBtn.BackgroundColor3 = Color3.fromRGB(35, 115, 165)
movePlayerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
movePlayerBtn.Font = Enum.Font.GothamBold
movePlayerBtn.TextSize = 11
movePlayerBtn.Text = "Move Player"
movePlayerBtn.Parent = panel

local function findPlayerByName(query: string): Player?
	local q = string.lower(query)
	if q == "" then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			if string.find(string.lower(plr.Name), q, 1, true)
				or string.find(string.lower(plr.DisplayName), q, 1, true) then
				return plr
			end
		end
	end
	return nil
end

movePlayerBtn.MouseButton1Click:Connect(function()
	local target = findPlayerByName(targetBox.Text)
	local tChar = target and target.Character
	local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

	if tRoot and myRoot and myRoot:IsA("BasePart") then
		stopFly()
		myRoot.Anchored = false
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3.5)
	end
end)

-- دوگما ئیمۆجیێن ڕاقی
local emotesLoaded = false

local fancyEmotesBtn = Instance.new("TextButton")
fancyEmotesBtn.Size = UDim2.new(1, -12, 0, 32)
fancyEmotesBtn.Position = UDim2.new(0, 6, 0, 206)
fancyEmotesBtn.BackgroundColor3 = Color3.fromRGB(115, 50, 160)
fancyEmotesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
fancyEmotesBtn.Font = Enum.Font.GothamBold
fancyEmotesBtn.TextSize = 12
fancyEmotesBtn.Text = "ئیمۆجیێن ڕاقی"
fancyEmotesBtn.Parent = panel

fancyEmotesBtn.MouseButton1Click:Connect(function()
	if emotesLoaded then return end
	emotesLoaded = true
	fancyEmotesBtn.Text = "ئیمۆجیێن ڕاقی (چالاک بوو)"
	fancyEmotesBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 70)

	task.spawn(function()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/Gazer-Ha/Free-emote/refs/heads/main/Delta%20mad%20stuffs"))()
		end)
	end)
end)

local function onCharacterAdded(char: Model)
	stopFly()
	attachMySohaybTag(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		hum.PlatformStand = false
		if currentSpeed ~= 16 then
			hum.WalkSpeed = currentSpeed
		end
	end
end

if player.Character then
	onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

toggleBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
end)

-- تەواوبوونا 3 چرکەیان و ڤەکرنا پانێلا Sohayb
task.spawn(function()
	loadCenterText.Text = "Load... Sohayb"
	bottomBadiniText.Text = "چاڤەڕێ بە... سیستەمێ Sohayb دهێتە بارکرن"
	task.wait(1.5)
	loadCenterText.Text = "Wait... Sohayb"
	bottomBadiniText.Text = "هێشتا چاڤەڕێ بە... خەریکێ ئامادەکرنێ یە"
	task.wait(1.5)
	loadBg.Visible = false
	toggleBtn.Visible = true
	panel.Visible = true
end)
