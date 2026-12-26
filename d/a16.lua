-- RICK module: InitFlowstate (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local ScreenGui = E.ScreenGui
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
local toastMsg = E.toastMsg
return function()
if Crown.FlowstateOverlay and Crown.FlowstateOverlay.Parent then
pcall(function()
Crown.FlowstateOverlay:Destroy()
end)
end
if Crown.FlowstateOverlayKeybinds and Crown.FlowstateOverlayKeybinds.Parent then
pcall(function()
Crown.FlowstateOverlayKeybinds:Destroy()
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
overlayBar.Name = "Crown_FlowstateOverlay"
overlayBar.Size = UDim2.new(0, 232, 0, 68)
overlayBar.Position = UDim2.new(0.5, -116, 0.77, 0)
overlayBar.BackgroundColor3 = Crown.OverlayTheme.Card
overlayBar.BackgroundTransparency = Crown.OverlayTheme.CardAlpha
overlayBar.BorderSizePixel = 0
overlayBar.ZIndex = 6
overlayBar.Visible = false
overlayBar.Parent = ScreenGui
Crown.FlowstateOverlay = overlayBar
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
barTitleLbl.Text = "FLOWSTATE"
barTitleLbl.TextSize = 12
barTitleLbl.TextColor3 = Crown.OverlayTheme.Title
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
Crown.SaveHudPos("UI_Pos_FlowstateOverlay", overlayBar, UDim2.new(0.5, -116, 0.77, 0))
Crown.DragHud(overlayBar, nil, { PosKey = "UI_Pos_FlowstateOverlay" })
local flowstateCooldownEnd = 0
local flowstateActiveEnd = 0
local wasVaulting = false
local lastBarStatus = ""
local lastBarColor = nil
local lastBarWidth = -1
local lastHkStatus = ""
local lastHkColor = nil
local lastDesiredFlowstate = nil
local searchRoots = { "climb_obsessing", "climb_collisoning", "climb_collisioning", "climb_colliding" }
local function clearFlowstateAttributes()
lastDesiredFlowstate = nil
pcall(function()
LocalPlayer:SetAttribute("Flowstate", nil)
end)
local char = LocalPlayer.Character
if char then
pcall(function()
char:SetAttribute("Flowstate", nil)
end)
end
local direct = workspace:FindFirstChild(LocalPlayer.Name)
if direct and direct:IsA("Model") and direct ~= char then
pcall(function()
direct:SetAttribute("Flowstate", nil)
end)
end
for _, rootName in ipairs(searchRoots) do
local root = workspace:FindFirstChild(rootName)
if root then
local climbModel = root:FindFirstChild(LocalPlayer.Name)
if climbModel and climbModel:IsA("Model") then
pcall(function()
climbModel:SetAttribute("Flowstate", nil)
end)
end
end
end
end
local function detectIsVaulting(char)
if not char then
return false
end
local checkInteract = char:FindFirstChild("CheckInterractable")
if checkInteract then
if checkInteract:GetAttribute("isVaulting") == true or checkInteract:GetAttribute("isSliding") == true then
return true
end
end
if char:GetAttribute("isVaulting") == true or LocalPlayer:GetAttribute("isVaulting") == true then
return true
end
for _, rootName in ipairs(searchRoots) do
local root = workspace:FindFirstChild(rootName)
if root and root:FindFirstChild(LocalPlayer.Name) then
return true
end
end
return false
end
local conn = RunService.RenderStepped:Connect(function()
local isEnabled = isSettingActive("Flowstate", "Flowstate_Enabled")
if not isEnabled then
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
return
end
if isKiller(LocalPlayer) then
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
if lastDesiredFlowstate ~= nil then
clearFlowstateAttributes()
end
return
end
if not isInActiveGameTeam(LocalPlayer) then
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
wasVaulting = false
if lastDesiredFlowstate ~= nil then
clearFlowstateAttributes()
end
return
end
local char = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
local hum = char and char:FindFirstChildWhichIsA("Humanoid")
local isAlive = char and hum and hum.Health > 0
if not isAlive then
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
return
end
local isVaulting = detectIsVaulting(char)
local now = tick()
if isVaulting and not wasVaulting then
if now >= flowstateCooldownEnd then
local customCd = tonumber(Crown.Settings["Flowstate_Cooldown"]) or 15
flowstateActiveEnd = now + 0.55
flowstateCooldownEnd = now + customCd
end
end
wasVaulting = isVaulting
local onCooldown = (now < flowstateCooldownEnd)
local duringActiveVault = (now < flowstateActiveEnd)
local desiredFlowstate = duringActiveVault or not onCooldown
if lastDesiredFlowstate ~= desiredFlowstate then
lastDesiredFlowstate = desiredFlowstate
if LocalPlayer:GetAttribute("Flowstate") ~= desiredFlowstate then
pcall(function()
LocalPlayer:SetAttribute("Flowstate", desiredFlowstate)
end)
end
if char:GetAttribute("Flowstate") ~= desiredFlowstate then
pcall(function()
char:SetAttribute("Flowstate", desiredFlowstate)
end)
end
local direct = workspace:FindFirstChild(LocalPlayer.Name)
if direct and direct:IsA("Model") and direct ~= char then
if direct:GetAttribute("Flowstate") ~= desiredFlowstate then
pcall(function()
direct:SetAttribute("Flowstate", desiredFlowstate)
end)
end
end
for _, rootName in ipairs(searchRoots) do
local root = workspace:FindFirstChild(rootName)
if root then
local climbModel = root:FindFirstChild(LocalPlayer.Name)
if climbModel and climbModel:IsA("Model") then
if climbModel:GetAttribute("Flowstate") ~= desiredFlowstate then
pcall(function()
climbModel:SetAttribute("Flowstate", desiredFlowstate)
end)
end
end
end
end
end
local showOverlay = isSettingActive("Flowstate", "Cooldown Overlay") ~= false
if showOverlay then
local overlayType = tonumber(Crown.Settings["Flowstate_Overlay Type"]) or 1
local isKeybinds = (overlayType == 2)
if isKeybinds then
if overlayBar.Visible then
overlayBar.Visible = false
end
else
if not overlayBar.Visible then
overlayBar.Visible = true
end
end
local stateText = "READY"
local stateColor = Crown.OverlayTheme.Ready
local fillFrac = 1.0
if now < flowstateActiveEnd then
stateText = "ACTIVE"
stateColor = Crown.OverlayTheme.Accent
fillFrac = 1.0
elseif now < flowstateCooldownEnd then
local customCd = tonumber(Crown.Settings["Flowstate_Cooldown"]) or 15
local remaining = flowstateCooldownEnd - now
fillFrac = math.clamp(1 - (remaining / math.max(1, customCd)), 0, 1)
stateText = string.format("%.1fs", remaining)
stateColor = Crown.OverlayTheme.Muted
end
Crown.FlowstateLiveStatus = stateText
Crown.FlowstateLiveColor = stateColor
if not isKeybinds then
if lastBarStatus ~= stateText then
lastBarStatus = stateText
barStatusLbl.Text = stateText
end
if lastBarColor ~= stateColor then
lastBarColor = stateColor
barStatusLbl.TextColor3 = Crown.OverlayTheme.Text
barFill.BackgroundColor3 = stateColor
end
local roundedWidth = math.floor(fillFrac * 100) / 100
if lastBarWidth ~= roundedWidth then
lastBarWidth = roundedWidth
barFill.Size = UDim2.new(fillFrac, 0, 1, 0)
end
end
else
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
end
end)
table.insert(Crown.Connections, conn)
function Crown.ToggleFlowstate(state)
if state then
local cd = tonumber(Crown.Settings["Flowstate_Cooldown"]) or 15
toastMsg(
"Flowstate Active",
string.format("Perk force-enabled with %.0fs cooldown overlay.", cd),
"Info",
2.0
)
else
clearFlowstateAttributes()
if overlayBar.Visible then
overlayBar.Visible = false
end
Crown.FlowstateLiveStatus = nil
toastMsg("Flowstate Disabled", "Restored default perk attributes.", "Info", 2.0)
end
end
function Crown.CleanupFlowstate()
clearFlowstateAttributes()
if overlayBar and overlayBar.Parent then
pcall(function()
overlayBar:Destroy()
end)
end
end
end
