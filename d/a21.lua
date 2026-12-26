-- RICK module: InitArmVisuals (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local setOpt = E.setOpt
return function()
local armOriginalSizes = {}
local chamsOriginals = {}
local chamsSurfaceAppearances = {}
local chamsTextures = {}
local cameraRef = workspace.CurrentCamera
local function isHandPart(part)
local n = string.lower(part.Name)
local p = string.lower(part.Parent and part.Parent.Name or "")
if n == "humanoidrootpart" or n == "camera" then
return false
end
if string.find(n, "handle") or string.find(p, "handle") then
return false
end
if string.find(n, "spear") or string.find(p, "spear") then
return false
end
if string.find(n, "knife") or string.find(p, "knife") then
return false
end
if string.find(n, "blade") or string.find(p, "blade") then
return false
end
if string.find(n, "weapon") or string.find(p, "weapon") then
return false
end
if string.find(n, "gun") or string.find(p, "gun") then
return false
end
if string.find(n, "bat") or string.find(p, "bat") then
return false
end
if string.find(n, "arm") or string.find(p, "arm") then
return true
end
if string.find(n, "hand") or string.find(p, "hand") then
return true
end
if string.find(n, "glove") or string.find(p, "glove") then
return true
end
if string.find(n, "sleeve") or string.find(p, "sleeve") then
return true
end
if string.find(n, "wrist") or string.find(p, "wrist") then
return true
end
if string.find(n, "finger") or string.find(p, "finger") then
return true
end
return false
end
local function restoreChamsPart(part)
if not part then
return
end
local orig = chamsOriginals[part]
if orig then
pcall(function()
if part.Parent then
part.Color = orig.Color
part.Material = orig.Material
part.Transparency = orig.Transparency
part.Reflectance = orig.Reflectance
if part:IsA("MeshPart") and orig.TextureID then
part.TextureID = orig.TextureID
end
local sMesh = part:FindFirstChildOfClass("SpecialMesh")
if sMesh and orig.MeshTextureId then
sMesh.TextureId = orig.MeshTextureId
end
end
end)
chamsOriginals[part] = nil
end
local sa = chamsSurfaceAppearances[part]
if sa and part and part.Parent then
pcall(function()
sa.Parent = part
end)
chamsSurfaceAppearances[part] = nil
end
local texList = chamsTextures[part]
if texList and part and part.Parent then
pcall(function()
for _, t in ipairs(texList) do
if t.Parent == part then
t.Transparency = 0
end
end
end)
chamsTextures[part] = nil
end
end
local function restoreAllChams()
for part, _ in pairs(chamsOriginals) do
restoreChamsPart(part)
end
for part, sa in pairs(chamsSurfaceAppearances) do
if sa and part and part.Parent then
pcall(function()
sa.Parent = part
end)
end
end
for part, texList in pairs(chamsTextures) do
if texList and part and part.Parent then
pcall(function()
for _, t in ipairs(texList) do
if t.Parent == part then
t.Transparency = 0
end
end
end)
end
end
table.clear(chamsOriginals)
table.clear(chamsSurfaceAppearances)
table.clear(chamsTextures)
end
local function restoreAllArmStretch()
for part, origSize in pairs(armOriginalSizes) do
if part and part.Parent then
pcall(function()
part.Size = origSize
end)
end
end
table.clear(armOriginalSizes)
end
local cachedArmVm = nil
local cachedArmChar = nil
local cachedArmAffectWeapon = nil
local lastArmPartsScan = 0
local cachedHandsParts = {}
local cachedVmWeaponParts = {}
local cachedCharWeaponParts = {}
local pooledChamTargets = {}
local function updateVisuals()
local isArmStretch = Crown.Settings["Killer Arm Visuals_Arm Stretch"] == true
local isChams = Crown.Settings["Killer Arm Visuals_Material Chams"] == true
if not isArmStretch and next(armOriginalSizes) ~= nil then
restoreAllArmStretch()
end
if
not isChams and (
next(chamsOriginals) ~= nil
or next(chamsSurfaceAppearances) ~= nil
or next(chamsTextures) ~= nil
)
then
restoreAllChams()
end
if not isArmStretch and not isChams then
return
end
cameraRef = workspace.CurrentCamera
if not cameraRef then
return
end
local vm = cameraRef:FindFirstChild("VM")
or cameraRef:FindFirstChild("ViewModel")
or cameraRef:FindFirstChild("Viewmodel")
if not vm then
cachedArmVm = nil
return
end
local affectWeapon = Crown.Settings["Killer Arm Visuals_Affect Weapon"] == true
local char = affectWeapon and LocalPlayer.Character or nil
local now = os.clock()
if
vm ~= cachedArmVm
or char ~= cachedArmChar
or affectWeapon ~= cachedArmAffectWeapon
or (now - lastArmPartsScan) >= 1.0
then
cachedArmVm = vm
cachedArmChar = char
cachedArmAffectWeapon = affectWeapon
lastArmPartsScan = now
table.clear(cachedHandsParts)
table.clear(cachedVmWeaponParts)
for _, desc in ipairs(vm:GetDescendants()) do
if desc:IsA("BasePart") then
local n = string.lower(desc.Name)
if n ~= "humanoidrootpart" and n ~= "camera" and not string.find(n, "root") then
if isHandPart(desc) then
table.insert(cachedHandsParts, desc)
else
table.insert(cachedVmWeaponParts, desc)
end
end
end
end
table.clear(cachedCharWeaponParts)
if affectWeapon and char then
for _, item in ipairs(char:GetChildren()) do
if item:IsA("Tool") or item.Name == "Spear" or item.Name == "Knife" or item.Name == "Weapon" then
for _, desc in ipairs(item:GetDescendants()) do
if desc:IsA("BasePart") and not string.find(string.lower(desc.Name), "root") then
table.insert(cachedCharWeaponParts, desc)
end
end
end
end
end
end
if not affectWeapon then
for _, part in ipairs(cachedVmWeaponParts) do
if part.Parent and (chamsOriginals[part] or chamsSurfaceAppearances[part] or chamsTextures[part]) then
restoreChamsPart(part)
end
end
end
if isArmStretch then
local lenMult = math.clamp(tonumber(Crown.Settings["Killer Arm Visuals_Arm Length"]) or 1.0, 0.5, 3.0)
local thickMult =
math.clamp(tonumber(Crown.Settings["Killer Arm Visuals_Arm Thickness"]) or 1.0, 0.2, 2.0)
for _, part in ipairs(cachedHandsParts) do
if part.Parent then
if not armOriginalSizes[part] then
armOriginalSizes[part] = part.Size
end
local orig = armOriginalSizes[part]
local targetSize = Vector3.new(orig.X * thickMult, orig.Y * lenMult, orig.Z * thickMult)
if (part.Size - targetSize).Magnitude > 0.001 then
part.Size = targetSize
end
end
end
end
if isChams then
local targets = pooledChamTargets
table.clear(targets)
for _, p in ipairs(cachedHandsParts) do
if p.Parent then
table.insert(targets, p)
end
end
if affectWeapon then
for _, p in ipairs(cachedVmWeaponParts) do
if p.Parent then
table.insert(targets, p)
end
end
for _, p in ipairs(cachedCharWeaponParts) do
if p.Parent then
table.insert(targets, p)
end
end
end
local matIdx = tonumber(Crown.Settings["Killer Arm Visuals_Chams Material"]) or 1
local matNames = { "ForceField", "Glass", "Neon" }
local matEnum = Enum.Material[matNames[matIdx] or "ForceField"] or Enum.Material.ForceField
local transVal =
math.clamp((tonumber(Crown.Settings["Killer Arm Visuals_Chams Transparency"]) or 75) / 100, 0, 1)
local colVal = Crown.Settings["Killer Arm Visuals_Chams Color_Color"] or Color3.fromRGB(255, 255, 255)
for _, part in ipairs(targets) do
if not chamsOriginals[part] then
local sMesh = part:FindFirstChildOfClass("SpecialMesh")
chamsOriginals[part] = {
Color = part.Color,
Material = part.Material,
Transparency = part.Transparency,
Reflectance = part.Reflectance,
TextureID = part:IsA("MeshPart") and part.TextureID or nil,
MeshTextureId = sMesh and sMesh.TextureId or nil,
WasInvisible = (part.Transparency >= 0.98),
}
end
local orig = chamsOriginals[part]
if not orig.WasInvisible then
local pName = string.lower(part.Name)
local isMesh = part:IsA("MeshPart") or (part:FindFirstChildOfClass("SpecialMesh") ~= nil)
if not isMesh and (pName == "left arm" or pName == "right arm") then
part.Transparency = 1
else
local sa = part:FindFirstChildOfClass("SurfaceAppearance")
if sa and not chamsSurfaceAppearances[part] then
chamsSurfaceAppearances[part] = sa
sa.Parent = nil
end
local texs = {}
for _, ch in ipairs(part:GetChildren()) do
if ch:IsA("Decal") or ch:IsA("Texture") then
table.insert(texs, ch)
ch.Transparency = 1
end
end
if #texs > 0 and not chamsTextures[part] then
chamsTextures[part] = texs
end
if part:IsA("MeshPart") and part.TextureID ~= "" then
part.TextureID = ""
end
local sMesh = part:FindFirstChildOfClass("SpecialMesh")
if sMesh and sMesh.TextureId ~= "" then
sMesh.TextureId = ""
end
part.Material = matEnum
part.Color = colVal
part.Transparency = transVal
part.Reflectance = 0
end
end
end
end
end
local renderConn = RunService.RenderStepped:Connect(function()
local isEnabled = Crown.Settings["Killer Arm Visuals_Enabled"] == true
if not isEnabled then
if next(armOriginalSizes) ~= nil then
restoreAllArmStretch()
end
if next(chamsOriginals) ~= nil or next(chamsSurfaceAppearances) ~= nil or next(chamsTextures) ~= nil then
restoreAllChams()
end
return
end
updateVisuals()
end)
table.insert(Crown.Connections, renderConn)
function Crown.ToggleKillerArmVisuals(state)
setOpt("Killer Arm Visuals_Enabled", state)
if not state then
restoreAllArmStretch()
restoreAllChams()
end
end
end
