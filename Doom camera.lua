-- ============================================================================
-- DOOM SIGNATURE HUB - 100 QoL EDITION (COMPLETE FIXED SCRIPT)
-- Repo: doom-vault-x/I-AM-DOOM-SECRET-CODE  |  Folder: Doom camera/
-- ============================================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local VERSION = "DOOM-HUB-100QOL-v1.1"
local REPO_BASE = "https://raw.githubusercontent.com/doom-vault-x/I-AM-DOOM-SECRET-CODE/main/"
local BG_FOLDER = "Doom camera/"
local PLAY_INTRO = true
local INTRO_DURATION_TARGET = 180
local CONFIG_FILE = "doom_100qol_cfg_" .. tostring(game.GameId) .. ".json"
local MemoryConfig = nil

local SOUND_IDS = {
	Boot    = "rbxassetid://5785985230",
	Ambient = "rbxassetid://105973009869274",
	Scan    = "rbxassetid://6121978751",
	Pulse   = "rbxassetid://5563980633",
	Rift    = "rbxassetid://104026724565118",
	Alarm   = "rbxassetid://1835335631",
	Impact  = "rbxassetid://5501600429",
	Online  = "rbxassetid://9507700597",
}

local BG_PRESETS = {
	{ Name = "Doomsday Green", File = "fd485fb5bbd171e23eda8c66780352b9.jpg", Accent = Color3.fromRGB(45, 220, 145) },
	{ Name = "Throne Slate",   File = "b733336a998f290a4fa166f7822a2d4a.jpg", Accent = Color3.fromRGB(140, 255, 255) },
	{ Name = "Solar Mask",     File = "bbe0300bc879350deff24985dd1a9127.jpg", Accent = Color3.fromRGB(255, 185, 70) },
	{ Name = "Emerald Rift",   File = "8bd36f1860f88fc5306497fdaebb6db4.jpg", Accent = Color3.fromRGB(65, 245, 165) },
	{ Name = "White Citadel",  File = "8f30232b912736d12ac4b1fda32143ca.jpg", Accent = Color3.fromRGB(225, 205, 130) },
	{ Name = "Noir Sketch",    File = "8fd0a52da4d9ecaa90dc8cd3c6fe7c44.jpg", Accent = Color3.fromRGB(220, 235, 255) },
	{ Name = "Hell Answers",   File = "968da9af60717a3ca99d84ad8375dd2d.jpg", Accent = Color3.fromRGB(210, 215, 225) },
	{ Name = "Shadow Walk",    File = "ab89d807b0be3966998bc93f3dcd7cd7.jpg", Accent = Color3.fromRGB(175, 185, 210) },
	{ Name = "Squad Meme",     File = "1a7083ffca1c57a3c5b30c1e00dc535a.jpg", Accent = Color3.fromRGB(255, 140, 75) },
}

local THEMES = {
	DoomClassic = { Bg = Color3.fromRGB(10, 12, 18), Panel = Color3.fromRGB(18, 22, 34), Accent = Color3.fromRGB(140, 255, 255) },
	DarkMatte   = { Bg = Color3.fromRGB(8, 8, 10),   Panel = Color3.fromRGB(16, 16, 20), Accent = Color3.fromRGB(235, 235, 240) },
	NeonVault   = { Bg = Color3.fromRGB(12, 8, 22),  Panel = Color3.fromRGB(24, 16, 40), Accent = Color3.fromRGB(185, 95, 255) },
}

local State = {
	Mode = "Normal",
	SpectateIndex = 1,
	LastTargetUserId = nil,
	SearchQuery = "",
	Favorites = {},
	AutoFollowRespawn = true,
	DeathCamHold = 1.5,
	OffsetPreset = "Shoulder",
	SmoothLerp = true,
	SpectateLock = false,
	FirstPersonPeek = false,
	TeamFilter = "All",

	Speed = 52,
	SprintMult = 2.1,
	Sensitivity = 0.28,
	Deadzone = 0.08,
	PrecisionHold = false,
	SwapHands = false,
	LockX = false, LockY = false, LockZ = false,
	Roll = 0,
	PadOpacity = 0.45,
	Waypoints = {},
	WaypointGlide = true,
	CollisionNudge = true,

	Orbit = false,
	OrbitSpeed = 1.1,
	OrbitRadius = 14,
	DollyZoom = false,
	SlowMoDamping = false,
	GridOverlay = false,
	AspectGuide = "Off",
	MicroShake = 0,
	HudHidden = false,
	ReShowSeconds = 0,
	ClipMarkers = {},

	Theme = "DoomClassic",
	AccentSync = true,
	BgIndex = 1,
	CustomBg = "",
	CustomHistory = {},
	BgFavorites = { [1]=true, [2]=true, [6]=true },
	FitMode = "Crop",
	KenBurns = true,
	Vignette = 0.35,
	Dimming = 0.58,
	Animations = true,
	AnimSpeed = "Signature",
	ReducedMotion = false,
	SoundClick = true,
	EdgeSnap = true,
	BubbleSize = 58,
	PanelSnap = "Center",
	TabMemory = "Cam",
	DragLock = false,
	FontScale = 1.0,
	HighContrast = false,
	ThumbReach = false,
	TapGuard = false,
	AudioDucking = true,
	Tooltips = true,
	Watermark = true,
	SafeMode = false,
	AutoSkipIntro = false,
	AlertsMuted = false,
	MenuOpen = false,
	BubbleX = 0.05,
	BubbleY = 0.45,
	ActiveProfile = "Default",
	Profiles = {},
	ActivityLog = {},
	ErrorCount = 0,
	LastError = "None",
	Yaw = 0,
	Pitch = 0,
	CamPos = Vector3.zero,
}

local function HasFileAPI()
	return typeof(isfile) == "function" and typeof(readfile) == "function" and typeof(writefile) == "function" and typeof(getcustomasset) == "function"
end

local function LogActivity(msg)
	table.insert(State.ActivityLog, 1, os.date("%H:%M:%S") .. " " .. tostring(msg))
	while #State.ActivityLog > 10 do table.remove(State.ActivityLog) end
end

local function ReportError(tag, err)
	State.ErrorCount += 1
	State.LastError = tag .. ": " .. tostring(err)
	LogActivity("ERR " .. tag)
end

local function ExportConfigString()
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, {
		Speed = State.Speed, Sensitivity = State.Sensitivity, Deadzone = State.Deadzone,
		SwapHands = State.SwapHands, PadOpacity = State.PadOpacity, OffsetPreset = State.OffsetPreset,
		Theme = State.Theme, AccentSync = State.AccentSync, BgIndex = State.BgIndex,
		CustomBg = State.CustomBg, Dimming = State.Dimming, Animations = State.Animations,
		BubbleX = State.BubbleX, BubbleY = State.BubbleY, Waypoints = State.Waypoints,
		Profiles = State.Profiles, TabMemory = State.TabMemory, AutoSkipIntro = State.AutoSkipIntro,
	})
	return ok and enc or "{}"
end

local function ImportConfigString(raw)
	if not raw or raw == "" then return false end
	local ok, d = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(d) ~= "table" then return false end
	for k, v in pairs(d) do
		if State[k] ~= nil then State[k] = v end
	end
	return true
end

local function SaveConfig()
	if State.SafeMode then return end
	local enc = ExportConfigString()
	MemoryConfig = enc
	if HasFileAPI() then
		pcall(writefile, CONFIG_FILE, enc)
	end
end

local function LoadConfig()
	local raw = MemoryConfig
	if HasFileAPI() then
		pcall(function()
			if isfile(CONFIG_FILE) then raw = readfile(CONFIG_FILE) end
		end)
	end
	if raw then ImportConfigString(raw) end
end
LoadConfig()

local function EncodeUrlPath(path)
	return tostring(path):gsub(" ", "%%20")
end

local BgFallbackUsed = false
local function ResolveBgAsset(preset)
	BgFallbackUsed = false
	if State.CustomBg ~= "" then return State.CustomBg end
	if not preset then return "" end
	if HasFileAPI() then
		local localPath = "doom_hub_bg_" .. preset.File:gsub("[^%w%.]", "_")
		if not isfile(localPath) then
			pcall(function()
				local body = game:HttpGet(REPO_BASE .. EncodeUrlPath(BG_FOLDER .. preset.File))
				if body and #body > 120 then writefile(localPath, body) end
			end)
		end
		if isfile(localPath) then
			local ok, asset = pcall(getcustomasset, localPath)
			if ok and asset and asset ~= "" then return asset end
		end
	end
	BgFallbackUsed = true
	return ""
