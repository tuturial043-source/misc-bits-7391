-- RICK module: InitAbyssDodge (auto-split)
local E = ...
local Camera = E.Camera or workspace.CurrentCamera
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
pcall(function() workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera or Camera end) end)
return function()
local VirtualInputManager = nil
pcall(function()
VirtualInputManager = game:GetService("VirtualInputManager")
end)
local ContextActionService = game:GetService("ContextActionService")
local radiusAdornment = Instance.new("CylinderHandleAdornment")
radiusAdornment.Name = "Crown_AbysswalkerRadius"
radiusAdornment.Height = 0.08
radiusAdornment.Color3 = Color3.fromRGB(255, 255, 255)
radiusAdornment.Transparency = 1
radiusAdornment.ZIndex = 5
radiusAdornment.AlwaysOnTop = false
radiusAdornment.Visible = false
pcall(function()
radiusAdornment.Parent = workspace.CurrentCamera or Camera
end)
Crown.DodgeRing = radiusAdornment
local currentAlpha = 0.0
local currentRadius = 28.0
local isCrouching = false
local lastDodgeTick = 0
local function getRadiusColor()
local cv = Crown.Settings["Abysswalker_Radius Color_Color"]
if typeof(cv) == "Color3" then
return cv
end
if type(cv) == "table" and #cv >= 3 then
return Color3.new(cv[1], cv[2], cv[3])
end
return Color3.fromRGB(255, 255, 255)
end
local function triggerCrouch(state)
local char = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
local hum = char and char:FindFirstChildWhichIsA("Humanoid")
pcall(function()
if char and hum then
char:SetAttribute("Crouching", state)
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local changeAtt = remotes
and remotes:FindFirstChild("Mechanics")
and remotes.Mechanics:FindFirstChild("ChangeAttribute")
if changeAtt then
changeAtt:FireServer("Crouchingserver", state)
else
local fb = nil
for _, d in ipairs(remotes and remotes:GetDescendants() or {}) do
if d:IsA("RemoteEvent") and d.Name:lower():find("attribute") then
fb = d
break
end
end
if fb then
fb:FireServer("Crouchingserver", state)
end
end
if state then
local runEvent = remotes
and remotes:FindFirstChild("Chase")
and remotes.Chase:FindFirstChild("Runevent")
if runEvent then
runEvent:FireServer(char, false)
end
char:SetAttribute("Sprinting", false)
end
hum:ChangeState(Enum.HumanoidStateType.Landed)
end
end)
pcall(function()
local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not pGui then
return
end
local crouchBtn = nil
for _, d in ipairs(pGui:GetDescendants()) do
if d:IsA("GuiButton") and d.Name and d.Name:lower():find("crouch") then
crouchBtn = d
break
end
end
if crouchBtn then
local cPos = crouchBtn.AbsolutePosition + (crouchBtn.AbsoluteSize * 0.5)
if state then
pcall(function()
crouchBtn.MouseButton1Down:Fire(cPos.X, cPos.Y)
end)
pcall(function()
crouchBtn.MouseButton1Click:Fire()
end)
else
pcall(function()
crouchBtn.MouseButton1Up:Fire(cPos.X, cPos.Y)
end)
end
end
end)
pcall(function()
if VirtualInputManager then
VirtualInputManager:SendKeyEvent(state, Enum.KeyCode.C, false, game)
VirtualInputManager:SendKeyEvent(state, Enum.KeyCode.LeftControl, false, game)
VirtualInputManager:SendKeyEvent(state, Enum.KeyCode.ButtonB, false, game)
end
end)
pcall(function()
local uState = state and Enum.UserInputState.Begin or Enum.UserInputState.End
ContextActionService:CallFunction("crouch", uState, nil)
ContextActionService:CallFunction("Crouch", uState, nil)
end)
end
-- Sinyal skill terakhir; crouch ditahan selama masih ada sinyal baru (windup -> wave dilepas), maksimal MAX_HOLD.
local skillSignalT = 0
local MAX_HOLD = 3.0
local function performDodge(minHold)
if isCrouching then
return
end
isCrouching = true
local t0 = tick()
lastDodgeTick = t0
triggerCrouch(true)
task.spawn(function()
while true do
task.wait(0.05)
local now = tick()
local holdUntil = math.max(t0 + minHold, skillSignalT + 0.6)
if now >= holdUntil or now - t0 >= MAX_HOLD or Crown._Unloaded then
break
end
end
triggerCrouch(false)
isCrouching = false
end)
end
local cachedKillerChar = nil
local lastKillerFindTick = 0
local function findKiller()
local now = tick()
if cachedKillerChar and cachedKillerChar.Parent and (now - lastKillerFindTick) < 0.5 then
return cachedKillerChar
end
lastKillerFindTick = now
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer and isKiller(p) then
local c = p.Character or workspace:FindFirstChild(p.Name)
if c and c.Parent then
cachedKillerChar = c
return c
end
end
end
local kFolder = workspace:FindFirstChild("Killers")
if kFolder then
for _, child in ipairs(kFolder:GetChildren()) do
if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
cachedKillerChar = child
return child
end
end
end
for _, c in ipairs(workspace:GetChildren()) do
if c:FindFirstChild("MorphedKiller") or (c:IsA("Model") and c.Name == "Killer") then
cachedKillerChar = c
return c
end
end
cachedKillerChar = nil
return nil
end
-- ===== DETEKSI SKILL ABYSSWALKER (bukan serangan normal / lunge) =====
-- Crouch hanya dipicu oleh skill: animasi di SKILL_ANIM_IDS, atribut Corrupt* (windup / wave dilepas),
-- atau atribut AbyssalBurst. Serangan normal dan lunge TIDAK memicu crouch.
local SKILL_ANIM_IDS = {
["100014992013740"] = true, -- ID skill Abyssal untuk Auto Crouch (diganti sesuai permintaan)
-- ["98163597193511"] = true, -- ID sebelumnya; aktifkan lagi kalau skill lama ini juga perlu memicu crouch
-- ["106871536134254"] = true, -- kandidat skill "ring" lain; aktifkan kalau perlu
}
local SKILL_HOLD = 0.8 -- crouch minimal (detik) sejak skill terdeteksi
local BURST_WIDTH, BURST_RANGE, PATH_MARGIN = 3.8, 245.0, 2.0
local lastSkillStart = 0
local lastWindupAt, lastWaveAt, lastBurstFlag = 0, 0, false
local attrInitFor = nil
local monitoredAnimators = {}

