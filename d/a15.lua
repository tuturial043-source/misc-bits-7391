-- RICK module: InitSpoof (auto-split)
local E = ...
local CoreGui = E.CoreGui
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ScreenGui = E.ScreenGui
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
local toastMsg = E.toastMsg
return function()
local trackedLabels = setmetatable({}, { __mode = "k" })
local labelConnections = setmetatable({}, { __mode = "k" })
local isUpdatingText = false
local function isCrownUI(obj)
if not obj then
return true
end
if ScreenGui and (obj == ScreenGui or obj:IsDescendantOf(ScreenGui)) then
return true
end
if
Crown.GhostContainer and (obj == Crown.GhostContainer or obj:IsDescendantOf(Crown.GhostContainer))
then
return true
end
return false
end
local function escapePattern(str)
if not str or str == "" then
return ""
end
return (str:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"))
end
local function makeBoundedPattern(nameStr)
if not nameStr or #nameStr < 2 then
return nil
end
local trimmed = nameStr:match("^%s*(.-)%s*$")
if not trimmed or #trimmed < 2 then
return nil
end
local escaped = escapePattern(trimmed)
local ci = escaped:gsub("%a", function(c)
return string.format("[%s%s]", c:lower(), c:upper())
end)
local startsWord = trimmed:sub(1, 1):match("%w") ~= nil
local endsWord = trimmed:sub(-1, -1):match("%w") ~= nil
local pattern = ci
if startsWord then
pattern = "%f[%w]" .. pattern
end
if endsWord then
pattern = pattern .. "%f[%W]"
end
return pattern
end
local function checkIsKiller(player)
if not player then
return false
end
if isKiller(player) then
return true
end
local char = player.Character
if char then
if char:GetAttribute("Role") == "Killer" or char:GetAttribute("IsKiller") == true then
return true
end
if
char:FindFirstChild("MorphedKiller")
or char:FindFirstChild("KillerScript")
or char:FindFirstChild("KillerRoot")
then
return true
end
end
if player:GetAttribute("Role") == "Killer" or player:GetAttribute("IsKiller") == true then
return true
end
return false
end
local function getActiveTargetPatterns()
local targetMode = Crown.Settings["Spoof Names_Target Category"] or "All"
local replacement = Crown.Settings["Spoof Names_Spoofed Name"] or "Champion"
if replacement == "" then
replacement = "Champion"
end
local customInput = Crown.Settings["Spoof Names_Custom Target"] or ""
local rawNamesList = {}
local function addPlayerNames(p)
if not p then
return
end
if p.Name and #p.Name >= 2 then
table.insert(rawNamesList, p.Name)
end
if p.DisplayName and #p.DisplayName >= 2 and p.DisplayName ~= p.Name then
table.insert(rawNamesList, p.DisplayName)
end
end
if customInput ~= "" and #customInput >= 2 then
table.insert(rawNamesList, customInput)
end
if targetMode == "All" then
for _, p in ipairs(Players:GetPlayers()) do
addPlayerNames(p)
end
elseif targetMode == "Killer" then
for _, p in ipairs(Players:GetPlayers()) do
if checkIsKiller(p) then
addPlayerNames(p)
end
end
elseif targetMode == "Survivors" then
for _, p in ipairs(Players:GetPlayers()) do
if not checkIsKiller(p) then
addPlayerNames(p)
end
end
elseif targetMode:find("%(You%)") then
addPlayerNames(LocalPlayer)
else
local matched = false
for _, p in ipairs(Players:GetPlayers()) do
if p.Name:lower() == targetMode:lower() or p.DisplayName:lower() == targetMode:lower() then
addPlayerNames(p)
matched = true
break
end
end
if not matched and targetMode ~= "" and targetMode ~= "None" and #targetMode >= 2 then
table.insert(rawNamesList, targetMode)
end
end
table.sort(rawNamesList, function(a, b)
return #a > #b
end)
local patterns = {}
local seenPatterns = {}
for _, nameStr in ipairs(rawNamesList) do
local pat = makeBoundedPattern(nameStr)
if pat and not seenPatterns[pat] then
seenPatterns[pat] = true
table.insert(patterns, pat)
end
end
return patterns, replacement
end
local function substituteText(rawText, targetPatterns, replacement)
if not rawText or rawText == "" or not targetPatterns or #targetPatterns == 0 then
return rawText
end
local result = rawText
local placeholders = {}
local tokenCount = 0
for _, pat in ipairs(targetPatterns) do
if pat and pat ~= "" then
result = result:gsub(pat, function()
tokenCount = tokenCount + 1
local token = string.format("\1__SPOOF_%d__\1", tokenCount)
placeholders[token] = replacement
return token
end)
end
end
if tokenCount > 0 then
for token, rep in pairs(placeholders) do
result = result:gsub(token, function()
return rep
end)
end
end
return result
end
local function processTextObject(obj, targetPatterns, rep)
if not obj or not obj.Parent then
return
end
if isCrownUI(obj) then
return
end
if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
return
end
if not targetPatterns or not rep then
targetPatterns, rep = getActiveTargetPatterns()
end
if not targetPatterns or #targetPatterns == 0 then
return
end
if trackedLabels[obj] == nil then
trackedLabels[obj] = obj.Text
end
local baseline = trackedLabels[obj] or obj.Text
local targetText = substituteText(baseline, targetPatterns, rep)
if obj.Text ~= targetText then
isUpdatingText = true
pcall(function()
obj.Text = targetText
end)
isUpdatingText = false
end
if not labelConnections[obj] then
labelConnections[obj] = obj:GetPropertyChangedSignal("Text"):Connect(function()
if isUpdatingText then
return
end
if not isSettingActive("Spoof Names", "Spoof Names_Enabled") then
return
end
if isCrownUI(obj) then
return
end
local currentText = obj.Text
local currentPats, currentRep = getActiveTargetPatterns()
if currentRep and currentRep ~= "" and not currentText:find(currentRep, 1, true) then
trackedLabels[obj] = currentText
end
local newTxt = substituteText(trackedLabels[obj] or obj.Text, currentPats, currentRep)
if obj.Text ~= newTxt then
isUpdatingText = true
pcall(function()
obj.Text = newTxt
end)
isUpdatingText = false
end
end)
end
end
local function sweepContainer(container, targetPatterns, rep)
if not container or isCrownUI(container) then
return
end
targetPatterns = targetPatterns or getActiveTargetPatterns()
pcall(function()
for _, desc in ipairs(container:GetDescendants()) do
if
not isCrownUI(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox"))
then
processTextObject(desc, targetPatterns, rep)
end
end
end)
end
local function runFullSweep()
if not isSettingActive("Spoof Names", "Spoof Names_Enabled") then
return
end
local targetPatterns, rep = getActiveTargetPatterns()
if not targetPatterns or #targetPatterns == 0 then
return
end
local spoofGui = isSettingActive("Spoof Names", "PlayerGui & In-Game HUD") ~= false
local spoofTags = isSettingActive("Spoof Names", "Overhead Nametags") ~= false
local spoofCore = isSettingActive("Spoof Names", "CoreGui Leaderboard") ~= false
if spoofGui then
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
sweepContainer(pg, targetPatterns, rep)
end
end
if spoofTags then
pcall(function()
for _, p in ipairs(Players:GetPlayers()) do
local char = p.Character
if char then
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
sweepContainer(desc, targetPatterns, rep)
end
end
end
end
end)
end
if spoofCore then
pcall(function()
for _, child in ipairs(CoreGui:GetChildren()) do
if not isCrownUI(child) then
sweepContainer(child, targetPatterns, rep)
end
end
end)
end
end
local function restoreAllOriginalTexts()
isUpdatingText = true
for obj, origText in pairs(trackedLabels) do
if obj and obj.Parent and not isCrownUI(obj) then
pcall(function()
obj.Text = origText
end)
end
end
isUpdatingText = false
trackedLabels = setmetatable({}, { __mode = "k" })
end
local pgHooked = nil
local function hookPlayerGui(pg)
if not pg or pgHooked == pg then
return
end
pgHooked = pg
local pgConn = pg.DescendantAdded:Connect(function(desc)
if not isSettingActive("Spoof Names", "Spoof Names_Enabled") then
return
end
if isSettingActive("Spoof Names", "PlayerGui & In-Game HUD") == false then
return
end
if isCrownUI(desc) then
return
end
if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
task.defer(function()
processTextObject(desc)
end)
end
end)
table.insert(Crown.Connections, pgConn)
end
local existingPg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if existingPg then
hookPlayerGui(existingPg)
elseif LocalPlayer then
table.insert(
Crown.Connections,
LocalPlayer.ChildAdded:Connect(function(ch)
if ch and ch:IsA("PlayerGui") then
hookPlayerGui(ch)
end
end)
)
end
local function hookCharacter(char)
if not char then
return
end
if
isSettingActive("Spoof Names", "Spoof Names_Enabled")
and isSettingActive("Spoof Names", "Overhead Nametags") ~= false
then
task.defer(function()
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
sweepContainer(desc)
end
end
end)
end
local charConn = char.DescendantAdded:Connect(function(desc)
if not isSettingActive("Spoof Names", "Spoof Names_Enabled") then
return
end
if isSettingActive("Spoof Names", "Overhead Nametags") == false then
return
end
if desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
task.defer(function()
sweepContainer(desc)
end)
elseif desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
if desc:FindFirstAncestorOfClass("BillboardGui") or desc:FindFirstAncestorOfClass("SurfaceGui") then
task.defer(function()
processTextObject(desc)
end)
end
end
end)
table.insert(Crown.Connections, charConn)
end
local function hookPlayer(p)
if not p then
return
end
if p.Character then
hookCharacter(p.Character)
end
local pCharConn = p.CharacterAdded:Connect(hookCharacter)
table.insert(Crown.Connections, pCharConn)
end
for _, p in ipairs(Players:GetPlayers()) do
hookPlayer(p)
end
local pAddedConn = Players.PlayerAdded:Connect(hookPlayer)
table.insert(Crown.Connections, pAddedConn)
pcall(function()
local coreConn = CoreGui.DescendantAdded:Connect(function(desc)
if not isSettingActive("Spoof Names", "Spoof Names_Enabled") then
return
end
if isSettingActive("Spoof Names", "CoreGui Leaderboard") == false then
return
end
if isCrownUI(desc) then
return
end
if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
task.defer(function()
processTextObject(desc)
end)
end
end)
table.insert(Crown.Connections, coreConn)
end)
function Crown.ToggleNameSpoofer(state)
if state then
runFullSweep()
local targetMode = Crown.Settings["Spoof Names_Target Category"] or "All"
local rep = Crown.Settings["Spoof Names_Spoofed Name"] or "Champion"
toastMsg(
"Name Spoofer Active",
string.format("Target '%s' -> '%s' across all UIs.", targetMode, rep),
"Info",
2.5
)
else
restoreAllOriginalTexts()
toastMsg("Name Spoofer Disabled", "Restored all player names across UIs.", "Info", 2.0)
end
end
function Crown.SetSpooferTargetCategory(cat)
if isSettingActive("Spoof Names", "Spoof Names_Enabled") then
restoreAllOriginalTexts()
runFullSweep()
end
end
function Crown.UpdateCustomSpoofTarget(name)
if isSettingActive("Spoof Names", "Spoof Names_Enabled") then
restoreAllOriginalTexts()
runFullSweep()
end
end
function Crown.UpdateSpoofedName(name)
if isSettingActive("Spoof Names", "Spoof Names_Enabled") then
restoreAllOriginalTexts()
runFullSweep()
end
end
function Crown.RefreshNameSpoofing()
restoreAllOriginalTexts()
runFullSweep()
toastMsg("Names Refreshed", "Rescanned and updated all UI name labels.", "Info", 2.0)
end
function Crown.ResetNameSpoofing()
restoreAllOriginalTexts()
toastMsg("Names Reverted", "All spoofed labels restored to original values.", "Info", 2.0)
end
function Crown.TeardownSpoof()
restoreAllOriginalTexts()
for _, conn in pairs(labelConnections) do
pcall(function()
conn:Disconnect()
end)
end
labelConnections = setmetatable({}, { __mode = "k" })
end
end
