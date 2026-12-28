--[[
	wishub FakeVR v1.0
	VR-style viewmodel hands, laser pointer, and device tilt for PC and mobile.
	No headset required. Client-side only; nothing here replicates.

	Hotkeys (PC): R laser · V hands · G gyro · P panel
	Mobile: tap the W button, then tap anywhere in the world to fire the laser.
	Cleanup: _G.wishubFakeVR.destroy()
]]

if not game:GetService("RunService"):IsClient() then
	return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- optional multiplayer relay (wishub_fakevr_server.luau); absent = local-only visuals
local net = ReplicatedStorage:FindFirstChild("WishubFakeVR_Net")
if not net then
	task.spawn(function()
		local found = ReplicatedStorage:WaitForChild("WishubFakeVR_Net", 8)
		if found then
			net = found
		end
	end)
end

local CFG = {
	hands = true,
	laser = false,
	gyro = true,
	swayStrength = 0.35,
	handResponse = 16,
	laserRange = 160,
	accent = Color3.fromRGB(143, 191, 255),
	handColor = Color3.fromRGB(238, 243, 252),
	gloveColor = Color3.fromRGB(24, 30, 52),
	panel = Color3.fromRGB(19, 22, 38),
	stroke = Color3.fromRGB(48, 56, 86),
	textMain = Color3.fromRGB(244, 246, 252),
	textDim = Color3.fromRGB(142, 152, 184),
}

-- ---------------------------------------------------------------- filter enum
local filterType = Enum.RaycastFilterType.Exclude
do
	local ok = pcall(function()
		local probe = RaycastParams.new()
		probe.FilterType = Enum.RaycastFilterType.Exclude
	end)
	if not ok then
		filterType = Enum.RaycastFilterType.Blacklist
	end
end

