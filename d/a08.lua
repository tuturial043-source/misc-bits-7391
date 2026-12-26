-- RICK module: InitParry (auto-split)
local E = ...
local CollectionService = E.CollectionService
local ConfigManager = E.ConfigManager
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local ScreenGui = E.ScreenGui
local anim = E.anim
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
return function()
pcall(function()
if Crown.Settings["Auto Parry_RadiusMax12Migrated"] ~= true then
local curR = tonumber(Crown.Settings["Auto Parry_Parry Radius"])
if curR and curR > 12 then
Crown.Settings["Auto Parry_Parry Radius"] = 12
local stR = Crown.Setters["Auto Parry_Parry Radius"]
if stR then
pcall(stR, 12)
end
end
Crown.Settings["Auto Parry_RadiusMax12Migrated"] = true
end
end)
pcall(function()
if Crown.Settings["Auto Parry_InRangeMigratedV20"] ~= true then
if Crown.Settings["Auto Parry_View Radius In-Range"] == true then
Crown.Settings["Auto Parry_View Radius In-Range"] = false
local stIR = Crown.Setters["Auto Parry_View Radius In-Range"]
if stIR then
pcall(stIR, false)
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_View Radius In-Range"] = false
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_InRangeMigratedV20"] = true
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end
Crown.Settings["Auto Parry_InRangeMigratedV20"] = true
end
end)
pcall(function()
if Crown.Settings["Auto Parry_V21Migrated"] ~= true then
Crown.Settings["Auto Parry_V21Migrated"] = true
if Crown.Settings["Auto Parry_View Parry Radius"] ~= true then
Crown.Settings["Auto Parry_View Parry Radius"] = true
local stVR = Crown.Setters["Auto Parry_View Parry Radius"]
if stVR then
pcall(stVR, true)
end
end
if Crown.Settings["Auto Parry_View Radius In-Range"] ~= true then
Crown.Settings["Auto Parry_View Radius In-Range"] = true
local stIR = Crown.Setters["Auto Parry_View Radius In-Range"]
if stIR then
pcall(stIR, true)
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_View Parry Radius"] = true
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_View Radius In-Range"] = true
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_V21Migrated"] = true
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end
end)
pcall(function()
if Crown.Settings["Auto Parry_RadiusColorMigratedV31"] ~= true then
Crown.Settings["Auto Parry_RadiusColorMigratedV31"] = true
local isOldWhite = false
local cvRC = Crown.Settings["Auto Parry_Radius Color_Color"]
if typeof(cvRC) == "Color3" then
isOldWhite = (cvRC == Color3.fromRGB(255, 255, 255))
elseif type(cvRC) == "table" and #cvRC >= 3 then
isOldWhite = (cvRC[1] == 1 and cvRC[2] == 1 and cvRC[3] == 1)
end
if isOldWhite then
Crown.Settings["Auto Parry_Radius Color_Color"] = { 0, 1, 1 }
local stRC = Crown.Setters["Auto Parry_Radius Color_Color"]
if stRC then
pcall(stRC, { 0, 1, 1 })
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_RadiusColorMigratedV31"] = true
if isOldWhite then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_Radius Color_Color"] = { 0, 1, 1 }
end
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end
end)
pcall(function()
local MIGRATE_KEYS_V3 = {
        { "Auto Parry_AllAnimKeyMigratedV3", "Auto Parry_Deteksi " .. "Semua Animasi", "Auto Parry_Detect All Animations" },
        { "Auto Parry_ContactKeyMigratedV3", "Auto Parry_Kanal " .. "Kontak Mepet", "Auto Parry_Contact Trigger (Close Range)" },
        { "FlashAim_SenterKeyMigratedV3", "Flashlight Aimbot_Senter " .. "Trigger", "Flashlight Aimbot_Flashlight Trigger" },
}
for _, mig in ipairs(MIGRATE_KEYS_V3) do
local marker, oldKey, newKey = mig[1], mig[2], mig[3]
if Crown.Settings[marker] ~= true then
Crown.Settings[marker] = true
local oldVal = Crown.Settings[oldKey]
if oldVal ~= nil and Crown.Settings[newKey] == nil then
Crown.Settings[newKey] = oldVal
local stNew = Crown.Setters[newKey]
if stNew then
pcall(stNew, oldVal)
end
end
local cfgActive = ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active]
if cfgActive then
cfgActive[marker] = true
if cfgActive[oldKey] ~= nil and cfgActive[newKey] == nil then
cfgActive[newKey] = cfgActive[oldKey]
end
end
end
end
if ConfigManager and ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end)
pcall(function()
if Crown.Settings["Auto Parry_AnginFixMigratedV35"] ~= true then
Crown.Settings["Auto Parry_AnginFixMigratedV35"] = true
if Crown.Settings["Auto Parry_Face Directional Check"] ~= true then
Crown.Settings["Auto Parry_Face Directional Check"] = true
local stFC = Crown.Setters["Auto Parry_Face Directional Check"]
if stFC then
pcall(stFC, true)
end
end
if Crown.Settings["Auto Parry_View Radius In-Range"] ~= true then
Crown.Settings["Auto Parry_View Radius In-Range"] = true
local stIR = Crown.Setters["Auto Parry_View Radius In-Range"]
if stIR then
pcall(stIR, true)
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_AnginFixMigratedV35"] = true
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_Face Directional Check"] = Crown.Settings["Auto Parry_Face Directional Check"]
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_Directional Angle"] = Crown.Settings["Auto Parry_Directional Angle"]
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_View Radius In-Range"] = Crown.Settings["Auto Parry_View Radius In-Range"]
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end
end)
pcall(function()
Crown.Settings["Auto Parry_Face Directional Check"] = true
-- cone default 110 (sekali saja); setelah itu nilai slider "Cone Angle" milik user tidak ditimpa lagi
if Crown.Settings["Auto Parry_ConeV42Migrated"] ~= true then
Crown.Settings["Auto Parry_ConeV42Migrated"] = true
Crown.Settings["Auto Parry_Directional Angle"] = 110
local stCA = Crown.Setters["Auto Parry_Directional Angle"]
if stCA then
pcall(stCA, 110)
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_Face Directional Check"] = true
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_ConeV42Migrated"] = true
ConfigManager.Configs[ConfigManager.Active]["Auto Parry_Directional Angle"] = Crown.Settings["Auto Parry_Directional Angle"]
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end)
pcall(function()
local stKey25 = "Survivor ESP_Fill Transparency"
if type(Crown.Settings[stKey25]) == "number" and Crown.Settings[stKey25] < 75 then
Crown.Settings[stKey25] = 75
local stF25 = Crown.Setters[stKey25]
if stF25 then
pcall(stF25, 75)
end
end
local function isOldHealth25(t, r255, g255, b255)
if type(t) ~= "table" or #t < 3 then
return false
end
local r25, g25, b25 = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
if not (r25 and g25 and b25) then
return false
end
if r25 > 1 or g25 > 1 or b25 > 1 then
return math.abs(r25 - r255) < 0.6
and math.abs(g25 - g255) < 0.6
and math.abs(b25 - b255) < 0.6
end
return math.abs(r25 * 255 - r255) < 0.6
and math.abs(g25 * 255 - g255) < 0.6
and math.abs(b25 * 255 - b255) < 0.6
end
local setH25 = Crown.Setters["Survivor ESP_Healthy Color_Color"]
if isOldHealth25(Crown.Settings["Survivor ESP_Healthy Color_Color"], 110, 235, 140) then
Crown.Settings["Survivor ESP_Healthy Color_Color"] = { 84 / 255, 186 / 255, 112 / 255 }
if setH25 then
pcall(setH25, { 84 / 255, 186 / 255, 112 / 255 })
end
end
local setI25 = Crown.Setters["Survivor ESP_Injured Color_Color"]
if isOldHealth25(Crown.Settings["Survivor ESP_Injured Color_Color"], 255, 110, 95) then
Crown.Settings["Survivor ESP_Injured Color_Color"] = { 205 / 255, 86 / 255, 78 / 255 }
if setI25 then
pcall(setI25, { 205 / 255, 86 / 255, 78 / 255 })
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active][stKey25] = Crown.Settings[stKey25]
ConfigManager.Configs[ConfigManager.Active]["Survivor ESP_Healthy Color_Color"] = Crown.Settings["Survivor ESP_Healthy Color_Color"]
ConfigManager.Configs[ConfigManager.Active]["Survivor ESP_Injured Color_Color"] = Crown.Settings["Survivor ESP_Injured Color_Color"]
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end)
pcall(function()
local otKey26 = "Veil_On-Target Color_Color"
local function isOldTarget26(t, r255, g255, b255)
if type(t) ~= "table" or #t < 3 then
return false
end
local r26, g26, b26 = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
if not (r26 and g26 and b26) then
return false
end
if r26 > 1 or g26 > 1 or b26 > 1 then
return math.abs(r26 - r255) < 0.6
and math.abs(g26 - g255) < 0.6
and math.abs(b26 - b255) < 0.6
end
return math.abs(r26 * 255 - r255) < 0.6
and math.abs(g26 * 255 - g255) < 0.6
and math.abs(b26 * 255 - b255) < 0.6
end
local setO26 = Crown.Setters[otKey26]
if isOldTarget26(Crown.Settings[otKey26], 255, 55, 60) then
Crown.Settings[otKey26] = { 0 / 255, 255 / 255, 0 / 255 }
if setO26 then
pcall(setO26, { 0 / 255, 255 / 255, 0 / 255 })
end
end
if ConfigManager and ConfigManager.Active and ConfigManager.Configs and ConfigManager.Configs[ConfigManager.Active] then
ConfigManager.Configs[ConfigManager.Active][otKey26] = Crown.Settings[otKey26]
if ConfigManager.AutoSave then
pcall(ConfigManager.PersistToDisk)
end
end
end)
if Crown.ParryRing and Crown.ParryRing.Parent then
pcall(function()
Crown.ParryRing:Destroy()
end)
end
if Crown.ParryOverlay and Crown.ParryOverlay.Parent then
pcall(function()
Crown.ParryOverlay:Destroy()
end)
end
if Crown.ParryOverlayKeybinds and Crown.ParryOverlayKeybinds.Parent then
pcall(function()
Crown.ParryOverlayKeybinds:Destroy()
end)
end
local overlayBar = nil
pcall(function()
overlayBar = Instance.new("CanvasGroup")
overlayBar.GroupTransparency = 0
end)
if not overlayBar then
overlayBar = Instance.new("Frame")
end
overlayBar.Name = "Crown_ParryOverlay"
overlayBar.Size = UDim2.new(0, 232, 0, 68)
overlayBar.Position = UDim2.new(0.5, -116, 0.84, 0)
overlayBar.BackgroundColor3 = Crown.OverlayTheme.Card
overlayBar.BackgroundTransparency = Crown.OverlayTheme.CardAlpha
overlayBar.BorderSizePixel = 0
overlayBar.ZIndex = 6
overlayBar.Visible = false
overlayBar.Parent = ScreenGui
Crown.ParryOverlay = overlayBar
local barCorner = Instance.new("UICorner", overlayBar)
barCorner.CornerRadius = UDim.new(0, Crown.OverlayTheme.Radius)
local barStroke = Instance.new("UIStroke", overlayBar)
barStroke.Color = Crown.OverlayTheme.Stroke
barStroke.Transparency = Crown.OverlayTheme.StrokeAlpha
barStroke.Thickness = 1
Crown.OverlayThemeApply(overlayBar)
local barTitleLbl = Instance.new("TextLabel", overlayBar)
barTitleLbl.Size = UDim2.new(1, -110, 0, 20)
barTitleLbl.Position = UDim2.new(0, 14, 0, 12)
barTitleLbl.BackgroundTransparency = 1
barTitleLbl.Font = Enum.Font.GothamBold
barTitleLbl.Text = "PARRY STATUS"
barTitleLbl.TextSize = 12
barTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
barTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
local barStatusLbl = Instance.new("TextLabel", overlayBar)
barStatusLbl.Size = UDim2.new(0, 96, 0, 20)
barStatusLbl.Position = UDim2.new(1, -110, 0, 12)
barStatusLbl.BackgroundTransparency = 1
barStatusLbl.Font = Enum.Font.GothamBold
barStatusLbl.Text = "READY"
barStatusLbl.TextSize = 14
barStatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
barStatusLbl.TextXAlignment = Enum.TextXAlignment.Right
local barBg = Instance.new("Frame", overlayBar)
barBg.Size = UDim2.new(1, -28, 0, 8)
barBg.Position = UDim2.new(0, 14, 0, 46)
barBg.BackgroundColor3 = Crown.OverlayTheme.Track
barBg.BorderSizePixel = 0
local barBgCorner = Instance.new("UICorner", barBg)
barBgCorner.CornerRadius = UDim.new(1, 0)
local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.BackgroundColor3 = Crown.OverlayTheme.Ready
barFill.BorderSizePixel = 0
local fillCorner = Instance.new("UICorner", barFill)
fillCorner.CornerRadius = UDim.new(1, 0)
Crown.SaveHudPos("UI_Pos_ParryOverlay", overlayBar, UDim2.new(0.5, -116, 0.84, 0))
Crown.DragHud(overlayBar, nil, { PosKey = "UI_Pos_ParryOverlay" })
local currentAlpha = 0.0
local currentRadius = 14.0
local isParryOnCooldown = false
local isPermanentCooldown = false
local isParryResolving = false
local cooldownEndTime = 0
local maxCooldownReceived = 60
local lastParryTick = 0
local parryRemote = nil
local parryResultRemote = nil
local slowRemote = nil
local function resolveRemotes()
pcall(function()
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local items = remotes and remotes:FindFirstChild("Items")
local dagger = items and (items:FindFirstChild("Parrying Dagger") or items:FindFirstChild("ParryingDagger"))
if dagger then
parryRemote = dagger:FindFirstChild("parry")
parryResultRemote = dagger:FindFirstChild("parryResult")
end
local mechanics = remotes and remotes:FindFirstChild("Mechanics")
if mechanics then
slowRemote = mechanics:FindFirstChild("Slow")
end
end)
if not parryRemote then
for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
if desc.Name == "parry" and desc:IsA("RemoteEvent") then
parryRemote = desc
break
end
end
end
if not parryResultRemote then
for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
if desc.Name == "parryResult" and desc:IsA("RemoteEvent") then
parryResultRemote = desc
break
end
end
end
if not slowRemote then
for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
if desc.Name == "Slow" and (desc:IsA("RemoteEvent") or desc:IsA("BindableEvent")) then
slowRemote = desc
break
end
end
end
end
resolveRemotes()
local function hookParryResult()
pcall(function()
if not parryResultRemote or not parryResultRemote.Parent then
resolveRemotes()
end
if parryResultRemote then
local resConn = parryResultRemote.OnClientEvent:Connect(
function(success, cd, permanent, cleared, targetChar)
if targetChar and targetChar ~= LocalPlayer.Character then
return
end
if cleared == true then
isPermanentCooldown = false
isParryOnCooldown = false
isParryResolving = false
cooldownEndTime = 0
elseif permanent == true then
isPermanentCooldown = true
isParryOnCooldown = true
isParryResolving = false
cooldownEndTime = math.huge
else
isPermanentCooldown = false
local cdNum = tonumber(cd)
if cdNum and cdNum > 0 then
maxCooldownReceived = cdNum
isParryOnCooldown = true
isParryResolving = false
cooldownEndTime = tick() + cdNum
else
isParryResolving = false
isParryOnCooldown = false
cooldownEndTime = 0
end
end
end
)
table.insert(Crown.Connections, resConn)
end
end)
end
hookParryResult()
local function getRadiusColor()
local cv = Crown.Settings["Auto Parry_Radius Color_Color"]
if typeof(cv) == "Color3" then
return cv
end
if type(cv) == "table" and #cv >= 3 then
return Color3.new(cv[1], cv[2], cv[3])
end
return Color3.fromRGB(0, 255, 255)
end
local function getInRangeColor()
local cv = Crown.Settings["Auto Parry_In-Range Color_Color"]
if typeof(cv) == "Color3" then
return cv
end
if type(cv) == "table" and #cv >= 3 then
return Color3.new(cv[1], cv[2], cv[3])
end
return Color3.fromRGB(255, 55, 60)
end
local cachedKillers = {}
local lastKillerScanTick = 0
local function getCachedKillers()
local now = tick()
if (now - lastKillerScanTick) < 0.5 and #cachedKillers > 0 then
local stillValid = true
for _, k in ipairs(cachedKillers) do
if not k or not k.Parent then
stillValid = false
break
end
end
if stillValid then
return cachedKillers
end
end
lastKillerScanTick = now
table.clear(cachedKillers)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer then
local isK = isKiller(p)
if not isK and p.Character and p.Character:FindFirstChild("Lookscriptkiller", true) then
isK = true
end
if not isK then
if p:GetAttribute("Role") == "Killer" or p:GetAttribute("IsKiller") == true then
isK = true
elseif
p.Character
and (
p.Character:GetAttribute("Role") == "Killer"
or p.Character:GetAttribute("IsKiller") == true
or p.Character:GetAttribute("MorphedKiller") ~= nil
)
then
isK = true
end
end
if not isK then
local team = p.Team
if team then
local tName = team.Name:lower()
if
tName:find("killer")
or tName:find("slasher")
or tName:find("hunter")
or tName:find("monster")
then
isK = true
end
end
end
if isK and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
table.insert(cachedKillers, p.Character)
end
end
end
if #cachedKillers == 0 then
local kFolder = workspace:FindFirstChild("Killers")
if kFolder then
for _, child in ipairs(kFolder:GetChildren()) do
if
child:IsA("Model")
and child:FindFirstChildOfClass("Humanoid")
and child:FindFirstChild("HumanoidRootPart")
then
table.insert(cachedKillers, child)
end
end
end
end
if #cachedKillers == 0 then
for _, c in ipairs(workspace:GetChildren()) do
if c:IsA("Model") and c ~= LocalPlayer.Character then
local isK = false
if
c:FindFirstChild("MorphedKiller")
or c:GetAttribute("MorphedKiller")
or (CollectionService and CollectionService:HasTag(c, "Killer"))
then
isK = true
else
local cName = c.Name:lower()
if
cName == "killer"
or string.find(cName, "slasher")
or string.find(cName, "veil")
or string.find(cName, "stalker")
or string.find(cName, "masked")
or string.find(cName, "abysswalker")
then
isK = true
end
end
if isK and c:FindFirstChildOfClass("Humanoid") and c:FindFirstChild("HumanoidRootPart") then
table.insert(cachedKillers, c)
end
end
end
end
return cachedKillers
end
Crown.GetCachedKillers = getCachedKillers
local lastBarStatus = ""
local lastBarColor = nil
local lastBarWidth = -1
local function resetParryState()
isParryOnCooldown = false
isPermanentCooldown = false
isParryResolving = false
cooldownEndTime = 0
maxCooldownReceived = 60
lastParryTick = 0
lastBarStatus = ""
lastBarColor = nil
lastBarWidth = -1
if barStatusLbl then
barStatusLbl.Text = "READY"
barStatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
end
if barFill then
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
end
Crown.ParryLiveStatus = "READY"
Crown.ParryLiveColor = Color3.fromRGB(255, 255, 255)
end
Crown.ResetParryState = resetParryState
local function bindParryCharReset(c)
if not c then
return
end
pcall(function()
local hum = c:FindFirstChildWhichIsA("Humanoid") or c:WaitForChild("Humanoid", 5)
if hum then
hum.Died:Connect(resetParryState)
end
end)
end
pcall(function()
LocalPlayer:GetPropertyChangedSignal("Team"):Connect(resetParryState)
local tObj = LocalPlayer:FindFirstChild("Team")
if tObj then
tObj.ChildAdded:Connect(resetParryState)
tObj.ChildRemoved:Connect(resetParryState)
if tObj:IsA("ValueBase") then
tObj.Changed:Connect(resetParryState)
end
end
LocalPlayer.CharacterAdded:Connect(function(newChar)
resetParryState()
task.spawn(bindParryCharReset, newChar)
end)
if LocalPlayer.Character then
task.spawn(bindParryCharReset, LocalPlayer.Character)
end
end)
local function syncParryEngine(isEnabled, inGame)
local ap = Crown.ParryEngine
if not ap then
return
end
ap.SetEnabled(isEnabled and inGame == true)
ap.SetRangeESP(false)
ap.SetRange(tonumber(Crown.Settings["Auto Parry_Parry Radius"]) or 12)
if Crown.HR7SyncRadius then
pcall(Crown.HR7SyncRadius, tonumber(Crown.Settings["Auto Parry_Parry Radius"]) or 12)
end
ap.HRSkillTrack = isSettingActive("Auto Parry", "Skill Track") == true
ap.HRFakeGuard = isSettingActive("Auto Parry", "Anti Fake Hit") == true
ap.HRAllAnim = isSettingActive("Auto Parry", "Detect All Animations") == true
ap.HRContactFire = isSettingActive("Auto Parry", "Contact Trigger (Close Range)") == true
local faceCheck = isSettingActive("Auto Parry", "Face Directional Check") == true
if faceCheck then
ap.SetAggressiveMode(false)
ap.HRFaceAngleOverride = tonumber(Crown.Settings["Auto Parry_Directional Angle"]) or 120
else
ap.SetAggressiveMode(true)
ap.HRFaceAngleOverride = nil
end
if Crown.HR7SetAuto then
pcall(Crown.HR7SetAuto, isEnabled and inGame == true)
end
end
Crown.SyncParryEngine = syncParryEngine
local parryConn = RunService.RenderStepped:Connect(function(dt)
if not Crown.ParryEngine then
return
end
local inGame = isInActiveGameTeam(LocalPlayer) and not isKiller(LocalPlayer)
local isEnabled0 = (Crown.Settings["Auto Parry_Enabled"] == true)
pcall(syncParryEngine, isEnabled0, inGame)
if isKiller(LocalPlayer) or not isInActiveGameTeam(LocalPlayer) then
if isPermanentCooldown or isParryOnCooldown or isParryResolving then
resetParryState()
end
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.ParryLiveStatus = nil
Crown.ParryLiveColor = nil
return
end
if not isEnabled0 then
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.ParryLiveStatus = nil
Crown.ParryLiveColor = nil
return
end
local myChar = LocalPlayer.Character
local myHum = myChar and myChar:FindFirstChildWhichIsA("Humanoid")
local isAlive = myChar and myHum and (myHum.Health > 0)
local showOverlay = false -- PARRY STATUS overlay removed from the UI
if showOverlay and isAlive then
local isKeybinds = ((tonumber(Crown.Settings["Auto Parry_Overlay Type"]) or 1) == 2)
if isKeybinds then
if overlayBar.Visible then
overlayBar.Visible = false
end
else
if not overlayBar.Visible then
overlayBar.Visible = true
end
end
local apClient = _G.HR_ActiveParryClient
local clientCd = (apClient and apClient.isParryOnCooldown == true) or false
local clientResolving = (apClient and apClient.isParryResolving == true) or false
local stateText = "READY"
local stateColor = Crown.OverlayTheme.Ready
local fillFrac = 1.0
local peO = Crown.ParryEngine
local atkKind = peO and peO.HRAtkKind
local atkAge = tick() - (tonumber(peO and peO.HRAtkLast) or 0)
if atkKind and atkAge >= 0 and atkAge < 1.1 then
stateText = atkKind
stateColor = (atkKind == "KILLER LUNGE") and Color3.fromRGB(255, 55, 60) or Color3.fromRGB(255, 170, 60)
local lpO = _G.HR7_LUNGE_PRED
if type(lpO) == "table" and lpO.t and (os.clock() - lpO.t) < 0.3
        and lpO.conf == true and lpO.willHit == false then
if atkKind == "KILLER LUNGE" then
stateText = "LUNGE MISS"
elseif atkKind == "NORMAL ATTACK" then
stateText = "SLASH MISS"
end
end
fillFrac = 1.0
else
local ml30 = _G.HR7_MISS_LAST
if type(ml30) == "table" and ml30.kind and (os.clock() - ml30.t) < 1.1 then
stateText = ml30.kind
stateColor = (ml30.kind == "PARRY OK")
        and Color3.fromRGB(80, 235, 120)
        or (ml30.kind == "WASTED")
        and Color3.fromRGB(255, 170, 60)
        or (ml30.kind == "MISS-CD")
        and Color3.fromRGB(255, 120, 60)
        or Color3.fromRGB(255, 55, 60)
end
end
if stateText == "READY" then
if isPermanentCooldown then
stateText = "CD LOCK"
stateColor = Crown.OverlayTheme.Accent
fillFrac = 0
else
local nowCd = tick()
local remainCd = 0
local totalCd = tonumber(maxCooldownReceived) or 60
if isParryOnCooldown and cooldownEndTime ~= math.huge then
remainCd = cooldownEndTime - nowCd
if remainCd <= 0 then
isParryOnCooldown = false
cooldownEndTime = 0
remainCd = 0
end
end
local cuCd = _G.HR7_CD_UNTIL
if type(cuCd) == "number" and cuCd ~= math.huge then
local r2Cd = cuCd - os.clock()
if r2Cd > remainCd then
remainCd = r2Cd
if r2Cd > totalCd then
totalCd = r2Cd
end
end
end
if remainCd > 0.05 then
local totalInt = math.max(1, math.floor(totalCd + 0.5))
local elapsedCd = math.clamp(math.ceil(totalCd - remainCd), 1, totalInt)
stateText = string.format("CD %d/%d", elapsedCd, totalInt)
stateColor = Crown.OverlayTheme.Accent
fillFrac = math.clamp(1 - remainCd / math.max(totalCd, 1), 0, 1)
end
end
end
Crown.ParryLiveStatus = stateText
Crown.ParryLiveColor = stateColor
if not isKeybinds then
if lastBarStatus ~= stateText then
lastBarStatus = stateText
barStatusLbl.Text = stateText
if string.sub(stateText, 1, 3) == "CD " then
pcall(function()
barStatusLbl.TextSize = 18
game:GetService("TweenService"):Create(
barStatusLbl,
TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
{ TextSize = 14 }
):Play()
end)
end
end
if lastBarColor ~= stateColor then
lastBarColor = stateColor
barStatusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
barFill.BackgroundColor3 = stateColor
end
local roundedWidth = math.floor(fillFrac * 200) / 200
if lastBarWidth ~= roundedWidth then
local jump = math.abs(roundedWidth - (lastBarWidth < 0 and roundedWidth or lastBarWidth))
lastBarWidth = roundedWidth
if jump > 0.5 then
barFill.Size = UDim2.new(fillFrac, 0, 1, 0)
else
pcall(function()
game:GetService("TweenService"):Create(
barFill,
TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
{ Size = UDim2.new(fillFrac, 0, 1, 0) }
):Play()
end)
end
end
end
else
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.ParryLiveStatus = nil
Crown.ParryLiveColor = nil
end
end)
table.insert(Crown.Connections, parryConn)

