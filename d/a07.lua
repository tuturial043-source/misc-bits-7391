-- RICK module: InitCustomization (auto-split)
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local isKiller = E.isKiller
local isSettingActive = E.isSettingActive
return function()
local origCharProps = {}
local isCustomized = false
local function restoreCharacter()
for part, props in pairs(origCharProps) do
if part and part.Parent then
pcall(function()
part.Color = props.Color
part.Material = props.Material
part.Transparency = props.Transparency
end)
end
end
table.clear(origCharProps)
isCustomized = false
end
Crown.RestoreCharacter = restoreCharacter
local custMaterials = {
[1] = Enum.Material.SmoothPlastic,
[2] = Enum.Material.Neon,
[3] = Enum.Material.ForceField,
[4] = Enum.Material.Glass,
}
local charPartsCache, charPartsChar, charPartsAt, charPartsAcc = nil, nil, 0, nil
local charConn = RunService.RenderStepped:Connect(function()
if isKiller(LocalPlayer) then
if isCustomized then
restoreCharacter()
end
return
end
local customizerEnabled = Crown.Settings["Player Customizer_Enabled"] == true
if not customizerEnabled and not isCustomized then
return
end
local char = LocalPlayer and (LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name))
if not char then
return
end
if customizerEnabled then
isCustomized = true
local isRainbow = isSettingActive("Player Customizer", "Rainbow") == true
local transVal = tonumber(Crown.Settings["Player Customizer_Body Transparency"]) or 0
local trans = math.clamp(transVal / 100, 0, 1)
local matIdx = Crown.Settings["Choice_SmoothPlastic_Neon_ForceField_Glass"] or 1
local chosenMat = custMaterials[matIdx] or Enum.Material.SmoothPlastic
local affectAcc = isSettingActive("Player Customizer", "Apply To Accessories")
local finalColor
if isRainbow then
local speed = tonumber(Crown.Settings["Player Customizer_Rainbow Speed"]) or 5
local hue = (tick() * (speed / 5)) % 1
finalColor = Color3.fromHSV(hue, 0.9, 1.0)
else
finalColor = Color3.fromRGB(255, 255, 255)
local cv = Crown.Settings["Player Customizer_Body Color Tint_Color"]
if typeof(cv) == "Color3" then
finalColor = cv
elseif type(cv) == "table" and #cv >= 3 then
finalColor = Color3.new(cv[1], cv[2], cv[3])
end
end
local nowC = os.clock()
if charPartsChar ~= char or charPartsAcc ~= affectAcc or not charPartsCache or (nowC - charPartsAt) > 0.5 then
charPartsChar, charPartsAcc, charPartsAt = char, affectAcc, nowC
charPartsCache = {}
for _, child in ipairs(char:GetChildren()) do
if child:IsA("BasePart") then
local lName = child.Name:lower()
if
child.Name ~= "HumanoidRootPart"
and child.Name ~= "RootPart"
and not child.Name:find("Root")
and not lName:find("inter")
and not lName:find("hitbox")
and not lName:find("collider")
and not lName:find("sensor")
and not lName:find("prompt")
then
charPartsCache[#charPartsCache + 1] = child
end
elseif affectAcc and child:IsA("Accessory") then
local handle = child:FindFirstChildWhichIsA("BasePart")
if handle and handle.Name ~= "HumanoidRootPart" then
charPartsCache[#charPartsCache + 1] = handle
end
end
end
end
for i = 1, #charPartsCache do
local part = charPartsCache[i]
if part.Parent then
if not origCharProps[part] then
origCharProps[part] = { Color = part.Color, Material = part.Material, Transparency = part.Transparency }
end
if part.Color ~= finalColor then
part.Color = finalColor
end
if part.Material ~= chosenMat then
part.Material = chosenMat
end
if part.Transparency ~= trans then
part.Transparency = trans
end
end
end
else
if isCustomized then
restoreCharacter()
end
end
end)
table.insert(Crown.Connections, charConn)
if LocalPlayer then
local charAddedConn = LocalPlayer.CharacterAdded:Connect(function()
table.clear(origCharProps)
isCustomized = false
end)
table.insert(Crown.Connections, charAddedConn)
end
end
