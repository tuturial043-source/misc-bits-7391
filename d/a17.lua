-- RICK module: InitTraversal (auto-split)
local E = ...
local CollectionService = E.CollectionService
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
local setOpt = E.setOpt
local toastMsg = E.toastMsg
return function()
local function isWindowVaultInstance(w)
if not w or not w:IsDescendantOf(workspace) then
return false
end
local wName = string.lower(w.Name)
if wName == "window" or CollectionService:HasTag(w, "window") or CollectionService:HasTag(w, "vaultbox") then
return true
end
if
w:FindFirstChild("inviswall")
or w:FindFirstChild("VaultTrigger")
or w:FindFirstChild("LeapVaultTrigger")
or w:FindFirstChild("VaultPoint", true)
then
return true
end
return false
end
local function cleanBlockedWindow(w)
if not isWindowVaultInstance(w) then
return
end
if CollectionService:HasTag(w, "Blocked") then
CollectionService:RemoveTag(w, "Blocked")
end
local iw = w:FindFirstChild("inviswall")
if iw and not iw.CanCollide then
iw.CanCollide = true
end
local bottom = w:FindFirstChild("Bottom")
if bottom and not bottom.CanCollide then
bottom.CanCollide = true
end
for _, ch in ipairs(w:GetChildren()) do
local name = ch.Name:lower()
if name:find("spike") or name:find("block") or name:find("entity") or name:find("bamboozle") then
if ch:IsA("BasePart") then
ch.Transparency = 1
ch.CanCollide = false
elseif ch:IsA("Model") then
for _, p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then
p.Transparency = 1
p.CanCollide = false
end
end
end
end
end
end
local blockAddedConn = CollectionService:GetInstanceAddedSignal("Blocked"):Connect(function(inst)
local isNeverBlock = (Crown.IsPremium == true) and (isSettingActive("Vault Settings", "Never Block") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isNeverBlock and not isKiller(LocalPlayer) and isInActiveGameTeam(LocalPlayer) then
cleanBlockedWindow(inst)
end
end)
table.insert(Crown.Connections, blockAddedConn)
local lastBlockedSweep = 0
local heartbeatBlockConn = RunService.Heartbeat:Connect(function()
local now = tick()
if now - lastBlockedSweep < 1.5 then
return
end
lastBlockedSweep = now
local isNeverBlock = (Crown.IsPremium == true) and (isSettingActive("Vault Settings", "Never Block") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isNeverBlock and not isKiller(LocalPlayer) and isInActiveGameTeam(LocalPlayer) then
for _, w in ipairs(CollectionService:GetTagged("Blocked")) do
cleanBlockedWindow(w)
end
end
end)
table.insert(Crown.Connections, heartbeatBlockConn)
local cachedSV, cachedSAC, cachedAL, cachedSP = nil, nil, nil, nil
local traversalHooksInstalled = false
local lastTraversalSync = 0
local vaultCtrl = { claimedLook = false, claimedRotate = false, origAutoRotate = nil }
function vaultCtrl.claim(hum, char)
if hum and not vaultCtrl.claimedRotate then
vaultCtrl.origAutoRotate = hum.AutoRotate
vaultCtrl.claimedRotate = true
end
if hum then
hum.AutoRotate = false
end
if char then
char:SetAttribute("overridelookscript", true)
vaultCtrl.claimedLook = true
end
end
function vaultCtrl.release(hum, char)
if vaultCtrl.claimedLook then
vaultCtrl.claimedLook = false
if char and char.Parent and char:GetAttribute("overridelookscript") == true then
char:SetAttribute("overridelookscript", false)
end
end
if vaultCtrl.claimedRotate then
local orig = vaultCtrl.origAutoRotate
vaultCtrl.claimedRotate = false
vaultCtrl.origAutoRotate = nil
if hum and hum.Parent then
hum.AutoRotate = (orig ~= nil) and orig or true
end
end
end
local function isTraversalGameplayReady()
if Crown._Unloaded or Crown._Teleporting then
return false
end
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
return false
end
local char = LocalPlayer and LocalPlayer.Character
if not char or not char.Parent then
return false
end
local mkAttr = char:GetAttribute("MorphedKiller")
if
char:FindFirstChild("KillerScript")
or char:FindFirstChild("KillerRoot")
or char:FindFirstChild("MorphedKiller")
or (mkAttr ~= nil and mkAttr ~= false)
or char:GetAttribute("Killer") == true
or char:GetAttribute("IsKiller") == true
or char:GetAttribute("Role") == "Killer"
then
return false
end
if
not (
char:FindFirstChild("SurvivorScript")
or char:FindFirstChild("SurvivorRoot")
or char:FindFirstChild("CheckInterractable")
)
then
return false
end
return true
end
local function uninstallModuleHooks()
if cachedSV and cachedSV._crownOrigEvaluate and cachedSV.evaluate == cachedSV._crownWrappedEvaluate then
cachedSV.evaluate = cachedSV._crownOrigEvaluate
end
if cachedSAC then
if
cachedSAC._crownOrigValidate
and cachedSAC._validateFastVault == cachedSAC._crownWrappedValidate
then
cachedSAC._validateFastVault = cachedSAC._crownOrigValidate
end
if
cachedSAC._crownOrigCancelVaultTraversal
and cachedSAC._cancelVaultTraversal == cachedSAC._crownWrappedCancel
then
cachedSAC._cancelVaultTraversal = cachedSAC._crownOrigCancelVaultTraversal
end
if cachedSAC._origOnVaultAnimation and cachedSAC._onVaultAnimation == cachedSAC._crownWrappedOnVault then
cachedSAC._onVaultAnimation = cachedSAC._origOnVaultAnimation
end
if cachedSAC._origOnPalletSlide and cachedSAC._onPalletSlide == cachedSAC._crownWrappedOnPallet then
cachedSAC._onPalletSlide = cachedSAC._origOnPalletSlide
end
end
if
cachedAL
and cachedAL._crownOrigIsBlocked
and cachedAL.isBlocked == cachedAL._crownWrappedIsBlocked
then
cachedAL.isBlocked = cachedAL._crownOrigIsBlocked
end
if
cachedSP
and cachedSP._crownOrigFindNearestPoint
and cachedSP.findNearestPoint == cachedSP._crownWrappedFindNearestPoint
then
cachedSP.findNearestPoint = cachedSP._crownOrigFindNearestPoint
end
traversalHooksInstalled = false
end
local function ensureVaultNamecallHook()
if Crown._VaultCompleteHooked then
return
end
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local windowFolder = remotes and remotes:FindFirstChild("Window")
local vaultCompleteEvent = windowFolder and windowFolder:FindFirstChild("VaultCompleteEvent")
local okHook = Crown._HookGuard(function(oldNamecall, self, ...)
local method = getnamecallmethod()
if
method == "FireServer"
and typeof(self) == "Instance"
and (self == vaultCompleteEvent or self.Name == "VaultCompleteEvent")
then
local isNeverBlock = (Crown.IsPremium == true)
and (isSettingActive("Vault Settings", "Never Block") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isNeverBlock and not isKiller(LocalPlayer) and isInActiveGameTeam(LocalPlayer) then
return
end
end
return oldNamecall(self, ...)
end)
if okHook then
Crown._VaultCompleteHooked = true
end
end
local function installModuleHooks()
if not isTraversalGameplayReady() then
return
end
local modules = ReplicatedStorage:FindFirstChild("Modules")
local survivors = modules and modules:FindFirstChild("Survivors")
if not survivors then
return
end
pcall(function()
local svMod = survivors:FindFirstChild("SurvivorVault")
local SV = svMod and require(svMod)
if SV and type(SV.evaluate) == "function" then
cachedSV = SV
if not SV._crownOrigEvaluate then
SV._crownOrigEvaluate = SV.evaluate
end
if not SV._crownWrappedEvaluate then
SV._crownWrappedEvaluate = function(samples, params)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
if SV._crownOrigEvaluate then
return SV._crownOrigEvaluate(samples, params)
end
return false, "failed", 0
end
local isFast = isSettingActive("Vault Settings", "Fast Vault") ~= false
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isFast then
return true, "ready", 5
end
if SV._crownOrigEvaluate then
return SV._crownOrigEvaluate(samples, params)
end
return false, "failed", 0
end
end
SV.evaluate = SV._crownWrappedEvaluate
end
end)
pcall(function()
local sacMod = survivors:FindFirstChild("SurvivorAnimationsController")
local SAC = sacMod and require(sacMod)
if SAC and type(SAC._validateFastVault) == "function" then
cachedSAC = SAC
if not SAC._crownOrigValidate then
SAC._crownOrigValidate = SAC._validateFastVault
end
if not SAC._crownWrappedValidate then
SAC._crownWrappedValidate = function(self, point, isSprinting)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
if SAC._crownOrigValidate then
return SAC._crownOrigValidate(self, point, isSprinting)
end
return false, "failed", 0
end
local isFast = isSettingActive("Vault Settings", "Fast Vault") ~= false
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isFast then
return true, "ready", 5
end
if SAC._crownOrigValidate then
return SAC._crownOrigValidate(self, point, isSprinting)
end
return false, "failed", 0
end
end
SAC._validateFastVault = SAC._crownWrappedValidate
end
end)
pcall(function()
local alMod = survivors:FindFirstChild("ActionLocks")
local AL = alMod and require(alMod)
if AL and type(AL.isBlocked) == "function" then
cachedAL = AL
if not AL._crownOrigIsBlocked then
AL._crownOrigIsBlocked = AL.isBlocked
end
if not AL._crownWrappedIsBlocked then
AL._crownWrappedIsBlocked = function(char, actionName)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
if AL._crownOrigIsBlocked then
return AL._crownOrigIsBlocked(char, actionName)
end
return false
end
local isAlways = (Crown.IsPremium == true)
and (isSettingActive("Vault Settings", "Always Vault") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isAlways and (actionName == "vault" or actionName == "palletslide") then
return false
end
if AL._crownOrigIsBlocked then
return AL._crownOrigIsBlocked(char, actionName)
end
return false
end
end
AL.isBlocked = AL._crownWrappedIsBlocked
end
end)
pcall(function()
local spMod = survivors:FindFirstChild("SurvivorProximity")
local SP = spMod and require(spMod)
if SP and type(SP.findNearestPoint) == "function" then
cachedSP = SP
if not SP._crownOrigFindNearestPoint then
SP._crownOrigFindNearestPoint = SP.findNearestPoint
end
local origFind = SP._crownOrigFindNearestPoint
if not SP._crownWrappedFindNearestPoint then
SP._crownWrappedFindNearestPoint = function(self, a2, a3)
if
Crown._Unloaded
or Crown._Teleporting
or Crown._IsInteractingPrompt
or isKiller(LocalPlayer)
or not isInActiveGameTeam(LocalPlayer)
then
return origFind(self, a2, a3)
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
return origFind(self, a2, a3)
end
local isAlways = (Crown.IsPremium == true)
and (isSettingActive("Vault Settings", "Always Vault") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if isModActive and isAlways then
local hrp = self.humanoidRootPart
or (self.character and self.character:FindFirstChild("HumanoidRootPart"))
if hrp and CollectionService and CollectionService:HasTag(hrp, "doing action") then
return origFind(self, a2, a3)
end
local hrpPos = hrp and hrp.Position
local maxDist = 7.5
if hrpPos then
if a2 == "VaultPoint" then
local bestPoint = nil
local bestDist = maxDist
for _, v in ipairs(CollectionService:GetTagged("VaultPoint")) do
if v:IsA("BasePart") and not v:IsDescendantOf(self.character) then
local d = (v.Position - hrpPos).Magnitude
if d <= bestDist then
bestDist = d
bestPoint = v
end
end
end
if bestPoint then
return bestPoint
end
return nil
elseif a2 == "PalletPointSlide" then
local bestPoint = nil
local bestDist = maxDist
for _, p in ipairs(CollectionService:GetTagged("pallet")) do
local pState = p:GetAttribute("PalletState")
local isDropped = (
pState == "Down"
or pState == "Dropped"
or pState == "Fallen"
or p:GetAttribute("Dropped") == true
or p:GetAttribute("IsDropped") == true
or p:GetAttribute("DroppedAt") ~= nil
)
if isDropped then
local intact = p:FindFirstChild("Intact")
if intact then
for _, ch in ipairs(intact:GetChildren()) do
if
ch:IsA("BasePart")
and (ch.Name == "PalletPoint" or ch.Name == "PalletPointSlide")
then
local d = (ch.Position - hrpPos).Magnitude
if d <= bestDist then
bestDist = d
bestPoint = ch
end
end
end
else
for _, ch in ipairs(p:GetDescendants()) do
if
ch:IsA("BasePart")
and (
ch.Name == "PalletPoint"
or ch.Name == "PalletPointSlide"
or ch.Name == "RootPart"
)
then
local d = (ch.Position - hrpPos).Magnitude
if d <= bestDist then
bestDist = d
bestPoint = ch
end
end
end
end
end
end
if bestPoint then
return bestPoint
end
return nil
end
end
end
return origFind(self, a2, a3)
end
end
SP.findNearestPoint = SP._crownWrappedFindNearestPoint
end
end)
pcall(function()
local sacMod = survivors:FindFirstChild("SurvivorAnimationsController")
local SAC = sacMod and require(sacMod)
if SAC and type(SAC._cancelVaultTraversal) == "function" then
cachedSAC = SAC
if not SAC._crownOrigCancelVaultTraversal then
SAC._crownOrigCancelVaultTraversal = SAC._cancelVaultTraversal
end
if not SAC._crownWrappedCancel then
SAC._crownWrappedCancel = function(self)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
if SAC._crownOrigCancelVaultTraversal then
return SAC._crownOrigCancelVaultTraversal(self)
end
return
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
if SAC._crownOrigCancelVaultTraversal then
return SAC._crownOrigCancelVaultTraversal(self)
end
return
end
local isNeverBlock = (Crown.IsPremium == true)
and (isSettingActive("Vault Settings", "Never Block") == true)
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
if
isModActive
and isNeverBlock
and self
and self.isVaulting
and not (self.character and self.character:GetAttribute("Knocked") == true)
then
return
end
if SAC._crownOrigCancelVaultTraversal then
return SAC._crownOrigCancelVaultTraversal(self)
end
end
end
SAC._cancelVaultTraversal = SAC._crownWrappedCancel
end
end)
pcall(function()
local sacMod = survivors:FindFirstChild("SurvivorAnimationsController")
local svMod = survivors:FindFirstChild("SurvivorVault")
local SAC = sacMod and require(sacMod)
local SV = svMod and require(svMod)
if not (SAC and SV) then
return
end
cachedSAC = SAC
cachedSV = SV
local tweenRootAuthoritative = nil
local origVault = SAC._origOnVaultAnimation or SAC._onVaultAnimation
local getUpvals = (type(debug) == "table" and debug.getupvalues) or getupvalues
if origVault and type(getUpvals) == "function" then
local okU, uvs = pcall(getUpvals, origVault)
if okU and uvs then
for _, v in pairs(uvs) do
if type(v) == "function" and not tweenRootAuthoritative then
tweenRootAuthoritative = v
break
end
end
end
end
if not SAC._origOnVaultAnimation then
SAC._origOnVaultAnimation = SAC._onVaultAnimation
end
if not SAC._origOnPalletSlide then
SAC._origOnPalletSlide = SAC._onPalletSlide
end
if not SAC._crownWrappedOnVault then
SAC._crownWrappedOnVault = function(self, a2, a3, a4)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
return SAC._origOnVaultAnimation(self, a2, a3, a4)
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
return SAC._origOnVaultAnimation(self, a2, a3, a4)
end
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
local speedFactor = tonumber(Crown.Settings["Vault Settings_Vault Speed"])
or tonumber(Crown.Settings["Vault Speed"])
or tonumber(Crown.Settings["Universal Obstacle Vault_Vault Speed Factor"])
or 1.0
local endlag = tonumber(Crown.Settings["Vault Settings_Vault Endlag (s)"])
or tonumber(Crown.Settings["Vault Endlag (s)"])
or 0.0
local isNeverBlock = (Crown.IsPremium == true)
and (isSettingActive("Vault Settings", "Never Block") == true)
if not isModActive or (speedFactor == 1.0 and endlag == 0.0 and not isNeverBlock) then
return SAC._origOnVaultAnimation(self, a2, a3, a4)
end
if not (self.character and self.humanoid and self.humanoidRootPart and self.animator) then
return
end
if self.isVaulting or self.humanoidRootPart:HasTag("doing action") then
return
end
local v2, v3 = self:_validateFastVault(a2, a3)
self.character:SetAttribute(
"__VaultFireCount",
((self.character:GetAttribute("__VaultFireCount")) or 0) + 1
)
local vaultTier = "fast"
if not v2 then
vaultTier = not a3 and "slow" or "medium"
end
self.character:SetAttribute("VaultTier", vaultTier)
self.character:SetAttribute("VaultReason", v3)
table.clear(self._runUpSamples)
self:_stopAllAnimations()
self.isVaulting = true
self.vaultToken = (self.vaultToken or 0) + 1
local vaultToken = self.vaultToken
local Parent = a2.Parent
local inviswall = Parent and Parent:FindFirstChild("inviswall")
local Bottom = Parent and Parent:FindFirstChild("Bottom")
local HumanoidRootPart = self.character.HumanoidRootPart
self.vaultEntryCFrame = HumanoidRootPart.CFrame
self.activeVaultPoint = a2
self.activeVaultRequestId = a4
self.activeVaultWall = inviswall
self.activeVaultBottom = Bottom
self.activeVaultWallCollision = inviswall and inviswall.CanCollide
self.activeVaultBottomCollision = Bottom and Bottom.CanCollide
local v1 = a2.CFrame * CFrame.new(0, 2, -1)
self.vaultEvent:FireServer(a2, a3, a4, self.character, v1)
self.character:SetAttribute("ChainPullbackFacePoint", HumanoidRootPart.Position)
self.character:SetAttribute("ChainPullbackAxis", a2.CFrame.LookVector)
self:_setWalkSpeedInstant(0)
self.humanoid.JumpPower = 0
vaultCtrl.claim(self.humanoid, self.character)
local v4Pos = HumanoidRootPart.Position - v1.Position
local v5 = math.max(
Vector3.new(v4Pos.X, 0, v4Pos.Z).Magnitude
/ math.max((a3 and self.runSpeed or self.normalWalkSpeed) * (self:_getSpeedBoost()), 1),
0.016666666666666666
)
local u166 = self:_getWindupStride(a3)
local approachCompleted = true
if tweenRootAuthoritative then
approachCompleted = tweenRootAuthoritative(
HumanoidRootPart,
self.humanoid,
TweenInfo.new(v5, Enum.EasingStyle.Linear),
v1,
function()
return self.vaultToken == vaultToken and self.isVaulting
end
)
end
if approachCompleted and self.vaultToken == vaultToken and self.isVaulting then
local animName = "WalkingVaultAnimation"
if v2 then
animName = (math.random() < 0.5) and "RunningVaultAnimation" or "RunningVaultAnimation2"
end
if v2 then
task.delay(0.1, function()
self.fastvault:FireServer(self.player)
end)
if Crown.Settings["Vault Settings_Fast Vault"] == true then
pcall(function()
self.character:SetAttribute("vaultspeed", 2.0)
self.character:SetAttribute("speed", 30)
task.delay(1.0, function()
pcall(function()
if self.character then
self.character:SetAttribute("vaultspeed", nil)
self.character:SetAttribute("speed", nil)
end
end)
end)
end)
end
end
local v4Track = self.smartAnimations[animName] or self:_tryLoadSmartAnimation(animName)
self.activeVaultTrack = v4Track
if v4Track then
if inviswall then
inviswall.CanCollide = false
end
if Bottom then
Bottom.CanCollide = false
end
v4Track:GetMarkerReachedSignal("isvaulting"):Connect(function()
if self.vaultToken == vaultToken and self.isVaulting then
self.VaultCompleteEventpart1:FireServer(a4, self.character)
end
end)
if u166 and u166.IsPlaying then
u166:Stop(0.25)
end
local effectiveSpeed = math.clamp(speedFactor, 1.0, 2.5)
local baseAnimSpeed = 1.0
if v2 then
baseAnimSpeed = 1.0
elseif a3 then
baseAnimSpeed = 1.7
end
local animLen = v4Track.Length
if not animLen then
if v2 then
animLen = 0.525
elseif not a3 then
animLen = 1.417
else
animLen = 0.725
end
end
local expectedDuration = animLen / (baseAnimSpeed * effectiveSpeed)
local completed = false
local compConn
if v4Track.Completed and type(v4Track.Completed.Connect) == "function" then
compConn = v4Track.Completed:Connect(function()
completed = true
if compConn then
compConn:Disconnect()
compConn = nil
end
end)
end
v4Track:Play(baseAnimSpeed * effectiveSpeed, false)
local startClock = os.clock()
local maxSafetyWait = expectedDuration + 0.05
while not completed and (os.clock() - startClock) < maxSafetyWait do
RunService.Heartbeat:Wait()
end
if compConn then
compConn:Disconnect()
compConn = nil
end
if endlag > 0 then
task.wait(endlag)
end
if v4Track.Track and v4Track.Track.IsPlaying then
v4Track.Track:Stop(0.10)
end
end
if u166 and u166.IsPlaying then
u166:Stop(0.25)
end
if self.vaultToken ~= vaultToken then
return
end
if isNeverBlock then
self._lastVaultWindow = nil
self._lastVaultWindowUntil = nil
else
self._lastVaultWindow = Parent
self._lastVaultWindowUntil = os.clock() + (SV and SV.REPEAT_WINDOW_TIME or 1.0)
end
self.isVaulting = false
self.humanoid.JumpPower = 0
vaultCtrl.release(self.humanoid, self.character)
self:_finishVaultOrSlideSpeed(true)
task.delay(0.08, function()
if inviswall then
inviswall.CanCollide = true
end
if Bottom then
Bottom.CanCollide = true
end
end)
self.activeVaultTrack = nil
self.activeVaultPoint = nil
self.activeVaultWall = nil
self.activeVaultBottom = nil
if self.motherscript then
self.motherscript:SetAttribute("isVaulting", false)
end
self:_checkConditions()
if not isNeverBlock then
task.wait(0.05)
self.VaultCompleteEvent:FireServer(a2, false, a4, self.character)
end
return
end
if u166 and u166.IsPlaying then
u166:Stop(0.1)
end
if self.isVaulting and self.activeVaultRequestId == a4 then
self:_cancelVaultTraversal()
end
if self.vaultToken == vaultToken then
vaultCtrl.release(self.humanoid, self.character)
end
end
end
if not SAC._crownWrappedOnPallet then
SAC._crownWrappedOnPallet = function(self, a2, a3, a4)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
return SAC._origOnPalletSlide(self, a2, a3, a4)
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
return SAC._origOnPalletSlide(self, a2, a3, a4)
end
local isModActive = Crown.Settings["Vault Settings_Enabled"] == true
local speedFactor = tonumber(Crown.Settings["Vault Settings_Vault Speed"])
or tonumber(Crown.Settings["Vault Speed"])
or tonumber(Crown.Settings["Universal Obstacle Vault_Vault Speed Factor"])
or 1.0
local endlag = tonumber(Crown.Settings["Vault Settings_Vault Endlag (s)"])
or tonumber(Crown.Settings["Vault Endlag (s)"])
or 0.0
if not isModActive or (speedFactor == 1.0 and endlag == 0.0) then
return SAC._origOnPalletSlide(self, a2, a3, a4)
end
if self.isSlideingPallet or self.humanoidRootPart:HasTag("doing action") then
return
end
self:_stopAllAnimations()
local PrimaryPart = a2.Parent and a2.Parent.PrimaryPart
local v1Rev = not not a2:FindFirstChild("Reversed")
local inviswall = PrimaryPart and PrimaryPart:FindFirstChild("inviswall")
self.isSlideingPallet = true
self.characterspeed = self.character.HumanoidRootPart.Velocity.Magnitude
self.slideToken = (self.slideToken or 0) + 1
local slideToken = self.slideToken
self.slideEntryCFrame = self.character.HumanoidRootPart.CFrame
self.activeSlidePoint = a2
self.activeSlideRequestId = a4
self.activeSlideWall = inviswall
self.activeSlideWallCollision = inviswall and inviswall.CanCollide
self.character:SetAttribute("ChainPullbackFacePoint", self.character.HumanoidRootPart.Position)
self.character:SetAttribute("ChainPullbackAxis", a2.CFrame.LookVector)
self:_setWalkSpeedInstant(0)
self.humanoid.JumpPower = 0
vaultCtrl.claim(self.humanoid, self.character)
local u86 = self:_getWindupStride(a3)
local v2Target = a2.CFrame * CFrame.new(0.05, 0.9, 0.4)
local v3Diff = self.character.HumanoidRootPart.Position - v2Target.Position
local Magnitude = Vector3.new(v3Diff.X, 0, v3Diff.Z).Magnitude
local runSpeed = a3 and self.runSpeed or self.normalWalkSpeed
local v3Speed = runSpeed * self:_getSpeedBoost()
local approachCompleted = true
if tweenRootAuthoritative then
approachCompleted = tweenRootAuthoritative(
self.character.HumanoidRootPart,
self.humanoid,
TweenInfo.new(
math.max(Magnitude / math.max(v3Speed, 1), 0.016666666666666666),
Enum.EasingStyle.Linear
),
v2Target,
function()
return self.slideToken == slideToken and self.isSlideingPallet
end
)
end
if approachCompleted and self.slideToken == slideToken and self.isSlideingPallet then
local animName
if not v1Rev then
animName = not a3 and "RunningSlideWalkAnimation2" or "RunningSlideAnimation2"
else
animName = not a3 and "RunningSlideWalkAnimationRe2" or "RunningSlideAnimationReversed2"
end
local v4Track = self.smartAnimations[animName] or self:_tryLoadSmartAnimation(animName)
self.activeSlideTrack = v4Track
if v4Track then
if inviswall then
inviswall.CanCollide = false
end
if u86 and u86.IsPlaying then
u86:Stop(0.25)
end
local effectiveSpeed = math.clamp(speedFactor, 1.0, 2.5)
local baseAnimSpeed = 1.0
local animLen = v4Track.Length or 0.8
local expectedDuration = animLen / (baseAnimSpeed * effectiveSpeed)
local completed = false
local compConn
if v4Track.Completed and type(v4Track.Completed.Connect) == "function" then
compConn = v4Track.Completed:Connect(function()
completed = true
if compConn then
compConn:Disconnect()
compConn = nil
end
end)
end
v4Track:Play(baseAnimSpeed * effectiveSpeed, false)
local startClock = os.clock()
local maxSafetyWait = expectedDuration + 0.05
while not completed and (os.clock() - startClock) < maxSafetyWait do
RunService.Heartbeat:Wait()
end
if compConn then
compConn:Disconnect()
compConn = nil
end
if endlag > 0 then
task.wait(endlag)
end
if v4Track.Track and v4Track.Track.IsPlaying then
v4Track.Track:Stop(0.10)
end
end
if u86 and u86.IsPlaying then
u86:Stop(0.25)
end
if self.slideToken ~= slideToken then
return
end
self.isSlideingPallet = false
self.humanoid.JumpPower = 0
vaultCtrl.release(self.humanoid, self.character)
self:_finishVaultOrSlideSpeed(false)
task.delay(0.08, function()
if inviswall then
inviswall.CanCollide = true
end
end)
self.activeSlideTrack = nil
self.activeSlidePoint = nil
self.activeSlideWall = nil
if self.motherscript then
self.motherscript:SetAttribute("isSliding", false)
end
self:_checkConditions()
return
end
if u86 and u86.IsPlaying then
u86:Stop(0.1)
end
if self.slideToken == slideToken then
self.isSlideingPallet = false
vaultCtrl.release(self.humanoid, self.character)
end
end
end
SAC._onVaultAnimation = SAC._crownWrappedOnVault
SAC._onPalletSlide = SAC._crownWrappedOnPallet
end)
traversalHooksInstalled = (cachedSV ~= nil or cachedSAC ~= nil or cachedAL ~= nil or cachedSP ~= nil)
end
local sacWatchdogConn = RunService.Heartbeat:Connect(function()
if Crown._Unloaded or Crown._Teleporting then
if traversalHooksInstalled then
uninstallModuleHooks()
end
if vaultCtrl.claimedLook or vaultCtrl.claimedRotate then
local char = LocalPlayer and LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
vaultCtrl.release(hum, char)
end
return
end
local vaultEnabled = Crown.Settings["Vault Settings_Enabled"] == true
local ready = vaultEnabled and isTraversalGameplayReady()
if ready then
local now = os.clock()
if not traversalHooksInstalled or (now - lastTraversalSync) >= 1.5 then
lastTraversalSync = now
installModuleHooks()
if Crown.IsPremium == true and isSettingActive("Vault Settings", "Never Block") == true then
ensureVaultNamecallHook()
end
end
elseif traversalHooksInstalled then
uninstallModuleHooks()
end
if vaultCtrl.claimedLook or vaultCtrl.claimedRotate then
local char = LocalPlayer and LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local cam = workspace.CurrentCamera
local inCutscene = cam and cam.CameraType == Enum.CameraType.Scriptable
local notInGame = not isInActiveGameTeam(LocalPlayer)
local playerIsKiller = isKiller(LocalPlayer)
local doingNativeAction = hrp and CollectionService and CollectionService:HasTag(hrp, "doing action")
if playerIsKiller or notInGame then
vaultCtrl.release(hum, char)
elseif inCutscene or doingNativeAction then
vaultCtrl.claimedLook = false
vaultCtrl.claimedRotate = false
vaultCtrl.origAutoRotate = nil
elseif not ready then
vaultCtrl.release(hum, char)
end
end
end)
table.insert(Crown.Connections, sacWatchdogConn)
function Crown.ToggleObstacleTraversal(state)
setOpt("Vault Settings_Enabled", state == true)
if state then
if isTraversalGameplayReady() then
installModuleHooks()
if Crown.IsPremium == true and isSettingActive("Vault Settings", "Never Block") == true then
ensureVaultNamecallHook()
end
end
toastMsg(
"Obstacle Traversal Active",
"Fast Vault, Always Vault, and Never Block enabled.",
"Info",
2.2
)
else
uninstallModuleHooks()
if vaultCtrl.claimedLook or vaultCtrl.claimedRotate then
local char = LocalPlayer and LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
vaultCtrl.release(hum, char)
end
toastMsg(
"Obstacle Traversal Disabled",
"Default vault and obstacle mechanics restored.",
"Info",
2.0
)
end
end
Crown.ToggleVaultSettings = Crown.ToggleObstacleTraversal
end
