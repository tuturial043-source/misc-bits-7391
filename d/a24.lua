-- RICK module: InitBanner (auto-split)
local E = ...
local Crown = E.Crown
local KILLER_DEFS = E.KILLER_DEFS
local LocalPlayer = E.LocalPlayer
local Palette = E.Palette
local Players = E.Players
local RunService = E.RunService
local ScreenGui = E.ScreenGui
local bindSkin = E.bindSkin
local getKillerArchetype = E.getKillerArchetype
local isKiller = E.isKiller
local setOpt = E.setOpt
return function()
local bannerFrame = Instance.new("Frame")
bannerFrame.Name = "Crown_StatusBanner"
bannerFrame.Size = UDim2.new(0, 0, 0, 28)
bannerFrame.AutomaticSize = Enum.AutomaticSize.X
bannerFrame.Position = UDim2.new(0.5, 0, 0, 10)
bannerFrame.AnchorPoint = Vector2.new(0.5, 0)
bannerFrame.BackgroundColor3 = Palette.WindowBg
bannerFrame.BackgroundTransparency = 0.10
bannerFrame.BorderSizePixel = 0
bannerFrame.ZIndex = 15
bannerFrame.Parent = ScreenGui
bindSkin(bannerFrame, "BackgroundColor3", "WindowBg")
local corner = Instance.new("UICorner", bannerFrame)
corner.CornerRadius = UDim.new(0, 4)
local stroke = Instance.new("UIStroke", bannerFrame)
stroke.Color = Palette.Border
stroke.Thickness = 1
stroke.Transparency = 0.2
bindSkin(stroke, "Color", "Border")
local pad = Instance.new("UIPadding", bannerFrame)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.PaddingTop = UDim.new(0, 4)
pad.PaddingBottom = UDim.new(0, 4)
local layout = Instance.new("UIListLayout", bannerFrame)
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)
local function createSeparator(order)
local sep = Instance.new("Frame", bannerFrame)
sep.Name = "Sep_" .. tostring(order)
sep.Size = UDim2.new(0, 1, 0, 14)
sep.BackgroundColor3 = Palette.Divider
sep.BorderSizePixel = 0
sep.LayoutOrder = order
bindSkin(sep, "BackgroundColor3", "Divider")
return sep
end
local brandLbl = Instance.new("TextLabel", bannerFrame)
brandLbl.Name = "Brand"
brandLbl.Size = UDim2.new(0, 0, 1, 0)
brandLbl.AutomaticSize = Enum.AutomaticSize.X
brandLbl.BackgroundTransparency = 1
brandLbl.Font = Enum.Font.GothamBold
brandLbl.Text = "HR"
brandLbl.TextColor3 = Palette.Accent
brandLbl.TextSize = 10.5
brandLbl.LayoutOrder = 1
bindSkin(brandLbl, "TextColor3", "Accent")
local sep1 = createSeparator(2)
local mapLbl = Instance.new("TextLabel", bannerFrame)
mapLbl.Name = "MapLabel"
mapLbl.Size = UDim2.new(0, 0, 1, 0)
mapLbl.AutomaticSize = Enum.AutomaticSize.X
mapLbl.BackgroundTransparency = 1
mapLbl.Font = Enum.Font.GothamMedium
mapLbl.RichText = true
mapLbl.Text = '<font color="#808088">MAP</font> <font color="#FFFFFF">LOBBY</font>'
mapLbl.TextSize = 10.5
mapLbl.LayoutOrder = 3
local sep2 = createSeparator(4)
local killerLbl = Instance.new("TextLabel", bannerFrame)
killerLbl.Name = "KillerLabel"
killerLbl.Size = UDim2.new(0, 0, 1, 0)
killerLbl.AutomaticSize = Enum.AutomaticSize.X
killerLbl.BackgroundTransparency = 1
killerLbl.Font = Enum.Font.GothamMedium
killerLbl.RichText = true
killerLbl.Text = '<font color="#808088">KILLER</font> <font color="#FFFFFF">NONE</font>'
killerLbl.TextSize = 10.5
killerLbl.LayoutOrder = 5
local sep3 = createSeparator(6)
local abilityContainer = Instance.new("Frame", bannerFrame)
abilityContainer.Name = "Abilities"
abilityContainer.Size = UDim2.new(0, 0, 1, 0)
abilityContainer.AutomaticSize = Enum.AutomaticSize.X
abilityContainer.BackgroundTransparency = 1
abilityContainer.LayoutOrder = 7
local aLayout = Instance.new("UIListLayout", abilityContainer)
aLayout.FillDirection = Enum.FillDirection.Horizontal
aLayout.VerticalAlignment = Enum.VerticalAlignment.Center
aLayout.SortOrder = Enum.SortOrder.LayoutOrder
aLayout.Padding = UDim.new(0, 5)
local sep4 = createSeparator(8)
local statsLbl = Instance.new("TextLabel", bannerFrame)
statsLbl.Name = "StatsLabel"
statsLbl.Size = UDim2.new(0, 0, 1, 0)
statsLbl.AutomaticSize = Enum.AutomaticSize.X
statsLbl.BackgroundTransparency = 1
statsLbl.Font = Enum.Font.GothamMedium
statsLbl.RichText = true
statsLbl.Text =
'<font color="#808088">FPS</font> <font color="#FFFFFF">60</font>  <font color="#808088">PING</font> <font color="#FFFFFF">50ms</font>'
statsLbl.TextSize = 10.5
statsLbl.LayoutOrder = 9
Crown.SaveHudPos("UI_Pos_StatusBanner", bannerFrame, UDim2.new(0.5, 0, 0, 10))
Crown.DragHud(bannerFrame, nil, { PosKey = "UI_Pos_StatusBanner" })
local cachedMapTitleLbl = nil
local lastMapTitleLookup = 0
local cachedMapName = "Lobby / Voting"
local cachedMapObj = nil
local lastMapDetectTick = 0
local function getMapTitleText()
if cachedMapTitleLbl and cachedMapTitleLbl.Parent then
return cachedMapTitleLbl.Text
end
local now = os.clock()
if now - lastMapTitleLookup < 1.0 then
return nil
end
lastMapTitleLookup = now
local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
local darkness = pg and pg:FindFirstChild("Darkness")
local frame = darkness and darkness:FindFirstChild("Frame")
local mapInfo = frame and frame:FindFirstChild("MapInfo")
local title = mapInfo and mapInfo:FindFirstChild("MapTitle")
if title then
cachedMapTitleLbl = title
return title.Text
end
return nil
end
local function detectMapName(now)
local text = getMapTitleText()
if text and text ~= "" and text:upper() ~= "NOSTROMO" then
cachedMapName = text
lastMapDetectTick = now
return text
end
local map = workspace:FindFirstChild("Map")
if map ~= cachedMapObj or (now - lastMapDetectTick) >= 2.0 then
cachedMapObj = map
lastMapDetectTick = now
if map then
if map:FindFirstChild("HooksMeat", true) then
cachedMapName = "Bloodbath Club"
elseif map:FindFirstChild("Rooftop", true) then
cachedMapName = "Mercy Hospital"
else
local cur = map:FindFirstChildOfClass("Model") or map:FindFirstChildOfClass("Folder")
cachedMapName = cur and cur.Name or "Lobby / Voting"
end
else
cachedMapName = "Lobby / Voting"
end
end
return cachedMapName
end
local lastStatUpdate = 0
local fpsCount = 60
local fpsFrameCount = 0
local fpsLastTime = os.clock()
local cachedPills = {}
local usedPills = {}
local lastMapMarkup = nil
local lastKillerMarkup = nil
local lastStatsMarkup = nil
local lastBannerKillerName = "None"
local lastBannerKillerScanTick = 0
local lastBannerKillerChar = nil
local lastBannerKillerRef = nil
local StatsService = game:GetService("Stats")
local cachedPingItem = nil
local lastPingLookup = 0
local function getOrCreatePill(id, text)
local pill = cachedPills[id]
if not pill or not pill.frame or not pill.frame.Parent then
local frame = Instance.new("Frame", abilityContainer)
frame.Name = "Pill_" .. id
frame.Size = UDim2.new(0, 0, 0, 18)
frame.AutomaticSize = Enum.AutomaticSize.X
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BorderSizePixel = 0
local pCorner = Instance.new("UICorner", frame)
pCorner.CornerRadius = UDim.new(0, 3)
local pStroke = Instance.new("UIStroke", frame)
pStroke.Color = Color3.fromRGB(42, 42, 50)
pStroke.Thickness = 0.8
local pPad = Instance.new("UIPadding", frame)
pPad.PaddingLeft = UDim.new(0, 6)
pPad.PaddingRight = UDim.new(0, 6)
pPad.PaddingTop = UDim.new(0, 2)
pPad.PaddingBottom = UDim.new(0, 2)
local lbl = Instance.new("TextLabel", frame)
lbl.Name = "Text"
lbl.Size = UDim2.new(0, 0, 1, 0)
lbl.AutomaticSize = Enum.AutomaticSize.X
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 9.5
lbl.TextColor3 = Color3.fromRGB(240, 240, 245)
pill = { frame = frame, label = lbl, stroke = pStroke, lastText = nil, lastVisualState = nil }
cachedPills[id] = pill
end
if pill.lastText ~= text then
pill.lastText = text
pill.label.Text = text
end
if not pill.frame.Visible then
pill.frame.Visible = true
end
return pill
end
local function resolveKillerDisplayName(arch)
if not arch or arch == "None" or arch == "Killer" then
return nil
end
local kDefs = Crown.KillerDefs or KILLER_DEFS
local dDef = kDefs and kDefs[arch]
if not dDef and kDefs then
local lowArch = string.lower(tostring(arch))
for k, v in pairs(kDefs) do
if string.lower(k) == lowArch then
dDef = v
break
end
end
end
return (dDef and dDef.name) or tostring(arch)
end
local bannerUpdateConn
bannerUpdateConn = RunService.RenderStepped:Connect(function()
local isEnabled = false -- Status Banner dihapus dari UI; tetap mati walau config lama menyimpan true
if not isEnabled then
bannerFrame.Visible = false
bannerUpdateConn:Disconnect()
return
end
if not bannerFrame.Visible then
bannerFrame.Visible = true
end
local now = os.clock()
fpsFrameCount = fpsFrameCount + 1
if now - fpsLastTime >= 0.5 then
fpsCount = math.floor(fpsFrameCount / (now - fpsLastTime))
fpsFrameCount = 0
fpsLastTime = now
end
local showMap = Crown.Settings["Status Banner_Show Map"] ~= false
if mapLbl.Visible ~= showMap then
mapLbl.Visible = showMap
sep1.Visible = showMap
end
if showMap then
local mapStr = detectMapName(now)
if mapStr ~= lastMapMarkup then
lastMapMarkup = mapStr
mapLbl.Text = string.format('<font color="#808088">MAP</font> <font color="#FFFFFF">%s</font>', mapStr)
end
end
local showKiller = Crown.Settings["Status Banner_Show Killer"] ~= false
if killerLbl.Visible ~= showKiller then
killerLbl.Visible = showKiller
sep2.Visible = showKiller
end
local activeKiller = Crown.ActiveKillerData
if showKiller then
local akChar = activeKiller and activeKiller.character or nil
if
activeKiller ~= lastBannerKillerRef
or akChar ~= lastBannerKillerChar
or (now - lastBannerKillerScanTick) >= 0.75
then
lastBannerKillerRef = activeKiller
lastBannerKillerChar = akChar
lastBannerKillerScanTick = now
local kName = nil
if akChar then
local dynArch = getKillerArchetype(akChar)
kName = resolveKillerDisplayName(dynArch)
end
if not kName or kName == "None" or kName == "Killer" or kName == "The Killer" then
if
activeKiller
and activeKiller.name
and activeKiller.name ~= "The Killer"
and activeKiller.name ~= "Killer"
then
kName = activeKiller.name
else
for _, p in ipairs(Players:GetPlayers()) do
if isKiller(p) then
local c = p.Character or (workspace and workspace:FindFirstChild(p.Name))
local arch = (c and getKillerArchetype(c)) or p:GetAttribute("SelectedKiller")
local resolved = resolveKillerDisplayName(arch)
if resolved then
kName = resolved
break
end
end
end
end
end
lastBannerKillerName = kName or (activeKiller and activeKiller.name) or "None"
end
if lastBannerKillerName ~= lastKillerMarkup then
lastKillerMarkup = lastBannerKillerName
killerLbl.Text = string.format(
'<font color="#808088">KILLER</font> <font color="#FFFFFF">%s</font>',
string.upper(lastBannerKillerName)
)
end
end
local showAbils = Crown.Settings["Status Banner_Show Ability Cooldowns"] ~= false
if abilityContainer.Visible ~= showAbils then
abilityContainer.Visible = showAbils
sep3.Visible = showAbils
end
if showAbils and activeKiller and activeKiller.abilities then
for k in pairs(usedPills) do
usedPills[k] = nil
end
for abId, ab in pairs(activeKiller.abilities) do
usedPills[abId] = true
local state = ab.state or "READY"
local pillText
local visState = 0
if state == "ACTIVE" then
visState = 2
local rem = math.max(0, (ab.activeEnd or 0) - now)
pillText = string.format("%s: ACTIVE (%.1fs)", ab._upperName or string.upper(ab.name or abId), rem)
elseif state == "FATIGUE" then
local rem = math.max(0, (ab.fatigueEnd or 0) - now)
pillText = string.format("%s: FATIGUE (%.1fs)", ab._upperName or string.upper(ab.name or abId), rem)
elseif state == "COOLDOWN" then
local rem = math.max(0, (ab.cdEnd or 0) - now)
local uName = ab._upperName
if not uName then
uName = string.upper(ab.name or abId)
ab._upperName = uName
end
if ab.maxCharges and ab.maxCharges > 1 then
pillText = string.format("%s: %d/%d (%.1fs)", uName, ab.currentCharges or 0, ab.maxCharges, rem)
else
pillText = string.format("%s: %.1fs", uName, rem)
end
else
visState = 1
local uName = ab._upperName
if not uName then
uName = string.upper(ab.name or abId)
ab._upperName = uName
end
if ab.maxCharges and ab.maxCharges > 1 then
pillText =
string.format("%s: %d/%d READY", uName, ab.currentCharges or ab.maxCharges, ab.maxCharges)
else
pillText = uName .. ": READY"
end
end
if not ab._upperName then
ab._upperName = string.upper(ab.name or abId)
end
local pill = getOrCreatePill(abId, pillText)
if pill.lastVisualState ~= visState then
pill.lastVisualState = visState
if visState == 1 then
pill.frame.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
pill.stroke.Color = Color3.fromRGB(60, 60, 72)
pill.label.TextColor3 = Color3.fromRGB(255, 255, 255)
elseif visState == 2 then
pill.frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
pill.stroke.Color = Color3.fromRGB(120, 120, 140)
pill.label.TextColor3 = Color3.fromRGB(255, 255, 255)
else
pill.frame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
pill.stroke.Color = Color3.fromRGB(34, 34, 40)
pill.label.TextColor3 = Color3.fromRGB(160, 160, 170)
end
end
end
for pId, pData in pairs(cachedPills) do
if not usedPills[pId] and pData.frame.Visible then
pData.frame.Visible = false
end
end
else
for _, pData in pairs(cachedPills) do
if pData.frame.Visible then
pData.frame.Visible = false
end
end
end
local showStats = Crown.Settings["Status Banner_Show Performance Stats"] ~= false
if statsLbl.Visible ~= showStats then
statsLbl.Visible = showStats
sep4.Visible = showStats
end
if showStats and now - lastStatUpdate >= 0.25 then
lastStatUpdate = now
local pingVal = 50
if (not cachedPingItem or not cachedPingItem.Parent) and (now - lastPingLookup >= 2.0) then
lastPingLookup = now
local net = StatsService and StatsService:FindFirstChild("Network")
local serverStatsItem = net and net:FindFirstChild("ServerStatsItem")
cachedPingItem = serverStatsItem and serverStatsItem:FindFirstChild("Data Ping")
end
if cachedPingItem then
pingVal = math.floor(cachedPingItem:GetValue())
end
local statsMarkup = string.format(
'<font color="#808088">FPS</font> <font color="#FFFFFF">%d</font>  <font color="#808088">PING</font> <font color="#FFFFFF">%dms</font>',
fpsCount,
pingVal
)
if statsMarkup ~= lastStatsMarkup then
lastStatsMarkup = statsMarkup
statsLbl.Text = statsMarkup
end
end
end)
table.insert(Crown.Connections, bannerUpdateConn)
function Crown.ToggleStatusBanner(state)
setOpt("Status Banner_Enabled", state)
bannerFrame.Visible = state
end
end
