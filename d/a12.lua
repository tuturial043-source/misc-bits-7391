-- RICK module: InitSpearEngine (auto-split)
local E = ...
local Camera = E.Camera or workspace.CurrentCamera
local CollectionService = E.CollectionService
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local ScreenGui = E.ScreenGui
local getKillerArchetype = E.getKillerArchetype
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
pcall(function() workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera or Camera end) end)
return function()
if Crown.VeilTrajectoryContainer and Crown.VeilTrajectoryContainer.Parent then
pcall(function()
Crown.VeilTrajectoryContainer:Destroy()
end)
end
if Crown.VeilTrailHolder and Crown.VeilTrailHolder.Parent then
pcall(function()
Crown.VeilTrailHolder:Destroy()
end)
end
if Crown.VeilFX and Crown.VeilFX.destroy then
pcall(Crown.VeilFX.destroy)
end
if Crown.VeilFOVCircle and Crown.VeilFOVCircle.Parent then
pcall(function()
Crown.VeilFOVCircle:Destroy()
end)
end
if Crown.VeilLaserFolder and Crown.VeilLaserFolder.Parent then
pcall(function()
Crown.VeilLaserFolder:Destroy()
end)
end
if Crown.VeilTargetQuadRemove then
pcall(Crown.VeilTargetQuadRemove)
end
if Crown._V32 and Crown._V32.boxClearAll then
pcall(Crown._V32.boxClearAll)
end
local ReplicatedStorage = ReplicatedStorage or game:GetService("ReplicatedStorage")
local CollectionService = CollectionService or game:GetService("CollectionService")
local NativeSpearMath = nil
local lastSpearMathAttempt = 0
local SpearConfig = {
Speed = 180.0,
Gravity = Vector3.new(0, -98.0999984741211, 0),
GravityY = 98.0999984741211,
SpawnOffset = 3.0,
MinChargeTime = 0.2,
FullChargeTime = 1.0,
SegmentsCount = 48,
StepDt = 0.052,
StripThickness = 0.09,
}
local SPEAR_WS_G_DEFAULT = 196.2
local spearDropRatio = nil
local function updateSpearPhysics()
local wsG = SPEAR_WS_G_DEFAULT
pcall(function()
local g = tonumber(workspace.Gravity)
if g and g > 0 then
wsG = g
end
end)
if spearDropRatio == nil then
spearDropRatio = math.clamp(SpearConfig.GravityY / SPEAR_WS_G_DEFAULT, 0.05, 1.5)
end
local pct, sOverride
pcall(function()
pct = tonumber(Crown.Settings and Crown.Settings["Veil_Spear Gravity %"])
sOverride = tonumber(Crown.Settings and Crown.Settings["Veil_Spear Speed"])
end)
if type(pct) == "number" and pct >= 1 then
spearDropRatio = math.clamp(pct, 1, 100) / 100
end
local y = wsG * spearDropRatio
SpearConfig.Gravity = Vector3.new(0, -y, 0)
SpearConfig.GravityY = y
if type(sOverride) == "number" and sOverride >= 60 then
SpearConfig.Speed = math.min(sOverride, 300)
end
return SpearConfig.Gravity, SpearConfig.GravityY
end
local pvViewDelay = nil
local function ensureNativeSpearMath()
if NativeSpearMath then
return NativeSpearMath
end
local now = os.clock()
if (now - lastSpearMathAttempt) < 1.0 then
return nil
end
lastSpearMathAttempt = now
local ok, mod = pcall(function()
local mods = ReplicatedStorage:FindFirstChild("Modules")
local killers = mods and mods:FindFirstChild("Killers")
local veil = killers and killers:FindFirstChild("Veil")
local spearMath = veil and veil:FindFirstChild("SpearMath")
if spearMath then
return require(spearMath)
end
return nil
end)
if ok and type(mod) == "table" then
NativeSpearMath = mod
if type(mod.Speed) == "number" and mod.Speed > 10 then
SpearConfig.Speed = mod.Speed
end
if typeof(mod.Gravity) == "Vector3" and math.abs(mod.Gravity.Y) > 1 then
SpearConfig.Gravity = mod.Gravity
SpearConfig.GravityY = math.abs(mod.Gravity.Y)
spearDropRatio = math.clamp(math.abs(mod.Gravity.Y) / SPEAR_WS_G_DEFAULT, 0.05, 1.5)
elseif type(mod.Gravity) == "number" and math.abs(mod.Gravity) > 1 then
SpearConfig.GravityY = math.abs(mod.Gravity)
SpearConfig.Gravity = Vector3.new(0, -SpearConfig.GravityY, 0)
spearDropRatio = math.clamp(math.abs(mod.Gravity) / SPEAR_WS_G_DEFAULT, 0.05, 1.5)
end
if type(mod.SpawnOffset) == "number" and mod.SpawnOffset >= 0 then
SpearConfig.SpawnOffset = mod.SpawnOffset
end
if type(mod.MinChargeTime) == "number" and mod.MinChargeTime > 0 then
SpearConfig.MinChargeTime = mod.MinChargeTime
end
local fullT = mod.FullChargeTime or mod.MaxChargeTime
if type(fullT) == "number" and fullT > SpearConfig.MinChargeTime then
SpearConfig.FullChargeTime = fullT
end
end
return NativeSpearMath
end
local HIT_BODY_PARTS =
{ "Head", "Torso", "UpperTorso", "LowerTorso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local AXES = { "X", "Y", "Z" }
local function testOBB(orig, dir, cf, size)
local v1 = cf:PointToObjectSpace(orig)
local v2 = cf:VectorToObjectSpace(dir)
local tMin = 0
local tMax = 1
for i = 1, 3 do
local axis = AXES[i]
local v3 = v1[axis]
local v4 = v2[axis]
local v5 = size[axis] * 0.5
if math.abs(v4) < 1e-08 then
if v3 < -v5 or v3 > v5 then
return nil
end
else
local v6 = (-v5 - v3) / v4
local v7 = (v5 - v3) / v4
if v7 < v6 then
local tmp = v7
v7 = v6
v6 = tmp
end
tMin = math.max(tMin, v6)
tMax = math.min(tMax, v7)
if tMax < tMin then
return nil
end
end
end
return tMin
end
local trajFolder = Instance.new("Folder")
trajFolder.Name = "Crown_Veil3D"
trajFolder.Parent = workspace
Crown.VeilTrajectoryContainer = trajFolder
local trailFolder = Instance.new("Folder")
trailFolder.Name = "Crown_VeilTrail"
trailFolder.Parent = workspace
Crown.VeilTrailHolder = trailFolder
local localSegments = table.create(SpearConfig.SegmentsCount)
for i = 1, SpearConfig.SegmentsCount do
local p = Instance.new("Part")
p.Name = "VeilBar_" .. i
p.Anchored = true
p.CanCollide = false
p.CanTouch = false
p.CanQuery = false
p.CastShadow = false
p.Material = Enum.Material.SmoothPlastic
p.Transparency = 1
p.Size = Vector3.new(SpearConfig.StripThickness, SpearConfig.StripThickness, 1)
p.CFrame = CFrame.new(0, -99999, 0)
p.Parent = trajFolder
localSegments[i] = p
end
local hitMarkerBall = Instance.new("Part")
hitMarkerBall.Name = "VeilHitMarker"
hitMarkerBall.Shape = Enum.PartType.Ball
hitMarkerBall.Size = Vector3.new(0.26, 0.26, 0.26)
hitMarkerBall.Anchored = true
hitMarkerBall.CanCollide = false
hitMarkerBall.CanTouch = false
hitMarkerBall.CanQuery = false
hitMarkerBall.CastShadow = false
hitMarkerBall.Material = Enum.Material.SmoothPlastic
hitMarkerBall.Transparency = 1
hitMarkerBall.CFrame = CFrame.new(0, -99999, 0)
hitMarkerBall.Parent = trajFolder
Crown.SetVeilTargetVisuals = nil
pcall(function()
local targetBox = Instance.new("BoxHandleAdornment")
targetBox.Name = "Crown_VeilTargetBox"
targetBox.Size = Vector3.new(2.5, 3.1, 2.5)
targetBox.Transparency = 0.45
targetBox.ZIndex = 2
targetBox.AlwaysOnTop = true
targetBox.Visible = false
targetBox.Parent = trajFolder
local quad = nil
local quadFill29 = nil
local drawingOK = false
pcall(function()
if type(Drawing) ~= "table" and type(Drawing) ~= "userdata" then
return
end
local testQ = Drawing.new("Quad")
if testQ then
pcall(function()
testQ:Remove()
end)
drawingOK = true
end
end)
Crown.VeilTargetQuadRemove = function()
if quad then
pcall(function()
quad:Remove()
end)
quad = nil
end
if quadFill29 then
pcall(function()
quadFill29:Remove()
end)
quadFill29 = nil
end
targetBox.Visible = false
targetBox.Adornee = nil
end
local function veilBoxCorners28(char)
local cam28 = workspace.CurrentCamera
if not cam28 then
return nil, nil
end
local okBB, cfBB, sizeBB = pcall(function()
local c28, s28 = char:GetBoundingBox()
return c28, s28
end)
if not okBB or not cfBB or not sizeBB then
local root27 = char:FindFirstChild("HumanoidRootPart")
or char:FindFirstChild("UpperTorso")
or char:FindFirstChild("Torso")
if not root27 then
return nil, nil
end
cfBB = root27.CFrame
sizeBB = Vector3.new(3, 6, 2)
end
local rootC28 = char:FindFirstChild("HumanoidRootPart")
or char:FindFirstChild("UpperTorso")
or char:FindFirstChild("Torso")
if not rootC28 then
return nil, nil
end
local rsp = cam28:WorldToViewportPoint(rootC28.Position)
if not (rsp.Z > 0) then
return nil, nil
end
local minX, minY, maxX, maxY = nil, nil, nil, nil
for i = 0, 7 do
local ox = (i % 2 == 0) and 1 or -1
local oy = (i % 4 < 2) and 1 or -1
local oz = (i < 4) and 1 or -1
local wp = cfBB * CFrame.new(ox * sizeBB.X * 0.5, oy * sizeBB.Y * 0.5, oz * sizeBB.Z * 0.5)
local sp = cam28:WorldToViewportPoint(wp.Position)
if sp.Z > 0 then
if not minX or sp.X < minX then
minX = sp.X
end
if not maxX or sp.X > maxX then
maxX = sp.X
end
if not minY or sp.Y < minY then
minY = sp.Y
end
if not maxY or sp.Y > maxY then
maxY = sp.Y
end
end
end
if not minX or not minY or not maxX or not maxY then
return nil, nil
end
return Vector2.new(minX, minY), Vector2.new(maxX, maxY)
end
local v34ApplyVeilVisuals = function(on, char, headPos, col, lblText)
if on and char and char.Parent then
local col25 = col or Color3.fromRGB(0, 255, 0)
local cam25 = workspace.CurrentCamera
if drawingOK and cam25 then
local tl, br = veilBoxCorners28(char)
if tl and br then
if not quad then
quad = Drawing.new("Quad")
quad.Thickness = 2
quad.Transparency = 1
quad.Filled = false
quad.Visible = false
end
if not quadFill29 then
quadFill29 = Drawing.new("Quad")
quadFill29.Thickness = 1
quadFill29.Transparency = 0.85
quadFill29.Filled = true
quadFill29.Visible = false
end
quadFill29.Color = col25
quadFill29.PointA = tl
quadFill29.PointB = Vector2.new(br.X, tl.Y)
quadFill29.PointC = br
quadFill29.PointD = Vector2.new(tl.X, br.Y)
quadFill29.Visible = true
quad.Color = col25
quad.PointA = tl
quad.PointB = Vector2.new(br.X, tl.Y)
quad.PointC = br
quad.PointD = Vector2.new(tl.X, br.Y)
quad.Visible = true
targetBox.Visible = false
targetBox.Adornee = nil
return
end
end
if quad then
quad.Visible = false
end
if quadFill29 then
quadFill29.Visible = false
end
local torso25 = char:FindFirstChild("HumanoidRootPart")
or char:FindFirstChild("UpperTorso")
or char:FindFirstChild("Torso")
if torso25 then
if targetBox.Adornee ~= torso25 then
targetBox.Adornee = torso25
end
local okExt, extSize = pcall(function()
return char:GetExtentsSize()
end)
if okExt and extSize and extSize.X > 0 then
targetBox.Size = Vector3.new(math.clamp(extSize.X, 2, 4.5), math.clamp(extSize.Y, 3, 6), math.clamp(extSize.Z, 2, 4.5))
else
targetBox.Size = Vector3.new(2.5, 3.1, 2.5)
end
if targetBox.Color3 ~= col25 then
targetBox.Color3 = col25
end
targetBox.Visible = true
end
else
if quad then
quad.Visible = false
end
if quadFill29 then
quadFill29.Visible = false
end
targetBox.Visible = false
targetBox.Adornee = nil
end
end
Crown._V34ApplyVeilVisuals = v34ApplyVeilVisuals
Crown.SetVeilTargetVisuals = function(on, char, headPos, col, lblText)
pcall(v34ApplyVeilVisuals, on, char, headPos, col, lblText)
end
end)
if not Crown.SetVeilTargetVisuals then
Crown.SetVeilTargetVisuals = function()
end
end
Crown.SetVeilTargetVisuals = function() end
Crown._V34ApplyVeilVisuals = function() end
pcall(function() if Crown.VeilTargetQuadRemove then Crown.VeilTargetQuadRemove() end end)
-- ===== VEIL TARGET FX v3 (FOV ring + BOX + LINE, tanpa crosshair) =====
-- Ring FOV, box, dan garis ke target terkunci. Ring merah = tidak ada target, "On-Target Color" = terkunci. Digambar dengan Frame/UIStroke (tanpa Drawing API).
-- Dipanggil per frame dari blok update Veil: Crown.VeilFX.update(char|nil, fovRadiusPx, showRing, showTarget)
do
local GREEN = Color3.fromRGB(40, 255, 110)
local RED = Color3.fromRGB(255, 45, 55)
local BOX_PARTS = {
"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftHand", "RightHand",
"LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg",
"Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart",
}
-- Elemen: RING FOV, BOX (isi + outline + sudut), dan LINE (garis dari tengah layar ke target).
-- Tidak ada crosshair / tick / diamond / dot / skeleton / label.
local VFX = {}
Crown.VeilFX = VFX
local gui, ring, ringStroke, ringGrad, tracer, boxFill, boxOutline
local corners = {}
local lockT, lastChar, lastT = 0, nil, os.clock()
local curCol = RED
local shownTarget, shownRing = false, false
local sbx, sby, shw, shh, sax, say = nil, nil, nil, nil, nil, nil

local function mk(className, parent, props)
local o = Instance.new(className)
for k, v in pairs(props or {}) do
o[k] = v
end
o.Parent = parent
return o
end
local function solid(parent, name, z)
return mk("Frame", parent, {
Name = name, AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
BackgroundColor3 = GREEN, Visible = false, ZIndex = z or 2,
})
end
local function setLine(f, p1, p2, th)
local d = p2 - p1
local len = d.Magnitude
if len < 1 then
f.Visible = false
return
end
f.Visible = true
f.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
f.Size = UDim2.fromOffset(len, th)
f.Rotation = math.deg(math.atan2(d.Y, d.X))
end

local function ensure()
if gui and gui.Parent then
return true
end
local par = ScreenGui and ScreenGui.Parent
if not par then
return false
end
pcall(function()
local old = par:FindFirstChild("Crown_VeilFX")
if old then
old:Destroy()
end
end)
gui = mk("ScreenGui", par, { Name = "Crown_VeilFX", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 14 })
ring = mk("Frame", gui, {
Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
})
mk("UICorner", ring, { CornerRadius = UDim.new(1, 0) })
ringStroke = mk("UIStroke", ring, { Color = RED, Thickness = 2.2, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
ringGrad = mk("UIGradient", ringStroke, {
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.25, 0.8),
NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(0.75, 0.8), NumberSequenceKeypoint.new(1, 0),
}),
})
boxFill = mk("Frame", gui, { Name = "BoxFill", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = GREEN, BackgroundTransparency = 0.9, BorderSizePixel = 0, Visible = false, ZIndex = 1 })
boxOutline = mk("Frame", gui, { Name = "BoxOutline", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 2 })
mk("UIStroke", boxOutline, { Color = GREEN, Thickness = 1, Transparency = 0.55 })
for i = 1, 8 do
corners[i] = solid(gui, "Corner" .. i, 3)
end
tracer = solid(gui, "Tracer", 2)
return true
end

