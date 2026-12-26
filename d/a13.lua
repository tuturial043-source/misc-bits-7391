-- RICK module: InitKillerCam (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
local toastMsg = E.toastMsg
return function()
local wasKillerActive = false
local originalFov = 70
local defaultDistance = 14
local defaultOffset = Vector3.new(0, 1.2, 0)
local defaultFov = 80
local hasPoppedOutZoom = false
local cachedParts = {}
local cachedDecals = {}
local cachedViewmodelParts = {}
local function refreshCachedCharParts(char)
table.clear(cachedParts)
table.clear(cachedDecals)
if not char then
return
end
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("BasePart") then
table.insert(cachedParts, desc)
elseif desc:IsA("Decal") then
table.insert(cachedDecals, desc)
end
end
end
local function refreshCachedViewmodels()
table.clear(cachedViewmodelParts)
local cam = workspace.CurrentCamera
if not cam then
return
end
for _, child in ipairs(cam:GetChildren()) do
if child:IsA("Model") then
local cName = child.Name:lower()
if cName:find("viewmodel") or cName:find("arms") or cName:find("fp") or cName:find("weapon") then
for _, p in ipairs(child:GetDescendants()) do
if p:IsA("BasePart") then
table.insert(cachedViewmodelParts, p)
end
end
end
end
end
end
local function getLocalPlayerChar()
local char = LocalPlayer.Character
if not char then
return nil, nil
end
local hum = char:FindFirstChildOfClass("Humanoid")
local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
return char, hum, hrp
end
local function checkIsKiller(player)
if not player then
return false
end
return isKiller(player)
end
local function isKillerActive()
local isModEnabled = isSettingActive("Killer Third-Person", "Killer Third-Person_Enabled")
if not isModEnabled then
return false
end
if not isInActiveGameTeam(LocalPlayer) then
return false
end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Scriptable then
return false
end
local char, hum = getLocalPlayerChar()
if not char or not hum or hum.Health <= 0 then
return false
end
local alwaysActive = isSettingActive("Killer Third-Person", "Always Third-Person")
if alwaysActive == nil then
alwaysActive = isSettingActive("Killer Third-Person", "Always In Third-Person")
end
if alwaysActive then
return true
end
local autoDetect = isSettingActive("Killer Third-Person", "Auto Detect Killer")
if autoDetect ~= false then
return checkIsKiller(LocalPlayer)
end
return true
end
local function restoreCharacterVisibility()
for i = 1, #cachedParts do
local desc = cachedParts[i]
if desc.Parent then
if desc.Name == "Head" or desc.Name:find("Arm") or desc.Name:find("Torso") then
desc.LocalTransparencyModifier = 1
end
end
end
for i = 1, #cachedViewmodelParts do
local p = cachedViewmodelParts[i]
if p.Parent then
p.LocalTransparencyModifier = 0
end
end
end
local function enforceCharacterVisibility()
if not isSettingActive("Killer Third-Person", "Make Killer Visible") then
return
end
for i = 1, #cachedParts do
local desc = cachedParts[i]
if desc.Parent then
if desc.LocalTransparencyModifier > 0 then
desc.LocalTransparencyModifier = 0
end
if desc.Name ~= "HumanoidRootPart" and desc.Transparency >= 0.95 then
desc.Transparency = 0
end
end
end
for i = 1, #cachedDecals do
local d = cachedDecals[i]
if d.Parent and d.Transparency >= 0.95 then
d.Transparency = 0
end
end
for i = 1, #cachedViewmodelParts do
local p = cachedViewmodelParts[i]
if p.Parent and p.LocalTransparencyModifier < 1 then
p.LocalTransparencyModifier = 1
end
end
end
local function restoreCameraToNormal()
hasPoppedOutZoom = false
local cam = workspace.CurrentCamera
local char, hum = getLocalPlayerChar()
if hum then
pcall(function()
hum.CameraOffset = Vector3.zero
end)
end
local playerIsKiller = checkIsKiller(LocalPlayer)
if playerIsKiller then
pcall(function()
LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
LocalPlayer.CameraMinZoomDistance = 0.5
LocalPlayer.CameraMaxZoomDistance = 0.5
end)
else
pcall(function()
LocalPlayer.CameraMode = Enum.CameraMode.Classic
LocalPlayer.CameraMinZoomDistance = 0.5
LocalPlayer.CameraMaxZoomDistance = 128
end)
end
if cam and cam.CameraType ~= Enum.CameraType.Scriptable then
pcall(function()
cam.CameraType = Enum.CameraType.Custom
if hum then
cam.CameraSubject = hum
end
if not (Crown.IsEnvFovActive and Crown.IsEnvFovActive()) then
cam.FieldOfView = originalFov
end
end)
end
restoreCharacterVisibility()
wasKillerActive = false
end
local function updateCamera()
local shouldBeActive = isKillerActive()
local cam = workspace.CurrentCamera
local char, hum = getLocalPlayerChar()
if not shouldBeActive then
if wasKillerActive then
restoreCameraToNormal()
end
return
end
wasKillerActive = true
if not cam or not char or not hum then
return
end
if cam.CameraType ~= Enum.CameraType.Custom then
pcall(function()
cam.CameraType = Enum.CameraType.Custom
end)
end
if cam.CameraSubject ~= hum then
pcall(function()
cam.CameraSubject = hum
end)
end
if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
pcall(function()
LocalPlayer.CameraMode = Enum.CameraMode.Classic
end)
end
if LocalPlayer.CameraMaxZoomDistance < defaultDistance then
pcall(function()
LocalPlayer.CameraMaxZoomDistance = 128
end)
end
if not hasPoppedOutZoom then
hasPoppedOutZoom = true
pcall(function()
LocalPlayer.CameraMinZoomDistance = defaultDistance
task.delay(0.25, function()
if isKillerActive() then
LocalPlayer.CameraMinZoomDistance = 0.5
end
end)
end)
end
if (hum.CameraOffset - defaultOffset).Magnitude > 0.05 then
hum.CameraOffset = hum.CameraOffset:Lerp(defaultOffset, 0.25)
else
hum.CameraOffset = defaultOffset
end
if not (Crown.IsEnvFovActive and Crown.IsEnvFovActive()) then
if math.abs(cam.FieldOfView - defaultFov) > 0.5 then
cam.FieldOfView = defaultFov
end
end
end
Crown.BindRender("Crown_KillerCameraEnforce", Enum.RenderPriority.Camera.Value - 1, function()
if Crown._Unloaded or Crown._Teleporting then
return
end
if not wasKillerActive and not isKillerActive() then
return
end
pcall(updateCamera)
end)
Crown.BindRender("Crown_KillerVisibility", Enum.RenderPriority.Last.Value, function()
if Crown._Unloaded or Crown._Teleporting then
return
end
if wasKillerActive then
enforceCharacterVisibility()
end
end)
local hookedViewmodelCam = nil
local vmChildAddConn, vmChildRemConn = nil, nil
local function bindViewmodelCam(cam)
if not cam or cam == hookedViewmodelCam then
return
end
hookedViewmodelCam = cam
if vmChildAddConn then
pcall(function()
vmChildAddConn:Disconnect()
end)
vmChildAddConn = nil
end
if vmChildRemConn then
pcall(function()
vmChildRemConn:Disconnect()
end)
vmChildRemConn = nil
end
refreshCachedViewmodels()
vmChildAddConn = cam.ChildAdded:Connect(refreshCachedViewmodels)
vmChildRemConn = cam.ChildRemoved:Connect(refreshCachedViewmodels)
table.insert(Crown.Connections, vmChildAddConn)
table.insert(Crown.Connections, vmChildRemConn)
end
pcall(function()
bindViewmodelCam(workspace.CurrentCamera)
table.insert(
Crown.Connections,
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
bindViewmodelCam(workspace.CurrentCamera)
end)
)
end)
local function setupCharListeners(newChar)
refreshCachedCharParts(newChar)
newChar.DescendantAdded:Connect(function(desc)
if desc:IsA("BasePart") then
table.insert(cachedParts, desc)
elseif desc:IsA("Decal") then
table.insert(cachedDecals, desc)
end
end)
newChar.DescendantRemoving:Connect(function(desc)
if desc:IsA("BasePart") then
for i = #cachedParts, 1, -1 do
if cachedParts[i] == desc then
table.remove(cachedParts, i)
break
end
end
elseif desc:IsA("Decal") then
for i = #cachedDecals, 1, -1 do
if cachedDecals[i] == desc then
table.remove(cachedDecals, i)
break
end
end
end
end)
end
if LocalPlayer.Character then
setupCharListeners(LocalPlayer.Character)
end
local charAddedConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
if wasKillerActive then
restoreCameraToNormal()
end
setupCharListeners(newChar)
local newHum = newChar:WaitForChild("Humanoid", 3)
if newHum then
newHum.Died:Connect(function()
if wasKillerActive then
restoreCameraToNormal()
end
end)
end
end)
table.insert(Crown.Connections, charAddedConn)
local curChar, curHum = getLocalPlayerChar()
if curHum then
local diedConn = curHum.Died:Connect(function()
if wasKillerActive then
restoreCameraToNormal()
end
end)
table.insert(Crown.Connections, diedConn)
end
function Crown.ToggleKillerThirdPerson(state)
if state then
local cam = workspace.CurrentCamera
if cam then
originalFov = cam.FieldOfView
end
hasPoppedOutZoom = false
toastMsg("Killer Third-Person", "Third-person perspective active for Killer.", "Info", 2.0)
else
restoreCameraToNormal()
toastMsg("Killer Third-Person", "Restored standard first-person camera.", "Info", 2.0)
end
end
function Crown.TeardownKillerCam()
pcall(function()
Crown.UnbindRender("Crown_KillerCameraEnforce")
end)
pcall(function()
Crown.UnbindRender("Crown_KillerVisibility")
end)
restoreCameraToNormal()
end
end
