--[[
	wishub FakeVR — server relay v1.0
	Place in ServerScriptService (or run through a server-side executor alongside the client script).
	Creates ReplicatedStorage.WishubFakeVR_Net and mirrors each player's FakeVR hands and laser
	for every client. Every payload is type-checked, rate-limited, and bounded.
]]

local RunService = game:GetService("RunService")
if not RunService:IsServer() then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MIN_INTERVAL = 0.045
local MAX_COORD = 100000
local MAX_LASER = 220
local IDLE_HIDE = 3
local SMOOTH = 18

local COL_ACCENT = Color3.fromRGB(143, 191, 255)
local COL_HAND = Color3.fromRGB(238, 243, 252)
local COL_GLOVE = Color3.fromRGB(24, 30, 52)

local net = ReplicatedStorage:FindFirstChild("WishubFakeVR_Net")
if not net then
	net = Instance.new("RemoteEvent")
	net.Name = "WishubFakeVR_Net"
	net.Parent = ReplicatedStorage
end

local folder = Workspace:FindFirstChild("WishubFakeVR_Clients")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "WishubFakeVR_Clients"
	folder.Parent = Workspace
end
for _, old in ipairs(folder:GetChildren()) do
	old:Destroy()
end

-- ---------------------------------------------------------------- geometry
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

local function buildHand(side, parent)
	local root = Instance.new("Folder")
	root.Name = side == "R" and "RightHand" or "LeftHand"
	root.Parent = parent

	local sign = side == "R" and 1 or -1
	local segments = {}

	local palm = newPart("Palm", Vector3.new(0.30, 0.19, 0.36), COL_HAND, Enum.Material.SmoothPlastic, root)
	table.insert(segments, { part = palm, kind = "static", A = CFrame.new(0, 0, -0.10) })

	local cuff = newPart("Cuff", Vector3.new(0.34, 0.15, 0.14), COL_GLOVE, Enum.Material.SmoothPlastic, root)
	table.insert(segments, { part = cuff, kind = "static", A = CFrame.new(0, 0, 0.15) })

	local ring = newPart("CuffRing", Vector3.new(0.36, 0.032, 0.032), COL_ACCENT, Enum.Material.Neon, root)
	table.insert(segments, { part = ring, kind = "static", A = CFrame.new(0, 0, 0.07) })

	local fingerX = { -0.105, -0.035, 0.035, 0.105 }
	local fingerLen = { 0.25, 0.29, 0.27, 0.21 }
	for i = 1, 4 do
		local x = fingerX[i] * sign
		local len = fingerLen[i]
		local finger = newPart("Finger" .. i, Vector3.new(0.058, 0.068, len), COL_HAND, Enum.Material.SmoothPlastic, root)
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

	local thumb = newPart("Thumb", Vector3.new(0.07, 0.07, 0.22), COL_HAND, Enum.Material.SmoothPlastic, root)
	table.insert(segments, {
		part = thumb,
		kind = side == "R" and "curl" or "relaxed",
		A = CFrame.new(-0.21 * sign, -0.02, -0.19) * CFrame.Angles(0, math.rad(-35) * sign, 0),
		B = CFrame.new(-0.20 * sign, -0.05, -0.16) * CFrame.Angles(0, math.rad(-35) * sign, math.rad(25) * sign),
		C = CFrame.new(-0.17 * sign, -0.09, -0.24) * CFrame.Angles(0, math.rad(15) * sign, math.rad(55) * sign),
	})

	return { segments = segments, side = side }
end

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

-- ---------------------------------------------------------------- state
local states = {}

local function addPlayer(player)
	if states[player] then
		return
	end
	local model = Instance.new("Model")
	model.Name = "FakeVR_" .. player.Name
	model.Parent = folder

	local beam = newPart("LaserBeam", Vector3.new(0.028, 0.028, 1), COL_ACCENT, Enum.Material.Neon, model)
	beam.Transparency = 1
	local tip = newPart("LaserTip", Vector3.new(0.16, 0.16, 0.16), COL_ACCENT, Enum.Material.Neon, model)
	tip.Shape = Enum.PartType.Ball
	tip.Transparency = 1

	states[player] = {
		model = model,
		rightRig = buildHand("R", model),
		leftRig = buildHand("L", model),
		beam = beam,
		tip = tip,
		hasData = false,
		visible = true,
		painted = nil,
		laser = false,
		hit = nil,
		curR = CFrame.new(),
		curL = CFrame.new(),
		targetR = CFrame.new(),
		targetL = CFrame.new(),
		aim = 0,
		targetAim = 0,
		last = 0,
		lastSeen = 0,
	}