end

local function Corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or UDim.new(0, 10)
	c.Parent = obj
	return c
end

local function Stroke(obj, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(140, 255, 255)
	s.Thickness = th or 1.2
	s.Transparency = tr or 0.35
	s.Parent = obj
	return s
end

-- ============================================================================
-- DOOM: MULTIVERSE INCURSION — 180s CINEMATIC INTRO
-- ============================================================================
local IntroRunning = false

local function PlayDoomIntro()
	if IntroRunning then return end
	IntroRunning = true

	local parentGui = (gethui and gethui()) or CoreGui
	local old = parentGui:FindFirstChild("Doom60Intro")
	if old then old:Destroy() end

	local gui, blur, masterConn
	local cancelled = false
	local muted = false
	local elapsed = 0
	local shake = 0
	local activeSounds = {}
	local sceneObjects = {}
	local sceneConnections = {}

	local function cleanup()
		cancelled = true
		for _, c in ipairs(sceneConnections) do pcall(function() c:Disconnect() end) end
		table.clear(sceneConnections)
		if masterConn then pcall(function() masterConn:Disconnect() end) end
		for _, entry in ipairs(activeSounds) do
			local s = entry.sound
			pcall(function() if s and s.Parent then s:Stop(); s:Destroy() end end)
		end
		table.clear(activeSounds)
		if blur and blur.Parent then blur:Destroy() end
		if gui and gui.Parent then gui:Destroy() end
		IntroRunning = false
	end

	local ok, err = pcall(function()
		gui = Instance.new("ScreenGui")
		gui.Name = "Doom60Intro"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 99999
		gui.ResetOnSpawn = false
		gui.Parent = parentGui

		blur = Instance.new("BlurEffect")
		blur.Size = 0
		blur.Parent = Lighting
		TweenService:Create(blur, TweenInfo.new(1), {Size = 12}):Play()

		local root = Instance.new("Frame")
		root.Size = UDim2.fromScale(1, 1)
		root.BackgroundColor3 = Color3.fromRGB(2, 3, 10)
		root.BorderSizePixel = 0
		root.ClipsDescendants = true
		root.Parent = gui

		local audioFolder = Instance.new("Folder")
		audioFolder.Name = "DoomAudio"
		audioFolder.Parent = gui

		local function playSound(key, volume, looped)
			local id = SOUND_IDS[key]
			if not id then return end
			local vol = volume or 0.5
			local s = Instance.new("Sound")
			s.SoundId = id
			s.Volume = muted and 0 or vol
			s.Looped = looped == true
			s.Parent = audioFolder
			local entry = {sound = s, vol = vol}
			table.insert(activeSounds, entry)
			pcall(function() s:Play() end)
			return entry
		end

		local stars = {}
		for i = 1, 100 do
			local star = Instance.new("Frame")
			local size = math.random(1, 3)
			star.Size = UDim2.fromOffset(size, size)
			star.Position = UDim2.fromScale(math.random(), math.random())
			star.BackgroundColor3 = (i % 7 == 0) and Color3.fromRGB(100, 225, 255) or Color3.fromRGB(230, 240, 255)
			star.BackgroundTransparency = math.random(20, 75) / 100
			star.BorderSizePixel = 0
			star.Parent = root
			Corner(star, UDim.new(1, 0))
			stars[#stars + 1] = {obj = star, phase = math.random() * 6.28}
		end

		local skip = Instance.new("TextButton")
		skip.Size = UDim2.fromOffset(90, 30)
		skip.Position = UDim2.new(0, 14, 0, 16)
		skip.BackgroundColor3 = Color3.fromRGB(18, 22, 35)
		skip.Text = "SKIP >>"
		skip.Font = Enum.Font.Code
		skip.TextSize = 12
		skip.TextColor3 = Color3.new(1, 1, 1)
		skip.ZIndex = 100
		skip.Parent = root
		Corner(skip, UDim.new(0, 7))

		local mute = Instance.new("TextButton")
		mute.Size = UDim2.fromOffset(90, 30)
		mute.Position = UDim2.new(1, -104, 0, 16)
		mute.BackgroundColor3 = Color3.fromRGB(18, 22, 35)
		mute.Text = "SFX: ON"
		mute.Font = Enum.Font.Code
		mute.TextSize = 12
		mute.TextColor3 = Color3.fromRGB(140, 255, 255)
		mute.ZIndex = 100
		mute.Parent = root
		Corner(mute, UDim.new(0, 7))

		local timer = Instance.new("TextLabel")
		timer.Size = UDim2.fromOffset(210, 24)
		timer.Position = UDim2.new(0.5, -105, 0, 19)
		timer.BackgroundTransparency = 1
		timer.Text = "MULTIVERSE EXPEDITION // 000"
		timer.Font = Enum.Font.Code
		timer.TextSize = 10
		timer.TextColor3 = Color3.fromRGB(140, 255, 255)
		timer.ZIndex = 100
		timer.Parent = root

		skip.MouseButton1Click:Connect(function() cancelled = true end)
		mute.MouseButton1Click:Connect(function()
			muted = not muted
			mute.Text = muted and "SFX: OFF" or "SFX: ON"
			for _, entry in ipairs(activeSounds) do
				if entry.sound and entry.sound.Parent then
					entry.sound.Volume = muted and 0 or entry.vol
				end
			end
		end)

		masterConn = RunService.RenderStepped:Connect(function(dt)
			if cancelled then return end
			elapsed += dt
			timer.Text = string.format("MULTIVERSE EXPEDITION // %03d / %03d", math.floor(elapsed), INTRO_DURATION_TARGET)
			if shake > 0 then
				root.Position = UDim2.fromOffset((math.random() - 0.5) * shake, (math.random() - 0.5) * shake)
				shake = math.max(0, shake - dt * 12)
			else
				root.Position = UDim2.fromOffset(0, 0)
			end
			for _, st in ipairs(stars) do
				if st.obj and st.obj.Parent then
					st.obj.BackgroundTransparency = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(elapsed * 2 + st.phase))
				end
			end
		end)

		local function clearScene()
			for _, c in ipairs(sceneConnections) do pcall(function() c:Disconnect() end) end
			table.clear(sceneConnections)
			for _, obj in ipairs(sceneObjects) do if obj and obj.Parent then obj:Destroy() end end
			table.clear(sceneObjects)
		end

		local function makeText(text, y, size, color)
			local label = Instance.new("TextLabel")
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.new(0.5, 0, y, 0)
			label.Size = UDim2.new(0.92, 0, 0, size + 18)
			label.BackgroundTransparency = 1
			label.Text = text
			label.Font = Enum.Font.GothamBlack
			label.TextSize = size
			label.TextColor3 = color or Color3.new(1, 1, 1)
			label.TextTransparency = 1
			label.TextWrapped = true
			label.ZIndex = 20
			label.Parent = root
			table.insert(sceneObjects, label)
			TweenService:Create(label, TweenInfo.new(0.8), {TextTransparency = 0}):Play()
			return label
		end

		local function makePortal(color, startSize, endSize)
			local portal = Instance.new("Frame")
			portal.AnchorPoint = Vector2.new(0.5, 0.5)
			portal.Position = UDim2.fromScale(0.5, 0.53)
			portal.Size = UDim2.fromOffset(startSize, startSize)
			portal.BackgroundColor3 = color
			portal.BackgroundTransparency = 0.78
			portal.BorderSizePixel = 0
			portal.ZIndex = 5
			portal.Parent = root
			Corner(portal, UDim.new(1, 0))
			Stroke(portal, color, 4, 0.05)
			table.insert(sceneObjects, portal)
			TweenService:Create(portal, TweenInfo.new(3, Enum.EasingStyle.Quint), {
				Size = UDim2.fromOffset(endSize, endSize),
				BackgroundTransparency = 0.94,
			}):Play()
		end

		local function makePlanet(name, color, radius, size, angle)
			local planet = Instance.new("Frame")
			planet.AnchorPoint = Vector2.new(0.5, 0.5)
			planet.Size = UDim2.fromOffset(size, size)
			planet.BackgroundColor3 = color
			planet.BorderSizePixel = 0
			planet.ZIndex = 15
			planet.Parent = root
			Corner(planet, UDim.new(1, 0))
			Stroke(planet, Color3.new(1, 1, 1), 1, 0.55)
			table.insert(sceneObjects, planet)

			local label = Instance.new("TextLabel")
			label.AnchorPoint = Vector2.new(0.5, 0)
			label.Position = UDim2.new(0.5, 0, 1, 7)
			label.Size = UDim2.fromOffset(110, 18)
			label.BackgroundTransparency = 1
			label.Text = name
			label.Font = Enum.Font.Code
			label.TextSize = 10
			label.TextColor3 = Color3.fromRGB(190, 230, 255)
			label.Parent = planet

			planet.Position = UDim2.new(0.5, math.cos(angle) * radius, 0.5, math.sin(angle) * radius * 0.65)
			return planet
		end

		local function waitScene(seconds)
			local start = os.clock()
			while os.clock() - start < seconds do
				if cancelled then return false end
				RunService.RenderStepped:Wait()
			end
			return not cancelled
		end

		local scenes = {
			{"THE AWAKENING", "A signal emerges beyond known reality.", 9, Color3.fromRGB(140, 255, 255), "Boot", "portal"},
			{"THE MULTIVERSE GATE", "Opening dimensional passage...", 10, Color3.fromRGB(100, 180, 255), "Rift", "portal"},
			{"INFINITE REALITIES", "Entering universe after universe.", 13, Color3.fromRGB(160, 120, 255), "Ambient", "warp"},
			{"UNKNOWN WORLDS", "Uncharted civilizations detected.", 11, Color3.fromRGB(80, 230, 190), "Rift", "portal"},
			{"THE FRACTURED UNIVERSE", "Reality fragments are drifting apart.", 12, Color3.fromRGB(255, 160, 100), "Impact", "impact"},
			{"THE COSMIC OCEAN", "Millions of galaxies. No final destination.", 12, Color3.fromRGB(100, 170, 255), "Ambient", "warp"},
			{"DIMENSIONAL ANOMALY", "An unknown energy signature detected.", 10, Color3.fromRGB(210, 80, 255), "Scan", "scan"},
			{"REALITY CROSSING", "Multiple timelines are overlapping.", 11, Color3.fromRGB(120, 220, 255), "Rift", "portal"},
			{"SOLAR SYSTEM LOCATED", "A small system in an unknown region.", 12, Color3.fromRGB(255, 190, 90), "Scan", "scan"},
			{"PLANETARY IDENTIFICATION", "Scanning planetary bodies...", 8, Color3.fromRGB(120, 210, 255), "Scan", "scan"},
			{"EARTH: PRIMARY ANOMALY", "Unstable dimensional readings detected.", 6, Color3.fromRGB(100, 190, 255), "Alarm", "scan"},
			{"INCURSION WARNING", "Two realities are approaching collision.", 11, Color3.fromRGB(255, 75, 75), "Alarm", "impact"},
			{"THE INCURSION", "DIMENSIONAL COLLISION IMMINENT.", 11, Color3.fromRGB(255, 35, 55), "Impact", "impact"},
			{"DOOM IS ONLINE", "THE MULTIVERSE HAS BEEN OBSERVED.", 12, Color3.fromRGB(140, 255, 255), "Online", "portal"},
		}

		for index, data in ipairs(scenes) do
			if cancelled then break end
			local title, subtitle, duration, color, soundKey, mode = data[1], data[2], data[3], data[4], data[5], data[6]
			clearScene()
			root.BackgroundColor3 = Color3.fromRGB(2, 3, 10)
			if soundKey then playSound(soundKey, 0.55, false) end
			makeText(title, 0.40, 30, color)
			makeText(subtitle, 0.51, 13, Color3.fromRGB(205, 220, 240))

			if mode == "portal" then
				makePortal(color, 18, 360)
				makePortal(Color3.fromRGB(255, 255, 255), 8, 220)
			elseif mode == "warp" then
				for _ = 1, 22 do
					local streak = Instance.new("Frame")
					streak.AnchorPoint = Vector2.new(0.5, 0.5)
					streak.Position = UDim2.fromScale(math.random(), math.random())
					streak.Size = UDim2.fromOffset(math.random(2, 5), math.random(20, 95))
					streak.Rotation = math.random(-20, 20)
					streak.BackgroundColor3 = color
					streak.BackgroundTransparency = 0.25
					streak.BorderSizePixel = 0
					streak.Parent = root
					table.insert(sceneObjects, streak)
					TweenService:Create(streak, TweenInfo.new(1.4), {Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1}):Play()
				end
			elseif mode == "scan" then
				local beam = Instance.new("Frame")
				beam.Size = UDim2.new(1, 0, 0, 3)
				beam.Position = UDim2.new(0, 0, 0.15, 0)
				beam.BackgroundColor3 = color
				beam.BorderSizePixel = 0
				beam.Parent = root
				table.insert(sceneObjects, beam)
				TweenService:Create(beam, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Position = UDim2.new(0, 0, 0.85, 0)}):Play()
			elseif mode == "impact" then
				shake = 12
				makePortal(color, 10, 520)
			end

			if not waitScene(duration) then break end

			if index == 10 and not cancelled then
				clearScene()
				makeText("SOLAR SYSTEM SCAN", 0.16, 20, color)
				local sun = makePlanet("SUN", Color3.fromRGB(255, 180, 50), 0, 54, 0)
				sun.Position = UDim2.fromScale(0.5, 0.53)
				local planets = {
					{"MERCURY", Color3.fromRGB(170, 165, 155), 54, 10},
					{"VENUS", Color3.fromRGB(225, 175, 100), 78, 15},
					{"EARTH", Color3.fromRGB(45, 145, 255), 105, 20},
					{"MARS", Color3.fromRGB(210, 85, 55), 132, 15},
					{"JUPITER", Color3.fromRGB(205, 160, 115), 165, 28},
					{"SATURN", Color3.fromRGB(220, 195, 135), 202, 25},
				}
				for i, p in ipairs(planets) do makePlanet(p[1], p[2], p[3], p[4], i * 1.05) end
				makeText("SCAN COMPLETE // ANOMALY FOUND", 0.88, 12, Color3.fromRGB(255, 90, 90))
				if not waitScene(8) then break end
			end

			if index == 11 and not cancelled then
				clearScene()
				makeText("EARTH LOCKED", 0.27, 25, Color3.fromRGB(120, 205, 255))
				local earth = makePlanet("EARTH", Color3.fromRGB(35, 135, 255), 0, 100, 0)
				earth.Position = UDim2.fromScale(0.5, 0.55)
				Stroke(earth, Color3.fromRGB(255, 70, 70), 3, 0.1)
				makePortal(Color3.fromRGB(255, 45, 65), 130, 340)
				makeText("DIMENSIONAL INSTABILITY", 0.84, 13, Color3.fromRGB(255, 80, 80))
				if not waitScene(6) then break end
			end
		end
		clearScene()
	end)

	if not ok then warn("[DOOM INTRO ERROR]", err) end
	cleanup()