if not Crown.HR7Loaded then
Crown.HR7Loaded = true
do
local P = {
        auto              = false,
        RANGE_MIN         = 1,
        RANGE_MAX         = 7.3,
        BAND_MAX          = 1.7,
        FRONT_MIN         = 0.25,
        PERP_EPS          = 0.4,
        KILLER_HALF_FALLBACK = 1,
        CLOSE_R           = 4.6,
        FACE_MIN          = -0.1,
        CONFIRM_FRAMES    = 0,
        BASIC_WIN         = 1.1,
        PROJ_K            = 0.12,
        PROJ_T_MAX        = 0.25,
        COMP_CAL          = 0,
        COMP_HOR          = 0.38,
        COMP_HOR_BASIC    = 0.55,
        COMP_MIN          = 1.6,
        LEAD_T            = 0.2,
        LEAD_MAX          = 2.5,
        LEAD_MAX_WALK     = 3,
        LEAD_MAX_DASH     = 2.5,
        DASH_ARM          = true,
        DASH_APPR         = 8,
        DASH_ARM_S        = 1,
        DASH_EARLY_M      = 1.2,
        DASH_PERP         = 2,
        DASH_COS          = 0.5,
        FW_BOUND          = 2,
        FW_FLIPS          = 2,
        FW_WIN_S          = 2,
        FW_TERM_S         = 0,
        BLEED_FRONT_BONUS = 1.5,
        CHASE_WIDE        = 1.5,
        HEADON_M          = 2,
        REL_PHOTO_M       = 3,
        REL_PERP_MAX      = 2,
        TAP_FAR_MAX       = 6.5,
        CLOSE_HARD        = 3,
        ANCHOR_ABSURD     = 15,
        FOTOCAP_ADD       = 2,
        ARC_BAND_MAX      = 3.6,
        ARC_COS_MIN       = 0.6,
        ARC_RISE          = 0.06,
        TIPVEC_MAX        = 0,
        APPR_PEAK         = true,
        RANGE_USE_COMP    = true,
        ARM_CLOSE_MIN     = 2,
        ARM_TIP_MAX       = 4.5,
        ARM_LATRATIO      = 0.7,
        ARM_APPR          = 12,
        DESYNC_FLOOR      = 1,
        DESYNC_TOPUP      = { Masked = 2 },
        DESYNC_BURST      = 10,
        DESYNC_TELE_M     = 2.5,
        DESYNC_KTRU       = 2.5,
        UNSTABLE_POLL_MS  = 0.06,
        UNSTABLE_PING_JUMP= 60,
        UNSTABLE_HOR_ADD  = 0.12,
        UNSTABLE_DESYNC   = 1,
        UNSTABLE_HOLD_S   = 0.75,
        FAST_PATH         = true,
        FAST_CLOSE_DIST   = 1.8,
        FAKE_WARY_TTL     = 6.0,
        FAKE_WARY_DELAY   = 0.08,
        FAST_CLOSE_FACE   = -0.5,
        VAULT_ZONE        = 6.0,
        NET_CONFIRM       = 0.10,
        HITFRAME_GATE     = true,
        HIT_LEAD          = 0.30,
        HIT_HOLD_MAX      = 0.60,
        HIT_LEAD_MIN      = 0.10,
        HIT_LEAD_CAP      = 0.60,
        HIT_LEARN         = true,
        HIT_MIN_SAMPLES   = 2,
        HIT_SPREAD        = 0.12,
        DENY_RETRY_S      = 1.0,
        DEADMAN           = true,
        DEADMAN_T         = 0.40,
        DEADMAN_LEAD_F    = 0.60,
        DEADMAN_FACE      = -0.2,
        DEADMAN_MAX_TRY   = 90,
        LATE_GATE         = true,   -- tolak tap kalau animasi serangan sudah lewat frame hit / sudah selesai
        LATE_TOL          = 0.15,   -- toleransi (detik) setelah frame hit sebelum dianggap telat
        ARRIVAL_PRED      = true,   -- tap pada waktu hit walau killer belum masuk ring, kalau diprediksi sampai
        ARRIVAL_MARGIN    = 0.5,
        LPL_DECEL_GATE    = true,
        LPL_DECEL_RATIO   = 0.6,
        LPL_DECEL_MIN_DIST= 3.5,
        LP_ADAPT          = true,
        LP_LEAD_MIN       = 0.14,
        LP_LEAD_MAX       = 0.40,
        FAST_BAND         = 5,
        FAST_COS_MIN      = 0.5,
        FAST_PRED_T       = 0.18,
        FAST_TTL          = 0.3,
        FAST_SUPER_DIST   = 7.0,
        FAST_SUPER_FACE   = -0.5,
        WB_PRED           = true,
        WB_TICK           = 0.06,
        WB_MIN_DIST       = 2.0,
        WB_NEAR           = 4.5,
        SS_FUSION         = true,
        FUSE_LOW          = 45,
        FUSE_LOW_MIN      = 35,
        FUSE_LOW_MAX      = 70,
        FUSE_STEP_UP      = 3,
        FUSE_STEP_DOWN    = 2,
        FUSE_ZONE         = 7.0,
        KAL_Q             = 1.2,
        KAL_R             = 0.35,
        KAL_CAP           = 32,
        KAL_TTL           = 0.5,
        FEINT_DOT_DROP    = 0.35,
        FEINT_WIN         = 0.35,
        FEINT_HOLD        = 0.5,
        FEINT_STILL       = 0.4,
        PROF_TTL          = 1.0,
        SND_TTL           = 1.5,
        CP_TMAX           = 1.2,
        PING_JIT_ADD      = 0.05,
        PING_JIT_MAX      = 0.08,
        WC2               = true,
        WB_SPHERE_R       = 1.6,
        WB_WEAPON_R       = 1.0,
        WB_H_LOW          = -2.0,
        WB_H_HIGH         = 1.8,
        WB_PATH_N         = 4,
        WB_LANE_W         = 3.0,
        WB_MEM_TTL        = 0.6,
        WB_MEM_HOLD_TTL   = 0.3,
        WB_CAST_MAX       = 24,
        WB_CORNER_TTL     = 0.35,
        WB_DYN_MAX        = 12,
        PARRY_K3          = true,
        PARRY_TMIN        = 0.001,
        PARRY_RCLICK      = true,
        STALE_DMG         = 0.15,
        HB_TAP_DIST       = 6,
        HB_FALLBACK_S     = 0.12,
        TAP_AT            = 0,
        LUNGE_PRED        = true,
        LP_SWING_PRED     = true,
        LP_SWING_MIN      = 6.0,
        LP_REACH          = 5.5,
        LP_TMAX           = 1.2,
        LP_LEAD           = 0.22,
        LP_MIN_SPEED      = 12,
        LP_CONF_MARGIN    = 1.35,
        LP_CONTACT        = 7.0,
        LP_LEAD_SWING     = 0.40,
        LP_PING_MAX       = 0.18,
        LP_PING_ADD       = 0.04,
        LP_SWING_WAIT_MAX = 0.45,
        HEAD_PRED         = true,
        HP8_REACH         = 4.5,
        HP8_MARGIN        = 1.35,
        HP8_MIN_SPEED     = 6.0,
        HP8_TMAX          = 1.2,
        HP8_FRESH         = 0.25,
        HP8_CONTACT       = 4.0,
        LUNGE_LIVE        = true,
        LPL_SPEED_DASH    = 22.0,
        LPL_SPEED_DEAD    = 18.0,
        LPL_STILL_FRAMES  = 2,
        LPL_SAMPLE_MIN    = 0.03,
        LPL_MELEE_EXEMPT  = 2.0,
        LUNGE_WIN_BUDGET  = true,
        LUNGE_WIN_REAL    = 0.8,
        LUNGE_WIN_MARGIN  = 0.15,
        LPL_SPEED_DASH2   = 15.0,
        TAP_REFRACT       = 0,
        NO_REFIRE         = true,
        OPT_A_TAP         = false,
        OPT_A_DELAY_MS    = 180,
        TAP_ON_HOLD       = false,
        TAP_HOLD_SEC      = 0,
        TAP_HOLD_SPD      = 0,
        HOLD_CFG          = true,
        HOLD_FACE         = true,
        HOLD_FACE_MIN     = -0.5,
        SPEC_DELAY        = 0.6,
        SPEC_FACE_DIST    = 15,
        SPEC_RANGE        = 55,
        SPEC_CLOSE        = 9.5,
        SPEC_CLOSE_IDS    = { ["80411309607666"]=true, ["100014992013740"]=true },
        SPEC_CLOSE_HOP    = 0.2,
        SPEC_CLOSE_MAXHOPS= 6,
        SPEC_RING_DIST    = 20,
        SPEC_RING_ARM_DIST= { ["98163597193511"]=22 },
        SPEC_RING_IDS     = { ["98163597193511"]=true, ["106871536134254"]=true },
        SPEC_RING_DELAY   = { ["98163597193511"]=0.9, ["106871536134254"]=0.7 },
        SPEC_RING_FLEE    = 5,
        SPEC_EARLY_M      = 1.2,
        SPEC_AIM_SCHED_MIN= 0,
        SPEC_AIM_FIRE_MIN = 0.3,
        HIDDEN_TAP_DIST   = 10,
        HIDDEN_DASH_JUMP  = 15,
        HIDDEN_DASH_APPR  = 12,
        HIDDEN_REV_S      = 2,
        TARGET_GUARD      = true,
        VICTIM_GUARD      = true,
        VICTIM_LOWHP      = 0.25,
        TARGET_MARGIN     = 2.5,
        TARGET_COS        = 0.7,
        TARGET_CLOSE_EXEMPT      = 4,
        TARGET_CLOSE_EXEMPT_CLOSE= 2,
        THIRD_PARTY_GUARD = true,
        TP_MELEE_EXEMPT   = 2.0,
        TP_REACH_PAD      = 1.5,
        TP_CLOSER_MARGIN  = 1.0,
        TP_FACE_MIN       = -0.5,
        TP_PERP_MAX       = 2.5,
        TP_FACE_EPS       = 0.05,
        TP_HIT_FRESH      = 0.6,
        VCOS_DENY_MIN     = 0.5,
        VCOS_DENY_DIST    = 2.2,
        VCOS_VSPD_MAX     = 3,
        -- facing gate ("Face Directional Check"); all uncalibrated, tune in game
        BEHIND_PAD_DEG    = 20,   -- added to half of "Directional Angle"
        BEHIND_CONTACT    = 2.5,  -- studs: jarak kontak, cone dilonggarkan (bukan dimatikan)
        CONTACT_HALF_DEG  = 100,  -- setengah-sudut cone saat kontak: hanya tahan bila jelas di BELAKANG killer
        BEHIND_LEAD_S     = 0.15, -- how far ahead a killer's turn is predicted (ping is added)
        -- CONE SYNC v2 (uncalibrated, tune in game): cone vs badan + prediksi sampai frame hit
        CONE_SYNC         = true,
        CONE_BODY_R       = 1.0,  -- studs: setengah lebar badan yang dipakai untuk toleransi sudut
        CONE_LASTCHANCE_S = 0.06, -- sisa waktu ke frame hit di bawah ini: toleransi sudut ditambah
        CONE_LASTCHANCE_DEG = 10,
        TUBE_PAD          = 0.5,
        TUBE_Y_TOL        = 1.5,
        TUBE_FACE_MIN     = -0.5,
        TUBE_FACE_DIST    = 3.5,
        VIM_INJECT        = false,
        WINDUP_PROBE      = true,
        WINDUP_PROBE_AGE  = 0,
        RELEASE_CONFIRM   = true,
        PURE_MODE         = false,
        BLADE_GATE        = false,
        LEAD_CAP          = 0,
        SPIN8 = {
                RATE_MIN  = 1.5,
                POST_S    = 0.08,
                TEMPO     = 0,
                CLOSE_PAD = 0.5,
                EARLY_RATE= 2.5,
                EARLY_RAD = 10,
                EARLY_LAT = 25,
                EARLY_RANGE=8.1,
                VC_MIN    = -1.05,
                SUSTAIN_TURN = 2,
        },
        SIDE8 = {
                REACH    = nil,
                BAND_FAR = 3,
                REL_PERP = 2,
        },
        T_HOLD = { MAX = 3.5, COS = 0.2 },
        STRICT_BACK_CLOSE = { MAX = 2.89, COS = 0.2 },
}

local SPEC_DELAY_BY_ID = {
        ["80411309607666"]   = 0.6,
        ["100014992013740"]  = 0.6,
        ["98163597193511"]   = 0.5,
        ["106871536134254"]  = 0.7,
}
local SPEC_ARMED_IDS  = { "80411309607666","100014992013740",
                          "98163597193511","106871536134254" }
local LUNGE_ANIM_IDS  = { "110355011987939","105374834496520","115244153053858",
        "135002183282873","122812055447896","118907603246885","113255068724446",
        "132817836308238","117042998468241","138720291317243","84926129581106",
        "129626174716003","93902163029544","125430111937587","127417297154354",
        "104540716539347" }
local DASH_ANIM_IDS   = { "139369275981139","111920872708571","130593238885843",
        "135029251763856","121216847022485","78935059863801","78432063483146",
        "74968262036854","129784271201071","133963973694098","81963230963908",
        "113691709436161","75618342544502","101636125032002","83333467665074",
        "79310600168078" }
local WEAPON_REACH_OVERRIDE = {
        ["118907603246885"] = 7.6,
        ["110355011987939"] = 6.7,
}
local EXTRA_ANIM_IDS  = { "98833771436786","71621077730103","88848807662765",
        "123809268724645","110360975271091","74532620598483","96199016084581",
        "75762828906633","111229698330816","92125118598365","119367394383893",
        "134595759785108" }
local AGGRO_WEAPON_IDS = { "84926129581106","129626174716003","117042998468241",
        "93902163029544","113255068724446","125430111937587","105374834496520",
        "135002183282873","127417297154354","104540716539347","81963230963908",
        "113691709436161","133963973694098","75618342544502","74968262036854" }
local AGGRO_CFG = { D = 9, AGGRO = 9, DETECT = 10, WAIT = 1.5 }
local ANIM_SAFE_WORDS7 = { "grab", "carry", "hook", "vault", "climb",
        "stun", "stagger", "spear", "throw", "charge", "put away",
        "take out", "trap", "search", "taunt", "laugh", "point",
        "wipe", "open", "repair", "generator", "unhook", "rescue",
        "idle", "walk", "run", "fall", "jump", "sit", "crawl",
        "dodge", "flinch", "react", "wake", "emote", "dance",
        "equip", "unequip", "pallet", "break", "damage", "gen",
        "kick", "smash", "destroy" }
local SWING_ANIM_IDS  = { "85030641905220","121571390309073","80411309607666",
        "99472251587670","130585295123651","123047897844134" }
local HB_PATS = { "SlashHitboxDebug_", "WallHitboxCollider", "SpearHitbox" }

local HANX_EXTRA_IDS42 = {
"71008020992570", "72742711718023", "72908958549833", "73923929500477",
"75857500533792", "76385865186777", "76503974441748", "77081789642514",
"79935565590141", "79965656177566", "82666958311998", "83873880822918",
"84525330720658", "89185525343404", "92362656727126", "92554564590253",
"96839438835309", "102055678391920", "104689417033027", "109402730355822",
"112166042383605", "112633191985365", "112840768179724", "117207742458428",
"119752564209631", "123812278891591", "124706657239027", "124735239320776",
"125224839697689", "126081405469607", "126497551689502", "126527634689050",
"126626340093785", "126751859125353", "128241974219045", "130012819736632",
"133002120549396", "133881825716964", "134838390519433", "135403091566760",
"135727476735024", "136365031119137", "137504605181913", "137688077908355",
"137795837089724", "137846825408335", "138045669415653", "117187218825161",
"105221485497534", "86868198964957", "134758728973154", "132636403911470",
"125350153877085", "2874840706", "110850539331763", "72042024",
}
local HANX_EXTRA_SET42 = {}
for _, v42 in ipairs(HANX_EXTRA_IDS42) do
HANX_EXTRA_SET42[v42] = true
end
local HANX_LUNGE_SET42 = { ["117070354890871"] = true }
local HANX_DASH_SET42 = { ["73681849513551"] = true }
local HANX_NO_TAP_IDS42 = {
"86266790353635", "84093948968516", "102746205979822", "99210996402874",
"121108316060822", "109928123357793", "110466971021611", "110355011987939",
"135181748009911", "77210283630654", "108211560927158", "104192089592095",
"109257644640676", "98163597193511", "111223305405046", "75258958842388",
"93136435416899", "92098503722633", "117886494230451",
"101443662521580", "127622545856523", "76744850905644", "71001061734896",
"129669521834246",
}
local HANX_NO_TAP_SET42 = {}
for _, v42 in ipairs(HANX_NO_TAP_IDS42) do
HANX_NO_TAP_SET42[v42] = true
end

local State = {
        swing          = nil,
        swingCounter   = 0,
        chaseLatched   = false,
        tickN          = 0,
        lastPollT      = 0,
        relDenied      = nil,
        relDubious     = false,
        relT           = 0,
        spinBack8      = false,
        desyncWhyR     = nil,
        desyncAddR     = 0,
        desyncLogged   = false,
        desyncKey      = nil,
        closeArmed     = false,
        armedLogged    = false,
        chaseLogged    = false,
        victimLogged   = false,
        lastDist       = nil,
        lastPartDist   = 0,
        minPerp        = 1e9,
        startDist      = 0,
        reach          = 0,
        fwArmed        = false,
        isLunge        = false,
        isLungeReal    = false,
        wasWindup      = true,
        confirm        = 0,
        tapped         = false,
        hp0            = -1,
        dmgFirst       = false,
        hbSeen         = false,
        fastTicket     = nil,
        blindTags      = {},
        targetDist     = nil,
}

local tapGateT8, lastTapT8, tapCnt8, tapTgt8 = 0, 0, 0, nil
local hbRec8, hbLog8, spinRec8 = {}, {}, {}
local hbTapLast8 = {}
local seenAnimators7, lastKillers7 = {}, {}
local HR7curK = nil
local myLastHp7 = -1
local hbCleanupTick = 0
local GUIHijack = { func = nil, upv = nil, ok = false }
local registerSwing, fastTry, predictAndTap, executeTap
local RS7 = game:GetService("RunService")
local Players7 = game:GetService("Players")

local function localChar()
        return Players7.LocalPlayer and Players7.LocalPlayer.Character or nil
end
local function localHum()
        local c = localChar()
        return c and c:FindFirstChildOfClass("Humanoid") or nil
end
local function snapshotVictimHp()
        local h = localHum()
        return h and h.Health or -1
end
local function faceCosine(hrpK, hrpV)
        local look = Vector3.new(hrpK.CFrame.LookVector.X, 0, hrpK.CFrame.LookVector.Z)
        local toV  = Vector3.new(hrpV.Position.X - hrpK.Position.X, 0, hrpV.Position.Z - hrpK.Position.Z)
        if toV.Magnitude < 0.01 then return 1 end
        if look.Magnitude < 0.01 then return 0 end
        return look.Unit:Dot(toV.Unit)
end
local headCosine8 = function(kChar, vHrp)
        local kHead = kChar and kChar:FindFirstChild("Head")
        local hrpK = kChar and kChar:FindFirstChild("HumanoidRootPart")
        if not (kHead and hrpK and vHrp) then return nil end
        local look = kHead.CFrame.LookVector
        local toV = vHrp.Position - kHead.Position
        if toV.Magnitude < 0.01 then return 1 end
        if look.Magnitude < 0.01 then return 0 end
        return look.Unit:Dot(toV.Unit)
end
local faceFlickRec8 = {}
local faceFlickRate8 = function(kChar)
        local kHead = kChar and kChar:FindFirstChild("Head")
        if not kHead then return 0 end
        local nowF = os.clock()
        local lk = kHead.CFrame.LookVector
        local rec = faceFlickRec8[kChar]
        local rate = 0
        if rec and rec.t and rec.l and (nowF - rec.t) > 0.01 and (nowF - rec.t) < 0.5 then
                local m = rec.l.Magnitude * lk.Magnitude
                if m > 0.0001 then
                        local dtF = nowF - rec.t
                        local dotF = rec.l.X * lk.X + rec.l.Y * lk.Y + rec.l.Z * lk.Z
                        local ang = math.acos(math.clamp(dotF / m, -1, 1))
                        rate = ang / dtF
                end
        end
        faceFlickRec8[kChar] = { l = lk, t = nowF }
        return rate
end
local flickPassT8 = {}
local faceCheckFused8 = function(kChar, hrpK, hrpV)
        local body = faceCosine(hrpK, hrpV) or -1.0
        local fused = body
        local head = headCosine8(kChar, hrpV)
        if head then
                fused = math.max(fused, head)
        end
        if hrpK and hrpV and math.abs(hrpK.Position.Y - hrpV.Position.Y) > 4 then
                local look3 = hrpK.CFrame.LookVector
                local toV3 = hrpV.Position - hrpK.Position
                if toV3.Magnitude > 0.01 and look3.Magnitude > 0.01 then
                        local c3 = look3.Unit:Dot(toV3.Unit)
                        fused = math.max(fused, c3 * 0.9)
                end
        end
        local rate = faceFlickRate8(kChar)
        if rate > 6.0 and head and head >= 0.0 then
                flickPassT8[kChar] = os.clock() + 0.3
        end
        if (flickPassT8[kChar] or 0) > os.clock() then
                fused = math.max(fused, 0.5)
        end
        return fused
end
local vA8Params = RaycastParams.new()
vA8Params.FilterType = Enum.RaycastFilterType.Exclude
vA8Params.IgnoreWater = true
local vA8Cache = { char = nil, pos = nil, t = 0, res = false }
local function vA8Solid(inst)
        if not inst then return false end
        if inst.CanCollide == false then return false end
        if (inst.Transparency or 0) > 0.9 then return false end
        return true
end
local function vA8Blocked(posA, posB)
        local dir = posB - posA
        local len = dir.Magnitude
        if len < 0.05 then return false end
        local okR, res = pcall(workspace.Raycast, workspace, posA, dir, vA8Params)
        if not okR or not res then return false end
        if not vA8Solid(res.Instance) then return false end
        return res.Distance < len * 0.85
end
local corridorBlocked8 = function(kChar, kPos, vPos)
        local c = localChar()
        if not (kChar and kChar.Parent and c) then return false end
        vA8Params.FilterDescendantsInstances = { kChar, c }
        if not vA8Blocked(kPos, vPos) then return false end
        local dir = vPos - kPos
        local flat = Vector3.new(dir.X, 0, dir.Z)
        if flat.Magnitude < 0.05 then return false end
        local f = flat.Unit
        local perp = Vector3.new(-f.Z, 0, f.X)
        local blocked3 = 0
        for _, off in ipairs({ 0.0, 1.5, -1.5 }) do
                if vA8Blocked(kPos + perp * off, vPos) then blocked3 = blocked3 + 1 end
        end
        return blocked3 >= 3
end
local corneredCache8 = { t = 0, res = false }
local corneredNow8 = function()
        local c = localChar()
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local nowC = os.clock()
        if (nowC - corneredCache8.t) < 0.1 then return corneredCache8.res end
        local exC = { c }
        local kFolderC = workspace:FindFirstChild("Killers")
        if kFolderC then table.insert(exC, kFolderC) end
        local plSvcC = game:GetService("Players")
        for _, pl in ipairs(plSvcC:GetPlayers()) do
                if pl ~= LocalPlayer and pl.Character then table.insert(exC, pl.Character) end
        end
        vA8Params.FilterDescendantsInstances = exC
        local blocked = 0
        for _, dir in ipairs({ Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }) do
                local okR, res = pcall(workspace.Raycast, workspace, hrp.Position, dir * 2.2, vA8Params)
                if okR and res and vA8Solid(res.Instance) then blocked = blocked + 1 end
        end
        local r = blocked >= 3
        corneredCache8.t = nowC
        corneredCache8.res = r
        return r
end
_G.HR7_CORNERED_GET = corneredNow8
local wbParams8 = RaycastParams.new()
wbParams8.FilterType = Enum.RaycastFilterType.Exclude
wbParams8.IgnoreWater = true
local wbSolid8 = function(inst)
        if not inst then return false end
        if inst.CanCollide == false then return false end
        if (inst.Transparency or 0) > 0.9 then return false end
        return true