-- ---------------------------------------------------------------- part factory
local function newPart(name, size, color, material, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- ---------------------------------------------------------------- hand rigs
local viewmodel = Instance.new("Folder")
viewmodel.Name = "WishubFakeVR_Viewmodel"
viewmodel.Parent = Workspace

local function buildHand(side)
	local root = Instance.new("Folder")
	root.Name = side == "R" and "RightHand" or "LeftHand"
	root.Parent = viewmodel

	local sign = side == "R" and 1 or -1
	local segments = {}

	local palm = newPart("Palm", Vector3.new(0.30, 0.19, 0.36), CFG.handColor, Enum.Material.SmoothPlastic, root)
	table.insert(segments, { part = palm, kind = "static", A = CFrame.new(0, 0, -0.10) })

	local cuff = newPart("Cuff", Vector3.new(0.34, 0.15, 0.14), CFG.gloveColor, Enum.Material.SmoothPlastic, root)
	table.insert(segments, { part = cuff, kind = "static", A = CFrame.new(0, 0, 0.15) })

	local ring = newPart("CuffRing", Vector3.new(0.36, 0.032, 0.032), CFG.accent, Enum.Material.Neon, root)
	table.insert(segments, { part = ring, kind = "static", A = CFrame.new(0, 0, 0.07) })

	local fingerX = { -0.105, -0.035, 0.035, 0.105 }
	local fingerLen = { 0.25, 0.29, 0.27, 0.21 }
	for i = 1, 4 do
		local x = fingerX[i] * sign
		local len = fingerLen[i]
		local finger = newPart("Finger" .. i, Vector3.new(0.058, 0.068, len), CFG.handColor, Enum.Material.SmoothPlastic, root)
		local extended = CFrame.new(x, 0.005, -0.28 - len / 2)
		local relaxed = CFrame.new(x, -0.02, -0.28 - len / 2) * CFrame.Angles(math.rad(-18), 0, 0)
		local curled = CFrame.new(x, -0.115, -0.305) * CFrame.Angles(math.rad(-78), 0, 0)
		table.insert(segments, {
			part = finger,
			kind = side == "R" and (i == 1 and "index" or "curl") or "relaxed",
			A = extended,
			B = relaxed,
			C = curled,
		})
	end

	local thumb = newPart("Thumb", Vector3.new(0.07, 0.07, 0.22), CFG.handColor, Enum.Material.SmoothPlastic, root)
	table.insert(segments, {
		part = thumb,
		kind = side == "R" and "curl" or "relaxed",
		A = CFrame.new(-0.21 * sign, -0.02, -0.19) * CFrame.Angles(0, math.rad(-35) * sign, 0),
		B = CFrame.new(-0.20 * sign, -0.05, -0.16) * CFrame.Angles(0, math.rad(-35) * sign, math.rad(25) * sign),
		C = CFrame.new(-0.17 * sign, -0.09, -0.24) * CFrame.Angles(0, math.rad(15) * sign, math.rad(55) * sign),
	})

	return { root = root, segments = segments, side = side }
end

local rightRig = buildHand("R")
local leftRig = buildHand("L")

local function applyRig(rig, rootCF, aim)
	for _, seg in ipairs(rig.segments) do
		local localCF
		if seg.kind == "static" then
			localCF = seg.A
		elseif seg.kind == "index" then
			localCF = seg.A:Lerp(seg.B, 1 - aim)
		elseif seg.kind == "curl" then
			localCF = seg.C:Lerp(seg.B, 1 - aim)
		else
			localCF = seg.B
		end
		seg.part.CFrame = rootCF * localCF
	end
end

local function setHandsVisible(on)
	CFG.hands = on and true or false
	for _, rig in ipairs({ rightRig, leftRig }) do
		for _, seg in ipairs(rig.segments) do
			seg.part.Transparency = CFG.hands and 0 or 1
		end
	end
end

-- ---------------------------------------------------------------- laser rig
local laserFolder = Instance.new("Folder")
laserFolder.Name = "WishubFakeVR_Laser"
laserFolder.Parent = Workspace

local beam = newPart("Beam", Vector3.new(0.028, 0.028, 1), CFG.accent, Enum.Material.Neon, laserFolder)
beam.Transparency = 1

local tip = newPart("Tip", Vector3.new(0.16, 0.16, 0.16), CFG.accent, Enum.Material.Neon, laserFolder)
tip.Shape = Enum.PartType.Ball
tip.Transparency = 1

-- hand placement in camera space
local rightBase = CFrame.new(0.50, -0.34, -1.45) * CFrame.Angles(math.rad(-5), math.rad(-7), math.rad(12))
local leftBase = CFrame.new(-0.50, -0.36, -1.42) * CFrame.Angles(math.rad(-4), math.rad(10), math.rad(-14))

-- ---------------------------------------------------------------- UI
local gui = Instance.new("ScreenGui")
gui.Name = "WishubFakeVR"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local fab = Instance.new("TextButton")
fab.Name = "Fab"
fab.AnchorPoint = Vector2.new(1, 0)
fab.Position = UDim2.new(1, -14, 0, 14)
fab.Size = UDim2.fromOffset(46, 46)
fab.BackgroundColor3 = CFG.gloveColor
fab.BorderSizePixel = 0
fab.Text = "W"
fab.Font = Enum.Font.GothamBold
fab.TextColor3 = CFG.accent
fab.TextSize = 22
fab.Parent = gui
local fabCorner = Instance.new("UICorner")
fabCorner.CornerRadius = UDim.new(0, 12)
fabCorner.Parent = fab
local fabStroke = Instance.new("UIStroke")
fabStroke.Color = CFG.accent
fabStroke.Thickness = 1.5
fabStroke.Transparency = 0.45
fabStroke.Parent = fab

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -14, 0, 68)
panel.Size = UDim2.fromOffset(238, 196)
panel.BackgroundColor3 = CFG.panel
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = CFG.stroke
panelStroke.Thickness = 1
panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 10)
title.Size = UDim2.new(1, -28, 0, 22)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = CFG.textMain
title.Text = "wishub FakeVR"
title.Parent = panel

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(14, 31)
status.Size = UDim2.new(1, -28, 0, 16)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = CFG.textDim
status.Text = "no headset · viewmodel hands"
status.Parent = panel

local toggles = {}

