-- BROOKHAVEN ULTIMATE TROLL HUB V6.1 (Sikimsonik & Animasyonlu)
-- Tüm efektler yerel (client-side) çalışır; diğer oyuncuların ekranına yansımaz.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

local Player = Players.LocalPlayer
local selectedPlayer = nil

-- Güvenli GUI Parent
local function getGuiParent()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = coreGui
			f:Destroy()
		end)
		if testOk then
			return coreGui
		end
	end
	return Player:WaitForChild("PlayerGui")
end

local parentTarget = getGuiParent()
local existing = parentTarget:FindFirstChild("UltimateTrollHubV6")
if existing then
	existing:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "UltimateTrollHubV6"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentTarget

local function create(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

-- Temizleyici (Maid)
local Cleaner = {}
Cleaner.__index = Cleaner

function Cleaner.new()
	return setmetatable({ tasks = {} }, Cleaner)
end

function Cleaner:Add(item)
	table.insert(self.tasks, item)
	return item
end

function Cleaner:Cleanup()
	for i = #self.tasks, 1, -1 do
		local item = self.tasks[i]
		local t = typeof(item)
		if t == "RBXScriptConnection" then
			if item.Connected then
				item:Disconnect()
			end
		elseif t == "Instance" then
			if item.Parent then
				pcall(function()
					item:Destroy()
				end)
			end
		elseif type(item) == "function" then
			pcall(item)
		end
		self.tasks[i] = nil
	end
end

local hubCleaner = Cleaner.new()
local effectCleaner = Cleaner.new()

-- Durum
local state = {
	rgb = false,
	spin = false,
	fly = false,
	danceLoop = false,
	ghost = false,
	neon = false,
	chair = nil,
	baseSnapshot = {}
}

local function getCharacter()
	return Player.Character
end

local function getHumanoid()
	local c = getCharacter()
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local c = getCharacter()
	return c and c:FindFirstChild("HumanoidRootPart")
end

local lastNotify = 0
local function notify(msg)
	local now = os.clock()
	if now - lastNotify < 0.55 then
		return
	end
	lastNotify = now
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Troll Hub V6.1",
			Text = tostring(msg),
			Duration = 2.4
		})
	end)
end

-- Karakter Snapshot
local function captureCharacterSnapshot(char)
	table.clear(state.baseSnapshot)
	if not char then
		return
	end
	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") then
			state.baseSnapshot[desc] = {
				Color = desc.Color,
				Material = desc.Material,
				Transparency = desc.Transparency
			}
		end
	end
end

local function restoreCharacterSnapshot(char)
	for part, data in pairs(state.baseSnapshot) do
		if part and part.Parent == char then
			part.Color = data.Color
			part.Material = data.Material
			part.Transparency = data.Transparency
			part.LocalTransparencyModifier = 0
		end
	end
end

-------------------------------------------------
-- UI
-------------------------------------------------

-- Ana buton (sürüklenebilir)
local main = create("Frame", {
	Size = UDim2.fromOffset(240, 52),
	Position = UDim2.new(0.5, -120, 0.05, 0),
	BackgroundColor3 = Color3.fromRGB(22, 18, 38),
	Active = true,
	Draggable = true
}, gui)

create("UICorner", { CornerRadius = UDim.new(0, 14) }, main)
create("UIStroke", {
	Color = Color3.fromRGB(168, 110, 255),
	Thickness = 1.6,
	Transparency = 0.15
}, main)

create("UIGradient", {
	Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 35, 95)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 18, 45))
	},
	Rotation = 90
}, main)

local openBtn = create("TextButton", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "  TROLL HUB V6.1",
	TextColor3 = Color3.fromRGB(220, 185, 255),
	TextSize = 17,
	Font = Enum.Font.GothamBold
}, main)

-- Ana Panel
local panel = create("Frame", {
	Size = UDim2.fromOffset(340, 0),
	Position = UDim2.new(0.5, -170, 0.14, 0),
	BackgroundColor3 = Color3.fromRGB(18, 16, 30),
	ClipsDescendants = true,
	Visible = false,
	BackgroundTransparency = 0
}, gui)

create("UICorner", { CornerRadius = UDim.new(0, 16) }, panel)
create("UIStroke", {
	Color = Color3.fromRGB(110, 80, 180),
	Thickness = 1.4,
	Transparency = 0.2
}, panel)

create("UIGradient", {
	Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 26, 55)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 14, 28))
	},
	Rotation = 90
}, panel)

