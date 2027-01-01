local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.1)
	LocalPlayer = Players.LocalPlayer
end

-- ==========================================
-- 1. LOCK SETTINGS
-- ==========================================
local MIN_ZOOM = 0.5
local MAX_ZOOM = 120
local currentZoom = 18
local zoomLocked = true

-- ==========================================
-- 2. SAFE MOBILE UI CONTAINER
-- ==========================================
local function getUiContainer()
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		local okTest = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = coreGui
			f:Destroy()
		end)
		if okTest then
			return coreGui
		end
	end
	return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
end

local container = getUiContainer()
local oldGui = container:FindFirstChild("MobileZoomLockGui")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "MobileZoomLockGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = container

-- ==========================================
-- 3. ZOOM LOCK LOGIC
-- ==========================================
local function applyZoom(distance)
	if distance <= 0.75 then
		currentZoom = 0.5
	else
		currentZoom = math.clamp(math.floor(distance + 0.5), 1, MAX_ZOOM)
	end

	pcall(function()
		if zoomLocked then
			LocalPlayer.CameraMinZoomDistance = currentZoom
			LocalPlayer.CameraMaxZoomDistance = currentZoom
		else
			LocalPlayer.CameraMinZoomDistance = MIN_ZOOM
			LocalPlayer.CameraMaxZoomDistance = currentZoom
		end
	end)
end

-- ==========================================
-- 4. SMOOTH TWEEN HELPERS
-- ==========================================
local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function wireButtonAnim(btn, baseColor, pressColor)
	btn.AutoButtonColor = false
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = btn

	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			tween(scale, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.93 })
			if pressColor then
				tween(btn, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = pressColor })
			end
		end
	end)

	btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			tween(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			if baseColor then
				tween(btn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = baseColor })
			end
		end
	end)
end

-- ==========================================
-- 5. TOUCH DRAG (MULTI-TOUCH SAFE)
-- ==========================================
local function makeTouchDraggable(dragHandle, targetFrame, onTap)
	local activeTouch = nil
	local moved = false
	local dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and activeTouch == nil then
			activeTouch = input
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == activeTouch and input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
				targetFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input == activeTouch then
			activeTouch = nil
			if not moved and onTap then
				onTap()
			end
		end
	end)
end

-- ==========================================
-- 6. CLEAN LOCK-ONLY UI
-- ==========================================
local bubble = Instance.new("TextButton")
bubble.Name = "LockBubble"
bubble.Size = UDim2.new(0, 48, 0, 48)
bubble.Position = UDim2.new(0.03, 0, 0.28, 0)
bubble.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
bubble.BackgroundTransparency = 0.1
bubble.TextColor3 = Color3.fromRGB(90, 220, 255)
bubble.Font = Enum.Font.GothamBold
bubble.TextSize = 12
bubble.Text = "18m"
bubble.Parent = gui
Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)

local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Color = Color3.fromRGB(90, 220, 255)
bubbleStroke.Thickness = 1.6
bubbleStroke.Parent = bubble

local panel = Instance.new("Frame")
panel.Name = "LockPanel"
panel.Size = UDim2.new(0, 212, 0, 128)
panel.Position = UDim2.new(0.03, 58, 0.28, 0)
panel.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local panelScale = Instance.new("UIScale")
panelScale.Scale = 0.9
panelScale.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(58, 70, 90)
panelStroke.Thickness = 1.2
panelStroke.Parent = panel

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0.76, 0, 0, 28)
titleLabel.Position = UDim2.new(0.06, 0, 0, 4)
titleLabel.BackgroundTransparency = 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextColor3 = Color3.fromRGB(235, 242, 250)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.Text = "Zoom Lock"
titleLabel.Active = true
titleLabel.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(175, 48, 52)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.Text = "X"
closeBtn.Parent = panel
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)
wireButtonAnim(closeBtn, Color3.fromRGB(175, 48, 52), Color3.fromRGB(125, 30, 34))

local zoomLabel = Instance.new("TextLabel")
zoomLabel.Size = UDim2.new(0.88, 0, 0, 20)
zoomLabel.Position = UDim2.new(0.06, 0, 0, 34)
zoomLabel.BackgroundTransparency = 1
zoomLabel.TextXAlignment = Enum.TextXAlignment.Left
zoomLabel.TextColor3 = Color3.fromRGB(150, 215, 255)
zoomLabel.Font = Enum.Font.GothamSemibold
zoomLabel.TextSize = 11
zoomLabel.Text = "Distance: 18m"
zoomLabel.Parent = panel

