local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ئەگەر تە IDـێ دەنگێ "creat by sohayb" هەبیت، ل ڤێرێ بنڤیسە
local introSoundId = ""

-- ==========================================
-- یاریدەدەرێ لڤاندنا UI ل سەر شاشەیێ (Drag)
-- ==========================================
local function makeDraggable(guiObject: GuiObject)
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart = Vector2.zero
	local startPos = guiObject.Position

	local function update(input: InputObject)
		local delta = input.Position - dragStart
		guiObject.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end

	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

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

-- نیشانا "creat by sohayb" ل دەستپێکا هەر سترانەکێ
local songCreditBanner = Instance.new("TextLabel")
songCreditBanner.Name = "SohaybSongCredit"
songCreditBanner.Size = UDim2.new(0, 240, 0, 32)
songCreditBanner.Position = UDim2.new(0.5, -120, 0.14, 0)
songCreditBanner.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
songCreditBanner.BackgroundTransparency = 0.15
songCreditBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
songCreditBanner.Font = Enum.Font.GothamBlack
songCreditBanner.TextSize = 15
songCreditBanner.Text = "creat by sohayb"
songCreditBanner.Visible = false
songCreditBanner.ZIndex = 25
songCreditBanner.Parent = gui

local creditCorner = Instance.new("UICorner")
creditCorner.CornerRadius = UDim.new(0, 8)
creditCorner.Parent = songCreditBanner

local creditToken = 0
local function showSongCredit()
	creditToken += 1
	local currentToken = creditToken
	songCreditBanner.Text = "creat by sohayb"
	songCreditBanner.Visible = true
	songCreditBanner.TextTransparency = 0
	songCreditBanner.BackgroundTransparency = 0.15

	task.spawn(function()
		while songCreditBanner.Visible and creditToken == currentToken do
			songCreditBanner.TextColor3 = rainbowColor
			task.wait(0.05)
		end
	end)

	task.delay(3, function()
		if creditToken ~= currentToken then return end
		local fadeText = TweenService:Create(songCreditBanner, TweenInfo.new(0.5), {
			TextTransparency = 1,
			BackgroundTransparency = 1
		})
		fadeText:Play()
		fadeText.Completed:Wait()
		if creditToken == currentToken then
			songCreditBanner.Visible = false
		end
	end)
end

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
loadBg.Parent = gui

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
toggleBtn.Size = UDim2.new(0, 86, 0, 34)
toggleBtn.Position = UDim2.new(0, 12, 0.5, -17)
toggleBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Text = "Sohayb"
toggleBtn.Visible = false
toggleBtn.Parent = gui
makeDraggable(toggleBtn)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 248, 0, 356)
panel.Position = UDim2.new(0, 108, 0.5, -178)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
makeDraggable(panel)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 26)
title.Position = UDim2.new(0, 6, 0, 4)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Text = "Sohayb (بکێشە بۆ لڤاندنێ)"
title.Parent = panel

task.spawn(function()
	while panel.Parent do
		title.TextColor3 = rainbowColor
		task.wait(0.05)
	end
end)

-- ==========================================
-- Fly Admin + Fly Speed
-- ==========================================
local flying = false
local flySpeed = 60
local bv: BodyVelocity? = nil
local bg: BodyGyro? = nil

local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(1, -12, 0, 26)
flyBtn.Position = UDim2.new(0, 6, 0, 32)
flyBtn.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 12
flyBtn.Text = "Fly Admin: نەچالاک"
flyBtn.Parent = panel

local flySpeedBox = Instance.new("TextBox")
flySpeedBox.Size = UDim2.new(0.62, -8, 0, 26)
flySpeedBox.Position = UDim2.new(0, 6, 0, 62)
flySpeedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
flySpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
flySpeedBox.Font = Enum.Font.Gotham
flySpeedBox.TextSize = 12
flySpeedBox.Text = "60"
flySpeedBox.PlaceholderText = "سرعا فلای"
flySpeedBox.ClearTextOnFocus = false
flySpeedBox.Parent = panel

