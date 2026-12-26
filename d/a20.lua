-- RICK module: InitTwistCharge (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local RunService = E.RunService
local setOpt = E.setOpt
return function()
local tofTuningModule = nil
local originalStepFor = nil
local tofHookInstalled = false
local function ensureTofTuning()
if tofTuningModule and tofTuningModule.STEPS then
return tofTuningModule
end
local ok, tuning = pcall(function()
local mods = ReplicatedStorage:FindFirstChild("Modules")
local items = mods and mods:FindFirstChild("Items")
local tof = items and items:FindFirstChild("TwistOfFate")
local mod = tof and tof:FindFirstChild("TwistoffateTuning")
return mod and require(mod) or nil
end)
if ok and tuning and tuning.STEPS then
tofTuningModule = tuning
end
return tofTuningModule
end
-- Perbaikan: versi lama (1) mengganti SEMUA upvalue bernilai 0 di TwistoffateClient jadi 0.75 saat dimatikan
-- (merusak state client), dan (2) menolkan jam/empty sehingga client menyembunyikan hasil gagal yang asli.
-- Sekarang hanya stepFor yang diganti; tabel STEPS game tidak disentuh.
-- Siap tembak begitu di-hold: client game menolak lepas-tembak sebelum STEPS[1].at (0.75 dtk), jadi
-- waktu step dinolkan (at/casual/ranked). jam/empty TIDAK diubah supaya hasil gagal asli tetap terlihat.
-- Catatan: client game menyalin STEPS[1].at saat pistol disiapkan, jadi nyalakan sebelum memegang pistol
-- (atau berlaku mulai spawn/ronde berikutnya).
local TIME_FIELDS = { "at", "casual", "ranked" }
local savedTimes = nil
local function applyInstantCharge(enable)
local mod = enable and ensureTofTuning() or tofTuningModule
if not mod then
return
end
if enable then
if not originalStepFor then
originalStepFor = mod.stepFor
end
if not savedTimes then
savedTimes = {}
for i, step in ipairs(mod.STEPS) do
savedTimes[i] = { at = step.at, casual = step.casual, ranked = step.ranked }
end
end
pcall(function()
for _, step in ipairs(mod.STEPS) do
for _, f in ipairs(TIME_FIELDS) do
if step[f] ~= nil then
step[f] = 0
end
end
end
end)
mod.stepFor = function()
return 3
end
else
if savedTimes then
pcall(function()
for i, step in ipairs(mod.STEPS) do
for _, f in ipairs(TIME_FIELDS) do
if savedTimes[i] and savedTimes[i][f] ~= nil then
step[f] = savedTimes[i][f]
end
end
end
end)
end
if originalStepFor then
mod.stepFor = originalStepFor
end
end
end
local function ensureTofNamecallHook()
if tofHookInstalled or Crown._TofHookInstalled then
return
end
local okHook = Crown._HookGuard(function(oldNamecall, selfRemote, ...)
local method = getnamecallmethod()
if
(method == "FireServer" or method == "fireServer")
and typeof(selfRemote) == "Instance"
and selfRemote.Name == "Fire"
then
local isEnabled = Crown.Settings["Twist of Fate Instant Charge_Enabled"] == true
local enforce3 = Crown.Settings["Twist of Fate Instant Charge_Enforce Stage 3"] ~= false
if isEnabled and enforce3 then
local parent = selfRemote.Parent
if parent and parent.Name == "Twist of Fate" then
local args = { ... }
if #args >= 3 then
args[3] = 3
return oldNamecall(selfRemote, (table.unpack or unpack)(args))
end
end
end
end
return oldNamecall(selfRemote, ...)
end)
if okHook then
tofHookInstalled = true
Crown._TofHookInstalled = true
end
end
local tofHeartbeat = RunService.Heartbeat:Connect(function()
if Crown.Settings["Twist of Fate Instant Charge_Enabled"] ~= true then
return
end
if not tofHookInstalled and Crown.Settings["Twist of Fate Instant Charge_Enforce Stage 3"] ~= false then
ensureTofNamecallHook()
end
end)
table.insert(Crown.Connections, tofHeartbeat)
if Crown.Settings["Twist of Fate Instant Charge_Enabled"] == true then
ensureTofNamecallHook()
applyInstantCharge(true)
end
function Crown.ToggleTwistOfFateInstantCharge(state)
setOpt("Twist of Fate Instant Charge_Enabled", state)
if state then
ensureTofNamecallHook()
end
applyInstantCharge(state)
end
end
