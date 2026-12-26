-- RICK module: InitPerfMode (auto-split)
local E = ...
local Crown = E.Crown
local Lighting = E.Lighting
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local isSettingActive = E.isSettingActive
return function()
local origPerfState = {}
local isPerfActive = false
local lastFps = nil
local function applyFpsCap(fps)
local target = math.clamp(tonumber(fps) or 144, 15, 360)
if setfpscap and lastFps ~= target then
lastFps = target
pcall(setfpscap, target)
end
end
applyFpsCap(144)
local function optimizePart(obj, smoothPlastic, noShadows, noEmitters)
if not obj or not obj.Parent then
return
end
if LocalPlayer and LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character) then
return
end
if obj:IsA("BasePart") then
if not origPerfState[obj] then
origPerfState[obj] =
{ Material = obj.Material, CastShadow = obj.CastShadow, Reflectance = obj.Reflectance }
end
if smoothPlastic and obj.Material ~= Enum.Material.SmoothPlastic then
obj.Material = Enum.Material.SmoothPlastic
end
if noShadows and obj.CastShadow then
obj.CastShadow = false
end
if obj.Reflectance ~= 0 then
obj.Reflectance = 0
end
elseif obj:IsA("Decal") or obj:IsA("Texture") then
if not origPerfState[obj] then
origPerfState[obj] = { Transparency = obj.Transparency }
end
if smoothPlastic and obj.Transparency ~= 1 then
obj.Transparency = 1
end
elseif
obj:IsA("ParticleEmitter")
or obj:IsA("Trail")
or obj:IsA("Smoke")
or obj:IsA("Fire")
or obj:IsA("Sparkles")
or obj:IsA("Beam")
then
if not origPerfState[obj] then
origPerfState[obj] = { Enabled = obj.Enabled }
end
if noEmitters and obj.Enabled then
obj.Enabled = false
end
elseif
obj:IsA("PostEffect")
or obj:IsA("BloomEffect")
or obj:IsA("BlurEffect")
or obj:IsA("SunRaysEffect")
or obj:IsA("ColorCorrectionEffect")
then
if not origPerfState[obj] then
origPerfState[obj] = { Enabled = obj.Enabled }
end
if obj.Enabled then
obj.Enabled = false
end
end
end
local function restoreAllPerformance()
for obj, props in pairs(origPerfState) do
if obj and obj.Parent then
pcall(function()
if props.Material ~= nil then
obj.Material = props.Material
end
if props.CastShadow ~= nil then
obj.CastShadow = props.CastShadow
end
if props.Reflectance ~= nil then
obj.Reflectance = props.Reflectance
end
if props.Transparency ~= nil then
obj.Transparency = props.Transparency
end
if props.Enabled ~= nil then
obj.Enabled = props.Enabled
end
end)
end
end
table.clear(origPerfState)
pcall(function()
local terrain = workspace:FindFirstChildOfClass("Terrain")
if terrain then
terrain.WaterWaveSize = 0.15
terrain.WaterWaveSpeed = 10
terrain.WaterReflectance = 1
terrain.WaterTransparency = 1
end
end)
end
Crown.RestorePerformance = restoreAllPerformance
local descAddedConn = workspace.DescendantAdded:Connect(function(desc)
if isPerfActive then
local smoothPlastic = isSettingActive("Performance Mode & Max FPS Cap", "Smooth Plastic Textures")
local noShadows = isSettingActive("Performance Mode & Max FPS Cap", "Disable Shadows & CastShadow")
local noEmitters = isSettingActive("Performance Mode & Max FPS Cap", "Disable Particles & Emitters")
optimizePart(desc, smoothPlastic, noShadows, noEmitters)
end
end)
table.insert(Crown.Connections, descAddedConn)
local __perfLast = 0
local perfConn = RunService.RenderStepped:Connect(function()
local __n = os.clock()
if __n - __perfLast < 0.2 then return end
__perfLast = __n
local modEnabled = Crown.Settings["Performance Mode & Max FPS Cap_Enabled"] == true
local targetFps = tonumber(Crown.Settings["Performance Mode & Max FPS Cap_Max FPS Cap"]) or 144
if targetFps ~= lastFps then
applyFpsCap(targetFps)
end
local perfActive = modEnabled
and (isSettingActive("Performance Mode & Max FPS Cap", "Performance Mode (Low Graphics)") == true)
if not perfActive and not isPerfActive then
return
end
if perfActive then
if not isPerfActive then
isPerfActive = true
local smoothPlastic = isSettingActive("Performance Mode & Max FPS Cap", "Smooth Plastic Textures")
local noShadows = isSettingActive("Performance Mode & Max FPS Cap", "Disable Shadows & CastShadow")
local noEmitters = isSettingActive("Performance Mode & Max FPS Cap", "Disable Particles & Emitters")
local lowWater = isSettingActive("Performance Mode & Max FPS Cap", "Low Water Detail")
pcall(function()
settings().Rendering.QualityLevel = 1
end)
pcall(function()
Lighting.GlobalShadows = false
end)
if lowWater then
pcall(function()
local terrain = workspace:FindFirstChildOfClass("Terrain")
if terrain then
terrain.WaterWaveSize = 0
terrain.WaterWaveSpeed = 0
terrain.WaterReflectance = 0
terrain.WaterTransparency = 0
end
end)
end
for _, desc in ipairs(workspace:GetDescendants()) do
optimizePart(desc, smoothPlastic, noShadows, noEmitters)
end
for _, desc in ipairs(Lighting:GetDescendants()) do
optimizePart(desc, smoothPlastic, noShadows, noEmitters)
end
end
else
if isPerfActive then
isPerfActive = false
restoreAllPerformance()
end
end
end)
table.insert(Crown.Connections, perfConn)
end
