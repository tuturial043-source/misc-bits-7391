-- RICK module: InitFlashAim (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local RunService = E.RunService
local isKiller = E.isKiller
local setOpt = E.setOpt
return function()
local math_exp = math.exp
local math_max = math.max
local V3 = Vector3.new
local CAM_PRIORITY = Enum.RenderPriority.Camera.Value + 1
local FLASH_TOOL_NAME = "Flashlight"
local DETECT_EVERY = 0.25
local PREDICT_TIME = 0.15
local PREDICTION_MAX_STUDS = 3.0
local POINT_SPEED = 15
local DEFAULT_RANGE = 500
local DEFAULT_OFFSET = 1.0
local DEFAULT_TRACK = 6
local aimOn = false
local lightOn = false
local smoothPoint = nil
local killer, kHum, kRoot, kHead = nil, nil, nil, nil
local lastScan = 0
local velLastPos = nil
local velCur = V3(0, 0, 0)
local velInit = false
local bound = false
local renderConn = nil
local flashRemote = nil
local remoteHookOK = false
local function setLockState(state)
if aimOn == state then
return
end
aimOn = state
if state then
smoothPoint = nil
velInit = false
velCur = V3(0, 0, 0)
end
end
local function dropLoop()
pcall(function()
Crown.UnbindRender("HR_FlashAim")
end)
if renderConn then
pcall(function()
renderConn:Disconnect()
end)
renderConn = nil
end
bound = false
end
local function looksLikeKiller(plr)
if plr:GetAttribute("Killer") or plr:GetAttribute("IsKiller") then
return true
end
if plr.Team and (plr.Team.Name == "Killer" or plr.Team.Name == "Killers") then
return true
end
local c = plr.Character
if c and (c:GetAttribute("Killer") or c:FindFirstChild("KillerTag")) then
return true
end
return false
end
local function scanNpcKiller()
local folders = { "Killers", "Killer", "NPCs" }
for _, name in ipairs(folders) do
local f = workspace:FindFirstChild(name)
if f then
for _, m in ipairs(f:GetChildren()) do
if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") then
return m
end
end
end
end
return nil
end
local function targetValid()
return killer ~= nil
and killer.Parent ~= nil
and kRoot ~= nil
and kRoot.Parent ~= nil
and kHum ~= nil
and kHum.Parent ~= nil
and kHum.Health > 0
end
local function assignTarget(model)
killer = model
if model then
kHum = model:FindFirstChildOfClass("Humanoid")
kRoot = model:FindFirstChild("HumanoidRootPart")
kHead = model:FindFirstChild("Head")
smoothPoint = nil
velInit = false
velCur = V3(0, 0, 0)
velLastPos = nil
else
kHum, kRoot, kHead = nil, nil, nil
end
end
local function pickTarget()
if isKiller(LocalPlayer) then
assignTarget(nil)
return
end
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and looksLikeKiller(plr) then
local c = plr.Character
if c and c:FindFirstChild("HumanoidRootPart") then
assignTarget(c)
return
end
end
end
local npc = scanNpcKiller()
if npc then
assignTarget(npc)
return
end
local myChar = LocalPlayer.Character
local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
if not myRoot then
assignTarget(nil)
return
end
local range = tonumber(Crown.Settings["Flashlight Aimbot_Range"]) or DEFAULT_RANGE
local best, bestDist = nil, range
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
local c = plr.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
local h = c and c:FindFirstChildOfClass("Humanoid")
if r and h and h.Health > 0 then
local d = (r.Position - myRoot.Position).Magnitude
if d < bestDist then
best, bestDist = c, d
end
end
end
end
assignTarget(best)
end
local function measureVelocity(dt)
local builtin = kRoot.AssemblyLinearVelocity
if builtin.Magnitude > 1 then
velLastPos = kRoot.Position
velInit = true
return builtin
end
if not velInit then
velLastPos = kRoot.Position
velInit = true
return V3(0, 0, 0)
end
local delta = kRoot.Position - velLastPos
if delta.Magnitude > 20 then
velLastPos = kRoot.Position
velCur = V3(0, 0, 0)
return velCur
end
local raw = delta / math_max(dt, 0.001)
velCur = velCur:Lerp(raw, 0.4)
velLastPos = kRoot.Position
return velCur
end
local function trackLoop(dt)
if Crown._Unloaded or Crown._Teleporting then
return
end
if Crown.Settings["Flashlight Aimbot_Enabled"] ~= true then
if aimOn then
setLockState(false)
end
return
end
local senterTrig = Crown.Settings["Flashlight Aimbot_Flashlight Trigger"] ~= false
local want = (not senterTrig) or lightOn
if want ~= aimOn then
setLockState(want)
end
if not aimOn then
return
end
if not targetValid() then
local now = os.clock()
if now - lastScan >= DETECT_EVERY then
lastScan = now
pickTarget()
end
if not targetValid() then
return
end
end
local cam = workspace.CurrentCamera
if not cam then
return
end
local range = tonumber(Crown.Settings["Flashlight Aimbot_Range"]) or DEFAULT_RANGE
local rootPos = kRoot.Position
if (rootPos - cam.CFrame.Position).Magnitude > range then
return
end
if not (kHead and kHead.Parent) then
kHead = killer:FindFirstChild("Head")
end
local offY = tonumber(Crown.Settings["Flashlight Aimbot_Aim Height"]) or DEFAULT_OFFSET
local basePos
if kHead then
basePos = kHead.Position
else
basePos = rootPos + V3(0, 2.0, 0)
end
basePos = basePos + V3(0, offY, 0)
local point = basePos
if Crown.Settings["Flashlight Aimbot_Prediction"] ~= false then
local vel = measureVelocity(dt)
local pStr = tonumber(Crown.Settings["Flashlight Aimbot_Prediction Strength"]) or 1.0
local lead = vel * PREDICT_TIME * pStr
if lead.Magnitude > PREDICTION_MAX_STUDS then
lead = lead.Unit * PREDICTION_MAX_STUDS
end
point = basePos + lead
end
if not smoothPoint then
smoothPoint = point
end
local aPoint = 1 - math_exp(-POINT_SPEED * math_max(dt, 0.001))
smoothPoint = smoothPoint:Lerp(point, aPoint)
local dir = smoothPoint - cam.CFrame.Position
if dir.Magnitude < 0.05 then
return
end
local track = tonumber(Crown.Settings["Flashlight Aimbot_Track Speed"]) or DEFAULT_TRACK
local goal = CFrame.lookAt(cam.CFrame.Position, smoothPoint)
local aMove = 1 - math_exp(-track * math_max(dt, 0.001))
cam.CFrame = cam.CFrame:Lerp(goal, aMove)
end
local function armLoop()
if bound then
return
end
bound = true
local okBind = pcall(function()
Crown.BindRender("HR_FlashAim", CAM_PRIORITY, trackLoop)
end)
if not okBind then
pcall(function()
renderConn = RunService.RenderStepped:Connect(trackLoop)
end)
end
end
local function watchChar(char)
task.spawn(function()
if not char then
return
end
local tool = char:WaitForChild(FLASH_TOOL_NAME, 15)
if not tool or not tool.Parent then
return
end
local hooked = false
local function hookLight(l)
if hooked then
return
end
if l:IsA("SpotLight") or l:IsA("PointLight") or l:IsA("SurfaceLight") then
hooked = true
lightOn = l.Enabled
l:GetPropertyChangedSignal("Enabled"):Connect(function()
lightOn = l.Enabled
end)
end
end
for _, d in ipairs(tool:GetDescendants()) do
hookLight(d)
end
tool.DescendantAdded:Connect(hookLight)
task.delay(3, function()
if not hooked and tool.Parent then
tool.Activated:Connect(function()
lightOn = not lightOn
end)
end
end)
end)
end
function Crown.SetFlashAim(state)
setOpt("Flashlight Aimbot_Enabled", state)
if not state then
setLockState(false)
lightOn = false
end
end
function Crown.TeardownFlashAim()
setLockState(false)
lightOn = false
flashRemote = nil
dropLoop()
killer, kHum, kRoot, kHead = nil, nil, nil, nil
end
local FLASH_REMOTE_PATH = { "Remotes", "Items", "Flashlight", "Activate" }
local function armRemoteTrigger()
task.spawn(function()
local node = game:GetService("ReplicatedStorage")
for _, pathPart in ipairs(FLASH_REMOTE_PATH) do
local found = node:FindFirstChild(pathPart)
local tries = 0
while not found and tries < 20 do
task.wait(0.5)
found = node:FindFirstChild(pathPart)
tries = tries + 1
end
if not found then
return
end
node = found
end
if not node:IsA("RemoteEvent") then
return
end
flashRemote = node
local okHook = Crown._HookGuard(function(oldFn, self, ...)
if self ~= flashRemote then
return oldFn(self, ...)
end
if getnamecallmethod() ~= "FireServer" then
return oldFn(self, ...)
end
local args = { ... }
local state = args[2]
if state == nil then
lightOn = not lightOn
else
lightOn = (state == true)
end
return oldFn(self, ...)
end)
remoteHookOK = (okHook == true)
end)
end
armRemoteTrigger()
armLoop()
if LocalPlayer.Character then
watchChar(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(function(char)
lightOn = false
setLockState(false)
watchChar(char)
end)
end
