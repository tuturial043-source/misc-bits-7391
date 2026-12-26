-- RICK module: InitEnvOverrides (auto-split)
local E = ...
local Camera = E.Camera or workspace.CurrentCamera
local Crown = E.Crown
local Lighting = E.Lighting
local LocalPlayer = E.LocalPlayer
local isSettingActive = E.isSettingActive
pcall(function() workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera or Camera end) end)
return function()
local Lighting = game:GetService("Lighting")
local isApplyingEnvLighting = false
local isApplyingFov = false
local origCameraFov = (workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70
local origLighting = {
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
FogStart = Lighting.FogStart,
FogColor = Lighting.FogColor,
GlobalShadows = Lighting.GlobalShadows,
ExposureCompensation = Lighting.ExposureCompensation,
EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
}
local origAtmosphere = {}
local function registerAtmosphere(obj)
if obj and obj:IsA("Atmosphere") and not origAtmosphere[obj] then
origAtmosphere[obj] = {
Density = obj.Density,
Offset = obj.Offset,
Haze = obj.Haze,
Glare = obj.Glare,
Color = obj.Color,
Decay = obj.Decay,
}
end
end
local origGameCC = {}
pcall(function()
local oldCC = Lighting:FindFirstChild("MinimalistUI_CC")
if oldCC then
oldCC:Destroy()
end
end)
local function registerGameCC(obj)
if obj and obj:IsA("ColorCorrectionEffect") and not origGameCC[obj] then
origGameCC[obj] = {
Brightness = obj.Brightness,
Contrast = obj.Contrast,
Saturation = obj.Saturation,
TintColor = obj.TintColor,
Enabled = obj.Enabled,
}
end
end
local origDof = {}
local function registerDof(obj)
if obj and obj:IsA("DepthOfFieldEffect") and not origDof[obj] then
origDof[obj] = {
Enabled = obj.Enabled,
FarIntensity = obj.FarIntensity,
NearIntensity = obj.NearIntensity,
InFocusRadius = obj.InFocusRadius,
FocusDistance = obj.FocusDistance,
}
end
end
local function scanLightingAndCamera()
for _, desc in ipairs(Lighting:GetDescendants()) do
registerAtmosphere(desc)
registerGameCC(desc)
registerDof(desc)
end
local cam = workspace.CurrentCamera or Camera
if cam then
for _, desc in ipairs(cam:GetDescendants()) do
registerGameCC(desc)
registerDof(desc)
end
end
end
scanLightingAndCamera()
local origMaxZoom = LocalPlayer and LocalPlayer.CameraMaxZoomDistance or 128
local origMinZoom = LocalPlayer and LocalPlayer.CameraMinZoomDistance or 0.5
local function isFullBrightActive()
return (Crown.Settings["Environment Overrides_Enabled"] == true)
and (
Crown.Settings["Environment Overrides_Full Bright"] == true
or Crown.Settings["Full Bright"] == true
)
end
local function isNoFogActive()
return (Crown.Settings["Environment Overrides_Enabled"] == true)
and (Crown.Settings["Environment Overrides_No Fog"] == true or Crown.Settings["No Fog"] == true)
end
local function isNoDofActive()
return (Crown.Settings["Environment Overrides_Enabled"] == true)
and (
Crown.Settings["Environment Overrides_No Depth of Field (DOF)"] == true
or Crown.Settings["No Depth of Field (DOF)"] == true
)
end
local function isEnvFovActive()
if Crown.Settings["Environment Overrides_Enabled"] ~= true then
return false
end
if Crown.Settings["Environment Overrides_FOV_Enabled"] == false then
return false
end
return true
end
Crown.IsEnvFovActive = isEnvFovActive
local function getTargetFov()
local fovVal = Crown.Settings["Environment Overrides_Field of View"]
if fovVal == nil then
fovVal = Crown.Settings["Field of View"]
end
if fovVal == nil then
fovVal = 96
end
return math.clamp(tonumber(fovVal) or 96, 40, 120)
end
local lightChangedConn = Lighting.Changed:Connect(function(prop)
if isApplyingEnvLighting or Crown._Unloaded or Crown._Teleporting then
return
end
local fb = isFullBrightActive()
local nf = isNoFogActive()
if
prop == "Ambient"
or prop == "OutdoorAmbient"
or prop == "Brightness"
or prop == "ClockTime"
or prop == "GlobalShadows"
or prop == "ExposureCompensation"
or prop == "EnvironmentDiffuseScale"
or prop == "EnvironmentSpecularScale"
then
if not fb then
pcall(function()
origLighting[prop] = Lighting[prop]
end)
end
elseif prop == "FogEnd" or prop == "FogStart" then
if not fb and not nf then
pcall(function()
origLighting[prop] = Lighting[prop]
end)
end
end
end)
table.insert(Crown.Connections, lightChangedConn)
local lightDescConn = Lighting.DescendantAdded:Connect(function(desc)
if Crown._Unloaded or Crown._Teleporting then
return
end
registerAtmosphere(desc)
registerGameCC(desc)
registerDof(desc)
end)
table.insert(Crown.Connections, lightDescConn)
local trackedFocus = nil
local trackedVelocity = Vector3.zero
local visualShift = Vector3.zero
local lastTargetFocus = nil
local lastTargetTime = os.clock()
local function restoreCleanCameraMatrix(cam)
if not cam then
return
end
local cf = cam.CFrame
if cf.X == cf.X and cf.Y == cf.Y and cf.Z == cf.Z then
local r = cf.RightVector
local u = cf.UpVector
if r.Magnitude > 0.01 and u.Magnitude > 0.01 then
cam.CFrame = CFrame.fromMatrix(cf.Position, r.Unit, u.Unit)
end
end
end
local function restoreLightingProperties(restoreFb, restoreFog, restoreDof)
isApplyingEnvLighting = true
pcall(function()
if restoreFb then
Lighting.Ambient = origLighting.Ambient
Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
Lighting.Brightness = origLighting.Brightness
Lighting.ClockTime = origLighting.ClockTime
Lighting.GlobalShadows = origLighting.GlobalShadows
Lighting.ExposureCompensation = origLighting.ExposureCompensation
Lighting.EnvironmentDiffuseScale = origLighting.EnvironmentDiffuseScale
Lighting.EnvironmentSpecularScale = origLighting.EnvironmentSpecularScale
for cc, props in pairs(origGameCC) do
if cc and cc.Parent then
cc.Brightness = props.Brightness
cc.Contrast = props.Contrast
cc.Saturation = props.Saturation
cc.TintColor = props.TintColor
cc.Enabled = props.Enabled
end
end
end
if restoreFog then
Lighting.FogEnd = origLighting.FogEnd
Lighting.FogStart = origLighting.FogStart
end
if
(restoreFb or restoreFog)
and not isFullBrightActive()
and not isNoFogActive()
then
for child, props in pairs(origAtmosphere) do
if child and child.Parent then
child.Density = props.Density
child.Offset = props.Offset
child.Haze = props.Haze
child.Glare = props.Glare
child.Color = props.Color
child.Decay = props.Decay
end
end
end
if restoreDof then
for dof, props in pairs(origDof) do
if dof and dof.Parent then
dof.Enabled = props.Enabled
dof.FarIntensity = props.FarIntensity
dof.NearIntensity = props.NearIntensity
dof.InFocusRadius = props.InFocusRadius
dof.FocusDistance = props.FocusDistance
end
end
end
end)
isApplyingEnvLighting = false
end
local lastEnvState = false
local lastFullBright = false
local lastNoFog = false
local lastInfZoom = false
local lastNoDof = false
local lastFovActive = false
local lastAspectActive = false
local zoomBaselineCaptured = false
Crown.RestoreEnvironment = function()
local cam = workspace.CurrentCamera or Camera
if cam then
if lastFovActive then
isApplyingFov = true
pcall(function()
cam.FieldOfView = origCameraFov or 70
end)
isApplyingFov = false
lastFovActive = false
end
if lastAspectActive then
restoreCleanCameraMatrix(cam)
lastAspectActive = false
end
end
restoreLightingProperties(true, true, true)
if lastInfZoom and LocalPlayer then
pcall(function()
LocalPlayer.CameraMaxZoomDistance = origMaxZoom
LocalPlayer.CameraMinZoomDistance = origMinZoom
end)
lastInfZoom = false
zoomBaselineCaptured = false
end
if visualShift and visualShift.Magnitude > 0.001 then
pcall(function()
if cam then
cam.CFrame = cam.CFrame - visualShift
cam.Focus = cam.Focus - visualShift
end
end)
end
visualShift = Vector3.zero
trackedFocus = nil
trackedVelocity = Vector3.zero
lastTargetFocus = nil
end
local STIFFNESS_BIND_NAME = "Crown_CameraStiffness"
pcall(function()
Crown.UnbindRender(STIFFNESS_BIND_NAME)
end)
Crown.BindRender(STIFFNESS_BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
if Crown._Unloaded or Crown._Teleporting then
return
end
local frameDt = math.clamp(dt, 0.001, 0.05)
local cam = workspace.CurrentCamera or Camera
if not cam or cam.CameraType == Enum.CameraType.Scriptable then
trackedFocus = nil
trackedVelocity = Vector3.zero
visualShift = Vector3.zero
return
end
local isEnvOn = (Crown.Settings["Environment Overrides_Enabled"] == true)
local isStiffOn = (Crown.Settings["Environment Overrides_Camera Stiffness_Enabled"] == true)
or (Crown.Settings["Environment Overrides_Camera Stiffness Adjustment"] == true)
local camStiff = isEnvOn and isStiffOn
local stiffnessVal = tonumber(Crown.Settings["Environment Overrides_Camera Stiffness_Value"])
or tonumber(Crown.Settings["Environment Overrides_Camera Stiffness"])
or 0.50
if stiffnessVal > 1.0 then
stiffnessVal = math.clamp(stiffnessVal / 20.0, 0.00, 1.00)
end
local s = math.clamp(stiffnessVal, 0.00, 1.00)
local character = LocalPlayer and LocalPlayer.Character
local rootPart = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not character or not rootPart or not humanoid or humanoid.Health <= 0 then
trackedFocus = nil
trackedVelocity = Vector3.zero
visualShift = Vector3.zero
return
end
local rawFocus = cam.Focus.Position
local now = os.clock()
local charSpeed = 0
if lastTargetFocus and lastTargetTime then
local timeDelta = math.max(now - lastTargetTime, 0.001)
local moveDisplacement = Vector3.new(rawFocus.X - lastTargetFocus.X, 0, rawFocus.Z - lastTargetFocus.Z)
charSpeed = moveDisplacement.Magnitude / timeDelta
end
lastTargetFocus = rawFocus
lastTargetTime = now
if not trackedFocus or (trackedFocus - rawFocus).Magnitude > 25.0 then
trackedFocus = rawFocus
trackedVelocity = Vector3.zero
visualShift = Vector3.zero
return
end
if not camStiff or s >= 0.999 then
if visualShift.Magnitude > 0.001 then
local decay = math.exp(-28.0 * frameDt)
visualShift = visualShift * decay
trackedFocus = rawFocus + visualShift
trackedVelocity = Vector3.zero
cam.CFrame = cam.CFrame + visualShift
cam.Focus = cam.Focus + visualShift
else
visualShift = Vector3.zero
trackedFocus = rawFocus
trackedVelocity = Vector3.zero
end
return
end
local u = 1.00 - s
local baseMaxLag = 7.5 * math.pow(u, 1.10)
local effectiveMaxLag = baseMaxLag
local currentOffset = Vector3.new(trackedFocus.X - rawFocus.X, 0, trackedFocus.Z - rawFocus.Z)
local isMoving = charSpeed > 1.2 or humanoid.MoveDirection.Magnitude > 0.05
local pursuitOmega
if isMoving then
pursuitOmega = math.clamp(32.0 / math.max(effectiveMaxLag, 0.5), 4.5, 45.0)
else
pursuitOmega = 14.0
end
local h = pursuitOmega * frameDt
local expTerm = math.exp(-h)
local c1 = (1 + h) * expTerm
local c2 = frameDt * expTerm
local c3 = -pursuitOmega * h * expTerm
local c4 = (1 - h) * expTerm
local newOffset = currentOffset * c1 + trackedVelocity * c2
local newVel = currentOffset * c3 + trackedVelocity * c4
local offsetDist = newOffset.Magnitude
if offsetDist > effectiveMaxLag and offsetDist > 0.001 then
local radialDir = newOffset / offsetDist
newOffset = radialDir * effectiveMaxLag
local radialV = newVel:Dot(radialDir)
if radialV > 0 then
newVel = newVel - radialDir * radialV
end
end
trackedVelocity = Vector3.new(newVel.X, 0, newVel.Z)
trackedFocus = Vector3.new(rawFocus.X + newOffset.X, rawFocus.Y, rawFocus.Z + newOffset.Z)
visualShift = trackedFocus - rawFocus
cam.CFrame = cam.CFrame + visualShift
cam.Focus = cam.Focus + visualShift
end)
local boundFovCam = nil
local boundFovConn = nil
local boundCamDescConn = nil
local function bindCameraSignals(cam)
if cam == boundFovCam then
return
end
if boundFovConn then
pcall(function()
boundFovConn:Disconnect()
end)
boundFovConn = nil
end
if boundCamDescConn then
pcall(function()
boundCamDescConn:Disconnect()
end)
boundCamDescConn = nil
end
boundFovCam = cam
if not cam then
return
end
for _, desc in ipairs(cam:GetDescendants()) do
registerGameCC(desc)
registerDof(desc)
end
boundCamDescConn = cam.DescendantAdded:Connect(function(desc)
if Crown._Unloaded or Crown._Teleporting then
return
end
registerGameCC(desc)
registerDof(desc)
end)
boundFovConn = cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
if isApplyingFov or Crown._Unloaded or Crown._Teleporting then
return
end
if isEnvFovActive() then
local targetFov = getTargetFov()
if math.abs(cam.FieldOfView - targetFov) > 0.01 then
isApplyingFov = true
cam.FieldOfView = targetFov
isApplyingFov = false
end
else
local cur = cam.FieldOfView
if cur and cur >= 40 and cur <= 120 then
origCameraFov = cur
end
end
end)
end
bindCameraSignals(workspace.CurrentCamera or Camera)
local FULLBRIGHT_AMBIENT = Color3.fromRGB(195, 195, 195)
local lastScanTick = 0
pcall(function()
Crown.UnbindRender("Crown_EnvCamera")
end)
Crown.BindRender("Crown_EnvCamera", Enum.RenderPriority.Camera.Value + 10, function()
if Crown._Unloaded or Crown._Teleporting then
return
end
local cam = workspace.CurrentCamera or Camera
if not cam then
return
end
if cam ~= boundFovCam then
bindCameraSignals(cam)
end
if lastAspectActive then
restoreCleanCameraMatrix(cam)
end
local isEnabled = (Crown.Settings["Environment Overrides_Enabled"] == true)
local now = tick()
if isEnabled and (now - lastScanTick > 5.0) then
lastScanTick = now
scanLightingAndCamera()
end
local fovActive = isEnvFovActive()
if fovActive then
local fovVal = getTargetFov()
if math.abs(cam.FieldOfView - fovVal) > 0.01 then
isApplyingFov = true
cam.FieldOfView = fovVal
isApplyingFov = false
end
lastFovActive = true
elseif lastFovActive then
lastFovActive = false
isApplyingFov = true
cam.FieldOfView = origCameraFov or 70
isApplyingFov = false
end
if isEnabled then
local fullBright = isFullBrightActive()
local noFog = isNoFogActive()
if fullBright then
isApplyingEnvLighting = true
if Lighting.Ambient ~= FULLBRIGHT_AMBIENT then
Lighting.Ambient = FULLBRIGHT_AMBIENT
end
if Lighting.OutdoorAmbient ~= FULLBRIGHT_AMBIENT then
Lighting.OutdoorAmbient = FULLBRIGHT_AMBIENT
end
if Lighting.Brightness ~= 2 then
Lighting.Brightness = 2
end
if Lighting.ClockTime ~= 14 then
Lighting.ClockTime = 14
end
if Lighting.GlobalShadows ~= false then
Lighting.GlobalShadows = false
end
if Lighting.ExposureCompensation < 0 then
Lighting.ExposureCompensation = 0
end
if Lighting.EnvironmentDiffuseScale ~= 0 then
Lighting.EnvironmentDiffuseScale = 0
end
if Lighting.EnvironmentSpecularScale ~= 0 then
Lighting.EnvironmentSpecularScale = 0
end
if not noFog and Lighting.FogEnd < 100000 then
Lighting.FogEnd = 100000
end
for child in pairs(origAtmosphere) do
if child and child.Parent then
if child.Density ~= 0 then
child.Density = 0
end
if child.Haze ~= 0 then
child.Haze = 0
end
if child.Glare ~= 0 then
child.Glare = 0
end
end
end
for cc in pairs(origGameCC) do
if cc and cc.Parent and cc.Enabled then
if cc.Brightness < 0 then
cc.Brightness = 0
end
if cc.TintColor.R < 0.75 or cc.TintColor.G < 0.75 or cc.TintColor.B < 0.75 then
cc.TintColor = Color3.fromRGB(255, 255, 255)
end
end
end
isApplyingEnvLighting = false
lastFullBright = true
elseif lastFullBright then
lastFullBright = false
restoreLightingProperties(true, not noFog, false)
end
if noFog then
isApplyingEnvLighting = true
if Lighting.FogEnd ~= 1000000 then
Lighting.FogEnd = 1000000
end
if Lighting.FogStart ~= 0 then
Lighting.FogStart = 0
end
for child in pairs(origAtmosphere) do
if child and child.Parent then
if child.Density ~= 0 then
child.Density = 0
end
if child.Haze ~= 0 then
child.Haze = 0
end
if child.Glare ~= 0 then
child.Glare = 0
end
end
end
isApplyingEnvLighting = false
lastNoFog = true
elseif lastNoFog then
lastNoFog = false
restoreLightingProperties(false, true, false)
end
local infZoom = isSettingActive("Environment Overrides", "Infinite Zoom")
if infZoom and LocalPlayer then
if not zoomBaselineCaptured then
zoomBaselineCaptured = true
if LocalPlayer.CameraMaxZoomDistance < 100000 then
origMaxZoom = LocalPlayer.CameraMaxZoomDistance
end
origMinZoom = LocalPlayer.CameraMinZoomDistance
end
if LocalPlayer.CameraMaxZoomDistance < 100000 then
LocalPlayer.CameraMaxZoomDistance = 1000000
LocalPlayer.CameraMinZoomDistance = 0.5
end
lastInfZoom = true
elseif lastInfZoom and LocalPlayer then
lastInfZoom = false
zoomBaselineCaptured = false
LocalPlayer.CameraMaxZoomDistance = origMaxZoom
LocalPlayer.CameraMinZoomDistance = origMinZoom
end
local noDof = isNoDofActive()
if noDof then
for dof in pairs(origDof) do
if dof and dof.Parent and dof.Enabled then
dof.Enabled = false
dof.FarIntensity = 0
dof.NearIntensity = 0
end
end
lastNoDof = true
elseif lastNoDof then
lastNoDof = false
restoreLightingProperties(false, false, true)
end
lastEnvState = true
elseif lastEnvState then
lastEnvState = false
lastFullBright = false
lastNoFog = false
lastNoDof = false
restoreLightingProperties(true, true, true)
if lastInfZoom and LocalPlayer then
lastInfZoom = false
zoomBaselineCaptured = false
LocalPlayer.CameraMaxZoomDistance = origMaxZoom
LocalPlayer.CameraMinZoomDistance = origMinZoom
end
end
end)
pcall(function()
Crown.UnbindRender("Crown_AspectRatio")
end)
Crown.BindRender("Crown_AspectRatio", Enum.RenderPriority.Camera.Value + 20, function()
if Crown._Unloaded or Crown._Teleporting then
return
end
local cam = workspace.CurrentCamera or Camera
if not cam then
return
end
local isEnabled = (Crown.Settings["Environment Overrides_Enabled"] == true)
if not isEnabled then
if lastAspectActive then
lastAspectActive = false
restoreCleanCameraMatrix(cam)
end
return
end
local aspectVal = Crown.Settings["Environment Overrides_Aspect Ratio"]
if aspectVal == nil then
aspectVal = Crown.Settings["Aspect Ratio"]
end
aspectVal = tonumber(aspectVal) or 1.0
if math.abs(aspectVal - 1.0) > 0.01 then
local cf = cam.CFrame
if cf.X == cf.X and cf.Y == cf.Y and cf.Z == cf.Z then
local r = cf.RightVector
local u = cf.UpVector
if r.Magnitude > 0.01 and u.Magnitude > 0.01 then
local cleanCF = CFrame.fromMatrix(cf.Position, r.Unit, u.Unit)
local scaleY = math.clamp(aspectVal, 0.1, 3.0)
cam.CFrame = cleanCF * CFrame.new(0, 0, 0, 1, 0, 0, 0, scaleY, 0, 0, 0, 1)
lastAspectActive = true
end
end
elseif lastAspectActive then
lastAspectActive = false
restoreCleanCameraMatrix(cam)
end
end)
Crown.RefreshEspWorld = function()
Crown._cachedMap = nil
lastMapCheck = 0
if markBotDirty then
pcall(markBotDirty)
end
end
end