end

if PLAY_INTRO and not State.AutoSkipIntro then
	local ok, err = pcall(PlayDoomIntro)
	if not ok then ReportError("Intro", err) end
end

-- ============================================================================
-- SIGNATURE DOOM UI (5 TABS + ANIMATED BUBBLE + MOBILE FREECAM)
-- ============================================================================
local guiParent = (gethui and gethui()) or CoreGui
local GUI_NAME = "DoomSignatureHub100QoL"
if guiParent:FindFirstChild(GUI_NAME) then guiParent:FindFirstChild(GUI_NAME):Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME; ScreenGui.IgnoreGuiInset = true; ScreenGui.ResetOnSpawn = false; ScreenGui.DisplayOrder = 10000; ScreenGui.Parent = guiParent

local clickSfx = Instance.new("Sound")
clickSfx.SoundId = SOUND_IDS.Pulse; clickSfx.Volume = 0.18; clickSfx.Parent = ScreenGui

local function PlayClick()
	if State.SoundClick and not State.AlertsMuted then
		local vol = State.AudioDucking and State.Mode == "Spectate" and 0.08 or 0.18
		clickSfx.Volume = vol
		pcall(function() clickSfx:Play() end)
	end
end

local function GetAnimTime()
	if State.ReducedMotion then return 0.05 end
	if State.AnimSpeed == "Fast" then return 0.10 end
	if State.AnimSpeed == "Snappy" then return 0.14 end
	return 0.22