local function rootOf(c)
return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c.PrimaryPart)
end
local function myRoot()
local c = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
return rootOf(c)
end
local function lookOf(kc, kh)
local lv = kc:GetAttribute("CamLook")
if typeof(lv) == "Vector3" and lv.Magnitude > 0.01 then
return lv
end
return kh.CFrame.LookVector
end
-- apakah posisi kita berada di jalur gelombang (swept box) dari 'fromPos' ke arah 'dir'
local function inWavePath(fromPos, dir, myPos)
local d = Vector3.new(dir.X, 0, dir.Z)
if d.Magnitude < 0.01 then
return false
end
d = d.Unit
local rel = Vector3.new(myPos.X - fromPos.X, 0, myPos.Z - fromPos.Z)
local along = rel:Dot(d)
if along < -2 or along > BURST_RANGE then
return false
end
return (rel - d * along).Magnitude <= (BURST_WIDTH * 0.5 + PATH_MARGIN)
end
local function isThreat(fromPos, dir, myPos)
if (fromPos - myPos).Magnitude <= currentRadius then
return true
end
return inWavePath(fromPos, dir, myPos)
end
local function onSkillStart(kc)
local now = tick()
skillSignalT = now
if (now - lastSkillStart) < 1.2 then
return
end
local kh, mh = rootOf(kc), myRoot()
if not kh or not mh then
return
end
if not isThreat(kh.Position, lookOf(kc, kh), mh.Position) then
return
end
lastSkillStart = now
performDodge(SKILL_HOLD)
end
local function onWaveReleased(kc)
skillSignalT = tick()
if isCrouching then
return
end
local kh, mh = rootOf(kc), myRoot()
if not kh or not mh then
return
end
local from = kc:GetAttribute("CorruptWaveFrom")
if typeof(from) ~= "Vector3" then
from = kh.Position
end
local dir = kc:GetAttribute("CorruptWaveDir")
if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then
dir = lookOf(kc, kh)
end
if isThreat(from, dir, mh.Position) then
lastSkillStart = tick()
performDodge(SKILL_HOLD)
end
end

