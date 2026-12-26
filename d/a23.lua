-- RICK module: InitAbilityEngine (auto-split)
local E = ...
local Crown = E.Crown
local KILLER_DEFS = E.KILLER_DEFS
local Players = E.Players
local RunService = E.RunService
local getKillerArchetype = E.getKillerArchetype
local isKiller = E.isKiller
local toastMsg = E.toastMsg
return function()
local ActiveKiller = { name = "Unknown Killer", morphKey = "Killer", character = nil, player = nil, abilities = {} }
Crown.ActiveKillerData = ActiveKiller
local KILLER_DEFS = Crown.KillerDefs or KILLER_DEFS
local lastEventTimes = {}
local function canEmit(name, minDelay)
local now = os.clock()
local last = lastEventTimes[name] or 0
if now - last >= (minDelay or 0.6) then
lastEventTimes[name] = now
return true
end
return false
end
local boundCharacters = {}
local function setupKillerTracking(char, p, morphKey)
if not char then
return
end
if boundCharacters[char] and ActiveKiller.character == char and ActiveKiller.morphKey == morphKey then
return
end
boundCharacters[char] = true
boundCharacters[char] = true
local def = KILLER_DEFS[morphKey]
if not def and morphKey then
for k, v in pairs(KILLER_DEFS) do
if string.lower(k) == string.lower(tostring(morphKey)) then
def = v
morphKey = k
break
end
end
end
def = def or KILLER_DEFS.Killer
ActiveKiller.name = def.name
ActiveKiller.morphKey = morphKey
ActiveKiller.character = char
ActiveKiller.player = p
ActiveKiller.abilities = {}
for abId, abData in pairs(def.abilities) do
ActiveKiller.abilities[abId] = {
name = abData.name,
baseCooldown = abData.baseCooldown or 0,
duration = abData.duration or 0,
fatigue = abData.fatigue or 0,
maxCharges = abData.maxCharges or 1,
currentCharges = abData.currentCharges or 1,
state = "READY",
cdEnd = 0,
activeEnd = 0,
fatigueEnd = 0,
nextChargeTime = 0,
secondChargeTime = 0,
}
end
local kTitle = def.name .. (p and (" (" .. p.DisplayName .. ")") or "")
local frenzyConn = char:GetAttributeChangedSignal("Frenzy"):Connect(function()
local isFrenzy = char:GetAttribute("Frenzy") == true
local ab = ActiveKiller.abilities["Frenzy"]
if isFrenzy then
if canEmit("FrenzyActive", 0.6) then
if ab then
ab.state = "ACTIVE"
ab.activeEnd = os.clock() + (ab.duration or 13.0)
end
end
else
if ab and ab.state == "ACTIVE" then
if canEmit("FrenzyFatigue", 0.6) then
ab.state = "FATIGUE"
ab.fatigueEnd = os.clock() + (ab.fatigue or 2.5)
task.delay(ab.fatigue or 2.5, function()
if ab.state == "FATIGUE" then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + (ab.baseCooldown or 15.0)
end
end)
end
end
end
end)
table.insert(Crown.Connections, frenzyConn)
if morphKey == "Veil" then
local spearsConn = char:GetAttributeChangedSignal("Spears"):Connect(function()
local spears = char:GetAttribute("Spears")
local ab = ActiveKiller.abilities["PierceWall"]
if spears ~= nil and ab then
ab.currentCharges = spears
local now = os.clock()
local recUntil = char:GetAttribute("VeilSpearRecoverUntil") or 0
local sNow = workspace:GetServerTimeNow()
local rem = math.max(0, recUntil - sNow)
if spears == 2 then
ab.state = "READY"
ab.cdEnd = 0
ab.nextChargeTime = 0
ab.secondChargeTime = 0
elseif spears == 1 then
ab.state = "COOLDOWN"
local cd = (rem > 0) and rem or 15.0
ab.nextChargeTime = now + cd
ab.cdEnd = ab.nextChargeTime
elseif spears == 0 then
ab.state = "COOLDOWN"
local cd = (rem > 0) and rem or 15.0
ab.nextChargeTime = now + cd
ab.secondChargeTime = ab.nextChargeTime + 15.0
ab.cdEnd = ab.nextChargeTime
end
end
end)
table.insert(Crown.Connections, spearsConn)
end
if morphKey == "Slasher" then
local mistConn = char:GetAttributeChangedSignal("LakeMist"):Connect(function()
local isMist = char:GetAttribute("LakeMist") == true
local ab = ActiveKiller.abilities["LakeMist"]
if isMist then
if canEmit("LakeMistActive", 0.5) then
if ab then
ab.state = "ACTIVE"
ab.activeEnd = os.clock() + 13.0
end
end
else
if ab and ab.state == "ACTIVE" and canEmit("LakeMistEnd", 0.5) then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + (ab.baseCooldown or 30.0)
end
end
end)
table.insert(Crown.Connections, mistConn)
local pursuitConn = char:GetAttributeChangedSignal("Pursuit"):Connect(function()
if char:GetAttribute("Pursuit") == true and canEmit("PursuitActive", 0.8) then
local ab = ActiveKiller.abilities["Pursuit"]
if ab then
ab.state = "ACTIVE"
ab.activeEnd = os.clock() + 22.0
task.delay(22.0, function()
if ab.state == "ACTIVE" then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + (ab.baseCooldown or 60.0)
end
end)
end
end
end)
table.insert(Crown.Connections, pursuitConn)
end
if morphKey == "Cure" then
local lastLand = 0
local flaskConn = char:GetAttributeChangedSignal("FlaskLandAt"):Connect(function()
local landAt = char:GetAttribute("FlaskLandAt")
if type(landAt) == "number" and landAt > 0 and landAt ~= lastLand then
lastLand = landAt
local ab = ActiveKiller.abilities["Elucidation"]
if ab and canEmit("CureFlask", 0.8) then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + 15.0
end
end
end)
table.insert(Crown.Connections, flaskConn)
local corpseConn = char:GetAttributeChangedSignal("corpsecharge"):Connect(function()
local charges = char:GetAttribute("corpsecharge") or 0
local ab = ActiveKiller.abilities["Syringe"]
if ab then
local prev = ab.currentCharges or 0
ab.currentCharges = charges
if charges > prev then
elseif charges < prev then
end
end
end)
table.insert(Crown.Connections, corpseConn)
end
if morphKey == "Butcher" then
local trapConn = char:GetAttributeChangedSignal("PlacingTrap"):Connect(function()
local placing = char:GetAttribute("PlacingTrap") == true
if placing and canEmit("ButcherTrap", 1.0) then
local ab = ActiveKiller.abilities["PlaceTrap"]
if ab then
ab.currentCharges = math.max(0, (ab.currentCharges or 2) - 1)
ab.state = "COOLDOWN"
ab.nextChargeTime = os.clock() + 45.0
ab.cdEnd = ab.nextChargeTime
end
end
end)
table.insert(Crown.Connections, trapConn)
end
if morphKey == "Masked" then
local maskConn = char:GetAttributeChangedSignal("Mask"):Connect(function()
local mask = char:GetAttribute("Mask")
local ab = ActiveKiller.abilities["MaskUp"]
if type(mask) == "string" and mask ~= "" and mask ~= "Richard" and canEmit("MaskEquip", 1.0) then
if ab then
ab.state = "ACTIVE"
ab.activeEnd = os.clock() + 64.0
end
elseif mask == "Richard" and canEmit("MaskRemove", 1.0) then
if ab then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + 30.0
end
end
end)
table.insert(Crown.Connections, maskConn)
end
if morphKey == "Stalker" then
local stageConn = char:GetAttributeChangedSignal("Stage"):Connect(function()
local st = char:GetAttribute("Stage")
if st == 2 and canEmit("StalkerStage2", 1.0) then
local ab = ActiveKiller.abilities["StalkerMode"]
if ab then
ab.state = "COOLDOWN"
ab.cdEnd = os.clock() + 70.0
end
end
end)
table.insert(Crown.Connections, stageConn)
end
end
local function scanForKiller()
for _, p in ipairs(Players:GetPlayers()) do
local char = p.Character or (workspace and workspace:FindFirstChild(p.Name))
if char and isKiller(p) then
local arch = getKillerArchetype(char)
setupKillerTracking(char, p, arch)
return
end
end
for _, obj in ipairs(workspace:GetChildren()) do
if
obj:IsA("Model")
and (
obj:FindFirstChild("MorphedKiller")
or obj:FindFirstChild("KillerScript")
or obj:FindFirstChild("KillerRoot")
)
then
local p = Players:GetPlayerFromCharacter(obj)
local arch = getKillerArchetype(obj)
setupKillerTracking(obj, p, arch)
return
end
end
end
local scanTimer = 0
local heartbeatConn = RunService.Heartbeat:Connect(function()
local now = os.clock()
if now - scanTimer >= 2.0 then
scanTimer = now
scanForKiller()
end
if ActiveKiller.abilities then
for _, ab in pairs(ActiveKiller.abilities) do
if ab.state == "ACTIVE" and ab.activeEnd and now >= ab.activeEnd then
if ab.baseCooldown and ab.baseCooldown > 0 then
ab.state = "COOLDOWN"
ab.cdEnd = now + ab.baseCooldown
else
ab.state = "READY"
end
elseif ab.state == "COOLDOWN" and ab.cdEnd and now >= ab.cdEnd then
ab.state = "READY"
end
end
end
end)
table.insert(Crown.Connections, heartbeatConn)
scanForKiller()
end