end

local function AnimButton(btn)
	local base = btn.Size
	btn.AutoButtonColor = false
	btn.MouseButton1Down:Connect(function()
		PlayClick()
		if not State.Animations then return end
		TweenService:Create(btn, TweenInfo.new(0.07), {Size = UDim2.new(base.X.Scale, base.X.Offset*0.95, base.Y.Scale, base.Y.Offset*0.95)}):Play()
	end)
	local function Reset()
		if not State.Animations then return end
		TweenService:Create(btn, TweenInfo.new(GetAnimTime(), Enum.EasingStyle.Back), {Size = base}):Play()
	end
	btn.MouseButton1Up:Connect(Reset); btn.MouseLeave:Connect(Reset)
end

-- Boot Loader
local Loader = Instance.new("Frame"); Loader.AnchorPoint = Vector2.new(0.5,0.5); Loader.Position = UDim2.new(0.5,0,0.5,0); Loader.Size = UDim2.new(0,270,0,112); Loader.BackgroundColor3 = Color3.fromRGB(10,12,18); Loader.ZIndex = 90; Loader.Parent = ScreenGui
Corner(Loader, UDim.new(0,14)); local LoaderStroke = Stroke(Loader, Color3.fromRGB(140,255,255), 1.6, 0.2)
local LoaderLbl = Instance.new("TextLabel"); LoaderLbl.Size = UDim2.new(1,0,0,44); LoaderLbl.Position = UDim2.new(0,0,0,12); LoaderLbl.BackgroundTransparency = 1; LoaderLbl.Text = "DOOM"; LoaderLbl.Font = Enum.Font.GothamBlack; LoaderLbl.TextSize = 30; LoaderLbl.TextColor3 = Color3.new(1,1,1); LoaderLbl.ZIndex = 91; LoaderLbl.Parent = Loader
local BarBg = Instance.new("Frame"); BarBg.Size = UDim2.new(1,-36,0,8); BarBg.Position = UDim2.new(0,18,0,68); BarBg.BackgroundColor3 = Color3.fromRGB(28,34,48); BarBg.ZIndex = 91; BarBg.Parent = Loader; Corner(BarBg, UDim.new(1,0))
local BarFill = Instance.new("Frame"); BarFill.Size = UDim2.new(0,0,1,0); BarFill.BackgroundColor3 = Color3.fromRGB(140,255,255); BarFill.ZIndex = 92; BarFill.Parent = BarBg; Corner(BarFill, UDim.new(1,0))
local LoaderSub = Instance.new("TextLabel"); LoaderSub.Size = UDim2.new(1,0,0,18); LoaderSub.Position = UDim2.new(0,0,0,82); LoaderSub.BackgroundTransparency = 1; LoaderSub.Text = "LOADING 100 QoL MODULES..."; LoaderSub.Font = Enum.Font.Code; LoaderSub.TextSize = 10; LoaderSub.TextColor3 = Color3.fromRGB(150,210,235); LoaderSub.ZIndex = 91; LoaderSub.Parent = Loader

-- Animated Bubble
local Bubble = Instance.new("TextButton"); Bubble.Name = "DoomBubble"; Bubble.AnchorPoint = Vector2.new(0.5,0.5); Bubble.Size = UDim2.new(0,State.BubbleSize,0,State.BubbleSize); Bubble.Position = UDim2.new(State.BubbleX,0,State.BubbleY,0); Bubble.BackgroundColor3 = Color3.fromRGB(12,15,24); Bubble.Text = "DOOM"; Bubble.Font = Enum.Font.GothamBlack; Bubble.TextSize = 11; Bubble.TextColor3 = Color3.fromRGB(140,255,255); Bubble.Visible = false; Bubble.ZIndex = 50; Bubble.Parent = ScreenGui
Corner(Bubble, UDim.new(1,0)); local BubbleStroke = Stroke(Bubble, Color3.fromRGB(140,255,255), 2, 0.15); AnimButton(Bubble)

-- Toast
local Toast = Instance.new("TextLabel"); Toast.AnchorPoint = Vector2.new(0.5,0); Toast.Position = UDim2.new(0.5,0,0,14); Toast.Size = UDim2.new(0,280,0,28); Toast.BackgroundColor3 = Color3.fromRGB(14,18,28); Toast.Text = ""; Toast.Font = Enum.Font.Code; Toast.TextSize = 11; Toast.TextColor3 = Color3.fromRGB(140,255,255); Toast.Visible = false; Toast.ZIndex = 80; Toast.Parent = ScreenGui
Corner(Toast, UDim.new(0,8)); Stroke(Toast, Color3.fromRGB(140,255,255), 1, 0.4)
local function ShowToast(msg)
	LogActivity(msg)
	if State.AlertsMuted then return end
	Toast.Text = msg; Toast.Visible = true
	task.delay(2.2, function() if Toast then Toast.Visible = false end end)
end

-- Main Panel
local Main = Instance.new("Frame"); Main.Name = "DoomMainPanel"; Main.AnchorPoint = Vector2.new(0.5,0.5); Main.Position = UDim2.new(0.5,0,0.52,0); Main.Size = UDim2.new(0,440,0,320); Main.BackgroundColor3 = Color3.fromRGB(10,12,18); Main.ClipsDescendants = true; Main.Visible = false; Main.ZIndex = 20; Main.Parent = ScreenGui
Corner(Main, UDim.new(0,16)); local MainStroke = Stroke(Main, Color3.fromRGB(140,255,255), 1.5, 0.25)

local BgImage = Instance.new("ImageLabel"); BgImage.AnchorPoint = Vector2.new(0.5,0.5); BgImage.Position = UDim2.new(0.5,0,0.5,0); BgImage.Size = UDim2.new(1.12,0,1.12,0); BgImage.BackgroundTransparency = 1; BgImage.ImageTransparency = 0.22; BgImage.ZIndex = 21; BgImage.Parent = Main
local DimOverlay = Instance.new("Frame"); DimOverlay.Size = UDim2.new(1,0,1,0); DimOverlay.BackgroundColor3 = Color3.fromRGB(8,10,16); DimOverlay.BackgroundTransparency = State.Dimming; DimOverlay.BorderSizePixel = 0; DimOverlay.ZIndex = 22; DimOverlay.Parent = Main

-- Cinema Overlays
local GridFrame = Instance.new("Frame"); GridFrame.Size = UDim2.new(1,0,1,0); GridFrame.BackgroundTransparency = 1; GridFrame.Visible = false; GridFrame.ZIndex = 12; GridFrame.Parent = ScreenGui
for _, pos in ipairs({0.333, 0.666}) do
	local v = Instance.new("Frame"); v.Size = UDim2.new(0,1,1,0); v.Position = UDim2.new(pos,0,0,0); v.BackgroundColor3 = Color3.new(1,1,1); v.BackgroundTransparency = 0.72; v.BorderSizePixel = 0; v.Parent = GridFrame
	local h = Instance.new("Frame"); h.Size = UDim2.new(1,0,0,1); h.Position = UDim2.new(0,0,pos,0); h.BackgroundColor3 = Color3.new(1,1,1); h.BackgroundTransparency = 0.72; h.BorderSizePixel = 0; h.Parent = GridFrame
end
local BarTop = Instance.new("Frame"); BarTop.Size = UDim2.new(1,0,0,0); BarTop.BackgroundColor3 = Color3.new(0,0,0); BarTop.BorderSizePixel = 0; BarTop.ZIndex = 11; BarTop.Parent = ScreenGui
local BarBot = Instance.new("Frame"); BarBot.AnchorPoint = Vector2.new(0,1); BarBot.Position = UDim2.new(0,0,1,0); BarBot.Size = UDim2.new(1,0,0,0); BarBot.BackgroundColor3 = Color3.new(0,0,0); BarBot.BorderSizePixel = 0; BarBot.ZIndex = 11; BarBot.Parent = ScreenGui