-- Başlık
create("TextLabel", {
	Size = UDim2.new(1, -20, 0, 28),
	Position = UDim2.fromOffset(14, 10),
	BackgroundTransparency = 1,
	Text = "ULTIMATE TROLL HUB",
	TextColor3 = Color3.fromRGB(215, 175, 255),
	TextSize = 16,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left
}, panel)

local statusLabel = create("TextLabel", {
	Size = UDim2.new(1, -20, 0, 18),
	Position = UDim2.fromOffset(14, 36),
	BackgroundTransparency = 1,
	Text = "Hedef: Yok  •  Aktif: 0",
	TextColor3 = Color3.fromRGB(155, 160, 195),
	TextSize = 12,
	Font = Enum.Font.Gotham,
	TextXAlignment = Enum.TextXAlignment.Left
}, panel)

-- Arama
local searchBox = create("TextBox", {
	Size = UDim2.new(1, -28, 0, 34),
	Position = UDim2.fromOffset(14, 60),
	BackgroundColor3 = Color3.fromRGB(32, 28, 52),
	PlaceholderText = "Özellik ara...",
	PlaceholderColor3 = Color3.fromRGB(120, 115, 155),
	Text = "",
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 13,
	Font = Enum.Font.Gotham,
	ClearTextOnFocus = false
}, panel)

create("UICorner", { CornerRadius = UDim.new(0, 9) }, searchBox)
create("UIStroke", {
	Color = Color3.fromRGB(90, 70, 140),
	Thickness = 1,
	Transparency = 0.4
}, searchBox)

local scroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(12, 104),
	Size = UDim2.new(1, -24, 1, -118),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(140, 100, 220),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	BorderSizePixel = 0
}, panel)

create("UIListLayout", {
	Padding = UDim.new(0, 7),
	SortOrder = Enum.SortOrder.LayoutOrder
}, scroll)

local registry = {}
local orderCounter = 0

local function updateStatus()
	local active = 0
	for _, v in pairs({ state.rgb, state.spin, state.fly, state.danceLoop, state.ghost, state.neon }) do
		if v then
			active += 1
		end
	end
	local target = selectedPlayer and (selectedPlayer.DisplayName .. " (@" .. selectedPlayer.Name .. ")") or "Yok"
	statusLabel.Text = "Hedef: " .. target .. "  •  Aktif: " .. active
end

-- Section
local function section(name)
	orderCounter += 1
	local frame = create("Frame", {
		Size = UDim2.new(1, -4, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = orderCounter
	}, scroll)

	create("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "──  " .. name .. "  ──",
		TextColor3 = Color3.fromRGB(165, 140, 230),
		TextSize = 12,
		Font = Enum.Font.GothamBold
	}, frame)

	table.insert(registry, { instance = frame, label = string.lower(name), kind = "section" })
end

-- Animasyonlu Buton
local function button(name, callback)
	orderCounter += 1
	local b = create("TextButton", {
		Size = UDim2.new(1, -4, 0, 38),
		BackgroundColor3 = Color3.fromRGB(48, 38, 78),
		Text = name,
		TextColor3 = Color3.fromRGB(240, 235, 255),
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		LayoutOrder = orderCounter
	}, scroll)

	create("UICorner", { CornerRadius = UDim.new(0, 10) }, b)

	local stroke = create("UIStroke", {
		Color = Color3.fromRGB(95, 75, 150),
		Thickness = 1.1,
		Transparency = 0.3
	}, b)

	create("UIGradient", {
		Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 50, 115)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(42, 32, 70))
		},
		Rotation = 90
	}, b)

	-- Hover
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(72, 55, 115)
		}):Play()
		stroke.Color = Color3.fromRGB(185, 140, 255)
		stroke.Transparency = 0
	end)

	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(48, 38, 78)
		}):Play()
		stroke.Color = Color3.fromRGB(95, 75, 150)
		stroke.Transparency = 0.3
	end)

	-- Click scale animasyonu
	b.MouseButton1Click:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {
			Size = UDim2.new(1, -10, 0, 34)
		}):Play()
		task.delay(0.08, function()
			TweenService:Create(b, TweenInfo.new(0.12), {
				Size = UDim2.new(1, -4, 0, 38)
			}):Play()
		end)

		local ok, err = pcall(callback or function() end)
		if not ok then
			notify("Hata: " .. tostring(err))
		end
		updateStatus()
	end)

	table.insert(registry, { instance = b, label = string.lower(name), kind = "button" })
	return b