local function hideTarget()
if not shownTarget then
return
end
shownTarget = false
if boxFill then boxFill.Visible = false end
if boxOutline then boxOutline.Visible = false end
for i = 1, #corners do corners[i].Visible = false end
if tracer then tracer.Visible = false end
end
local function hideRing()
if not shownRing then
return
end
shownRing = false
if ring then ring.Visible = false end
end
VFX.hide = function()
hideTarget()
hideRing()
end
VFX.destroy = function()
pcall(function()
if gui then
gui:Destroy()
end
end)
gui = nil
shownTarget, shownRing = false, false
sbx, sby, shw, shh, sax, say = nil, nil, nil, nil, nil, nil
end

-- fovR = radius FOV (px), showRing = tampilkan ring FOV, showTarget = tampilkan box + line.
VFX.update = function(char, fovR, showRing, showTarget)
if not ensure() then
return
end
local cam = workspace.CurrentCamera
if not cam then
return
end
local hasTarget = char ~= nil and char.Parent ~= nil
local now = os.clock()
local dt = math.clamp(now - lastT, 0, 0.1)
lastT = now
local col = (Crown._V34 and Crown._V34.cachedOnTargetColor) or GREEN
if typeof(col) ~= "Color3" then
col = GREEN
end
curCol = curCol:Lerp(hasTarget and col or RED, math.clamp(dt * 14, 0, 1))
local vp = cam.ViewportSize
local cx, cy = math.floor(vp.X * 0.5 + 0.5), math.floor(vp.Y * 0.5 + 0.5)

if showRing then
shownRing = true
local dia = math.floor((tonumber(fovR) or 140) * 2 + 0.5)
ring.Visible = true
ring.Position = UDim2.fromOffset(cx, cy)
ring.Size = UDim2.fromOffset(dia, dia)
ringStroke.Color = curCol
ringGrad.Rotation = (now * 90) % 360
else
hideRing()
end

if not (hasTarget and showTarget) then
if not hasTarget then
lastChar = nil
end
hideTarget()
return
end

local newLock = (char ~= lastChar)
if newLock then
lastChar = char
lockT = now
sbx, sby, shw, shh, sax, say = nil, nil, nil, nil, nil, nil
end
local ease = 1 - (1 - math.clamp((now - lockT) / 0.22, 0, 1)) ^ 3
local scale = 1.45 - 0.45 * ease

local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
if not hrp then
hideTarget()
return
end
local depth = (cam.CFrame.Position - hrp.Position).Magnitude
local pxPerStud = vp.Y / (2 * math.tan(math.rad(cam.FieldOfView) * 0.5) * math.max(depth, 1))
local minX, minY, maxX, maxY, n = 1e9, 1e9, -1e9, -1e9, 0
for _, nm in ipairs(BOX_PARTS) do
local p = char:FindFirstChild(nm)
if p and p:IsA("BasePart") then
local sp = cam:WorldToViewportPoint(p.Position)
if sp.Z > 0 then
n = n + 1
if sp.X < minX then minX = sp.X end
if sp.X > maxX then maxX = sp.X end
if sp.Y < minY then minY = sp.Y end
if sp.Y > maxY then maxY = sp.Y end
end
end
end
if n < 3 then
hideTarget()
return
end
local pad = 0.9 * pxPerStud
minX, maxX, minY, maxY = minX - pad, maxX + pad, minY - pad * 1.1, maxY + pad * 1.1
local w, h = math.max(maxX - minX, 24), math.max(maxY - minY, 36)
local tbx, tby = (minX + maxX) * 0.5, (minY + maxY) * 0.5

-- smoothing ringan supaya box tidak bergetar (snap saat target baru)
local k = 1 - math.exp(-dt * 32)
if sbx == nil then
sbx, sby, shw, shh = tbx, tby, w, h
else
sbx = sbx + (tbx - sbx) * k
sby = sby + (tby - sby) * k
shw = shw + (w - shw) * k
shh = shh + (h - shh) * k
end
local hw, hh = shw * 0.5 * scale, shh * 0.5 * scale
local bx, by = sbx, sby
shownTarget = true

boxFill.Visible = true
boxFill.BackgroundColor3 = col
boxFill.Position = UDim2.fromOffset(bx, by)
boxFill.Size = UDim2.fromOffset(hw * 2, hh * 2)
boxOutline.Visible = true
boxOutline.Position = boxFill.Position
boxOutline.Size = boxFill.Size
local os1 = boxOutline:FindFirstChildOfClass("UIStroke")
if os1 then os1.Color = col end

local cl = math.clamp(math.min(hw, hh) * 0.55, 8, 26)
local th = 2.5
local idx = 0
for sx = -1, 1, 2 do
for sy = -1, 1, 2 do
local px, py = bx + sx * hw, by + sy * hh
idx = idx + 1
local hF = corners[idx]
hF.Visible = true
hF.BackgroundColor3 = col
hF.Position = UDim2.fromOffset(px - sx * cl * 0.5, py)
hF.Size = UDim2.fromOffset(cl, th)
idx = idx + 1
local vF = corners[idx]
vF.Visible = true
vF.BackgroundColor3 = col
vF.Position = UDim2.fromOffset(px, py - sy * cl * 0.5)
vF.Size = UDim2.fromOffset(th, cl)
end
end

