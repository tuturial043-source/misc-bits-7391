-- RICK module: InitSkillCheck (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local RunService = E.RunService
local UserInputService = E.UserInputService
local getPosition = E.getPosition
local isGeneratorModel = E.isGeneratorModel
local isKiller = E.isKiller
local isPhoneClient = E.isPhoneClient
return function()
local VirtualInputManager = nil
pcall(function()
VirtualInputManager = game:GetService("VirtualInputManager")
end)
local VirtualUser = nil
pcall(function()
VirtualUser = game:GetService("VirtualUser")
end)
local ownScriptEnv = getfenv and getfenv(1) or nil
local function noModifierDown()
return false
end
local cachedKeybindsCfg = nil
local function getKeybindsConfig()
if cachedKeybindsCfg ~= nil then
return cachedKeybindsCfg or nil
end
local ok, res = pcall(function()
local rep = game:GetService("ReplicatedStorage")
local mod = rep:FindFirstChild("Modules")
local surv = mod and mod:FindFirstChild("Survivors")
local kc = surv and surv:FindFirstChild("KeybindsConfig")
if kc then
return require(kc)
end
end)
if ok and type(res) == "table" then
cachedKeybindsCfg = res
return res
end
cachedKeybindsCfg = false
return nil
end
local MOUSE_BIND_INDEX = { MouseButton1 = 0, MouseButton2 = 1, MouseButton3 = 2 }
local MOUSE_BIND_ENUM = {
MouseButton1 = Enum.UserInputType.MouseButton1,
MouseButton2 = Enum.UserInputType.MouseButton2,
MouseButton3 = Enum.UserInputType.MouseButton3,
}
local bindEntryCache = {}
local function makeBindEntry(rawVal)
local keyStr = nil
if typeof(rawVal) == "EnumItem" then
if rawVal.EnumType == Enum.KeyCode and rawVal ~= Enum.KeyCode.Unknown then
keyStr = rawVal.Name
elseif rawVal.EnumType == Enum.UserInputType and MOUSE_BIND_INDEX[rawVal.Name] ~= nil then
keyStr = rawVal.Name
end
elseif type(rawVal) == "string" and rawVal ~= "" then
keyStr = rawVal
end
if not keyStr then
return nil
end
local cached = bindEntryCache[keyStr]
if cached ~= nil then
return cached or nil
end
local mouseIdx = MOUSE_BIND_INDEX[keyStr]
if mouseIdx ~= nil then
local uiType = MOUSE_BIND_ENUM[keyStr]
local entry = {
name = keyStr,
kind = "Mouse",
keyCode = Enum.KeyCode.Unknown,
userInputType = uiType,
mouseBtn = mouseIdx,
fakeInput = {
KeyCode = Enum.KeyCode.Unknown,
UserInputType = uiType,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.zero,
Delta = Vector3.zero,
IsModifierKeyDown = noModifierDown,
},
}
bindEntryCache[keyStr] = entry
return entry
end
local okKc, kc = pcall(function()
return Enum.KeyCode[keyStr]
end)
if okKc and typeof(kc) == "EnumItem" and kc ~= Enum.KeyCode.Unknown then
local isPad = (string.sub(keyStr, 1, 6) == "Button")
or (string.sub(keyStr, 1, 4) == "DPad")
or (string.sub(keyStr, 1, 10) == "Thumbstick")
local uiType = isPad and Enum.UserInputType.Gamepad1 or Enum.UserInputType.Keyboard
local entry = {
name = keyStr,
kind = isPad and "Pad" or "Key",
keyCode = kc,
userInputType = uiType,
fakeInput = {
KeyCode = kc,
UserInputType = uiType,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.zero,
Delta = Vector3.zero,
IsModifierKeyDown = noModifierDown,
},
}
bindEntryCache[keyStr] = entry
return entry
end
bindEntryCache[keyStr] = false
return nil
end
local function resolveSkillCheckBinds(includePad)
local binds = {}
local seen = {}
local function addRaw(rawVal)
local entry = makeBindEntry(rawVal)
if entry and not seen[entry.name] then
seen[entry.name] = true
table.insert(binds, entry)
end
end
local cfg = getKeybindsConfig()
if cfg and type(cfg.getRaw) == "function" then
local okRaw, rawKb = pcall(cfg.getRaw, "skillcheck")
if okRaw and rawKb then
addRaw(rawKb)
end
end
if LocalPlayer then
addRaw(LocalPlayer:GetAttribute("kb_skillcheck"))
end
if cfg and cfg.Keybinds and cfg.Keybinds.skillcheck then
local b = cfg.Keybinds.skillcheck
if typeof(b) == "EnumItem" or type(b) == "string" then
addRaw(b)
elseif type(b) == "table" then
for _, k in pairs(b) do
addRaw(k)
end
end
end
addRaw("Space")
if includePad then
if cfg and type(cfg.getPadRaw) == "function" then
local okPad, rawPad = pcall(cfg.getPadRaw, "skillcheck")
if okPad and rawPad then
addRaw(rawPad)
end
end
if LocalPlayer then
addRaw(LocalPlayer:GetAttribute("pad_skillcheck"))
end
addRaw("ButtonL1")
addRaw("ButtonX")
end
return binds
end
local function selectMatchingBinds(binds)
local cfg = getKeybindsConfig()
local matchesFn = (cfg and type(cfg.matches) == "function") and cfg.matches or nil
if not matchesFn then
return binds, false
end
local matched = {}
for _, entry in ipairs(binds) do
local ok, hit = pcall(matchesFn, "skillcheck", entry.fakeInput)
if ok and hit then
table.insert(matched, entry)
end
end
if #matched > 0 then
return matched, true
end
return binds, false
end
local isKingsScourgeActive = false
local kingsScourgeStartTime = 0
pcall(function()
local rep = game:GetService("ReplicatedStorage")
local rem = rep:FindFirstChild("Remotes")
local kp = rem and rem:FindFirstChild("KillerPerks")
local ks = kp and kp:FindFirstChild("kingscourge")
if ks then
local startEv = ks:FindFirstChild("KingScourgeStart")
if startEv then
table.insert(
Crown.Connections,
startEv.OnClientEvent:Connect(function()
if Crown._Unloaded then
return
end
isKingsScourgeActive = true
kingsScourgeStartTime = os.clock()
end)
)
end
local endEv = ks:FindFirstChild("KingScourgeEnd")
if endEv then
table.insert(
Crown.Connections,
endEv.OnClientEvent:Connect(function()
if Crown._Unloaded then
return
end
isKingsScourgeActive = false
end)
)
end
end
end)
local lastKillerScourgeCheck = 0
local cachedKillerHasScourge = false
local function checkKillerHasScourge()
local now = os.clock()
if now - lastKillerScourgeCheck < 3.0 then
return cachedKillerHasScourge
end
lastKillerScourgeCheck = now
for _, p in ipairs(Players:GetPlayers()) do
local char = p.Character
if
char
and (
char:FindFirstChild("King's Scourge", true)
or (
p.Team
and string.find(string.lower(p.Team.Name), "killer")
and p:FindFirstChild("King's Scourge", true)
)
)
then
cachedKillerHasScourge = true
return true
end
end
cachedKillerHasScourge = false
return false
end
local lastHighProgGenCheck = 0
local cachedNearHighProgGen = false
local function isGenModelHighProgress(desc, rootPos)
if not isGeneratorModel(desc) then
return false
end
local pos = getPosition(desc)
if pos and (pos - rootPos).Magnitude <= 15 then
local prog = desc:GetAttribute("RepairProgress") or desc:GetAttribute("Progress")
if not prog then
local c = desc:FindFirstChild("RepairProgress") or desc:FindFirstChild("Progress")
if c and c:IsA("ValueBase") then
prog = c.Value
end
end
local n = tonumber(prog)
if n and (n >= 80 or (n <= 1.01 and n >= 0.80)) then
return true
end
end
return false
end
local function isNearHighProgressGen()
local now = os.clock()
if now - lastHighProgGenCheck < 0.25 then
return cachedNearHighProgGen
end
lastHighProgGenCheck = now
local char = LocalPlayer and LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root then
cachedNearHighProgGen = false
return false
end
local map = workspace:FindFirstChild("Map")
or workspace:FindFirstChild("CurrentMap")
or workspace:FindFirstChild("map")
if not map then
cachedNearHighProgGen = false
return false
end
local rootPos = root.Position
local sharedGens = (Crown._CachedMap == map) and Crown._CachedGenerators
if sharedGens then
for _, gen in ipairs(sharedGens) do
if isGenModelHighProgress(gen, rootPos) then
cachedNearHighProgGen = true
return true
end
end
else
for _, desc in ipairs(map:GetDescendants()) do
if isGenModelHighProgress(desc, rootPos) then
cachedNearHighProgGen = true
return true
end
end
end
cachedNearHighProgGen = false
return false
end
local function isKingsScourgeEngaged()
if isKingsScourgeActive then
if os.clock() - kingsScourgeStartTime < 25 then
return true
else
isKingsScourgeActive = false
end
end
if (cachedKillerHasScourge or checkKillerHasScourge()) and isNearHighProgressGen() then
return true
end
return false
end
local isInputHeld = false
local pressGeneration = 0
local heldKeyCodes = {}
local heldMouseButtons = {}
local heldVirtualSpace = false
local function releaseInputs()
if not isInputHeld then
return
end
isInputHeld = false
local keysToRelease = heldKeyCodes
local miceToRelease = heldMouseButtons
local relVirtSpace = heldVirtualSpace
heldKeyCodes = {}
heldMouseButtons = {}
heldVirtualSpace = false
pcall(function()
if VirtualInputManager then
for _, kc in ipairs(keysToRelease) do
VirtualInputManager:SendKeyEvent(false, kc, false, game)
end
if VirtualInputManager.SendMouseButtonEvent then
for _, mb in ipairs(miceToRelease) do
VirtualInputManager:SendMouseButtonEvent(mb.x, mb.y, mb.btn, false, game, 1)
end
end
end
if relVirtSpace and VirtualUser then
VirtualUser:SetKeyUp("0x20")
end
end)
end
local activePromptGui, activeCheckObj, activeLineObj, activeGoalObj, activeTrapGoalObj, activeTrapPerfectObj =
nil, nil, nil, nil, nil, nil
local activeIsTrapSkill = false
local activePrevGoalRot = nil
local function isCheckConsumed()
if not activeCheckObj or not activeCheckObj.Parent or not activeCheckObj.Visible then
return true
end
if activePromptGui and activePromptGui:IsA("LayerCollector") and not activePromptGui.Enabled then
return true
end
local gObj = (
activeIsTrapSkill
and ((activeTrapPerfectObj and activeTrapPerfectObj.Visible and activeTrapPerfectObj) or activeTrapGoalObj)
) or activeGoalObj
if gObj and activePrevGoalRot and math.abs(gObj.Rotation - activePrevGoalRot) > 0.5 then
return true
end
return false
end
local function isOwnConnection(fn)
if not ownScriptEnv or type(fn) ~= "function" then
return false
end
local okEnv, fEnv = pcall(getfenv, fn)
return okEnv and fEnv == ownScriptEnv
end
local canaryTarget = nil
local canarySeen = false
local vimWatchKey = nil
local vimWatchType = nil
local vimWatchSeen = false
table.insert(
Crown.Connections,
UserInputService.InputBegan:Connect(function(inputObj, gpe)
if Crown._Unloaded then
return
end
if canaryTarget and inputObj == canaryTarget then
canarySeen = true
elseif not gpe and inputObj then
if vimWatchKey and inputObj.KeyCode == vimWatchKey then
vimWatchSeen = true
elseif vimWatchType and inputObj.UserInputType == vimWatchType then
vimWatchSeen = true
end
end
end)
)
local function isGuiObjVisible(obj)
local cur = obj
while cur and not cur:IsA("PlayerGui") do
if cur:IsA("GuiObject") and not cur.Visible then
return false
elseif cur:IsA("LayerCollector") and not cur.Enabled then
return false
end
cur = cur.Parent
end
return cur ~= nil
end
local function isMobileClientMode()
local plat = LocalPlayer and LocalPlayer:GetAttribute("platform")
if plat == "Mobile" then
return true
elseif plat == "PC" or plat == "Console" then
return activePromptGui ~= nil and activePromptGui.Name == "SkillCheckPromptGui-mob"
end
return isPhoneClient()
end
local function safeGetSignal(inst, propName)
if not inst then
return nil
end
local ok, sig = pcall(function()
return inst[propName]
end)
if ok and sig ~= nil then
return sig
end
return nil
end
local function collectMobileCheckButtons(allowHiddenFallback)
local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
if not pg then
return {}
end
local btns, seen = {}, {}
local function tryAdd(inst, requireVisible)
if
inst
and not seen[inst]
and inst:IsA("GuiObject")
and ((not requireVisible) or isGuiObjVisible(inst))
then
seen[inst] = true
table.insert(btns, inst)
end
end
local function tryAddBranch(root, requireVisible)
if not root then
return
end
if root:IsA("GuiButton") then
tryAdd(root, requireVisible)
end
for _, desc in ipairs(root:GetDescendants()) do
if desc:IsA("GuiButton") then
tryAdd(desc, requireVisible)
end
end
if not root:IsA("GuiButton") then
tryAdd(root, requireVisible)
end
end
local names = activeIsTrapSkill and { "beartrapfreeyourself", "check", "skillcheck", "SkillCheck" }
or { "check", "skillcheck", "SkillCheck", "beartrapfreeyourself" }
local mobGui = pg:FindFirstChild("Survivor-mob")
local mobGuiActive = mobGui and ((not mobGui:IsA("LayerCollector")) or mobGui.Enabled)
local controls = mobGui and mobGui:FindFirstChild("Controls")
local action = (controls and controls:FindFirstChild("action"))
or (mobGui and mobGui:FindFirstChild("action", true))
if mobGui and mobGuiActive then
if action then
tryAdd(action, true)
for _, nm in ipairs(names) do
tryAddBranch(action:FindFirstChild(nm), true)
end
end
for _, nm in ipairs(names) do
tryAddBranch(mobGui:FindFirstChild(nm, true), true)
end
end
if activePromptGui and activePromptGui.Parent then
for _, desc in ipairs(activePromptGui:GetDescendants()) do
if desc:IsA("GuiButton") then
tryAdd(desc, true)
end
end
end
if #btns == 0 and allowHiddenFallback and mobGui and mobGuiActive then
if action then
tryAdd(action, false)
for _, nm in ipairs(names) do
tryAddBranch(action:FindFirstChild(nm), false)
end
end
for _, nm in ipairs(names) do
tryAddBranch(mobGui:FindFirstChild(nm, true), false)
end
end
return btns
end
local function hasSkillCheckUpvalue(fn, cfg, depth, visited)
if type(fn) ~= "function" or depth > 2 then
return false
end
if visited[fn] then
return false
end
visited[fn] = true
if depth == 0 and getfenv then
local eOk, fEnv = pcall(getfenv, fn)
local scr = eOk and type(fEnv) == "table" and rawget(fEnv, "script") or nil
if typeof(scr) == "Instance" and string.find(string.lower(scr.Name), "skillcheck") then
return true
end
end
local getup = (typeof(getupvalues) == "function" and getupvalues)
or (debug and typeof(debug.getupvalues) == "function" and debug.getupvalues)
if not getup then
return false
end
local ok, upvs = pcall(getup, fn)
if not ok or type(upvs) ~= "table" then
return false
end
for _, v in pairs(upvs) do
if
(activeCheckObj and v == activeCheckObj)
or (activeLineObj and v == activeLineObj)
or (activeGoalObj and v == activeGoalObj)
or (activeTrapGoalObj and v == activeTrapGoalObj)
or (activeTrapPerfectObj and v == activeTrapPerfectObj)
or (activePromptGui and v == activePromptGui)
or (cfg and v == cfg)
then
return true
elseif typeof(v) == "Instance" and v:IsA("RemoteEvent") and string.find(string.lower(v.Name), "skill") then
return true
elseif depth < 2 and type(v) == "function" then
if hasSkillCheckUpvalue(v, cfg, depth + 1, visited) then
return true
end
end
end
return false
end
local function isSkillCheckConn(conn)
local fn = conn and conn.Function
if type(fn) ~= "function" then
return false
end
return hasSkillCheckUpvalue(fn, getKeybindsConfig(), 0, {})
end
local function fireSignalChannel(signalObj, skipOwnEnv, forceFireSignal, directOnly, ...)
if not signalObj then
return false, false
end
local dispatched = false
local matchedDirect = false
if typeof(getconnections) == "function" then
local ok, conns = pcall(getconnections, signalObj)
if ok and type(conns) == "table" then
local directConns, otherConns = {}, {}
for _, conn in ipairs(conns) do
if conn and (conn.Enabled ~= false) and (conn.Connected ~= false) then
local fn = conn.Function
if not (skipOwnEnv and isOwnConnection(fn)) then
if isSkillCheckConn(conn) then
table.insert(directConns, conn)
elseif not directOnly then
table.insert(otherConns, conn)
end
end
end
end
local function invokeConnList(list, markDirect, ...)
for _, conn in ipairs(list) do
if isCheckConsumed() then
return true
end
local fn = conn.Function
local connCalled = false
if type(fn) == "function" and not (forceFireSignal and conn.Fire) then
if pcall(fn, ...) then
connCalled = true
dispatched = true
if markDirect then
matchedDirect = true
end
end
end
if not connCalled and conn.Fire then
if pcall(conn.Fire, conn, ...) then
dispatched = true
if markDirect then
matchedDirect = true
end
end
end
end
return false
end
if invokeConnList(directConns, true, ...) then
return true, true
end
if not directOnly and not matchedDirect then
if invokeConnList(otherConns, false, ...) then
return true, false
end
end
end
end
if
not directOnly
and (forceFireSignal or not dispatched)
and not matchedDirect
and not isCheckConsumed()
and typeof(firesignal) == "function"
then
if pcall(firesignal, signalObj, ...) then
dispatched = true
end
end
return dispatched, matchedDirect
end
local function dispatchInputBegan(entries, isVerifiedMatch, forceRetry)
local dispatchedAny = false
local limit = isVerifiedMatch and 1 or #entries
for idx = 1, limit do
local entry = entries[idx]
local fakeInput = entry and entry.fakeInput
if fakeInput then
if not forceRetry and isCheckConsumed() then
return true
end
local sigDelivered = false
if typeof(firesignal) == "function" then
canaryTarget = fakeInput
canarySeen = false
local okSig = pcall(firesignal, UserInputService.InputBegan, fakeInput, false)
canaryTarget = nil
if okSig then
dispatchedAny = true
if canarySeen then
sigDelivered = true
end
end
end
if (forceRetry or not sigDelivered) and typeof(getconnections) == "function" then
local okConns, conns = pcall(getconnections, UserInputService.InputBegan)
if okConns and type(conns) == "table" then
for _, conn in ipairs(conns) do
if not forceRetry and isCheckConsumed() then
return true
end
if conn and (conn.Enabled ~= false) and (conn.Connected ~= false) then
local fn = conn.Function
if not isOwnConnection(fn) then
local fired = false
if forceRetry then
if type(fn) == "function" and pcall(fn, fakeInput, false) then
fired = true
elseif conn.Fire and pcall(conn.Fire, conn, fakeInput, false) then
fired = true
end
else
if conn.Fire and pcall(conn.Fire, conn, fakeInput, false) then
fired = true
elseif type(fn) == "function" and pcall(fn, fakeInput, false) then
fired = true
end
end
if fired then
dispatchedAny = true
end
end
end
end
end
end
if isVerifiedMatch then
break
end
end
end
return dispatchedAny
end
local function dispatchMobileButtons(btns, forceRetry)
btns = btns or collectMobileCheckButtons(isMobileClientMode())
if #btns == 0 then
return false, false
end
local touchedAny = false
local matchedAnyDirect = false
local function tryDirectSignal(sig, ...)
if not sig or isCheckConsumed() then
return false
end
local dispatched, matchedDirect = fireSignalChannel(sig, false, forceRetry, true, ...)
if dispatched then
touchedAny = true
end
if matchedDirect then
matchedAnyDirect = true
return true
end
return false
end
local function tryConnSignal(sig, isCxxSafe, ...)
if not sig or isCheckConsumed() then
return
end
local dispatched, matchedDirect =
fireSignalChannel(sig, false, (forceRetry and isCxxSafe) or false, false, ...)
if dispatched then
touchedAny = true
end
if matchedDirect then
matchedAnyDirect = true
end
end
for _, mobBtn in ipairs(btns) do
if isCheckConsumed() then
return true, matchedAnyDirect
end
local cPos = mobBtn.AbsolutePosition + (mobBtn.AbsoluteSize * 0.5)
local px, py = math.floor(cPos.X + 0.5), math.floor(cPos.Y + 0.5)
local touchInput = {
KeyCode = Enum.KeyCode.Unknown,
UserInputType = Enum.UserInputType.Touch,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.new(cPos.X, cPos.Y, 0),
Delta = Vector3.zero,
IsModifierKeyDown = noModifierDown,
}
local m1DownSig = safeGetSignal(mobBtn, "MouseButton1Down")
local actSig = safeGetSignal(mobBtn, "Activated")
local tapSig = safeGetSignal(mobBtn, "TouchTap")
local m1ClickSig = safeGetSignal(mobBtn, "MouseButton1Click")
local ibSig = safeGetSignal(mobBtn, "InputBegan")
local m1UpSig = safeGetSignal(mobBtn, "MouseButton1Up")
if tryDirectSignal(m1DownSig, px, py) then
break
end
if tryDirectSignal(actSig, touchInput, 0) then
break
end
if tryDirectSignal(tapSig, { Vector2.new(cPos.X, cPos.Y) }, false) then
break
end
if tryDirectSignal(m1ClickSig) then
break
end
if tryDirectSignal(ibSig, touchInput) then
break
end
if tryDirectSignal(m1UpSig, px, py) then
break
end
end
if (forceRetry or not matchedAnyDirect) and not isCheckConsumed() then
for _, mobBtn in ipairs(btns) do
if isCheckConsumed() then
return true, matchedAnyDirect
end
local cPos = mobBtn.AbsolutePosition + (mobBtn.AbsoluteSize * 0.5)
local px, py = math.floor(cPos.X + 0.5), math.floor(cPos.Y + 0.5)
local touchInput = {
KeyCode = Enum.KeyCode.Unknown,
UserInputType = Enum.UserInputType.Touch,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.new(cPos.X, cPos.Y, 0),
Delta = Vector3.zero,
IsModifierKeyDown = noModifierDown,
}
local mouseInput = {
KeyCode = Enum.KeyCode.Unknown,
UserInputType = Enum.UserInputType.MouseButton1,
UserInputState = Enum.UserInputState.Begin,
Position = Vector3.new(cPos.X, cPos.Y, 0),
Delta = Vector3.zero,
IsModifierKeyDown = noModifierDown,
}
local actSig = safeGetSignal(mobBtn, "Activated")
local tapSig = safeGetSignal(mobBtn, "TouchTap")
local m1ClickSig = safeGetSignal(mobBtn, "MouseButton1Click")
local m1DownSig = safeGetSignal(mobBtn, "MouseButton1Down")
local m1UpSig = safeGetSignal(mobBtn, "MouseButton1Up")
local ibSig = safeGetSignal(mobBtn, "InputBegan")
if not forceRetry then
tryConnSignal(m1DownSig, true, px, py)
tryConnSignal(actSig, false, touchInput, 0)
tryConnSignal(tapSig, true, { Vector2.new(cPos.X, cPos.Y) }, false)
tryConnSignal(m1ClickSig, true)
tryConnSignal(ibSig, false, touchInput)
tryConnSignal(m1UpSig, true, px, py)
elseif forceRetry then
tryConnSignal(ibSig, false, mouseInput)
end
if not isCheckConsumed() and typeof(firesignal) == "function" then
if m1DownSig and (forceRetry or not touchedAny) then
if pcall(firesignal, m1DownSig, px, py) then
touchedAny = true
end
end
if actSig then
if pcall(firesignal, actSig) then
touchedAny = true
end
end
if forceRetry or not touchedAny then
if tapSig then
pcall(firesignal, tapSig, { Vector2.new(cPos.X, cPos.Y) }, false)
end
if m1ClickSig then
pcall(firesignal, m1ClickSig)
end
if m1UpSig then
pcall(firesignal, m1UpSig, px, py)
end
end
end
end
end
local touchBtn = nil
for _, b in ipairs(btns) do
if b:IsA("GuiButton") and isGuiObjVisible(b) and b.AbsoluteSize.X > 1 and b.AbsoluteSize.Y > 1 then
touchBtn = b
break
end
end
if not touchBtn then
for _, b in ipairs(btns) do
if isGuiObjVisible(b) and b.AbsoluteSize.X > 1 and b.AbsoluteSize.Y > 1 then
touchBtn = b
break
end
end
end
if touchBtn and (forceRetry or not matchedAnyDirect) and not isCheckConsumed() and VirtualInputManager then
local cPos = touchBtn.AbsolutePosition + (touchBtn.AbsoluteSize * 0.5)
local sg = touchBtn:FindFirstAncestorWhichIsA("ScreenGui")
local inset = Vector2.zero
if sg and not sg.IgnoreGuiInset and GuiService then
local ok, gi = pcall(function()
return GuiService:GetGuiInset()
end)
if ok and gi then
inset = gi
end
end
local sx = math.floor(cPos.X + inset.X + 0.5)
local sy = math.floor(cPos.Y + inset.Y + 0.5)
if VirtualInputManager.SendTouchEvent then
local tid = forceRetry and 0 or 1
if
pcall(function()
VirtualInputManager:SendTouchEvent(tid, 0, sx, sy)
task.delay(0.01, function()
pcall(function()
VirtualInputManager:SendTouchEvent(tid, 2, sx, sy)
end)
end)
end)
then
touchedAny = true
end
end
if forceRetry and VirtualInputManager.SendMouseButtonEvent then
pcall(function()
VirtualInputManager:SendMouseButtonEvent(sx, sy, 0, true, game, 1)
task.delay(0.01, function()
pcall(function()
VirtualInputManager:SendMouseButtonEvent(sx, sy, 0, false, game, 1)
end)
end)
end)
end
end
return touchedAny, matchedAnyDirect
end
local function triggerSkillCheckInput(forceRetry)
if isInputHeld then
releaseInputs()
end
isInputHeld = true
pressGeneration = pressGeneration + 1
local myGen = pressGeneration
local padConnected = UserInputService.GamepadEnabled
local binds = resolveSkillCheckBinds(padConnected)
local targetEntries, isVerifiedMatch = selectMatchingBinds(binds)
local mobPlat = isMobileClientMode()
local mobBtns = collectMobileCheckButtons(mobPlat)
local hasVisibleMobBtn = false
for _, b in ipairs(mobBtns) do
if isGuiObjVisible(b) then
hasVisibleMobBtn = true
break
end
end
local isMobClient = mobPlat or hasVisibleMobBtn
if isMobClient then
local mobDispatched, matchedMobDirect = false, false
if #mobBtns > 0 then
mobDispatched, matchedMobDirect = dispatchMobileButtons(mobBtns, forceRetry)
end
if not isCheckConsumed() and not matchedMobDirect then
local ibDispatched = dispatchInputBegan(targetEntries, isVerifiedMatch, forceRetry)
if
not isCheckConsumed()
and (forceRetry or (not mobDispatched and not ibDispatched))
and VirtualInputManager
then
for _, entry in ipairs(targetEntries) do
if isCheckConsumed() then
break
end
if entry.kind ~= "Mouse" then
if
pcall(
VirtualInputManager.SendKeyEvent,
VirtualInputManager,
true,
entry.keyCode,
false,
game
)
then
table.insert(heldKeyCodes, entry.keyCode)
end
end
end
end
end
else
local vimObservedSync = false
local wantsVirtualSpace = false
local dispatchLimit = isVerifiedMatch and 1 or #targetEntries
for idx = 1, dispatchLimit do
local entry = targetEntries[idx]
if entry and (padConnected or entry.kind ~= "Pad") then
if entry.kind == "Mouse" then
if VirtualInputManager and VirtualInputManager.SendMouseButtonEvent then
local mp = UserInputService:GetMouseLocation()
local mx, my = math.floor(mp.X + 0.5), math.floor(mp.Y + 0.5)
vimWatchKey = nil
vimWatchType = entry.userInputType
vimWatchSeen = false
if
pcall(
VirtualInputManager.SendMouseButtonEvent,
VirtualInputManager,
mx,
my,
entry.mouseBtn,
true,
game,
1
)
then
table.insert(heldMouseButtons, { x = mx, y = my, btn = entry.mouseBtn })
end
vimWatchType = nil
if vimWatchSeen then
vimObservedSync = true
end
end
else
if entry.keyCode == Enum.KeyCode.Space then
wantsVirtualSpace = true
end
if VirtualInputManager then
vimWatchKey = entry.keyCode
vimWatchType = nil
vimWatchSeen = false
if
pcall(
VirtualInputManager.SendKeyEvent,
VirtualInputManager,
true,
entry.keyCode,
false,
game
)
then
table.insert(heldKeyCodes, entry.keyCode)
end
vimWatchKey = nil
if vimWatchSeen then
vimObservedSync = true
end
end
end
end
end
if padConnected and VirtualInputManager then
if
pcall(
VirtualInputManager.SendKeyEvent,
VirtualInputManager,
true,
Enum.KeyCode.ButtonX,
false,
game
)
then
table.insert(heldKeyCodes, Enum.KeyCode.ButtonX)
end
end
if wantsVirtualSpace and VirtualUser and not vimObservedSync and not isCheckConsumed() then
pcall(function()
VirtualUser:CaptureController()
VirtualUser:SetKeyDown("0x20")
heldVirtualSpace = true
end)
end
if forceRetry or (not vimObservedSync and not isCheckConsumed()) then
dispatchInputBegan(targetEntries, isVerifiedMatch, forceRetry)
end
if hasVisibleMobBtn and not isCheckConsumed() then
dispatchMobileButtons(mobBtns, forceRetry)
end
end
task.delay(0.015, function()
if pressGeneration == myGen then
releaseInputs()
end
end)
end
local PROMPT_GUI_NAMES = { "SkillCheckPromptGui", "SkillCheckPromptGui-mob", "SkillCheckPromptGui-con" }
local cachedPromptGui, cachedCheck, cachedLine, cachedGoal, cachedTrapGoal, cachedTrapPerfect =
nil, nil, nil, nil, nil, nil
local function resolvePromptChildren(promptGui)
if not promptGui then
return nil
end
if promptGui:IsA("LayerCollector") and not promptGui.Enabled then
return nil
end
local check = promptGui:FindFirstChild("Check") or promptGui:FindFirstChild("Check", true)
if not check then
return nil
end
local line = check:FindFirstChild("Line")
if not line then
return nil
end
return promptGui,
check,
line,
check:FindFirstChild("Goal"),
check:FindFirstChild("TrapGoal"),
check:FindFirstChild("TrapPerfect")
end
local function getCheckElements()
if
cachedCheck
and cachedCheck.Parent
and cachedLine
and cachedLine.Parent
and cachedCheck.Visible
and (not cachedPromptGui or not cachedPromptGui:IsA("LayerCollector") or cachedPromptGui.Enabled)
then
return cachedPromptGui, cachedCheck, cachedLine, cachedGoal, cachedTrapGoal, cachedTrapPerfect
end
local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
if not pg then
return nil
end
local fbGui, fbCheck, fbLine, fbGoal, fbTrapGoal, fbTrapPerfect = nil, nil, nil, nil, nil, nil
for _, guiName in ipairs(PROMPT_GUI_NAMES) do
local pGui = pg:FindFirstChild(guiName)
if pGui then
local rGui, chk, ln, gl, tGl, tPf = resolvePromptChildren(pGui)
if chk and ln then
if chk.Visible then
cachedPromptGui, cachedCheck, cachedLine, cachedGoal, cachedTrapGoal, cachedTrapPerfect =
rGui, chk, ln, gl, tGl, tPf
return rGui, chk, ln, gl, tGl, tPf
elseif not fbCheck then
fbGui, fbCheck, fbLine, fbGoal, fbTrapGoal, fbTrapPerfect = rGui, chk, ln, gl, tGl, tPf
end
end
end
end
if fbCheck then
cachedPromptGui, cachedCheck, cachedLine, cachedGoal, cachedTrapGoal, cachedTrapPerfect =
fbGui, fbCheck, fbLine, fbGoal, fbTrapGoal, fbTrapPerfect
return fbGui, fbCheck, fbLine, fbGoal, fbTrapGoal, fbTrapPerfect
end
return nil
end
local isCheckActive = false
local currentTargetMode = "Perfect"
local hasTriggered = false
local lastGoalAngle = -9999
local lastWasTrapPerfect = nil
local lastLineRot = nil
local lastHitTime = 0
local retriedAfterTrigger = false
local prevLineMoving = false
local prevCycleScourge = false
local function resetCheckState()
Crown._InstantGoal = nil
isCheckActive = false
hasTriggered = false
retriedAfterTrigger = false
prevLineMoving = false
prevCycleScourge = false
lastGoalAngle = -9999
lastWasTrapPerfect = nil
lastLineRot = nil
lastHitTime = 0
activePromptGui = nil
activeCheckObj = nil
activeLineObj = nil
activeGoalObj = nil
activeTrapGoalObj = nil
activeTrapPerfectObj = nil
activeIsTrapSkill = false
activePrevGoalRot = -9999
releaseInputs()
end
local function rollChance(settingKey, fallbackKey, defaultPct)
local pct = tonumber(Crown.Settings[settingKey])
if pct == nil and fallbackKey then
pct = tonumber(Crown.Settings[fallbackKey])
end
if pct == nil then
pct = defaultPct
end
pct = math.clamp(pct, 0, 100)
if pct <= 0 then
return "Normal"
elseif pct >= 100 then
return "Perfect"
elseif math.random(1, 100) <= pct then
return "Perfect"
end
return "Normal"
end
local function rollMainTargetMode()
local modeIdx = Crown.Settings["Choice_Perfect_Normal_Custom"] or 1
if modeIdx == 1 then
return "Perfect"
elseif modeIdx == 2 then
return "Normal"
end
return rollChance("Auto Skill Check_Custom Perfect Chance %", "Custom Perfect Chance %", 24)
end
local function rollTargetMode(isScourge)
if isScourge then
local scourgeIdx = Crown.Settings["Auto Skill Check_Scourge Mode"] or 2
if scourgeIdx == 1 then
return rollMainTargetMode()
elseif scourgeIdx == 2 then
return "Perfect"
elseif scourgeIdx == 3 then
return "Normal"
else
return rollChance("Auto Skill Check_Scourge Perfect Chance %", "Scourge Perfect Chance %", 50)
end
end
return rollMainTargetMode()
end
-- SPEED-AWARE TRIGGER: jendela hit awal dikalibrasi untuk jarum yang cepat (jarum sempat "overshoot" sebesar
-- kecepatan x latensi input). Pada jarum lambat (slider Skill Check Speed rendah) overshoot itu hilang, jadi
-- trigger di tepi awal jendela terlalu cepat. Kecepatan sudut jarum diukur per frame; trigger digeser maju
-- sebesar (omegaRef - omega) x latensi, dengan omegaRef = kecepatan jarum pada SC_REF_SPEED (default 0.50,
-- kecepatan yang terbukti aman). SC_LATENCY belum dikalibrasi; ubah lewat Crown.SC_LATENCY / Crown.SC_REF_SPEED.
local scOmega, scLastT = nil, nil
local function scLateShift()
local v = tonumber(Crown.SC_FORCED_SPEED) or tonumber(Crown.Settings["Auto Skill Check_Skill Check Speed"])
local ref = tonumber(Crown.SC_REF_SPEED) or 0.50
if not v or v <= 0 or not scOmega or scOmega < 1 or v >= ref then
return 0
end
local omegaRef = scOmega * ref / v
return math.max(0, omegaRef - scOmega) * (tonumber(Crown.SC_LATENCY) or 0.04)
end
-- returns false when the executor cannot reach the handler, so normal auto takes over
Crown._InstantPress = function(line, rotation)
local mob = LocalPlayer.PlayerGui:FindFirstChild("Survivor-mob")
local controls = mob and mob:FindFirstChild("Controls")
local button = controls and controls:FindFirstChild("action")
if not button then
return false
end
local handlers = {}
if getconnections then
for _, c in ipairs(getconnections(button.MouseButton1Down)) do
if type(c.Function) == "function" then
table.insert(handlers, c.Function)
end
end
end
if #handlers == 0 and not firesignal then
warn("[RICK-SC] executor has no getconnections/firesignal, using normal auto")
return false
end
if rotation then
line.Rotation = rotation
end
if #handlers == 0 then
pcall(firesignal, button.MouseButton1Down)
else
for _, fn in ipairs(handlers) do
task.spawn(fn)
end
end
return true
end
local skillCheckConn = RunService.RenderStepped:Connect(function()
if Crown._Unloaded then
return
end
if isKiller(LocalPlayer) then
return
end
local isEnabled = Crown.Settings["Auto Skill Check_Enabled"]
if isEnabled == nil then
isEnabled = Crown.Settings["Auto Skill Check Engine_Enabled"]
end
if not isEnabled then
if isCheckActive then
resetCheckState()
end
return
end
local promptGui, check, line, goal, trapGoal, trapPerfect = getCheckElements()
if not check or not check.Visible then
if isCheckActive then
resetCheckState()
end
return
end
local isTrapSkill = (trapPerfect and trapPerfect.Visible == true) or (trapGoal and trapGoal.Visible == true)
local isNormalSkill = (goal and goal.Visible == true)
if not isTrapSkill and not isNormalSkill then
return
end
local currentGoalRot = 0
local isTrapPerfectOnly = false
if isTrapSkill then
local trapTargetObj = (trapPerfect and trapPerfect.Visible and trapPerfect) or trapGoal
currentGoalRot = trapTargetObj and trapTargetObj.Rotation or 0
isTrapPerfectOnly = (trapPerfect and trapPerfect.Visible == true)
else
currentGoalRot = goal and goal.Rotation or 0
end
local isScourge = (not isTrapSkill) and isKingsScourgeEngaged()
if isScourge and Crown.Settings["Auto Skill Check_During Kings Scourge"] == false then
if isCheckActive then
resetCheckState()
end
return
end
local currentLineRot = line.Rotation
local now = os.clock()
local lineDelta = lastLineRot and math.abs(currentLineRot - lastLineRot) or 0
do
local scDt = scLastT and (now - scLastT) or 0
scLastT = now
if scDt > 0 and scDt < 0.2 and lastLineRot then
local dR = currentLineRot - lastLineRot
if dR > 0 and dR < 90 then
local inst = dR / scDt
scOmega = scOmega and (scOmega * 0.7 + inst * 0.3) or inst
end
end
end
local isMovingNow = (lineDelta > 0.25)
local isNewCycle = false
if not isCheckActive then
isNewCycle = true
elseif math.abs(currentGoalRot - lastGoalAngle) > 0.5 then
isNewCycle = true
elseif isTrapSkill and lastWasTrapPerfect ~= nil and isTrapPerfectOnly ~= lastWasTrapPerfect then
isNewCycle = true
elseif lastLineRot and (currentLineRot < lastLineRot - 35 or (lastLineRot > 120 and currentLineRot < 45)) then
isNewCycle = true
elseif hasTriggered and (now - lastHitTime > 0.08) then
local circDiff = (currentLineRot - currentGoalRot) % 360
if circDiff < 85 or circDiff > 175 or ((isMovingNow or prevLineMoving) and (now - lastHitTime > 0.15)) then
hasTriggered = false
retriedAfterTrigger = false
end
end
if isNewCycle then
isCheckActive = true
hasTriggered = false
retriedAfterTrigger = false
prevCycleScourge = isScourge
lastGoalAngle = currentGoalRot
lastWasTrapPerfect = isTrapSkill and isTrapPerfectOnly or nil
currentTargetMode = rollTargetMode(isScourge)
releaseInputs()
elseif isScourge ~= prevCycleScourge and not hasTriggered then
prevCycleScourge = isScourge
currentTargetMode = rollTargetMode(isScourge)
end
prevLineMoving = isMovingNow
lastLineRot = currentLineRot
activePromptGui = promptGui
activeCheckObj = check
activeLineObj = line
activeGoalObj = goal
activeTrapGoalObj = trapGoal
activeTrapPerfectObj = trapPerfect
activeIsTrapSkill = isTrapSkill
activePrevGoalRot = currentGoalRot
if not hasTriggered then
local diff = (currentLineRot - currentGoalRot) % 360
-- direct perfect: the needle runs normally; when it is inside the Great window (102-116)
-- the game's press handler is called in the same frame, so there is no input delay
if Crown.Settings["Auto Skill Check_Instant"] == true and not isTrapSkill and not isScourge then
local d = currentLineRot - currentGoalRot
if d < 104 then
return -- wait for the white zone, never press early
end
if d <= 250 then
-- a fast needle or a lag spike can jump past the white zone: pull the needle back to its edge (that time has already passed)
local at = d > 114 and currentGoalRot + 113 or nil
if Crown._InstantPress(line, at) then
print(("[RICK-SC] press line=%.1f goal=%.1f diff=%.1f"):format(line.Rotation, currentGoalRot, line.Rotation - currentGoalRot))
hasTriggered, retriedAfterTrigger = true, true
lastHitTime, lastGoalAngle = now, currentGoalRot
return
end
end
end
local scShift = scLateShift()
if isTrapSkill then
local wantPerfect = isTrapPerfectOnly or (currentTargetMode == "Perfect")
local minHit = wantPerfect and 102.5 or 118.5
local maxHit = wantPerfect and 115.8 or 138
minHit = minHit + math.min(scShift, (maxHit - minHit) - 1)
if
(diff >= minHit and diff <= maxHit)
or (wantPerfect and not isTrapPerfectOnly and diff > maxHit and diff <= 138)
then
hasTriggered = true
retriedAfterTrigger = false
lastHitTime = now
lastGoalAngle = currentGoalRot
pcall(triggerSkillCheckInput, false)
end
elseif isScourge then
if currentTargetMode == "Normal" then
if diff >= 120 and diff <= 152 then
hasTriggered = true
retriedAfterTrigger = false
lastHitTime = now
lastGoalAngle = currentGoalRot
pcall(triggerSkillCheckInput, false)
end
elseif (diff >= 106 and diff <= 112) or (diff > 112 and diff <= 152) then
hasTriggered = true
retriedAfterTrigger = false
lastHitTime = now
lastGoalAngle = currentGoalRot
pcall(triggerSkillCheckInput, false)
end
else
local minHit = (currentTargetMode == "Perfect") and 104 or 120
local maxHit = (currentTargetMode == "Perfect") and 115 or 154
minHit = minHit + math.min(scShift, (maxHit - minHit) - 1)
if
(diff >= minHit and diff <= maxHit) or (
currentTargetMode == "Perfect"
and diff > maxHit
and diff <= 156
)
then
hasTriggered = true
retriedAfterTrigger = false
lastHitTime = now
lastGoalAngle = currentGoalRot
pcall(triggerSkillCheckInput, false)
end
end
elseif
not retriedAfterTrigger
and not isTrapSkill
and not isScourge
and prevLineMoving
and (now - lastHitTime >= 0.025)
and (now - lastHitTime < 0.095)
then
local circDiff = (currentLineRot - currentGoalRot) % 360
if circDiff >= 102 and circDiff <= 159 then
retriedAfterTrigger = true
lastHitTime = now
pcall(triggerSkillCheckInput, true)
end
end
end)
table.insert(Crown.Connections, skillCheckConn)
end