end

-- Arama filtresi
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, entry in ipairs(registry) do
		if entry.kind == "button" then
			entry.instance.Visible = (q == "" or string.find(entry.label, q, 1, true) ~= nil)
		end
	end
end)

-------------------------------------------------
-- Oyuncu Seçici
-------------------------------------------------
local playerPicker = create("Frame", {
	Size = UDim2.fromOffset(0, 0),
	Position = UDim2.new(0.5, 185, 0.18, 0),
	BackgroundColor3 = Color3.fromRGB(24, 20, 42),
	Visible = false,
	ClipsDescendants = true
}, gui)

create("UICorner", { CornerRadius = UDim.new(0, 14) }, playerPicker)
create("UIStroke", {
	Color = Color3.fromRGB(130, 95, 200),
	Thickness = 1.2
}, playerPicker)

create("TextLabel", {
	Size = UDim2.new(1, -12, 0, 34),
	Position = UDim2.fromOffset(8, 4),
	BackgroundTransparency = 1,
	Text = "Oyuncu Seç",
	TextColor3 = Color3.fromRGB(210, 180, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 14
}, playerPicker)

local pickerScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -16, 1, -46),
	Position = UDim2.fromOffset(8, 40),
	BackgroundTransparency = 1,
	ScrollBarThickness = 3,
	AutomaticCanvasSize = Enum.AutomaticSize.Y
}, playerPicker)

create("UIListLayout", { Padding = UDim.new(0, 5) }, pickerScroll)

local function refreshPlayerPicker()
	for _, child in ipairs(pickerScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			local btn = create("TextButton", {
				Size = UDim2.new(1, -4, 0, 34),
				BackgroundColor3 = (selectedPlayer == plr) and Color3.fromRGB(95, 65, 150) or Color3.fromRGB(48, 40, 75),
				Text = plr.DisplayName .. "  (@" .. plr.Name .. ")",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 12,
				Font = Enum.Font.GothamBold,
				AutoButtonColor = false
			}, pickerScroll)

			create("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)

			btn.MouseButton1Click:Connect(function()
				selectedPlayer = plr
				playerPicker.Visible = false
				updateStatus()
				notify("Hedef: " .. plr.Name)
			end)
		end
	end
end

hubCleaner:Add(Players.PlayerAdded:Connect(function()
	if playerPicker.Visible then
		refreshPlayerPicker()
	end
end))

hubCleaner:Add(Players.PlayerRemoving:Connect(function(plr)
	if selectedPlayer == plr then
		selectedPlayer = nil
		updateStatus()
	end
	if playerPicker.Visible then
		refreshPlayerPicker()
	end
end))

-------------------------------------------------
-- Efekt Fonksiyonları
-------------------------------------------------
local function stopEffects()
	effectCleaner:Cleanup()
	state.rgb = false
	state.spin = false
	state.fly = false
	state.danceLoop = false
	state.ghost = false
	state.neon = false
	state.chair = nil

	local h = getHumanoid()
	if h then
		h.WalkSpeed = 16
		h.JumpPower = 50
		h.PlatformStand = false
		for _, prop in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }) do
			local v = h:FindFirstChild(prop)
			if v and v:IsA("NumberValue") then
				v.Value = 1
			end
		end
	end

	local c = getCharacter()
	if c then
		restoreCharacterSnapshot(c)
	end
	updateStatus()
	notify("Tüm efektler temizlendi")
end

local function spawnChair(cframe, anchored)
	if state.chair and state.chair.Parent then
		state.chair:Destroy()
	end
	local seat = Instance.new("Seat")
	seat.Name = "TrollChairV6"
	seat.Size = Vector3.new(3.2, 0.6, 3.2)
	seat.Color = Color3.fromRGB(150, 90, 255)
	seat.Material = Enum.Material.Neon
	seat.Anchored = anchored == true
	seat.CFrame = cframe
	seat.Parent = workspace
	state.chair = seat
	effectCleaner:Add(seat)
	return seat
end

local function setCharacterScale(scale)
	local h = getHumanoid()
	if not h then
		return
	end
	for _, prop in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }) do
		local v = h:FindFirstChild(prop)
		if v and v:IsA("NumberValue") then
			v.Value = scale
		end
	end
end