local flySpeedBtn = Instance.new("TextButton")
flySpeedBtn.Size = UDim2.new(0.38, -6, 0, 26)
flySpeedBtn.Position = UDim2.new(0.62, 2, 0, 62)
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
speedBox.Size = UDim2.new(0.62, -8, 0, 26)
speedBox.Position = UDim2.new(0, 6, 0, 92)
speedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.Gotham
speedBox.TextSize = 12
speedBox.Text = "16"
speedBox.PlaceholderText = "WalkSpeed"
speedBox.ClearTextOnFocus = false
speedBox.Parent = panel

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(0.38, -6, 0, 26)
speedBtn.Position = UDim2.new(0.62, 2, 0, 92)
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
hitboxBox.Size = UDim2.new(0.62, -8, 0, 26)
hitboxBox.Position = UDim2.new(0, 6, 0, 122)
hitboxBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
hitboxBox.TextColor3 = Color3.fromRGB(255, 255, 255)
hitboxBox.Font = Enum.Font.Gotham
hitboxBox.TextSize = 12
hitboxBox.Text = "2"
hitboxBox.PlaceholderText = "Size"
hitboxBox.ClearTextOnFocus = false
hitboxBox.Parent = panel

local hitboxBtn = Instance.new("TextButton")
hitboxBtn.Size = UDim2.new(0.38, -6, 0, 26)
hitboxBtn.Position = UDim2.new(0.62, 2, 0, 122)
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
targetBox.Size = UDim2.new(0.56, -8, 0, 26)
targetBox.Position = UDim2.new(0, 6, 0, 152)
targetBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.Font = Enum.Font.Gotham
targetBox.TextSize = 11
targetBox.Text = ""
targetBox.PlaceholderText = "ناڤێ پڵەیەری"
targetBox.ClearTextOnFocus = false
targetBox.Parent = panel

local movePlayerBtn = Instance.new("TextButton")
movePlayerBtn.Size = UDim2.new(0.44, -6, 0, 26)
movePlayerBtn.Position = UDim2.new(0.56, 2, 0, 152)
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

-- ==========================================
-- 3. بەشێ سترانان + هەمی IDـیێن وێنەیان بێ دووبارەبوون
-- ==========================================
local currentSound = Instance.new("Sound")
currentSound.Name = "SohaybMusicPlayer"
currentSound.Looped = true
currentSound.Volume = 0.7
currentSound.Parent = SoundService

local introSound = Instance.new("Sound")
introSound.Name = "SohaybIntroVoice"
introSound.Looped = false
introSound.Volume = 0.9
introSound.Parent = SoundService