local function addToggle(y, label, get, set)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(14, y)
	row.Size = UDim2.new(1, -28, 0, 32)
	row.Parent = panel

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.new(1, -58, 1, 0)
	text.Font = Enum.Font.Gotham
	text.TextSize = 13
	text.TextColor3 = CFG.textMain
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Text = label
	text.Parent = row

	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = false
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, 0, 0.5, 0)
	btn.Size = UDim2.fromOffset(44, 22)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.Parent = row
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(1, 0)
	btnCorner.Parent = btn

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.BorderSizePixel = 0
	knob.Parent = btn
	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function render()
		local on = get()
		btn.BackgroundColor3 = on and CFG.accent or Color3.fromRGB(43, 50, 78)
		knob.BackgroundColor3 = on and Color3.fromRGB(10, 14, 26) or Color3.fromRGB(150, 160, 190)
		knob.Position = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0)
	end

	btn.Activated:Connect(function()
		set(not get())
		render()
	end)
	render()
	toggles[label] = render
end

local function getLaser()
	return CFG.laser
end
local function setLaser(v)
	CFG.laser = v and true or false
end
local function getHands()
	return CFG.hands
end
local function getGyro()
	return CFG.gyro
end

local function syncUI()
	for _, render in pairs(toggles) do
		render()
	end
end

addToggle(56, "VR Hands", getHands, function(v)
	setHandsVisible(v)
end)
addToggle(90, "Laser Pointer", getLaser, function(v)
	setLaser(v)
end)
addToggle(124, "Device Tilt (Gyro)", getGyro, function(v)
	CFG.gyro = v and true or false
end)

local hint = Instance.new("TextLabel")
hint.BackgroundTransparency = 1
hint.Position = UDim2.fromOffset(14, 166)
hint.Size = UDim2.new(1, -28, 0, 18)
hint.Font = Enum.Font.Gotham
hint.TextSize = 10
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.TextColor3 = CFG.textDim
hint.Text = "PC: R laser · V hands · G gyro · P panel"
hint.Parent = panel

local function togglePanel()
	panel.Visible = not panel.Visible
end

fab.Activated:Connect(togglePanel)

-- panel drag
local dragging = false
local dragStart, startPos
title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

-- ---------------------------------------------------------------- state + loop
local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

track(UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end))

local prevCam = nil
local sway = Vector2.new(0, 0)
local bobT = 0
local kick = 0
local aim = 0
local pulse = 0
local gyroTilt = Vector2.new(0, 0)
local prevDevice = nil
local rightCF = nil
local leftCF = nil
local lastHitPos = nil
local lastNet = 0

local function fire()
	if not CFG.laser then
		return
	end
	pulse = 1
	kick = 1
end

track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		fire()
	end
	local key = input.KeyCode
	if key == Enum.KeyCode.R then
		setLaser(not CFG.laser)
		syncUI()
	elseif key == Enum.KeyCode.V then
		setHandsVisible(not CFG.hands)
		syncUI()
	elseif key == Enum.KeyCode.G then
		CFG.gyro = not CFG.gyro
		syncUI()
	elseif key == Enum.KeyCode.P then
		togglePanel()
	end
end))

track(UserInputService.TouchTapInWorld:Connect(function(_, processed)
	if processed then
		return
	end
	fire()
end))

track(UserInputService.DeviceRotationChanged:Connect(function(rot)
	if not prevDevice then
		prevDevice = rot
		return
	end
	local rel = prevDevice:Inverse() * rot
	local rx, _, rz = rel:ToOrientation()
	gyroTilt = Vector2.new(math.clamp(gyroTilt.X + rx * 0.9, -0.7, 0.7), math.clamp(gyroTilt.Y + rz * 0.9, -0.7, 0.7))
	prevDevice = rot
end))