local function toggleGhost()
	state.ghost = not state.ghost
	local c = getCharacter()
	if not c then
		return
	end
	for _, part in ipairs(c:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.LocalTransparencyModifier = state.ghost and 0.75 or 0
		end
	end
	notify(state.ghost and "Hayalet açıldı" or "Hayalet kapatıldı")
end

local function toggleNeon()
	state.neon = not state.neon
	local c = getCharacter()
	if not c then
		return
	end
	for _, part in ipairs(c:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Material = state.neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
	notify(state.neon and "Neon açıldı" or "Neon kapatıldı")
end

local function toggleRGB()
	state.rgb = not state.rgb
	if not state.rgb then
		local c = getCharacter()
		if c then
			restoreCharacterSnapshot(c)
		end
		notify("RGB kapatıldı")
		return
	end

	local hue = 0
	local conn = RunService.RenderStepped:Connect(function(dt)
		if not state.rgb then
			return
		end
		hue = (hue + dt * 0.45) % 1
		local color = Color3.fromHSV(hue, 1, 1)
		local c = getCharacter()
		if not c then
			return
		end
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.Color = color
			end
		end
	end)
	effectCleaner:Add(conn)
	notify("RGB açıldı")
end

local function playLocalSound(id)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = 0.6
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
	effectCleaner:Add(s)
end

local function startDanceLoop(interval)
	state.danceLoop = not state.danceLoop
	if not state.danceLoop then
		notify("Dans durduruldu")
		return
	end

	local running = true
	effectCleaner:Add(function()
		running = false
	end)

	task.spawn(function()
		while running and state.danceLoop do
			local h = getHumanoid()
			if h then
				h.Jump = true
			end
			task.wait(interval or 0.5)
		end
	end)
	notify("Sürekli dans aktif")
end

-------------------------------------------------
-- BÖLÜMLER
-------------------------------------------------
section("FLYING CHAIR")
button("Koltuğu Elime Ver", function()
	local root = getRoot()
	local hum = getHumanoid()
	if not root or not hum then
		return
	end
	local seat = spawnChair(root.CFrame * CFrame.new(0, 0, -3.5), false)
	pcall(function()
		seat:Sit(hum)
	end)
end)

button("Oyuncu Seç", function()
	refreshPlayerPicker()
	playerPicker.Visible = true
	playerPicker.Size = UDim2.fromOffset(0, 0)
	TweenService:Create(playerPicker, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(250, 300)
	}):Play()
end)

button("Koltuğu Yerleştir", function()
	local root = getRoot()
	if root then
		spawnChair(root.CFrame * CFrame.new(0, -1.8, -5), true)
	end
end)

button("Hızlı Dönüş (Aç/Kapat)", function()
	state.spin = not state.spin
	if not state.spin then
		notify("Dönüş durdu")
		return
	end
	local conn = RunService.RenderStepped:Connect(function(dt)
		if not state.spin then
			return
		end
		local root = getRoot()
		if root then
			root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(620 * dt), 0)
		end
	end)
	effectCleaner:Add(conn)
	notify("Hızlı dönüş aktif")
end)

button("Yukarı Uçuş", function()
	local root = getRoot()
	if not root then
		return
	end
	state.fly = true
	local att = Instance.new("Attachment", root)
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 50000
	lv.VectorVelocity = Vector3.new(0, 28, 0)
	lv.Parent = root
	effectCleaner:Add(lv)
	effectCleaner:Add(att)
	task.delay(2.5, function()
		if lv.Parent then
			lv:Destroy()
		end
		if att.Parent then
			att:Destroy()
		end
		state.fly = false
		updateStatus()
	end)
end)

button("Uçuşu / Efektleri Durdur", stopEffects)

button("Koltuğu Sıfırla", function()
	if state.chair and state.chair.Parent then
		state.chair:Destroy()
		state.chair = nil
	end
end)

section("OYUNCU TROLL")
button("Oyuncu Seçme Paneli", function()
	refreshPlayerPicker()
	playerPicker.Visible = true
	playerPicker.Size = UDim2.fromOffset(0, 0)
	TweenService:Create(playerPicker, TweenInfo.new(0.22, Enum.EasingStyle.Back), {
		Size = UDim2.fromOffset(250, 300)
	}):Play()
end)

button("Komik Selam", function()
	local h = getHumanoid()
	if h then
		h.Jump = true
	end
	playLocalSound("rbxasset://sounds/action_jump.mp3")
end)

