-- RICK module: InitTofSilentAim (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local isKiller = E.isKiller
local toastMsg = E.toastMsg
return function()
local tofEffects, tofOriginal = nil, nil
local hookTried = 0
local laserParts = nil
local tofWarnAt, tofWarned = nil, false
local fovGui, fovRing = nil, nil
local fovSmoothDeg, fovSmoothT = nil, 0
local fovNarrowSince = nil
local fovLastX, fovLastY, fovLastD = nil, nil, nil
local fovTried = 0

local function msaTofEnabled()
return Crown.Settings["Silent Aim_Enabled"] == true
and Crown.Settings["Silent Aim_TOF Silent Aim"] ~= false
end

local function ensureLaser()
if laserParts and laserParts.folder and laserParts.folder.Parent then
return
end
local folder = Instance.new("Folder")
folder.Name = "Crown_TofAimLaser"
folder.Parent = workspace
local function mkPart(nm)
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
local p0, a0 = mkPart("Origin")
local p1, a1 = mkPart("Target")
local beam = Instance.new("Beam")
beam.Name = "TofAimBeam"
beam.Attachment0 = a0
beam.Attachment1 = a1
beam.FaceCamera = true
beam.LightEmission = 1
beam.LightInfluence = 0
beam.Width0 = 0.07
beam.Width1 = 0.035
beam.Color = ColorSequence.new(Color3.fromRGB(85, 168, 247))
beam.Transparency = NumberSequence.new(0.08)
beam.Enabled = false
beam.Parent = folder
laserParts = { folder = folder, p0 = p0, p1 = p1, beam = beam, last = 0 }
end

local function showLaser(fromPos, toPos)
if Crown.Settings["Silent Aim_Show Laser"] ~= true then
return
end
pcall(ensureLaser)
if not laserParts then
return
end
laserParts.p0.Position = fromPos
laserParts.p1.Position = toPos
laserParts.last = os.clock()
laserParts.beam.Enabled = true
end

local function hideLaser()
if laserParts and laserParts.beam and laserParts.beam.Enabled then
laserParts.beam.Enabled = false
end
end

local tofMuzzlePart, tofMuzzleGun = nil, nil
local function getTofMuzzle(char)
local gun = char and char:FindFirstChild("Twist of Fate")
if gun and tofMuzzlePart and tofMuzzleGun == gun and tofMuzzlePart.Parent then
return tofMuzzlePart.Position
end
local arm = gun and gun:FindFirstChild("Right Arm")
if arm then
for _, m in ipairs(arm:GetChildren()) do
if m:IsA("Model") then
for _, nm in ipairs({ "SmokePart", "barrel" }) do
local p = m:FindFirstChild(nm, true)
if p and p:IsA("BasePart") then
tofMuzzlePart, tofMuzzleGun = p, gun
return p.Position
end
end
if m.PrimaryPart then
tofMuzzlePart, tofMuzzleGun = m.PrimaryPart, gun
return m.PrimaryPart.Position
end
end
end
end
local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
if hrp then
return (hrp.CFrame * CFrame.new(0.7, 1.373, -2.5)).Position
end
return nil
end

local function pickTargetPart(killerChar)
if not killerChar then
return nil
end
local up = killerChar:FindFirstChild("UpperTorso")
if up and up:IsA("BasePart") then
return up
end
local torso = killerChar:FindFirstChild("Torso")
if torso and torso:IsA("BasePart") then
return torso
end
return killerChar:FindFirstChild("HumanoidRootPart")
end

local function fovOk(targetPos)
if Crown.Settings["Silent Aim_TOF 360"] == true then
return true
end
local cam = workspace.CurrentCamera
if not cam then
return false
end
local toT = targetPos - cam.CFrame.Position
if toT.Magnitude < 0.1 then
return true
end
local fov = tonumber(Crown.Settings["Silent Aim_TOF FOV"]) or 120
local ok, ang = pcall(function()
return math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(toT.Unit), -1, 1)))
end)
if not ok then
return false
end
return ang <= fov / 2
end