local rawSongs = {
	-- سترانێن کاراکر یێن بەری نها
	{ name = "سترانا 1 (شغال)", id = "131869004949152" }, --[span_19](start_span)[span_19](end_span)
	{ name = "سترانا 3 (شغال)", id = "102616343336371" }, --[span_20](start_span)[span_20](end_span)
	{ name = "سترانا 4 (شغال)", id = "74034501108599" }, --[span_21](start_span)[span_21](end_span)

	-- وێنەیا 1: FUNNY MEMESMUSIC
	{ name = "Brainrot SkibidiSigma", id = "133664122932845" }, --[span_22](start_span)[span_22](end_span)
	{ name = "67 Meme Song", id = "127798544476125" }, --[span_23](start_span)[span_23](end_span)
	{ name = "OIIA OIIA CatMemes", id = "115565653791292" }, --[span_24](start_span)[span_24](end_span)
	{ name = "Six Seven (67), a Tribute", id = "131231990268449" }, --[span_25](start_span)[span_25](end_span)
	{ name = "Goofy Song", id = "128598190743578" }, --[span_26](start_span)[span_26](end_span)
	{ name = "CatDance", id = "133761848795389" }, --[span_27](start_span)[span_27](end_span)
	{ name = "Phonk Roblox Meme", id = "135209837340816" }, --[span_28](start_span)[span_28](end_span)
	{ name = "Phonk RobloxMeme", id = "139413640343848" }, --[span_29](start_span)[span_29](end_span)
	{ name = "Roblox MEMESong", id = "925350584555508" }, --[span_30](start_span)[span_30](end_span)
	{ name = "Goofy Weird Meme", id = "117159592662271" }, --[span_31](start_span)[span_31](end_span)

	-- وێنەیا 2: ROBLOX CHILL MUSIC
	{ name = "Lo-fi Chill A", id = "9043887091" }, --[span_32](start_span)[span_32](end_span)
	{ name = "Chill Jazz", id = "1845341094" }, --[span_33](start_span)[span_33](end_span)
	{ name = "Cool Vibes", id = "1840684529" }, --[span_34](start_span)[span_34](end_span)
	{ name = "Bossa Me (a)", id = "1837768517" }, --[span_35](start_span)[span_35](end_span)
	{ name = "ParadiseFalls", id = "1837879082" }, --[span_36](start_span)[span_36](end_span)
	{ name = "Relaxed Scene", id = "1848354536" }, --[span_37](start_span)[span_37](end_span)
	{ name = "Life in an Elevator", id = "1841647093" }, --[span_38](start_span)[span_38](end_span)
	{ name = "Clair deLune", id = "1838457617" }, --[span_39](start_span)[span_39](end_span)
	{ name = "Gymnopédie No. 1", id = "9045766377" }, --[span_40](start_span)[span_40](end_span)
	{ name = "MorningMood", id = "1846088038" }, --[span_41](start_span)[span_41](end_span)
	{ name = "Poolside", id = "9046863253" }, --[span_42](start_span)[span_42](end_span)
	{ name = "Until Sunrise", id = "1836798379" }, --[span_43](start_span)[span_43](end_span)
	{ name = "Time toRelax", id = "9044702906" }, --[span_44](start_span)[span_44](end_span)
	{ name = "Prima Bossa Nova", id = "1837070127" }, --[span_45](start_span)[span_45](end_span)

	-- وێنەیا 3: DEMON HUNTERS SONGS
	{ name = "KPop", id = "91764593646703" }, --[span_46](start_span)[span_46](end_span)
	{ name = "Huntrix Song", id = "109257882675994" }, --[span_47](start_span)[span_47](end_span)
	{ name = "Your Idol", id = "108079293271130" }, --[span_48](start_span)[span_48](end_span)
	{ name = "Soda PopK-Pop", id = "94165558109445" }, --[span_49](start_span)[span_49](end_span)
	{ name = "Saja Boys Song", id = "124204215992285" }, --[span_50](start_span)[span_50](end_span)
	{ name = "Golden K-Pop", id = "123402687235105" }, --[span_51](start_span)[span_51](end_span)
	{ name = "KPOP ROMANCE", id = "115408466589902" }, --[span_52](start_span)[span_52](end_span)

	-- وێنەیا 4: PHONK SONGS
	{ name = "Roblox Phonk", id = "136932193331774" }, --[span_53](start_span)[span_53](end_span)
	{ name = "67 Kid Phonk", id = "125476440612900" }, --[span_54](start_span)[span_54](end_span)
	{ name = "Aura", id = "95131770144654" }, --[span_55](start_span)[span_55](end_span)
	{ name = "Lost Phonk", id = "139266399633943" }, --[span_56](start_span)[span_56](end_span)
	{ name = "Rat DancePhonk", id = "119598380829349" }, --[span_57](start_span)[span_57](end_span)
	{ name = "Football Edit - Phonk Trap", id = "140504265985079" }, --[span_58](start_span)[span_58](end_span)
	{ name = "Tung Tung TungSahur", id = "128438366056581" }, --[span_59](start_span)[span_59](end_span)
	{ name = "TIKI TIKI FUNK (Sped Up)", id = "128510578554487" }, --[span_60](start_span)[span_60](end_span)
	{ name = "Shadow Phonk Brazil", id = "77701977147898" }, --[span_61](start_span)[span_61](end_span)
	{ name = "BrazilianPhonk", id = "135862064486942" }, --[span_62](start_span)[span_62](end_span)
	{ name = "Montagem Aura", id = "126132092368935" }, --[span_63](start_span)[span_63](end_span)
	{ name = "Acelera (Brazilian Phonk)", id = "131866006114988" }, --[span_64](start_span)[span_64](end_span)
	{ name = "Roblox Gigachad", id = "134366188285514" }, --[span_65](start_span)[span_65](end_span)
	{ name = "Megaphonk", id = "134434412138800" }, --[span_66](start_span)[span_66](end_span)
	{ name = "Plants vs Zombies Phonk", id = "108154450229025" }, --[span_67](start_span)[span_67](end_span)

	-- وێنەیا 5: SONGS (MIXED)
	{ name = "Paparazzi", id = "76767355656506" }, --[span_68](start_span)[span_68](end_span)
	{ name = "From the Start", id = "127460736736456" }, --[span_69](start_span)[span_69](end_span)
	{ name = "Just the Way You Are", id = "99625682843508" }, --[span_70](start_span)[span_70](end_span)
	{ name = "Purple Rain", id = "90816206853952" }, --[span_71](start_span)[span_71](end_span)
	{ name = "Last Christmas", id = "76276508722272" }, --[span_72](start_span)[span_72](end_span)
	{ name = "All I Want for Christmas", id = "103870757830875" }, --[span_73](start_span)[span_73](end_span)
	{ name = "Bad Boy", id = "106000989842027" }, --[span_74](start_span)[span_74](end_span)
	{ name = "Danza Kuduro", id = "80210594606101" }, --[span_75](start_span)[span_75](end_span)
	{ name = "DJ Turn the Music Up", id = "1844008189" }, --[span_76](start_span)[span_76](end_span)
	{ name = "IDK Title", id = "110655017987589" }, --[span_77](start_span)[span_77](end_span)

	-- وێنەیا 6: CHRISTMAS SONGS
	{ name = "We Wish You a Merry Christmas", id = "1838667168" }, --[span_78](start_span)[span_78](end_span)
	{ name = "O Christmas Tree (Instrumental)", id = "1838667244" }, --[span_79](start_span)[span_79](end_span)
	{ name = "Silent Night (Instrumental)", id = "1838667296" }, --[span_80](start_span)[span_80](end_span)
	{ name = "Jingle Bells", id = "1838667377" }, --[span_81](start_span)[span_81](end_span)
	{ name = "Carol of the Bells (Choirs)", id = "1838667473" }, --[span_82](start_span)[span_82](end_span)
	{ name = "Preparing for Christmas", id = "1838667708" }, --[span_83](start_span)[span_83](end_span)
	{ name = "Christmas Father's Sled", id = "1838667719" }, --[span_84](start_span)[span_84](end_span)
	{ name = "Christmas Presents", id = "1838667740" }, --[span_85](start_span)[span_85](end_span)
	{ name = "Christmas Tree", id = "1838667764" }, --[span_86](start_span)[span_86](end_span)

	-- وێنەیا 7: R & B SONG
	{ name = "Same Room, Different Sky", id = "131163600224400" }, --[span_87](start_span)[span_87](end_span)
	{ name = "I'm Walking Away", id = "71503291193494" }, --[span_88](start_span)[span_88](end_span)
	{ name = "One Night, One Call", id = "86347180842436" }, --[span_89](start_span)[span_89](end_span)
	{ name = "Unforgettable Night", id = "127207268566686" }, --[span_90](start_span)[span_90](end_span)
	{ name = "Did It Again", id = "834593980451551" }, --[span_91](start_span)[span_91](end_span)
	{ name = "Say the Word", id = "131010004759825" }, --[span_92](start_span)[span_92](end_span)
	{ name = "Should Be Gone", id = "97935763836148" }, --[span_93](start_span)[span_93](end_span)
	{ name = "It's on Me", id = "136526710425279" }, --[span_94](start_span)[span_94](end_span)
	{ name = "Gimme CPR", id = "84080446402293" }, --[span_95](start_span)[span_95](end_span)
	{ name = "She Far from Weak", id = "102237620595208" }, --[span_96](start_span)[span_96](end_span)
	{ name = "No Signal", id = "129938074978494" }, --[span_97](start_span)[span_97](end_span)
	{ name = "Someone Like You", id = "103639412734940" }, --[span_98](start_span)[span_98](end_span)
	{ name = "Only You", id = "123441801020038" }, --[span_99](start_span)[span_99](end_span)

	-- وێنەیا 8: MIXED / EXTRA
	{ name = "Raining Tacos", id = "142376088" }, --[span_100](start_span)[span_100](end_span)
	{ name = "The Fate of Ophelia", id = "128318338163977" }, --[span_101](start_span)[span_101](end_span)
	{ name = "Na Para Bang", id = "95869275323794" }, --[span_102](start_span)[span_102](end_span)
	{ name = "Bakit Nga Ba Mahal Kita", id = "82410487906541" }, --[span_103](start_span)[span_103](end_span)
	{ name = "Happy Birthday", id = "1844244882" }, --[span_104](start_span)[span_104](end_span)
	{ name = "Kembot Mo Baby", id = "956555403924847" }, --[span_105](start_span)[span_105](end_span)
	{ name = "Santa Is Coming", id = "78772979807241" }, --[span_106](start_span)[span_106](end_span)
	{ name = "Masaya Ka Na Sa Iba", id = "118840399469034" }, --[span_107](start_span)[span_107](end_span)
	{ name = "Multo", id = "97574638837693" }, --[span_108](start_span)[span_108](end_span)[span_109](start_span)[span_109](end_span)
	{ name = "Dam Dam Didid", id = "82746224492420" }, --[span_110](start_span)[span_110](end_span)
	{ name = "Get That Bag", id = "103840285654485" }, --[span_111](start_span)[span_111](end_span)
	{ name = "Fashion Center", id = "95796504549340" }, --[span_112](start_span)[span_112](end_span)
	{ name = "Sunflower", id = "97898853555749" }, --[span_113](start_span)[span_113](end_span)
	{ name = "Faded", id = "101942928369299" }, --[span_114](start_span)[span_114](end_span)
	{ name = "About You", id = "74244279298033" }, --[span_115](start_span)[span_115](end_span)
	{ name = "The Black Wavelength", id = "102639321987397" }, --[span_116](start_span)[span_116](end_span)
	{ name = "Without Me", id = "6689996382" }, --[span_117](start_span)[span_117](end_span)
	{ name = "Low Cortisol", id = "110919391228823" }, --[span_118](start_span)[span_118](end_span)
	{ name = "ShibuyaSpark", id = "127552327189277" }, --[span_119](start_span)[span_119](end_span)
}