button("Oyuncuyla Dans", function()
	local root = getRoot()
	local tRoot = selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and tRoot then
		root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3.2)
	end
	startDanceLoop(0.5)
end)

button("Oyuncu Bilgisi", function()
	local t = selectedPlayer or Player
	notify(string.format("%s (@%s) | ID: %d", t.DisplayName, t.Name, t.UserId))
end)

button("Mesafeyi Göster", function()
	local root = getRoot()
	local tRoot = selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and tRoot then
		local dist = math.floor((root.Position - tRoot.Position).Magnitude)
		notify(selectedPlayer.Name .. " → " .. dist .. " stud")
	else
		notify("Hedef seçili değil")
	end
end)

button("Rastgele Rol", function()
	local roles = { "VIP Dedektif", "Kaotik Komşu", "Dans Profesörü", "Gece Bekçisi", "Uzaylı" }
	notify("Rolün: " .. roles[math.random(1, #roles)])
end)

section("SOSYAL & PARTİ")
button("Komik Mesaj", function()
	local msgs = { "Koltuk kayboldu mu?", "Bugün dans günü!", "Kim kapıyı açık bıraktı?" }
	notify(msgs[math.random(1, #msgs)])
end)

button("Parti Modu", function()
	if not state.rgb then
		toggleRGB()
	end
	local h = getHumanoid()
	if h then
		h.WalkSpeed = 24
	end
end)

button("Konfeti Efekti", function()
	local root = getRoot()
	if not root then
		return
	end
	local pe = Instance.new("ParticleEmitter")
	pe.Rate = 100
	pe.Lifetime = NumberRange.new(1, 2.2)
	pe.Speed = NumberRange.new(12, 22)
	pe.SpreadAngle = Vector2.new(360, 360)
	pe.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 140)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 220, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 90))
	}
	pe.Parent = root
	effectCleaner:Add(pe)
	task.delay(2.6, function()
		if pe.Parent then
			pe:Destroy()
		end
	end)
end)

button("Komik Ses", function()
	playLocalSound("rbxasset://sounds/electronic_ping.wav")
end)

section("ANİMASYON")
button("Robot Dansı", function()
	local h = getHumanoid()
	if h then
		h.WalkSpeed = 10
		h.Jump = true
	end
end)

button("Zombi Yürüyüşü", function()
	local h = getHumanoid()
	if h then
		h.WalkSpeed = 8.5
	end
end)

button("Moonwalk", function()
	local h = getHumanoid()
	if h then
		h.WalkSpeed = 22
	end
end)

button("Ördek Yürüyüşü", function()
	local h = getHumanoid()
	if h then
		h.WalkSpeed = 19
		h.Jump = true
	end
end)

button("Sürekli Dans", function()
	startDanceLoop(0.5)
end)

section("KARAKTER")
button("Hayalet Görünümü", toggleGhost)
button("RGB Efekti", toggleRGB)
button("Neon Efekti", toggleNeon)
button("Dev Görünüm", function()
	setCharacterScale(1.8)
end)
button("Mini Görünüm", function()
	setCharacterScale(0.55)
end)

section("KONTROL")
button("Bütün Efektleri Durdur", stopEffects)
button("Menüyü Kapat", function()
	stopEffects()
	hubCleaner:Cleanup()
	gui:Destroy()
end)

-------------------------------------------------
-- Panel Aç / Kapa Animasyonu
-------------------------------------------------
local panelOpen = false
local PANEL_HEIGHT = 510

openBtn.MouseButton1Click:Connect(function()
	panelOpen = not panelOpen
	if panelOpen then
		panel.Visible = true
		panel.Size = UDim2.fromOffset(340, 0)
		panel.BackgroundTransparency = 1
		TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(340, PANEL_HEIGHT),
			BackgroundTransparency = 0
		}):Play()
	else
		playerPicker.Visible = false
		local tw = TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(340, 0),
			BackgroundTransparency = 1
		})
		tw:Play()
		tw.Completed:Once(function()
			if not panelOpen then
				panel.Visible = false
			end
		end)
	end
end)

-- Karakter respawn
if Player.Character then
	captureCharacterSnapshot(Player.Character)
end

hubCleaner:Add(Player.CharacterAdded:Connect(function(char)
	task.wait(0.3)
	captureCharacterSnapshot(char)
	updateStatus()
end))

updateStatus()
print("ULTIMATE TROLL HUB V6.1 LOADED")