local function makeBtn(text, x, y, w, h, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, w, 0, h)
	b.Position = UDim2.new(0, x, 0, y)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.Parent = panel
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	return b
end

local minusBtn = makeBtn("-5", 13, 60, 44, 30, Color3.fromRGB(36, 42, 56))
local plusBtn = makeBtn("+5", 63, 60, 44, 30, Color3.fromRGB(36, 42, 56))
local lockBtn = makeBtn("LOCKED", 113, 60, 86, 30, Color3.fromRGB(36, 148, 86))

wireButtonAnim(minusBtn, Color3.fromRGB(36, 42, 56), Color3.fromRGB(58, 68, 90))
wireButtonAnim(plusBtn, Color3.fromRGB(36, 42, 56), Color3.fromRGB(58, 68, 90))

local function refreshUI()
	applyZoom(currentZoom)
	bubble.Text = tostring(currentZoom) .. "m"
	zoomLabel.Text = string.format("Distance: %gm  •  %s", currentZoom, zoomLocked and "LOCKED" or "FREE")
	lockBtn.Text = zoomLocked and "LOCKED" or "FREE"

	local lockColor = zoomLocked and Color3.fromRGB(36, 148, 86) or Color3.fromRGB(88, 94, 110)
	local strokeColor = zoomLocked and Color3.fromRGB(90, 220, 255) or Color3.fromRGB(130, 140, 160)
	tween(lockBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = lockColor })
	tween(bubbleStroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = strokeColor })
end

local panelOpen = false
local function setPanelOpen(state)
	panelOpen = state
	if state then
		panel.Visible = true
		panel.BackgroundTransparency = 0.85
		panelScale.Scale = 0.88
		tween(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.12 })
		tween(panelScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	else
		tween(panel, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.95 })
		local t = tween(panelScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.88 })
		t.Completed:Connect(function()
			if not panelOpen then
				panel.Visible = false
			end
		end)
	end
end

minusBtn.MouseButton1Click:Connect(function()
	currentZoom = currentZoom - 5
	refreshUI()
end)

plusBtn.MouseButton1Click:Connect(function()
	currentZoom = currentZoom + 5
	refreshUI()
end)

lockBtn.MouseButton1Click:Connect(function()
	zoomLocked = not zoomLocked
	refreshUI()
end)

closeBtn.MouseButton1Click:Connect(function()
	setPanelOpen(false)
end)

makeTouchDraggable(bubble, bubble, function()
	setPanelOpen(not panelOpen)
end)
makeTouchDraggable(titleLabel, panel)

-- ==========================================
-- 7. POST-EXECUTE "I AM DOOM" INTRO
-- ==========================================
local function playDoomIntro()
	local banner = Instance.new("Frame")
	banner.Name = "DoomIntro"
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.new(0.5, 0, 0.44, 0)
	banner.Size = UDim2.new(0, 240, 0, 56)
	banner.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	banner.BackgroundTransparency = 1
	banner.BorderSizePixel = 0
	banner.ZIndex = 50
	banner.Parent = gui
	Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 70, 85)
	stroke.Thickness = 1.6
	stroke.Transparency = 1
	stroke.Parent = banner

	local scale = Instance.new("UIScale")
	scale.Scale = 0.72
	scale.Parent = banner

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "I AM DOOM"
	label.TextColor3 = Color3.fromRGB(255, 240, 242)
	label.TextTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 22
	label.ZIndex = 51
	label.Parent = banner

	tween(banner, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.08 })
	tween(stroke, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 0 })
	tween(label, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 })
	tween(scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 })

	task.delay(1.05, function()
		tween(banner, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.36, 0)
		})
		tween(stroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
		tween(label, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })
		local done = tween(scale, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.88 })
		done.Completed:Connect(function()
			banner:Destroy()
			setPanelOpen(true)
		end)
	end)
end

-- ==========================================
-- 8. LOW-OVERHEAD LOCK LOOP
-- ==========================================
refreshUI()
task.spawn(playDoomIntro)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed = elapsed + dt
	if elapsed >= 0.35 then
		elapsed = 0
		if zoomLocked then
			applyZoom(currentZoom)
		end
	end
end) 
