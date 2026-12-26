-- RICK module: InitOverlayEngine (auto-split)
local E = ...
local Camera = E.Camera or workspace.CurrentCamera
local ConfigManager = E.ConfigManager
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local MainFrame = E.MainFrame
local Palette = E.Palette
local Players = E.Players
local RunService = E.RunService
local ScreenGui = E.ScreenGui
local anim = E.anim
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
local isSurvivor = E.isSurvivor
local toastMsg = E.toastMsg
pcall(function() workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera or Camera end) end)
return function()
local OverlaysContainer = Instance.new("Folder")
OverlaysContainer.Name = "CrownOverlays"
OverlaysContainer.Parent = ScreenGui
Crown.OverlaysContainer = OverlaysContainer
local function makeDraggable(frame, extraHandle, posKey)
Crown.DragHud(frame, extraHandle, { PosKey = posKey })
end
local function makePanel(name, size, pos)
local card = nil
pcall(function()
card = Instance.new("CanvasGroup")
card.GroupTransparency = 1
end)
if not card then
card = Instance.new("Frame")
end
card.Name = name
card.Size = size
card.Position = pos
card.BackgroundColor3 = Crown.OverlayTheme.Card
card.BackgroundTransparency = Crown.OverlayTheme.CardAlpha
card.BorderSizePixel = 0
card.ZIndex = 5
card.Visible = false
card.Parent = OverlaysContainer
local corner = Instance.new("UICorner", card)
corner.CornerRadius = UDim.new(0, Crown.OverlayTheme.Radius)
local stroke = Instance.new("UIStroke", card)
stroke.Color = Crown.OverlayTheme.Stroke
stroke.Transparency = Crown.OverlayTheme.StrokeAlpha
stroke.Thickness = 1
Crown.OverlayThemeApply(card)
return card
end
local function fadeCard(card, show)
if show then
card.Visible = true
pcall(function()
anim(card, { GroupTransparency = 0 }, 0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end)
else
pcall(function()
local tw = anim(card, { GroupTransparency = 1 }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
tw.Completed:Connect(function()
if card.GroupTransparency >= 0.95 then
card.Visible = false
end
end)
end)
if not pcall(function()
return card.GroupTransparency
end) then
card.Visible = false
end
end
end
local function formatKeyName(keyName)
if not keyName or keyName == "" or keyName == "None" or keyName == "Unknown" then
return "None"
end
local map = {
RightShift = "R-Shift",
LeftShift = "L-Shift",
RightControl = "R-Ctrl",
LeftControl = "L-Ctrl",
RightAlt = "R-Alt",
LeftAlt = "L-Alt",
Return = "Enter",
Escape = "Esc",
Backquote = "~",
CapsLock = "Caps",
Backspace = "Bksp",
Delete = "Del",
Insert = "Ins",
PageUp = "PgUp",
PageDown = "PgDn",
}
return map[keyName] or keyName
end
local specCard = makePanel("SpectatorOverlay", UDim2.new(0, 224, 0, 44), UDim2.new(1, -250, 0, 60))
local specHeader = Instance.new("Frame", specCard)
specHeader.Name = "Header"
specHeader.Size = UDim2.new(1, 0, 0, 30)
specHeader.BackgroundTransparency = 1
local specTitle = Instance.new("TextLabel", specHeader)
specTitle.Size = UDim2.new(1, -24, 1, 0)
specTitle.Position = UDim2.new(0, 12, 0, 0)
specTitle.BackgroundTransparency = 1
specTitle.Font = Enum.Font.GothamBold
specTitle.Text = "SPECTATORS"
specTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
specTitle.TextSize = 12
specTitle.TextXAlignment = Enum.TextXAlignment.Left
local specDivider = Instance.new("Frame", specCard)
specDivider.Name = "Divider"
specDivider.Size = UDim2.new(1, -24, 0, 1)
specDivider.Position = UDim2.new(0, 12, 0, 30)
specDivider.BackgroundColor3 = Crown.OverlayTheme.Accent
specDivider.BackgroundTransparency = 0.7
specDivider.BorderSizePixel = 0
local specList = Instance.new("Frame", specCard)
specList.Name = "List"
specList.Size = UDim2.new(1, -24, 0, 0)
specList.Position = UDim2.new(0, 12, 0, 38)
specList.BackgroundTransparency = 1
local specLayout = Instance.new("UIListLayout", specList)
specLayout.Padding = UDim.new(0, 4)
specLayout.SortOrder = Enum.SortOrder.LayoutOrder
local emptySpecLabel = Instance.new("TextLabel", specList)
emptySpecLabel.Name = "EmptyLabel"
emptySpecLabel.Size = UDim2.new(1, 0, 0, 24)
emptySpecLabel.BackgroundTransparency = 1
emptySpecLabel.Font = Enum.Font.GothamMedium
emptySpecLabel.Text = "None"
emptySpecLabel.TextColor3 = Crown.OverlayTheme.Sub
emptySpecLabel.TextTransparency = 0.5
emptySpecLabel.TextSize = 13
emptySpecLabel.TextXAlignment = Enum.TextXAlignment.Left
emptySpecLabel.Visible = false
local specRows = {}
Crown.SaveHudPos("UI_Pos_SpectatorOverlay", specCard, UDim2.new(1, -250, 0, 60))
makeDraggable(specCard, specHeader, "UI_Pos_SpectatorOverlay")
local function updateSpectators()
local isEnabled = Crown.Settings["Spectator List Overlay_Enabled"] == true
if not isEnabled then
if specCard.Visible then
fadeCard(specCard, false)
end
return
end
local showWhenEmpty = isSettingActive("Spectator List Overlay", "Show When Empty")
local showHeader = isSettingActive("Spectator List Overlay", "Show Title Header")
specHeader.Visible = showHeader
specDivider.Visible = showHeader
specList.Position = showHeader and UDim2.new(0, 12, 0, 38) or UDim2.new(0, 12, 0, 12)
local spectators = {}
for _, p in ipairs(Players:GetPlayers()) do
if not isKiller(p) and not isSurvivor(p) then
table.insert(spectators, p)
end
end
if #spectators == 0 then
if showWhenEmpty then
emptySpecLabel.Visible = true
for _, rowData in ipairs(specRows) do
rowData.Row.Visible = false
end
local targetSize = showHeader and UDim2.new(0, 224, 0, 62) or UDim2.new(0, 224, 0, 44)
if specCard.Size ~= targetSize then
anim(specCard, { Size = targetSize }, 0.2, Enum.EasingStyle.Quad)
end
if not specCard.Visible or (specCard:IsA("CanvasGroup") and specCard.GroupTransparency > 0.05) then
fadeCard(specCard, true)
end
else
if specCard.Visible then
fadeCard(specCard, false)
end
end
else
emptySpecLabel.Visible = false
for idx, sp in ipairs(spectators) do
local rowData = specRows[idx]
if not rowData then
local row = Instance.new("Frame", specList)
row.Name = "SpecRow_" .. tostring(idx)
row.Size = UDim2.new(1, 0, 0, 24)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
local nameLbl = Instance.new("TextLabel", row)
nameLbl.Size = UDim2.new(1, -92, 1, 0)
nameLbl.Position = UDim2.new(0, 2, 0, 0)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamMedium
nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
nameLbl.TextSize = 13
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
local statusLbl = Instance.new("TextLabel", row)
statusLbl.Size = UDim2.new(0, 86, 1, 0)
statusLbl.Position = UDim2.new(1, -86, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.Text = "Watching"
statusLbl.TextColor3 = Crown.OverlayTheme.Sub
statusLbl.TextSize = 13
statusLbl.TextXAlignment = Enum.TextXAlignment.Right
rowData = { Row = row, Label = nameLbl, Status = statusLbl }
specRows[idx] = rowData
end
rowData.Row.Visible = true
if rowData.Label.Text ~= sp.DisplayName then
rowData.Label.Text = sp.DisplayName
end
end
for i = #spectators + 1, #specRows do
specRows[i].Row.Visible = false
end
local baseH = showHeader and 44 or 24
local targetSize = UDim2.new(0, 224, 0, baseH + (#spectators * 28))
if specCard.Size ~= targetSize then
anim(specCard, { Size = targetSize }, 0.2, Enum.EasingStyle.Quad)
end
if not specCard.Visible or (specCard:IsA("CanvasGroup") and specCard.GroupTransparency > 0.05) then
fadeCard(specCard, true)
end
end
end
local function createListOverlayCard(cardName, headerText, defaultPos, posKey, emptyText, widthPx)
local w = widthPx or 248
local card = makePanel(cardName, UDim2.new(0, w, 0, 44), defaultPos)
local hdr = Instance.new("Frame", card)
hdr.Name = "Header"
hdr.Size = UDim2.new(1, 0, 0, 30)
hdr.BackgroundTransparency = 1
local title = Instance.new("TextLabel", hdr)
title.Size = UDim2.new(1, -24, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = headerText
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
local divider = Instance.new("Frame", card)
divider.Name = "Divider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 30)
divider.BackgroundColor3 = Crown.OverlayTheme.Accent
divider.BackgroundTransparency = 0.7
divider.BorderSizePixel = 0
local listFrame = Instance.new("Frame", card)
listFrame.Name = "List"
listFrame.Size = UDim2.new(1, -24, 0, 0)
listFrame.Position = UDim2.new(0, 12, 0, 38)
listFrame.BackgroundTransparency = 1
local listLayout = Instance.new("UIListLayout", listFrame)
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
local emptyLbl = Instance.new("TextLabel", listFrame)
emptyLbl.Name = "EmptyLabel"
emptyLbl.Size = UDim2.new(1, 0, 0, 24)
emptyLbl.BackgroundTransparency = 1
emptyLbl.Font = Enum.Font.GothamMedium
emptyLbl.Text = emptyText
emptyLbl.TextColor3 = Crown.OverlayTheme.Sub
emptyLbl.TextTransparency = 0.5
emptyLbl.TextSize = 13
emptyLbl.TextXAlignment = Enum.TextXAlignment.Left
emptyLbl.Visible = false
Crown.SaveHudPos(posKey, card, defaultPos)
makeDraggable(card, hdr, posKey)
return {
Card = card,
Header = hdr,
Divider = divider,
List = listFrame,
EmptyLabel = emptyLbl,
Rows = {},
Width = w,
LastTargetSize = nil,
}
end
local function renderListOverlayCard(state, entries, showHeader, showWhenEmpty)
local card = state.Card
state.Header.Visible = showHeader
state.Divider.Visible = showHeader
state.List.Position = showHeader and UDim2.new(0, 12, 0, 38) or UDim2.new(0, 12, 0, 12)
if #entries == 0 then
if showWhenEmpty then
state.EmptyLabel.Visible = true
for _, rowData in ipairs(state.Rows) do
rowData.Row.Visible = false
end
local targetSize = showHeader and UDim2.new(0, state.Width, 0, 62) or UDim2.new(0, state.Width, 0, 44)
if state.LastTargetSize ~= targetSize then
state.LastTargetSize = targetSize
anim(card, { Size = targetSize }, 0.2, Enum.EasingStyle.Quad)
end
if not card.Visible or (card:IsA("CanvasGroup") and card.GroupTransparency > 0.05) then
fadeCard(card, true)
end
elseif card.Visible then
state.LastTargetSize = nil
fadeCard(card, false)
end
return
end
state.EmptyLabel.Visible = false
for idx, item in ipairs(entries) do
local rowData = state.Rows[idx]
if not rowData then
local row = Instance.new("Frame", state.List)
row.Name = "Row_" .. tostring(idx)
row.LayoutOrder = idx
row.Size = UDim2.new(1, 0, 0, 24)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
local dot = Instance.new("Frame", row)
dot.Name = "Dot"
dot.Size = UDim2.new(0, 6, 0, 6)
dot.Position = UDim2.new(0, 2, 0.5, -3)
dot.BackgroundColor3 = Palette.Accent
dot.BorderSizePixel = 0
local dotCorner = Instance.new("UICorner", dot)
dotCorner.CornerRadius = UDim.new(1, 0)
local nameLbl = Instance.new("TextLabel", row)
nameLbl.Size = UDim2.new(1, -110, 1, 0)
nameLbl.Position = UDim2.new(0, 14, 0, 0)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamMedium
nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
nameLbl.TextTransparency = 0
nameLbl.TextSize = 13
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
local badgeLbl = Instance.new("TextLabel", row)
badgeLbl.Size = UDim2.new(0, 104, 1, 0)
badgeLbl.Position = UDim2.new(1, -104, 0, 0)
badgeLbl.BackgroundTransparency = 1
badgeLbl.Font = Enum.Font.GothamMedium
badgeLbl.TextColor3 = Crown.OverlayTheme.Sub
badgeLbl.TextSize = 12
badgeLbl.TextXAlignment = Enum.TextXAlignment.Right
badgeLbl.TextTruncate = Enum.TextTruncate.AtEnd
rowData = { Row = row, Dot = dot, NameLabel = nameLbl, BadgeLabel = badgeLbl, LastTrans = nil }
state.Rows[idx] = rowData
end
rowData.Row.Visible = true
local useDot = (item.ShowDot == true)
if rowData.Dot.Visible ~= useDot then
rowData.Dot.Visible = useDot
end
local nameX = useDot and 14 or 2
local badgeText = item.BadgeText or ""
local badgeW = (badgeText ~= "") and 104 or 0
local targetNamePos = UDim2.new(0, nameX, 0, 0)
local targetNameSize = UDim2.new(1, -(nameX + (badgeW > 0 and (badgeW + 4) or 2)), 1, 0)
if rowData.NameLabel.Position ~= targetNamePos then
rowData.NameLabel.Position = targetNamePos
end
if rowData.NameLabel.Size ~= targetNameSize then
rowData.NameLabel.Size = targetNameSize
end
local dotCol = item.DotColor or Palette.Accent
if rowData.Dot.BackgroundColor3 ~= dotCol then
rowData.Dot.BackgroundColor3 = dotCol
end
if rowData.NameLabel.Text ~= item.Name then
rowData.NameLabel.Text = item.Name
end
local nameCol = item.NameColor or Color3.fromRGB(255, 255, 255)
if rowData.NameLabel.TextColor3 ~= nameCol then
rowData.NameLabel.TextColor3 = nameCol
end
if rowData.BadgeLabel.Text ~= badgeText then
rowData.BadgeLabel.Text = badgeText
end
local badgeCol = item.BadgeColor or Crown.OverlayTheme.Sub
if rowData.BadgeLabel.TextColor3 ~= badgeCol then
rowData.BadgeLabel.TextColor3 = badgeCol
end
local targetTrans = item.NameTrans or 0.0
if rowData.LastTrans ~= targetTrans then
rowData.LastTrans = targetTrans
anim(rowData.NameLabel, { TextTransparency = targetTrans }, 0.16, Enum.EasingStyle.Quad)
end
end
for i = #entries + 1, #state.Rows do
state.Rows[i].Row.Visible = false
state.Rows[i].LastTrans = nil
end
local baseH = showHeader and 44 or 24
local targetSize = UDim2.new(0, state.Width, 0, baseH + (#entries * 28))
if state.LastTargetSize ~= targetSize then
state.LastTargetSize = targetSize
anim(card, { Size = targetSize }, 0.2, Enum.EasingStyle.Quad)
end
if not card.Visible or (card:IsA("CanvasGroup") and card.GroupTransparency > 0.05) then
fadeCard(card, true)
end
end
local hotkeyState = createListOverlayCard(
"HotkeyOverlay",
"KEYBINDS",
UDim2.new(1, -268, 0, 160),
"UI_Pos_HotkeyOverlay",
"No Keybinds",
248
)
local IGNORED_FEATURE_NAMES = {
["Keybinds Overlay"] = true,
["Hotkey Overlay"] = true,
["Notifications"] = true,
["Mobile Keybinds"] = true,
["ESP Text Font"] = true,
["Master Switch"] = true,
}
local VISUAL_CARD_LOOKUP = {}
local pooledHkEntries = {}
local pooledEfEntries = {}
local pooledSeenNames = {}
local function updateHotkeys()
local kbOverlayOn = (Crown.Settings["Keybinds Overlay_Enabled"] == true)
or (Crown.Settings["Hotkey Overlay_Enabled"] == true)
local isParryHk = (
Crown.Settings["Auto Parry_Enabled"] == true
and isSettingActive("Auto Parry", "Parry Cooldown Overlay") == true
and tonumber(Crown.Settings["Auto Parry_Overlay Type"]) == 2
)
local isFlowHk = (
Crown.Settings["Flowstate_Enabled"] == true
and Crown.FlowstateLiveStatus ~= nil
and isSettingActive("Flowstate", "Cooldown Overlay") == true
and tonumber(Crown.Settings["Flowstate_Overlay Type"]) == 2
)
if not (kbOverlayOn or isParryHk or isFlowHk) then
if hotkeyState.Card.Visible then
hotkeyState.LastTargetSize = nil
fadeCard(hotkeyState.Card, false)
end
return
end
local showUnbound = (Crown.Settings["Keybinds Overlay_Show Unbound / Inactive"] == true)
or (Crown.Settings["Hotkey Overlay_Show Unbound / Inactive"] == true)
local showHeader = (Crown.Settings["Keybinds Overlay_Show Title Header"] ~= false)
and (Crown.Settings["Hotkey Overlay_Show Title Header"] ~= false)
local highlightAct = Crown.Settings["Keybinds Overlay_Highlight Active State"] ~= false
local includeMenu = Crown.Settings["Keybinds Overlay_Include Menu Key"] ~= false
table.clear(pooledHkEntries)
local entries = pooledHkEntries
if kbOverlayOn and includeMenu then
local menuKeyRaw = (Crown.MenuToggleKey and Crown.MenuToggleKey ~= Enum.KeyCode.Unknown)
and Crown.MenuToggleKey.Name
or (Crown.Settings["Menu_ToggleKey"] or "K")
local menuVis = MainFrame and MainFrame.Visible or false
table.insert(
entries,
{
Name = "Menu",
BadgeText = formatKeyName(menuKeyRaw),
BadgeColor = Color3.fromRGB(150, 150, 156),
NameColor = Color3.fromRGB(245, 245, 250),
NameTrans = menuVis and 0.0 or 0.58,
ShowDot = highlightAct,
DotColor = menuVis and Palette.Accent or Color3.fromRGB(70, 70, 76),
}
)
end
for _, bind in ipairs(Crown.RegisteredKeybinds or {}) do
local rawKey = (bind.Key and bind.Key ~= Enum.KeyCode.Unknown) and bind.Key.Name or "None"
local cleanKey = formatKeyName(rawKey)
if bind.MobPinned then
cleanKey = (cleanKey ~= "None") and (cleanKey .. "|M") or "MOB"
end
local bName = bind.DisplayName or bind.Name
local isAct = false
if bind.GetActive then
isAct = (bind.GetActive() == true)
else
isAct = (Crown.Settings[bind.Name .. "_Enabled"] == true)
or (Crown.Settings[bind.Name] == true)
or (bind.DisplayName and Crown.Settings[bind.DisplayName] == true)
end
local isParryEntry = (bName == "Auto Parry")
local isFlowEntry = (bName == "Flowstate")
if isParryEntry and isParryHk then
local stText = Crown.ParryLiveStatus or "READY"
local stColor = Crown.ParryLiveColor or Color3.fromRGB(255, 255, 255)
local badge = (cleanKey ~= "None") and (cleanKey .. " [" .. tostring(stText) .. "]")
or ("[" .. tostring(stText) .. "]")
table.insert(
entries,
{
Name = Crown.WName(bName),
BadgeText = badge,
BadgeColor = Color3.fromRGB(255, 255, 255),
NameColor = Color3.fromRGB(255, 255, 255),
NameTrans = 0.0,
ShowDot = highlightAct,
DotColor = Palette.Accent,
}
)
elseif isFlowEntry and isFlowHk then
local stText = Crown.FlowstateLiveStatus or "READY"
local stColor = Crown.FlowstateLiveColor or Color3.fromRGB(255, 255, 255)
local badge = (cleanKey ~= "None") and (cleanKey .. " [" .. tostring(stText) .. "]")
or ("[" .. tostring(stText) .. "]")
table.insert(
entries,
{
Name = Crown.WName(bName),
BadgeText = badge,
BadgeColor = Color3.fromRGB(255, 255, 255),
NameColor = Color3.fromRGB(255, 255, 255),
NameTrans = 0.0,
ShowDot = highlightAct,
DotColor = Palette.Accent,
}
)
elseif kbOverlayOn then
if cleanKey ~= "None" or showUnbound then
table.insert(
entries,
{
Name = Crown.WName(bName),
BadgeText = cleanKey,
BadgeColor = isAct and Palette.Accent:Lerp(Color3.fromRGB(215, 215, 220), 0.35)
or Color3.fromRGB(136, 136, 142),
NameColor = (isAct and highlightAct) and Palette.Accent or Color3.fromRGB(245, 245, 250),
NameTrans = isAct and 0.0 or 0.62,
ShowDot = highlightAct,
DotColor = isAct and Palette.Accent or Color3.fromRGB(68, 68, 74),
}
)
end
end
end
renderListOverlayCard(hotkeyState, entries, showHeader, showUnbound)
end
function Crown.SyncFeatureOverlays()
pcall(updateHotkeys)
end
local lastRole = nil
local function checkRoleAutoSwitch()
if not ConfigManager.AutoRoleSwitch then
return
end
if not LocalPlayer then
return
end
local role = nil
if isKiller(LocalPlayer) then
role = "Killer"
elseif isSurvivor(LocalPlayer) then
role = "Survivor"
end
if role and role ~= lastRole then
lastRole = role
local targetConfig = (role == "Killer") and ConfigManager.KillerConfig or ConfigManager.SurvivorConfig
if targetConfig and targetConfig ~= "" and targetConfig ~= ConfigManager.Active then
if ConfigManager.Configs[targetConfig] then
ConfigManager.ApplyConfig(targetConfig)
toastMsg(
"Roles Config",
"Auto-loaded " .. role .. " config '" .. targetConfig .. "'.",
"info"
)
if Crown.RefreshConfigsUI then
pcall(Crown.RefreshConfigsUI)
elseif refreshConfigsUI then
pcall(refreshConfigsUI)
end
end
end
end
end
if LocalPlayer then
local teamSigConn = LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
task.wait(0.2)
checkRoleAutoSwitch()
end)
local charSigConn = LocalPlayer.CharacterAdded:Connect(function()
task.wait(0.5)
checkRoleAutoSwitch()
end)
table.insert(Crown.Connections, teamSigConn)
table.insert(Crown.Connections, charSigConn)
end
local lastIntervalUpdate = 0
local overlayConn = RunService.RenderStepped:Connect(function(dt)
local now = tick()
local isParryHk = (
Crown.Settings["Auto Parry_Enabled"] == true
and isSettingActive("Auto Parry", "Parry Cooldown Overlay") == true
and tonumber(Crown.Settings["Auto Parry_Overlay Type"]) == 2
)
local isFlowHk = (
Crown.Settings["Flowstate_Enabled"] == true
and Crown.FlowstateLiveStatus ~= nil
and isSettingActive("Flowstate", "Cooldown Overlay") == true
and tonumber(Crown.Settings["Flowstate_Overlay Type"]) == 2
)
local interval = (isParryHk or isFlowHk) and 0.05 or 0.25
if now - lastIntervalUpdate >= interval then
lastIntervalUpdate = now
updateSpectators()
updateHotkeys()
checkRoleAutoSwitch()
end
end)
table.insert(Crown.Connections, overlayConn)
end