local tofWallParams = RaycastParams.new()
tofWallParams.FilterType = Enum.RaycastFilterType.Exclude
tofWallParams.IgnoreWater = true
tofWallParams.FilterDescendantsInstances = {}
local tofWallListAt = 0
local function tofWallRefresh()
local now = os.clock()
if (now - tofWallListAt) < 0.5 then
return
end
tofWallListAt = now
local list = tofWallParams.FilterDescendantsInstances
table.clear(list)
for _, p in ipairs(Players:GetPlayers()) do
if p.Character then
list[#list + 1] = p.Character
end
end
tofWallParams.FilterDescendantsInstances = list
end
local function wallOk(fromPos, toPos)
if Crown.Settings["Silent Aim_TOF Wall Check"] == false then
return true
end
local ok, result = pcall(function()
tofWallRefresh()
local dir = toPos - fromPos
if dir.Magnitude < 0.1 then
return false
end
return workspace:Raycast(fromPos, dir, tofWallParams) == nil
end)
return ok and result == true
end

local velSmooth = setmetatable({}, { __mode = "k" })
local lockChar, lockAt = nil, 0
local function predictPos(killerChar, partPos)
if Crown.Settings["Silent Aim_TOF Predict"] == false then
return partPos
end
local hrp = killerChar:FindFirstChild("HumanoidRootPart")
if not hrp then
return partPos
end
local vel = hrp.AssemblyLinearVelocity
if vel.Magnitude > 80 then
return partPos
end
local now = os.clock()
local st = velSmooth[hrp]
if st and now - st.t < 0.3 then
vel = st.v:Lerp(vel, 1 - math.exp(-(now - st.t) / 0.08))
end
velSmooth[hrp] = { v = vel, t = now }
if vel.Magnitude < 1 then
return partPos
end
local ping = 0
pcall(function()
ping = math.clamp(LocalPlayer:GetNetworkPing(), 0, 0.2)
end)
local cam = workspace.CurrentCamera
local fromPos = cam and cam.CFrame.Position or partPos
local t = (partPos - fromPos).Magnitude / 800 + ping
local lead = Vector3.new(vel.X, vel.Y * 0.35, vel.Z) * t
if lead.Magnitude > 8 then
lead = lead.Unit * 8
end
return partPos + lead
end
-- anti putus-putus: target yang baru saja valid ditahan 0.25 dtk
local function aimAllowed(kChar, fromPos, aimPos)
if fovOk(aimPos) and wallOk(fromPos, aimPos) then
lockChar, lockAt = kChar, os.clock()
return true
end
return kChar == lockChar and (os.clock() - lockAt) < 0.25
end
local function findBestKiller(refPos)
local best, bestD = nil, math.huge
pcall(function()
local function killerLobby(kc)
local kp = Players:GetPlayerFromCharacter(kc)
if kp and Crown.IsLobbyTargetPlayer then
local okL, lb = pcall(Crown.IsLobbyTargetPlayer, kp, kc)
if okL and lb == true then
return true
end
end
return false
end
local killers = Crown.GetCachedKillers and Crown.GetCachedKillers() or {}
for _, k in ipairs(killers) do
if not killerLobby(k) then
local part = pickTargetPart(k)
if part and k:FindFirstChildOfClass("Humanoid")
and k:FindFirstChildOfClass("Humanoid").Health > 0 then
local d = (part.Position - refPos).Magnitude
if d < bestD then
best, bestD = k, d
end
end
end
end
if not best then
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LocalPlayer and pl.Character and not killerLobby(pl.Character) then
local c = pl.Character
if c:FindFirstChild("Lookscriptkiller", true) then
local part = pickTargetPart(c)
local hum = c:FindFirstChildOfClass("Humanoid")
if part and hum and hum.Health > 0 then
local d = (part.Position - refPos).Magnitude
if d < bestD then
best, bestD = c, d
end
end
end
end
end
end
end)
return best
end
local function findBestSurvivor(refPos)
local best, bestD = nil, math.huge
pcall(function()
for _, pl in ipairs(Players:GetPlayers()) do
if pl ~= LocalPlayer and pl.Character then
local c = pl.Character
local looksKiller = isKiller(pl) or c:FindFirstChild("Lookscriptkiller", true) ~= nil
if not looksKiller then
local sl = false
pcall(function()
if Crown.IsLobbyTargetPlayer and Crown.IsLobbyTargetPlayer(pl, c) then
sl = true
end
end)
if not sl and not c:GetAttribute("Knocked") and not c:GetAttribute("IsHooked") then
local part = pickTargetPart(c)
local hum = c:FindFirstChildOfClass("Humanoid")
if part and hum and hum.Health > 0 then
local d = (part.Position - refPos).Magnitude
if d < bestD then
best, bestD = c, d
end
end
end
end
end
end
end)
return best
end
local function pickAimTarget(refPos)
local mode = tostring(Crown.Settings["Silent Aim_Aim Target"] or "Killer")
if mode == "Survivor" then
return findBestSurvivor(refPos)
end
local k = findBestKiller(refPos)
if mode == "Both" then
local s = findBestSurvivor(refPos)
if s then
local kp = pickTargetPart(k)
local sp = pickTargetPart(s)
if sp and (not kp or (sp.Position - refPos).Magnitude < (kp.Position - refPos).Magnitude) then
return s
end
end
end
return k
end
local function ensureTofFov()
if fovGui and fovGui.Parent then
return
end
local parentGui = nil
pcall(function()
if type(gethui) == "function" then
parentGui = gethui()
end
end)
if not parentGui then
pcall(function()
parentGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
end)
end
if not parentGui then
return
end
pcall(function()
local old = parentGui:FindFirstChild("Crown_TofFOV")
if old then
old:Destroy()
end
end)
local sg = Instance.new("ScreenGui")
sg.Name = "Crown_TofFOV"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 15
sg.Parent = parentGui
local ring = Instance.new("Frame")
ring.Name = "FOVCircle"
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.Position = UDim2.fromScale(0.5, 0.5)
ring.BackgroundTransparency = 1
ring.BorderSizePixel = 0
ring.Visible = false
ring.Parent = sg
local rc = Instance.new("UICorner")
rc.CornerRadius = UDim.new(1, 0)
rc.Parent = ring
local rs = Instance.new("UIStroke")
rs.Color = Color3.fromRGB(85, 168, 247)
rs.Thickness = 2
rs.Transparency = 0.2
rs.Parent = ring
fovGui, fovRing = sg, ring
fovLastX, fovLastY, fovLastD = nil, nil, nil
fovSmoothDeg = nil
fovNarrowSince = nil
end
local function tofRingRadius(fovDeg, camFovDeg, vpH)
local f = math.clamp(tonumber(fovDeg) or 120, 1, 360)
local c = math.clamp(tonumber(camFovDeg) or 70, 1, 170)
local rpx = math.tan(math.rad(f * 0.5)) / math.tan(math.rad(c * 0.5)) * (vpH * 0.5)
return math.clamp(rpx, 8, 4096)
end
local function syncTofFov()
local showFov = msaTofEnabled() and Crown.Settings["Silent Aim_Show FOV Circle"] ~= false
if showFov and not (fovGui and fovGui.Parent) then
local now = os.clock()
if (now - fovTried) > 3 then
fovTried = now
pcall(ensureTofFov)
end
end
if fovRing then
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize
if showFov and vp then
local fov = math.min(tonumber(Crown.Settings["Silent Aim_TOF FOV"]) or 120, 160)
-- Ring stabil: FOV kamera dihaluskan (EMA ~0.8 dtk) supaya efek FOV game (sprint/zoom/getar) tidak bikin ring berdenyut;
-- perubahan setting FOV yang menetap tetap diikuti dalam beberapa detik. Posisi/ukuran dibulatkan ke piksel utuh
-- dan hanya ditulis bila berubah (hindari shimmer sub-pixel).
local nowS = os.clock()
local camDeg = tonumber(cam.FieldOfView) or 70
if fovSmoothDeg == nil or (nowS - fovSmoothT) > 2 then
fovSmoothDeg = camDeg
fovNarrowSince = nil
else
-- zoom sesaat (aim-hold / Instant Charge) mempersempit FOV kamera: abaikan sampai bertahan > 8 dtk
local target = camDeg
if camDeg < fovSmoothDeg - 0.5 then
fovNarrowSince = fovNarrowSince or nowS
if (nowS - fovNarrowSince) < 8 then
target = fovSmoothDeg
end
else
fovNarrowSince = nil
end
local k = 1 - math.exp(-math.max(nowS - fovSmoothT, 0) / 0.8)
fovSmoothDeg = fovSmoothDeg + (target - fovSmoothDeg) * k
end
fovSmoothT = nowS
local rpx = tofRingRadius(fov, fovSmoothDeg, vp.Y)
local cx = math.floor(vp.X * 0.5 + 0.5)
local cy = math.floor(vp.Y * 0.5 + 0.5)
local dia = math.floor(rpx * 2 + 0.5)
if cx ~= fovLastX or cy ~= fovLastY then
fovRing.Position = UDim2.fromOffset(cx, cy)
fovLastX, fovLastY = cx, cy
end
if dia ~= fovLastD then
fovRing.Size = UDim2.fromOffset(dia, dia)
fovLastD = dia
end
fovRing.Visible = true
else
fovRing.Visible = false
end
end
end
local function ensureTofHook()
if tofOriginal then
return true
end
local now = os.clock()
if (now - hookTried) < 1.0 then
return false
end
hookTried = now
local ok, effects = pcall(function()
local ms = ReplicatedStorage:FindFirstChild("Modules")
local items = ms and ms:FindFirstChild("Items")
local tof = items and items:FindFirstChild("TwistOfFate")
local fx = tof and tof:FindFirstChild("TwistoffateEffects")
if fx and fx:IsA("ModuleScript") then
return require(fx)
end
if ms then
local lower = string.lower
for _, d in ipairs(ms:GetDescendants()) do
if d:IsA("ModuleScript") then
local nm = lower(tostring(d.Name))
if string.find(nm, "twistoffate", 1, true)
and string.find(nm, "effect", 1, true) then
local okR, modR = pcall(require, d)
if okR and type(modR) == "table"
and type(modR.aimDirection) == "function" then
return modR
end
end
end
end
end
return nil
end)
if not ok or type(effects) ~= "table" or type(effects.aimDirection) ~= "function" then
return false
end
tofEffects = effects
tofOriginal = effects.aimDirection
effects.aimDirection = function(char, ...)
if Crown._Unloaded or Crown._Teleporting or not msaTofEnabled() then
return tofOriginal(char, ...)
end
Crown._TofTableHookAt = os.clock()
local meLobby = false
pcall(function()
meLobby = (Crown.IsLobbyTargetPlayer and Crown.IsLobbyTargetPlayer(LocalPlayer, LocalPlayer.Character)) or false
end)
if meLobby then
return tofOriginal(char, ...)
end
local okM, muzzle = pcall(getTofMuzzle, char)
if not okM or not muzzle then
return tofOriginal(char, ...)
end
Crown._TofAimCalls = (Crown._TofAimCalls or 0) + 1
local hc42 = tonumber(Crown.Settings["Silent Aim_Hit Chance %"]) or 100
if hc42 < 100 and math.random() * 100 > hc42 then
return tofOriginal(char, ...)
end
local myChar = LocalPlayer.Character
local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
local killerChar = pickAimTarget(myHrp and myHrp.Position or muzzle)
if not killerChar then
hideLaser()
return tofOriginal(char, ...)
end
local part = pickTargetPart(killerChar)
if not part then
hideLaser()
return tofOriginal(char, ...)
end
local aimPos = predictPos(killerChar, part.Position)
local spread42 = tonumber(Crown.Settings["Silent Aim_Aim Spread"]) or 0
if spread42 > 0 then
aimPos = aimPos + Vector3.new(
(math.random() * 2 - 1) * spread42,
(math.random() * 2 - 1) * spread42,
(math.random() * 2 - 1) * spread42)
end
pcall(function()
local lv42 = aimPos - muzzle
Crown._TofLastAim42 = { t = os.clock(), pos = aimPos,
dir = (lv42.Magnitude > 0.01) and lv42.Unit or nil, origin = muzzle }
end)
if not aimAllowed(killerChar, muzzle, aimPos) then
hideLaser()
return tofOriginal(char, ...)
end
local dirV = aimPos - muzzle
if dirV.Magnitude < 0.01 then
return tofOriginal(char, ...)
end
showLaser(muzzle, aimPos)
return dirV.Unit
end
Crown._TofHookInstalled = true
tofWarned = false
tofWarnAt = nil
pcall(toastMsg, "Silent Aim", "TOF hook active - silent aim ready", "success")
return true
end

local v34TofLaserLast, v34TofFovLast = 0, 0
local fireFallbackInstalled = false
local fireFallbackToasted = false
local ensureTofFireFallback
local function v34TofLaserStep()
if not (msaTofEnabled() and Crown.Settings["Silent Aim_Show Laser"] == true) then
hideLaser()
return
end
local char = LocalPlayer.Character
local gun = char and char:FindFirstChild("Twist of Fate")
if not gun then
hideLaser()
return
end
local okM, muzzle = pcall(getTofMuzzle, char)
if not okM or not muzzle then
hideLaser()
return
end
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local kChar = pickAimTarget(hrp and hrp.Position or muzzle)
local part = kChar and pickTargetPart(kChar)
if not part then
hideLaser()
return
end
local aimPos = predictPos(kChar, part.Position)
if not aimAllowed(kChar, muzzle, aimPos) then
hideLaser()
return
end
showLaser(muzzle, aimPos)
end
local hbConn = RunService.Heartbeat:Connect(function()
if Crown._Unloaded or Crown._Teleporting then
return
end
if os.clock() - v34TofFovLast >= 0.1 then
v34TofFovLast = os.clock()
pcall(syncTofFov)
end
if not tofOriginal and msaTofEnabled() then
ensureTofHook()
ensureTofFireFallback()
if not tofOriginal then
if not tofWarnAt then
tofWarnAt = os.clock() + 20
end
if os.clock() > tofWarnAt and not tofWarned then
tofWarned = true
if fireFallbackInstalled then
pcall(toastMsg, "Silent Aim", "TOF Silent Aim: aimDirection hook dead (engine changed) - Fire remote fallback standing by", "info")
else
pcall(toastMsg, "Silent Aim", "TOF Silent Aim inactive: TwistoffateEffects module not found and Fire fallback unavailable", "warning")
end
end
end
end
local nowV34L = os.clock()
if nowV34L - v34TofLaserLast >= 0.066 then
v34TofLaserLast = nowV34L
pcall(v34TofLaserStep)
end
if laserParts and laserParts.beam.Enabled and (os.clock() - laserParts.last) > 0.35 then
laserParts.beam.Enabled = false
end
end)
table.insert(Crown.Connections, hbConn)

Crown.TeardownTofAim = function()
if tofEffects and tofOriginal then
pcall(function()
tofEffects.aimDirection = tofOriginal
end)
end
tofOriginal, tofEffects = nil, nil
Crown._TofHookInstalled = false
Crown._TofTableHookAt = nil
Crown._TofFireFallbackAt = nil
fireFallbackInstalled = false
fireFallbackToasted = false
if laserParts and laserParts.folder then
pcall(function()
laserParts.folder:Destroy()
end)
end
laserParts = nil
if fovGui then
pcall(function()
fovGui:Destroy()
end)
end
fovGui, fovRing = nil, nil
end
local function tofFireArgsRewritable(selfRemote, args)
if typeof(selfRemote) ~= "Instance" then
return false
end
if selfRemote.Name ~= "Fire" then
return false
end
local parent = selfRemote.Parent
if not parent or parent.Name ~= "Twist of Fate" then
return false
end
if #args < 2 then
return false
end
if typeof(args[1]) ~= "Instance" then
return false
end
if typeof(args[2]) ~= "Vector3" or args[2].Magnitude < 1e-4 then
return false
end
return true
end
function ensureTofFireFallback()
if fireFallbackInstalled then
return
end
fireFallbackInstalled = true
local okHook = Crown._HookGuard(function(oldNamecall, selfRemote, ...)
local method = getnamecallmethod()
if method ~= "FireServer" and method ~= "fireServer" then
return oldNamecall(selfRemote, ...)
end
local args = { ... }
if not tofFireArgsRewritable(selfRemote, args) then
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end
if not msaTofEnabled() then
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end
local nowF = os.clock()
if nowF - (Crown._TofTableHookAt or 0) < 1.0 then
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end
if nowF - (Crown._TofFireFallbackAt or 0) < 0.5 then
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end
local meLobby = false
pcall(function()
meLobby = (Crown.IsLobbyTargetPlayer and Crown.IsLobbyTargetPlayer(LocalPlayer, LocalPlayer.Character)) or false
end)
if not meLobby then
local myChar = LocalPlayer.Character
local okM, muzzle = pcall(getTofMuzzle, myChar)
if okM and muzzle then
local kChar = pickAimTarget(muzzle)
local part = kChar and pickTargetPart(kChar)
if part then
local aimPos = predictPos(kChar, part.Position)
if aimAllowed(kChar, muzzle, aimPos) then
local dirV = aimPos - muzzle
if dirV.Magnitude >= 0.01 then
args[2] = dirV.Unit
Crown._TofFireFallbackAt = nowF
if not fireFallbackToasted then
fireFallbackToasted = true
pcall(toastMsg, "Silent Aim", "TOF Silent Aim locked via Fire remote fallback", "success")
end
showLaser(muzzle, aimPos)
end
end
end
end
end
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end)
if not okHook then
fireFallbackInstalled = false
end
end
end