end
local wbRay8 = function(aPos, bPos, kChar, vChar)
        local dirW = bPos - aPos
        local lenW = dirW.Magnitude
        if lenW < 0.05 then return false end
        local exW = {}
        if kChar then exW[#exW + 1] = kChar end
        if vChar then exW[#exW + 1] = vChar end
        wbParams8.FilterDescendantsInstances = exW
        local okR, resW = pcall(workspace.Raycast, workspace, aPos, dirW, wbParams8)
        if not okR or not resW then return false end
        if not wbSolid8(resW.Instance) then return false end
        return resW.Distance < lenW * 0.85
end
local wallHit8Cache = { char = nil, pos = nil, t = 0, res = false }
local wallHitbox8 = function(kChar, kPos, vPos)
        if not (kChar and kChar.Parent and kPos and vPos) then return false end
        local nowW = os.clock()
        local cW = wallHit8Cache
        if cW.char == kChar and cW.pos
                and (cW.pos - kPos).Magnitude < 1.0
                and (nowW - cW.t) < (P.WB_TICK or 0.06) then
                return cW.res
        end
        local corW, wepW = false, false
        local okC, corR = pcall(corridorBlocked8, kChar, kPos, vPos)
        if okC and corR == true then corW = true end
        pcall(function()
                local toolW = kChar:FindFirstChildOfClass("Tool")
                local hndW = toolW and toolW:FindFirstChild("Handle")
                if hndW then
                        wepW = wbRay8(hndW.Position, vPos, kChar, localChar())
                end
        end)
        local dW = (vPos - kPos).Magnitude
        local resB = corW and (wepW or dW > (P.WB_NEAR or 4.5))
        wallHit8Cache.char = kChar; wallHit8Cache.pos = kPos
        wallHit8Cache.t = nowW; wallHit8Cache.res = resB
        _G.HR7_WALL_LAST = { blocked = resB, src = corW and
                (wepW and "koridor+senjata" or
                (resB and "koridor-jauh" or "koridor-buka")) or "buka",
                t = nowW }
        return resB
end
_G.HR7_WALL_GET = wallHitbox8
local SS35 = {}
_G.HR7_SS35 = SS35
SS35.state35 = {}
SS35.prof35 = {}
SS35.snd35 = {}
SS35.sndConn35 = {}
SS35.arrCache35 = { k = nil, cp = nil, t = 0, res = false }
SS35.jitEMA = 0
SS35.fuseTh = nil
SS35.lastFeint = nil
SS35.lastScore = nil

SS35.on = function()
        if P.SS_FUSION == false then return false end
        local okS, act = pcall(isSettingActive, "Auto Parry",
                "Super Sensor Fusion")
        if not okS then return true end
        return act == true
end

SS35.PROFILES = {
        { id = "abysswalker", spd = 19.125, lspd = 27, ldur = 0.5 },
        { id = "slasher",     spd = 19.125, lspd = 24, ldur = 0.9 },
        { id = "masked",      spd = 19.6,   lspd = 36, ldur = 0.6 },
        { id = "jeff",        spd = 19.6,   lspd = 24, ldur = 0.5 },
        { id = "veil",        spd = 18.7,   lspd = 24, ldur = 0.5 },
        { id = "stalker",     spd = 18.7,   lspd = 24, ldur = 0.5 },
        { id = "hidden",      spd = 18.7,   lspd = 24, ldur = 0.5 },
        { id = "cure",        spd = 19.125, lspd = 24, ldur = 0.5 },
        { id = "butcher",     spd = 19.125, lspd = 24, ldur = 0.5 },
}
SS35.DEFPROF = { id = "umum", spd = 19.6, lspd = 24, ldur = 0.5 }
SS35.getProf = function(kChar)
        if not kChar then return SS35.DEFPROF end
        local nowP = os.clock()
        local c = SS35.prof35[kChar]
        if c and (nowP - c.t) < (P.PROF_TTL or 1.0) then return c.p end
        local nm = ""
        pcall(function()
                nm = string.lower(tostring(kChar.Name))
        end)
        pcall(function()
                local h = kChar:FindFirstChildOfClass("Humanoid")
                if h then
                        nm = nm .. " "
                                .. string.lower(tostring(h.DisplayName or ""))
                end
        end)
        local p = SS35.DEFPROF
        for i = 1, #SS35.PROFILES do
                if nm:find(SS35.PROFILES[i].id, 1, true) then
                        p = SS35.PROFILES[i]
                        break
                end
        end
        SS35.prof35[kChar] = { p = p, t = nowP }
        return p
end

SS35.kal = function(kChar, fallbackV)
        local st = SS35.state35[kChar]
        if not st or (os.clock() - st.t) > (P.KAL_TTL or 0.5) then
                return fallbackV
        end
        if st.v.Magnitude > (P.KAL_CAP or 32) then
                return st.v.Unit * (P.KAL_CAP or 32)
        end
        return st.v
end
SS35.kalConf = function(kChar)
        local st = SS35.state35[kChar]
        return (st and st.conf) or 0
end
SS35.kalStep = function(kChar, kHrp, nowK)
        if not (kChar and kChar.Parent and kHrp and kHrp.Parent) then
                return
        end
        local posK = kHrp.Position
        local st = SS35.state35[kChar]
        if not st then
                SS35.state35[kChar] = { v = Vector3.new(0, 0, 0), p = 1.0,
                        conf = 0, t = nowK, lx = posK.X, lz = posK.Z,
                        lt = nowK }
                return
        end
        local dtK = nowK - st.lt
        if dtK < 0.016 then return end
        local ivK = Vector3.new((posK.X - st.lx) / dtK, 0,
                (posK.Z - st.lz) / dtK)
        st.p = st.p + (P.KAL_Q or 1.2) * dtK
        local kK = st.p / (st.p + (P.KAL_R or 0.35))
        kK = math.clamp(kK, 0.05, 0.95)
        local innovK = ivK - st.v
        st.v = st.v + innovK * kK
        st.p = st.p * (1 - kK)
        st.conf = math.clamp(1 - innovK.Magnitude / 10, 0, 1)
        if st.v.Magnitude > (P.KAL_CAP or 32) then
                st.v = st.v.Unit * (P.KAL_CAP or 32)
        end
        st.lx = posK.X; st.lz = posK.Z; st.lt = nowK; st.t = nowK
        local humK = kChar:FindFirstChildOfClass("Humanoid")
        if kHrp.AssemblyLinearVelocity.Magnitude < 2 and humK
                and humK.MoveDirection.Magnitude < 0.05 then
                st.v = Vector3.new(0, 0, 0)
        end
end

do
        local kalConn35 = game:GetService("RunService").Heartbeat:Connect(
                function()
                        pcall(function()
                                if isKiller(LocalPlayer) or SS35.on() ~= true then return end
                                local nowL = os.clock()
                                local myC = localChar()
                                local myH = myC
                                        and myC:FindFirstChild("HumanoidRootPart")
                                if not myH then return end
                                local listL = getCachedKillers()
                                if type(listL) ~= "table" then return end
                                local seenL = {}
                                for i = 1, #listL do
                                        local kc = listL[i]
                                        if kc and kc.Parent then
                                                seenL[kc] = true
                                                local kHrp = kc
                                                        :FindFirstChild("HumanoidRootPart")
                                                if kHrp then
                                                        if (kHrp.Position
                                                                - myHrp.Position).Magnitude
                                                                <= 45 then
                                                                SS35.kalStep(kc, kHrp, nowL)
                                                        end
                                                        if not SS35.sndConn35[kc] then
                                                                pcall(function()
                                                                        SS35.sndConn35[kc] =
                                                                                kc.DescendantAdded:Connect(
                                                                                function(inst)
                                                                                        pcall(function()
                                                                                                if inst:IsA("Sound") then
                                                                                                        local nS =
                                                                                                                string.lower(tostring(inst.Name))
                                                                                                        if nS:find("swing")
                                                                                                                or nS:find("slash")
                                                                                                                or nS:find("attack")
                                                                                                                or nS:find("windup")
                                                                                                                or nS:find("whoosh")
                                                                                                                or nS:find("swipe")
                                                                                                                or nS:find("strike") then
                                                                                                                SS35.snd35[kc] =
                                                                                                                        os.clock()
                                                                                                        end
                                                                                                end
                                                                                        end)
                                                                                end)
                                                                end)
                                                        end
                                                end
                                        end
                                end
                                for kc, stL in pairs(SS35.state35) do
                                        if not seenL[kc]
                                                and (nowL - stL.t) > 2 then
                                                SS35.state35[kc] = nil
                                        end
                                end
                        end)
                end)
        if Crown and Crown.Connections then
                pcall(function()
                        table.insert(Crown.Connections, kalConn35)
                end)
        end
end
SS35.sndFresh = function(kChar, nowS)
        local tS = SS35.snd35[kChar]
        return (tS ~= nil and (nowS - tS) < (P.SND_TTL or 1.5)) or false
end

SS35.jitter = function()
        return SS35.jitEMA or 0
end

SS35.solve = function(relX, relZ, rvX, rvZ, rEff, tmax)
        local aS = rvX * rvX + rvZ * rvZ
        if aS < 0.04 then return nil end
        local bS = 2 * (relX * rvX + relZ * rvZ)
        local cS = relX * relX + relZ * relZ - rEff * rEff
        local disc = bS * bS - 4 * aS * cS
        if disc < 0 then return nil end
        local sq = math.sqrt(disc)
        local t1 = (-bS - sq) / (2 * aS)
        local t2 = (-bS + sq) / (2 * aS)
        local tS = nil
        if t1 >= 0 then
                tS = t1
        elseif t2 >= 0 then
                tS = t2
        end
        if not tS or tS > (tmax or 1.2) then return nil end
        return tS
end

SS35.arrivalBlocked = function(kChar, kPos, cpX, cpZ)
        local nowA = os.clock()
        local cpKey = string.format("%.1f,%.1f", cpX, cpZ)
        local cA = SS35.arrCache35
        if cA.k == kChar and cA.cp == cpKey
                and (nowA - cA.t) < (P.WB_TICK or 0.06) then
                return cA.res
        end
        local okA, resA = pcall(function()
                local cp35 = Vector3.new(cpX, kPos.Y, cpZ)
                local dirA = cp35 - kPos
                local dA = dirA.Magnitude
                if dA < 0.05 then return false end
                dirA = dirA.Unit
                local perp = Vector3.new(-dirA.Z, 0, dirA.X)
                local blocked35 = 0
                local vCharA = localChar()
                for i = 1, 3 do
                        local offA = (i - 2) * 1.5
                        if wbRay8(kPos + perp * offA,
                                cp35 + perp * offA, kChar, vCharA) then
                                blocked35 = blocked35 + 1
                        end
                end
                return blocked35 >= 3
        end)
        local resB = (okA and resA == true) or false
        cA.k = kChar; cA.cp = cpKey; cA.t = nowA; cA.res = resB
        return resB
end

SS35.feint = function(swF, kChar, kPos, vPos, nowF, kLook)
        if not (swF and kChar and kPos and vPos and kLook) then
                return false
        end
        local toMeF = Vector3.new(vPos.X - kPos.X, 0,
                vPos.Z - kPos.Z)
        if toMeF.Magnitude < 0.01 then return false end
        local dotF = kLook:Dot(toMeF.Unit)
        local h = swF.feintHist35
        if not h then h = {}; swF.feintHist35 = h end
        h[#h + 1] = { t = nowF, d = dotF }
        while #h > 32 do table.remove(h, 1) end
        local cutF = nowF - (P.FEINT_WIN or 0.35)
        local oldF = nil
        for i = 1, #h do
                if h[i].t <= cutF then
                        oldF = h[i].d
                else
                        break
                end
        end
        local trig = false
        if oldF and (oldF - dotF) >= (P.FEINT_DOT_DROP or 0.35) then
                trig = true
        end
        if not trig and swF.isLungeReal then
                local kvF = SS35.kal(kChar, nil)
                if kvF and kvF.Magnitude < 2.0 then
                        swF.feintStill35 = (swF.feintStill35 or 0)
                                + (nowF - (swF.feintT35 or nowF))
                        swF.feintT35 = nowF
                        if swF.feintStill35 >= (P.FEINT_STILL or 0.4) then
                                trig = true
                        end
                else
                        swF.feintStill35 = 0
                        swF.feintT35 = nil
                end
        end
        if trig then
                swF.feint35 = nowF
                SS35.lastFeint = nowF
        end
        return trig or (swF.feint35 ~= nil
                and (nowF - swF.feint35) < (P.FEINT_HOLD or 0.5))
end

SS35.score = function(swS, kChar, kPos, vHrp, velXZ, cosFace, kDist, nowS)
        if not (swS and kChar and kPos and vHrp and vHrp.Parent
                and nowS) then
                return nil
        end
        local sc = 0
        local profS = SS35.getProf(kChar)
        local cpS = _G.HR7_CPRED
        local freshS = (type(cpS) == "table") and cpS.t0 ~= nil
                and ((nowS - cpS.t0) < 0.25) or false
        local hitS = freshS and cpS.willHit == true or false
        if hitS then
                sc = sc + math.clamp(
                        30 * (1 - (cpS.t or 9) / (P.CP_TMAX or 1.2)), 0, 30)
        end
        local kvS = SS35.kal(kChar, nil) or velXZ
        if kvS then
                local vvS = vHrp.AssemblyLinearVelocity
                local toMeS = Vector3.new(vHrp.Position.X - kPos.X, 0,
                        vHrp.Position.Z - kPos.Z)
                if toMeS.Magnitude > 0.01 then
                        local relS = Vector3.new(kvS.X - vvS.X, 0,
                                kvS.Z - vvS.Z)
                        local closingS = relS:Dot(toMeS.Unit)
                        if closingS > 1 then
                                local wS = math.clamp(
                                        0.6 + SS35.kalConf(kChar) * 0.4, 0.6, 1.0)
                                sc = sc + math.clamp(closingS / 8, 0, 1) * 20 * wS
                        end
                end
        end
        if hitS then
                if not SS35.arrivalBlocked(kChar, kPos, cpS.x, cpS.z) then
                        sc = sc + 20
                end
        else
                local wlS = _G.HR7_WALL_LAST
                if type(wlS) == "table" then
                        if wlS.blocked == false then sc = sc + 20 end
                else
                        sc = sc + 10
                end
        end
        if (cosFace or -1) >= -0.5 then sc = sc + 10 end
        sc = sc + 10
        if hitS and (cpS.t or 9) <= (profS.ldur or 0.5) + 0.3 then
                sc = sc + 5
        end
        if SS35.sndFresh(kChar, nowS) then sc = sc + 5 end
        if (SS35.jitter() or 0) > (P.PING_JIT_MAX or 0.08) then
                sc = sc - 10
        end
        return math.clamp(math.floor(sc + 0.5), 0, 100)
end

SS35.reset = function()
        SS35.state35 = {}
        SS35.prof35 = {}
        SS35.snd35 = {}
        SS35.arrCache35 = { k = nil, cp = nil, t = 0, res = false }
        SS35.jitEMA = 0
        SS35.fuseTh = P.FUSE_LOW or 45
        SS35.lastFeint = nil
        SS35.lastScore = nil
end
SS35.reset()
local SS36 = {}
_G.HR7_SS36 = SS36
SS36.mem36 = {}
SS36.dyn36 = {}
SS36.dynConn36 = {}
SS36.vis36 = {}
SS36.markT36 = 0
SS36.castCnt36 = 0
SS36.castTick36 = 0
SS36.lastCorner = nil
SS36.last36 = nil
SS36.lastHit36 = nil
SS36.lastInstName36 = nil
SS36.hcls36 = nil
SS36.arrCache36 = nil
SS36.params36 = RaycastParams.new()
SS36.params36.FilterType = Enum.RaycastFilterType.Exclude
SS36.params36.IgnoreWater = true
SS36.params36.RespectCanCollide = true

SS36.on = function()
        if P.WC2 == false then return false end
        local okS, act = pcall(isSettingActive, "Auto Parry",
                "Wall Check 2.0")
        if not okS then return true end
        return act == true
end

SS36.budget = function()
        local tB = os.clock()
        if (tB - SS36.castTick36) > 0.05 then
                SS36.castTick36 = tB
                SS36.castCnt36 = 0
        end
        if SS36.castCnt36 >= (P.WB_CAST_MAX or 14) then return false end
        SS36.castCnt36 = SS36.castCnt36 + 1
        return true
end

SS36.flushDyn = function()
        SS36.mem36 = {}
        wallHit8Cache.t = 0
        if SS35 and SS35.arrCache35 then
                SS35.arrCache35.t = 0
        end
end
SS36.pinDyn = function(instD)
        if not (instD and instD.IsA and instD:IsA("BasePart")) then
                return
        end
        if SS36.dyn36[instD] then return end
        local nD = 0
        for _ in pairs(SS36.dyn36) do nD = nD + 1 end
        if nD >= (P.WB_DYN_MAX or 12) then return end
        SS36.dyn36[instD] = true
        local c1D, c2D, c3D, c4D
        c1D = instD:GetPropertyChangedSignal("CFrame"):Connect(
                SS36.flushDyn)
        c2D = instD:GetPropertyChangedSignal("CanCollide"):Connect(
                SS36.flushDyn)
        c3D = instD:GetPropertyChangedSignal("Transparency"):Connect(
                SS36.flushDyn)
        c4D = instD.AncestryChanged:Connect(function()
                pcall(function()
                        if not instD:IsDescendantOf(workspace) then
                                c1D:Disconnect()
                                c2D:Disconnect()
                                c3D:Disconnect()
                                c4D:Disconnect()
                                SS36.dyn36[instD] = nil
                                SS36.dynConn36[instD] = nil
                        else
                                SS36.flushDyn()
                        end
                end)
        end)
        SS36.dynConn36[instD] = { c1D, c2D, c3D, c4D }
end

SS36.ray36 = function(aPos, bPos, kChar, vChar, rad36)
        if not (aPos and bPos) then return false end
        local dirW = bPos - aPos
        local lenW = dirW.Magnitude
        if lenW < 0.05 then return false end
        local okR, hitR = pcall(function()
                if not SS36.budget() then return nil end
                local exW = {}
                if kChar then exW[#exW + 1] = kChar end
                if vChar then exW[#exW + 1] = vChar end
                local radW = rad36 or (P.WB_SPHERE_R or 1.6)
                -- Wall Check v3: (1) bila hit pertama bukan solid (transparan/dll), exclude lalu cast lagi
                -- supaya tidak menutupi tembok asli di belakangnya; (2) Spherecast mengabaikan part yang
                -- sudah overlap di titik awal, jadi bila sphere tidak kena apa pun, cek ulang dengan Raycast tipis.
                for _ = 1, 3 do
                        SS36.params36.FilterDescendantsInstances = exW
                        local r = workspace:Spherecast(aPos, radW, dirW, SS36.params36)
                        if not r then
                                r = workspace:Raycast(aPos, dirW, SS36.params36)
                        end
                        if not r then return nil end
                        if wbSolid8(r.Instance) then return r end
                        exW[#exW + 1] = r.Instance
                end
                return nil
        end)
        if not okR or not hitR then return false end
        if hitR.Instance then
                SS36.lastHit36 = hitR.Position
                SS36.lastInstName36 = tostring(hitR.Instance.Name)
                SS36.pinDyn(hitR.Instance)
        end
        return hitR.Distance < lenW * 0.85
end

SS36.memKey = function(aPos, bPos)
        return string.format("%.0f,%.0f,%.0f>%.0f,%.0f,%.0f",
                aPos.X, aPos.Y, aPos.Z, bPos.X, bPos.Y, bPos.Z)
end
SS36.memGet = function(keyM, nowM)
        local e = SS36.mem36[keyM]
        if not e then return nil end
        local ttl = e.blocked and (P.WB_MEM_HOLD_TTL or 0.3)
                or (P.WB_MEM_TTL or 1.5)
        if (nowM - e.t) > ttl then
                SS36.mem36[keyM] = nil
                return nil
        end
        return e
end
SS36.memSet = function(keyM, blockedM, hclsM, nowM)
        SS36.mem36[keyM] = { blocked = blockedM, hcls = hclsM,
                t = nowM }
end

SS36.corridor36 = function(kChar, kPos, vPos)
        if not (kChar and kChar.Parent and kPos and vPos) then
                return false
        end
        local nowM = os.clock()
        local vChar = localChar()
        local keyC = SS36.memKey(kPos, vPos)
        local cC = SS36.memGet(keyC, nowM)
        if cC then
                SS36.hcls36 = cC.hcls
                return cC.blocked
        end
        local blkMid = SS36.ray36(kPos, vPos, kChar, vChar)
        if not blkMid then
                SS36.memSet(keyC, false, "buka", nowM)
                SS36.hcls36 = "buka"
                SS36.last36 = { hcls = "buka", t = nowM }
                return false
        end
        local hLow = P.WB_H_LOW or -2.0
        local hHigh = P.WB_H_HIGH or 1.8
        local bLow = SS36.ray36(
                Vector3.new(kPos.X, kPos.Y + hLow, kPos.Z),
                Vector3.new(vPos.X, vPos.Y + hLow, vPos.Z),
                kChar, vChar)
        local bHigh = SS36.ray36(
                Vector3.new(kPos.X, kPos.Y + hHigh, kPos.Z),
                Vector3.new(vPos.X, vPos.Y + hHigh, vPos.Z),
                kChar, vChar)
        if not (bLow and bHigh) then
                local hcls = (not bLow) and "arch" or "railing"
                SS36.memSet(keyC, false, hcls, nowM)
                SS36.hcls36 = hcls
                SS36.last36 = { hcls = hcls, t = nowM }
                return false
        end
        local dirF = Vector3.new(vPos.X - kPos.X, 0, vPos.Z - kPos.Z)
        local lanes36 = 1
        if dirF.Magnitude > 0.05 then
                local fU = dirF.Unit
                local perp = Vector3.new(-fU.Z, 0, fU.X)
                local laneW = P.WB_LANE_W or 3.0
                for _, offL in ipairs({ laneW, laneW / 2, -laneW / 2,
                        -laneW }) do
                        if SS36.ray36(kPos + perp * offL,
                                vPos + perp * offL, kChar, vChar) then
                                lanes36 = lanes36 + 1
                        end
                end
        end
        local solid = lanes36 >= 4
        local lane = solid and "ketutup" or "buka"
        SS36.memSet(keyC, solid, "solid", nowM)
        SS36.hcls36 = "solid"
        SS36.last36 = { hcls = "solid", lane = lane, t = nowM }
        return solid
end

SS36.mark36 = function(_posM)
        return
end

SS36.arrival = function(kChar, kPos, cpX, cpZ, vHrp)
        local nowP = os.clock()
        local cpKey = string.format("%.1f,%.1f", cpX, cpZ)
        local cP = SS36.arrCache36
        if cP and cP.k == kChar and cP.cp == cpKey
                and (nowP - cP.t) < (P.WB_TICK or 0.06) then
                return cP.res
        end
        local res36 = 0
        local okP, resP = pcall(function()
                local kv = nil
                if SS35 and SS35.kal then
                        kv = SS35.kal(kChar, nil)
                end
                if not kv or kv.Magnitude < 0.5 then return 0 end
                local cpP = _G.HR7_CPRED
                if type(cpP) ~= "table" or not cpP.t then return 0 end
                local ttaP = cpP.t
                if ttaP <= 0 or ttaP > (P.CP_TMAX or 1.2) then
                        return 0
                end
                local targetY = (vHrp and vHrp.Parent
                        and vHrp.Position.Y) or kPos.Y
                local frac36 = { 0.3, 0.6, 0.85, 1.0 }
                local nP = P.WB_PATH_N or 4
                if nP > #frac36 then nP = #frac36 end
                local prev = kPos
                local bs = {}
                local vCharP = localChar()
                for i = 1, nP do
                        local f = frac36[i]
                        local nxt = Vector3.new(
                                kPos.X + kv.X * ttaP * f,
                                kPos.Y + (targetY - kPos.Y) * f,
                                kPos.Z + kv.Z * ttaP * f)
                        bs[i] = SS36.ray36(prev, nxt, kChar, vCharP)
                        prev = nxt
                end
                if bs[nP] then
                        return 1
                end
                for i = 1, nP - 1 do
                        if bs[i] then return 2 end
                end
                return 0
        end)
        res36 = (okP and type(resP) == "number") and resP or 0
        SS36.arrCache36 = { k = kChar, cp = cpKey, t = nowP, res = res36 }
        return res36
end

SS36.wallHitbox = function(kChar, kPos, vPos)
        if not SS36.on() then
                return wallHitbox8(kChar, kPos, vPos)
        end
        if not (kChar and kChar.Parent and kPos and vPos) then
                return false
        end
        local nowW = os.clock()
        local dW = (vPos - kPos).Magnitude
        local corW = false
        local okC, corR = pcall(SS36.corridor36, kChar, kPos, vPos)
        if okC and corR == true then corW = true end
        local wepW = false
        pcall(function()
                local toolW = kChar:FindFirstChildOfClass("Tool")
                local hndW = toolW and toolW:FindFirstChild("Handle")
                if hndW then
                        wepW = SS36.ray36(hndW.Position, vPos, kChar,
                                localChar(), P.WB_WEAPON_R or 1.0)
                end
        end)
        local resB = corW and (wepW or dW > (P.WB_NEAR or 4.5))
        _G.HR7_WALL_LAST = { blocked = resB,
                src = corW and (wepW and "wall36-koridor+senjata"
                        or (resB and "wall36-koridor-jauh"
                        or "wall36-koridor-buka")) or "wall36-buka",
                inst = SS36.lastInstName36,
                hcls = SS36.hcls36,
                lane = (SS36.last36 and SS36.last36.lane) or nil,
                path = nil,
                t = nowW }
        return resB
end

SS36.reset = function()
        SS36.mem36 = {}
        SS36.arrCache36 = nil
        for _instD, connsD in pairs(SS36.dynConn36) do
                pcall(function()
                        for _, cD in ipairs(connsD) do
                                cD:Disconnect()
                        end
                end)
        end
        SS36.dynConn36 = {}
        SS36.dyn36 = {}
        for _, mkD in ipairs(SS36.vis36) do
                pcall(function() mkD:Destroy() end)
        end
        SS36.vis36 = {}
        SS36.markT36 = 0
        SS36.castCnt36 = 0
        SS36.lastCorner = nil
        SS36.last36 = nil
        SS36.lastHit36 = nil
        SS36.lastInstName36 = nil
        SS36.hcls36 = nil
end
SS36.reset()
_G.HR7_WALL_GET = SS36.wallHitbox
local baitRec8 = {}
local function victimDoingAction()
        local c = localChar()
        if not c then return true end
        for _, attr in ipairs({ "isVaulting","isSliding","isDroppingPallet",
                                "isRepairing","isHealing","isUnhooking" }) do
                if c:GetAttribute(attr) == true then return true end
        end
        return false
end
local function bodyParts8()
        local out = {}
        local c = localChar()
        if not c then return out end
        for _, nm in ipairs({ "HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso",
                "Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftHand", "RightHand",
                "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
                "LeftFoot", "RightFoot" }) do
                local p = c:FindFirstChild(nm)
                if p then table.insert(out, { part = p }) end
        end
        return out
end
local function getWmain8(char)
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Handle") then return tool.Handle end
        return nil
end
local function weaponDist8(wmain, kPos)
        if not wmain or not wmain.Parent then return nil end
        local ok, d = pcall(function() return (wmain.Position - kPos).Magnitude end)
        if ok and d then return d, wmain.Position end
        return nil
end

local function log8(reason, isLunge)
        local sw = State.swing
        if sw then
                if sw.lastLog8 == reason then return end
                sw.lastLog8 = reason
        end
        pcall(function()
                print("[HR7] " .. tostring(reason) .. (isLunge and " (lunge)" or ""))
        end)
end
local function pollBlind8(msg)
        local sw = State.swing
        if sw then
                if sw.lastBlind8 == msg then return end
                sw.lastBlind8 = msg
        end
        pcall(function() print("[HR7] blind: " .. tostring(msg)) end)
end
local HIT_FILE48 = "HR7_hitframes.json"
local HIT48 = {}
_G.HR7_HITFRAMES = HIT48
pcall(function()
        if isfile and readfile and isfile(HIT_FILE48) then
                local d = game:GetService("HttpService"):JSONDecode(readfile(HIT_FILE48))
                if type(d) == "table" then
                        for k, v in pairs(d) do
                                if type(v) == "table" and type(v.s) == "table" then HIT48[k] = { s = v.s } end
                        end
                end
        end
end)
local function hitSave48()
        pcall(function()
                if writefile then
                        writefile(HIT_FILE48, game:GetService("HttpService"):JSONEncode(HIT48))
                end
        end)
end
local function hitAdd48(id, hit, len)
        id = tostring(id or "")
        hit = tonumber(hit)
        if id == "" or not hit or hit < 0.05 then return end
        if tonumber(len) and hit > tonumber(len) * 1.05 then return end
        local d = HIT48[id]
        if not d then
                d = { s = {} }
                HIT48[id] = d
        end
        d.s[#d.s + 1] = hit
        if #d.s > 10 then table.remove(d.s, 1) end
        hitSave48()
end
local function hitEst48(id)
        local d = HIT48[tostring(id or "")]
        local minN = P.HIT_MIN_SAMPLES or 2
        if not d or #d.s < minN then return nil end
        local arr = {}
        for i = 1, #d.s do arr[i] = d.s[i] end
        table.sort(arr)
        local n = #arr
        local med
        if n % 2 == 1 then med = arr[(n + 1) / 2] else med = (arr[n / 2] + arr[n / 2 + 1]) / 2 end
        local spread = P.HIT_SPREAD or 0.12
        local kept, sum = 0, 0
        for i = 1, n do
                if math.abs(arr[i] - med) <= spread then
                        kept = kept + 1
                        sum = sum + arr[i]
                end
        end
        if kept < minN then return nil end
        return sum / kept
end
_G.HR7_HIT_RESET = function()
        for k in pairs(HIT48) do HIT48[k] = nil end
        pcall(function() if writefile then writefile(HIT_FILE48, "{}") end end)
end
local TELE30 = { MAX = 400, recs = {}, cur = nil, seq = 0, done = 0, cds = {}, EXPECT_CD = 60 }
_G.HR7_TELE = TELE30
local function teleAnimPos(r)
        local ok, v = pcall(function() return r.track and r.track.TimePosition end)
        if ok then return tonumber(v) end
        return nil
end
local function teleMedian(list)
        local m = #list
        if m == 0 then return nil end
        table.sort(list)
        if m % 2 == 1 then return list[math.floor((m + 1) / 2)] end
        return (list[m / 2] + list[m / 2 + 1]) / 2
end
function TELE30.start(killerChar, animId, track, t0, lunge, swingN)
        if TELE30.cur then TELE30.cur.track = nil end
        TELE30.seq = TELE30.seq + 1
        local sid = tostring(animId or "")
        local rec = {
                id = TELE30.seq, swingN = swingN, t0 = t0 or os.clock(),
                killer = killerChar and killerChar.Name or "?",
                anim = string.match(sid, "%d+") or sid,
                lunge = lunge == true, denies = 0, taps = 0,
                ping0 = _G.HR7_PINGPREV, track = track,
        }
        pcall(function() rec.animName = track.Animation and track.Animation.Name end)
        pcall(function() rec.speed = track.Speed end)
        pcall(function() rec.len = track.Length end)
        TELE30.cur = rec
        TELE30.recs[#TELE30.recs + 1] = rec
        if #TELE30.recs > TELE30.MAX then table.remove(TELE30.recs, 1) end
end
function TELE30.deny(tag)
        local r = TELE30.cur
        if r then r.denies = r.denies + 1 end
end
function TELE30.tap(tag, dist)
        local r = TELE30.cur
        if not r then return end
        r.taps = r.taps + 1
        if r.tTap then return end
        r.tTap = os.clock() - r.t0
        r.tapTag = tostring(tag)
        r.tapDist = tonumber(dist)
        r.tapAnimPos = teleAnimPos(r)
        r.tapPing = _G.HR7_PINGPREV
        local tta = _G.HR7_TTA
        if type(tta) == "table" then r.tapTta = tonumber(tta.tta) end
        local fz = _G.HR7_FUSE
        if type(fz) == "table" then r.tapFuse = tonumber(fz.score) end
        pcall(function()
                local s = State.swing
                r.leadNow = P.LP_LEAD
                if s then
                        r.lungePeak = s.lpPeak8
                        local kh = s.char and s.char:FindFirstChild("HumanoidRootPart")
                        if kh then
                                local kv = kh.AssemblyLinearVelocity
                                r.tapSpd = Vector3.new(kv.X, 0, kv.Z).Magnitude
                        end
                end
        end)
end
local leadBase55, leadLastAdj55 = nil, 0
function TELE30.adapt(swN, kind, dir)
        if P.LP_ADAPT == false or not swN then return end
        local rec = nil
        for i = #TELE30.recs, 1, -1 do
                if TELE30.recs[i].swingN == swN then
                        rec = TELE30.recs[i]
                        break
                end
        end
        if not rec or not rec.lunge then return end
        local now = os.clock()
        if now - leadLastAdj55 < 2.0 then return end
        local step
        if kind == "WASTED" then
                if (now - (State.fakeAt or -1e9)) < 4.0 then return end
                step = -0.015
        elseif kind == "MISS-TIMING" or kind == "MISS-TELAT" then
                if dir == 0 then return end
                step = 0.03 * ((dir == -1) and -1 or 1)
        else
                return
        end
        if leadBase55 == nil then leadBase55 = P.LP_LEAD or 0.22 end
        local old = P.LP_LEAD or 0.22
        local new = math.clamp(old + step, P.LP_LEAD_MIN or 0.14, P.LP_LEAD_MAX or 0.32)
        if math.abs(new - old) < 1e-6 then return end
        P.LP_LEAD = new
        leadLastAdj55 = now
        pcall(function()
                print(("[HR7-LEAD] lunge %s dir=%s -> LP_LEAD %.3f (dasar %.3f)"):format(kind, tostring(dir), new, leadBase55))
        end)
end
function TELE30.missDir(swN, tDmg)
        local rec = nil
        for i = #TELE30.recs, 1, -1 do
                if TELE30.recs[i].swingN == swN then
                        rec = TELE30.recs[i]
                        break
                end
        end
        if not rec or not rec.tTap then return nil end
        local samples = {}
        for _, r in ipairs(TELE30.recs) do
                if r ~= rec and r.anim == rec.anim and r.kind == "PARRY OK" and r.srvOk
                        and r.tapAnimPos and r.resAnimPos then
                        local d = (r.resAnimPos - r.tapAnimPos) / math.max(tonumber(r.speed) or 1, 0.1)
                        if d > 0 and d < 1.5 then samples[#samples + 1] = d end
                end
        end
        if #samples < 3 then return nil end
        local med = teleMedian(samples)
        if not med then return nil end
        local tapToDmg = tDmg - (rec.t0 + rec.tTap)
        if tapToDmg > med + 0.10 then return -1 end
        if tapToDmg < med - 0.06 then return 1 end
        return 0
end
_G.HR7_LEAD_RESET = function()
        if leadBase55 then P.LP_LEAD = leadBase55 end
end
function TELE30.result(okRes, cdRes, permRes, clrRes)
        local ok = (okRes == true or okRes == "true")
        local cd = tonumber(cdRes)
        if cd and cd > 0 then
                local key = (ok and "ok=" or "fail=") .. tostring(math.floor(cd + 0.5))
                TELE30.cds[key] = (TELE30.cds[key] or 0) + 1
        end
        local r = TELE30.cur
        if not r then return end
        r.srvOk = ok
        r.srvCd = cd
        r.srvPerm = (permRes == true)
        r.tRes = os.clock() - r.t0
        r.resAnimPos = teleAnimPos(r)
        if ok and not r.lunge and r.tapAnimPos and r.resAnimPos
                and (r.resAnimPos - r.tapAnimPos) >= 0.05 then
                pcall(hitAdd48, r.anim, r.resAnimPos - (tonumber(_G.HR7_PINGPREV) or 0) / 2000, r.len)
        end
end
P.ap2 = P.ap2 or { lead = {} }
function P.ap2.hitLead(anim)
        return P.ap2.lead[tostring(anim or "")] or (P.HIT_LEAD or 0.30)
end
function P.ap2.learn(swN, afterTap)
        if P.HIT_LEARN == false or not swN then return end
        local rec = TELE30.cur
        if not rec or rec.swingN ~= swN or rec.lunge then return end
        local pos = teleAnimPos(rec)
        if not pos or pos < 0.08 then return end
        local spd = math.max(tonumber(rec.speed) or 1, 0.1)
        local ping = tonumber(_G.HR7_PINGPREV) or 0
        if ping < 0 then ping = 0 end
        local sample = pos - ping / 2000
        local est = hitEst48(rec.anim)
        if est and math.abs(sample - est) > 0.4 then return end
        pcall(hitAdd48, rec.anim, sample, rec.len)
        if afterTap and rec.tapAnimPos then
                local delta = (pos - rec.tapAnimPos) / spd
                local lead = P.ap2.hitLead(rec.anim)
                local new = lead
                if delta < 0.08 then
                        new = lead + 0.05
                elseif delta > lead + 0.15 then
                        new = lead - 0.04
                end
                new = math.clamp(new, P.HIT_LEAD_MIN or 0.10, P.HIT_LEAD_CAP or 0.60)
                if math.abs(new - lead) > 1e-6 then
                        P.ap2.lead[tostring(rec.anim)] = new
                        pcall(function()
                                print(("[AP2] lead anim=%s %.2f -> %.2f (tap->hit %.2fs)"):format(
                                        tostring(rec.anim), lead, new, delta))
                        end)
                end
        end
        pcall(function()
                print(("[AP2] belajar hit-frame anim=%s pos=%.2f est=%s"):format(
                        tostring(rec.anim), sample, est and ("%.2f"):format(est) or "-"))
        end)
end
local function teleCell(v)
        if v == nil then return "" end
        if type(v) == "number" then return string.format("%.3f", v) end
        if type(v) == "boolean" then return v and "1" or "0" end
        return (tostring(v):gsub(",", ";"))
end
local TELE_COLS = { "id", "killer", "anim", "animName", "speed", "len", "lunge", "ping0",
        "taps", "denies", "tTap", "tapAnimPos", "tapTta", "tapFuse", "tapDist", "tapPing", "tapFace", "lungePeak", "tapSpd", "leadNow",
        "srvOk", "srvCd", "tRes", "resAnimPos", "kind", "tOut" }
function TELE30.csv()
        local lines = { table.concat(TELE_COLS, ",") }
        for _, r in ipairs(TELE30.recs) do
                local row = {}
                for i, c in ipairs(TELE_COLS) do row[i] = teleCell(r[c]) end
                lines[#lines + 1] = table.concat(row, ",")
        end
        return table.concat(lines, "\n")
end
function TELE30.save()
        local ok = pcall(function() writefile("HR7_telemetry.csv", TELE30.csv()) end)
        return ok
end
function TELE30.dump()
        for line in string.gmatch(TELE30.csv(), "[^\n]+") do print("[HR7-TELE] " .. line) end
end
function TELE30.reset()
        TELE30.recs, TELE30.cur, TELE30.seq, TELE30.done, TELE30.cds = {}, nil, 0, 0, {}
end
function TELE30.summary()
        local groups, order = {}, {}
        for _, r in ipairs(TELE30.recs) do
                if r.kind then
                        local key = r.killer .. " | " .. r.anim
                        local g = groups[key]
                        if not g then
                                g = { n = 0, ok = 0, tapPos = {}, resPos = {}, lead = {} }
                                groups[key] = g
                                order[#order + 1] = key
                        end
                        g.n = g.n + 1
                        if r.kind == "PARRY OK" then g.ok = g.ok + 1 end
                        if r.tapAnimPos then g.tapPos[#g.tapPos + 1] = r.tapAnimPos end
                        if r.srvOk and r.resAnimPos then
                                g.resPos[#g.resPos + 1] = r.resAnimPos
                                if r.tapAnimPos then g.lead[#g.lead + 1] = r.resAnimPos - r.tapAnimPos end
                        end
                end
        end
        local function fmt(v) return v and string.format("%.3f", v) or "-" end
        print(("[HR7-TELE] %d swings recorded, %d classified"):format(#TELE30.recs, TELE30.done))
        for _, key in ipairs(order) do
                local g = groups[key]
                print(("[HR7-TELE] %s | n=%d ok=%d | tap@anim=%s hit@anim=%s tap->hit=%s"):format(
                        key, g.n, g.ok, fmt(teleMedian(g.tapPos)), fmt(teleMedian(g.resPos)), fmt(teleMedian(g.lead))))
        end
        local cdParts = {}
        for k, c in pairs(TELE30.cds) do cdParts[#cdParts + 1] = k .. "s x" .. c end
        table.sort(cdParts)
        for hid, hd in pairs(HIT48) do
                local lo, hi = hd.s[1], hd.s[1]
                for i = 2, #hd.s do
                        if hd.s[i] < lo then lo = hd.s[i] end
                        if hd.s[i] > hi then hi = hd.s[i] end
                end
                print(("[HR7-TELE] hit-frame anim=%s n=%d min=%.3f max=%.3f %s"):format(
                        hid, #hd.s, lo, hi, hitEst48(hid) and "(siap dipakai)" or "(belum cukup/stabil)"))
        end
        print(("[HR7-TELE] server cooldowns seen: %s (expected %ds)"):format(
                #cdParts > 0 and table.concat(cdParts, ", ") or "none yet", TELE30.EXPECT_CD))
end
function TELE30.outcome(kind)
        local r = TELE30.cur
        if not r or r.kind then return end
        r.kind = tostring(kind)
        r.tOut = os.clock() - r.t0
        r.track = nil
        TELE30.done = TELE30.done + 1
        if TELE30.done % 10 == 0 then TELE30.summary() end
        if TELE30.done % 20 == 0 then TELE30.save() end
end

-- yaw rate (rad/s) of the swinging killer, sampled every frame
P.yaw = {}
table.insert(Crown.Connections, RunService.Heartbeat:Connect(function()
        local y = P.yaw
        local k = State.swing and State.swing.char
        local hrp = k and k:FindFirstChild("HumanoidRootPart")
        if not hrp then y.char = nil return end
        local look = hrp.CFrame.LookVector
        local now = os.clock()
        if y.char ~= k or now - y.t > 0.3 then
                y.char, y.t, y.x, y.z, y.rate = k, now, look.X, look.Z, 0
        elseif now - y.t >= 0.05 then
                local d = math.atan2(y.x * look.Z - y.z * look.X, y.x * look.X + y.z * look.Z)
                y.rate = math.clamp(d / (now - y.t), -25, 25)
                y.t, y.x, y.z = now, look.X, look.Z
        end
end))

-- detik tersisa sampai frame hit swing aktif (nil bila frame hit animasi belum dipelajari / data tidak ada)
local function coneHitRemaining()
        local sw = State.swing
        local r = TELE30.cur
        if not sw or not r or r.swingN ~= sw.n or not r.anim then return nil end
        local hit = hitEst48(r.anim)
        if not hit then return nil end
        local okT, pos = pcall(function() return sw.track and sw.track.TimePosition end)
        if not okT or type(pos) ~= "number" then return nil end
        local spd = math.max(tonumber(r.speed) or 1, 0.1)
        return math.max(0, (hit - pos) / spd)
end

-- true = cone serangan killer belum akan menutup badan kita pada saat hit: tahan tap (dagger tidak terbuang)
-- CONE SYNC v2: cone dibandingkan dengan BADAN (setengah lebar badan / jarak), bukan titik tengah + pad tetap;
-- sudut killer diprediksi sampai frame hit (bukan lead tetap); kecepatan lari hanya dihitung untuk lunge.
P.behindHold = function()
        local okS, on = pcall(isSettingActive, "Auto Parry", "Face Directional Check")
        if not okS or on ~= true then return false end
        local sw = State.swing
        local k = sw and sw.char
        local c = localChar()
        local hrpK = k and k:FindFirstChild("HumanoidRootPart")
        local hrpV = c and c:FindFirstChild("HumanoidRootPart")
        if not (hrpK and hrpV) then return false end
        local to = hrpV.Position - hrpK.Position
        local tx, tz = to.X, to.Z
        local dist = math.sqrt(tx * tx + tz * tz)
        local sync = P.CONE_SYNC ~= false
        local cone = tonumber(Crown.Settings["Auto Parry_Directional Angle"]) or 110
        local padRad = sync and math.atan((P.CONE_BODY_R or 1.0) / math.max(dist, 0.5)) or math.rad(P.BEHIND_PAD_DEG)
        local allow
        if dist <= P.BEHIND_CONTACT then
                -- kontak: sudut titik-tengah tidak presisi, tapi serangan tidak pernah mengenai orang di belakang killer
                allow = math.rad(P.CONTACT_HALF_DEG or 100)
        else
                allow = math.clamp(math.rad(cone / 2) + padRad, math.rad(30), math.rad(180))
        end
        local look = hrpK.CFrame.LookVector
        local ang = math.atan2(look.X * tz - look.Z * tx, look.X * tx + look.Z * tz)
        local pingS = math.clamp((tonumber(_G.HR7_PINGPREV) or 0) / 1000, 0, 0.18)
        local rate = (P.yaw.char == k) and P.yaw.rate or 0
        local tHit = sync and coneHitRemaining() or nil
        local lead = tHit and math.clamp(tHit + pingS, 0, 0.45) or (P.BEHIND_LEAD_S + pingS)
        local turn = rate * lead
        -- posisi relatif killer-kita diprediksi sampai frame hit (keduanya bergerak), lalu sudut cone dihitung ulang
        local vK0 = hrpK.AssemblyLinearVelocity
        local vV0 = hrpV.AssemblyLinearVelocity
        local plead = math.min(lead, 0.30)
        local ptx = tx + (vV0.X - vK0.X) * plead
        local ptz = tz + (vV0.Z - vK0.Z) * plead
        local angPos = math.atan2(look.X * ptz - look.Z * ptx, look.X * ptx + look.Z * ptz)
        local angHit = angPos - turn
        if tHit and tHit <= (P.CONE_LASTCHANCE_S or 0.06) then
                allow = allow + math.rad(P.CONE_LASTCHANCE_DEG or 10)
        end
        if tHit then
                -- sinkron: yang menentukan adalah posisi cone saat frame hit
                if math.abs(angHit) <= allow then return false end
        else
                if math.abs(ang) <= allow or math.abs(angHit) <= allow then return false end
                -- turning our way far enough to sweep past us
                if ang * turn > 0 and math.abs(turn) >= math.abs(ang) then return false end
        end
        -- a dash moving at us counts even if the body has not rotated yet (hanya lunge saat CONE_SYNC aktif)
        if not sync or (sw and (sw.isLunge or sw.isLungeReal)) then
                local v = hrpK.AssemblyLinearVelocity
                local spd = math.sqrt(v.X * v.X + v.Z * v.Z)
                if spd > 10 then
                        local velAng = math.atan2(v.X * tz - v.Z * tx, v.X * tx + v.Z * tz)
                        if math.abs(velAng) <= allow then return false end
                end
        end
        return true
end

local function logTap8(tag, fire, dist)
        P.behindDeny = false
        if fire == true and P.behindHold() then
                P.behindDeny = true
                pcall(TELE30.deny, "behind:" .. tostring(tag))
                return false
        end
        if fire ~= true then
                pcall(TELE30.deny, tag)
                pcall(function()
                        print(("[HR7] TAP-DENY %s dist=%.1f"):format(tostring(tag), tonumber(dist) or -1))
                end)
                return true
        end
        pcall(TELE30.tap, tag, dist)
        pcall(function()
                print(("[HR7] TAP %s dist=%.1f"):format(tostring(tag), tonumber(dist) or -1))
        end)
        return executeTap(tag)
end

local function faceCheck8()
        local k = HR7curK or (State.swing and State.swing.char)
        if not k then return nil end
        local hrpK = k:FindFirstChild("HumanoidRootPart")
        local c = localChar()
        local hrpV = c and c:FindFirstChild("HumanoidRootPart")
        if not (hrpK and hrpV) then return nil end
        return faceCheckFused8(k, hrpK, hrpV)
end
local function vcosProbe8()
        return faceCheck8()
end
local function spinRateXZ()
        local sw = State.swing
        if not sw or not sw.lastTurnDt8 or sw.lastTurnDt8 <= 0.01 then return 0 end
        return (sw.lastTurn8 or 0) / sw.lastTurnDt8
end
local function windupReleased8()
        return true
end
local function cooldownUntil8()
        local apc = _G.HR_ActiveParryClient
        if apc and apc.isParryOnCooldown == true then
                return os.clock() + 1
        end
        return nil
end
local function kHumDroppedHp()
        local h = localHum()
        local hp = h and h.Health or -1
        if myLastHp7 >= 0 and hp < myLastHp7 - 0.1 then
                myLastHp7 = hp
                return true
        end
        myLastHp7 = hp
        return false
end
local function victimGuard8(swN)
        local c = localChar()
        if not c then return true end
        local h = c:FindFirstChildOfClass("Humanoid")
        if not h or h.Health <= 0 then return true end
        if c:GetAttribute("Knocked") or c:GetAttribute("IsHooked")
                or c:GetAttribute("IsCarried") or c:GetAttribute("IsDead") then return true end
        if victimDoingAction() then return true end
        return false
end
local function victimGuardProbe8()
        return victimGuard8(nil)
end
local function checkTargetGuard(hrpK, hrpV)
        local toV = hrpV.Position - hrpK.Position
        local look = hrpK.CFrame.LookVector
        local lk = Vector3.new(look.X, 0, look.Z)
        local tv = Vector3.new(toV.X, 0, toV.Z)
        if lk.Magnitude < 0.01 or tv.Magnitude < 0.01 then return true, 0 end
        local cosv = lk.Unit:Dot(tv.Unit)
        local d = toV.Magnitude
        if d <= P.TARGET_CLOSE_EXEMPT_CLOSE then return true, cosv end
        local aimedAt = math.abs(d - (State.targetDist or d)) <= P.TARGET_MARGIN
                      and cosv >= P.TARGET_COS
        if d <= P.TARGET_CLOSE_EXEMPT then return true, cosv end
        return aimedAt, cosv
end
local function targetGuard8(killerChar, kPos, kLook, kDist)
        local hrpK = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        local c = localChar()
        local hrpV = c and c:FindFirstChild("HumanoidRootPart")
        if not (hrpK and hrpV) then return false end
        local aimedAt, cosv = checkTargetGuard(hrpK, hrpV)
        if aimedAt then
                State.targetDist = (hrpV.Position - hrpK.Position).Magnitude
                return false
        end
        if (cosv or 0) >= 0.7 then return false end
        return true
end
local function targetGuardProbe8()
        local k = HR7curK or (State.swing and State.swing.char)
        if not k then return false end
        local hrpK = k:FindFirstChild("HumanoidRootPart")
        local c = localChar()
        local hrpV = c and c:FindFirstChild("HumanoidRootPart")
        if not (hrpK and hrpV) then return false end
        local aimedAt, cosv = checkTargetGuard(hrpK, hrpV)
        if aimedAt then return false end
        return (cosv or 0) < 0.7
end
local function desyncGuard8(state, lastDist, killerChar)
        local score, why = 0, nil
        local hrpK = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        if hrpK then
                local spd = hrpK.AssemblyLinearVelocity.Magnitude
                if spd > P.DESYNC_BURST then score = score + 1; why = "burst" end
        end
        if state.closeArmed == nil then score = math.max(score, P.DESYNC_FLOOR) end
        if _G.HR7_UNSTABLE then score = score + P.UNSTABLE_DESYNC end
        return score, why
end
local function realGuard8(sw)
        local r = sw.char and hbRec8[sw.char]
        return (r and r.t and r.t < sw.start) or false
end
local function finalGuard8(killerChar, kDist, range)
        local kHum = killerChar and killerChar:FindFirstChildOfClass("Humanoid")
        if not kHum or kHum.Health <= 0 then return false end
        if kDist > (range or P.RANGE_MAX) + 1.5 then return false end
        local h = localHum()
        if not h or h.Health <= 0 then return false end
        return true
end
local function vetoA8(killerChar, kPos, kLook, kDist)
        if kDist <= 8.0 then return false end
        local cV = localChar()
        if not (killerChar and killerChar.Parent and cV and cV.Parent and kPos) then return false end
        vA8Params.FilterDescendantsInstances = { killerChar, cV }
        local nowV = os.clock()
        if vA8Cache.char == killerChar and vA8Cache.pos
                and (vA8Cache.pos - kPos).Magnitude < 1.0
                and (nowV - vA8Cache.t) < 0.1 then
                return vA8Cache.res
        end
        local kPtsV, vPtsV = {}, {}
        for _, nm in ipairs({ "HumanoidRootPart", "Head", "Torso", "UpperTorso", "Left Arm", "Right Arm" }) do
                local pV = killerChar:FindFirstChild(nm)
                if pV then table.insert(kPtsV, pV.Position) end
        end
        for _, nm in ipairs({ "HumanoidRootPart", "Head", "Torso", "UpperTorso" }) do
                local pV = cV:FindFirstChild(nm)
                if pV then table.insert(vPtsV, pV.Position) end
        end
        if #kPtsV == 0 or #vPtsV == 0 then return false end
        local blockedV, totalV = 0, 0
        for _, aV in ipairs(kPtsV) do
                for _, bV in ipairs(vPtsV) do
                        totalV = totalV + 1
                        if vA8Blocked(aV, bV) then blockedV = blockedV + 1 end
                end
        end
        local resV = totalV > 0 and blockedV >= totalV
        vA8Cache.char = killerChar
        vA8Cache.pos = kPos
        vA8Cache.t = nowV
        vA8Cache.res = resV
        return resV
end
local function vetoB8(flag)
        return false
end
local function compGate8(sw, kDist)
        local spd = sw.spdV8 or 0
        if spd >= (P.COMP_MIN or 1.6) and kDist <= (sw.reach or P.RANGE_MAX) + 3 then
                return true
        end
        return false
end
local missStats30 = _G.HR7_MISS_STATS
if type(missStats30) ~= "table" then
missStats30 = { ok = 0, timing = 0, cd = 0, telat = 0, wasted = 0 }
_G.HR7_MISS_STATS = missStats30
end
local missLast30 = { kind = nil, t = 0 }
local function missSet30(kind)
missLast30.kind = kind
missLast30.t = os.clock()
local fu35 = _G.HR7_FUSE
if type(fu35) == "table" then
missLast30.fuse = fu35.score
missLast30.fuseTh = fu35.th
end
local cp35 = _G.HR7_CPRED
if type(cp35) == "table" then
missLast30.cpT = cp35.t
missLast30.cpHit = cp35.willHit
end
local wl35 = _G.HR7_WALL_LAST
if type(wl35) == "table" then
missLast30.wall = wl35.src
missLast30.wallB = wl35.blocked
missLast30.wallInst36 = wl35.inst
missLast30.wallHcls36 = wl35.hcls
missLast30.wallLane36 = wl35.lane
missLast30.wallPath36 = wl35.path
end
if SS36 and SS36.lastCorner
and (os.clock() - SS36.lastCorner) < 2 then
missLast30.corner36 = true
end
if SS35 and SS35.lastFeint and (os.clock() - SS35.lastFeint) < 2 then
missLast30.feint = true
end
if kind == "PARRY OK" then
SS35.fuseTh = math.max((P.FUSE_LOW_MIN or 35),
        (SS35.fuseTh or (P.FUSE_LOW or 45)) - (P.FUSE_STEP_DOWN or 2))
elseif kind == "MISS-TIMING" or kind == "WASTED" then
SS35.fuseTh = math.min((P.FUSE_LOW_MAX or 70),
        (SS35.fuseTh or (P.FUSE_LOW or 45)) + (P.FUSE_STEP_UP or 3))
end
_G.HR7_MISS_LAST = missLast30
pcall(TELE30.outcome, kind)
if kind == "PARRY OK" then
missStats30.ok = missStats30.ok + 1
elseif kind == "MISS-TIMING" then
missStats30.timing = missStats30.timing + 1
elseif kind == "MISS-CD" then
missStats30.cd = missStats30.cd + 1
elseif kind == "MISS-TELAT" then
missStats30.telat = missStats30.telat + 1
elseif kind == "WASTED" then
missStats30.wasted = missStats30.wasted + 1
end
pcall(function()
local ms = missStats30
print(("[HR7] MISS-STAT %s | ping=%sms fuse=%s/%s cpT=%s cpHit=%s wall=%s feint=%s corner=%s | ok=%d timing=%d cd=%d telat=%d wasted=%d"):format(
        tostring(kind), tostring(_G.HR7_PINGPREV),
        tostring(missLast30.fuse), tostring(missLast30.fuseTh),
        missLast30.cpT and ("%.2f"):format(missLast30.cpT) or "nil", tostring(missLast30.cpHit),
        tostring(missLast30.wallB), tostring(missLast30.feint), tostring(missLast30.corner36),
        ms.ok or 0, ms.timing or 0, ms.cd or 0, ms.telat or 0, ms.wasted or 0))
end)
end

local function startDamageMonitor(swN, tag, hp0)
        task.spawn(function()
                local h = localHum()
                local base = hp0 or (h and h.Health or -1)
                local t0 = os.clock()
                while os.clock() - t0 < 2.5 do
                        task.wait()
                        local h2 = localHum()
                        if not h2 then return end
                        if h2.Health < base - 0.5 then
                                pcall(function()
                                        print(("[HR7] SWING#%d DAMAGE -%.0f (%s)"):format(swN or 0, base - h2.Health, tostring(tag)))
                                end)
                                local tDmg56 = os.clock()
                                local dir56 = nil
                                pcall(function() dir56 = TELE30.missDir(swN, tDmg56) end)
                                pcall(TELE30.adapt, swN, "MISS-TIMING", dir56)
                                missSet30("MISS-TIMING")
                                return
                        end
                end
                local okRes30 = _G.HR7_LAST_RESULT
                if not (type(okRes30) == "table" and okRes30.ok == true
                        and (os.clock() - okRes30.t) < 3) then
                        pcall(TELE30.adapt, swN, "WASTED")
                        missSet30("WASTED")
                end
                pcall(function()
                        print(("[HR7] SWING#%d NO-DAMAGE (parry ok / %s)"):format(swN or 0, tostring(tag)))
                end)
        end)
end
local function classifySwingResult(sw, hpNow, cdSeconds)
        local dmg = (sw.startHp or sw.hp0 or 0) - hpNow
        if dmg > 0.5 then
                if not sw.tapped then
                        return ("SWING#%d DAMAGE -%.0f (TAP telat / gagal)"):format(sw.n, dmg)
                end
                return ("SWING#%d DAMAGE -%.0f (PARRY COOLDOWN %ds aktif; bukan tap telat)")
                        :format(sw.n, dmg, cdSeconds or 0)
        end
        if not sw.tapped then
                return ("SWING#%d NO-DAMAGE + PARRY-FALSE (tap terbuang, CD %ds)")
                        :format(sw.n, cdSeconds or 0)
        end
        return ("SWING#%d NO-DAMAGE (parry ok)"):format(sw.n)
end

local function findParryButton()
        local pg = Players7.LocalPlayer and Players7.LocalPlayer:FindFirstChild("PlayerGui")
        if not pg then return nil end
        local ctl = pg:FindFirstChild("Controls", true)
        if not ctl then return nil end
        local guiMob = ctl:FindFirstChild("Gui-mob")
        if guiMob and guiMob:IsA("GuiButton") then return guiMob end
        return nil
end
local function tryHijackParryGui()
        if typeof(getconnections) ~= "function" then return end
        local btn = findParryButton()
        if not btn then return end
        for _, conn in ipairs(getconnections(btn.MouseButton1Down)) do
                local fn = conn.Function or (conn.GetFunction and conn:GetFunction())
                if type(fn) == "function" then
                        local ok, upv = pcall(function()
                                if typeof(debug) == "table" and type(debug.getupvalues) == "function" then
                                        return debug.getupvalues(fn)
                                end
                                return getupvalues(fn)
                        end)
                        if ok and type(upv) == "table" then
                                GUIHijack.func = fn
                                GUIHijack.upv = upv
                                GUIHijack.ok = true
                                if type(upv._refreshVisual) == "function" then
                                        pcall(upv._refreshVisual)
                                end
                                return
                        end
                end
        end
end
executeTap = function(source)
        if P.behindHold() then
                pcall(TELE30.deny, "behind:" .. tostring(source))
                return false
        end
        -- ANTI FAKE HIT v2 (selalu aktif; matikan hanya lewat P.FAKEHIT_GATE = false)
        -- Kasus 1: feint/cancel -> track animasi swing berhenti sebelum ekor animasi.
        -- Kasus 3: animasi jauh/lag -> killer di luar jangkauan nyata saat tap (non-lunge).
        -- Data tidak lengkap = tidak memblokir; semua dibungkus pcall supaya tap tidak pernah rusak karena gate ini.
        do
                local swF = State.swing
                if P.FAKEHIT_GATE ~= false and swF and swF.char and swF.char.Parent then
                        if swF.specDelay and os.clock() - swF.start < swF.specDelay then
						return false
					end
					local okF, denyF = pcall(function()
                                local trF = swF.track
                                if trF and swF.isLungeReal ~= true then
                                        local okP, playing = pcall(function() return trF.IsPlaying end)
                                        local tpF, lnF
                                        pcall(function() tpF = trF.TimePosition; lnF = trF.Length end)
                                        if okP and playing == false and tpF and lnF and lnF > 0
                                                and tpF < lnF * (P.FAKE_CANCEL_TAIL or 0.85) then
                                                return "fake:cancel"
                                        end
                                end
                                if swF.isLungeReal ~= true and (swF.isDash ~= true or swF.isLunge ~= true) then
					local cF = localChar()
                                        local hV = cF and cF:FindFirstChild("HumanoidRootPart")
                                        local hK = swF.char:FindFirstChild("HumanoidRootPart")
                                        if hV and hK then
                                                local dv = hV.Position - hK.Position
                                                local flat = Vector3.new(dv.X, 0, dv.Z)
                                                local dist = flat.Magnitude
                                                if dist > (P.FAST_CLOSE_DIST or 1.8) then
                                                        local closing = 0
                                                        local kv = hK.AssemblyLinearVelocity
                                                        closing = math.max(0, Vector3.new(kv.X, 0, kv.Z):Dot(flat.Unit))
                                                        local pingS = math.clamp((tonumber(_G.HR7_PINGPREV) or 0) / 1000, 0, 0.25)
                                                        local reachF = (swF.reach and swF.reach > 0) and swF.reach or P.RANGE_MAX
                                                        local allow
							if swF.isDash then
								allow = reachF + (P.FAKE_RANGE_PAD or 1.5) + closing * ((P.PROJ_T_MAX or 0.25) + pingS)
							else
								local nr = tonumber(Crown.Settings["Auto Parry_Normal Reach"]) or 6.5
								if swF.specDelay then nr = P.SPEC_CLOSE or 9.5 end
								allow = nr + closing * (0.15 + pingS)
							end
                                                        if dist > allow then return "fake:range" end
                                                end
                                        end
                                end
                                return nil
                        end)
                        if okF and denyF then
                                pcall(log8, "fakehit:" .. denyF, swF.isLunge)
                                pcall(TELE30.deny, denyF .. ":" .. tostring(source))
                                return false
                        end
                end
        end
        do
                local swW = State.swing
                if P.WALL_FINAL_GATE ~= false and swW and swW.char and swW.char.Parent then
                        local cW = localChar()
                        local hK = swW.char:FindFirstChild("HumanoidRootPart")
                        local hV = cW and cW:FindFirstChild("HumanoidRootPart")
                        if hK and hV and (hV.Position - hK.Position).Magnitude > (P.WB_MIN_DIST or 2.0) then
                                local okW, blockedW = pcall(SS36.wallHitbox, swW.char, hK.Position, hV.Position)
                                if okW and blockedW == true then
                                        pcall(TELE30.deny, "wall-final:" .. tostring(source))
                                        return false
                                end
                        end
                end
        end
        do
                local swN = State.swing
                local rN = TELE30.cur
                if swN and rN and rN.swingN == swN.n then
                        local pos = teleAnimPos(rN)
                        if swN.net48 and pos and pos < (P.NET_CONFIRM or 0.10) then
                                pcall(TELE30.deny, "net-confirm:" .. tostring(source))
                                return false
                        end
                        if P.HITFRAME_GATE == true and swN.isLunge ~= true and rN.lunge ~= true and pos then
                                local hit = hitEst48(rN.anim)
                                if hit then
                                        local spd = math.max(tonumber(rN.speed) or 1, 0.1)
                                        local remaining = (hit - pos) / spd
                                        local pingS = math.clamp((tonumber(_G.HR7_PINGPREV) or 0) / 1000, 0, 0.18)
                                        local lead = P.ap2.hitLead(rN.anim) + pingS + 0.04
                                        local cap = math.max(P.HIT_HOLD_MAX or 0.60, hit / spd + 0.05)
                                        if remaining > lead and (os.clock() - rN.t0) < cap then
                                                swN.hitWait48 = true
                                                pcall(TELE30.deny, "hit-wait:" .. tostring(source))
                                                return false
                                        end
                                end
                        end
                end
        end
        do
                -- LATE GUARD: animasi swing sudah selesai / sudah lewat frame hit -> killer masuk ring
                -- SETELAH serangannya lewat. Tap sekarang pasti miss (dan memakan cooldown parry).
                local swT = State.swing
                if P.LATE_GATE ~= false and swT and swT.char and swT.char.Parent
                        and swT.isLunge ~= true and swT.isLungeReal ~= true and swT.track then
                        local late = false
                        local okPl, playingL = pcall(function() return swT.track.IsPlaying end)
                        if okPl and playingL == false then late = true end
                        if not late then
                                local rT2 = TELE30.cur
                                if rT2 and rT2.swingN == swT.n then
                                        local posL = teleAnimPos(rT2)
                                        local hitL = hitEst48(rT2.anim)
                                        if posL and hitL then
                                                local spdL = math.max(tonumber(rT2.speed) or 1, 0.1)
                                                local pingL = math.clamp((tonumber(_G.HR7_PINGPREV) or 0) / 1000, 0, 0.18)
                                                if (posL - hitL) / spdL > (P.LATE_TOL or 0.15) + pingL then
                                                        late = true
                                                end
                                        end
                                end
                        end
                        if late then
                                swT.lateSeen = true
                                pcall(log8, "late:animasi lewat", swT.isLunge)
                                pcall(TELE30.deny, "late:" .. tostring(source))
                                return false
                        end
                end
        end
        do
                local swL = State.swing
                if P.LPL_DECEL_GATE ~= false and swL and swL.isLungeReal == true
                        and (swL.lpPeak8 or 0) >= (P.LPL_SPEED_DASH2 or 15.0)
                        and swL.char and swL.char.Parent then
                        local kH = swL.char:FindFirstChild("HumanoidRootPart")
                        local cL = localChar()
                        local mH = cL and cL:FindFirstChild("HumanoidRootPart")
                        if kH and mH then
                                local okV, spdL = pcall(function()
                                        local kv = kH.AssemblyLinearVelocity
                                        return Vector3.new(kv.X, 0, kv.Z).Magnitude
                                end)
                                local distL = (kH.Position - mH.Position).Magnitude
                                if okV and spdL < (swL.lpPeak8 * (P.LPL_DECEL_RATIO or 0.6))
                                        and distL > (P.LPL_DECEL_MIN_DIST or 3.5) then
                                        pcall(TELE30.deny, "lunge-decel:" .. tostring(source))
                                        return false
                                end
                        end
                end
        end
        pcall(function()
                local rT = TELE30.cur
                if rT and not rT.tTap then rT.tapFace = faceCheck8() end
        end)
        if GUIHijack.ok and GUIHijack.upv then
                local cd = GUIHijack.upv.isParryOnCooldown
                if cd == true then return false end
        end
        if Crown.HR7Tap then
                return Crown.HR7Tap("ss7:" .. tostring(source or "tap")) == true
        end
        if GUIHijack.ok and GUIHijack.func and GUIHijack.upv and GUIHijack.upv.parryEvent then
                pcall(function() GUIHijack.upv.parryEvent:FireServer() end)
                pcall(GUIHijack.upv._refreshVisual)
                return true
        end
        local rs = game:GetService("ReplicatedStorage")
        local parryRemote = rs:FindFirstChild("Remotes") and rs.Remotes:FindFirstChild("Parry")
        if parryRemote then
                pcall(function() parryRemote:FireServer() end)
                return true
        end
        if P.PARRY_RCLICK then
                if type(_G.mouse2click) == "function" then
                        pcall(_G.mouse2click)
                        return true
                end
                local vim = game:GetService("VirtualInputManager")
                if vim then
                        local cam = workspace.CurrentCamera
                        pcall(function()
                                vim:SendMouseButtonEvent(cam.ViewportSize.X/2, cam.ViewportSize.Y/2, 1, true,  game, 0)
                                vim:SendMouseButtonEvent(cam.ViewportSize.X/2, cam.ViewportSize.Y/2, 1, false, game, 0)
                        end)
                        return true
                end
        end
        return false
end

local function isKillerChar7(model)
        if not model or not model:IsA("Model") then return false end
        if not model:FindFirstChildOfClass("Humanoid") then return false end
        if not model:FindFirstChild("HumanoidRootPart") then return false end
        local lp = Players7.LocalPlayer
        if lp and model == lp.Character then return false end
        local plr = Players7:GetPlayerFromCharacter(model)
        if plr and plr == lp then return false end
        local function roleHit(obj)
                if not obj then return false end
                local ok, hit = pcall(function()
                        return obj:GetAttribute("Role") == "Killer"
                                or obj:GetAttribute("IsKiller") == true
                end)
                return ok and hit == true
        end
        if roleHit(model) or roleHit(plr) then return true end
        if plr and plr.Team then
                local tn = tostring(plr.Team.Name or ""):lower()
                if tn:find("killer", 1, true) or tn:find("slasher", 1, true)
                        or tn:find("hunter", 1, true) or tn:find("monster", 1, true) then
                        return true
                end
                if not tn:find("survivor", 1, true) and not tn:find("lobby", 1, true)
                        and not tn:find("spectat", 1, true) then
                        return true
                end
        end
        local nm = tostring(model.Name or ""):lower()
        for _, kw in ipairs({ "zombie", "slasher", "monster", "killer", "veil",
                "stalker", "masked", "abysswalker", "hunter" }) do
                if nm:find(kw, 1, true) then return true end
        end
        return false
end
local function scanKillers7(out)
        local lp = Players7.LocalPlayer
        local seen = {}
        for _, p in ipairs(Players7:GetPlayers()) do
                local c = p.Character
                if p ~= lp and c and not seen[c] and isKillerChar7(c) then
                        seen[c] = true
                        out[c] = true
                end
        end
        local kf = workspace:FindFirstChild("Killers")
        if kf then
                for _, m in ipairs(kf:GetDescendants()) do
                        if m:IsA("Model") and not seen[m] and isKillerChar7(m) then
                                seen[m] = true
                                out[m] = true
                        end
                end
        end
        for _, m in ipairs(workspace:GetChildren()) do
                if m:IsA("Model") and not seen[m] and isKillerChar7(m) then
                        seen[m] = true
                        out[m] = true
                end
        end
        return out
end

local tpHp8, tpHit8 = {}, {}
local function thirdPartySwingGuard8(killerChar, kDist, sw)
        if P.THIRD_PARTY_GUARD == false then return false end
        local hrpK = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        if not hrpK then return false end
        local c = localChar()
        local hrpV = c and c:FindFirstChild("HumanoidRootPart")
        if not hrpV then return false end
        if (kDist or 99) <= (P.TP_MELEE_EXEMPT or 2.0) then return false end
        local now = os.clock()
        local reach = (sw and sw.reach) or P.RANGE_MAX or 8.0
        local kPos = hrpK.Position
        local lk = hrpK.CFrame.LookVector
        lk = Vector3.new(lk.X, 0, lk.Z)
        if lk.Magnitude < 0.01 then return false end
        lk = lk.Unit
        local toMe = Vector3.new(hrpV.Position.X - kPos.X, 0, hrpV.Position.Z - kPos.Z)
        local cosMe = 0.0
        if toMe.Magnitude > 0.01 then
                cosMe = lk:Dot(toMe.Unit)
        end
        if cosMe >= (P.TP_FACE_MIN or 0.5) then return false end
        for ch in pairs(tpHp8) do
                if not ch.Parent then tpHp8[ch] = nil; tpHit8[ch] = nil end
        end
        local held = false
        for _, pl in ipairs(Players7:GetPlayers()) do
                if pl ~= Players7.LocalPlayer then
                        local ch = pl.Character
                        if ch and ch:IsA("Model") and ch.Parent
                                and not isKillerChar7(ch) then
                                local hum = ch:FindFirstChildOfClass("Humanoid")
                                local hrpO = ch:FindFirstChild("HumanoidRootPart")
                                if hum and hrpO and hum.Health > 0 then
                                        local rec = tpHp8[ch]
                                        if rec and (rec.hp - hum.Health) >= 0.5 then
                                                tpHit8[ch] = now
                                        end
                                        tpHp8[ch] = { hp = hum.Health, t = now }
                                        local toV = Vector3.new(hrpO.Position.X - kPos.X, 0, hrpO.Position.Z - kPos.Z)
                                        local dV = toV.Magnitude
                                        if dV > 0.01 and dV <= reach + (P.TP_REACH_PAD or 1.5)
                                                and (kDist - dV) >= (P.TP_CLOSER_MARGIN or 1.0) then
                                                local cosV = lk:Dot(toV.Unit)
                                                local along = lk:Dot(toV)
                                                local perpV = (toV - lk * along).Magnitude
                                                local justHit = (tpHit8[ch] or 0) > 0
                                                        and (now - tpHit8[ch]) < (P.TP_HIT_FRESH or 0.6)
                                                local inFront = cosV >= (P.TP_FACE_MIN or 0.5)
                                                local onRay = perpV <= (P.TP_PERP_MAX or 2.5)
                                                local meOff = cosV >= (cosMe - (P.TP_FACE_EPS or 0.05))
                                                if justHit or (inFront and onRay and meOff) then
                                                        held = true
                                                end
                                        end
                                end
                        end
                end
        end
        return held
end

local function lungeLiveness8(sw, hrpK, kDist)
        if P.LUNGE_LIVE == false then return false end
        if not (sw and sw.isLungeReal and hrpK and hrpK.Parent) then return false end
        local spd = 0
        pcall(function()
                local kv = hrpK.AssemblyLinearVelocity
                spd = Vector3.new(kv.X, 0, kv.Z).Magnitude
        end)
        local now = os.clock()
        if sw.lpT8 == nil or (now - sw.lpT8) >= (P.LPL_SAMPLE_MIN or 0.03) then
                sw.lpT8 = now
                if spd > (sw.lpPeak8 or 0) then sw.lpPeak8 = spd end
                if (sw.lpPeak8 or 0) >= (P.LPL_SPEED_DASH or 22.0) then
                        sw.lpDash8 = true
                end
                if sw.lpDashAt8 == nil and spd >= (P.LPL_SPEED_DASH2 or 15.0) then
                        sw.lpDashAt8 = now - sw.start
                elseif sw.lpDash8 and sw.lpDead8 == true
                        and spd >= (P.LPL_SPEED_DASH or 22.0) then
                        sw.lpDashAt8 = now - sw.start
                end
                if sw.lpDash8 then
                        if spd >= (P.LPL_SPEED_DASH or 22.0) then
                                sw.lpDead8 = false
                                sw.lpStillN8 = 0
                        elseif spd <= (P.LPL_SPEED_DEAD or 18.0) then
                                sw.lpStillN8 = (sw.lpStillN8 or 0) + 1
                                if sw.lpDead8 ~= true
                                        and (sw.lpStillN8 or 0) >= (P.LPL_STILL_FRAMES or 2) then
                                        sw.lpDead8 = true
                                        sw.lpDeadT8 = now
                                end
                        end
                end
        end
        if sw.lpDead8 ~= true then return false end
        if (kDist or 99) <= (P.LPL_MELEE_EXEMPT or 2.0) then return false end
        return true
end

registerSwing = function(killerChar, track, t, lunge, realLunge)
        local prev = State.swing
        if prev and prev.char == killerChar and prev.track == track
                and (t - prev.start) < 0.3 then
                return prev
        end
        State.swingCounter = State.swingCounter + 1
        local d0 = 0
        pcall(function()
                local a = killerChar:FindFirstChild("HumanoidRootPart")
                local c = localChar()
                local b = c and c:FindFirstChild("HumanoidRootPart")
                if a and b then d0 = (a.Position - b.Position).Magnitude end
        end)
        local sw = {
                n           = State.swingCounter,
                t0          = t,
                tapped      = false,
                lastDist    = nil,
                tickN       = 0,
                start       = t,
                char        = killerChar,
                isLunge     = lunge,
                isLungeReal = realLunge == true,
		isDash      = P.ap2.pend ~= nil and P.ap2.pend.dash == true,
		specDelay   = P.ap2.pend and P.ap2.pend.delay or nil,
                track       = track,
                confirm     = 0,
                lastPartDist= 0,
                wasWindup   = State.wasWindup,
                closeArmed  = false,
                armedLogged = false,
                minPerp     = 1e9,
                fwArmed     = State.fwArmed,
                startDist   = (d0 > 0) and d0 or (State.lastDist or 0),
                reach       = (State.reach and State.reach > 0) and State.reach or P.RANGE_MAX,
                hp0         = -1,
                startHp     = snapshotVictimHp(),
                dmgFirst    = false,
        }
        sw.fastTicket = { char = killerChar, n = sw.n, t = t, reach = sw.reach }
        State.swing = sw
        do
                local pd2 = P.ap2 and P.ap2.pend
                if pd2 then
                        sw.net48 = pd2.net
                        sw.tele48 = true
                        pcall(TELE30.start, killerChar, pd2.id, track, t, pd2.lunge, sw.n)
                end
        end
        pcall(function() log8(("SWING#%d mulai%s"):format(sw.n, sw.isLunge and " (lunge)" or ""), sw.isLunge) end)
        fastTry(killerChar, sw.reach)
        pcall(predictAndTap, killerChar, sw.reach)
        return sw
end

fastTry = function(killerChar, reach)
        if not P.FAST_PATH or not State.swing or State.swing.tapped then return false end
        local now = os.clock()
        local tk = State.swing.fastTicket
        if tk and (now - tk.t) > P.FAST_TTL then return false end
        do
        local trF31 = State.swing and State.swing.track
        if trF31 then
        local okF31, playF31 = pcall(function() return trF31.IsPlaying end)
        local tpF31, lnF31
        pcall(function()
        tpF31 = trF31.TimePosition
        lnF31 = trF31.Length
        end)
        local doneF31 = (okF31 and playF31 == false)
        or (tpF31 ~= nil and lnF31 ~= nil and lnF31 > 0
        and tpF31 >= lnF31 * (P.SW_END_TAIL or 0.98))
        if doneF31 then
        log8("swing-end:skip-fast", State.swing.isLunge)
        return false
        end
        end
        end

        local hrpV = localChar() and localChar():FindFirstChild("HumanoidRootPart")
        local hrpK = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        if not (hrpV and hrpK) then return false end
        local d = (hrpV.Position - hrpK.Position).Magnitude
        if (now - (State.fakeAt or -1e9)) < (P.FAKE_WARY_TTL or 6.0)
                and not State.swing.isLungeReal
                and (now - State.swing.start) < (P.FAKE_WARY_DELAY or 0.08) then
                return false
        end
        if P.LUNGE_LIVE ~= false and State.swing and State.swing.isLungeReal
                and not State.swing.tapped
                and lungeLiveness8(State.swing, hrpK, d) then
                return false
        end
        if d <= P.FAST_CLOSE_DIST then
                local okC, fcC = pcall(faceCheckFused8, killerChar, hrpK, hrpV)
                if okC and type(fcC) == "number" and fcC < (P.FAST_CLOSE_FACE or -0.5) then
                        log8("face:hold-fast-close", State.swing.isLunge)
                        return false
                end
                return executeTap("fast")
        end
        if d <= (P.FAST_SUPER_DIST or 5.5) then
                local okF, fc = pcall(faceCheckFused8, killerChar, hrpK, hrpV)
                if okF and (fc or -1) >= (P.FAST_SUPER_FACE or 0.45)
                        and victimGuardProbe8() ~= true
                        and thirdPartySwingGuard8(killerChar, d, State.swing) ~= true then
                        local okWB, wbF = pcall(SS36.wallHitbox, killerChar,
                                hrpK.Position, hrpV.Position)
                        if okWB and wbF == true then
                                log8("wall-hitbox:hold-fast", State.swing.isLunge)
                                return false
                        end
                        return executeTap("fast-close")
                end
        end
        return false
end

local KILLER_BUSY_WORDS48 = { "vault", "climb", "mantle", "pallet" }
local seenNetAnim48 = {}
_G.HR7_BLOCK_ANIM_IDS = _G.HR7_BLOCK_ANIM_IDS or {}
_G.HR7_BLOCK_ANIM = function(id)
        local n = string.match(tostring(id or ""), "%d+")
        if n then _G.HR7_BLOCK_ANIM_IDS[n] = true end
        return n
end
local function killerBusyNonAttack48(killerChar)
        if not killerChar then return nil end
        local ok, attrs = pcall(function() return killerChar:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return nil end
        for name, val in pairs(attrs) do
                if val == true then
                        local ln = string.lower(tostring(name))
                        local izin = string.sub(ln, 1, 3) == "can" or string.find(ln, "able", 1, true)
                                or string.find(ln, "allow", 1, true) or string.find(ln, "cooldown", 1, true)
                                or string.find(ln, "enable", 1, true) or string.find(ln, "disable", 1, true)
                                or string.find(ln, "debounce", 1, true)
                        if not izin then
                                for _, w in ipairs(KILLER_BUSY_WORDS48) do
                                        if string.find(ln, w, 1, true) then return name end
                                end
                        end
                end
        end
        return nil
end
local vaultPos48, vaultPosT48 = {}, 0
local function refreshVaults48()
        local now = os.clock()
        if now - vaultPosT48 < 2.0 then return end
        vaultPosT48 = now
        local list = {}
        local cs = game:GetService("CollectionService")
        for _, tag in ipairs({ "window", "vaultbox", "VaultPoint" }) do
                local ok, items = pcall(function() return cs:GetTagged(tag) end)
                if ok and type(items) == "table" then
                        for _, inst in ipairs(items) do
                                if #list >= 300 then break end
                                local pos = nil
                                if inst:IsA("BasePart") then
                                        pos = inst.Position
                                elseif inst:IsA("Model") then
                                        local ok2, pv = pcall(function() return inst:GetPivot().Position end)
                                        if ok2 then pos = pv end
                                end
                                if pos then list[#list + 1] = pos end
                        end
                end
        end
        vaultPos48 = list
end
local function killerInVaultZone48(killerChar)
        local hrp = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        pcall(refreshVaults48)
        local kp = hrp.Position
        local R = P.VAULT_ZONE or 6.0
        for i = 1, #vaultPos48 do
                local v = vaultPos48[i]
                local dx, dz = kp.X - v.X, kp.Z - v.Z
                if dx * dx + dz * dz <= R * R and math.abs(kp.Y - v.Y) <= 8 then return true end
        end
        return false
end
local function onSwingTrack(killerChar, track, t, force)
        if t == nil or t > 1000000 then t = os.clock() end
        local id = tostring(track.Animation and track.Animation.AnimationId or "")
        local idNum42 = string.match(id, "%d+") or ""
        if HANX_NO_TAP_SET42[idNum42] then
                return
        end
        if _G.HR7_BLOCK_ANIM_IDS[idNum42] == true then return end
        if not force then
                local busy48 = killerBusyNonAttack48(killerChar)
                if busy48 then
                        pcall(function()
                                print(("[HR7] SWING-IGNORED killer busy attr=%s anim=%s"):format(tostring(busy48), idNum42))
                        end)
                        return
                end
        end
        local isSwing, isLungeAnim, isDashAnim = false, false, false
        local viaNet48 = false
        for _, v in ipairs(SWING_ANIM_IDS) do if id:find(v, 1, true) then isSwing = true end end
        for _, v in ipairs(LUNGE_ANIM_IDS) do if id:find(v, 1, true) then isLungeAnim = true end end
        for _, v in ipairs(DASH_ANIM_IDS)  do if id:find(v, 1, true) then isDashAnim = true end end
        if HANX_EXTRA_SET42[idNum42] then isSwing = true end
	for _, v in ipairs(EXTRA_ANIM_IDS) do if idNum42 == v then isSwing = true end end
	if idNum42 == "100014992013740" or idNum42 == "106871536134254" then isSwing = true end
        if HANX_LUNGE_SET42[idNum42] then isLungeAnim = true end
        if HANX_DASH_SET42[idNum42] then isDashAnim = true end
        if not isSwing and not isLungeAnim and not isDashAnim and not force then
                local okNet, netOn = pcall(isSettingActive, "Auto Parry", "Detect All Animations")
                if not okNet or netOn ~= true then return end
                local okP, prio = pcall(function()
                        return track.Priority and track.Priority.Value
                end)
                if not okP or not prio or prio < Enum.AnimationPriority.Action2 then return end
                local okL, looped = pcall(function() return track.Looped == true end)
                if okL and looped == true then return end
                local nm7 = ""
                pcall(function()
                        nm7 = string.lower(tostring(track.Name or "") .. " "
                                .. tostring(track.Animation and track.Animation.Name or ""))
                end)
                for _, w in ipairs(ANIM_SAFE_WORDS7) do
                        if nm7:find(w, 1, true) then return end
                end
                local veilSkip = false
                pcall(function()
                        local mN = tostring(killerChar and killerChar.Name or ""):lower()
                        if mN:find("veil", 1, true)
                                and (nm7:find("spear", 1, true) or nm7:find("throw", 1, true)
                                or nm7:find("charge", 1, true)) then
                                veilSkip = true
                        end
                end)
                if veilSkip then return end
                if not seenNetAnim48[idNum42] then
                        seenNetAnim48[idNum42] = true
                        pcall(function()
                                print(("[HR7] NET-ANIM %s '%s' killer=%s (bukan serangan? _G.HR7_BLOCK_ANIM(\"%s\"))"):format(
                                        idNum42, nm7, tostring(killerChar and killerChar.Name), idNum42))
                        end)
                end
                if killerInVaultZone48(killerChar) then
                        pcall(function()
                                print(("[HR7] SWING-IGNORED vault-zone anim=%s '%s' killer=%s"):format(
                                        idNum42, nm7, tostring(killerChar and killerChar.Name)))
                        end)
                        return
                end
                viaNet48 = true
                if nm7:find("lunge", 1, true) or nm7:find("dash", 1, true) then
                        isLungeAnim = true
                else
                        isSwing = true
                end
        end
        local rOverride = nil
        for rid, rv in pairs(WEAPON_REACH_OVERRIDE) do
                if id:find(rid, 1, true) then rOverride = rv end
        end
        State.reach = rOverride or P.RANGE_MAX
        local rate = track.Speed or 1
        _G.HR7_AP_ATTACK_UNTIL = t + rate + 0.4
        pcall(function()
                local pe = Crown.ParryEngine
                if pe then
                        if isLungeAnim or isDashAnim then
                                pe.HRAtkKind = "KILLER LUNGE"
                        else
                                pe.HRAtkKind = "NORMAL ATTACK"
                        end
                        pe.HRAtkLast = tick()
                end
        end)
        local swNBefore = State.swing and State.swing.n
        P.ap2.pend = { id = id, lunge = isLungeAnim, net = viaNet48, dash = isDashAnim, delay = SPEC_DELAY_BY_ID[idNum42] }
        registerSwing(killerChar, track, t, isLungeAnim or isSwing, isLungeAnim)
        P.ap2.pend = nil
        local swAfter = State.swing
        if swAfter and swAfter.n ~= swNBefore and not swAfter.tele48 then
                swAfter.net48 = viaNet48
                pcall(TELE30.start, killerChar, id, track, t, isLungeAnim, swAfter.n)
        end
end

predictAndTap = function(killerChar, reach)
        local sw = State.swing
        if not sw then return end
        if P.auto ~= true then return end
        if killerBusyNonAttack48(killerChar) then return end
        if sw.net48 and killerInVaultZone48(killerChar) then return end
        local now = os.clock()
        HR7curK = killerChar

        sw.chaseLatched = true
        sw.tickN = (sw.tickN or 0) + 1

        local elapsed = now - sw.start
        if elapsed < 0 then elapsed = 0 end
        local win = P.BASIC_WIN
        if P.LUNGE_WIN_BUDGET ~= false and sw.isLungeReal then
                local winL = (sw.lpDashAt8 or 0) + (P.LUNGE_WIN_REAL or 0.8)
                        + (P.LUNGE_WIN_MARGIN or 0.15)
                if winL < win then win = winL end
        end
        if sw.specDelay and win < sw.specDelay + 0.4 then
		win = sw.specDelay + 0.4
	end
	if win < elapsed then
                local reason = sw.tapped and "TAPPED-NOCONFIRM" or "NO-TAP"
                do
                        local recFk = hbLog8[sw.char]
                        if not recFk or recFk < sw.start then
                                State.fakeAt = os.clock()
                                if not sw.tapped and not sw.hbSeen then reason = "FAKE" end
                        end
                end
                log8(reason, sw.isLunge)
                State.swing = nil
                return
        end

        do
        local tr31 = sw.track
        local play31, tp31, ln31 = nil, nil, nil
        local ok31 = false
        if tr31 then
        ok31, play31 = pcall(function() return tr31.IsPlaying end)
        pcall(function()
        tp31 = tr31.TimePosition
        ln31 = tr31.Length
        end)
        end
        if not ok31 then play31 = nil end
        local hbR31 = hbRec8[sw.char]
        local hbLive31 = hbR31 and hbR31.t
        and (now - hbR31.t) < (P.SW_END_HB_TTL or 0.5)
        local done31 = (play31 == false)
        or (tp31 ~= nil and ln31 ~= nil and ln31 > 0
        and tp31 >= ln31 * (P.SW_END_TAIL or 0.98))
        if done31 and not hbLive31 then
        if not sw.everPlay31 then
        log8("swing-end:abort-stale", sw.isLunge)
        State.swing = nil
        return
        end
        if (now - sw.start) >= (P.SW_END_GRACE or 0.15) then
        sw.deadN31 = (sw.deadN31 or 0) + 1
        if sw.deadN31 >= (P.SW_END_DEBOUNCE or 2) then
        log8("swing-end:abort", sw.isLunge)
        State.swing = nil
        return
        end
        end
        else
        sw.deadN31 = 0
        end
        if play31 == true then sw.everPlay31 = true end
        end

        if fastTry(killerChar, sw.reach) then return end
        local myChar = localChar()
        if not (myChar and killerChar and killerChar.Parent) then
                pollBlind8(not myChar and "no-myChar" or not killerChar and "no-char" or "no-chParent")
                return
        end
        if #bodyParts8() == 0 then pollBlind8("no-bodyParts"); return end
        local kHrp = killerChar:FindFirstChild("HumanoidRootPart")
        local kHum = killerChar:FindFirstChildOfClass("Humanoid")
        if not (kHrp and kHum) then
                pollBlind8(kHrp and "no-kHum" or "no-kHrp"); return
        end
        if kHum.Health <= 0 then pollBlind8("kHum-dead"); return end

        local kPos  = kHrp.Position
        local kLook = kHrp.CFrame.LookVector
        local kVel  = kHrp.AssemblyLinearVelocity
        local velXZ = Vector3.new(kVel.X, 0, kVel.Z)
        if sw.isLunge and 10.0 < velXZ.Magnitude then
                kLook = velXZ.Unit
        end
        local vHrp = myChar:FindFirstChild("HumanoidRootPart")
        local cosFace = 0.0
        local toUnit
        local kDist = 99.0
        if vHrp then
                local toVec = Vector3.new(vHrp.Position.X - kPos.X, 0, vHrp.Position.Z - kPos.Z)
                if 0.01 < toVec.Magnitude then
                        toUnit  = toVec.Unit
                        cosFace = kLook:Dot(toUnit)
                end
                kDist = (vHrp.Position - kPos).Magnitude or 99.0
        end
        local apprRate = 0.0
        if 0.05 < elapsed then apprRate = (sw.startDist - kDist) / elapsed end
        local appr = math.max(cosFace, apprRate)
        if (sw.apprPeak8 or 0) < appr then sw.apprPeak8 = appr end
        if vHrp and toUnit and 0.05 < kLook.Magnitude
                and kDist <= (sw.reach or P.RANGE_MAX or 8.0)
                and 0.2 <= kLook.Unit:Dot(toUnit) then
                sw.aimSeen = true
        end
        State.lastDist = kDist

        sw.lungePred8 = nil
        if P.LUNGE_PRED and vHrp then
                local relP = Vector3.new(kPos.X - vHrp.Position.X, 0, kPos.Z - vHrp.Position.Z)
                local vVel = vHrp.AssemblyLinearVelocity
                local relV = Vector3.new(velXZ.X - vVel.X, 0, velXZ.Z - vVel.Z)
                local willHit, tti, missDist, conf = true, nil, nil, false
                if kDist <= (P.LP_CONTACT or 7.0) then
                        willHit, tti, conf = true, 0.0, true
                else
                        local vv = relV.X * relV.X + relV.Z * relV.Z
                        local pp = relP.X * relP.X + relP.Z * relP.Z
                        local spdMin = (P.LP_MIN_SPEED or 12)
                        local swingMode = (not sw.isLungeReal)
                                and P.LP_SWING_PRED == true
                        if swingMode then
                                spdMin = (P.LP_SWING_MIN or 6.0)
                        end
                        if vv < spdMin * spdMin or pp < 0.01 then
                                if swingMode then
                                        willHit = kDist <= (P.LP_REACH or 5.5)
                                        tti = 0.0
                                        missDist = kDist
                                        conf = (not willHit)
                                                and kDist >= (P.LP_REACH or 5.5) * (P.LP_CONF_MARGIN or 1.35)
                                else
                                        willHit, conf = true, false
                                end
                        else
                                local tStar = -(relP.X * relV.X + relP.Z * relV.Z) / vv
                                if tStar < 0 then
                                        willHit, tti, missDist, conf = false, 0.0, relP.Magnitude, true
                                elseif tStar > (P.LP_TMAX or 1.2) then
                                        willHit, tti, missDist, conf = true, tStar, nil, false
                                else
                                        local cx = relP.X + relV.X * tStar
                                        local cz = relP.Z + relV.Z * tStar
                                        missDist = math.sqrt(cx * cx + cz * cz)
                                        willHit = missDist <= (P.LP_REACH or 5.5)
                                        tti = tStar
                                        conf = (not willHit)
                                                and missDist >= (P.LP_REACH or 5.5) * (P.LP_CONF_MARGIN or 1.35)
                                end
                        end
                end
                sw.lungePred8 = { willHit = willHit, tti = tti, missDist = missDist, conf = conf, t = os.clock() }
                _G.HR7_LUNGE_PRED = sw.lungePred8
        end

        sw.headPred8 = nil
        if P.HEAD_PRED and vHrp then
                local kHead = killerChar:FindFirstChild("Head")
                if kHead then
                        local hPos = kHead.Position
                        local nowH = os.clock()
                        local vVel = vHrp.AssemblyLinearVelocity
                        if sw.headP8 and sw.headT8 and 0.05 <= (nowH - sw.headT8)
                                and (nowH - sw.headT8) < 0.5 then
                                local dtH = nowH - sw.headT8
                                local hVel = Vector3.new((hPos.X - sw.headP8.X) / dtH, 0, (hPos.Z - sw.headP8.Z) / dtH)
                                local relP = Vector3.new(hPos.X - vHrp.Position.X, 0, hPos.Z - vHrp.Position.Z)
                                local relV = Vector3.new(hVel.X - vVel.X, 0, hVel.Z - vVel.Z)
                                local vv = relV.X * relV.X + relV.Z * relV.Z
                                local pp = relP.X * relP.X + relP.Z * relP.Z
                                local willHit, tti, missDist, conf = true, nil, nil, false
                                if vv < (P.HP8_MIN_SPEED or 6.0) * (P.HP8_MIN_SPEED or 6.0) or pp < 0.01 then
                                        willHit, conf = true, false
                                else
                                        local tStar = -(relP.X * relV.X + relP.Z * relV.Z) / vv
                                        if tStar < 0 then
                                                willHit, tti = false, 0.0
                                                missDist = relP.Magnitude
                                                conf = missDist >= (P.HP8_REACH or 4.5) * (P.HP8_MARGIN or 1.35)
                                        elseif tStar > (P.HP8_TMAX or 1.2) then
                                                willHit, tti, missDist, conf = true, tStar, nil, false
                                        else
                                                local cx = relP.X + relV.X * tStar
                                                local cz = relP.Z + relV.Z * tStar
                                                missDist = math.sqrt(cx * cx + cz * cz)
                                                willHit = missDist <= (P.HP8_REACH or 4.5)
                                                tti = tStar
                                                conf = (not willHit)
                                                        and missDist >= (P.HP8_REACH or 4.5) * (P.HP8_MARGIN or 1.35)
                                        end
                                end
                                sw.headPred8 = { willHit = willHit, tti = tti, missDist = missDist, conf = conf, t = nowH }
                                _G.HR7_HEAD_PRED = sw.headPred8
                        end
                        sw.headP8 = hPos
                        sw.headT8 = nowH
                end
        end

        if P.LUNGE_LIVE ~= false and sw.isLungeReal and not sw.tapped then
                if lungeLiveness8(sw, kHrp, kDist) then
                        sw.closeArmed = true
                        sw.lpHoldN8 = (sw.lpHoldN8 or 0) + 1
                        log8("lunge-dead:hold", true)
                        return
                end
        end

        if P.LUNGE_WIN_BUDGET ~= false and sw.isLungeReal and not sw.tapped
                and kDist > (P.LP_CONTACT or 7.0) and vHrp then
                local winEnd = (sw.lpDashAt8 or 0) + (P.LUNGE_WIN_REAL or 0.8)
                        + (P.LUNGE_WIN_MARGIN or 0.15)
                local toMe = Vector3.new(vHrp.Position.X - kPos.X, 0, vHrp.Position.Z - kPos.Z)
                if toMe.Magnitude > 0.01 then
                        local vVel = vHrp.AssemblyLinearVelocity
                        local relV = Vector3.new(velXZ.X - vVel.X, 0, velXZ.Z - vVel.Z)
                        local closing = relV:Dot(toMe.Unit)
                        if closing > 1.0 then
                                local tti = kDist / closing
                                if elapsed + tti > winEnd then
                                        sw.closeArmed = true
                                        log8(("lunge-budget:wait tti=%.2f left=%.2f"):format(tti, winEnd - elapsed), true)
                                        return
                                end
                        end
                end
        end

        do
        local toMeT = vHrp and Vector3.new(vHrp.Position.X - kPos.X, 0, vHrp.Position.Z - kPos.Z) or nil
        local ttaT = nil
        if toMeT and toMeT.Magnitude > 0.01 then
        local vVelT = vHrp.AssemblyLinearVelocity
        local relVT = Vector3.new(velXZ.X - vVelT.X, 0, velXZ.Z - vVelT.Z)
        local closingT = relVT:Dot(toMeT.Unit)
        if closingT > 1.0 then
        ttaT = toMeT.Magnitude / closingT
        end
        end
        sw.tta30 = ttaT
        if ttaT then
        _G.HR7_TTA = { tta = ttaT, t = os.clock() }
        end
        end

        do
        local cp35 = nil
        if vHrp and SS35.on() then
        local kv35 = SS35.kal(killerChar, nil) or velXZ
        local vv35 = vHrp.AssemblyLinearVelocity
        local relX35 = kPos.X - vHrp.Position.X
        local relZ35 = kPos.Z - vHrp.Position.Z
        local tC35 = SS35.solve(relX35, relZ35,
                kv35.X - vv35.X, kv35.Z - vv35.Z,
                (P.HP8_REACH or 4.5), P.CP_TMAX or 1.2)
        if tC35 then
        cp35 = { t = tC35, x = kPos.X + kv35.X * tC35,
                z = kPos.Z + kv35.Z * tC35, willHit = true,
                t0 = os.clock() }
        else
        cp35 = { willHit = false, t0 = os.clock() }
        end
        sw.cpred8 = cp35
        _G.HR7_CPRED = cp35
        end
        end

        local j = 0
        if 1.0 < cosFace then j = 1 elseif cosFace < -1.0 then j = -1 end
        if j ~= 0 and (sw.jSign or 0) ~= 0 and j ~= sw.jSign then
                sw.jFlips = (sw.jFlips or 0) + 1
                if j > 0 and appr >= (P.DASH_APPR or 12) and not sw.surgeLogged then
                        sw.surgeLogged = true
                elseif j < 0 and 3.0 <= (sw.jFlips or 0) and not sw.jitterLogged then
                        sw.jitterLogged = true
                end
        end
        if j ~= 0 then sw.jSign = j end
        if P.DASH_ARM and appr >= (P.DASH_APPR or 12) then
                sw.dashArm = true; sw.dashArmT = os.clock()
                sw.dashLogged = true
        end

        kLook = Vector3.new(kLook.X, 0, kLook.Z)
        if kLook.Magnitude < 0.05 then pollBlind8("dir-flat"); return end
        kLook = kLook.Unit
        if not sw.armCache8 then
                local c = {}
                c.R    = killerChar:FindFirstChild("RightHand") or killerChar:FindFirstChild("Right Arm")
                c.L    = killerChar:FindFirstChild("LeftHand")  or killerChar:FindFirstChild("Left Arm")
                c.tool = killerChar:FindFirstChildOfClass("Tool")
                c.wmain = getWmain8(killerChar)
                if c.R or c.L or c.tool or c.wmain then sw.armCache8 = c end
        end
        local rpPos = sw.armCache8 and sw.armCache8.R and sw.armCache8.R.Position
        local lpPos = sw.armCache8 and sw.armCache8.L and sw.armCache8.L.Position
        if rpPos then
                if sw.armPR then sw.armTravelR = (sw.armTravelR or 0) + (rpPos - sw.armPR).Magnitude end
                sw.armPR = rpPos
        end
        if lpPos then
                if sw.armPL then sw.armTravelL = (sw.armTravelL or 0) + (lpPos - sw.armPL).Magnitude end
                sw.armPL = lpPos
        end
        local kPos2 = kHrp.Position
        local now2 = os.clock()

        local armDist, armSrc, armPart
        local tool = sw.armCache8 and sw.armCache8.tool
        local handle = tool and tool:FindFirstChild("Handle")
        if handle then
                armDist = (handle.Position - kPos2).Magnitude; armSrc = "tool"; armPart = handle.Position
        end
        if not armDist then
                local wmain = sw.armCache8 and sw.armCache8.wmain
                if wmain then
                        local d, p = weaponDist8(wmain, kPos2)
                        if d then armDist = d; armSrc = "weapon:" .. wmain.Name; armPart = p end
                end
        end
        if not armDist and rpPos then
                armDist = (rpPos - kPos2).Magnitude
                armSrc = (sw.armCache8.R.Name == "RightHand") and "hand" or "arm"
                armPart = rpPos
        end
        if armDist then
                sw.armDistW = armDist
                if not sw.wpnSrc8 then sw.wpnSrc8 = armSrc end
                local anc = sw.armAncW
                if anc and anc.ad and anc.at and 0.05 <= (now2 - anc.at) and (now2 - anc.at) < 0.5 then
                        local dt = now2 - anc.at
                        sw.armCloseW = (anc.ad - armDist) / dt
                        sw.armAncW = { ad = armDist, at = now2 }
                        if sw.armTipP and armPart then
                                local v = Vector3.new((armPart - sw.armTipP).X/dt, (armPart - sw.armTipP).Y/dt, (armPart - sw.armTipP).Z/dt)
                                local u = (kPos2 - sw.armTipP).Unit
                                local dot = v:Dot(u)
                                sw.armLatW = math.sqrt(math.max(v.Magnitude*v.Magnitude - dot*dot, 0))
                        end
                        sw.armTipP = armPart
                        sw.radIn8 = (tonumber(_G.HR7_VR) or 0)
                        sw.latIn8 = sw.armLatW
                        local lat = sw.armLatW or 99.0
                        if lat <= (P.ARM_LATRATIO or 0.7) * math.max(dt, 0.01) then
                                sw.armHomeW = (sw.armHomeW or 0) + 1
                        else
                                sw.armHomeW = 0.0
                        end
                elseif not (anc and anc.at and (now2 - anc.at) < 0.5) then
                        sw.armCloseW = 0.0; sw.armAncW = { ad = armDist, at = now2 }; sw.armHomeW = 0.0
                end
                if armDist <= (P.ARM_TIP_MAX or 4.5) then sw.armProxW = (sw.armProxW or 0) + 1
                else sw.armProxW = 0.0 end
        else
                sw.armCloseW = 0.0; sw.armAncW = nil; sw.armProxW = 0.0; sw.armDistW = 99.0
        end

        if not sw.fzPos then sw.fzPos = kPos; sw.fzT = now; sw.fzArmR = sw.armTravelR or 0; sw.fzArmL = sw.armTravelL or 0 end
        local fzAge = now - sw.fzT
        if 0.3 <= fzAge then
                local moved = (kPos - sw.fzPos).Magnitude
                local rec = hbRec8[killerChar]
                local recOK = rec and rec.t and (now - rec.t) < 0.5 or rec ~= nil
                if moved < 0.05 and recOK and not sw.fzLogged then sw.fzLogged = true end
                sw.fzT = now; sw.fzPos = kPos
                sw.fzArmR = sw.armTravelR or 0; sw.fzArmL = sw.armTravelL or 0
        end

        local apprGate = P.ARM_APPR <= appr
        local lead0 = math.clamp(win - elapsed, 0.05, P.LEAD_T)
        local lead  = math.clamp(math.max(appr, 0) * lead0, 0, P.LEAD_CAP)
        local range = sw.reach or P.RANGE_MAX
        local hit
        local band = (hit or range) + lead
        if hit == nil then band = band + (tonumber(_G.HR7_CHASEW) or 0) end
        band = band + P.BAND_MAX + (apprGate and 1.0 or 0.0)
        if corneredNow8() then band = band + 1.0 end

        local tapGateOK = (tapGateT8 or 0) <= now and (now - (lastTapT8 or 0)) >= (P.TAP_REFRACT or 0)
        if P.SPIN8 and P.auto and sw and not sw.isLunge and not sw.tapped
                and (kDist <= (P.SPIN8.EARLY_RANGE or 4.0)
                        or (P.HOLD_CFG == true and kDist <= band)) then
                if tapGateOK then
                        local rec = hbRec8[killerChar]
                        local recAge = rec and (now - rec.t) or 0
                        if P.TAP_ON_HOLD == true and not sw.holdTapFired8
                                and recAge >= (P.TAP_HOLD_SEC or 0.3) then
                                local face = faceCheck8() or -1.0
                                local faceOK = face ~= nil and face >= (P.HOLD_FACE_MIN or 0.35)
                                if (kDist <= (sw.reach or P.RANGE_MAX)) and faceOK
                                        and not vetoA8(killerChar, kPos, kLook, kDist)
                                        and not vetoB8(true) and not sw.tapped then
                                        sw.holdTapFired8 = true; sw.tapped = true
                                        sw.spinletTapOK = true; sw.firstFire8 = true
                                        sw.tipdFired8 = true; sw.armedLogged = true
                                        tapCnt8 = sw.n; tapTgt8 = killerChar; lastTapT8 = now
                                        sw.closeArmed = true
                                        if not logTap8("hold", true, kDist) and P.behindDeny then
                                                sw.tapped = false
                                                sw.holdTapFired8 = nil
                                        end
                                        return
                                end
                        end
                end

                local pdRate = spinRateXZ()
                local spinGate = (sw.relDenied == nil or (P.SPIN8.EARLY_RATE or 2.5) <= pdRate)
                        and (pdRate >= (P.SPIN8.EARLY_RATE or 2.5)
                                or kDist <= (P.SPIN8.EARLY_RANGE or 4.0))
                if spinGate and (P.BLADE_GATE ~= true
                        or ((P.SPIN8.EARLY_RAD or 10.0) <= (sw.radIn8 or -999)
                        and (P.SPIN8.EARLY_LAT or 25.0) <= (sw.latIn8 or -999))) then
                        local vcos = vcosProbe8() or -9.0
                        if (P.SPIN8.VC_MIN or 0.5) < vcos then
                                local hp = kHum.Health or -1
                                local hp0 = sw.hp0 or -1
                                local noDmg = not (0 <= hp and 0 <= hp0 and hp < hp0 - 0.5)
                                if noDmg and not sw.dmgFirst then
                                        if victimGuard8(sw.n) then
                                                sw.closeArmed = true
                                                if not sw.victimLogged then sw.victimLogged = true end
                                                return
                                        end
                                        if targetGuard8(killerChar, kPos, kLook, kDist) then
                                                sw.closeArmed = true
                                                if not sw.tgtLogged then sw.tgtLogged = true end
                                                return
                                        end
                                        if thirdPartySwingGuard8(killerChar, kDist, sw) then
                                                sw.closeArmed = true
                                                return
                                        end
                                        sw.tapped = true; lastTapT8 = now
                                        sw.lastDist = kDist
                                        if not logTap8("spin-early", true, kDist) then
                                                if P.behindDeny then sw.tapped = false return end
                                                sw.closeArmed = true
                                                -- RETRY: tap ditolak (net-confirm / DAGGER CD / GAME NOLAK dll): jangan kunci swing,
                                                -- coba lagi frame berikutnya selama <= 0.6 dtk sejak penolakan pertama
                                                sw.firstDenyT = sw.firstDenyT or os.clock()
                                                if (os.clock() - sw.firstDenyT) <= (P.DENY_RETRY_S or 1.0) then
                                                	sw.tapped = false
                                                end
                                                return
                                        end
                                        startDamageMonitor(sw.n, true, sw.hp0 or -1)
                                        return
                                end
                        end
                end

                local rec = spinRec8[killerChar]
                if P.SPIN8.auto and P.auto and sw and rec and rec <= sw.start
                        and not sw.isLunge and not sw.tapped
                        and (sw.spinTurn8 or 0) >= (P.SPIN8.SUSTAIN_TURN or 2.0)
                        and (now - (sw.spinTurnT8 or 0)) <= 0.4
                        and kDist <= (P.TUBE_FACE_DIST or 3.5) + (P.SPIN8.CLOSE_PAD or 0.5)
                        and tapGateOK and not sw.dmgFirst then
                        if victimGuard8(sw.n) then sw.closeArmed = true; return end
                        if targetGuard8(killerChar, kPos, kLook, kDist) then sw.closeArmed = true; return end
                        if thirdPartySwingGuard8(killerChar, kDist, sw) then sw.closeArmed = true; return end
                        sw.tapped = true; lastTapT8 = now; sw.lastDist = kDist
                        if not logTap8("spin-sustain", true, kDist) and P.behindDeny then sw.tapped = false return end
                        startDamageMonitor(sw.n, true, sw.hp0 or -1)
                        return
                end
        end

        local frontMax = -1e9
        local minPerp = 1e9
        local danger, name, candDist, candPerp = false, nil, 0, 0
        for _, entry in ipairs(bodyParts8()) do
                local pv = entry.part.Position
                local d  = (pv - kPos).Magnitude
                local f  = (pv - kPos):Dot(kLook)
                local pp = ((pv - kPos) - kLook * f).Magnitude
                if frontMax < f then frontMax = f end
                if pp < minPerp then minPerp = pp end
                if (P.RANGE_MIN <= d) and (pp <= band) and ((P.FRONT_MIN or 0.25) < f) then
                        danger = true; name = "close-range"; candDist = d; candPerp = pp
                end
        end
        if danger and kDist <= 2.89 and not sw.aimSeen then
                danger = true; name = "close-range"
        end

        do
                local nowT = os.clock()
                local lk = kLook
                if sw.plx then
                        local dot = sw.plx * lk.X + sw.plz * lk.Z
                        local dtT = nowT - (sw.pdtT or nowT)
                        if dtT > 0.005 then
                                local ang = 0
                                pcall(function() ang = math.acos(math.clamp(dot, -1, 1)) end)
                                sw.lastTurn8 = ang
                                sw.lastTurnDt8 = dtT
                                if ang > 0.03 then
                                        sw.spinTurn8 = (sw.spinTurn8 or 0) + ang
                                        sw.spinTurnT8 = nowT
                                        if spinRateXZ() >= (P.SPIN8.RATE_MIN or 1.5) then
                                                spinRec8[killerChar] = nowT
                                        end
                                end
                        end
                end
                sw.plx, sw.plz, sw.pdtT = lk.X, lk.Z, nowT
        end
        sw.lastPartDist = candDist

        sw.lastDist = math.min(sw.lastDist or 1e9, candDist)
        sw.minPerp  = math.min(sw.minPerp or 1e9, minPerp)
        sw.confirm  = danger and (sw.confirm or 0) + 1 or 0
        if danger then name = name or "lunge-early" end

        if sw.relDubious and sw.relT
                and (now - sw.relT) <= (P.SPIN8.POST_S or 0.08)
                and (sw.relT - sw.start) >= (P.SPIN8.TEMPO or 0.3)
                and (now - (sw.spinTurnT8 or 0)) <= 0.6
                and kDist <= (P.TUBE_FACE_DIST or 3.5) + (P.SPIN8.CLOSE_PAD or 0.5)
                and P.auto and tapGateOK and not sw.tapped then
                if victimGuard8(sw.n) then sw.closeArmed = true; sw.victimLogged = true; return end
                if targetGuard8(killerChar, kPos, kLook, kDist) then sw.closeArmed = true; sw.tgtLogged = true; return end
                if thirdPartySwingGuard8(killerChar, kDist, sw) then sw.closeArmed = true; return end
                sw.tapped = true; lastTapT8 = now; sw.lastDist = kDist
                if not logTap8("spin", true, kDist) and P.behindDeny then sw.tapped = false return end
                startDamageMonitor(sw.n, true, sw.hp0 or -1)
                return
        end

        local dashOK = P.DASH_ARM and sw.dashArm
                and (now - (sw.dashArmT or 0)) <= (P.DASH_ARM_S or 1)
                and appr >= (P.DASH_APPR or 12)
        local desyncAdd, desyncWhy = desyncGuard8(sw, sw.lastDist, killerChar)
        sw.desyncWhyP8 = desyncWhy; sw.desyncAddP8 = desyncAdd
        sw.desyncBaseP8 = (dashOK and 1 or 0) + (sw.fwArmed and (P.FW_BOUND or 2) or 0)
        if (sw.desyncAddP8 or 0) > 0 and not sw.desyncLogged then
                sw.desyncLogged = true; sw.desyncKey = nil
                log8("desync:" .. tostring(desyncWhy), sw.isLunge)
        end

        sw.spdV8   = elapsed > 0.05 and ((sw.startDist or kDist) - kDist) / elapsed or 0
        sw.anchorA8 = 0
        sw.headOn8 = (sw.desyncBaseP8 or 0) + (P.HEADON_M or 2)
        local compTrue = compGate8(sw, kDist)
        sw.compTrueP8 = compTrue
        if compTrue then danger = true; name = "comp" end

        sw.hVeto = vetoA8(killerChar, kPos, kLook, kDist) and true or false
        sw.hDem  = vetoB8(true) and true or false
        sw.hReal = realGuard8(sw) and true or false
        if sw.hReal and not sw.realLogged then sw.realLogged = true end

        if not sw.threatLogged8 then
                sw.threatLogged8 = true
                local fT = faceCheck8() or 0
                local dT = math.clamp(1 - kDist / 12, 0, 1)
                local cT = math.clamp(((sw.spdV8 or 0) + 6) / 12, 0, 1)
                local pT = (sw.lungePred8 and sw.lungePred8.willHit) and 1 or 0
                local wT = vetoA8(killerChar, kPos, kLook, kDist) and 0 or 1
                local sT = math.floor((fT * 0.3 + dT * 0.25 + cT * 0.2 + pT * 0.15 + wT * 0.1) * 100 + 0.5)
                log8(("threat:%d%% face=%.2f dist=%.1f close=%.1f hit=%s wall=%s"):format(sT, fT, kDist, sw.spdV8 or 0, tostring(pT == 1), tostring(wT == 1)), sw.isLunge)
        end

        if not sw.baitChecked8 then
                sw.baitChecked8 = true
                if kDist > 12 and (sw.spdV8 or 0) < 0.5 then
                        local recB = baitRec8[killerChar]
                        if not recB or (now - recB.t) > 1.2 then
                                recB = { n = 0, t = now }
                        end
                        recB.n = recB.n + 1
                        recB.t = now
                        baitRec8[killerChar] = recB
                        if recB.n >= 2 then
                                sw.baitHold8 = true
                                log8("bait-suspect:hold", sw.isLunge)
                        end
                end
        end
        if sw.baitHold8 and kDist > (sw.reach or P.RANGE_MAX) + 1 then
                return
        end

        if (sw.confirm or 0) < (P.CONFIRM_FRAMES or 0) then return end
        if sw.hVeto or sw.hDem or sw.hReal then return end

        local why = "?"
        local probeAge = P.WINDUP_PROBE_AGE or 0.3
        if probeAge <= 0 then probeAge = 0.3 end
        if P.WINDUP_PROBE ~= true then why = "off"
        elseif not sw.wasWindup then why = "no-windup"
        elseif windupReleased8() then why = "released"
        elseif sw.isLunge then why = "lunge"
        elseif probeAge < elapsed then why = "old"
        elseif kDist > (sw.reach or P.RANGE_MAX or 8.0) then why = "far"
        elseif (faceCheck8() or -1.0) < -0.5 then why = "facing"
        elseif (sw.minPerp or 1e8) > 1e8 or (sw.minPerp or 0) > band then why = "perp"
        elseif targetGuardProbe8() then why = "target"
        elseif victimGuardProbe8() then why = "victim"
        elseif (now - (cooldownUntil8() or 0)) < 0 then why = "cooldown"
        elseif (now - (lastTapT8 or 0)) < (P.TAP_REFRACT or 0) then why = "refractory"
        elseif kHumDroppedHp() and not sw.dmgFirst then why = "damage"
        else why = nil end
        log8("why:" .. tostring(why or "OK"), sw.isLunge)

        local tapOK = true
        if not tapOK then return end

        local tapAt = P.TAP_AT or 0
        if _G.HR7_UNSTABLE == true then tapAt = 0 end
        if now < sw.start + tapAt then
                if not sw.tapWaitLogged then sw.tapWaitLogged = true end
                return
        end

        if P.WB_PRED ~= false and not sw.tapped
                and kDist > (P.WB_MIN_DIST or 2.0) and vHrp then
                local okW34, wB34 = pcall(SS36.wallHitbox, killerChar, kPos, vHrp.Position)
                if okW34 and wB34 == true then
                        log8("wall-hitbox:hold", sw.isLunge)
                        return
                end
        end

        if SS35.on() and not sw.tapped
                and (kDist > (P.FUSE_ZONE or 7.0)
                        or (now - (State.fakeAt or -1e9)) < (P.FAKE_WARY_TTL or 6.0)) then
                local okFe35, fe35 = pcall(SS35.feint, sw, killerChar,
                        kPos, vHrp and vHrp.Position or nil, now, kLook)
                if okFe35 and fe35 == true then
                        log8("feint:hold", sw.isLunge)
                        return
                end
        end

        if SS35.on() and not sw.tapped
                and kDist > (P.WB_MIN_DIST or 2.0) and vHrp then
                local cpA35 = _G.HR7_CPRED
                if type(cpA35) == "table" and cpA35.willHit == true
                        and cpA35.t0 ~= nil
                        and (now - cpA35.t0) < 0.25 then
                        local done36 = false
                        if SS36.on() then
                                local okAb36, ab36 = pcall(SS36.arrival,
                                        killerChar, kPos, cpA35.x,
                                        cpA35.z, vHrp)
                                if okAb36 and ab36 == 1 then
                                        log8("wall36:arrival-hold",
                                                sw.isLunge)
                                        return
                                elseif okAb36 and ab36 == 2 then
                                        sw.cornerWatch36 = now
                                                + (P.WB_CORNER_TTL or 0.35)
                                        SS36.lastCorner = now
                                        done36 = true
                                        log8("wall36:corner-watch",
                                                sw.isLunge)
                                end
                        end
                        if not done36 then
                        local okAb35, ab35 = pcall(SS35.arrivalBlocked,
                                killerChar, kPos, cpA35.x, cpA35.z)
                        if okAb35 and ab35 == true then
                                log8("arrival:hold", sw.isLunge)
                                return
                        end
                        end
                end
        end

        if SS35.on() and not sw.tapped
                and kDist > (P.FUSE_ZONE or 7.0) and vHrp then
                local okSc35, sc35 = pcall(SS35.score, sw, killerChar,
                        kPos, vHrp, velXZ, cosFace, kDist, now)
                if okSc35 and type(sc35) == "number" then
                        sw.fuse35 = sc35
                        SS35.lastScore = sc35
                        _G.HR7_FUSE = { score = sc35,
                                th = SS35.fuseTh or (P.FUSE_LOW or 45),
                                t = now }
                        if sc35 < (SS35.fuseTh or (P.FUSE_LOW or 45)) then
                                log8(("fusion:hold-%d/%d"):format(sc35,
                                        SS35.fuseTh or (P.FUSE_LOW or 45)),
                                        sw.isLunge)
                                return
                        end
                end
        end

        if P.LUNGE_PRED and not sw.tapped then
                local lp = sw.lungePred8
                if lp and lp.t and (now - lp.t) < 0.25 then
                        if lp.conf == true and lp.willHit == false then
                                log8("lunge-pred:MISS-hold", true)
                                return
                        end
                        local pingMs = tonumber(_G.HR7_PINGPREV) or -1
                        if pingMs < 0 then pingMs = 0 end
                        local jit35 = 0
                        if SS35 and SS35.on() then
                                jit35 = math.clamp(SS35.jitter() or 0, 0,
                                        P.PING_JIT_ADD or 0.05)
                        end
                        local pingB = math.clamp(pingMs / 1000, 0,
                                P.LP_PING_MAX or 0.18) + (P.LP_PING_ADD or 0.04)
                                + jit35
                        local tapLead = (P.LP_LEAD or 0.22) + pingB
                        local tapWaitMax = win - 0.20
                        if not sw.isLungeReal then
                                tapLead = (P.LP_LEAD_SWING or 0.40) + pingB
                                tapWaitMax = P.LP_SWING_WAIT_MAX or 0.45
                        end
                        if lp.willHit == true and lp.tti
                                and lp.tti > tapLead
                                and elapsed < tapWaitMax
                                and (sw.isLungeReal or kDist > (P.LP_CONTACT or 7.0)) then
                                log8("lunge-pred:HIT-wait", true)
                                return
                        end
                end
        end

        if P.HEAD_PRED and not sw.tapped then
                local hp8 = sw.headPred8
                if hp8 and hp8.t and (now - hp8.t) < (P.HP8_FRESH or 0.25) then
                        if hp8.conf == true and hp8.willHit == false
                                and (sw.isLungeReal or kDist > (P.LP_CONTACT or 7.0)) then
                                log8("head-pred:MISS-hold", sw.isLunge)
                                return
                        end
                        if hp8.willHit == true and hp8.tti
                                and (sw.isLungeReal or kDist > (P.LP_CONTACT or 7.0))
                                and kDist > (P.HP8_CONTACT or 4.0) then
                                local pingMs = tonumber(_G.HR7_PINGPREV) or -1
                                if pingMs < 0 then pingMs = 0 end
                                local jit35 = 0
                                if SS35 and SS35.on() then
                                        jit35 = math.clamp(SS35.jitter() or 0, 0,
                                                P.PING_JIT_ADD or 0.05)
                                end
                                local pingB = math.clamp(pingMs / 1000, 0,
                                        P.LP_PING_MAX or 0.18) + (P.LP_PING_ADD or 0.04)
                                        + jit35
                                local tapLead = (P.LP_LEAD or 0.22) + pingB
                                local tapWaitMax = win - 0.20
                                if not sw.isLungeReal then
                                        tapLead = (P.LP_LEAD_SWING or 0.40) + pingB
                                        tapWaitMax = P.LP_SWING_WAIT_MAX or 0.45
                                end
                                if hp8.tti > tapLead and elapsed < tapWaitMax then
                                        log8("head-pred:HIT-wait", sw.isLunge)
                                        return
                                end
                        end
                end
        end

        if P.LUNGE_PRED and not sw.tapped and kDist > (P.LP_CONTACT or 7.0) then
                local lpW = sw.lungePred8
                if lpW and lpW.t and (now - lpW.t) < 0.25 and lpW.willHit == true and vHrp then
                        local skip36 = false
                        if SS36.on() then
                                if (sw.cornerWatch36 or 0) > now then
                                        skip36 = true
                                        SS36.lastCorner = now
                                        log8("wall36:corner-free",
                                                sw.isLunge)
                                else
                                        local okC36, c36 = pcall(
                                                SS36.corridor36,
                                                killerChar, kPos,
                                                vHrp.Position)
                                        if okC36 and c36 == true then
                                                log8("wall36:corridor-hold",
                                                        sw.isLunge)
                                                return
                                        end
                                        skip36 = true
                                end
                        end
                        if not skip36 then
                        local okW, wB = pcall(corridorBlocked8, killerChar, kPos, vHrp.Position)
                        if okW and wB == true then
                                log8("wall-corridor:BLOCKED-hold", sw.isLunge)
                                return
                        end
                        end
                end
        end

        if (sw.minPerp or 1e8) > 1e8 or (sw.minPerp or 0) > band then return end
        if kDist > (P.TAP_FAR_MAX or 7.5) then return end
        if not finalGuard8(killerChar, kDist, range) then
                sw.relDenied = true; return
        end

        if sw.holdMeas8 ~= nil then
                local hRec = hbRec8[killerChar]
                if hRec and hRec.t and hRec.t >= sw.start then
                        sw.holdMeas8 = true
                        sw.holdT8 = now - hRec.t
                        if sw.holdT8 <= (P.TAP_HOLD_SEC or 0.3) then sw.charged8 = true end
                end
        end

        if _G.HR7_UNSTABLE == true and not (sw.compTrueP8 or sw.aimSeen) then
                log8("unstable-hold", sw.isLunge)
        elseif sw.wasWindup and (sw.isLunge or name == "close-range") then
                sw.closeArmed = true
                if not sw.armedLogged then sw.armedLogged = true end
        end

        if (now - (tapGateT8 or 0)) < (P.TAP_REFRACT or 0) then
                tapGateT8 = now
                logTap8("REFRACTORY", false, kDist)
                return
        end
        if (now - (lastTapT8 or 0)) < (P.TAP_REFRACT or 0) then
                tapGateT8 = now + (P.TAP_REFRACT or 0)
                lastTapT8 = now
                logTap8("COOLDOWN", false, kDist)
                return
        end

        local hp = kHum.Health or -1
        local hp0 = sw.hp0 or -1
        if 0 <= hp and 0 <= hp0 and hp < hp0 and not sw.dmgFirst then
                sw.dmgFirst = true
                if not sw.tapped then
                        local cdF30 = type(_G.HR7_CD_UNTIL) == "number"
                                and os.clock() < _G.HR7_CD_UNTIL
                        if not cdF30 then
                                pcall(TELE30.adapt, State.swing and State.swing.n, "MISS-TELAT")
                        end
                        missSet30(cdF30 and "MISS-CD" or "MISS-TELAT")
                end
                logTap8("DAMAGE-FIRST", false, kDist)
                return
        end

        if P.TARGET_GUARD ~= false then
                if name == "close-range" and kDist <= (P.TARGET_CLOSE_EXEMPT_CLOSE or 2) then
                else
                        if targetGuard8(killerChar, kPos, kLook, kDist) then
                                sw.closeArmed = true; sw.hTgt = true
                                if not sw.tgtLogged then sw.tgtLogged = true end
                                return
                        end
                        if victimGuard8(sw.n) then
                                sw.closeArmed = true; sw.hVic = true
                                if not sw.victimLogged then sw.victimLogged = true end
                                return
                        end
                end
        end

        if P.THIRD_PARTY_GUARD ~= false and not sw.tapped then
                if thirdPartySwingGuard8(killerChar, kDist, sw) then
                        sw.closeArmed = true
                        sw.tpHold8 = (sw.tpHold8 or 0) + 1
                        log8("third-party:hold", sw.isLunge)
                        return
                end
        end

        do
        local cdU30 = _G.HR7_CD_UNTIL
        if type(cdU30) == "number" and now < cdU30 then
        sw.closeArmed = true
        log8("cd-retry:hold", sw.isLunge)
        return
        end
        end

        sw.tapped = true
        lastTapT8 = now
        tapCnt8 = sw.n
        tapTgt8 = killerChar
        local tag = why == "windup-probe" and "windup-probe" or (name or "part")
        if not logTap8(tag, true, kDist) then
                if P.behindDeny then sw.tapped = false return end
                sw.closeArmed = true
                -- RETRY: tap ditolak (net-confirm / DAGGER CD / GAME NOLAK dll): jangan kunci swing,
                -- coba lagi frame berikutnya selama <= 0.6 dtk sejak penolakan pertama
                sw.firstDenyT = sw.firstDenyT or os.clock()
                if (os.clock() - sw.firstDenyT) <= (P.DENY_RETRY_S or 1.0) then
                	sw.tapped = false
                end
                return
        end
        startDamageMonitor(sw.n, tag, sw.hp0 or -1)
        return
end

_G.HR7_PINGPREV = _G.HR7_PINGPREV or -1
local function pollNetwork()
        local ok, ping = pcall(function()
                local statsSvc = game:GetService("Stats")
                local ps = statsSvc:FindFirstChild("PerformanceStats")
                local pn = ps and ps:FindFirstChild("Ping")
                if pn then return math.floor(pn:GetValue() + 0.5) end
                local net = statsSvc:FindFirstChild("Network")
                local ssi = net and net:FindFirstChild("ServerStatsItem")
                local dp = ssi and ssi:FindFirstChild("Data Ping")
                if dp then return math.floor(dp:GetValue() + 0.5) end
                return -1
        end)
        local now = os.clock()
        if not ok or ping < 0 then return end
        local gap = now - (State.lastPollT or now)
        if State.lastPollT and gap > P.UNSTABLE_POLL_MS then
                _G.HR7_UNSTABLE = true
                _G.HR7_UNSTABLE_WHY = ("poll-gap %.0fms"):format(gap * 1000)
                _G.HR7_UNSTABLE_UNTIL = now + P.UNSTABLE_HOLD_S
        end
        if _G.HR7_PINGPREV >= 0 and math.abs(ping - _G.HR7_PINGPREV) > P.UNSTABLE_PING_JUMP then
                _G.HR7_UNSTABLE = true
                _G.HR7_UNSTABLE_WHY = ("ping-jump %d->%d"):format(_G.HR7_PINGPREV, ping)
                _G.HR7_UNSTABLE_UNTIL = now + P.UNSTABLE_HOLD_S
        end
        if SS35 and _G.HR7_PINGPREV >= 0 then
                local dev35 = math.abs(ping - _G.HR7_PINGPREV) / 1000
                SS35.jitEMA = (SS35.jitEMA or 0) * 0.8 + dev35 * 0.2
        end
        _G.HR7_PINGPREV = ping
        State.lastPollT = now
        if _G.HR7_UNSTABLE and now > _G.HR7_UNSTABLE_UNTIL then
                _G.HR7_UNSTABLE = false
                _G.HR7_UNSTABLE_WHY = ""
        end
end

local function hbTapFallback7(killerChar, nm, now)
        if P.auto ~= true then return end
        if not (nm and nm:find("SlashHitboxDebug_", 1, true)) then return end
        if State.swing and State.swing.char == killerChar then return end
        local cdHb30 = _G.HR7_CD_UNTIL
        if type(cdHb30) == "number" and now < cdHb30 then return end
        local myC = localChar()
        local myH = myC and myC:FindFirstChild("HumanoidRootPart")
        local kH = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
        if not (myH and kH) then return end
        local okD, dd = pcall(function()
                return (myH.Position - kH.Position).Magnitude
        end)
        if not okD or dd > (P.HB_TAP_DIST or 6) then return end
        local okF, fc = pcall(faceCosine, kH, myH)
        if not okF or (fc or -1) < (P.FAST_SUPER_FACE or -0.5) then return end
        if dd > (P.WB_MIN_DIST or 2.0) then
                local okH34, wH34 = pcall(SS36.wallHitbox, killerChar,
                        kH.Position, myH.Position)
                if okH34 and wH34 == true then
                        log8("wall-hitbox:hold-hb", nil)
                        return
                end
        end
        if victimGuardProbe8() == true then return end
        if thirdPartySwingGuard8(killerChar, dd, State.swing) == true then return end
        local okK37, k37 = pcall(isSettingActive, "Auto Parry",
                "Parry Kilat 3.0")
        local gap = (not (okK37 and k37 == false)
                        and (P.PARRY_TMIN or 0.001))
                or (P.HB_FALLBACK_S or 0.12)
        if (now - (hbTapLast8[killerChar] or 0)) < gap then return end
        if (now - (lastTapT8 or 0)) < gap then return end
        hbTapLast8[killerChar] = now
        pcall(executeTap, "hb-fallback")
end

local function markHitbox7(inst)
        local nm = tostring(inst.Name or "")
        local matched = false
        for _, pat in ipairs(HB_PATS) do
                if nm:find(pat, 1, true) then matched = true; break end
        end
        if not matched then return end
        local now = os.clock()
        local model = inst:FindFirstAncestorOfClass("Model")
        if model and lastKillers7[model] then
                hbRec8[model] = { t = now }
                hbLog8[model] = now
                hbTapFallback7(model, nm, now)
                return
        end
        local okPos, pos = pcall(function() return inst.Position end)
        if okPos and pos then
                local best, bd = nil, 40
                for ch in pairs(lastKillers7) do
                        pcall(function()
                                local h = ch:FindFirstChild("HumanoidRootPart")
                                if h then
                                        local dd = (h.Position - pos).Magnitude
                                        if dd < bd then best, bd = ch, dd end
                                end
                        end)
                end
                if best then
                        hbRec8[best] = { t = now }
                        hbLog8[best] = now
                        hbTapFallback7(best, nm, now)
                end
        end
end

local watcherAcc = 0
local conn7 = RS7.Heartbeat:Connect(function(dt)
if isKiller(LocalPlayer) then return end
        watcherAcc = watcherAcc + dt
        if watcherAcc < 0.1 then return end
        watcherAcc = 0
        for an in pairs(seenAnimators7) do
                if not an.Parent then seenAnimators7[an] = nil end
        end
        for ch in pairs(lastKillers7) do
                if not ch.Parent then lastKillers7[ch] = nil end
        end
        hbCleanupTick = hbCleanupTick + 1
        if hbCleanupTick >= 100 then
                hbCleanupTick = 0
                for ch in pairs(hbRec8) do
                        if not ch.Parent then hbRec8[ch] = nil; hbLog8[ch] = nil; spinRec8[ch] = nil; hbTapLast8[ch] = nil end
                end
        end
        if P.auto ~= true then return end
        pcall(function()
                lastKillers7 = scanKillers7({})
                for char in pairs(lastKillers7) do
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        local an = hum and hum:FindFirstChildOfClass("Animator")
                        if an and not seenAnimators7[an] then
                                seenAnimators7[an] = true
                                pcall(function()
                                        local c7 = an.AnimationPlayed:Connect(function(track)
                                                pcall(onSwingTrack, char, track, os.clock(), nil)
                                        end)
                                        table.insert(Crown.Connections, c7)
                                end)
                                for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                                        pcall(onSwingTrack, char, tr, os.clock(), nil)
                                end
                        end
                end
        end)
end)
table.insert(Crown.Connections, conn7)

local entryConn = RS7.RenderStepped:Connect(function()
if isKiller(LocalPlayer) then return end
        pcall(pollNetwork)
        if P.auto ~= true then return end
        local sw = State.swing
        if not sw or not sw.char or not sw.char.Parent then return end
        pcall(predictAndTap, sw.char, sw.reach)
end)
table.insert(Crown.Connections, entryConn)

do
        -- AP2: (1) belajar hit-frame dari damage yang benar-benar kena,
        --      (2) dead-man switch: kalau swing nyata sudah sampai momen hit
        --          dan belum ada tap (veto prediksi salah), tap tetap ditembak.
        local hpPrev2 = -1
        local ap2Conn = RS7.RenderStepped:Connect(function()
if isKiller(LocalPlayer) then return end
                if P.auto ~= true then return end
                local now = os.clock()
                local hum = localHum()
                local hp = hum and hum.Health or -1
                if hpPrev2 >= 0 and hp >= 0 and hp < hpPrev2 - 8 then
                        local rec = TELE30.cur
                        local swD = State.swing
                        if rec and not rec.lunge and not rec.dmgLearned and (now - rec.t0) < 1.6
                                and swD and swD.n == rec.swingN then
                                rec.dmgLearned = true
                                swD.dmgTaken = true
                                pcall(P.ap2.learn, rec.swingN, rec.tTap ~= nil)
                        end
                end
                hpPrev2 = hp
                if P.DEADMAN == false then return end
                local sw = State.swing
                if not sw or sw.tapped or sw.dmgTaken or sw.isLungeReal then return end
                local kc = sw.char
                if not (kc and kc.Parent) then return end
                local rec = TELE30.cur
                if not rec or rec.swingN ~= sw.n then return end
                local el = now - sw.start
                if el > (P.BASIC_WIN or 1.1) then return end
                if (sw.dmTries or 0) >= (P.DEADMAN_MAX_TRY or 90) then return end
                local cdU = _G.HR7_CD_UNTIL
                if type(cdU) == "number" and now < cdU then return end
                local myC = localChar()
                local vH = myC and myC:FindFirstChild("HumanoidRootPart")
                local kH = kc:FindFirstChild("HumanoidRootPart")
                local kHm = kc:FindFirstChildOfClass("Humanoid")
                if not (vH and kH and kHm) or kHm.Health <= 0 then return end
                local d = (vH.Position - kH.Position).Magnitude
                local reachD = sw.reach or P.RANGE_MAX
                local okp, playing = pcall(function() return sw.track.IsPlaying end)
                if okp and playing == false then return end
                local pos = teleAnimPos(rec)
                local hit = hitEst48(rec.anim)
                local remainingA = nil
                if hit and pos then
                        local spdA = math.max(tonumber(rec.speed) or 1, 0.1)
                        remainingA = (hit - pos) / spdA
                end
                if d > reachD then
                        -- ARRIVAL PRED: killer belum masuk ring, tapi kalau dia terus mendekat dan akan
                        -- berada di dalam jangkauan tepat saat frame hit, tap harus ditembak di waktu hit,
                        -- bukan menunggu dia masuk ring (saat itu animasi sudah lewat -> miss).
                        if P.ARRIVAL_PRED == false or remainingA == nil then return end
                        local okV, kvA = pcall(function() return kH.AssemblyLinearVelocity end)
                        if not (okV and kvA) then return end
                        local toMe = vH.Position - kH.Position
                        local flatA = Vector3.new(toMe.X, 0, toMe.Z)
                        if flatA.Magnitude < 0.1 then return end
                        local closingA = math.max(0, Vector3.new(kvA.X, 0, kvA.Z):Dot(flatA.Unit))
                        local dPred = d - closingA * math.max(remainingA, 0)
                        if dPred > reachD + (P.ARRIVAL_MARGIN or 0.5) then return end
                end
                local fire = false
                if remainingA ~= nil then
                        local pingS = math.clamp((tonumber(_G.HR7_PINGPREV) or 0) / 1000, 0, 0.18)
                        fire = remainingA <= P.ap2.hitLead(rec.anim) * (P.DEADMAN_LEAD_F or 0.6) + pingS
                else
                        fire = el >= (P.DEADMAN_T or 0.40)
                end
                if not fire then return end
                local okF, fc = pcall(faceCheckFused8, kc, kH, vH)
                if not okF or type(fc) ~= "number" then fc = faceCosine(kH, vH) end
                if fc < (P.DEADMAN_FACE or -0.2) then return end
                if victimGuard8(sw.n) then return end
                if targetGuard8(kc, kH.Position, kH.CFrame.LookVector, d) then return end
                if thirdPartySwingGuard8(kc, d, sw) == true then return end
                sw.dmTries = (sw.dmTries or 0) + 1
                local okT, fired = pcall(executeTap, "deadman")
                if okT and fired == true then
                        sw.tapped = true
                        lastTapT8 = now
                        tapCnt8 = sw.n
                        tapTgt8 = kc
                        pcall(TELE30.tap, "deadman", d)
                        pcall(function() print(("[AP2] DEADMAN tap dist=%.1f el=%.2f"):format(d, el)) end)
                        startDamageMonitor(sw.n, "deadman", sw.hp0 or -1)
                end
        end)
        table.insert(Crown.Connections, ap2Conn)
end

local hbConn = workspace.DescendantAdded:Connect(function(inst)
        if P.auto == true then pcall(markHitbox7, inst) end
end)
table.insert(Crown.Connections, hbConn)

task.spawn(function()
        for _i = 1, 30 do
                local ok, pr = pcall(function()
                        local rs = game:GetService("ReplicatedStorage")
                        local rem = rs:FindFirstChild("Remotes")
                        local items = rem and rem:FindFirstChild("Items")
                        local dag = items and items:FindFirstChild("Parrying Dagger")
                        return dag and dag:FindFirstChild("parryResult")
                end)
                if ok and pr then
                        local prConn = pr.OnClientEvent:Connect(function(okRes, cdRes, permRes, clrRes, tgtRes)
                                _G.HR7_LAST_RESULT = { ok = okRes, t = os.clock() }
                                if not (tgtRes and tgtRes ~= (Players7.LocalPlayer and Players7.LocalPlayer.Character)) then
                                        pcall(TELE30.result, okRes, cdRes, permRes, clrRes)
                                        if clrRes == true then
                                                _G.HR7_CD_UNTIL = 0
                                        elseif permRes == true then
                                                _G.HR7_CD_UNTIL = math.huge
                                        elseif tonumber(cdRes) and tonumber(cdRes) > 0 then
                                                _G.HR7_CD_UNTIL = os.clock() + tonumber(cdRes)
                                        else
                                                _G.HR7_CD_UNTIL = 0
                                        end
                                        if okRes == true or okRes == "true" then
                                                missSet30("PARRY OK")
                                        end
                                end
                                if (okRes == true or okRes == "true") and State.swing then
                                        State.swing = nil
                                end
                        end)
                        table.insert(Crown.Connections, prConn)
                        break
                end
                task.wait(2)
        end
end)

Crown.HR7Bridge = function(char, track, t, force)
        pcall(onSwingTrack, char, track, os.clock(), force)
end
Crown.HR7 = {
        P = P,
        State = State,
        set = function(on)
                Crown.HR7SetAuto(on == true)
        end,
        poll = function(tapFn)
                local t0 = os.clock()
                local ok = pcall(tapFn)
                local dt = os.clock() - t0
                if ok and dt < 2 then return dt end
                return nil
        end,
        executeTap = executeTap,
        classifySwingResult = classifySwingResult,
        tryHijackParryGui = tryHijackParryGui,
}
_G.HR7_AP = Crown.HR7
Crown.HR7SetAuto = function(on)
        on = (on == true)
        if P.auto == on then return end
        P.auto = on
        if not on then
                State.swing = nil
                _G.HR7_BAR = nil
                _G.HR7_BAR_SUCCESS_EMPTY = nil
                _G.HR7_UNSTABLE = false
                _G.HR7_LUNGE_PRED = nil
                _G.HR7_HEAD_PRED = nil
                if SS35 then pcall(SS35.reset) end
                if SS36 then pcall(SS36.reset) end
        end
        pcall(function() print("[HR7] auto = " .. tostring(on)) end)
end
Crown.HR7SyncRadius = function(r)
        r = tonumber(r)
        if not r then return false end
        r = math.clamp(r, 5, 12)
        if P.RANGE_MAX ~= r then
                P.RANGE_MAX = r
                State.reach = r
        end
        if P.TAP_FAR_MAX ~= r then P.TAP_FAR_MAX = r end
        return true
end
end
end

local colorAcc = 0
local colorConn = RunService.Heartbeat:Connect(function(dt)
if isKiller(LocalPlayer) then return end
colorAcc = colorAcc + dt
if colorAcc < 0.25 then
return
end
colorAcc = 0
pcall(function()
local ap = Crown.ParryEngine
if not ap then
return
end
if Crown.Settings["Auto Parry_Enabled"] ~= true then
return
end
local baseCol = getRadiusColor()
local newCol = baseCol
local inRangeRed = isSettingActive("Auto Parry", "View Radius In-Range") == true
if inRangeRed then
local rangeVal = math.clamp(tonumber(Crown.Settings["Auto Parry_Parry Radius"]) or 12, 5, 12)
local myChar = LocalPlayer.Character
local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
if myHrp then
local bestD = math.huge
for _, kChar in ipairs(getCachedKillers()) do
local khu = kChar:FindFirstChildOfClass("Humanoid")
local kh = kChar:FindFirstChild("HumanoidRootPart")
or kChar:FindFirstChild("Torso")
or kChar.PrimaryPart
if kh and khu and khu.Health > 0 then
local dd = (kh.Position - myHrp.Position).Magnitude
if dd < bestD then
bestD = dd
end
end
end
if bestD <= rangeVal then
newCol = getInRangeColor()
end
end
end
ap.RangeColor = newCol
end)
end)
table.insert(Crown.Connections, colorConn)
local hrRing = nil
local hrRingCurR = nil
local hrRingLastCol = nil
local HR_RING_DASHES = 48
local HR_RING_DASH_FRAC = 0.55
local HR_RING_W = 0.16
local HR_RING_GLOW_W = 0.55
local HR_RING_GLOW_T = 0.8
local HR_RING_Y = -3
local hrRingAtt, hrRingBeams, hrRingLayoutR, hrRingHrp = nil, nil, nil, nil
local function hrRingLayout(R)
local cell = math.pi * 2 / HR_RING_DASHES
local arc = cell * HR_RING_DASH_FRAC
for i = 1, HR_RING_DASHES do
local th = (i - 1) * cell + (cell - arc) / 2
hrRingAtt[2 * i - 1].Position = Vector3.new(math.sin(th) * R, HR_RING_Y, math.cos(th) * R)
hrRingAtt[2 * i].Position = Vector3.new(math.sin(th + arc) * R, HR_RING_Y, math.cos(th + arc) * R)
end
hrRingLayoutR = R
end
local hrRingScanAcc, hrRingBestD = 0, nil
local hrParryFlashT, hrParryFlashOK = nil, false
pcall(function()
local pr = parryResultRemote
if not (pr and pr.Parent) then
pcall(function()
local rem = ReplicatedStorage:FindFirstChild("Remotes")
local it = rem and rem:FindFirstChild("Items")
local dg = it and (it:FindFirstChild("Parrying Dagger") or it:FindFirstChild("ParryingDagger"))
pr = dg and dg:FindFirstChild("parryResult") or nil
end)
end
if pr and pr.Parent and pr:IsA("RemoteEvent") then
local pConn = pr.OnClientEvent:Connect(function(success, cd, permanent, cleared, targetChar)
if targetChar and targetChar ~= LocalPlayer.Character then
return
end
if cleared == true or permanent == true then
return
end
if success == nil then
return
end
hrParryFlashT = os.clock()
hrParryFlashOK = (success == true)
end)
table.insert(Crown.Connections, pConn)
end
end)

local hrRingConn
hrRingConn = RunService.Heartbeat:Connect(function(dt)
if Crown._Unloaded then
if hrRingConn then
hrRingConn:Disconnect()
end
return
end
pcall(function()
local myChar = LocalPlayer and LocalPlayer.Character
local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
local on = Crown.Settings["Auto Parry_Enabled"] == true
if not on or not myHrp then
if hrRing and hrRing.Parent then
hrRing:Destroy()
end
hrRing = nil
Crown.HRParryRing = nil
hrRingCurR = nil
hrRingAtt, hrRingBeams, hrRingLayoutR, hrRingHrp = nil, nil, nil, nil
return
end
if not hrRing or not hrRing.Parent or hrRingHrp ~= myHrp or not hrRingAtt then
if hrRing then
pcall(function()
hrRing:Destroy()
end)
end
hrRing = Instance.new("Folder")
hrRing.Name = "HR_ParryRadiusRing"
hrRing.Parent = workspace
local attList = {}
hrRingAtt, hrRingBeams = attList, {}
local function bikinBeam(a0, a1, lebar, trans)
local bm = Instance.new("Beam")
bm.Attachment0 = a0
bm.Attachment1 = a1
bm.Color = ColorSequence.new(Color3.new(0, 1, 1))
bm.LightEmission = 1
bm.LightInfluence = 0
bm.FaceCamera = true
bm.Segments = 1
bm.Width0 = lebar
bm.Width1 = lebar
bm.Transparency = NumberSequence.new(trans)
bm.Parent = hrRing
hrRingBeams[#hrRingBeams + 1] = bm
end
for i = 1, HR_RING_DASHES do
local a0 = Instance.new("Attachment")
a0.Name = "HR_RingA" .. i
a0.Parent = myHrp
local a1 = Instance.new("Attachment")
a1.Name = "HR_RingB" .. i
a1.Parent = myHrp
attList[2 * i - 1] = a0
attList[2 * i] = a1
if HR_RING_GLOW_T < 1 then
bikinBeam(a0, a1, HR_RING_GLOW_W, HR_RING_GLOW_T)
end
bikinBeam(a0, a1, HR_RING_W, 0.05)
end
hrRing.Destroying:Connect(function()
for _, at in ipairs(attList) do
pcall(function()
at:Destroy()
end)
end
end)
hrRingHrp = myHrp
hrRingCurR = nil
hrRingLastCol = nil
hrRingLayoutR = nil
pcall(function()
print("[RICK v53] ring parry nempel HRP (ikut gerak persis kayak segitiga killer)")
end)
end
Crown.HRParryRing = hrRing
local r = math.clamp(tonumber(Crown.Settings["Auto Parry_Parry Radius"]) or 12, 5, 12)
hrRingScanAcc = hrRingScanAcc + dt
if hrRingScanAcc >= 0.1 or hrRingBestD == nil then
hrRingScanAcc = 0
local bestD = math.huge
for _, kChar in ipairs(getCachedKillers()) do
local khu = kChar:FindFirstChildOfClass("Humanoid")
local kh = kChar:FindFirstChild("HumanoidRootPart")
or kChar:FindFirstChild("Torso")
or kChar.PrimaryPart
if kh and khu and khu.Health > 0 then
local dd = (kh.Position - myHrp.Position).Magnitude
if dd < bestD then
bestD = dd
end
end
end
hrRingBestD = bestD
end
local col = getRadiusColor()
if hrRingBestD ~= nil and hrRingBestD <= r then
col = getInRangeColor()
end
if hrParryFlashT and os.clock() - hrParryFlashT < 0.45 then
col = hrParryFlashOK and Color3.fromRGB(60, 255, 110) or Color3.fromRGB(255, 150, 40)
end
if hrRingCurR == nil or math.abs(r - hrRingCurR) > 0.05 then
hrRingCurR = (hrRingCurR and hrRingCurR + (r - hrRingCurR) * math.clamp(dt * 12, 0, 1)) or r
else
hrRingCurR = r
end
if hrRingLayoutR == nil or math.abs(hrRingCurR - hrRingLayoutR) > 0.02 then
hrRingLayout(hrRingCurR)
end
if hrRingLastCol ~= col then
local cs = ColorSequence.new(col)
for i = 1, #hrRingBeams do
hrRingBeams[i].Color = cs
end
hrRingLastCol = col
end
end)
end)
table.insert(Crown.Connections, hrRingConn)
end