local dodgeConn = RunService.RenderStepped:Connect(function(dt)
if isKiller(LocalPlayer) or Crown.IsPremium ~= true then
if radiusAdornment.Visible then
radiusAdornment.Visible = false
end
currentAlpha = 0.0
return
end
local mainEnabled = (Crown.IsPremium == true) and (Crown.Settings["Abysswalker_Enabled"] == true)
if not mainEnabled then
if radiusAdornment.Visible then
radiusAdornment.Visible = false
end
currentAlpha = 0.0
return
end
local isEnabled = isSettingActive("Abysswalker", "Auto Dodge") == true
local targetRadius = tonumber(Crown.Settings["Abysswalker_Dodge Radius"]) or 28
local isVisualActive = isSettingActive("Abysswalker", "Visualize Radius") == true
local radColor = getRadiusColor()
local myChar = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
local myHrp = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso"))
local myHum = myChar and myChar:FindFirstChildWhichIsA("Humanoid")
local isAlive = myChar and myHrp and myHum and (myHum.Health > 0) and not isKiller(LocalPlayer)
currentRadius = currentRadius + (targetRadius - currentRadius) * math.clamp(dt * 12, 0, 1)
local targetAlpha = (isVisualActive and isAlive) and 0.55 or 0.0
currentAlpha = currentAlpha + (targetAlpha - currentAlpha) * math.clamp(dt * 7, 0, 1)
if currentAlpha > 0.005 and isAlive then
local curCam = workspace.CurrentCamera or Camera
if curCam and radiusAdornment.Parent ~= curCam then
radiusAdornment.Parent = curCam
end
radiusAdornment.Visible = true
radiusAdornment.Adornee = myHrp
radiusAdornment.CFrame = CFrame.new(0, -2.5, 0) * CFrame.Angles(math.rad(90), 0, 0)
radiusAdornment.Radius = currentRadius
radiusAdornment.InnerRadius = math.max(0, currentRadius - 0.3)
radiusAdornment.Color3 = radColor
radiusAdornment.Transparency = 1 - currentAlpha
else
radiusAdornment.Visible = false
end
if not isEnabled or not isAlive then
return
end
local kChar = findKiller()
if not kChar then
return
end
local kHrp = rootOf(kChar)
local kHum = kChar:FindFirstChildWhichIsA("Humanoid")
if not kHrp or not kHum or kHum.Health <= 0 then
return
end
local kAnimator = kHum:FindFirstChildOfClass("Animator")
if kAnimator and not monitoredAnimators[kAnimator] then
monitoredAnimators[kAnimator] = true
local pConn = kAnimator.AnimationPlayed:Connect(function(track)
local id = tostring(track.Animation and track.Animation.AnimationId or "")
local num = string.match(id, "%d+")
if num and SKILL_ANIM_IDS[num] then
onSkillStart(kChar)
end
end)
table.insert(Crown.Connections, pConn)
end
-- atribut skill (Abysswalker saja; killer lain tidak punya atribut ini)
local windupAt = kChar:GetAttribute("CorruptWindupAt")
local waveAt = kChar:GetAttribute("CorruptWaveAt")
local burstFlag = kChar:GetAttribute("AbyssalBurst") == true
if attrInitFor ~= kChar then
attrInitFor = kChar
lastWindupAt = tonumber(windupAt) or 0
lastWaveAt = tonumber(waveAt) or 0
lastBurstFlag = burstFlag
return
end
if type(windupAt) == "number" and windupAt ~= lastWindupAt then
lastWindupAt = windupAt
onSkillStart(kChar)
end
if burstFlag and not lastBurstFlag then
onSkillStart(kChar)
end
if burstFlag then
skillSignalT = tick()
end
lastBurstFlag = burstFlag
if type(waveAt) == "number" and waveAt ~= lastWaveAt then
lastWaveAt = waveAt
onWaveReleased(kChar)
end
end)
table.insert(Crown.Connections, dodgeConn)
end