local TopBar = Instance.new("Frame"); TopBar.Size = UDim2.new(1,0,0,38); TopBar.BackgroundColor3 = Color3.fromRGB(16,20,30); TopBar.BackgroundTransparency = 0.25; TopBar.ZIndex = 25; TopBar.Parent = Main
local TitleLbl = Instance.new("TextLabel"); TitleLbl.Size = UDim2.new(0.68,0,1,0); TitleLbl.Position = UDim2.new(0,12,0,0); TitleLbl.BackgroundTransparency = 1; TitleLbl.Text = "DOOM HUB // 100 QoL"; TitleLbl.Font = Enum.Font.GothamBlack; TitleLbl.TextSize = 12; TitleLbl.TextColor3 = Color3.new(1,1,1); TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.ZIndex = 26; TitleLbl.Parent = TopBar
local MinBtn = Instance.new("TextButton"); MinBtn.Size = UDim2.new(0,30,0,24); MinBtn.Position = UDim2.new(1,-38,0.5,-12); MinBtn.BackgroundColor3 = Color3.fromRGB(185,52,68); MinBtn.Text = "—"; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextColor3 = Color3.new(1,1,1); MinBtn.ZIndex = 26; MinBtn.Parent = TopBar; Corner(MinBtn, UDim.new(0,7)); AnimButton(MinBtn)

local Watermark = Instance.new("TextLabel"); Watermark.Size = UDim2.new(0,140,0,18); Watermark.Position = UDim2.new(0,10,1,-24); Watermark.BackgroundTransparency = 1; Watermark.Text = "DOOM-VAULT-X"; Watermark.Font = Enum.Font.Code; Watermark.TextSize = 10; Watermark.TextColor3 = Color3.fromRGB(140,255,255); Watermark.TextTransparency = 0.45; Watermark.ZIndex = 27; Watermark.Parent = Main

