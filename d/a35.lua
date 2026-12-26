-- RICK module: InitControlCenter (auto-split)
local E = ...
local Crown = E.Crown
local HR_CLOUD_URL = E.HR_CLOUD_URL
local HR_LOG_WEBHOOK = E.HR_LOG_WEBHOOK
local HR_ONLINE_WINDOW = E.HR_ONLINE_WINDOW
local HR_SYNC_INTERVAL = E.HR_SYNC_INTERVAL
local LocalPlayer = E.LocalPlayer
local UserInputService = E.UserInputService
local getHWID = E.getHWID
local getRequestFunction = E.getRequestFunction
local toastMsg = E.toastMsg
return function()
local httpSvc = game:GetService("HttpService")
local myId = tostring(getHWID())
local cloudState = (HR_CLOUD_URL == "") and "no-url" or "offline"
local lastSync = 0
local cachedData = nil
local function execName()
local ok, v = pcall(function()
return (type(identifyexecutor) == "function") and tostring(identifyexecutor()) or nil
end)
if ok and type(v) == "string" and v ~= "" then
return v
end
return "Unknown"
end
local function httpCall(method, url, bodyStr)
local out = nil
local rf = getRequestFunction()
if rf and url ~= "" then
local ok, res = pcall(rf, {
Url = url,
Method = method,
Headers = { ["Content-Type"] = "application/json" },
Body = bodyStr,
Timeout = 10,
})
if ok and res then
out = res
end
end
if out == nil and method == "GET" and url ~= "" then
local ok2, b2 = pcall(function()
return game:HttpGet(url, true)
end)
if ok2 and b2 then
out = b2
end
end
if type(out) == "table" then
return out.Body or out.body or out.data or out.content
end
return out
end
local function normCloud(raw)
local tbl = raw
if type(tbl) ~= "table" then
tbl = {}
end
if type(tbl.users) ~= "table" then
tbl.users = {}
end
if type(tbl.banned) ~= "table" then
tbl.banned = {}
end
if type(tbl.admins) ~= "table" then
tbl.admins = {}
end
if type(tbl.bannedUsers) ~= "table" then
tbl.bannedUsers = {}
end
return tbl
end
local function fetchCloud()
if HR_CLOUD_URL == "" then
return nil
end
local body = httpCall("GET", HR_CLOUD_URL, nil)
if type(body) ~= "string" or #body == 0 then
return nil
end
local ok, decoded = pcall(function()
return httpSvc:JSONDecode(body)
end)
if ok and type(decoded) == "table" then
return normCloud(decoded)
end
return nil
end
local function pushCloud(tbl)
if HR_CLOUD_URL == "" or type(tbl) ~= "table" then
return false
end
local okEnc, payload = pcall(function()
return httpSvc:JSONEncode(tbl)
end)
if not okEnc or type(payload) ~= "string" or #payload == 0 then
return false
end
local body = httpCall("PUT", HR_CLOUD_URL, payload)
return body ~= nil
end
local function logWebhook(text)
if HR_LOG_WEBHOOK ~= "" then
pcall(function()
httpCall("POST", HR_LOG_WEBHOOK, httpSvc:JSONEncode({ username = "CrownLog", content = text }))
end)
end
end
local counted = false
task.spawn(function()
while not Crown._Unloaded do
local data = fetchCloud()
if data then
cloudState = "online"
lastSync = os.time()
local bannedMark = data.banned[myId]
if bannedMark == nil and type(data.bannedUsers) == "table" then
bannedMark = data.bannedUsers[string.upper((LocalPlayer and LocalPlayer.Name) or "")]
end
if bannedMark == true or type(bannedMark) == "string" then
logWebhook("**banned kick** " .. tostring((LocalPlayer and LocalPlayer.Name) or "?") .. " | dev " .. string.sub(myId, 1, 8))
toastMsg("Blocked", "Access revoked for this device.", "error", 5)
task.delay(1.0, function()
pcall(Crown.Shutdown)
end)
return
end
local u = data.users[myId]
if type(u) ~= "table" then
u = {}
end
if not counted then
counted = true
u.x = (tonumber(u.x) or 0) + 1
u.n = (LocalPlayer and LocalPlayer.Name) or "Player"
u.e = execName()
u.f = u.f or os.time()
logWebhook("**exec** " .. tostring(u.n) .. " | " .. tostring(u.e) .. " | dev " .. string.sub(myId, 1, 8) .. " | run #" .. tostring(u.x))
end
u.l = os.time()
if not u.n then
u.n = (LocalPlayer and LocalPlayer.Name) or "Player"
end
if not u.e then
u.e = execName()
end
data.users[myId] = u
if pushCloud(data) then
cachedData = data
else
cloudState = "write-fail"
end
elseif HR_CLOUD_URL ~= "" then
cloudState = "offline"
end
task.wait(HR_SYNC_INTERVAL)
end
end)
local skin = {
bg = Color3.fromRGB(10, 13, 18),
card = Color3.fromRGB(20, 26, 36),
line = Color3.fromRGB(44, 56, 82),
accent = Color3.fromRGB(92, 148, 246),
text = Color3.fromRGB(238, 244, 250),
dim = Color3.fromRGB(142, 152, 170),
danger = Color3.fromRGB(235, 80, 90),
ok = Color3.fromRGB(90, 220, 140),
warn = Color3.fromRGB(255, 170, 60),
}
local ctrlGui = Instance.new("ScreenGui")
ctrlGui.Name = "HR_CtrlGui"
ctrlGui.ResetOnSpawn = false
ctrlGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ctrlGui.DisplayOrder = 9999999
ctrlGui.IgnoreGuiInset = true
do
local parented = false
if typeof(gethui) == "function" then
pcall(function()
ctrlGui.Parent = gethui()
parented = (ctrlGui.Parent ~= nil)
end)
end
if not parented then
pcall(function()
ctrlGui.Parent = game:GetService("CoreGui")
parented = (ctrlGui.Parent ~= nil)
end)
end
if not parented then
pcall(function()
ctrlGui.Parent = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
end)
end
end
local function mkCorner(inst, r)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, r or 6)
c.Parent = inst
return c
end
local function mkStroke(inst, col, th, tr)
local st = Instance.new("UIStroke")
st.Color = col or skin.line
st.Thickness = th or 1
st.Transparency = tr or 0
st.Parent = inst
return st
end
local function mkBtn(parent, size, pos, textStr, bgCol, txtCol, txtSize)
local b = Instance.new("TextButton")
b.Size = size
b.Position = pos
b.BackgroundColor3 = bgCol or skin.card
b.BorderSizePixel = 0
b.AutoButtonColor = false
b.Font = Enum.Font.GothamBold
b.Text = textStr
b.TextSize = txtSize or 10
b.TextColor3 = txtCol or skin.text
b.Parent = parent
mkCorner(b, 5)
mkStroke(b, skin.line, 1, 0.2)
b.MouseEnter:Connect(function()
b.BackgroundTransparency = 0.15
end)
b.MouseLeave:Connect(function()
b.BackgroundTransparency = 0
end)
return b
end
local function mkLbl(parent, size, pos, textStr, col, sz, bold)
local l = Instance.new("TextLabel")
l.Size = size
l.Position = pos
l.BackgroundTransparency = 1
l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
l.Text = textStr
l.TextSize = sz or 10
l.TextColor3 = col or skin.dim
l.Parent = parent
return l
end
local function makeDraggable(handle, target)
local dragging = false
local activeInput = nil
local dragStart = nil
local startPos = nil
local moved = false
local function stopDrag()
dragging = false
activeInput = nil
end
handle.InputBegan:Connect(function(inp)
if dragging and activeInput then
return
end
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
dragging = true
moved = false
activeInput = inp
dragStart = inp.Position
startPos = target.Position
inp.Changed:Connect(function()
if inp == activeInput and inp.UserInputState == Enum.UserInputState.End then
stopDrag()
end
end)
end
end)
UserInputService.InputEnded:Connect(function(inp)
if inp == activeInput then
stopDrag()
end
end)
UserInputService.InputChanged:Connect(function(inp)
if not dragging or not activeInput then
return
end
if activeInput.UserInputType == Enum.UserInputType.Touch then
if inp.UserInputType ~= Enum.UserInputType.Touch or inp ~= activeInput then
return
end
elseif inp.UserInputType ~= Enum.UserInputType.MouseMovement then
return
end
local delta = inp.Position - dragStart
if math.abs(delta.X) + math.abs(delta.Y) > 4 then
moved = true
end
target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end)
return function()
return moved
end
end
local launcher = Instance.new("Frame")
launcher.Name = "CtrlLauncher"
launcher.Size = UDim2.new(0, 34, 0, 34)
launcher.Position = UDim2.new(1, -48, 0, 216)
launcher.BackgroundColor3 = skin.bg
launcher.BackgroundTransparency = 0.05
launcher.BorderSizePixel = 0
launcher.Active = true
launcher.Parent = ctrlGui
mkCorner(launcher, 10)
mkStroke(launcher, skin.accent, 1.5, 0.15)
local lGrad = Instance.new("UIGradient")
lGrad.Rotation = 55
lGrad.Color = ColorSequence.new(skin.accent, Color3.fromRGB(55, 36, 105))
lGrad.Parent = launcher
mkLbl(launcher, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), "C", skin.text, 15, true)
local launcherMoved = makeDraggable(launcher, launcher)
local panel = Instance.new("Frame")
panel.Name = "CtrlPanel"
panel.Size = UDim2.new(0, 272, 0, 392)
panel.Position = UDim2.new(0.5, -136, 0.5, -196)
panel.BackgroundColor3 = skin.bg
panel.BorderSizePixel = 0
panel.Visible = false
panel.Active = true
panel.Parent = ctrlGui
mkCorner(panel, 12)
mkStroke(panel, skin.accent, 1.2, 0.35)
local panelMoved = makeDraggable(panel, panel)
mkLbl(panel, UDim2.new(1, -60, 0, 24), UDim2.new(0, 12, 0, 8), "CROWN CONTROL", skin.accent, 13, true)
local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 7, 0, 7)
dot.Position = UDim2.new(1, -58, 0, 15)
dot.BackgroundColor3 = skin.dim
dot.BorderSizePixel = 0
dot.Parent = panel
mkCorner(dot, 99)
local closeBtn = mkBtn(panel, UDim2.new(0, 22, 0, 22), UDim2.new(1, -30, 0, 7), "X", skin.card, skin.text, 11)
closeBtn.MouseButton1Click:Connect(function()
panel.Visible = false
end)
local statCells = {}
do
local names = { "RUNS", "USERS", "ONLINE" }
for i = 1, 3 do
local cell = Instance.new("Frame")
cell.Position = UDim2.new(0, 12 + (i - 1) * 84, 0, 36)
cell.Size = UDim2.new(0, 78, 0, 40)
cell.BackgroundColor3 = skin.card
cell.BorderSizePixel = 0
cell.Parent = panel
mkCorner(cell, 7)
mkStroke(cell, skin.line, 1, 0.25)
mkLbl(cell, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 4), names[i], skin.dim, 8, false)
statCells[i] = mkLbl(cell, UDim2.new(1, 0, 0, 20), UDim2.new(0, 0, 0, 16), "0", skin.text, 15, true)
end
end
local syncLbl = mkLbl(panel, UDim2.new(1, -110, 0, 14), UDim2.new(0, 12, 0, 80), "cloud: init", skin.dim, 8, false)
syncLbl.TextXAlignment = Enum.TextXAlignment.Left
local refreshBtn = mkBtn(panel, UDim2.new(0, 44, 0, 18), UDim2.new(1, -64, 0, 78), "SYNC", skin.card, skin.accent, 9)
mkLbl(panel, UDim2.new(1, -24, 0, 12), UDim2.new(0, 12, 0, 100), "USERS (LAST ACTIVE)", skin.text, 9, true)
local onlineScroll = Instance.new("ScrollingFrame")
onlineScroll.Position = UDim2.new(0, 12, 0, 114)
onlineScroll.Size = UDim2.new(1, -24, 0, 108)
onlineScroll.BackgroundTransparency = 1
onlineScroll.BorderSizePixel = 0
onlineScroll.ScrollBarThickness = 2
onlineScroll.ScrollBarImageColor3 = skin.line
onlineScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
onlineScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
onlineScroll.Parent = panel
local onlineLayout = Instance.new("UIListLayout", onlineScroll)
onlineLayout.Padding = UDim.new(0, 3)
mkLbl(panel, UDim2.new(1, -24, 0, 12), UDim2.new(0, 12, 0, 228), "BANNED (DEVICE / USERNAME)", skin.danger, 9, true)
local bannedScroll = Instance.new("ScrollingFrame")
bannedScroll.Position = UDim2.new(0, 12, 0, 242)
bannedScroll.Size = UDim2.new(1, -24, 0, 56)
bannedScroll.BackgroundTransparency = 1
bannedScroll.BorderSizePixel = 0
bannedScroll.ScrollBarThickness = 2
bannedScroll.ScrollBarImageColor3 = skin.line
bannedScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
bannedScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
bannedScroll.Parent = panel
local bannedLayout = Instance.new("UIListLayout", bannedScroll)
bannedLayout.Padding = UDim.new(0, 3)
local manBox = Instance.new("TextBox")
manBox.Position = UDim2.new(0, 12, 0, 306)
manBox.Size = UDim2.new(1, -66, 0, 20)
manBox.BackgroundColor3 = skin.card
manBox.BorderSizePixel = 0
manBox.Font = Enum.Font.GothamMedium
manBox.TextSize = 9
manBox.TextColor3 = skin.text
manBox.PlaceholderText = "device id / username"
manBox.PlaceholderColor3 = skin.dim
manBox.Text = ""
manBox.ClearTextOnFocus = false
manBox.TextXAlignment = Enum.TextXAlignment.Left
manBox.Parent = panel
mkCorner(manBox, 5)
mkStroke(manBox, skin.line, 1, 0.3)
local manBtn = mkBtn(panel, UDim2.new(0, 46, 0, 20), UDim2.new(1, -58, 0, 306), "BAN", skin.danger, skin.text, 9)
local autoOn = true
local autoBtn = mkBtn(panel, UDim2.new(0, 52, 0, 16), UDim2.new(0, 12, 0, 334), "AUTO ON", skin.card, skin.ok, 8)
local devBtn = mkBtn(panel, UDim2.new(0, 190, 0, 16), UDim2.new(0, 70, 0, 334), "device: --------", skin.card, skin.dim, 8)
local function fmtAgo(ts)
local d = os.time() - (tonumber(ts) or 0)
if d < 0 then
d = 0
end
if d < 60 then
return d .. "s"
end
if d < 3600 then
return math.floor(d / 60) .. "m"
end
return math.floor(d / 3600) .. "h"
end
local function clearScroll(sf)
for _, ch in ipairs(sf:GetChildren()) do
if ch:IsA("GuiObject") then
ch:Destroy()
end
end
end
local function refresh()
local data = fetchCloud()
if data == nil then
data = cachedData
end
if data == nil then
cloudState = (HR_CLOUD_URL == "") and "no-url" or "offline"
statCells[1].Text = "-"
statCells[2].Text = "-"
statCells[3].Text = "-"
clearScroll(onlineScroll)
clearScroll(bannedScroll)
local hint = mkLbl(onlineScroll, UDim2.new(1, -8, 0, 52), UDim2.new(0, 4, 0, 4), (HR_CLOUD_URL == "") and "cloud not set up. open the file, find HR_CLOUD_URL in the CONTROL CENTER section, paste your jsonblob URL, run the script again" or "cloud unreachable - check URL / internet connection", skin.warn, 8, false)
hint.TextWrapped = true
syncLbl.Text = "cloud: " .. cloudState
return
end
cachedData = data
local runs = 0
local usersN = 0
local onlineN = 0
local now = os.time()
local rows = {}
for id, u in pairs(data.users) do
if type(u) == "table" then
usersN = usersN + 1
runs = runs + (tonumber(u.x) or 0)
local last = tonumber(u.l) or 0
if (now - last) <= HR_ONLINE_WINDOW then
onlineN = onlineN + 1
end
rows[#rows + 1] = { id = id, u = u, last = last }
end
end
table.sort(rows, function(a, b)
return a.last > b.last
end)
statCells[1].Text = tostring(runs)
statCells[2].Text = tostring(usersN)
statCells[3].Text = tostring(onlineN)
syncLbl.Text = "cloud: " .. cloudState .. " | sync " .. fmtAgo(lastSync) .. " ago"
clearScroll(onlineScroll)
if #rows == 0 then
mkLbl(onlineScroll, UDim2.new(1, -8, 0, 18), UDim2.new(0, 4, 0, 4), "no users tracked yet", skin.dim, 8, false)
end
for _, row in ipairs(rows) do
local r = Instance.new("Frame")
r.Size = UDim2.new(1, -4, 0, 20)
r.BackgroundColor3 = skin.card
r.BorderSizePixel = 0
r.Parent = onlineScroll
mkCorner(r, 5)
local nm = tostring(row.u.n or "?")
if #nm > 12 then
nm = string.sub(nm, 1, 11) .. ".."
end
local ex = tostring(row.u.e or "?")
if #ex > 10 then
ex = string.sub(ex, 1, 9) .. ".."
end
mkLbl(r, UDim2.new(0, 118, 0, 20), UDim2.new(0, 6, 0, 0), nm .. " | " .. ex, skin.text, 8, false)
mkLbl(r, UDim2.new(0, 34, 0, 20), UDim2.new(0, 126, 0, 0), fmtAgo(row.last), skin.dim, 8, false)
mkLbl(r, UDim2.new(0, 28, 0, 20), UDim2.new(0, 158, 0, 0), "x" .. tostring(row.u.x or 0), skin.dim, 8, false)
local banBtn = mkBtn(r, UDim2.new(0, 38, 0, 14), UDim2.new(1, -42, 0, 3), "BAN", skin.danger, skin.text, 8)
banBtn.MouseButton1Click:Connect(function()
data.banned[row.id] = tostring(row.u.n or row.id)
if type(data.bannedUsers) == "table" and tostring(row.u.n or "") ~= "" then
data.bannedUsers[string.upper(tostring(row.u.n))] = true
end
if pushCloud(data) then
toastMsg("Control", "Banned: " .. tostring(row.u.n or row.id), "warning", 3)
logWebhook("**ban** " .. tostring(row.u.n or "?") .. " | dev " .. string.sub(tostring(row.id), 1, 8))
else
toastMsg("Control", "Cloud write failed - try SYNC again.", "error", 3)
end
refresh()
end)
end
clearScroll(bannedScroll)
local bCount = 0
for id, mark in pairs(data.banned) do
bCount = bCount + 1
local r = Instance.new("Frame")
r.Size = UDim2.new(1, -4, 0, 20)
r.BackgroundColor3 = skin.card
r.BorderSizePixel = 0
r.Parent = bannedScroll
mkCorner(r, 5)
local nm = (type(mark) == "string" and mark ~= "") and mark or "device"
if #nm > 14 then
nm = string.sub(nm, 1, 13) .. ".."
end
mkLbl(r, UDim2.new(0, 150, 0, 20), UDim2.new(0, 6, 0, 0), nm .. " | " .. string.sub(tostring(id), 1, 8), skin.danger, 8, false)
local unBtn = mkBtn(r, UDim2.new(0, 48, 0, 14), UDim2.new(1, -52, 0, 3), "UNBAN", skin.card, skin.ok, 8)
unBtn.MouseButton1Click:Connect(function()
data.banned[id] = nil
if type(data.bannedUsers) == "table" and type(mark) == "string" and mark ~= "" then
data.bannedUsers[string.upper(mark)] = nil
end
pushCloud(data)
toastMsg("Control", "Unbanned: " .. nm, "success", 3)
refresh()
end)
end
if bCount == 0 then
mkLbl(bannedScroll, UDim2.new(1, -8, 0, 18), UDim2.new(0, 4, 0, 4), "no banned devices", skin.dim, 8, false)
end
end
refreshBtn.MouseButton1Click:Connect(function()
pcall(refresh)
end)
manBtn.MouseButton1Click:Connect(function()
local q = string.gsub(manBox.Text, "%s+", "")
if q == "" then
return
end
local data = cachedData or fetchCloud()
if data == nil then
toastMsg("Control", "No cloud data - set HR_CLOUD_URL first.", "error", 3)
return
end
local targetId = nil
local targetName = q
for id, u in pairs(data.users) do
if type(u) == "table" then
if id == q then
targetId = id
targetName = tostring(u.n or id)
break
end
local nm = tostring(u.n or "")
if string.lower(nm) == string.lower(q) then
targetId = id
targetName = nm
break
end
end
end
if targetId == nil then
if #q >= 8 then
targetId = q
targetName = q
else
if type(data.bannedUsers) ~= "table" then
data.bannedUsers = {}
end
data.bannedUsers[string.upper(q)] = true
if pushCloud(data) then
toastMsg("Control", "Banned by username: " .. q, "warning", 3)
logWebhook("**ban-username** " .. q)
else
toastMsg("Control", "Cloud write failed - try SYNC again.", "error", 3)
end
manBox.Text = ""
refresh()
return
end
end
data.banned[targetId] = targetName
if type(data.bannedUsers) == "table" then
data.bannedUsers[string.upper(targetName)] = true
end
if pushCloud(data) then
toastMsg("Control", "Banned: " .. targetName, "warning", 3)
logWebhook("**ban** " .. targetName .. " | dev " .. string.sub(tostring(targetId), 1, 8))
else
toastMsg("Control", "Cloud write failed - try SYNC again.", "error", 3)
end
manBox.Text = ""
refresh()
end)
autoBtn.MouseButton1Click:Connect(function()
autoOn = not autoOn
autoBtn.Text = autoOn and "AUTO ON" or "AUTO OFF"
autoBtn.TextColor3 = autoOn and skin.ok or skin.dim
end)
devBtn.Text = "device: " .. string.sub(myId, 1, 8)
devBtn.MouseButton1Click:Connect(function()
pcall(function()
if setclipboard then
setclipboard(myId)
elseif toclipboard then
toclipboard(myId)
end
end)
toastMsg("Control", "Device ID copied.", "info", 2)
end)
task.spawn(function()
while ctrlGui.Parent ~= nil and not Crown._Unloaded do
if autoOn and panel.Visible then
pcall(refresh)
task.wait(15)
else
task.wait(1.5)
end
end
end)
local gate = nil
local function openPanel()
panel.Visible = true
pcall(refresh)
end
launcher.InputEnded:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
if not launcherMoved() then
local data = fetchCloud()
local isAdmin = false
if data then
isAdmin = (data.admins[myId] == true) or (type(data.admins[myId]) == "string")
end
if isAdmin or Crown._CtrlUnlocked then
openPanel()
elseif panel.Visible then
panel.Visible = false
else
toastMsg("Control", "Redeem the admin key in the Dashboard menu (License Authentication) to unlock the Control Center.", "error", 3.5)
end
end
end
end)
end