end

local function removePlayer(player)
	local st = states[player]
	if st then
		st.model:Destroy()
		states[player] = nil
	end
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(removePlayer)
for _, p in ipairs(Players:GetPlayers()) do
	addPlayer(p)
end

-- ---------------------------------------------------------------- validation
local function finite(n)
	return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end

local function sanitizeCFrame(v)
	if typeof(v) ~= "CFrame" then
		return nil
	end
	local ok, comps = pcall(function()
		return { v:GetComponents() }
	end)
	if not ok or type(comps) ~= "table" then
		return nil
	end
	for i = 1, #comps do
		local n = comps[i]
		if not finite(n) or math.abs(n) > MAX_COORD then
			return nil
		end
	end
	return v
end

-- ---------------------------------------------------------------- network
net.OnServerEvent:Connect(function(player, kind, a, b, aim, laser, hit, visible)
	local st = states[player]
	if not st then
		return
	end
	if kind == "bye" then
		st.hasData = false
		st.laser = false
		st.lastSeen = 0
		return
	end
	if kind ~= "rig" then
		return
	end

	local now = os.clock()
	if now - st.last < MIN_INTERVAL then
		return
	end

	local r = sanitizeCFrame(a)
	local l = sanitizeCFrame(b)
	if not r or not l then
		return
	end

	st.last = now
	st.lastSeen = now
	st.targetR = r
	st.targetL = l
	if finite(aim) then
		st.targetAim = math.clamp(aim, 0, 1)
	end
	st.laser = laser == true
	if not st.hasData then
		st.hasData = true
		st.curR = r
		st.curL = l
		st.aim = st.targetAim
	end

	if typeof(hit) == "Vector3" then
		if finite(hit.X) and finite(hit.Y) and finite(hit.Z) and hit.Magnitude <= MAX_COORD then
			st.hit = hit
		end
	end
	st.visible = visible ~= false
end)

-- ---------------------------------------------------------------- replication loop
RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt or 0.016, 0.05)
	local alpha = 1 - math.exp(-SMOOTH * dt)
	local now = os.clock()

	for _, st in pairs(states) do
		local vis = st.hasData and st.visible and (now - st.lastSeen) < IDLE_HIDE

		if st.painted ~= vis then
			st.painted = vis
			local tr = vis and 0 or 1
			for _, seg in ipairs(st.rightRig.segments) do
				seg.part.Transparency = tr
			end
			for _, seg in ipairs(st.leftRig.segments) do
				seg.part.Transparency = tr
			end
		end

		if st.hasData then
			st.curR = st.curR:Lerp(st.targetR, alpha)
			st.curL = st.curL:Lerp(st.targetL, alpha)
			st.aim = st.aim + (st.targetAim - st.aim) * alpha

			if vis then
				applyRig(st.rightRig, st.curR, st.aim)
				applyRig(st.leftRig, st.curL, 0)

				if st.laser and st.hit then
					local origin = (st.curR * CFrame.new(0, 0.005, -0.56)).Position
					local delta = st.hit - origin
					local dist = delta.Magnitude
					if dist > 0.05 then
						local dir = delta.Unit
						local hitPos = st.hit
						if dist > MAX_LASER then
							dist = MAX_LASER
							hitPos = origin + dir * dist
						end
						st.beam.Transparency = 0.22
						st.beam.Size = Vector3.new(0.028, 0.028, dist)
						st.beam.CFrame = CFrame.lookAt(origin, hitPos) * CFrame.new(0, 0, -dist / 2)
						st.tip.Transparency = 0.05
						st.tip.Position = hitPos - dir * 0.03
					else
						st.beam.Transparency = 1
						st.tip.Transparency = 1
					end
				else
					st.beam.Transparency = 1
					st.tip.Transparency = 1
				end
			else
				st.beam.Transparency = 1
				st.tip.Transparency = 1
			end
		end
	end
end)