-- LINE: dari tengah layar ke titik bidik (torso) target
local aim = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or hrp
local asp = cam:WorldToViewportPoint(aim.Position)
if asp.Z > 0 then
if sax == nil then
sax, say = asp.X, asp.Y
else
sax = sax + (asp.X - sax) * k
say = say + (asp.Y - say) * k
end
tracer.BackgroundColor3 = col
tracer.BackgroundTransparency = 0.25
setLine(tracer, Vector2.new(cx, cy), Vector2.new(sax, say), 1.5)
else
tracer.Visible = false
end
end
end
-- ===== END VEIL TARGET FX =====
local fovFrame = Instance.new("Frame")
fovFrame.Name = "Veil_FOVCircle"
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.BackgroundTransparency = 1
fovFrame.BorderSizePixel = 0
fovFrame.ZIndex = 3
fovFrame.Visible = false
fovFrame.Parent = ScreenGui
Crown.VeilFOVCircle = fovFrame
local fovCorner = Instance.new("UICorner", fovFrame)
fovCorner.CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovFrame)
fovStroke.Thickness = 1.2
fovStroke.Color = Color3.fromRGB(255, 255, 255)
fovStroke.Transparency = 0.7
local localRayParams = RaycastParams.new()
localRayParams.FilterType = Enum.RaycastFilterType.Exclude
localRayParams.IgnoreWater = true
local cachedFilter = {}
local localPathPoints = table.create(SpearConfig.SegmentsCount + 1)
local activeTargets = {}
local SilentAimState = {
ActiveTarget = nil,
CalculatedLaunchDir = nil,
LaunchVelocity = nil,
TargetPart = nil,
PredictedHitPos = nil,
FlightTime = 0,
LastValidLaunchDir = nil,
LastValidTarget = nil,
LastValidTime = 0,
RecentThrowDir = nil,
RecentThrowTime = 0,
LockedChar = nil,
LockedAt = 0,
}
local ChargeState = {
IsCharging = false,
ChargeStartTime = 0,
CurrentChargeDuration = SpearConfig.FullChargeTime,
MaxChargeReached = false,
RemoteCharging = false,
RemoteChargeStartTime = 0,
LastChar = nil,
LastSpearSpawnClock = 0,
PendingResend = nil,
}
if not Crown._SpearSpawnWatcher then
Crown._SpearSpawnWatcher = true
pcall(function()
workspace.DescendantAdded:Connect(function(inst)
local nLow = string.lower(tostring(inst.Name))
if string.find(nLow, "spear", 1, true) or string.find(nLow, "harpoon", 1, true) then
local anc = inst.Parent
while anc and anc ~= workspace do
if anc:IsA("Camera") or Players:GetPlayerFromCharacter(anc) or anc.Name == "Crown_Veil3D" or anc.Name == "Crown_VeilTrail" then
return
end
anc = anc.Parent
end
ChargeState.LastSpearSpawnClock = os.clock()
end
end)
end)
end
local function hasVisibleBasePart(container)
if not container then
return false
end
if container:IsA("BasePart") then
return container.Transparency < 0.5
end
local mainPart = container:FindFirstChild("Spear") or container:FindFirstChild("SpearHandle")
if mainPart and mainPart:IsA("BasePart") and mainPart.Transparency < 0.5 then
return true
end
for _, desc in ipairs(container:GetDescendants()) do
if desc:IsA("BasePart") and desc.Transparency < 0.5 then
return true
end
end
return false
end
local function isVeilCharacterRaw(character)
if not character then
return false
end
if
character:FindFirstChild("Spear")
or character:GetAttribute("PierceWall") ~= nil
or character:GetAttribute("ThroughTheVeil") ~= nil
or character:GetAttribute("InVeil") ~= nil
or character:GetAttribute("Spears") ~= nil
or character:GetAttribute("spearmode") ~= nil
or character:GetAttribute("SpearMode") ~= nil
or character:GetAttribute("VeilSpearEquipped") ~= nil
then
return true
end
if typeof(getKillerArchetype) == "function" and getKillerArchetype(character) == "Veil" then
return true
end
local cam = workspace.CurrentCamera or Camera
local vm = cam
and (cam:FindFirstChild("VM") or cam:FindFirstChild("ViewModel") or cam:FindFirstChild("Viewmodel"))
if vm and (vm:FindFirstChild("Spear") or vm:FindFirstChild("Harpoon")) then
return true
end
return false
end
local function isSpearInHandRaw(character)
if not character then
return false
end
if ChargeState.IsCharging or ChargeState.RemoteCharging then
return true
end
if
character:GetAttribute("spearmode") == true
or character:GetAttribute("Spearmode") == true
or character:GetAttribute("SpearMode") == true
or character:GetAttribute("VeilSpearEquipped") == true
or character:GetAttribute("PierceWall") == true
or character:GetAttribute("ChargingSpear") == true
or character:GetAttribute("SpearCharging") == true
then
return true
end
local spearModel = character:FindFirstChild("Spear")
if spearModel and hasVisibleBasePart(spearModel) then
return true
end
local tool = character:FindFirstChildOfClass("Tool")
if tool then
local tLower = tool.Name:lower()
if string.find(tLower, "spear", 1, true) or string.find(tLower, "harpoon", 1, true) then
return true
end
end
local cam = workspace.CurrentCamera or Camera
local vm = cam
and (cam:FindFirstChild("VM") or cam:FindFirstChild("ViewModel") or cam:FindFirstChild("Viewmodel"))
if vm then
local vmSpear = vm:FindFirstChild("Spear") or vm:FindFirstChild("Harpoon")
if vmSpear and hasVisibleBasePart(vmSpear) then
return true
end
end
return false
end
Crown._V34 = Crown._V34 or {}
Crown._V34.envChar, Crown._V34.envAt, Crown._V34.envOk = nil, 0, true
Crown._V34.sihChar, Crown._V34.sihAt, Crown._V34.sihVal = nil, 0, false
Crown._V34.ivcChar, Crown._V34.ivcAt, Crown._V34.ivcVal = nil, 0, false
local ivcMemoChar, ivcMemoAt, ivcMemoVal = nil, 0, false
local function isVeilCharacter(character)
local nowM = os.clock()
if ivcMemoChar == character and (nowM - ivcMemoAt) < 0.1 then
return ivcMemoVal
end
ivcMemoChar, ivcMemoAt = character, nowM
ivcMemoVal = isVeilCharacterRaw(character)
return ivcMemoVal
end
local sihMemoChar, sihMemoAt, sihMemoVal = nil, 0, false
local function isSpearInHand(character)
if ChargeState.IsCharging or ChargeState.RemoteCharging then
return true
end
local nowM = os.clock()
if sihMemoChar == character and (nowM - sihMemoAt) < 0.1 then
return sihMemoVal
end
sihMemoChar, sihMemoAt = character, nowM
sihMemoVal = isSpearInHandRaw(character)
return sihMemoVal
end
local cachedEndAttack = nil
local function getLocalChargeData(char)
if not char then
return false, 0
end
local attrCharging = (char:GetAttribute("ChargingSpear") == true or char:GetAttribute("SpearCharging") == true)
local attrStart = tonumber(char:GetAttribute("ChargeStartTime") or char:GetAttribute("VeilChargeStart")) or 0
if attrCharging and attrStart > 0 then
return true, attrStart
end
local animScript = char:FindFirstChild("Animations")
if not animScript then
return false, 0
end
local cachedScriptOk = true
if cachedEndAttack and typeof(getfenv) == "function" then
if char ~= Crown._V34.envChar or os.clock() - Crown._V34.envAt >= 0.5 then
Crown._V34.envChar = char
Crown._V34.envAt = os.clock()
local okEnv, envTab = pcall(getfenv, cachedEndAttack)
Crown._V34.envOk = (okEnv and type(envTab) == "table" and envTab.script == animScript)
end
cachedScriptOk = Crown._V34.envOk
end
if not cachedEndAttack or not cachedScriptOk then
cachedEndAttack = nil
if typeof(getgc) == "function" then
pcall(function()
local gcCap42 = 0
for _, f in ipairs(getgc()) do
gcCap42 = gcCap42 + 1
if gcCap42 > 30000 then break end
if type(f) == "function" and (not islclosure or islclosure(f)) then
if
debug
and debug.info
and debug.info(f, "n") == "endAttack"
and getfenv(f).script == animScript
then
cachedEndAttack = f
break
end
end
end
end)
end
end
if cachedEndAttack and debug and debug.getupvalues then
local ok, uvs = pcall(debug.getupvalues, cachedEndAttack)
if ok and uvs then
local isCharging = (uvs[2] == true)
local chargeStart = tonumber(uvs[9]) or 0
return isCharging, chargeStart
end
end
return false, 0
end
local function updateChargeState(char)
if char ~= ChargeState.LastChar then
ChargeState.LastChar = char
ChargeState.IsCharging = false
ChargeState.RemoteCharging = false
ChargeState.ChargeStartTime = 0
ChargeState.RemoteChargeStartTime = 0
ChargeState.MaxChargeReached = false
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
end
local now = workspace:GetServerTimeNow()
local isChargingGame, chargeStartGame = getLocalChargeData(char)
local activeStart = 0
if isChargingGame and chargeStartGame > 0 then
activeStart = chargeStartGame
elseif ChargeState.RemoteCharging and ChargeState.RemoteChargeStartTime > 0 then
if (now - ChargeState.RemoteChargeStartTime) <= 8.0 then
activeStart = ChargeState.RemoteChargeStartTime
else
ChargeState.RemoteCharging = false
ChargeState.RemoteChargeStartTime = 0
end
end
if activeStart > 0 then
if not ChargeState.IsCharging or ChargeState.ChargeStartTime ~= activeStart then
ChargeState.IsCharging = true
ChargeState.ChargeStartTime = activeStart
ChargeState.CurrentChargeDuration = SpearConfig.MinChargeTime
ChargeState.MaxChargeReached = false
end
local elapsed = math.max(0, now - ChargeState.ChargeStartTime)
local rawCharge = math.clamp(elapsed, SpearConfig.MinChargeTime, SpearConfig.FullChargeTime)
if rawCharge > ChargeState.CurrentChargeDuration then
ChargeState.CurrentChargeDuration = rawCharge
end
if ChargeState.CurrentChargeDuration >= SpearConfig.FullChargeTime then
ChargeState.MaxChargeReached = true
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
end
else
if ChargeState.IsCharging then
ChargeState.IsCharging = false
ChargeState.ChargeStartTime = 0
ChargeState.MaxChargeReached = false
end
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
end
return ChargeState.IsCharging, ChargeState.CurrentChargeDuration
end
Crown.HRChargeGetter = function()
local cs = ChargeState
if cs.IsCharging and cs.ChargeStartTime and cs.ChargeStartTime > 0 then
local okD, dNow = pcall(function()
return workspace:GetServerTimeNow() - cs.ChargeStartTime
end)
if okD and dNow > 0 then
return math.min(dNow, SpearConfig.FullChargeTime)
end
end
if cs.ThrowSentClock and cs.ChargeStartAtThrow
and cs.ChargeStartAtThrow > 0
and (os.clock() - cs.ThrowSentClock) < 0.6 then
local okD, dNow = pcall(function()
return workspace:GetServerTimeNow() - cs.ChargeStartAtThrow
end)
if okD and dNow > 0 then
return math.min(dNow, SpearConfig.FullChargeTime)
end
end
return nil
end
local lastPvHookAttempt = 0
local function ensureProjectileViewDelay()
if pvViewDelay then
return
end
local now = os.clock()
if (now - lastPvHookAttempt) < 1.0 then
return
end
lastPvHookAttempt = now
pcall(function()
local mods = ReplicatedStorage:FindFirstChild("Modules")
local worldMods = mods and mods:FindFirstChild("World")
local pvMod = worldMods and worldMods:FindFirstChild("ProjectileVisualsClient")
if not pvMod then
return
end
local pv = require(pvMod)
if pv and type(pv.viewDelay) == "function" then
pvViewDelay = pv.viewDelay
end
end)
end
local lastTrailFx = 0
local function checkIsKiller(model)
if not model then
return false
end
if model:GetAttribute("Killer") == true or model:GetAttribute("IsKiller") == true then
return true
end
if CollectionService then
local ok, hasTag = pcall(function()
return CollectionService:HasTag(model, "Killer")
end)
if ok and hasTag then
return true
end
end
if typeof(model.HasTag) == "function" then
local ok, hasTag = pcall(model.HasTag, model, "Killer")
if ok and hasTag then
return true
end
end
return false
end
local function updateActiveTargets(myChar)
table.clear(activeTargets)
local players = Players:GetPlayers()
for _, p in ipairs(players) do
if p ~= LocalPlayer and p.Character and p.Character ~= myChar then
local c = p.Character
local isK = (typeof(isKiller) == "function" and isKiller(p)) or checkIsKiller(c)
local lobbySkip = false
pcall(function()
if Crown.IsLobbyTargetPlayer and Crown.IsLobbyTargetPlayer(p, c) then
lobbySkip = true
end
end)
local wantKiller = false
local wantSurv = not isK
if (wantKiller or wantSurv) and not lobbySkip and not c:GetAttribute("Knocked") and not c:GetAttribute("IsHooked") then
local hum = c:FindFirstChildOfClass("Humanoid")
local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
local head = c:FindFirstChild("Head")
if hum and hum.Health > 0 and root and head then
local parts = {}
for _, pName in ipairs(HIT_BODY_PARTS) do
local pt = c:FindFirstChild(pName)
if pt and pt:IsA("BasePart") and pt.Transparency < 1 then
table.insert(parts, pt)
end
end
if #parts > 0 then
table.insert(
activeTargets,
{
char = c,
root = root,
head = head,
rootPos = root.Position,
headPos = head.Position,
velocity = root.AssemblyLinearVelocity or root.Velocity or Vector3.new(),
parts = parts,
}
)
end
end
end
end
end
local survivorBots = {}
if CollectionService then
pcall(function()
survivorBots = CollectionService:GetTagged("SurvivorBot") or {}
end)
end
local botsAllowed = true
for _, bot in ipairs(survivorBots) do
if botsAllowed
and bot:IsA("Model")
and bot ~= myChar
and not bot:GetAttribute("Knocked")
and not bot:GetAttribute("IsHooked")
and not checkIsKiller(bot)
then
local hum = bot:FindFirstChildOfClass("Humanoid")
local root = bot:FindFirstChild("HumanoidRootPart") or bot:FindFirstChild("Torso")
local head = bot:FindFirstChild("Head")
if hum and hum.Health > 0 and root and head then
local parts = {}
for _, pName in ipairs(HIT_BODY_PARTS) do
local pt = bot:FindFirstChild(pName)
if pt and pt:IsA("BasePart") and pt.Transparency < 1 then
table.insert(parts, pt)
end
end
if #parts > 0 then
table.insert(
activeTargets,
{
char = bot,
root = root,
head = head,
rootPos = root.Position,
headPos = head.Position,
velocity = root.AssemblyLinearVelocity or root.Velocity or Vector3.new(),
parts = parts,
}
)
end
end
end
end
end
local velSamples = setmetatable({}, { __mode = "k" })
local VEL_CAP = 32.0
local YVEL_CLAMP = 14.0
local function recordVelSample(root)
if not root or not root.Parent then
return
end
local now = os.clock()
local buf = velSamples[root]
if not buf then
buf = {}
velSamples[root] = buf
end
buf[#buf + 1] = { t = now, p = root.Position }
while #buf > 2 and now - buf[1].t > 0.32 do
table.remove(buf, 1)
end
end
local function windowVel(buf, dt)
local last = buf[#buf]
local first = buf[1]
for i = #buf, 1, -1 do
if last.t - buf[i].t >= dt then
first = buf[i]
break
end
end
local span = last.t - first.t
if span < 0.04 then
return nil
end
return (last.p - first.p) / span
end
local function clampVelY(v)
return Vector3.new(v.X, math.clamp(v.Y, -YVEL_CLAMP, YVEL_CLAMP), v.Z)
end
Crown._NetPing = { rttMs = 90, at = 0 }
Crown.getNetRTTms = function()
local st = Crown._NetPing
local now = os.clock()
if now - st.at < 0.25 then
return st.rttMs
end
st.at = now
local ms = nil
local okS, valS = pcall(function()
local net = game:GetService("Stats"):FindFirstChild("Network")
local ssi = net and net:FindFirstChild("ServerStatsItem")
local item = ssi and ssi:FindFirstChild("Data Ping")
if item and item.GetValue then
return item:GetValue()
end
return nil
end)
if okS and type(valS) == "number" and valS > 0 then
ms = valS
else
local okP, valP = pcall(function()
local lp = Players.LocalPlayer
if lp and lp.GetNetworkPing then
return lp:GetNetworkPing()
end
return nil
end)
if okP and type(valP) == "number" and valP > 0 then
ms = valP * 2000
end
end
if ms then
ms = math.clamp(ms, 5, 1200)
st.rttMs = st.rttMs + (ms - st.rttMs) * 0.35
end
return st.rttMs
end
local function getLatencyDelay()
local rttMs = (Crown.getNetRTTms and Crown.getNetRTTms()) or 90
return math.clamp(rttMs / 2000, 0.015, 0.25)
end
local function estimateTargetVelocity(char, root)
local raw = root.AssemblyLinearVelocity or Vector3.new()
local rawFlat = Vector3.new(raw.X, 0, raw.Z)
local buf = velSamples[root]
if buf and #buf >= 4 then
local v030 = windowVel(buf, 0.30)
local v014 = windowVel(buf, 0.14)
local v010 = windowVel(buf, 0.10) or v014
if v030 and v014 and v010 then
local flat30 = Vector3.new(v030.X, 0, v030.Z)
local flat14 = Vector3.new(v014.X, 0, v014.Z)
local flat10 = Vector3.new(v010.X, 0, v010.Z)
local idleMove = false
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum then
pcall(function()
idleMove = hum.MoveDirection.Magnitude < 0.05
end)
end
local blended
if flat10.Magnitude < 1.2 and rawFlat.Magnitude < 2 then
blended = Vector3.new(0, 0, 0)
elseif idleMove and flat14.Magnitude < 4 and rawFlat.Magnitude < 4 then
blended = Vector3.new(0, 0, 0)
elseif flat14.Magnitude < flat30.Magnitude * 0.45 and rawFlat.Magnitude < flat30.Magnitude * 0.6 then
blended = (flat10 + raw) * 0.5
else
local dirAgree = 1
if flat30.Magnitude > 1 and flat14.Magnitude > 1 then
dirAgree = flat30.Unit:Dot(flat14.Unit)
end
if dirAgree < 0.5 and rawFlat.Magnitude > 1 and flat14.Unit:Dot(rawFlat.Unit) > 0.5 then
blended = (flat10 + raw) * 0.5
else
blended = v030 * 0.3 + v014 * 0.7
if rawFlat.Magnitude > 2 then
blended = blended * 0.6 + raw * 0.4
end
end
end
local airNow = false
if hum then
pcall(function()
local stNow = hum:GetState()
airNow = (stNow == Enum.HumanoidStateType.Freefall or stNow == Enum.HumanoidStateType.Jumping)
end)
end
if (not airNow) and math.abs(v014.Y) > 6 then
airNow = true
end
if airNow then
local vyNow = v014.Y
if math.abs(vyNow) < 1.5 then
vyNow = v030.Y
end
blended = Vector3.new(blended.X, math.clamp(vyNow, -YVEL_CLAMP, YVEL_CLAMP), blended.Z)
end
if blended.Magnitude > VEL_CAP then
blended = blended.Unit * VEL_CAP
end
return blended
end
end
if raw.Magnitude > VEL_CAP then
raw = raw.Unit * VEL_CAP
end
return raw
end
local function solveTrueBallisticAim(originPos, targetChar, targetRoot, chargeTime, forcedSpeed)
updateSpearPhysics()
local g = SpearConfig.GravityY
local gravity = SpearConfig.Gravity
local aimPart = (targetChar and targetChar:FindFirstChild("UpperTorso")) or targetRoot
local aimPoint = aimPart.Position + Vector3.new(0, -0.6, 0)
local effSpeed
if type(forcedSpeed) == "number" and forcedSpeed > 1 then
effSpeed = forcedSpeed
else
effSpeed = math.clamp((chargeTime or SpearConfig.FullChargeTime) * SpearConfig.Speed, 1, SpearConfig.Speed)
end
local w = getLatencyDelay()
local vel = clampVelY(estimateTargetVelocity(targetChar, targetRoot))
local point0 = aimPoint + vel * w
local t = math.max(0.04, (point0 - originPos).Magnitude / effSpeed)
local intercept = point0
for _ = 1, 5 do
local f = t + w
intercept = aimPoint + vel * f
local delta = intercept - originPos
local dxz = Vector3.new(delta.X, 0, delta.Z).Magnitude
local dy = delta.Y
local a = 0.25 * g * g
local b = dy * g - effSpeed * effSpeed
local c = dxz * dxz + dy * dy
local disc = b * b - 4 * a * c
if g < 0.001 then
t = math.max(0.04, delta.Magnitude / effSpeed)
elseif disc >= 0 then
local tSq = (-b - math.sqrt(disc)) / (2 * a)
if tSq > 0 then
t = math.sqrt(tSq)
else
t = math.max(0.04, delta.Magnitude / effSpeed)
end
else
t = math.max(0.04, delta.Magnitude / effSpeed)
break
end
end
local v0 = ((intercept - originPos) - 0.5 * gravity * t * t) / t
local dir = (v0.Magnitude > 0.001) and v0.Unit or nil
if not dir or dir.X ~= dir.X then
local line = intercept - originPos
if line.Magnitude > 0.001 then
dir = line.Unit
else
local cam = workspace.CurrentCamera
dir = (cam and cam.CFrame.LookVector) or Vector3.new(0, 0, -1)
end
end
return dir, dir * effSpeed, effSpeed, intercept, t
end
local function targetStillValid(t, myChar)
if not t or not t.char or not t.char.Parent then
return false
end
if t.char == myChar then
return false
end
local hum = t.char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then
return false
end
if t.char:GetAttribute("Knocked") or t.char:GetAttribute("IsHooked") then
return false
end
if not (t.root and t.root.Parent) then
return false
end
return true
end
local function refreshLockedTarget(t)
t.rootPos = t.root.Position
t.headPos = t.head and t.head.Parent and t.head.Position or t.root.Position
t.velocity = t.root.AssemblyLinearVelocity or t.root.Velocity or Vector3.new()
return t
end
local function maintainVeilLock(myChar)
local cur = SilentAimState.LockedChar
if cur and targetStillValid(cur, myChar) then
return refreshLockedTarget(cur)
end
SilentAimState.LockedChar = nil
local cam = workspace.CurrentCamera or Camera
if not cam then
return nil
end
local look = cam.CFrame.LookVector
local camPos = cam.CFrame.Position
local best, bestAng, bestDist = nil, nil, nil
for _, t in ipairs(activeTargets) do
local headPos = t.head and t.head.Position or t.rootPos
local to = headPos - camPos
local dist = to.Magnitude
if dist > 0.01 then
local ang = math.deg(math.acos(math.clamp(look:Dot(to / dist), -1, 1)))
if not bestAng or ang < bestAng - 1.0 or (ang <= bestAng + 1.0 and dist < bestDist) then
best, bestAng, bestDist = t, ang, dist
end
end
end
if best then
SilentAimState.LockedChar = best
SilentAimState.LockedAt = tick()
end
return best
end
local SPEAR_DIR_KEYS =
{ "Direction", "direction", "Dir", "dir", "LookVector", "lookVector", "lookVec", "LookVec", "AimDir", "aimDir" }
local SPEAR_VEL_KEYS = { "Velocity", "velocity", "Vel", "vel" }
local SPEAR_CF_KEYS = { "CFrame", "cframe" }
local veilHookInstalled = false
local function ensureVeilNamecallHook()
if veilHookInstalled or Crown._VeilHookInstalled then
return
end
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local veilRemotes = remotes and remotes:FindFirstChild("Killers") and remotes.Killers:FindFirstChild("Veil")
local Spearthrow = veilRemotes and veilRemotes:FindFirstChild("Spearthrow")
local SpearState = veilRemotes and veilRemotes:FindFirstChild("SpearState")
Crown._SpearthrowRemote = Spearthrow
Crown._SpearStateRemote = SpearState
local okHook = Crown._HookGuard(function(oldNamecall, self, ...)
local method = getnamecallmethod()
if (method ~= "FireServer" and method ~= "fireServer") or typeof(self) ~= "Instance" then
return oldNamecall(self, ...)
end
local rName = self.Name
if rName == "KingScourgeHit" then
if
isInActiveGameTeam(LocalPlayer)
and not isKiller(LocalPlayer)
and (Crown.Settings["Auto Skill Check_Enabled"] == true or Crown.Settings["Auto Skill Check Engine_Enabled"] == true)
and (Crown.Settings["Auto Skill Check_During Kings Scourge"] ~= false)
then
local args = { ... }
if args[2] == "fail" then
args[2] = "success"
end
return oldNamecall(self, (table.unpack or unpack)(args))
end
return oldNamecall(self, ...)
elseif self == SpearState or rName == "SpearState" then
local args = { ... }
local action = type(args[1]) == "string" and args[1]:lower() or nil
if action == "charge" or action == "start" then
ChargeState.ThrowSentClock = nil
local startTs = tonumber(args[3]) or tonumber(args[2]) or workspace:GetServerTimeNow()
ChargeState.RemoteCharging = true
ChargeState.RemoteChargeStartTime = startTs
ChargeState.IsCharging = true
ChargeState.ChargeStartTime = startTs
ChargeState.CurrentChargeDuration = SpearConfig.MinChargeTime
ChargeState.MaxChargeReached = false
elseif action == "cancel" or action == "stop" or action == "end" then
ChargeState.RemoteCharging = false
ChargeState.RemoteChargeStartTime = 0
ChargeState.IsCharging = false
ChargeState.ChargeStartTime = 0
ChargeState.MaxChargeReached = false
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
end
return oldNamecall(self, ...)
elseif self == Spearthrow or rName == "Spearthrow" then
local args = (table.pack or function(...)
return { n = select("#", ...), ... }
end)(...)
local okThrow = pcall(function()
local chargeNow = SpearConfig.FullChargeTime
pcall(function()
local okCharge, isChg, chargeDur = pcall(updateChargeState, LocalPlayer and LocalPlayer.Character)
if okCharge and isChg == true and type(chargeDur) == "number" and chargeDur > 0 then
chargeNow = chargeDur
end
end)
ChargeState.ThrowSentClock = os.clock()
ChargeState.ChargeStartAtThrow = ChargeState.ChargeStartTime
ChargeState.RemoteCharging = false
ChargeState.RemoteChargeStartTime = 0
ChargeState.IsCharging = false
ChargeState.ChargeStartTime = 0
ChargeState.MaxChargeReached = false
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
local silentActive = ((Crown.IsPremium == true)
and (Crown.Settings["Veil_Enabled"] == true)
and (isSettingActive("Veil", "Spear Silent Aim") == true)
and (isInActiveGameTeam(LocalPlayer) == true))
local throwOrigin = nil
if type(args[1]) == "table" and typeof(args[1].Origin) == "Vector3" then
throwOrigin = args[1].Origin
elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
throwOrigin = args[1]
end
if not throwOrigin then
local camNow = workspace.CurrentCamera or Camera
if camNow then
throwOrigin = camNow.CFrame.Position + camNow.CFrame.LookVector * SpearConfig.SpawnOffset
end
end
local trailDir, trailSpeed = nil, nil
if silentActive and SilentAimState.CalculatedLaunchDir then
trailDir = SilentAimState.CalculatedLaunchDir
local tv = SilentAimState.LaunchVelocity
trailSpeed = (tv and typeof(tv) == "Vector3") and tv.Magnitude or nil
end
if not trailDir then
local origDir = nil
if type(args[1]) == "table" then
local d = args[1].Direction or args[1].direction or args[1].Dir or args[1].dir
if typeof(d) == "Vector3" then
origDir = d
local vel = args[1].Velocity or args[1].velocity
if typeof(vel) == "Vector3" then
trailSpeed = vel.Magnitude
end
end
elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
origDir = args[2]
if typeof(args[3]) == "Vector3" then
trailSpeed = args[3].Magnitude
end
end
trailDir = origDir
end
if trailDir then
end
end)
if not okThrow then
Crown._SpearHookErrors = (Crown._SpearHookErrors or 0) + 1
end
if setnamecallmethod then
pcall(setnamecallmethod, "FireServer")
end
return oldNamecall(self, (table.unpack or unpack)(args, 1, args.n or #args))
end
return oldNamecall(self, ...)
end)
if okHook then
veilHookInstalled = true
Crown._VeilHookInstalled = true
end
end
local function getTrajColor()
local cv = Crown.Settings["Veil_Trajectory Color_Color"]
if typeof(cv) == "Color3" then
return cv
end
if type(cv) == "table" and #cv >= 3 then
return Color3.new(cv[1], cv[2], cv[3])
end
return Color3.fromRGB(215, 225, 235)
end
local function getOnTargetColor()
local cv = Crown.Settings["Veil_On-Target Color_Color"]
if typeof(cv) == "Color3" then
return cv
end
if type(cv) == "table" and #cv >= 3 then
return Color3.new(cv[1], cv[2], cv[3])
end
return Color3.fromRGB(0, 255, 0)
end
local hasRenderedVisuals = false
local function clearTrajectoryOnly()
if hasRenderedVisuals then
hasRenderedVisuals = false
for i = 1, SpearConfig.SegmentsCount do
localSegments[i].Transparency = 1
localSegments[i].CFrame = CFrame.new(0, -99999, 0)
end
hitMarkerBall.Transparency = 1
end
end
Crown._V32 = Crown._V32 or {}
Crown._V32.boxes = Crown._V32.boxes or {}
Crown._V32.lastPrune32 = 0
Crown._V32.MAX32 = 14
Crown._V32.COL_LOCK = Color3.fromRGB(255, 20, 20)
Crown._V32.PAL32 = {
[false] = {
core = Color3.fromRGB(255, 140, 0),
selCore = Color3.fromRGB(255, 110, 0),
hlFill = Color3.fromRGB(255, 140, 0),
hlEdge = Color3.fromRGB(255, 185, 70),
light = Color3.fromRGB(255, 150, 25),
selOuter = Color3.fromRGB(255, 175, 80),
},
[true] = {
core = Color3.fromRGB(255, 20, 20),
selCore = Color3.fromRGB(255, 0, 0),
hlFill = Color3.fromRGB(255, 0, 0),
hlEdge = Color3.fromRGB(255, 80, 80),
light = Color3.fromRGB(255, 30, 30),
selOuter = Color3.fromRGB(255, 90, 90),
},
}
Crown._V32.destroyBox32 = function(rec32)
if rec32.tw32 then
pcall(function()
rec32.tw32:Cancel()
end)
end
if rec32.core32 then
pcall(function()
rec32.core32:Destroy()
end)
end
if rec32.outer32 then
pcall(function()
rec32.outer32:Destroy()
end)
end
end
Crown._V32.boxClearAll = function()
for _, rec32 in pairs(Crown._V32.boxes) do
Crown._V32.destroyBox32(rec32)
end
Crown._V32.boxes = {}
end
Crown._V32.buildBox32 = function(char32, root32)
local core32 = Instance.new("Part")
core32.Name = "Crown_VeilBoxCore"
core32.Size = Vector3.new(0.8, 0.8, 0.8)
core32.CFrame = root32.CFrame
core32.Material = Enum.Material.Neon
core32.Transparency = 0.75
core32.CanCollide = false
core32.CanQuery = false
core32.CanTouch = false
core32.Massless = true
local weld32 = Instance.new("WeldConstraint")
weld32.Part0 = root32
weld32.Part1 = core32
weld32.Parent = core32
local selCore32 = Instance.new("SelectionBox")
selCore32.Adornee = core32
selCore32.LineThickness = 0.025
selCore32.SurfaceTransparency = 1
selCore32.Color3 = Crown._V32.PAL32[false].selCore
selCore32.Parent = core32
local hl32 = Instance.new("Highlight")
hl32.Adornee = core32
hl32.FillTransparency = 0.7
hl32.OutlineTransparency = 0
hl32.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl32.FillColor = Crown._V32.PAL32[false].hlFill
hl32.OutlineColor = Crown._V32.PAL32[false].hlEdge
hl32.Parent = core32
local light32 = Instance.new("PointLight")
light32.Range = 5
light32.Brightness = 1.5
light32.Color = Crown._V32.PAL32[false].light
light32.Enabled = false
light32.Parent = core32
local outer32 = Instance.new("Part")
outer32.Name = "Crown_VeilBoxOuter"
outer32.Size = Vector3.new(1.1, 1.1, 1.1)
outer32.CFrame = root32.CFrame * CFrame.Angles(0, math.rad(45), 0)
outer32.Transparency = 1
outer32.CanCollide = false
outer32.CanQuery = false
outer32.CanTouch = false
outer32.Massless = true
local weldO32 = Instance.new("WeldConstraint")
weldO32.Part0 = root32
weldO32.Part1 = outer32
weldO32.Parent = outer32
local selOuter32 = Instance.new("SelectionBox")
selOuter32.Adornee = outer32
selOuter32.LineThickness = 0.015
selOuter32.SurfaceTransparency = 1
selOuter32.Color3 = Crown._V32.PAL32[false].selOuter
selOuter32.Parent = outer32
core32.Parent = char32
outer32.Parent = char32
local ts32 = game:GetService("TweenService")
local tw32 = ts32:Create(outer32, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Size = Vector3.new(1.1 * 1.25, 1.1 * 1.25, 1.1 * 1.25)})
tw32:Play()
return { char32 = char32, core32 = core32, outer32 = outer32, hl32 = hl32, selCore32 = selCore32, selOuter32 = selOuter32, light32 = light32, tw32 = tw32, locked32 = nil }
end
Crown._V32.paintBox32 = function(rec32, want32)
if rec32.locked32 ~= want32 then
local pal32 = Crown._V32.PAL32[want32 == true]
pcall(function()
rec32.core32.Color = pal32.core
rec32.selCore32.Color3 = pal32.selCore
rec32.hl32.FillColor = pal32.hlFill
rec32.hl32.OutlineColor = pal32.hlEdge
rec32.light32.Color = pal32.light
rec32.light32.Enabled = (want32 == true)
rec32.selOuter32.Color3 = pal32.selOuter
end)
rec32.locked32 = want32
end
end
Crown._V32.ensureBox32 = function(char32, locked32)
if not char32 or not char32.Parent then
return
end
local humG32 = char32:FindFirstChildOfClass("Humanoid")
if (humG32 and humG32.Health <= 0)
or char32:GetAttribute("Knocked") == true
or char32:GetAttribute("IsHooked") == true then
return
end
local rec32 = Crown._V32.boxes[char32]
if not rec32 then
local n32 = 0
for _ in pairs(Crown._V32.boxes) do
n32 = n32 + 1
end
if n32 >= Crown._V32.MAX32 then
return
end
local root32 = char32:FindFirstChild("HumanoidRootPart")
or char32:FindFirstChild("UpperTorso")
or char32:FindFirstChild("Torso")
if not root32 then
return
end
local ok32, made32 = pcall(Crown._V32.buildBox32, char32, root32)
if not ok32 or not made32 then
return
end
rec32 = made32
Crown._V32.boxes[char32] = rec32
end
Crown._V32.paintBox32(rec32, locked32 == true)
end
Crown._V32.pruneBoxes32 = function()
local now32 = os.clock()
if now32 - Crown._V32.lastPrune32 < 0.25 then
return
end
Crown._V32.lastPrune32 = now32
for char32, rec32 in pairs(Crown._V32.boxes) do
local hidup32 = false
if char32 and char32.Parent then
local hum32 = char32:FindFirstChildOfClass("Humanoid")
local rootP32 = char32:FindFirstChild("HumanoidRootPart")
or char32:FindFirstChild("UpperTorso")
or char32:FindFirstChild("Torso")
hidup32 = (rootP32 ~= nil)
and (hum32 == nil or hum32.Health > 0)
and char32:GetAttribute("Knocked") ~= true
and char32:GetAttribute("IsHooked") ~= true
end
if not hidup32 then
Crown._V32.destroyBox32(rec32)
Crown._V32.boxes[char32] = nil
end
end
end
Crown._V32.drive = function(addNew32)
pcall(function()
local lockChar32 = nil
local at32 = SilentAimState.ActiveTarget
if at32 and at32.char and at32.char.Parent then
lockChar32 = at32.char
end
if addNew32 and activeTargets then
for _, t32 in ipairs(activeTargets) do
if t32 and t32.char and t32.char.Parent then
Crown._V32.ensureBox32(t32.char, t32.char == lockChar32)
end
end
end
for char32, rec32 in pairs(Crown._V32.boxes) do
Crown._V32.paintBox32(rec32, char32 == lockChar32)
end
Crown._V32.pruneBoxes32()
end)
end

local function clearVeilVisuals(resetTargetState)
if fovFrame.Visible then
fovFrame.Visible = false
end
Crown._V34.veilLaserHide()
Crown.SetVeilTargetVisuals(false)
pcall(Crown.VeilFX.hide)
clearTrajectoryOnly()
if resetTargetState then
SilentAimState.ActiveTarget = nil
SilentAimState.CalculatedLaunchDir = nil
SilentAimState.LaunchVelocity = nil
end
end
Crown._V34 = Crown._V34 or {}
Crown._V34.lastBridgeSync = 0
Crown._V34.lastPhysicsSync = 0
Crown._V34.lastColorSync = 0
Crown._V34.lastTargetScan = 0
Crown._V34.lastIAMSync = 0
Crown._V34.iamVal = false
Crown._V34.trajFlip = false
Crown._V34.fgx, Crown._V34.fgy, Crown._V34.fgd = -1, -1, -1
Crown._V34.cachedTrajColor = getTrajColor()
Crown._V34.cachedOnTargetColor = getOnTargetColor()
Crown._V34.syncHorizon = function()
pcall(function()
local eng = (getgenv and getgenv().HRSilentSpearV4) or nil
if not eng or eng.Dead then
return
end
local rttMsA = ((Crown.getNetRTTms and Crown.getNetRTTms()) or 90)
local rttSecA = math.clamp(rttMsA / 1000, 0.02, 0.6)
local distA, fdA = 60, 0.5
local tcA = eng.TargetChar
local hrA
if tcA and tcA.Parent then
hrA = tcA:FindFirstChild("HumanoidRootPart")
local chA = Players.LocalPlayer
local myA = chA and chA.Character and chA.Character:FindFirstChild("HumanoidRootPart")
if hrA and myA then
distA = (hrA.Position - myA.Position).Magnitude
fdA = math.clamp((distA - 40) / 40, 0, 1)
end
end
local spdA = tonumber(Crown.Settings["Veil_Spear Speed"]) or 0
spdA = (spdA > 0) and math.clamp(spdA, 60, 300) or 180
if spdA == 180 and NativeSpearMath and type(NativeSpearMath.Speed) == "number" and NativeSpearMath.Speed > 60 then
spdA = math.clamp(NativeSpearMath.Speed, 60, 180)
end
if spdA <= 180 then spdA = spdA - math.max(0, spdA - 170) * fdA end
local chgA = tonumber(ChargeState.CurrentChargeDuration) or SpearConfig.FullChargeTime
if chgA <= 0 or chgA > SpearConfig.FullChargeTime then
chgA = SpearConfig.FullChargeTime
end
if ChargeState.IsCharging ~= true then
chgA = SpearConfig.FullChargeTime
end
local spdEffA = math.clamp(chgA * spdA, 1, spdA)
local dampA = 1
local nowA = os.clock()
Crown._AutoLead = Crown._AutoLead or { char = nil, bx = 0, bz = 0, by = 0, bt = 0, d = 1 }
local stA = Crown._AutoLead
if hrA then
local okVA, rvA = pcall(function()
return hrA.AssemblyLinearVelocity
end)
if okVA and rvA then
local vxA, vzA = rvA.X, rvA.Z
local vyA = rvA.Y
if tcA ~= stA.char then
stA.char = tcA
stA.bx, stA.bz, stA.by, stA.bt, stA.d = vxA, vzA, vyA, nowA, 1
dampA = 1
else
local magNowA = math.sqrt(vxA * vxA + vzA * vzA)
local magOldA = math.sqrt(stA.bx * stA.bx + stA.bz * stA.bz)
if nowA - stA.bt >= 0.2 and math.max(magNowA, magOldA) > 4 then
local dotA = (vxA * stA.bx + vzA * stA.bz) / math.max(magNowA * magOldA, 0.001)
stA.d = 0.72 + 0.28 * math.clamp((dotA - 0.6) / 0.35, 0, 1)
local dvyA = math.abs(vyA - stA.by)
if dvyA > 6 then
stA.d = math.min(stA.d, 1 - 0.28 * math.clamp((dvyA - 6) / 10, 0, 1))
end
stA.bx, stA.bz, stA.by, stA.bt = vxA, vzA, vyA, nowA
end
dampA = stA.d
end
end
end
local oneWayA = math.clamp(rttMsA / 2000, 0.015, 0.25)
local flA = math.clamp(oneWayA * 0.5, 0, 0.25) + 0.03 + 0.13 * fdA
local tFA = math.clamp(distA / math.max(spdEffA, 1), 0.04, 2)
local dampFA = dampA
if tFA < 0.25 then
dampFA = math.max(dampA, 0.9)
end
local kOptA = (rttSecA + tFA * dampFA) / math.max(tFA + flA, 0.05)
local k1A = 0.85 + 0.65 * fdA
local psA = math.clamp(kOptA / k1A, 0.15, 3)
Crown._V34.HorizonHold = Crown._V34.HorizonHold or { char = nil, last = 1, hold = nil, at = 0 }
local hhA = Crown._V34.HorizonHold
local nowHH = os.clock()
if tcA ~= hhA.char then
hhA.hold = hhA.last
hhA.at = nowHH
hhA.char = tcA
end
local psOutA = psA
if hhA.hold and (nowHH - hhA.at) < 0.15 then
psOutA = hhA.hold
end
hhA.last = psOutA
local trimA = (tonumber(Crown.Settings["Veil_Lead Trim %"]) or 100) / 100
eng.PredictScale = psOutA * math.clamp(trimA, 0.5, 1.5)
end)
end
Crown._V34.syncBridge = function(inActiveMatch)
pcall(function()
local eng = (getgenv and getgenv().HRSilentSpearV4) or nil
if not eng or eng.Dead then
return
end
if not eng.HRCharge and Crown.HRChargeGetter then
eng.HRCharge = Crown.HRChargeGetter
end
local engOn = ((Crown.IsPremium == true)
and (Crown.Settings["Veil_Enabled"] == true)
and (isSettingActive("Veil", "Spear Silent Aim") == true)
and (inActiveMatch == true))
if eng.Enabled ~= engOn then
eng.Enabled = engOn
end
eng.ShowAimFOV = false
eng.Visuals = false
do
local pv = tostring(Crown.Settings["Veil_Target Priority"] or "Nearest")
if pv ~= "Crosshair" and pv ~= "Nearest" and pv ~= "Injured" and pv ~= "Healed" and pv ~= "Furthest" then
pv = "Nearest"
end
eng.Priority = pv
end
eng.Predict = true
Crown._V34.syncHorizon()
local fovNum = tonumber(Crown.Settings["Veil_Silent Aim FOV"]) or 140
eng.FOV = math.clamp(fovNum, 30, 600)
eng.Full360 = Crown.Settings["Veil_360 Aim"] == true
local spdNum = tonumber(Crown.Settings["Veil_Spear Speed"]) or 0
pcall(ensureNativeSpearMath)
local autoSpd = 180
if NativeSpearMath and type(NativeSpearMath.Speed) == "number" and NativeSpearMath.Speed > 60 then
autoSpd = math.clamp(NativeSpearMath.Speed, 60, 180)
end
eng.SpearSpeed = (spdNum and spdNum > 0) and math.clamp(spdNum, 60, 300) or autoSpd
eng.SpeedCap = 300
eng.SpeedOverride = (spdNum ~= nil and spdNum > 0)
local gravNum = tonumber(Crown.Settings["Veil_Spear Gravity %"]) or 0
if gravNum and gravNum > 0 then
eng.Drop = math.clamp(gravNum / 100, 0, 1)
else
pcall(ensureNativeSpearMath)
local wsGA = 196.2
pcall(function()
local gA = tonumber(workspace.Gravity)
if gA and gA > 0 then
wsGA = gA
end
end)
eng.Drop = math.clamp(SpearConfig.GravityY / wsGA, 0.05, 1.5)
end
end)
end
Crown._V34.runAntiStuck = function(char)
pcall(function()
local sentClock = ChargeState.ThrowSentClock
if type(sentClock) ~= "number" then
return
end
local sinceSend = os.clock() - sentClock
if sinceSend < 1.2 or sinceSend > 3 then
return
end
local nowClock = os.clock()
if ChargeState.LastRecoveryClock and (nowClock - ChargeState.LastRecoveryClock) < 4 then
return
end
local stuckCharging = updateChargeState(char)
if stuckCharging ~= true then
return
end
if
not ChargeState.ChargeStartAtThrow
or ChargeState.ChargeStartAtThrow <= 0
or ChargeState.ChargeStartTime ~= ChargeState.ChargeStartAtThrow
then
return
end
ChargeState.LastRecoveryClock = nowClock
ChargeState.ThrowSentClock = nil
local stRem = Crown._SpearStateRemote
if stRem and stRem.Parent then
pcall(function()
stRem.FireServer(stRem, "cancel")
end)
end
ChargeState.IsCharging = false
ChargeState.RemoteCharging = false
ChargeState.ChargeStartTime = 0
ChargeState.RemoteChargeStartTime = 0
ChargeState.MaxChargeReached = false
ChargeState.CurrentChargeDuration = SpearConfig.FullChargeTime
print("[RICK v1] Veil anti-stuck: stuck throw detected -> SpearState cancel sent, spear released")
end)
end
Crown._V34.refreshTargetPositions = function()
for i = #activeTargets, 1, -1 do
local t = activeTargets[i]
local rt, hd = t.root, t.head
if not rt or not rt.Parent or not hd or not hd.Parent or not t.char or not t.char.Parent then
table.remove(activeTargets, i)
else
t.rootPos = rt.Position
t.headPos = hd.Position
t.velocity = rt.AssemblyLinearVelocity or Vector3.new()
end
end
if #activeTargets > 1 then
local mode42 = tostring(Crown.Settings["Silent Aim_Spear Target Priority"] or "Nearest")
local now42 = os.clock()
if mode42 ~= "Nearest" and (now42 - (Crown._V34.lastSort42 or 0)) >= 0.1 then
Crown._V34.lastSort42 = now42
local mPos42 = nil
pcall(function()
local mc42 = LocalPlayer and LocalPlayer.Character
local mr42 = mc42 and mc42:FindFirstChild("HumanoidRootPart")
mPos42 = mr42 and mr42.Position or nil
end)
pcall(function()
table.sort(activeTargets, function(a, b)
local ha42, hb42
pcall(function() ha42 = a.char:FindFirstChildOfClass("Humanoid") end)
pcall(function() hb42 = b.char:FindFirstChildOfClass("Humanoid") end)
local hpa42 = (ha42 and ha42.Health) or 999
local hpb42 = (hb42 and hb42.Health) or 999
local da42, db42
if mPos42 then
local ra42 = a.rootPos or (a.root and a.root.Position)
local rb42 = b.rootPos or (b.root and b.root.Position)
if ra42 and rb42 then
da42 = (ra42 - mPos42).Magnitude
db42 = (rb42 - mPos42).Magnitude
end
end
if mode42 == "Injured" then
return hpa42 < hpb42
elseif mode42 == "Healed" then
return hpa42 > hpb42
elseif mode42 == "Furthest" then
if da42 then
return da42 > db42
end
return false
elseif mode42 == "FurthestInjured" then
local ia42 = (hpa42 < 50) and 0 or 1
local ib42 = (hpb42 < 50) and 0 or 1
if ia42 ~= ib42 then
return ia42 < ib42
end
if da42 then
return da42 > db42
end
return hpa42 < hpb42
end
return false
end)
end)
end
local stick42 = Crown._V34.stickTarget42
local nowS42 = os.clock()
if stick42 and stick42.entry and (nowS42 - (stick42.since or 0)) < 0.3 then
for i42, tt42 in ipairs(activeTargets) do
if tt42 == stick42.entry and i42 > 1 then
table.remove(activeTargets, i42)
table.insert(activeTargets, 1, tt42)
break
end
end
else
Crown._V34.stickTarget42 = { entry = activeTargets[1], since = nowS42 }
end
end
end
Crown._V34.findTargetEntry = function(engChar)
if typeof(engChar) ~= "Instance" or not engChar.Parent then
return nil
end
for _, t in ipairs(activeTargets) do
if t.char == engChar then
return t
end
end
local plr = Players:GetPlayerFromCharacter(engChar)
if not plr or plr == LocalPlayer then
return nil
end
local isK = (typeof(isKiller) == "function" and isKiller(plr)) or checkIsKiller(engChar)
if isK then
return nil
end
if Crown.IsLobbyTargetPlayer then
local okL, skipL = pcall(Crown.IsLobbyTargetPlayer, plr, engChar)
if okL and skipL then
return nil
end
end
if engChar:GetAttribute("Knocked") or engChar:GetAttribute("IsHooked") then
return nil
end
local hum = engChar:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then
return nil
end
local root = engChar:FindFirstChild("HumanoidRootPart") or engChar:FindFirstChild("Torso")
local head = engChar:FindFirstChild("Head")
if not root or not head then
return nil
end
local parts = {}
for _, pName in ipairs(HIT_BODY_PARTS) do
local pt = engChar:FindFirstChild(pName)
if pt and pt:IsA("BasePart") and pt.Transparency < 1 then
table.insert(parts, pt)
end
end
if #parts == 0 then
return nil
end
local entry = {
char = engChar,
root = root,
head = head,
rootPos = root.Position,
headPos = head.Position,
velocity = root.AssemblyLinearVelocity or Vector3.new(),
parts = parts,
}
table.insert(activeTargets, entry)
return entry
end
Crown._V34.fovGeom = function(cx, cy, diam)
if Crown._V34.fgx ~= cx or Crown._V34.fgy ~= cy or Crown._V34.fgd ~= diam then
Crown._V34.fgx, Crown._V34.fgy, Crown._V34.fgd = cx, cy, diam
fovFrame.Position = UDim2.new(0, cx, 0, cy)
fovFrame.Size = UDim2.new(0, diam, 0, diam)
end
end
Crown._V34.veilLaserEnsure = function()
local L = Crown._V34
if L.laserFolder and L.laserFolder.Parent then
return
end
pcall(function()
local folder = Instance.new("Folder")
folder.Name = "Crown_VeilAimLaser"
folder.Parent = workspace
local function mkLaserPart(nm)
local p = Instance.new("Part")
p.Name = nm
p.Anchored = true
p.CanCollide = false
p.CanTouch = false
p.CanQuery = false
p.Transparency = 1
p.Size = Vector3.new(0.05, 0.05, 0.05)
p.Parent = folder
local a = Instance.new("Attachment")
a.Parent = p
return p, a
end
local p0, a0 = mkLaserPart("Origin")
local p1, a1 = mkLaserPart("Target")
local beam = Instance.new("Beam")
beam.Name = "VeilAimBeam"
beam.Attachment0 = a0
beam.Attachment1 = a1
beam.FaceCamera = true
beam.LightEmission = 1
beam.LightInfluence = 0
beam.Width0 = 0.07
beam.Width1 = 0.035
beam.Color = ColorSequence.new(Crown._V34.cachedOnTargetColor or Color3.fromRGB(255, 55, 60))
beam.Transparency = NumberSequence.new(0.08)
beam.Enabled = false
beam.Parent = folder
Crown._V34.laserFolder = folder
Crown._V34.laserP0 = p0
Crown._V34.laserP1 = p1
Crown._V34.laserBeam = beam
Crown._V34.laserLastCol = Crown._V34.cachedOnTargetColor
Crown.VeilLaserFolder = folder
end)
end
Crown._V34.veilLaserHide = function()
local b = Crown._V34.laserBeam
if b and b.Enabled then
b.Enabled = false
end
end
local veilConn = RunService.RenderStepped:Connect(function(dtFrame)
if Crown._Unloaded or Crown._Teleporting then
return
end
local msaSpearActive = ((Crown.IsPremium == true) and (Crown.Settings["Veil_Enabled"] == true))
local mainEnabled = msaSpearActive
local char = LocalPlayer and LocalPlayer.Character
local nowV34m = os.clock()
if nowV34m - Crown._V34.sihAt >= 0.1 or Crown._V34.sihChar ~= char then
Crown._V34.sihChar, Crown._V34.sihAt = char, nowV34m
Crown._V34.sihVal = isSpearInHand(char)
end
local spearInHand = mainEnabled and Crown._V34.sihVal or false
if nowV34m - Crown._V34.ivcAt >= 0.1 or Crown._V34.ivcChar ~= char then
Crown._V34.ivcChar, Crown._V34.ivcAt = char, nowV34m
Crown._V34.ivcVal = isVeilCharacter(char)
end
local isVeilRole = mainEnabled and (isKiller(LocalPlayer) or spearInHand or Crown._V34.ivcVal) or false
if nowV34m - Crown._V34.lastIAMSync >= 0.25 then
Crown._V34.lastIAMSync = nowV34m
Crown._V34.iamVal = isInActiveGameTeam(LocalPlayer)
end
local inActiveMatch = Crown._V34.iamVal
if os.clock() - Crown._V34.lastBridgeSync >= 0.15 then
Crown._V34.lastBridgeSync = os.clock()
Crown._V34.syncBridge(inActiveMatch)
end
if not veilHookInstalled then
local autoSkillEnabled = (Crown.Settings["Auto Skill Check_Enabled"] == true)
or (Crown.Settings["Auto Skill Check Engine_Enabled"] == true)
if isVeilRole or (inActiveMatch and autoSkillEnabled and not isKiller(LocalPlayer)) then
ensureVeilNamecallHook()
end
end
if not mainEnabled then
clearVeilVisuals(true)
if Crown._V32 and Crown._V32.boxClearAll then
pcall(Crown._V32.boxClearAll)
end
return
end
if isVeilRole then
ensureNativeSpearMath()
if os.clock() - Crown._V34.lastPhysicsSync >= 0.25 then
Crown._V34.lastPhysicsSync = os.clock()
updateSpearPhysics()
end
ensureProjectileViewDelay()
end
local silentActive = msaSpearActive
and (isSettingActive("Veil", "Spear Silent Aim") == true)
local trajActive = false
local noclipActive = isSettingActive("Veil", "Noclip Trajectory") == true
local showFov = msaSpearActive
local fovRadius = (tonumber(Crown.Settings["Veil_Silent Aim FOV"]) or 140)
if os.clock() - Crown._V34.lastColorSync >= 0.25 then
Crown._V34.lastColorSync = os.clock()
Crown._V34.cachedTrajColor = getTrajColor()
Crown._V34.cachedOnTargetColor = getOnTargetColor()
local lb = Crown._V34.laserBeam
if lb and Crown._V34.laserLastCol ~= Crown._V34.cachedOnTargetColor then
Crown._V34.laserLastCol = Crown._V34.cachedOnTargetColor
lb.Color = ColorSequence.new(Crown._V34.cachedOnTargetColor)
end
end
local trajColor = Crown._V34.cachedTrajColor
local onTargetColor = Crown._V34.cachedOnTargetColor
local cam = workspace.CurrentCamera or Camera
Camera = cam
local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
local cx = math.floor(vp.X * 0.5)
local cy = math.floor(vp.Y * 0.5)
if not char or not spearInHand or not Camera then
clearVeilVisuals(true)
pcall(Crown._V32.drive, false)
if showFov and cam then
pcall(Crown.VeilFX.update, nil, fovRadius, true, false)
end
return
end
fovFrame.Visible = false
local nowV34t = os.clock()
if nowV34t - Crown._V34.lastTargetScan >= 0.1 then
Crown._V34.lastTargetScan = nowV34t
updateActiveTargets(char)
else
Crown._V34.refreshTargetPositions()
end
local okChg, _, chargeDuration = pcall(updateChargeState, char)
if not okChg or type(chargeDuration) ~= "number" or chargeDuration <= 0 then
chargeDuration = SpearConfig.FullChargeTime
end
Crown._V34.syncHorizon()
Crown._V34.runAntiStuck(char)
local currentSpeed = math.clamp(chargeDuration * SpearConfig.Speed, 1, SpearConfig.Speed)
local target = nil
if silentActive then
local engT = (getgenv and getgenv().HRSilentSpearV4) or nil
local engChar = engT and engT.TargetChar
if engChar and engChar.Parent then
for _, t in ipairs(activeTargets) do
if t.char == engChar then
target = t
break
end
end
if not target then
local okFT, ftT = pcall(Crown._V34.findTargetEntry, engChar)
if okFT and ftT then
target = ftT
end
end
end
if not target then
target = maintainVeilLock(char)
end
else
SilentAimState.LockedChar = nil
end
SilentAimState.ActiveTarget = target
pcall(Crown._V32.drive, true)

pcall(Crown.VeilFX.update, target and target.char or nil, fovRadius, showFov, Crown.Settings["Veil_Highlight Target"] ~= false)
if target and target.head then
local sp, onScreen = Camera:WorldToViewportPoint(target.head.Position)
if onScreen and sp.Z > 0 then
else
Crown._V34.veilLaserHide()
end
local camPos = Camera.CFrame.Position
if target.root and target.root.Parent then
recordVelSample(target.root)
end
local engS = (getgenv and getgenv().HRSilentSpearV4) or nil
local okAim, launchDir, launchVel, launchSpeed, leadPos, flightT
if engS and engS.SolveSpear and (engS.Dead ~= true) then
okAim, launchDir, launchVel, launchSpeed, leadPos =
pcall(engS.SolveSpear, target.char, camPos, chargeDuration, currentSpeed)
if okAim and launchDir and typeof(launchDir) ~= "Vector3" then
okAim = false
end
end
if not okAim or not (launchDir and typeof(launchDir) == "Vector3") then
local okFb, fDir, fVel, fSpd, fPos, fT =
pcall(solveTrueBallisticAim, camPos, target.char, target.root, chargeDuration)
okAim, launchDir, launchVel, launchSpeed, leadPos, flightT =
okFb, fDir, fVel, fSpd, fPos, fT
end
if okAim and launchDir and typeof(launchDir) == "Vector3" and launchDir.Magnitude > 0.01 then
SilentAimState.CalculatedLaunchDir = launchDir
SilentAimState.LaunchVelocity = launchVel
SilentAimState.PredictedHitPos = leadPos
SilentAimState.FlightTime = flightT
SilentAimState.LastValidLaunchDir = launchDir
SilentAimState.LastValidTarget = target
SilentAimState.LastValidTime = tick()
else
SilentAimState.CalculatedLaunchDir = nil
SilentAimState.LaunchVelocity = nil
SilentAimState.PredictedHitPos = nil
end
else
Crown._V34.veilLaserHide()
SilentAimState.CalculatedLaunchDir = nil
SilentAimState.LaunchVelocity = nil
SilentAimState.PredictedHitPos = nil
end
if not trajActive then
clearTrajectoryOnly()
return
end
Crown._V34.trajFlip = not Crown._V34.trajFlip
if not Crown._V34.trajFlip then
return
end
local camCF = Camera.CFrame
local silentDirNow = silentActive and SilentAimState.CalculatedLaunchDir or nil
local aimDirection = silentDirNow or camCF.LookVector
local origin = camCF.Position + aimDirection * SpearConfig.SpawnOffset
local velocity = (silentDirNow and SilentAimState.LaunchVelocity) or aimDirection * currentSpeed
local gravity = SpearConfig.Gravity
local dt = SpearConfig.StepDt
local count = SpearConfig.SegmentsCount
localPathPoints[1] = origin
for i = 1, count do
local t = i * dt
localPathPoints[i + 1] = origin + velocity * t + 0.5 * gravity * (t * t)
end
local hitConfirmed = (silentActive and target ~= nil)
local hitPosition = nil
local hitStepIndex = count
for step = 1, count do
local p1 = localPathPoints[step]
local p2 = localPathPoints[step + 1]
local dir = p2 - p1
local segLen = dir.Magnitude
if segLen > 0.0001 then
local uDir = dir / segLen
for _, tInfo in ipairs(activeTargets) do
local toRoot = tInfo.rootPos - p1
local proj = toRoot:Dot(uDir)
if proj >= -3 and proj <= segLen + 3 then
local closest = p1 + uDir * math.clamp(proj, 0, segLen)
local dist = (tInfo.rootPos - closest).Magnitude
if dist <= 8.5 then
local bestT = 1
local hitPart = nil
for _, part in ipairs(tInfo.parts) do
local tSlab = testOBB(p1, dir, part.CFrame, part.Size)
if tSlab and tSlab < bestT then
bestT = tSlab
hitPart = part
end
end
if hitPart then
hitConfirmed = true
hitPosition = p1 + dir * bestT
hitStepIndex = step
break
end
end
end
end
if hitConfirmed and hitPosition then
break
end
end
end
if not noclipActive and not hitPosition then
cachedFilter[1] = char
cachedFilter[2] = Camera
cachedFilter[3] = trajFolder
cachedFilter[4] = trailFolder
localRayParams.FilterDescendantsInstances = cachedFilter
for i = 1, count do
local p1 = localPathPoints[i]
local p2 = localPathPoints[i + 1]
local ray = workspace:Raycast(p1, p2 - p1, localRayParams)
if ray then
local inst = ray.Instance
if inst and inst.CanCollide and inst.Transparency < 0.95 then
hitPosition = ray.Position
hitStepIndex = i
break
end
end
end
end
hasRenderedVisuals = true
local activeColor = hitConfirmed and onTargetColor or trajColor
local activeTransparency = hitConfirmed and 0.32 or 0.45
for i = 1, count do
local p = localSegments[i]
if i <= hitStepIndex then
local p1 = localPathPoints[i]
local p2 = (i == hitStepIndex and hitPosition) or localPathPoints[i + 1]
if p2 then
local disp = p2 - p1
local segLen = disp.Magnitude
if segLen > 0.001 then
p.Size = Vector3.new(SpearConfig.StripThickness, SpearConfig.StripThickness, segLen)
p.CFrame = CFrame.lookAt(p1 + disp * 0.5, p2)
p.Color = activeColor
p.Transparency = activeTransparency
else
p.Transparency = 1
end
else
p.Transparency = 1
end
else
p.Transparency = 1
p.CFrame = CFrame.new(0, -99999, 0)
end
end
local markerPos = hitPosition or (noclipActive and localPathPoints[count + 1] or nil)
if markerPos then
hitMarkerBall.Position = markerPos
hitMarkerBall.Color = activeColor
hitMarkerBall.Size = hitConfirmed and Vector3.new(0.32, 0.32, 0.32) or Vector3.new(0.24, 0.24, 0.24)
hitMarkerBall.Transparency = activeTransparency
else
hitMarkerBall.Transparency = 1
end
end)
table.insert(Crown.Connections, veilConn)
end
