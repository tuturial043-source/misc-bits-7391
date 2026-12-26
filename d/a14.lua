-- RICK module: InitBreakSpd (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local isKiller = E.isKiller
local setOpt = E.setOpt
return function()
local activeKillerController = nil
local lastGcScanTime = 0
local isScanningGc = false
local lastGcScanChar = nil
local gcScanCountForChar = 0
local cachedIsKiller = false
local lastKillerCheckTime = 0
local lastKillerChar = nil
local function isPlayerActiveKiller()
local char = LocalPlayer and LocalPlayer.Character
if not char or not char:FindFirstChild("Humanoid") or not char:FindFirstChild("HumanoidRootPart") then
cachedIsKiller = false
return false
end
if activeKillerController and activeKillerController.character == char and activeKillerController.state then
cachedIsKiller = true
return true
end
local now = tick()
if char == lastKillerChar and (now - lastKillerCheckTime < 0.5) then
return cachedIsKiller
end
lastKillerCheckTime = now
lastKillerChar = char
local team = LocalPlayer.Team
if team then
local tName = team.Name:lower()
if tName == "survivors" or tName:find("survivor") or tName:find("spectat") or tName:find("lobby") then
cachedIsKiller = false
return false
end
if tName == "killer" or tName == "killers" or tName:find("killer") or tName:find("slasher") then
cachedIsKiller = true
return true
end
end
if
char:GetAttribute("Killer") == true
or char:GetAttribute("Role") == "Killer"
or LocalPlayer:GetAttribute("Role") == "Killer"
or char:FindFirstChild("Machete")
or char:FindFirstChild("Knife")
or char:FindFirstChild("Weapon")
or isKiller(LocalPlayer)
then
cachedIsKiller = true
return true
end
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
for _, gui in ipairs(pg:GetChildren()) do
if gui:IsA("ScreenGui") then
local gName = gui.Name:lower()
if
not gName:find("survivor")
and (
string.find(gName, "killer")
or string.find(gName, "slasher")
or string.find(gName, "stalker")
or string.find(gName, "hidden")
or string.find(gName, "abyss")
or string.find(gName, "cure")
or string.find(gName, "veil")
)
then
cachedIsKiller = true
return true
end
end
end
end
cachedIsKiller = false
return false
end
local kConfigPatched = false
local function applyBreakPalletSpeed(forceScan)
local myChar = LocalPlayer and LocalPlayer.Character
local isKiller = isPlayerActiveKiller()
local pbEnabled = (Crown.Settings["Break Pallet/Generator Speed_Enabled"] == true)
local pbMult = tonumber(Crown.Settings["Break Pallet/Generator Speed_Speed Multiplier"]) or 2.0
pbMult = math.clamp(pbMult, 1.0, 10.0)
if isKiller and myChar then
if pbEnabled then
if myChar:GetAttribute("breakspeed") ~= pbMult then
pcall(function()
myChar:SetAttribute("breakspeed", pbMult)
end)
end
else
if myChar:GetAttribute("breakspeed") and myChar:GetAttribute("breakspeed") > 1 then
pcall(function()
myChar:SetAttribute("breakspeed", 1)
end)
end
end
if pbEnabled or kConfigPatched then
pcall(function()
local RS = game:GetService("ReplicatedStorage")
local killersMod = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Killers")
local kConfigMod = killersMod and killersMod:FindFirstChild("KillerConfig")
if kConfigMod then
local kConfig = require(kConfigMod)
if kConfig then
if rawget(kConfig, "_origPalletBreakDur") == nil then
rawset(kConfig, "_origPalletBreakDur", kConfig.PALLET_BREAK_DURATION or 2.16)
end
local origDur = rawget(kConfig, "_origPalletBreakDur") or 2.16
if pbEnabled then
kConfig.PALLET_BREAK_DURATION = math.max(0.1, origDur / pbMult)
kConfigPatched = true
else
kConfig.PALLET_BREAK_DURATION = origDur
kConfigPatched = false
end
end
end
end)
end
end
if not pbEnabled or not isKiller then
if activeKillerController and type(activeKillerController.palletBreak) == "table" then
local pb = activeKillerController.palletBreak
local origAnim = rawget(pb, "_origAnimMult") or 1
local origDur = rawget(pb, "_origDurMult") or 1
pb.animationSpeedMultiplier = origAnim
pb.durationSpeedMultiplier = origDur
end
return
end
if
activeKillerController
and activeKillerController.character == myChar
and type(activeKillerController.palletBreak) == "table"
then
local pb = activeKillerController.palletBreak
if rawget(pb, "_origAnimMult") == nil then
rawset(pb, "_origAnimMult", pb.animationSpeedMultiplier or 1)
rawset(pb, "_origDurMult", pb.durationSpeedMultiplier or 1)
end
local origAnim = rawget(pb, "_origAnimMult") or 1
local origDur = rawget(pb, "_origDurMult") or 1
pb.animationSpeedMultiplier = origAnim * pbMult
pb.durationSpeedMultiplier = origDur * pbMult
return
end
local now = tick()
if isScanningGc or (not forceScan and (now - lastGcScanTime < 2.5)) then
return
end
lastGcScanTime = now
isScanningGc = true
if getgc and myChar then
pcall(function()
local gcList = getgc(true)
if not gcList then
return
end
local gcCap42 = 0
for _, obj in ipairs(gcList) do
gcCap42 = gcCap42 + 1
if gcCap42 > 30000 then break end
if type(obj) == "table" then
if
rawget(obj, "character") == myChar
and rawget(obj, "state") ~= nil
and rawget(obj, "humanoid") ~= nil
and (rawget(obj, "playAnimation") ~= nil or rawget(obj, "playAnimationNoStop") ~= nil)
then
activeKillerController = obj
if obj.humanoid and obj.humanoid.JumpPower ~= 0 then
obj.humanoid.JumpPower = 0
end
if type(obj.palletBreak) == "table" then
local pb = obj.palletBreak
if rawget(pb, "_origAnimMult") == nil then
rawset(pb, "_origAnimMult", pb.animationSpeedMultiplier or 1)
rawset(pb, "_origDurMult", pb.durationSpeedMultiplier or 1)
end
local origAnim = rawget(pb, "_origAnimMult") or 1
local origDur = rawget(pb, "_origDurMult") or 1
if pbEnabled then
pb.animationSpeedMultiplier = origAnim * pbMult
pb.durationSpeedMultiplier = origDur * pbMult
else
pb.animationSpeedMultiplier = origAnim
pb.durationSpeedMultiplier = origDur
end
end
break
end
end
end
table.clear(gcList)
end)
end
isScanningGc = false
end
local charAddedConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
activeKillerController = nil
cachedIsKiller = false
lastKillerChar = nil
gcScanCountForChar = 0
lastGcScanChar = newChar
for _, delayTime in ipairs({ 1.2, 3.0 }) do
task.delay(delayTime, function()
if LocalPlayer and LocalPlayer.Character == newChar and isPlayerActiveKiller() then
pcall(applyBreakPalletSpeed, true)
end
end)
end
end)
table.insert(Crown.Connections, charAddedConn)
task.spawn(function()
while not Crown._Unloaded and not Crown._Teleporting do
task.wait(2.5)
if Crown._Unloaded or Crown._Teleporting then
break
end
local isEnabled = (Crown.Settings["Break Pallet/Generator Speed_Enabled"] == true)
if isEnabled and LocalPlayer and LocalPlayer.Character then
local char = LocalPlayer.Character
if char ~= lastGcScanChar then
lastGcScanChar = char
gcScanCountForChar = 0
end
local needsScan = false
if
not activeKillerController
or activeKillerController.character ~= char
or not activeKillerController.state
then
needsScan = true
elseif activeKillerController and type(activeKillerController.palletBreak) == "table" then
local pb = activeKillerController.palletBreak
local mult = tonumber(Crown.Settings["Break Pallet/Generator Speed_Speed Multiplier"]) or 2.0
mult = math.clamp(mult, 1.0, 10.0)
if pb.durationSpeedMultiplier ~= mult then
needsScan = true
end
end
if needsScan and gcScanCountForChar < 3 and isPlayerActiveKiller() then
gcScanCountForChar = gcScanCountForChar + 1
pcall(applyBreakPalletSpeed, true)
end
end
end
end)
if LocalPlayer.Character and isPlayerActiveKiller() then
pcall(applyBreakPalletSpeed, true)
end
function Crown.ToggleBreakSpeed(state)
setOpt("Break Pallet/Generator Speed_Enabled", state)
pcall(applyBreakPalletSpeed, true)
end
function Crown.UpdateBreakSpeedMultiplier(val)
setOpt("Break Pallet/Generator Speed_Speed Multiplier", val)
pcall(applyBreakPalletSpeed, false)
end
end
