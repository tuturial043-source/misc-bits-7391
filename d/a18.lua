-- RICK module: InitTrajectories (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
return function()
local cureFolder = Instance.new("Folder")
cureFolder.Name = "Crown_CureTrajectory"
pcall(function()
cureFolder.Parent = workspace.Terrain
end)
Crown.CureTrajectoryContainer = cureFolder
local abyssFolder = Instance.new("Folder")
abyssFolder.Name = "Crown_AbyssalTrajectory"
pcall(function()
abyssFolder.Parent = workspace.Terrain
end)
Crown.AbyssalTrajectoryContainer = abyssFolder
local hiddenFolder = Instance.new("Folder")
hiddenFolder.Name = "Crown_HiddenTrajectory"
pcall(function()
hiddenFolder.Parent = workspace.Terrain
end)
Crown.HiddenTrajectoryContainer = hiddenFolder
local cachedCureChar = nil
local cachedAbyssChar = nil
local cachedHiddenChar = nil
local lastCharScan = 0
local function refreshKillerChars()
local cure, abyss, hidden = nil, nil, nil
for _, pl in ipairs(Players:GetPlayers()) do
local c = pl.Character
if c then
local morphed = c:GetAttribute("MorphedKiller")
if morphed == "Cure" or c:GetAttribute("Cure") == true or c:FindFirstChild("Flask") then
cure = c
elseif morphed == "Abysswalker" or c:GetAttribute("Abysswalker") == true then
abyss = c
elseif morphed == "TheHidden" or morphed == "Hidden" or c:GetAttribute("Hidden") == true then
hidden = c
end
end
end
if not cure or not abyss or not hidden then
for _, child in ipairs(workspace:GetChildren()) do
if child:IsA("Model") then
local morphed = child:GetAttribute("MorphedKiller")
if
not cure and (
morphed == "Cure"
or child:GetAttribute("Cure") == true
or child:FindFirstChild("Flask")
)
then
cure = child
elseif not abyss and (morphed == "Abysswalker" or child:GetAttribute("Abysswalker") == true) then
abyss = child
elseif
not hidden and (
morphed == "TheHidden"
or morphed == "Hidden"
or child:GetAttribute("Hidden") == true
)
then
hidden = child
end
end
end
end
cachedCureChar = cure
cachedAbyssChar = abyss
cachedHiddenChar = hidden
end
local function ensureKillerCharCache()
local now = tick()
local invalidated = (cachedCureChar and not cachedCureChar.Parent)
or (cachedAbyssChar and not cachedAbyssChar.Parent)
or (cachedHiddenChar and not cachedHiddenChar.Parent)
if invalidated or (now - lastCharScan) >= 1.5 then
lastCharScan = now
refreshKillerChars()
end
end
local function getCureCharacter()
ensureKillerCharCache()
return cachedCureChar
end
local function getAbysswalkerCharacter()
ensureKillerCharCache()
return cachedAbyssChar
end
local function getHiddenCharacter()
ensureKillerCharCache()
return cachedHiddenChar
end
local function parseColor3(val, fallback)
if typeof(val) == "Color3" then
return val
end
if type(val) == "table" and #val >= 3 then
local r = tonumber(val[1]) or 1
local g = tonumber(val[2]) or 1
local b = tonumber(val[3]) or 1
if r > 1 or g > 1 or b > 1 then
return Color3.fromRGB(r, g, b)
end
return Color3.new(r, g, b)
end
return fallback or Color3.fromRGB(255, 255, 255)
end
local cureSegments = {}
local cureMarker = nil
local FT = nil
local function clearBottleTrajectory()
for _, seg in ipairs(cureSegments) do
if seg and seg.Parent then
seg:Destroy()
end
end
table.clear(cureSegments)
if cureMarker and cureMarker.Parent then
cureMarker:Destroy()
cureMarker = nil
end
end
local function displayBottleTrajectory(points, color)
if not points or #points < 2 then
clearBottleTrajectory()
return
end
local numNeeded = #points - 1
for i = 1, numNeeded do
local seg = cureSegments[i]
if not seg or not seg.Parent then
seg = Instance.new("LineHandleAdornment")
seg.Name = "CureSeg_" .. i
seg.Adornee = workspace.Terrain
seg.Thickness = 3.5
seg.AlwaysOnTop = true
seg.ZIndex = 5
seg.Parent = cureFolder
cureSegments[i] = seg
end
local p1 = points[i]
local p2 = points[i + 1]
local dist = (p2 - p1).Magnitude
seg.Length = dist
seg.Color3 = color
seg.Visible = dist > 0.01
if dist > 0.01 then
seg.CFrame = CFrame.lookAt(p1, p2)
end
end
for i = numNeeded + 1, #cureSegments do
if cureSegments[i] and cureSegments[i].Parent then
cureSegments[i]:Destroy()
end
cureSegments[i] = nil
end
local lastPt = points[#points]
if not cureMarker or not cureMarker.Parent then
local marker = Instance.new("SphereHandleAdornment")
marker.Name = "CureImpactMarker"
marker.Adornee = workspace.Terrain
marker.Radius = 0.65
marker.AlwaysOnTop = true
marker.ZIndex = 6
marker.Parent = cureFolder
cureMarker = marker
end
cureMarker.CFrame = CFrame.new(lastPt)
cureMarker.Color3 = color
cureMarker.Visible = true
end
local function isCurePreparingFlask(char)
if not char or not char.Parent then
return false
end
local flask = char:FindFirstChild("Flask")
or (char:FindFirstChild("Weapon") and char.Weapon:FindFirstChild("Flask"))
if flask then
local main = flask:FindFirstChild("main")
or flask:FindFirstChild("FallbackFlask")
or flask.PrimaryPart
or flask:FindFirstChildWhichIsA("BasePart")
if main and main:IsA("BasePart") and main.Transparency < 0.5 then
return true
end
end
local hum = char:FindFirstChildOfClass("Humanoid")
local animInst = hum and hum:FindFirstChildOfClass("Animator")
if animInst then
for _, track in ipairs(animInst:GetPlayingAnimationTracks()) do
local animObj = track.Animation
local animId = animObj and animObj.AnimationId or ""
if
animId:find("121108316060822")
or animId:find("79390410596403")
or animId:find("99210996402874")
or animId:find("134502209203983")
or animId:find("112368965487482")
or animId:find("80719429000028")
then
return true
end
end
end
return false
end
local activeCloudAdorns = {}
local function registerFlaskZone(child)
if not child or not child.Parent then
return
end
if child.Name == "FlaskZone" and child:IsA("BasePart") and not activeCloudAdorns[child] then
local cloudEnabled = isSettingActive("The Cure", "Poison Cloud Hitbox") ~= false
local cloudCol = parseColor3(Crown.Settings["The Cure_Cloud Color_Color"], Color3.fromRGB(80, 220, 60))
local cloudTransp = (tonumber(Crown.Settings["The Cure_Cloud Transparency (%)"]) or 85) / 100
local radius = child:GetAttribute("HazardRadius") or (child.Size.X / 2)
if radius <= 0 then
radius = 12
end
local adorn = Instance.new("SphereHandleAdornment")
adorn.Name = "CloudVisual"
adorn.Adornee = child
adorn.Radius = radius
adorn.Color3 = cloudCol
adorn.Transparency = cloudTransp
adorn.AlwaysOnTop = true
adorn.ZIndex = 3
adorn.Visible = cloudEnabled
adorn.Parent = cureFolder
local conn
conn = child.AncestryChanged:Connect(function(_, parent)
if not parent then
if conn then
conn:Disconnect()
end
if adorn and adorn.Parent then
adorn:Destroy()
end
activeCloudAdorns[child] = nil
end
end)
activeCloudAdorns[child] = { adorn = adorn, conn = conn }
end
end
local fzChildAddedConn = workspace.ChildAdded:Connect(registerFlaskZone)
table.insert(Crown.Connections, fzChildAddedConn)
for _, child in ipairs(workspace:GetChildren()) do
if child.Name == "FlaskZone" then
registerFlaskZone(child)
end
end
local function updateCloudVisuals()
local cloudEnabled = isSettingActive("The Cure", "Poison Cloud Hitbox") ~= false
for fz, entry in pairs(activeCloudAdorns) do
if entry.adorn and entry.adorn.Parent then
if entry.adorn.Visible ~= cloudEnabled then
entry.adorn.Visible = cloudEnabled
end
end
end
end
local BURST_HEIGHT = 2.4
local BURST_WIDTH = 3.8
local activeAbyssalData = nil
local activeAbyssalPhase = "IDLE"
local abyssalActId = 0
local abyssalWindupConn = nil
local function getGroundOrigin(basePos, charFilter)
local rayParams = RaycastParams.new()
if charFilter then
rayParams.FilterDescendantsInstances = { charFilter }
end
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local rayStart = basePos + Vector3.new(0, 1.0, 0)
local floorHit = workspace:Raycast(rayStart, Vector3.new(0, -12.0, 0), rayParams)
local floorY = floorHit and floorHit.Position.Y or (basePos.Y - 4.0)
local centerY = floorY + (BURST_HEIGHT / 2)
return Vector3.new(basePos.X, centerY, basePos.Z)
end
local lanePool = { bars = {} }
local function clearAbyssalTrajectory()
if abyssalWindupConn then
abyssalWindupConn:Disconnect()
abyssalWindupConn = nil
end
for _, ch in ipairs(abyssFolder:GetChildren()) do
ch:Destroy()
end
lanePool = { bars = {} }
activeAbyssalData = nil
activeAbyssalPhase = "IDLE"
end
-- ===== ABYSSAL BURST: HAZARD CORRIDOR =====
-- Lajur selebar hitbox burst dengan arsir diagonal. Warna mengikuti fase (Windup Color / Lunge Color).
-- Kalau kita berdiri di dalam jalur, lajur lebih terang dan lebih pekat. Makin jauh makin pudar.
local LANE_SPACING = 3.5
local SQRT2 = 1.4142
local function mkLaneAdorn(name)
local box = Instance.new("BoxHandleAdornment")
box.Name = name
box.Adornee = workspace.Terrain
box.AlwaysOnTop = true
box.ZIndex = 2
box.Parent = abyssFolder
return box
end
local function localInLane(start, dir, range, margin)
local myChar = LocalPlayer.Character
local root = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso"))
if not root then
return false
end
local rel = Vector3.new(root.Position.X - start.X, 0, root.Position.Z - start.Z)
local along = rel:Dot(dir)
if along < -2 or along > range then
return false
end
return (rel - dir * along).Magnitude <= (BURST_WIDTH * 0.5 + margin)
end
-- fade: 1 = penuh, 0 = hilang (untuk fade-out setelah wave lewat)
local function drawAbyssalLane(data, color, fade)
if not data or not data.startPos or not data.dir then
clearAbyssalTrajectory()
return
end
local dir = data.dir.Unit
local range = data.range or 245.0
local start = Vector3.new(data.startPos.X, data.startPos.Y - BURST_HEIGHT / 2 + 0.1, data.startPos.Z)
local right = dir:Cross(Vector3.new(0, 1, 0))
local inPath = localInLane(start, dir, range, 1.0)
local col = inPath and color:Lerp(Color3.new(1, 1, 1), 0.2) or color
local function tr(base)
return 1 - (1 - base) * fade
end
local P = lanePool
local mid = start + dir * (range * 0.5)

if not P.fill then P.fill = mkLaneAdorn("LaneFill") end
P.fill.Size = Vector3.new(BURST_WIDTH, 0.05, range)
P.fill.CFrame = CFrame.lookAt(mid, mid + dir)
P.fill.Color3 = col
P.fill.Transparency = tr(inPath and 0.6 or 0.9)

local edgeW = inPath and 0.34 or 0.2
if not P.edgeL then P.edgeL = mkLaneAdorn("LaneEdgeL") end
if not P.edgeR then P.edgeR = mkLaneAdorn("LaneEdgeR") end
for i, e in ipairs({ P.edgeL, P.edgeR }) do
local off = right * ((i == 1 and -1 or 1) * BURST_WIDTH * 0.5)
e.Size = Vector3.new(edgeW, 0.12, range)
e.CFrame = CFrame.lookAt(mid + off, mid + off + dir)
e.Color3 = col
e.Transparency = tr(inPath and 0.05 or 0.2)
end

local n = math.floor(range / LANE_SPACING)
for i = 1, n do
local bar = P.bars[i]
if not bar then
bar = mkLaneAdorn("LaneBar" .. i)
bar.Size = Vector3.new(BURST_WIDTH * SQRT2, 0.06, 0.55)
P.bars[i] = bar
end
local d = (i - 0.5) * LANE_SPACING
local t = d / range
local pos = start + dir * d
bar.CFrame = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, math.rad(45), 0)
bar.Color3 = col
if inPath then
bar.Transparency = tr(0.08 + 0.55 * t)
else
bar.Transparency = tr(0.3 + 0.55 * t)
end
end

if not P.cap then P.cap = mkLaneAdorn("LaneCap") end
local endPos = start + dir * range
P.cap.Size = Vector3.new(BURST_WIDTH + 0.8, 0.14, 0.4)
P.cap.CFrame = CFrame.lookAt(endPos, endPos + dir)
P.cap.Color3 = col
P.cap.Transparency = tr(0.25)
end
local hiddenMarkPhase = "IDLE"
local hiddenMarkActId = 0
local lastHiddenMarkOrigin = nil
local lastHiddenMarkDir = nil
local function clearHiddenMarkTrajectory()
for _, ch in ipairs(hiddenFolder:GetChildren()) do
ch:Destroy()
end
hiddenMarkPhase = "IDLE"
end
local function drawHiddenMarkLine(startPos, dir, range, color)
local line = hiddenFolder:FindFirstChild("MarkLine")
if not line then
line = Instance.new("LineHandleAdornment")
line.Name = "MarkLine"
line.Adornee = workspace.Terrain
line.AlwaysOnTop = true
line.ZIndex = 5
line.Thickness = 3.5
line.Parent = hiddenFolder
end
line.Color3 = color
line.Length = range
line.CFrame = CFrame.lookAt(startPos, startPos + dir * range)
end
local function computeMarkRange(startPos, dir, charFilter)
local rayParams = RaycastParams.new()
if charFilter then
rayParams.FilterDescendantsInstances = { charFilter }
end
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true
local hit = workspace:Raycast(startPos, dir * 160.0, rayParams)
if hit then
return math.max(1.0, (hit.Position - startPos).Magnitude)
end
return 160.0
end
local lastAbyssWaveAt = 0
local lastAbyssWindupAt = 0
local abyssReleaseAt, abyssAimAt = 0, 0
local abyssInitFor = nil
local RELEASE_SHOW, RELEASE_FADE, AIM_TIMEOUT = 2.0, 0.8, 6.0
local trajRenderConn = RunService.RenderStepped:Connect(function()
local isCureActive = Crown.Settings["The Cure_Enabled"] == true
local isAbyssActive = Crown.Settings["Abysswalker_Enabled"] == true
local isHiddenActive = Crown.Settings["The Hidden_Enabled"] == true
if not isCureActive and not isAbyssActive and not isHiddenActive then
if wasTrajActive then
wasTrajActive = false
clearBottleTrajectory()
clearAbyssalTrajectory()
clearHiddenMarkTrajectory()
end
return
end
wasTrajActive = true
if isKiller(LocalPlayer) then
return
end
local bottleEnabled = isCureActive and (isSettingActive("The Cure", "Bottle Trajectory") ~= false)
local bottleCol = parseColor3(Crown.Settings["The Cure_Bottle Color_Color"], Color3.fromRGB(0, 255, 170))
if bottleEnabled then
local cureChar = getCureCharacter()
if cureChar and isCurePreparingFlask(cureChar) then
if not FT then
pcall(function()
FT = require(ReplicatedStorage.Modules.Killers.Cure.FlaskTrajectory)
end)
end
if FT then
local head = cureChar:FindFirstChild("Head") or cureChar:FindFirstChild("HumanoidRootPart")
local origin = cureChar:GetAttribute("CamPos")
or (head and head.Position)
or (cureChar.PrimaryPart and cureChar.PrimaryPart.Position + Vector3.new(0, 1.5, 0))
local lookVec = cureChar:GetAttribute("CamLook")
or (head and head.CFrame.LookVector)
or (cureChar.PrimaryPart and cureChar.PrimaryPart.CFrame.LookVector)
if origin and lookVec then
local ok, pathRes = pcall(function()
return FT.trace(origin, lookVec, function(p, d)
return FT.cast(workspace, p, d, { cureChar })
end)
end)
if ok and pathRes and type(pathRes.Points) == "table" and #pathRes.Points >= 2 then
displayBottleTrajectory(pathRes.Points, bottleCol)
end
end
end
else
if #cureSegments > 0 then
clearBottleTrajectory()
end
end
else
if #cureSegments > 0 then
clearBottleTrajectory()
end
end
updateCloudVisuals()
local abyssEnabled = (Crown.IsPremium == true)
and (isSettingActive("Abysswalker", "Abysswalker Trajectory") ~= false)
local windupCol = parseColor3(Crown.Settings["Abysswalker_Windup Color_Color"], Color3.fromRGB(255, 170, 0))
local lungeCol = parseColor3(Crown.Settings["Abysswalker_Lunge Color_Color"], Color3.fromRGB(255, 50, 50))
if abyssEnabled then
local abyssChar = getAbysswalkerCharacter()
if abyssChar and abyssChar.Parent then
local hrp = abyssChar:FindFirstChild("HumanoidRootPart")
local waveAt = abyssChar:GetAttribute("CorruptWaveAt")
local windupAt = abyssChar:GetAttribute("CorruptWindupAt")
if abyssInitFor ~= abyssChar then
-- nilai lama saat pertama melihat killer jangan dianggap skill baru
abyssInitFor = abyssChar
lastAbyssWaveAt = type(waveAt) == "number" and waveAt or 0
lastAbyssWindupAt = type(windupAt) == "number" and windupAt or 0
if activeAbyssalPhase ~= "IDLE" then
clearAbyssalTrajectory()
end
elseif type(waveAt) == "number" and waveAt > lastAbyssWaveAt then
lastAbyssWaveAt = waveAt
abyssalActId = abyssalActId + 1
activeAbyssalPhase = "RELEASED"
abyssReleaseAt = os.clock()
local sFrom = abyssChar:GetAttribute("CorruptWaveFrom")
if typeof(sFrom) ~= "Vector3" then
sFrom = (hrp and hrp.Position) or Vector3.new()
end
local sDir = abyssChar:GetAttribute("CorruptWaveDir")
if typeof(sDir) ~= "Vector3" then
sDir = (hrp and hrp.CFrame.LookVector) or Vector3.new(0, 0, -1)
end
local horizDir = Vector3.new(sDir.X, 0, sDir.Z)
horizDir = (horizDir.Magnitude > 0.001) and horizDir.Unit or Vector3.new(0, 0, -1)
activeAbyssalData = { startPos = getGroundOrigin(sFrom, abyssChar), dir = horizDir, range = 245.0 }
elseif type(windupAt) == "number" and windupAt > lastAbyssWindupAt then
lastAbyssWindupAt = windupAt
if activeAbyssalPhase ~= "RELEASED" then
activeAbyssalPhase = "AIMING"
abyssAimAt = os.clock()
abyssalActId = abyssalActId + 1
end
end
if activeAbyssalPhase == "AIMING" then
if hrp and (os.clock() - abyssAimAt) <= AIM_TIMEOUT then
local lookVec = abyssChar:GetAttribute("CamLook")
if typeof(lookVec) ~= "Vector3" then
lookVec = hrp.CFrame.LookVector
end
local horizDir = Vector3.new(lookVec.X, 0, lookVec.Z)
horizDir = (horizDir.Magnitude > 0.001) and horizDir.Unit or Vector3.new(0, 0, -1)
activeAbyssalData = { startPos = getGroundOrigin(hrp.Position, abyssChar), dir = horizDir, range = 245.0 }
drawAbyssalLane(activeAbyssalData, windupCol, 1)
else
clearAbyssalTrajectory()
end
elseif activeAbyssalPhase == "RELEASED" then
local el = os.clock() - abyssReleaseAt
if el > RELEASE_SHOW + RELEASE_FADE then
clearAbyssalTrajectory()
else
local fade = (el <= RELEASE_SHOW) and 1 or (1 - (el - RELEASE_SHOW) / RELEASE_FADE)
drawAbyssalLane(activeAbyssalData, lungeCol, fade)
end
end
elseif activeAbyssalPhase ~= "IDLE" then
clearAbyssalTrajectory()
end
else
if activeAbyssalPhase ~= "IDLE" then
clearAbyssalTrajectory()
end
end
local hiddenEnabled = isSettingActive("The Hidden", "Mark Trajectory") ~= false
local hiddenColor = parseColor3(Crown.Settings["The Hidden_Mark Color_Color"], Color3.fromRGB(255, 60, 60))
if hiddenEnabled then
local hChar = getHiddenCharacter()
if hChar then
local markAt = hChar:GetAttribute("MarkWindupAt")
local hrp = hChar:FindFirstChild("HumanoidRootPart")
if hrp then
local isPrep = hChar:GetAttribute("IsMarking") == true
or (type(markAt) == "number" and (workspace:GetServerTimeNow() - markAt) <= 3.0)
if isPrep then
local lookVec = hChar:GetAttribute("CamLook") or hrp.CFrame.LookVector
local horizDir = Vector3.new(lookVec.X, 0, lookVec.Z).Unit
local groundOrigin = getGroundOrigin(hrp.Position, hChar)
local range = computeMarkRange(groundOrigin, horizDir, hChar)
lastHiddenMarkOrigin = groundOrigin
lastHiddenMarkDir = horizDir
drawHiddenMarkLine(groundOrigin, horizDir, range, hiddenColor)
else
if hiddenFolder:FindFirstChild("MarkLine") and hiddenMarkPhase ~= "RELEASED" then
clearHiddenMarkTrajectory()
end
end
end
end
else
if hiddenFolder:FindFirstChild("MarkLine") then
clearHiddenMarkTrajectory()
end
end
end)
table.insert(Crown.Connections, trajRenderConn)
end