local renderConn = RunService.RenderStepped:Connect(function(dt)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	dt = math.min(dt or 0.016, 0.05)

	-- camera angular delta feeds the hand lag sway
	if prevCam then
		local rel = cam.CFrame:ToObjectSpace(prevCam)
		local rx, ry = rel:ToOrientation()
		if rx == rx and ry == ry then
			sway = Vector2.new(math.clamp(sway.X + rx * 1.4, -0.6, 0.6), math.clamp(sway.Y + ry * 1.4, -0.6, 0.6))
		end
	end
	prevCam = cam.CFrame
	sway = sway * math.max(0, 1 - dt * 7)

	-- walk bob
	local char = player.Character
	local speed = 0
	if char then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			local vel = hrp.AssemblyLinearVelocity
			speed = math.clamp(Vector3.new(vel.X, 0, vel.Z).Magnitude / 16, 0, 1.5)
		end
	end
	bobT = bobT + dt * (4 + speed * 8)
	local bobY = math.sin(bobT * 2) * 0.010 * speed
	local bobX = math.cos(bobT) * 0.008 * speed

	gyroTilt = gyroTilt * math.max(0, 1 - dt * 5)
	aim = aim + ((CFG.laser and 1 or 0) - aim) * math.min(1, dt * 12)
	kick = kick * math.max(0, 1 - dt * 9)
	pulse = pulse * math.max(0, 1 - dt * 5.5)

	local tilt = CFrame.Angles(gyroTilt.X * 0.35 * (CFG.gyro and 1 or 0), 0, gyroTilt.Y * 0.35 * (CFG.gyro and 1 or 0))
	local swayCF = CFrame.Angles(sway.X * CFG.swayStrength, sway.Y * CFG.swayStrength, 0) * CFrame.new(sway.Y * 0.10, -sway.X * 0.08, 0)
	local bobCF = CFrame.new(bobX, bobY, 0)
	local handRoot = cam.CFrame * tilt * bobCF * swayCF

	local kickCF = CFrame.new(0, 0.02 * kick, 0.10 * kick) * CFrame.Angles(math.rad(9) * kick, 0, 0)
	local targetR = handRoot * rightBase * kickCF
	local targetL = handRoot * leftBase

	if not rightCF then
		rightCF = targetR
		leftCF = targetL
	else
		local alpha = 1 - math.exp(-CFG.handResponse * dt)
		rightCF = rightCF:Lerp(targetR, alpha)
		leftCF = leftCF:Lerp(targetL, alpha)
	end

	applyRig(rightRig, rightCF, aim)
	applyRig(leftRig, leftCF, 0)

	-- laser
	if CFG.laser then
		local tipCF = rightCF * CFrame.new(0, 0.005, -0.56)
		local origin = tipCF.Position
		local dir = rightCF.LookVector
		local params = RaycastParams.new()
		params.FilterType = filterType
		local ignore = { viewmodel, laserFolder }
		if char then
			table.insert(ignore, char)
		end
		params.FilterDescendantsInstances = ignore
		local result = Workspace:Raycast(origin, dir * CFG.laserRange, params)
		local hitPos = result and result.Position or (origin + dir * CFG.laserRange)
		lastHitPos = hitPos
		local dist = (hitPos - origin).Magnitude
		if dist > 0.05 then
			beam.Transparency = 0.22
			beam.Size = Vector3.new(0.028, 0.028, dist)
			beam.CFrame = CFrame.lookAt(origin, hitPos) * CFrame.new(0, 0, -dist / 2)
			local tipSize = 0.16 + pulse * 0.22
			tip.Transparency = 0.05
			tip.Size = Vector3.new(tipSize, tipSize, tipSize)
			tip.Position = hitPos - dir * 0.03
		else
			beam.Transparency = 1
			tip.Transparency = 1
		end
	else
		beam.Transparency = 1
		tip.Transparency = 1
		lastHitPos = nil
	end

	-- mirror pose to the server relay for other players (throttled to 20 Hz)
	if net then
		local now = os.clock()
		if now - lastNet >= 0.05 then
			lastNet = now
			net:FireServer("rig", rightCF, leftCF, aim, CFG.laser == true, lastHitPos or Vector3.zero, CFG.hands == true)
		end
	end
end)
track(renderConn)

-- ---------------------------------------------------------------- API
local api = {}
function api.setLaser(v)
	setLaser(v)
	syncUI()
end
function api.setHands(v)
	setHandsVisible(v)
	syncUI()
end
function api.setGyro(v)
	CFG.gyro = v and true or false
	syncUI()
end
function api.destroy()
	if api._destroyed then
		return
	end
	api._destroyed = true
	if net then
		pcall(function()
			net:FireServer("bye")
		end)
	end
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	viewmodel:Destroy()
	laserFolder:Destroy()
	gui:Destroy()
	if _G.wishubFakeVR == api then
		_G.wishubFakeVR = nil
	end
	print("[wishub FakeVR] stopped")
end

_G.wishubFakeVR = api
