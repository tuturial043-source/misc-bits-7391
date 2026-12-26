-- RICK module: InitAntiBlind (menu: Killer > Anti Blind)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local Lighting = E.Lighting
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller
local toastMsg = E.toastMsg
return function()
local disabledByUs = setmetatable({}, { __mode = "k" })
local windowUntil = 0
local WINDOW = 4
local remote = nil

local function enabled()
return Crown.Settings["Anti Blind_Enabled"] == true
end
local function active()
if not enabled() then
return false
end
if Crown.Settings["Anti Blind_Killer Only"] ~= false and not isKiller(LocalPlayer) then
return false
end
return true
end
local function cleanScreen()
return Crown.Settings["Anti Blind_Clean Blind Screen"] ~= false
end

local function ourListener()
if active() then
windowUntil = os.clock() + WINDOW
end
end

-- The killer client itself reports the blind: GotBlinded:FireServer(true, light). Drop that call.
local G = (getgenv and getgenv()) or _G
G.RICK_ANTIBLIND_CB = function(self, flag)
if remote and self == remote and flag == true and not Crown._Unloaded and active() then
windowUntil = os.clock() + WINDOW
return true
end
return false
end
if not G.RICK_ANTIBLIND_HOOKED then
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
local nc = (type(newcclosure) == "function" and newcclosure) or function(f)
return f
end
local old
local ok = pcall(function()
old = hookmetamethod(game, "__namecall", nc(function(self, ...)
if getnamecallmethod() == "FireServer" then
local cb = G.RICK_ANTIBLIND_CB
if cb then
local okCb, block = pcall(cb, self, (...))
if okCb and block then
return
end
if type(setnamecallmethod) == "function" then
setnamecallmethod("FireServer")
end
end
end
return old(self, ...)
end))
end)
G.RICK_ANTIBLIND_HOOKED = ok and old ~= nil
else
warn("[RICK-AntiBlind] executor tidak punya hookmetamethod, laporan GotBlinded tidak bisa diblokir")
end
end

local blindWas = nil
local function restoreAll()
if blindWas and blindWas.gui.Parent then
blindWas.gui.Visible = blindWas.visible
end
blindWas = nil
for c in pairs(disabledByUs) do
pcall(function()
c:Enable()
end)
disabledByUs[c] = nil
end
end

local function sweep()
if not remote or not getconnections then
return
end
local on = active()
local ok, list = pcall(getconnections, remote.OnClientEvent)
if not ok or type(list) ~= "table" then
return
end
for _, c in ipairs(list) do
local isOurs = false
pcall(function()
isOurs = (c.Function == ourListener)
end)
if not isOurs then
if on then
if not disabledByUs[c] then
if pcall(function()
c:Disable()
end) then
disabledByUs[c] = true
end
end
elseif disabledByUs[c] then
pcall(function()
c:Enable()
end)
disabledByUs[c] = nil
end
end
end
end

task.spawn(function()
local ok, r = pcall(function()
return ReplicatedStorage:WaitForChild("Remotes", 20):WaitForChild("Items", 20):WaitForChild("Flashlight", 20):WaitForChild("GotBlinded", 20)
end)
if not ok or not r then
warn("[RICK-AntiBlind] remote Flashlight.GotBlinded tidak ketemu")
return
end
remote = r
if not getconnections then
warn("[RICK-AntiBlind] executor tidak punya getconnections, cuma pembersih visual yang aktif")
end
table.insert(Crown.Connections, remote.OnClientEvent:Connect(ourListener))
while not Crown._Unloaded do
sweep()
task.wait(0.5)
end
restoreAll()
end)

local EFFECT_PROPS = {
BlurEffect = { "Size", "Enabled" },
ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation", "TintColor", "Enabled" },
BloomEffect = { "Intensity", "Size", "Threshold", "Enabled" },
DepthOfFieldEffect = { "FarIntensity", "NearIntensity", "FocusDistance", "InFocusRadius", "Enabled" },
SunRaysEffect = { "Intensity", "Spread", "Enabled" },
}
local baseline = {}
local lastSnap = 0
local function eachEffect(fn)
for _, parent in ipairs({ Lighting, workspace.CurrentCamera }) do
if parent then
for _, o in ipairs(parent:GetChildren()) do
if EFFECT_PROPS[o.ClassName] then
fn(o)
end
end
end
end
end
local function snapshot()
eachEffect(function(e)
local rec = {}
for _, p in ipairs(EFFECT_PROPS[e.ClassName]) do
rec[p] = e[p]
end
baseline[e] = rec
end)
end

local hidden = {}
local function hideGui(g)
if g:IsA("ScreenGui") then
g.Enabled = false
elseif g:IsA("GuiObject") then
g.Visible = false
else
return
end
hidden[g] = true
end
local function looksBlind(g)
return string.find(string.lower(g.Name), "blind", 1, true) ~= nil
end

task.spawn(function()
local pg = LocalPlayer:WaitForChild("PlayerGui", 20)
if not pg then
return
end
for _, d in ipairs(pg:GetDescendants()) do
if looksBlind(d) and (d:IsA("GuiObject") or d:IsA("ScreenGui")) then
hidden[d] = true
end
end
table.insert(Crown.Connections, pg.DescendantAdded:Connect(function(d)
if not active() or not cleanScreen() then
return
end
if looksBlind(d) then
hideGui(d)
elseif os.clock() < windowUntil and d:IsA("GuiObject") then
local s = d.Size
if s.X.Scale >= 0.9 and s.Y.Scale >= 0.9 then
hideGui(d)
end
end
end))
end)

table.insert(Crown.Connections, RunService.RenderStepped:Connect(function()
if Crown._Unloaded or not active() or not cleanScreen() then
return
end
local pg = LocalPlayer:FindFirstChild("PlayerGui")
local mob = pg and pg:FindFirstChild("Slasher-mob")
local blind = mob and mob:FindFirstChild("Blind")
local blinded = blind and blind:FindFirstChild("blinded")
if blinded and blinded:IsA("GuiObject") then
if not blindWas or blindWas.gui ~= blinded then
blindWas = { gui = blinded, visible = blinded.Visible }
end
blinded.Visible = false
end
local now = os.clock()
if now < windowUntil then
eachEffect(function(e)
local rec = baseline[e]
if rec then
for p, v in pairs(rec) do
if e[p] ~= v then
e[p] = v
end
end
else
e.Enabled = false
end
end)
for g in pairs(hidden) do
if g.Parent then
if g:IsA("ScreenGui") then
if g.Enabled then
g.Enabled = false
end
elseif g.Visible then
g.Visible = false
end
else
hidden[g] = nil
end
end
elseif now - lastSnap > 0.3 then
lastSnap = now
snapshot()
end
end))

function Crown.ToggleAntiBlind(state)
if state then
pcall(sweep)
toastMsg("Anti Blind", "Flashlight blind effect ignored.", "Info", 2.0)
else
restoreAll()
toastMsg("Anti Blind", "Anti Blind disabled.", "Info", 2.0)
end
end
end