-- 5 Tabs
local TabBar = Instance.new("Frame"); TabBar.Size = UDim2.new(1,-16,0,28); TabBar.Position = UDim2.new(0,8,0,42); TabBar.BackgroundTransparency = 1; TabBar.ZIndex = 25; TabBar.Parent = Main
local tabList = {"Cam","Cinema","Backgrounds","Hub","Settings"}
local tabs, pages = {}, {}
for i, name in ipairs(tabList) do
	local tb = Instance.new("TextButton"); tb.Size = UDim2.new(1/#tabList,-4,1,0); tb.Position = UDim2.new((i-1)/#tabList,2,0,0); tb.BackgroundColor3 = Color3.fromRGB(22,27,40); tb.Text = name; tb.Font = Enum.Font.GothamBold; tb.TextSize = 10; tb.TextColor3 = Color3.new(1,1,1); tb.ZIndex = 26; tb.Parent = TabBar; Corner(tb, UDim.new(0,7)); AnimButton(tb)
	tabs[name] = tb
	local pg = Instance.new("ScrollingFrame"); pg.Size = UDim2.new(1,-16,1,-80); pg.Position = UDim2.new(0,8,0,74); pg.BackgroundTransparency = 1; pg.ScrollBarThickness = 3; pg.CanvasSize = UDim2.new(0,0,0,660); pg.Visible = false; pg.ZIndex = 25; pg.Parent = Main
	pages[name] = pg
end

local function ApplyThemeAndBg()
	local th = THEMES[State.Theme] or THEMES.DoomClassic
	local preset = BG_PRESETS[State.BgIndex] or BG_PRESETS[1]
	local acc = (State.AccentSync and preset.Accent) or th.Accent
	Main.BackgroundColor3 = th.Bg; TopBar.BackgroundColor3 = th.Panel
	MainStroke.Color = acc; BubbleStroke.Color = acc; LoaderStroke.Color = acc; BarFill.BackgroundColor3 = acc
	MainStroke.Thickness = State.HighContrast and 2.4 or 1.5
	BgImage.Image = ResolveBgAsset(preset)
	BgImage.ScaleType = (State.FitMode == "Fit") and Enum.ScaleType.Fit or Enum.ScaleType.Crop
	DimOverlay.BackgroundTransparency = State.Dimming
	Watermark.Visible = State.Watermark
	for n, tb in pairs(tabs) do
		tb.BackgroundColor3 = (pages[n] and pages[n].Visible) and acc or th.Panel
		tb.TextColor3 = (pages[n] and pages[n].Visible) and Color3.fromRGB(10,12,18) or Color3.new(1,1,1)
	end
end

local function SwitchTab(name)
	State.TabMemory = name
	for n, pg in pairs(pages) do pg.Visible = (n == name) end
	ApplyThemeAndBg()
	SaveConfig()
end
for n, tb in pairs(tabs) do tb.MouseButton1Click:Connect(function() SwitchTab(n) end) end

local function AddBtn(parent, txt, x, y, w, h, col, cb)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(w,-4,0,h); b.Position = UDim2.new(x,2,0,y); b.BackgroundColor3 = col or Color3.fromRGB(24,30,46); b.Text = txt; b.Font = Enum.Font.GothamBold; b.TextSize = math.floor(10*State.FontScale); b.TextColor3 = Color3.new(1,1,1); b.TextWrapped = true; b.ZIndex = 26; b.Parent = parent; Corner(b, UDim.new(0,8)); AnimButton(b)
	b.MouseButton1Click:Connect(function() cb(b) end)
	return b
end

-- ============================================================================
-- TAB 1: CAM (SPECTATE + FREECAM + WAYPOINTS QoL)
-- ============================================================================
local camPg = pages.Cam
local StatusLbl = Instance.new("TextLabel"); StatusLbl.Size = UDim2.new(1,0,0,24); StatusLbl.BackgroundColor3 = Color3.fromRGB(14,18,28); StatusLbl.BackgroundTransparency = 0.25; StatusLbl.Text = "Mode: Normal"; StatusLbl.Font = Enum.Font.Code; StatusLbl.TextSize = 10; StatusLbl.TextColor3 = Color3.fromRGB(140,255,255); StatusLbl.ZIndex = 26; StatusLbl.Parent = camPg; Corner(StatusLbl, UDim.new(0,7))

local SearchBox = Instance.new("TextBox"); SearchBox.Size = UDim2.new(1,0,0,24); SearchBox.Position = UDim2.new(0,0,0,28); SearchBox.BackgroundColor3 = Color3.fromRGB(18,22,34); SearchBox.PlaceholderText = "Search player to spectate..."; SearchBox.Text = ""; SearchBox.Font = Enum.Font.Code; SearchBox.TextSize = 10; SearchBox.TextColor3 = Color3.new(1,1,1); SearchBox.ZIndex = 26; SearchBox.Parent = camPg; Corner(SearchBox, UDim.new(0,7))
SearchBox:GetPropertyChangedSignal("Text"):Connect(function() State.SearchQuery = SearchBox.Text:lower() end)

local function GetTargets()
	local t = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			if State.SearchQuery == "" or p.DisplayName:lower():find(State.SearchQuery, 1, true) or p.Name:lower():find(State.SearchQuery, 1, true) then
				table.insert(t, p)
			end
		end
	end
	table.sort(t, function(a,b)
		local fa, fb = State.Favorites[a.UserId] and 1 or 0, State.Favorites[b.UserId] and 1 or 0
		if fa ~= fb then return fa > fb end
		return a.DisplayName < b.DisplayName
	end)
	return t
end

local function ApplySpectate()
	if State.SpectateLock then ShowToast("Spectate locked"); return end
	local targets = GetTargets()
	if #targets == 0 then StatusLbl.Text = "Spectate: No match"; return end
	State.Mode = "Spectate"; State.Orbit = false
	State.SpectateIndex = ((State.SpectateIndex - 1) % #targets) + 1
	local p = targets[State.SpectateIndex]
	State.LastTargetUserId = p.UserId
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if hum and Camera then
		Camera.CameraType = Enum.CameraType.Custom
		Camera.CameraSubject = hum
		local hrp = p.Character:FindFirstChild("HumanoidRootPart")
		local dist = hrp and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and math.floor((hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
		StatusLbl.Text = string.format("Spec: %s | HP:%d | %dm", p.DisplayName, math.floor(hum.Health), dist)
	end
end

local function EnterFreeCam()
	State.Mode = "FreeCam"
	if Camera then
		Camera.CameraType = Enum.CameraType.Scriptable
		State.CamPos = Camera.CFrame.Position
		local _, y, x = Camera.CFrame:ToEulerAnglesYXZ()
		State.Yaw, State.Pitch = math.deg(y), math.deg(x)
	end
	StatusLbl.Text = "FreeCam: Dual Mobile Pad"
end

local function ResetCam()
	State.Mode = "Normal"; State.Orbit = false; State.Roll = 0
	if Camera then
		Camera.CameraType = Enum.CameraType.Custom
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then Camera.CameraSubject = hum end
	end
	StatusLbl.Text = "Mode: Normal"
end

AddBtn(camPg, "Spectate", 0, 58, 0.25, 30, Color3.fromRGB(36,95,205), ApplySpectate)
AddBtn(camPg, "Next", 0.25, 58, 0.25, 30, Color3.fromRGB(28,35,52), function() State.SpectateIndex += 1; ApplySpectate() end)
AddBtn(camPg, "FreeCam", 0.5, 58, 0.25, 30, Color3.fromRGB(130,55,215), EnterFreeCam)
AddBtn(camPg, "Reset", 0.75, 58, 0.25, 30, Color3.fromRGB(185,52,68), ResetCam)

AddBtn(camPg, "Pin Target", 0, 94, 0.25, 28, nil, function()
	local t = GetTargets()[State.SpectateIndex]
	if t then State.Favorites[t.UserId] = not State.Favorites[t.UserId]; ShowToast("Pinned: " .. t.DisplayName) end
end)
AddBtn(camPg, "Recall Last", 0.25, 94, 0.25, 28, nil, function()
	for i, p in ipairs(GetTargets()) do if p.UserId == State.LastTargetUserId then State.SpectateIndex = i; ApplySpectate(); return end end
end)
AddBtn(camPg, "Spec Lock", 0.5, 94, 0.25, 28, nil, function(b) State.SpectateLock = not State.SpectateLock; b.Text = State.SpectateLock and "Locked" or "Spec Lock" end)
AddBtn(camPg, "Swap Pads", 0.75, 94, 0.25, 28, nil, function() State.SwapHands = not State.SwapHands; ShowToast("Pads: " .. (State.SwapHands and "Swapped" or "Default")) end)

AddBtn(camPg, "Lock X", 0, 128, 0.25, 26, nil, function(b) State.LockX = not State.LockX; b.Text = State.LockX and "X:LOCK" or "Lock X" end)
AddBtn(camPg, "Lock Y", 0.25, 128, 0.25, 26, nil, function(b) State.LockY = not State.LockY; b.Text = State.LockY and "Y:LOCK" or "Lock Y" end)
AddBtn(camPg, "Lock Z", 0.5, 128, 0.25, 26, nil, function(b) State.LockZ = not State.LockZ; b.Text = State.LockZ and "Z:LOCK" or "Lock Z" end)
AddBtn(camPg, "Level Roll", 0.75, 128, 0.25, 26, nil, function() State.Roll = 0; ShowToast("Horizon leveled") end)

for slot = 1, 5 do
	AddBtn(camPg, "Save WP"..slot, (slot-1)*0.2, 162, 0.2, 26, Color3.fromRGB(28,55,95), function()
		if Camera then
			local p = Camera.CFrame.Position
			State.Waypoints[slot] = {x=p.X, y=p.Y, z=p.Z, yaw=State.Yaw, pitch=State.Pitch}
			SaveConfig(); ShowToast("Saved WP"..slot)
		end
	end)
	AddBtn(camPg, "Go WP"..slot, (slot-1)*0.2, 192, 0.2, 26, Color3.fromRGB(55,35,90), function()
		local wp = State.Waypoints[slot]
		if wp then
			EnterFreeCam()
			local target = Vector3.new(wp.x, wp.y, wp.z)
			if State.WaypointGlide then
				TweenService:Create(Camera, TweenInfo.new(0.45, Enum.EasingStyle.Quint), {CFrame = CFrame.lookAt(target, target + CFrame.fromEulerAnglesYXZ(math.rad(wp.pitch), math.rad(wp.yaw), 0).LookVector)}):Play()
			end
			State.CamPos, State.Yaw, State.Pitch = target, wp.yaw, wp.pitch
			ShowToast("Warped WP"..slot)
		end
	end)
end

-- ============================================================================
-- TAB 2: CINEMA
-- ============================================================================
local cinPg = pages.Cinema
AddBtn(cinPg, "Orbit Target", 0, 0, 0.5, 32, Color3.fromRGB(36,95,205), function(b) State.Orbit = not State.Orbit; if State.Orbit then State.Mode = "FreeCam" end; b.Text = State.Orbit and "Orbit: ON" or "Orbit Target" end)
AddBtn(cinPg, "Dolly Zoom", 0.5, 0, 0.5, 32, Color3.fromRGB(130,55,215), function(b) State.DollyZoom = not State.DollyZoom; b.Text = State.DollyZoom and "Dolly: ON" or "Dolly Zoom" end)
AddBtn(cinPg, "Grid 3x3", 0, 38, 0.33, 30, nil, function(b) State.GridOverlay = not State.GridOverlay; GridFrame.Visible = State.GridOverlay; b.Text = State.GridOverlay and "Grid: ON" or "Grid 3x3" end)
AddBtn(cinPg, "Aspect Bars", 0.33, 38, 0.33, 30, nil, function(b)
	local modes = {"Off","Cinema","9:16","16:9"}
	State.AspectGuide = modes[(table.find(modes, State.AspectGuide) or 1)%#modes + 1]
	local h = (State.AspectGuide == "Cinema") and 46 or (State.AspectGuide == "9:16" and 70 or 0)
	BarTop.Size, BarBot.Size = UDim2.new(1,0,0,h), UDim2.new(1,0,0,h)
	b.Text = "Bars: " .. State.AspectGuide
end)
AddBtn(cinPg, "Dutch Tilt", 0.66, 38, 0.34, 30, nil, function() State.Roll = (State.Roll == 0) and 12 or 0; ShowToast("Roll: "..State.Roll.."°") end)
AddBtn(cinPg, "Hide All HUD", 0, 74, 0.5, 32, Color3.fromRGB(185,52,68), function()
	State.HudHidden = not State.HudHidden; Main.Visible = not State.HudHidden; Bubble.Visible = not State.HudHidden
	ShowToast(State.HudHidden and "HUD Hidden" or "HUD Restored")
end)
AddBtn(cinPg, "Clip Marker", 0.5, 74, 0.5, 32, Color3.fromRGB(0,155,210), function()
	table.insert(State.ClipMarkers, os.date("%H:%M:%S"))
	ShowToast("Marked #" .. #State.ClipMarkers)
end)

-- ============================================================================
-- TAB 3: BACKGROUNDS (doom hub/ PRESETS)
-- ============================================================================
local bgPg = pages.Backgrounds
local bgBox = Instance.new("TextBox"); bgBox.Size = UDim2.new(0.75,-4,0,28); bgBox.BackgroundColor3 = Color3.fromRGB(18,22,34); bgBox.PlaceholderText = "Custom rbxassetid://"; bgBox.Text = State.CustomBg; bgBox.Font = Enum.Font.Code; bgBox.TextSize = 10; bgBox.TextColor3 = Color3.new(1,1,1); bgBox.ZIndex = 26; bgBox.Parent = bgPg; Corner(bgBox, UDim.new(0,7))
AddBtn(bgPg, "Apply", 0.75, 0, 0.25, 28, Color3.fromRGB(0,155,210), function()
	State.CustomBg = bgBox.Text:match("^%s*(.-)%s*$") or ""
	if State.CustomBg ~= "" then table.insert(State.CustomHistory, 1, State.CustomBg) end
	ApplyThemeAndBg(); SaveConfig()
end)
AddBtn(bgPg, "Random BG", 0, 34, 0.5, 26, nil, function() State.BgIndex = math.random(1,#BG_PRESETS); State.CustomBg = ""; ApplyThemeAndBg(); SaveConfig() end)
AddBtn(bgPg, "Fit/Crop", 0.5, 34, 0.5, 26, nil, function() State.FitMode = (State.FitMode == "Crop") and "Fit" or "Crop"; ApplyThemeAndBg() end)

local grid = Instance.new("Frame"); grid.Size = UDim2.new(1,0,0,180); grid.Position = UDim2.new(0,0,0,66); grid.BackgroundTransparency = 1; grid.Parent = bgPg
local gl = Instance.new("UIGridLayout", grid); gl.CellSize = UDim2.new(0.32,0,0,42); gl.CellPadding = UDim2.new(0.02,0,0,6)
for i, p in ipairs(BG_PRESETS) do
	local card = Instance.new("TextButton"); card.BackgroundColor3 = Color3.fromRGB(22,27,40); card.Text = (State.BgFavorites[i] and "★ " or "") .. p.Name; card.TextWrapped = true; card.Font = Enum.Font.GothamBold; card.TextSize = 9; card.TextColor3 = Color3.new(1,1,1); card.ZIndex = 27; card.Parent = grid; Corner(card, UDim.new(0,8)); AnimButton(card)
	card.MouseButton1Click:Connect(function() State.BgIndex = i; State.CustomBg = ""; ApplyThemeAndBg(); SaveConfig() end)
end

-- ============================================================================
-- TAB 4: HUB & AWARENESS
-- ============================================================================
local hubPg = pages.Hub
local InfoLbl = Instance.new("TextLabel"); InfoLbl.Size = UDim2.new(1,0,0,26); InfoLbl.BackgroundColor3 = Color3.fromRGB(16,20,32); InfoLbl.Text = "Players: 0 | Ping: 0ms"; InfoLbl.Font = Enum.Font.Code; InfoLbl.TextSize = 10; InfoLbl.TextColor3 = Color3.fromRGB(140,255,255); InfoLbl.ZIndex = 26; InfoLbl.Parent = hubPg; Corner(InfoLbl, UDim.new(0,7))
AddBtn(hubPg, "Nearest Target", 0, 32, 0.5, 30, nil, function()
	local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp then return end
	local best, bestD = 1, math.huge
	for i, p in ipairs(GetTargets()) do
		local d = (p.Character.HumanoidRootPart.Position - myHrp.Position).Magnitude
		if d < bestD then bestD, best = d, i end
	end
	State.SpectateIndex = best; ApplySpectate()
end)
AddBtn(hubPg, "Re-Scan", 0.5, 32, 0.5, 30, nil, function() ApplySpectate() end)
AddBtn(hubPg, "Copy Repo URL", 0, 68, 0.5, 30, nil, function() if setclipboard then pcall(setclipboard, REPO_BASE) end; ShowToast("Copied repo URL") end)
AddBtn(hubPg, "Theme Cycle", 0.5, 68, 0.5, 30, nil, function()
	local keys = {"DoomClassic","DarkMatte","NeonVault"}
	State.Theme = keys[(table.find(keys, State.Theme) or 1)%#keys + 1]
	ApplyThemeAndBg(); SaveConfig()
end)
AddBtn(hubPg, "FOV Snap 70", 0, 104, 0.5, 30, nil, function() if Camera then Camera.FieldOfView = 70 end; ShowToast("FOV 70") end)
AddBtn(hubPg, "Watermark", 0.5, 104, 0.5, 30, nil, function() State.Watermark = not State.Watermark; ApplyThemeAndBg() end)

-- ============================================================================
-- TAB 5: SETTINGS & DIAGNOSTICS
-- ============================================================================
local setPg = pages.Settings
AddBtn(setPg, "Replay 180s Intro", 0, 0, 0.5, 30, Color3.fromRGB(36,95,205), function() pcall(PlayDoomIntro) end)
AddBtn(setPg, "Export Config", 0.5, 0, 0.5, 30, nil, function() if setclipboard then pcall(setclipboard, ExportConfigString()) end; ShowToast("Config copied") end)
AddBtn(setPg, "Animations Toggle", 0, 36, 0.5, 30, nil, function() State.Animations = not State.Animations; ShowToast("Anim: "..tostring(State.Animations)) end)
AddBtn(setPg, "Sound Click", 0.5, 36, 0.5, 30, nil, function() State.SoundClick = not State.SoundClick; ShowToast("Click SFX: "..tostring(State.SoundClick)) end)
AddBtn(setPg, "Safe Mode", 0, 72, 0.5, 30, nil, function() State.SafeMode = not State.SafeMode; ShowToast("SafeMode: "..tostring(State.SafeMode)) end)
AddBtn(setPg, "Clean Unload", 0.5, 72, 0.5, 30, Color3.fromRGB(185,52,68), function() ResetCam(); GridFrame.Visible = false; BarTop.Size = UDim2.new(1,0,0,0); BarBot.Size = UDim2.new(1,0,0,0); ScreenGui:Destroy() end)
AddBtn(setPg, State.AutoSkipIntro and "Skip Intro: ON" or "Skip Intro: OFF", 0, 108, 1.0, 28, Color3.fromRGB(45,45,68), function(b)
	State.AutoSkipIntro = not State.AutoSkipIntro
	b.Text = State.AutoSkipIntro and "Skip Intro: ON" or "Skip Intro: OFF"
	SaveConfig()
	ShowToast("Auto-Skip Intro: " .. tostring(State.AutoSkipIntro))
end)
local DiagLbl = Instance.new("TextLabel"); DiagLbl.Size = UDim2.new(1,0,0,84); DiagLbl.Position = UDim2.new(0,0,0,144); DiagLbl.BackgroundColor3 = Color3.fromRGB(14,18,28); DiagLbl.TextWrapped = true; DiagLbl.TextXAlignment = Enum.TextXAlignment.Left; DiagLbl.TextYAlignment = Enum.TextYAlignment.Top; DiagLbl.Font = Enum.Font.Code; DiagLbl.TextSize = 9; DiagLbl.TextColor3 = Color3.fromRGB(185,225,255); DiagLbl.ZIndex = 26; DiagLbl.Parent = setPg; Corner(DiagLbl, UDim.new(0,8))

-- ============================================================================
-- FIXED MOBILE FREECAM DUAL-PAD HUD
-- ============================================================================
local FcHud = Instance.new("Frame"); FcHud.Size = UDim2.new(1,0,1,0); FcHud.BackgroundTransparency = 1; FcHud.Visible = false; FcHud.ZIndex = 15; FcHud.Parent = ScreenGui
local LeftPad = Instance.new("Frame"); LeftPad.Size = UDim2.new(0.45,0,0.55,0); LeftPad.Position = UDim2.new(0,0,0.45,0); LeftPad.BackgroundTransparency = 1; LeftPad.Active = true; LeftPad.Parent = FcHud
local Ring = Instance.new("Frame"); Ring.AnchorPoint = Vector2.new(0.5,0.5); Ring.Size = UDim2.new(0,110,0,110); Ring.Position = UDim2.new(0,95,1,-110); Ring.BackgroundColor3 = Color3.fromRGB(16,20,32); Ring.BackgroundTransparency = State.PadOpacity; Ring.Parent = LeftPad; Corner(Ring, UDim.new(1,0)); Stroke(Ring, Color3.fromRGB(140,255,255), 1.5, 0.3)
local Thumb = Instance.new("Frame"); Thumb.AnchorPoint = Vector2.new(0.5,0.5); Thumb.Size = UDim2.new(0,42,0,42); Thumb.Position = UDim2.new(0.5,0,0.5,0); Thumb.BackgroundColor3 = Color3.fromRGB(140,255,255); Thumb.Parent = Ring; Corner(Thumb, UDim.new(1,0))

local RightPad = Instance.new("TextLabel"); RightPad.Size = UDim2.new(0.45,-16,0.45,-16); RightPad.Position = UDim2.new(0.55,0,0.55,0); RightPad.BackgroundColor3 = Color3.fromRGB(14,18,28); RightPad.BackgroundTransparency = 0.72; RightPad.Text = "LOOK PAD"; RightPad.Font = Enum.Font.Code; RightPad.TextSize = 11; RightPad.TextColor3 = Color3.fromRGB(185,225,255); RightPad.Active = true; RightPad.Parent = FcHud; Corner(RightPad, UDim.new(0,14))

local UpBtn = Instance.new("TextButton"); UpBtn.Size = UDim2.new(0,56,0,34); UpBtn.Position = UDim2.new(0,38,1,-225); UpBtn.BackgroundColor3 = Color3.fromRGB(24,34,54); UpBtn.Text = "UP"; UpBtn.TextColor3 = Color3.new(1,1,1); UpBtn.Parent = FcHud; Corner(UpBtn, UDim.new(0,8))
local DnBtn = Instance.new("TextButton"); DnBtn.Size = UDim2.new(0,56,0,34); DnBtn.Position = UDim2.new(0,102,1,-225); DnBtn.BackgroundColor3 = Color3.fromRGB(24,34,54); DnBtn.Text = "DOWN"; DnBtn.TextColor3 = Color3.new(1,1,1); DnBtn.Parent = FcHud; Corner(DnBtn, UDim.new(0,8))
local SprintBtn = Instance.new("TextButton"); SprintBtn.Size = UDim2.new(0,72,0,34); SprintBtn.Position = UDim2.new(0,166,1,-225); SprintBtn.BackgroundColor3 = Color3.fromRGB(130,55,215); SprintBtn.Text = "BOOST"; SprintBtn.TextColor3 = Color3.new(1,1,1); SprintBtn.Parent = FcHud; Corner(SprintBtn, UDim.new(0,8))

local moveInp, lookInp, stickOrig, lastLook = nil, nil, Vector2.zero, nil
local moveVec, vertDir, boosting = Vector2.zero, 0, false
LeftPad.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.Touch and not moveInp then moveInp = inp; stickOrig = Vector2.new(inp.Position.X, inp.Position.Y); Ring.Position = UDim2.fromOffset(stickOrig.X, stickOrig.Y) end end)
RightPad.InputBegan:Connect(function(inp) if (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) and not lookInp then lookInp = inp; lastLook = Vector2.new(inp.Position.X, inp.Position.Y) end end)
UserInputService.InputChanged:Connect(function(inp)
	if inp == moveInp then
		local d = Vector2.new(inp.Position.X, inp.Position.Y) - stickOrig
		local maxR = 42
		if d.Magnitude > maxR then d = d.Unit * maxR end
		Thumb.Position = UDim2.new(0.5, d.X, 0.5, d.Y)
		local v = d / maxR
		moveVec = (v.Magnitude < State.Deadzone) and Vector2.zero or v
	elseif inp == lookInp then
		local cur = Vector2.new(inp.Position.X, inp.Position.Y)
		if lastLook then
			local d = cur - lastLook
			local sens = State.PrecisionHold and (State.Sensitivity * 0.35) or State.Sensitivity
			State.Yaw -= d.X * sens; State.Pitch = math.clamp(State.Pitch - d.Y * sens, -85, 85)
		end
		lastLook = cur
	end
end)
UserInputService.InputEnded:Connect(function(inp)
	if inp == moveInp then moveInp = nil; moveVec = Vector2.zero; Thumb.Position = UDim2.new(0.5,0,0.5,0)
	elseif inp == lookInp then lookInp = nil; lastLook = nil end
end)
UpBtn.MouseButton1Down:Connect(function() vertDir = 1 end); UpBtn.MouseButton1Up:Connect(function() vertDir = 0 end)
DnBtn.MouseButton1Down:Connect(function() vertDir = -1 end); DnBtn.MouseButton1Up:Connect(function() vertDir = 0 end)
SprintBtn.MouseButton1Down:Connect(function() boosting = true end); SprintBtn.MouseButton1Up:Connect(function() boosting = false end)

-- Open / Close Bubble
local function SetMenuOpen(open)
	State.MenuOpen = open
	if open then
		Main.Visible = true; Main.Size = UDim2.new(0,120,0,80)
		TweenService:Create(Main, TweenInfo.new(GetAnimTime(), Enum.EasingStyle.Back), {Size = UDim2.new(0,440,0,320)}):Play()
	else
		local tw = TweenService:Create(Main, TweenInfo.new(0.18), {Size = UDim2.new(0,120,0,60)})
		tw:Play(); tw.Completed:Connect(function() if not State.MenuOpen then Main.Visible = false end end)
	end
end
MinBtn.MouseButton1Click:Connect(function() SetMenuOpen(false) end)

do
	local dragInp, startPos, startB, moved = nil, nil, nil, 0
	Bubble.InputBegan:Connect(function(inp)
		if State.DragLock then SetMenuOpen(not State.MenuOpen); return end
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragInp = inp; startPos = Vector2.new(inp.Position.X, inp.Position.Y); startB = Bubble.AbsolutePosition; moved = 0
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if inp == dragInp then
			local cur = Vector2.new(inp.Position.X, inp.Position.Y); local d = cur - startPos; moved = d.Magnitude
			local vp = Camera and Camera.ViewportSize or Vector2.new(1280,720)
			Bubble.Position = UDim2.fromOffset(math.clamp(startB.X+d.X+State.BubbleSize*0.5,32,vp.X-32), math.clamp(startB.Y+d.Y+State.BubbleSize*0.5,32,vp.Y-32))
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp == dragInp then
			dragInp = nil
			if moved < 10 then SetMenuOpen(not State.MenuOpen)
			else
				local vp = Camera and Camera.ViewportSize or Vector2.new(1280,720)
				State.BubbleX = math.clamp(Bubble.AbsolutePosition.X/math.max(1,vp.X),0.03,0.95)
				State.BubbleY = math.clamp(Bubble.AbsolutePosition.Y/math.max(1,vp.Y),0.05,0.95)
				SaveConfig()
			end
		end
	end)
end

-- Auto-follow respawn
Players.PlayerAdded:Connect(function(p) ShowToast("+ Joined: " .. p.DisplayName) end)
Players.PlayerRemoving:Connect(function(p) ShowToast("- Left: " .. p.DisplayName) end)
LocalPlayer.CharacterAdded:Connect(function()
	if State.Mode == "Spectate" and State.AutoFollowRespawn then task.wait(0.6); ApplySpectate() end
end)

-- Master Loop
local tLoop = 0
RunService.RenderStepped:Connect(function(dt)
	tLoop += dt
	if State.KenBurns and Main.Visible then
		BgImage.Position = UDim2.new(0.5 + math.sin(tLoop*0.25)*0.025, 0, 0.5 + math.cos(tLoop*0.2)*0.025, 0)
	end
	if Bubble.Visible and State.Animations then
		BubbleStroke.Transparency = 0.15 + 0.35 * (0.5 + 0.5 * math.sin(tLoop * 3))
	end
	FcHud.Visible = (State.Mode == "FreeCam" and not State.HudHidden)
	if FcHud.Visible then
		LeftPad.Position = State.SwapHands and UDim2.new(0.55,0,0.45,0) or UDim2.new(0,0,0.45,0)
		RightPad.Position = State.SwapHands and UDim2.new(0,16,0.55,0) or UDim2.new(0.55,0,0.55,0)
	end
	if State.Mode == "FreeCam" and Camera then
		local rot = CFrame.fromEulerAnglesYXZ(math.rad(State.Pitch), math.rad(State.Yaw), math.rad(State.Roll))
		if State.Orbit then
			local target = GetTargets()[State.SpectateIndex]
			local hrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				local ang = tLoop * State.OrbitSpeed
				State.CamPos = hrp.Position + Vector3.new(math.cos(ang)*State.OrbitRadius, 6, math.sin(ang)*State.OrbitRadius)
				Camera.CFrame = CFrame.lookAt(State.CamPos, hrp.Position)
				return
			end
		end
		local dir = (rot.LookVector * (-moveVec.Y)) + (rot.RightVector * moveVec.X) + (Vector3.yAxis * vertDir)
		if State.LockX then dir = Vector3.new(0, dir.Y, dir.Z) end
		if State.LockY then dir = Vector3.new(dir.X, 0, dir.Z) end
		if State.LockZ then dir = Vector3.new(dir.X, dir.Y, 0) end
		if dir.Magnitude > 0 then
			local spd = State.Speed * (boosting and State.SprintMult or 1) * (State.SlowMoDamping and 0.35 or 1)
			State.CamPos += dir.Unit * spd * dt
		end
		Camera.CameraType = Enum.CameraType.Scriptable
		Camera.CFrame = CFrame.lookAt(State.CamPos, State.CamPos + rot.LookVector) * CFrame.Angles(0,0,math.rad(State.Roll))
	end
	local ping = 0
	pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
	InfoLbl.Text = string.format("Players: %d | Ping: %dms | %s", #Players:GetPlayers(), ping, VERSION)
	DiagLbl.Text = string.format("Fallback:%s | Errs:%d\nLast:%s\nLog:%s", tostring(BgFallbackUsed), State.ErrorCount, State.LastError, State.ActivityLog[1] or "-")
end)

-- Boot
SwitchTab(State.TabMemory or "Cam")
local tw = TweenService:Create(BarFill, TweenInfo.new(1.2, Enum.EasingStyle.Quint), {Size = UDim2.new(1,0,1,0)})
tw:Play(); tw.Completed:Wait()
LoaderSub.Text = "DOOM IS ONLINE."; task.wait(0.2); Loader:Destroy()
Bubble.Visible = true; SetMenuOpen(true)