local savedSongs = {}
local seenIds = {}
for _, item in ipairs(rawSongs) do
	if not seenIds[item.id] then
		seenIds[item.id] = true
		table.insert(savedSongs, item)
	end
end

local soundIdBox = Instance.new("TextBox")
soundIdBox.Size = UDim2.new(0.62, -8, 0, 26)
soundIdBox.Position = UDim2.new(0, 6, 0, 182)
soundIdBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
soundIdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
soundIdBox.Font = Enum.Font.Gotham
soundIdBox.TextSize = 11
soundIdBox.Text = ""
soundIdBox.PlaceholderText = "کۆدێ سترانێ (ID)"
soundIdBox.ClearTextOnFocus = false
soundIdBox.Parent = panel

local playSoundBtn = Instance.new("TextButton")
playSoundBtn.Size = UDim2.new(0.38, -6, 0, 26)
playSoundBtn.Position = UDim2.new(0.62, 2, 0, 182)
playSoundBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 70)
playSoundBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playSoundBtn.Font = Enum.Font.GothamBold
playSoundBtn.TextSize = 11
playSoundBtn.Text = "Play & Save"
playSoundBtn.Parent = panel

local songsBtn = Instance.new("TextButton")
songsBtn.Size = UDim2.new(1, -12, 0, 26)
songsBtn.Position = UDim2.new(0, 6, 0, 212)
songsBtn.BackgroundColor3 = Color3.fromRGB(95, 55, 150)
songsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
songsBtn.Font = Enum.Font.GothamBold
songsBtn.TextSize = 11
songsBtn.Text = "سترانێن خەزنکری (Saved)"
songsBtn.Parent = panel

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -12, 0, 18)
statusLabel.Position = UDim2.new(0, 6, 0, 332)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 10
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
statusLabel.Text = "سترانێن ئامادە: " .. tostring(#savedSongs)
statusLabel.Parent = panel

local songsMenu = Instance.new("Frame")
songsMenu.Size = UDim2.new(0, 224, 0, 250)
songsMenu.Position = UDim2.new(1, 8, 0, 100)
songsMenu.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
songsMenu.BorderSizePixel = 0
songsMenu.Visible = false
songsMenu.Parent = panel
makeDraggable(songsMenu)

local songsTitle = Instance.new("TextLabel")
songsTitle.Size = UDim2.new(1, -12, 0, 24)
songsTitle.Position = UDim2.new(0, 6, 0, 4)
songsTitle.BackgroundTransparency = 1
songsTitle.TextXAlignment = Enum.TextXAlignment.Left
songsTitle.Font = Enum.Font.GothamBold
songsTitle.TextSize = 12
songsTitle.TextColor3 = Color3.fromRGB(215, 170, 255)
songsTitle.Text = "سترانێن خەزنکری"
songsTitle.Parent = songsMenu

local songsScroll = Instance.new("ScrollingFrame")
songsScroll.Size = UDim2.new(1, -12, 1, -64)
songsScroll.Position = UDim2.new(0, 6, 0, 30)
songsScroll.BackgroundTransparency = 1
songsScroll.BorderSizePixel = 0
songsScroll.ScrollBarThickness = 4
songsScroll.Parent = songsMenu

local stopSoundBtn = Instance.new("TextButton")
stopSoundBtn.Size = UDim2.new(1, -12, 0, 24)
stopSoundBtn.Position = UDim2.new(0, 6, 1, -30)
stopSoundBtn.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
stopSoundBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopSoundBtn.Font = Enum.Font.GothamBold
stopSoundBtn.TextSize = 11
stopSoundBtn.Text = "Stop Music"
stopSoundBtn.Parent = songsMenu

stopSoundBtn.MouseButton1Click:Connect(function()
	introSound:Stop()
	currentSound:Stop()
	statusLabel.Text = "ستران هاتە ڕاوەستاندن"
end)

local songButtons: { TextButton } = {}
local playSession = 0

local function playSongId(rawId: string, labelName: string?)
	local cleanId = string.match(rawId, "%d+")
	if not cleanId then return end

	playSession += 1
	local currentSession = playSession

	showSongCredit()
	currentSound:Stop()
	introSound:Stop()
	statusLabel.Text = "دهێتە بارکرن: " .. (labelName or cleanId)

	local function startMainTrack()
		if playSession ~= currentSession then return end
		currentSound.SoundId = "rbxassetid://" .. cleanId
		currentSound:Play()

		task.delay(1.2, function()
			if playSession ~= currentSession then return end
			if currentSound.TimeLength > 0 or currentSound.IsPlaying then
				statusLabel.Text = "کار دکەت: " .. (labelName or cleanId)
			else
				statusLabel.Text = "کار ناکەت یان قەدەغەیە: " .. cleanId
			end
		end)
	end

	local cleanIntroId = string.match(introSoundId, "%d+")
	if cleanIntroId then
		introSound.SoundId = "rbxassetid://" .. cleanIntroId
		introSound:Play()

		task.spawn(function()
			local elapsed = 0
			while introSound.IsPlaying and elapsed < 4 do
				if playSession ~= currentSession then return end
				elapsed += task.wait(0.05)
			end
			startMainTrack()
		end)
	else
		startMainTrack()
	end
end

local function rebuildSavedSongsList()
	for _, btn in ipairs(songButtons) do
		btn:Destroy()
	end
	table.clear(songButtons)

	for idx, item in ipairs(savedSongs) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -8, 0, 22)
		btn.Position = UDim2.new(0, 2, 0, (idx - 1) * 25)
		btn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 10
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.Text = tostring(idx) .. ". " .. item.name
		btn.Parent = songsScroll
		table.insert(songButtons, btn)

		btn.MouseButton1Click:Connect(function()
			soundIdBox.Text = item.id
			playSongId(item.id, item.name)
		end)
	end

	songsScroll.CanvasSize = UDim2.new(0, 0, 0, #savedSongs * 25 + 6)
end

rebuildSavedSongsList()

playSoundBtn.MouseButton1Click:Connect(function()
	local cleanId = string.match(soundIdBox.Text, "%d+")
	if not cleanId then return end

	playSongId(cleanId, cleanId)

	if not seenIds[cleanId] and #savedSongs < 150 then
		seenIds[cleanId] = true
		table.insert(savedSongs, {
			name = "سترانا " .. tostring(#savedSongs + 1),
			id = cleanId
		})
		rebuildSavedSongsList()
	end
end)

songsBtn.MouseButton1Click:Connect(function()
	songsMenu.Visible = not songsMenu.Visible
end)

-- ==========================================
-- 4. دوگما Admin و مینۆیا دوگمەیێن ئەدمینی
-- ==========================================
local adminBtn = Instance.new("TextButton")
adminBtn.Size = UDim2.new(1, -12, 0, 26)
adminBtn.Position = UDim2.new(0, 6, 0, 242)
adminBtn.BackgroundColor3 = Color3.fromRGB(165, 105, 25)
adminBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
adminBtn.Font = Enum.Font.GothamBold
adminBtn.TextSize = 12
adminBtn.Text = "Admin"
adminBtn.Parent = panel

local adminMenu = Instance.new("Frame")
adminMenu.Size = UDim2.new(0, 175, 0, 152)
adminMenu.Position = UDim2.new(1, 8, 0, 0)
adminMenu.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
adminMenu.BorderSizePixel = 0
adminMenu.Visible = false
adminMenu.Parent = panel
makeDraggable(adminMenu)

local adminTitle = Instance.new("TextLabel")
adminTitle.Size = UDim2.new(1, -12, 0, 24)
adminTitle.Position = UDim2.new(0, 6, 0, 4)
adminTitle.BackgroundTransparency = 1
adminTitle.TextXAlignment = Enum.TextXAlignment.Left
adminTitle.Font = Enum.Font.GothamBold
adminTitle.TextSize = 12
adminTitle.TextColor3 = Color3.fromRGB(255, 200, 90)
adminTitle.Text = "Admin Menu"
adminTitle.Parent = adminMenu

-- Noclip
local noclipEnabled = false
local noclipBtn = Instance.new("TextButton")
noclipBtn.Size = UDim2.new(1, -12, 0, 26)
noclipBtn.Position = UDim2.new(0, 6, 0, 32)
noclipBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
noclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
noclipBtn.Font = Enum.Font.GothamBold
noclipBtn.TextSize = 11
noclipBtn.Text = "Noclip: نەچالاک"
noclipBtn.Parent = adminMenu

RunService.Stepped:Connect(function()
	if noclipEnabled and player.Character then
		for _, part in ipairs(player.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

noclipBtn.MouseButton1Click:Connect(function()
	noclipEnabled = not noclipEnabled
	noclipBtn.Text = noclipEnabled and "Noclip: چالاک" or "Noclip: نەچالاک"
end)

-- Jump Boost
local highJump = false
local jumpBtn = Instance.new("TextButton")
jumpBtn.Size = UDim2.new(1, -12, 0, 26)
jumpBtn.Position = UDim2.new(0, 6, 0, 62)
jumpBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
jumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpBtn.Font = Enum.Font.GothamBold
jumpBtn.TextSize = 11
jumpBtn.Text = "Jump+: نەچالاک"
jumpBtn.Parent = adminMenu

local function applyJumpBoost(state: boolean)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if state then
		hum.UseJumpPower = true
		hum.JumpPower = 90
	else
		hum.UseJumpPower = true
		hum.JumpPower = 50
	end
end

jumpBtn.MouseButton1Click:Connect(function()
	highJump = not highJump
	jumpBtn.Text = highJump and "Jump+: چالاک" or "Jump+: نەچالاک"
	applyJumpBoost(highJump)
end)

-- Reset Speed
local resetSpeedBtn = Instance.new("TextButton")
resetSpeedBtn.Size = UDim2.new(1, -12, 0, 26)
resetSpeedBtn.Position = UDim2.new(0, 6, 0, 92)
resetSpeedBtn.BackgroundColor3 = Color3.fromRGB(50, 75, 120)
resetSpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetSpeedBtn.Font = Enum.Font.GothamBold
resetSpeedBtn.TextSize = 11
resetSpeedBtn.Text = "Reset Speed"
resetSpeedBtn.Parent = adminMenu

resetSpeedBtn.MouseButton1Click:Connect(function()
	currentSpeed = 16
	speedBox.Text = "16"
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
	end
end)

-- Reset Health
local resetCharBtn = Instance.new("TextButton")
resetCharBtn.Size = UDim2.new(1, -12, 0, 24)
resetCharBtn.Position = UDim2.new(0, 6, 0, 122)
resetCharBtn.BackgroundColor3 = Color3.fromRGB(130, 45, 45)
resetCharBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetCharBtn.Font = Enum.Font.GothamBold
resetCharBtn.TextSize = 11
resetCharBtn.Text = "Reset Health"
resetCharBtn.Parent = adminMenu

resetCharBtn.MouseButton1Click:Connect(function()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	end
end)

adminBtn.MouseButton1Click:Connect(function()
	adminMenu.Visible = not adminMenu.Visible
end)

-- دوگما ئیمۆجیێن ڕاقی
local emotesLoaded = false

local fancyEmotesBtn = Instance.new("TextButton")
fancyEmotesBtn.Size = UDim2.new(1, -12, 0, 30)
fancyEmotesBtn.Position = UDim2.new(0, 6, 0, 274)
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
	noclipEnabled = false
	noclipBtn.Text = "Noclip: نەچالاک"
	attachMySohaybTag(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		hum.PlatformStand = false
		if currentSpeed ~= 16 then
			hum.WalkSpeed = currentSpeed
		end
		if highJump then
			applyJumpBoost(true)
		end
	end
end

if player.Character then
	onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

toggleBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	if not panel.Visible then
		adminMenu.Visible = false
		songsMenu.Visible = false
	end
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
