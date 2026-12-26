-- RICK module: InitEspEngine (auto-split)
local E = ...
local Camera = E.Camera or workspace.CurrentCamera
local CollectionService = E.CollectionService
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ScreenGui = E.ScreenGui
local UserInputService = E.UserInputService
local getCustomName = E.getCustomName
local getEspFont = E.getEspFont
local getFillColor = E.getFillColor
local getFillTrans = E.getFillTrans
local getKillerArchetype = E.getKillerArchetype
local getKillerElo = E.getKillerElo
local getOutlineColor = E.getOutlineColor
local getOutlineTrans = E.getOutlineTrans
local getPlayerHooks = E.getPlayerHooks
local getPlayerItem = E.getPlayerItem
local getPlayerState = E.getPlayerState
local getPosition = E.getPosition
local getSurvivorElo = E.getSurvivorElo
local getTextColor = E.getTextColor
local getTextStrokeColor = E.getTextStrokeColor
local isGeneratorModel = E.isGeneratorModel
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local isMasterSwitchEnabled = E.isMasterSwitchEnabled
local isSettingActive = E.isSettingActive
local toColor3 = E.toColor3
pcall(function() workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() Camera = workspace.CurrentCamera or Camera end) end)
return function()
local EspContainer = Instance.new("Folder")
EspContainer.Name = "CrownEsp"
EspContainer.Parent = ScreenGui
Crown.EspContainer = EspContainer
local TagPool = {}
Crown.TagPool = TagPool
Crown.MapConnections = {}
local TracerContainer = Instance.new("Folder", EspContainer)
TracerContainer.Name = "Tracers"
local TracerPool = {}
local VaultBoxContainer = Instance.new("Folder", EspContainer)
VaultBoxContainer.Name = "VaultBoxes"
local function getOrCreateTracer(id)
local t = TracerPool[id]
if not t then
local f = Instance.new("Frame")
f.Name = "Tracer_" .. tostring(id)
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.BorderSizePixel = 0
f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
f.BackgroundTransparency = 0.3
f.ZIndex = 1
f.Visible = false
f.Parent = TracerContainer
TracerPool[id] = f
t = f
end
return t
end
local function getEspTextSize()
local v = tonumber(Crown.Settings and Crown.Settings["ESP Text Font_Text Size"])
if v then return math.clamp(math.floor(v + 0.5), 8, 30) end
local uis = game:GetService("UserInputService")
if uis.TouchEnabled and not uis.KeyboardEnabled then return 14 end
return 22
end
local function getOrCreateTag(id)
local entry = TagPool[id]
if not entry then
local label = Instance.new("TextLabel")
label.Name = "Tag_" .. tostring(id)
local tsz0 = getEspTextSize()
label.Size = UDim2.new(0, math.floor(tsz0 * 14.5), 0, math.floor(tsz0 * 3.2))
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.BackgroundTransparency = 1
label.BorderSizePixel = 0
label.Font = getEspFont()
label.TextSize = tsz0
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
label.TextStrokeTransparency = 0.1
label.RichText = true
label.Visible = false
label.ZIndex = 2
label.Parent = EspContainer
local highlight = nil
pcall(function()
highlight = Instance.new("Highlight")
highlight.Name = "Highlight_" .. tostring(id)
highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
highlight.FillColor = Color3.fromRGB(255, 255, 255)
highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
highlight.FillTransparency = 0.5
highlight.OutlineTransparency = 0.0
highlight.Enabled = false
highlight.Parent = EspContainer
end)
entry = {
Label = label,
Highlight = highlight,
Alpha = 0.0,
TargetAlpha = 0.0,
Adornee = nil,
HighlightEnabled = false,
FillColor = Color3.fromRGB(255, 255, 255),
FillTrans = 0.5,
OutlineColor = Color3.fromRGB(255, 255, 255),
OutlineTrans = 0.0,
HighlightColor = Color3.fromRGB(255, 255, 255),
HighlightTrans = 0.5,
TextColor = Color3.fromRGB(255, 255, 255),
TextStrokeColor = Color3.fromRGB(0, 0, 0),
LastText = "",
LastScreenX = -9999,
LastScreenY = -9999,
LastFont = nil,
LastVisible = false,
LastHlEnabled = false,
LastHlAdornee = nil,
LastFillColor = nil,
LastOutlineColor = nil,
LastFillTrans = -1,
LastOutlineTrans = -1,
LastTextTrans = -1,
LastStrokeTrans = -1,
LastTextColor = nil,
LastStrokeColor = nil,
FallbackBoxes = nil,
FallbackParts = nil,
LastFallbackVis = false,
IsVault = false,
CanUseHighlight = true,
LabelOnScreen = true,
HlAdornee = nil,
Prefix = string.match(tostring(id), "^([A-Z]+)_") or "",
}
TagPool[id] = entry
end
return entry
end
Crown._cachedMap = nil
local mapConnections = {}
local watchedGenAttrs = setmetatable({}, { __mode = "k" })
local cachedGenerators = {}
local cachedGates = {}
local cachedPallets = {}
local cachedHooks = {}
local cachedVaults = {}
local cachedVaultSet = {}
local watchedVaults = setmetatable({}, { __mode = "k" })
local vaultInfoCache = setmetatable({}, { __mode = "k" })
local vaultObjIds = setmetatable({}, { __mode = "k" })
local nextVaultObjId = 0
local cachedZombies = {}
local cachedBearTraps = {}
Crown._CachedGenerators = cachedGenerators
Crown._CachedMap = nil
local function hasFootstepVolume(inst)
if not inst then
return false
end
if typeof(inst) == "Instance" and inst:GetAttribute("FootstepVolume") ~= nil then
return true
end
if inst:FindFirstChild("FootstepVolume") then
return true
end
return false
end
local GEN_PROG_KEYS = { "RepairProgress", "Progress", "ActivationProgress" }
local GEN_PROG_KEYSET = { RepairProgress = true, Progress = true, ActivationProgress = true }
local GEN_MAX_KEYS = { "MaxRepairProgress", "MaxProgress" }
local GEN_REP_KEYS = { "PlayersRepairingCount", "RepairingCount" }
local GEN_REP_KEYSET = { PlayersRepairingCount = true, RepairingCount = true }
local GEN_CHILD_ATTRS = { "Value", "Progress", "RepairProgress" }
local NONE_SENTINEL = { mode = "none" }
local genProgSrcCache = setmetatable({}, { __mode = "k" })
local genProgScanAt = setmetatable({}, { __mode = "k" })
local genMaxSrcCache = setmetatable({}, { __mode = "k" })
local genMaxScanAt = setmetatable({}, { __mode = "k" })
local genRepSrcCache = setmetatable({}, { __mode = "k" })
local genRepScanAt = setmetatable({}, { __mode = "k" })
local function readCachedInstanceNumeric(root, keys, keySet, srcCache, scanAt, searchDescendants)
local cached = srcCache[root]
if cached then
if cached.mode == "attr" then
local v = cached.inst:GetAttribute(cached.key)
if v ~= nil then
return v
end
elseif cached.mode == "value" then
if cached.inst.Parent then
return cached.inst.Value
end
elseif cached.mode == "attrchild" then
if cached.inst.Parent then
local v = cached.inst:GetAttribute(cached.key)
if v ~= nil then
return v
end
end
elseif cached.mode == "none" then
if (tick() - (scanAt[root] or 0)) < 1.5 then
return nil
end
end
end
for _, k in ipairs(keys) do
local v = root:GetAttribute(k)
if v ~= nil then
srcCache[root] = { mode = "attr", inst = root, key = k }
return v
end
end
for _, k in ipairs(keys) do
local child = root:FindFirstChild(k)
if child then
if child:IsA("ValueBase") then
srcCache[root] = { mode = "value", inst = child }
return child.Value
end
for _, attrName in ipairs(GEN_CHILD_ATTRS) do
local av = child:GetAttribute(attrName)
if av ~= nil then
srcCache[root] = { mode = "attrchild", inst = child, key = attrName }
return av
end
end
end
end
if searchDescendants and root:IsA("Model") then
for _, c in ipairs(root:GetDescendants()) do
if keySet[c.Name] then
if c:IsA("ValueBase") then
srcCache[root] = { mode = "value", inst = c }
return c.Value
end
for _, attrName in ipairs(GEN_CHILD_ATTRS) do
local av = c:GetAttribute(attrName)
if av ~= nil then
srcCache[root] = { mode = "attrchild", inst = c, key = attrName }
return av
end
end
end
end
end
srcCache[root] = NONE_SENTINEL
scanAt[root] = tick()
return nil
end
local genLastPct = setmetatable({}, { __mode = "k" })
local function getGeneratorProgressCore(gen)
if not gen then
return 0
end
local rawVal =
readCachedInstanceNumeric(gen, GEN_PROG_KEYS, GEN_PROG_KEYSET, genProgSrcCache, genProgScanAt, true)
if rawVal == nil then
rawVal = gen:GetAttribute("RepairProgress")
end
if rawVal == nil then
local okA, attrs = pcall(function()
return gen:GetAttributes()
end)
if okA and type(attrs) == "table" then
for an, av in pairs(attrs) do
local l = string.lower(tostring(an))
if type(av) == "number" and (l:find("progress", 1, true) or l:find("percent", 1, true)
or (l:find("repair", 1, true) and not l:find("count", 1, true) and not l:find("player", 1, true))) then
rawVal = av
break
end
end
end
end
if rawVal == nil then
return nil
end
local num = tonumber(rawVal)
if not num then
return nil
end
local maxVal =
readCachedInstanceNumeric(gen, GEN_MAX_KEYS, GEN_PROG_KEYSET, genMaxSrcCache, genMaxScanAt, false)
local maxNum = tonumber(maxVal)
if maxNum and maxNum > 0 then
local ratio = num / maxNum
return math.clamp(math.floor(ratio * 100 + 0.5), 0, 100)
end
if num > 0 and num <= 1.01 then
return math.clamp(math.floor(num * 100 + 0.5), 0, 100)
end
if num > 1.01 then
return math.clamp(math.floor(num + 0.5), 0, 100)
end
return 0
end
local function getGeneratorProgress(gen)
local pc = Crown._GenPC
if not pc then
pc = setmetatable({}, { __mode = "k" })
Crown._GenPC = pc
end
local nowC = os.clock()
local rec = pc[gen]
if rec and (nowC - rec[1]) < 0.1 then
return rec[2]
end
local v = getGeneratorProgressCore(gen)
if v == nil then
v = genLastPct[gen] or 0
else
genLastPct[gen] = v
end
if rec then
rec[1] = nowC
rec[2] = v
else
pc[gen] = { nowC, v }
end
return v
end
local function isGeneratorCompleted(gen)
if not gen then
return false, 0
end
local rawRp = gen:GetAttribute("RepairProgress")
if rawRp ~= nil then
local rpNum = tonumber(rawRp)
if rpNum and rpNum >= 100 then
return true, 100
end
end
local pct = getGeneratorProgress(gen)
return (pct >= 100), pct
end
local function getPlayersRepairingCount(gen)
if not gen then
return 0
end
local rawVal = readCachedInstanceNumeric(gen, GEN_REP_KEYS, GEN_REP_KEYSET, genRepSrcCache, genRepScanAt, true)
if rawVal == nil then
return 0
end
return math.max(math.floor(tonumber(rawVal) or 0), 0)
end
_G.RICK_GEN_DIAG = function()
print("[RICK GEN DIAG] jumlah generator ter-cache:", #cachedGenerators)
for i, g in ipairs(cachedGenerators) do
print(("  #%d %s | progress=%s | completed=%s"):format(i, g:GetFullName(), tostring(getGeneratorProgress(g)), tostring((isGeneratorCompleted(g)))))
local okA, attrs = pcall(function()
return g:GetAttributes()
end)
if okA then
for k, v in pairs(attrs) do
print("     attr", k, v)
end
end
for _, c in ipairs(g:GetChildren()) do
if c:IsA("ValueBase") then
print("     value", c.Name, c.Value)
end
end
end
end
local canUseHasTag = pcall(function()
return CollectionService:HasTag(workspace, "_probe")
end)
local vaultCtx = {
NoAuraCount = 0,
Tier1Hl = {},
Tier2Hl = {},
GrantedHl = {},
DeadTagIds = {},
CompareDist = function(a, b)
return (a.Distance or 9999) < (b.Distance or 9999)
end,
}
Crown.EspDiagInfo = {}
_G.RICK_ESP_DIAG = function()
local function rgb(c)
return ("%d,%d,%d"):format(math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local mods = { "Killer ESP", "Survivor ESP", "Me ESP", "Generator ESP", "Exit Gate ESP", "Hook ESP",
"Pallet ESP", "Vaults ESP", "Bear Trap ESP", "Zombie ESP" }
for _, m in ipairs(mods) do
pcall(function()
print(("[RICK-ESP] %-14s on=%s silhouette=%s fill=%s outline=%s text=%s"):format(
m, tostring(Crown.Settings[m .. "_Enabled"] == true),
tostring(isSettingActive(m, "Highlight Silhouette") == true),
rgb(getFillColor(m)), rgb(getOutlineColor(m)), rgb(getTextColor(m))))
end)
end
pcall(function()
print("[RICK-ESP] Survivor 'Health State Colors' ON = fill/outline/text survivor DITIMPA warna sehat/luka: "
.. tostring(isSettingActive("Survivor ESP", "Health State Colors") == true))
end)
local di = Crown.EspDiagInfo
print(("[RICK-ESP] budget highlight: max=%s dipakai-pihak-lain=%s antri(t1=%s t2=%s) diberikan=%s"):format(
tostring(di.max), tostring(di.occupied), tostring(di.t1), tostring(di.t2), tostring(di.granted)))
local groups = {}
for _, e in pairs(TagPool) do
if e.Alpha and e.Alpha > 0.01 then
local key = tostring(e.TeamType)
local g = groups[key]
if not g then
g = { n = 0, want = 0, granted = 0, blocked = 0, fillBad = 0, textBad = 0, noBudget = {} }
groups[key] = g
end
g.n = g.n + 1
if e.HighlightEnabled == true then
g.want = g.want + 1
if e.CanUseHighlight == false then g.blocked = g.blocked + 1 end
if vaultCtx.GrantedHl[e] == true then
g.granted = g.granted + 1
if e.Highlight and e.Highlight.Enabled and e.FillColor and e.Highlight.FillColor ~= e.FillColor then
g.fillBad = g.fillBad + 1
end
elseif e.CanUseHighlight ~= false and #g.noBudget < 4 then
g.noBudget[#g.noBudget + 1] = (e.Adornee and e.Adornee.Name) or "?"
end
end
if e.Label and e.TextColor and e.Label.TextColor3 ~= e.TextColor then g.textBad = g.textBad + 1 end
end
end
for key, g in pairs(groups) do
print(("[RICK-ESP] %-9s n=%d minta-highlight=%d dapat=%d tak-bisa=%d warna-highlight-beda=%d warna-teks-beda=%d tanpa-jatah(contoh)=%s"):format(
key, g.n, g.want, g.granted, g.blocked, g.fillBad, g.textBad, table.concat(g.noBudget, "/")))
end
end
local function hasTagSafe(inst, tag)
if not canUseHasTag or not inst then
return false
end
return CollectionService:HasTag(inst, tag) == true
end
local function isPalletOrCharacterDesc(inst)
local cur = inst
local steps = 0
while cur and cur ~= workspace and cur ~= Crown._cachedMap and steps < 8 do
local ln = string.lower(cur.Name)
if string.find(ln, "pallet", 1, true) or hasTagSafe(cur, "pallet") then
return true
end
if
cur:IsA("Model")
and (Players:GetPlayerFromCharacter(cur) ~= nil or cur:FindFirstChildOfClass("Humanoid") ~= nil)
then
return true
end
cur = cur.Parent
steps = steps + 1
end
return false
end
local function isVaultMarkerChildName(lowerName)
return lowerName == "vaulttrigger"
or lowerName == "leapvaulttrigger"
or lowerName == "vaultpointinuse"
or lowerName == "vaultpoint"
or lowerName == "bottom"
or lowerName == "inviswall"
end
local function isNonHighlightVaultPartName(lowerName)
return string.find(lowerName, "trigger", 1, true) ~= nil
or lowerName == "inviswall"
or lowerName == "vaultpoint"
or string.find(lowerName, "spike", 1, true) ~= nil
or string.find(lowerName, "block", 1, true) ~= nil
or string.find(lowerName, "bamboozle", 1, true) ~= nil
or string.find(lowerName, "entity", 1, true) ~= nil
end
local function isContainerWindowVault(c)
if not c or not c.Parent or c == workspace or c == Crown._cachedMap then
return false
end
if not (c:IsA("Model") or c:IsA("Folder") or c:IsA("BasePart")) then
return false
end
local ln = string.lower(c.Name)
local isWinName = (ln == "window")
local hasWinTag = isWinName or hasTagSafe(c, "window")
local hasBoxTag = hasTagSafe(c, "vaultbox")
if not hasWinTag and not hasBoxTag then
return false
end
if isPalletOrCharacterDesc(c) then
return false
end
if hasWinTag then
if
hasTagSafe(c, "window")
or hasBoxTag
or c:FindFirstChild("VaultTrigger")
or c:FindFirstChild("LeapVaultTrigger")
or c:FindFirstChild("VaultPointInUse")
or c:FindFirstChild("VaultPoint", true)
or (c:FindFirstChild("Bottom") and c:FindFirstChild("inviswall"))
then
return true
end
elseif hasBoxTag then
return true
end
return false
end
local function resolveVaultContainer(desc)
if not desc or not desc.Parent or desc == workspace or desc == Crown._cachedMap then
return nil
end
local ln = string.lower(desc.Name)
local quickCandidate = (ln == "window")
or isVaultMarkerChildName(ln)
or hasTagSafe(desc, "window")
or hasTagSafe(desc, "vaultbox")
or hasTagSafe(desc, "VaultPoint")
if not quickCandidate then
return nil
end
if isPalletOrCharacterDesc(desc) then
return nil
end
if isContainerWindowVault(desc) then
if desc:IsA("BasePart") and desc.Parent and desc.Parent ~= workspace and desc.Parent ~= Crown._cachedMap then
local p = desc.Parent
if string.lower(p.Name) == "window" or hasTagSafe(p, "window") then
return p
end
end
return desc
end
local p1 = desc.Parent
if isContainerWindowVault(p1) then
return p1
end
local p2 = p1 and p1.Parent
if isContainerWindowVault(p2) then
return p2
end
if (ln == "vaulttrigger" or ln == "leapvaulttrigger") and desc:IsA("BasePart") then
if p1 and (p1 == Crown._cachedMap or p1 == workspace) then
return desc
elseif
p1
and p1 ~= Crown._cachedMap
and p1 ~= workspace
and (p1:IsA("Model") or p1:IsA("Folder"))
and (p1:FindFirstChild("Bottom") or p1:FindFirstChild("inviswall"))
and #p1:GetChildren() <= 40
then
return p1
end
return desc
end
return nil
end
local function addVaultContainer(vl)
if not vl or not vl.Parent or cachedVaultSet[vl] then
return
end
if isPalletOrCharacterDesc(vl) then
return
end
cachedVaultSet[vl] = true
table.insert(cachedVaults, vl)
if not watchedVaults[vl] then
watchedVaults[vl] = true
table.insert(
mapConnections,
vl.DescendantAdded:Connect(function()
vaultInfoCache[vl] = nil
end)
)
table.insert(
mapConnections,
vl.DescendantRemoving:Connect(function()
vaultInfoCache[vl] = nil
end)
)
end
end
local function removeVaultContainer(vl)
if not vl then
return
end
vaultInfoCache[vl] = nil
if cachedVaultSet[vl] then
cachedVaultSet[vl] = nil
for i = #cachedVaults, 1, -1 do
if cachedVaults[i] == vl then
table.remove(cachedVaults, i)
break
end
end
end
end
local function getVaultObjId(vl)
local id = vaultObjIds[vl]
if not id then
nextVaultObjId = nextVaultObjId + 1
id = nextVaultObjId
vaultObjIds[vl] = id
end
return id
end
local function getVaultVisualInfo(vl)
local info = vaultInfoCache[vl]
if info then
return info
end
local visibleParts = {}
local childHighlights = {}
local bottomPart = nil
local inviswallPart = nil
local triggerPart = nil
local anyPart = nil
local function inspectPart(p)
if not p:IsA("BasePart") then
return
end
if not anyPart then
anyPart = p
end
local ln = string.lower(p.Name)
if ln == "bottom" then
if not bottomPart then
bottomPart = p
end
table.insert(visibleParts, 1, p)
return
elseif ln == "inviswall" then
if not inviswallPart then
inviswallPart = p
end
return
elseif ln == "vaulttrigger" or ln == "leapvaulttrigger" or ln == "vaultpointinuse" then
if not triggerPart then
triggerPart = p
end
return
end
if not isNonHighlightVaultPartName(ln) then
table.insert(visibleParts, p)
end
end
if vl:IsA("BasePart") then
inspectPart(vl)
end
for _, d in ipairs(vl:GetDescendants()) do
if d:IsA("BasePart") then
inspectPart(d)
elseif d:IsA("Highlight") then
table.insert(childHighlights, d)
end
end
local fallbackParts = {}
if #visibleParts > 0 then
for i = 1, math.min(#visibleParts, 6) do
table.insert(fallbackParts, visibleParts[i])
end
elseif bottomPart then
table.insert(fallbackParts, bottomPart)
elseif inviswallPart then
table.insert(fallbackParts, inviswallPart)
elseif triggerPart then
table.insert(fallbackParts, triggerPart)
elseif anyPart then
table.insert(fallbackParts, anyPart)
end
local posPart = bottomPart or visibleParts[1] or triggerPart or inviswallPart or anyPart
info = {
bottomPart = bottomPart,
visibleParts = visibleParts,
fallbackParts = fallbackParts,
childHighlights = childHighlights,
posPart = posPart,
}
vaultInfoCache[vl] = info
return info
end
local function hideFallbackBoxes(entry)
if not entry or not entry.FallbackBoxes or not entry.LastFallbackVis then
return
end
for i = 1, #entry.FallbackBoxes do
local box = entry.FallbackBoxes[i]
if box then
box.Visible = false
box.Adornee = nil
end
end
entry.LastFallbackVis = false
end
local function applyVaultFallbackBoxes(entry, active, fillColor, outlineColor, targetFillTrans, targetOutlineTrans)
if not active or not entry.FallbackParts or #entry.FallbackParts == 0 then
hideFallbackBoxes(entry)
return
end
local boxes = entry.FallbackBoxes
if not boxes then
boxes = {}
entry.FallbackBoxes = boxes
end
local useCol = fillColor
local useTrans = targetFillTrans
if targetFillTrans >= 0.96 and targetOutlineTrans < 0.96 then
useCol = outlineColor
useTrans = targetOutlineTrans
end
useTrans = math.clamp(useTrans, 0, 1)
local activeCount = 0
local maxBoxes = math.min(#entry.FallbackParts, 6)
for i = 1, maxBoxes do
local part = entry.FallbackParts[i]
if part and part.Parent and part:IsA("BasePart") then
activeCount = activeCount + 1
local box = boxes[activeCount]
if not box then
box = Instance.new("BoxHandleAdornment")
box.Name = "VaultBox_" .. tostring(activeCount)
box.AlwaysOnTop = true
box.ZIndex = 2
box.Visible = false
box.Parent = VaultBoxContainer
boxes[activeCount] = box
end
if box.Adornee ~= part then
box.Adornee = part
end
if box.Size ~= part.Size then
box.Size = part.Size
end
if box.Color3 ~= useCol then
box.Color3 = useCol
end
if math.abs(box.Transparency - useTrans) > 0.02 or entry.Alpha == 1.0 then
box.Transparency = useTrans
end
if not box.Visible then
box.Visible = true
end
end
end
for i = activeCount + 1, #boxes do
local box = boxes[i]
if box and box.Visible then
box.Visible = false
box.Adornee = nil
end
end
entry.LastFallbackVis = activeCount > 0
end
vaultCtx.GetObjId = getVaultObjId
vaultCtx.GetVisualInfo = getVaultVisualInfo
vaultCtx.HideBoxes = hideFallbackBoxes
vaultCtx.ApplyBoxes = applyVaultFallbackBoxes
vaultCtx.ExtHlSet = {}
vaultCtx.ExtActiveList = {}
vaultCtx.ExtActiveCount = 0
vaultCtx.ExtHlDirty = true
vaultCtx.SuppressedChildHls = setmetatable({}, { __mode = "k" })
vaultCtx.PersistentExtHls = setmetatable({}, { __mode = "k" })
vaultCtx.HlEnable = {}
do
local extWatchConns = {}
local watchedGuiParents = setmetatable({}, { __mode = "k" })
local function untrackExtHl(hl)
local conns = vaultCtx.ExtHlSet[hl]
if conns then
for i = 1, #conns do
pcall(function()
conns[i]:Disconnect()
end)
end
vaultCtx.ExtHlSet[hl] = nil
vaultCtx.ExtHlDirty = true
end
end
local function trackExtHl(inst)
if not inst or not inst:IsA("Highlight") then
return
end
if EspContainer and inst:IsDescendantOf(EspContainer) then
return
end
if vaultCtx.ExtHlSet[inst] then
return
end
local cEn = inst:GetPropertyChangedSignal("Enabled"):Connect(function()
vaultCtx.ExtHlDirty = true
end)
local cAd = inst:GetPropertyChangedSignal("Adornee"):Connect(function()
vaultCtx.ExtHlDirty = true
end)
local cAnc = inst.AncestryChanged:Connect(function()
if not inst.Parent or (EspContainer and inst:IsDescendantOf(EspContainer)) then
untrackExtHl(inst)
else
vaultCtx.ExtHlDirty = true
end
end)
vaultCtx.ExtHlSet[inst] = { cEn, cAd, cAnc }
vaultCtx.ExtHlDirty = true
end
local function attachRootWatcher(root)
if not root or watchedGuiParents[root] then
return
end
watchedGuiParents[root] = true
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("Highlight") then
trackExtHl(d)
end
end
table.insert(extWatchConns, root.DescendantAdded:Connect(trackExtHl))
table.insert(
extWatchConns,
root.DescendantRemoving:Connect(function(d)
if vaultCtx.ExtHlSet[d] then
untrackExtHl(d)
end
end)
)
end
function vaultCtx.RefreshExtHl()
if not vaultCtx.ExtHlDirty then
return
end
local list = vaultCtx.ExtActiveList
table.clear(list)
local n = 0
for hl in pairs(vaultCtx.ExtHlSet) do
if not hl or not hl.Parent or (EspContainer and hl:IsDescendantOf(EspContainer)) then
untrackExtHl(hl)
elseif hl.Enabled == true then
n = n + 1
list[n] = hl
end
end
vaultCtx.ExtActiveCount = n
vaultCtx.ExtHlDirty = false
end
function vaultCtx.HasConflictingExtHighlight(vl)
local count = vaultCtx.ExtActiveCount or 0
if count == 0 or not vl then
return false
end
local list = vaultCtx.ExtActiveList
for i = 1, count do
local hl = list[i]
if hl and hl.Parent and hl.Enabled == true then
local isChild = hl:IsDescendantOf(vl)
if (not isChild) or vaultCtx.PersistentExtHls[hl] then
local target = hl.Adornee
if not target then
target = hl.Parent
end
if target and target ~= workspace and target ~= Crown._cachedMap then
if target == vl or target:IsDescendantOf(vl) then
return true
elseif vl:IsDescendantOf(target) and (target:IsA("Model") or target:IsA("BasePart")) then
return true
end
end
end
end
end
return false
end
attachRootWatcher(workspace)
local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
attachRootWatcher(pg)
elseif LocalPlayer then
table.insert(
extWatchConns,
LocalPlayer.ChildAdded:Connect(function(ch)
if ch and ch:IsA("PlayerGui") then
attachRootWatcher(ch)
end
end)
)
end
local cleanupConn = EspContainer.AncestryChanged:Connect(function()
if not EspContainer.Parent then
for i = 1, #extWatchConns do
pcall(function()
extWatchConns[i]:Disconnect()
end)
end
table.clear(extWatchConns)
for hl in pairs(vaultCtx.ExtHlSet) do
untrackExtHl(hl)
end
end
end)
table.insert(extWatchConns, cleanupConn)
for i = 1, #extWatchConns do
table.insert(Crown.Connections, extWatchConns[i])
end
end
local function registerMapObject(desc)
if not desc or not desc.Parent then
return
end
local name = desc.Name
local lowerName = string.lower(name)
if desc:IsA("Model") and name == "Generator" then
if not watchedGenAttrs[desc] then
watchedGenAttrs[desc] = true
local attrConn = desc:GetAttributeChangedSignal("RepairProgress"):Connect(function()
if desc.Parent and isGeneratorModel(desc) then
if not table.find(cachedGenerators, desc) then
table.insert(cachedGenerators, desc)
end
else
for i = #cachedGenerators, 1, -1 do
if cachedGenerators[i] == desc then
table.remove(cachedGenerators, i)
break
end
end
end
end)
table.insert(mapConnections, attrConn)
end
if isGeneratorModel(desc) and not table.find(cachedGenerators, desc) then
table.insert(cachedGenerators, desc)
end
end
if name == "ExitLever" then
if not table.find(cachedGates, desc) then
table.insert(cachedGates, desc)
end
end
local isPallet = false
local parentName = desc.Parent and string.lower(desc.Parent.Name) or ""
local hasHitbox = desc:FindFirstChild("hitbox")
or desc:FindFirstChild("Hitbox")
or desc:FindFirstChild("HitBox")
if parentName == "pallets" then
if hasHitbox or name == "Newpallet" or lowerName == "newpallet" or desc:IsA("Model") then
isPallet = true
end
elseif
hasHitbox and (name == "Newpallet" or lowerName == "newpallet" or string.find(lowerName, "pallet", 1, true))
then
if not string.find(lowerName, "crate", 1, true) then
isPallet = true
end
elseif (name == "hitbox" or lowerName == "hitbox") and desc.Parent and desc.Parent:IsA("Model") then
local pModel = desc.Parent
local pLower = string.lower(pModel.Name)
local pParentLower = pModel.Parent and string.lower(pModel.Parent.Name) or ""
if pParentLower == "pallets" or string.find(pLower, "pallet", 1, true) then
if not string.find(pLower, "crate", 1, true) then
if not table.find(cachedPallets, pModel) then
table.insert(cachedPallets, pModel)
end
end
end
end
if isPallet and not string.find(lowerName, "crate", 1, true) then
if not table.find(cachedPallets, desc) then
table.insert(cachedPallets, desc)
end
end
if name == "Hook" and (desc:FindFirstChild("HookPoint") or desc:IsA("Model")) then
if not table.find(cachedHooks, desc) then
table.insert(cachedHooks, desc)
end
end
local vaultContainer = resolveVaultContainer(desc)
if vaultContainer then
addVaultContainer(vaultContainer)
end
local isZombie = false
if hasFootstepVolume(desc) then
isZombie = true
elseif string.find(lowerName, "^scp") or string.find(lowerName, "zombie") then
isZombie = true
end
if isZombie and (desc:IsA("Model") or desc:IsA("BasePart") or desc:IsA("Folder")) then
if not table.find(cachedZombies, desc) then
table.insert(cachedZombies, desc)
end
end
local isBearTrap = false
pcall(function()
if CollectionService:HasTag(desc, "BearTrap") then
isBearTrap = true
end
end)
if not isBearTrap then
if name == "BearTrap" or lowerName == "beartrap" or string.find(lowerName, "beartrap") then
isBearTrap = true
elseif desc:GetAttribute("Armed") ~= nil or desc:GetAttribute("Triggered") ~= nil then
isBearTrap = true
end
end
if isBearTrap and (desc:IsA("Model") or desc:IsA("BasePart")) then
local parent = desc.Parent
if
not (
parent
and (
parent.Name == "BearTrap"
or string.find(string.lower(parent.Name), "beartrap")
or parent:GetAttribute("Armed") ~= nil
)
)
then
if not table.find(cachedBearTraps, desc) then
table.insert(cachedBearTraps, desc)
end
end
end
end
local function unregisterMapObject(desc)
for i = #cachedGenerators, 1, -1 do
if cachedGenerators[i] == desc then
table.remove(cachedGenerators, i)
break
end
end
for i = #cachedGates, 1, -1 do
if cachedGates[i] == desc then
table.remove(cachedGates, i)
break
end
end
for i = #cachedPallets, 1, -1 do
if cachedPallets[i] == desc then
table.remove(cachedPallets, i)
break
end
end
for i = #cachedHooks, 1, -1 do
if cachedHooks[i] == desc then
table.remove(cachedHooks, i)
break
end
end
removeVaultContainer(desc)
for i = #cachedZombies, 1, -1 do
if cachedZombies[i] == desc then
table.remove(cachedZombies, i)
break
end
end
for i = #cachedBearTraps, 1, -1 do
if cachedBearTraps[i] == desc then
table.remove(cachedBearTraps, i)
break
end
end
end
local function rebuildMapCache()
for _, c in ipairs(mapConnections) do
pcall(function()
c:Disconnect()
end)
end
mapConnections = {}
Crown.MapConnections = mapConnections
table.clear(watchedGenAttrs)
cachedGenerators = {}
cachedGates = {}
cachedPallets = {}
cachedHooks = {}
cachedVaults = {}
cachedVaultSet = {}
table.clear(watchedVaults)
table.clear(vaultInfoCache)
cachedZombies = {}
cachedBearTraps = {}
Crown._CachedGenerators = cachedGenerators
Crown._cachedMap = nil
Crown._CachedMap = nil
local function scanSubtree(root)
if not root then
return
end
registerMapObject(root)
for _, desc in ipairs(root:GetDescendants()) do
registerMapObject(desc)
end
end
pcall(function()
for _, bt in ipairs(CollectionService:GetTagged("BearTrap")) do
registerMapObject(bt)
end
end)
local function isTopWorkspaceContainer(ch)
if not ch then
return false
end
local chName = ch.Name
return (ch:IsA("Model") and chName == "Generator")
or chName == "Generator"
or chName == "generator"
or chName == "Generators"
or chName == "generators"
or chName == "newGenerators"
or chName == "newgenerators"
or chName == "NewGenerators"
or chName == "BearTraps"
or chName == "beartraps"
or chName == "BearTrap"
end
for _, child in ipairs(workspace:GetChildren()) do
if isTopWorkspaceContainer(child) then
scanSubtree(child)
table.insert(mapConnections, child.DescendantAdded:Connect(registerMapObject))
table.insert(mapConnections, child.DescendantRemoving:Connect(unregisterMapObject))
elseif
child.Name == "BearTrap"
or string.find(string.lower(child.Name), "beartrap")
or child:GetAttribute("Armed") ~= nil
then
registerMapObject(child)
end
end
local wsChildConn = workspace.ChildAdded:Connect(function(ch)
if not ch then
return
end
local chName = ch.Name
if chName == "Map" or chName == "CurrentMap" or chName == "map" then
task.defer(rebuildMapCache)
elseif isTopWorkspaceContainer(ch) then
scanSubtree(ch)
table.insert(mapConnections, ch.DescendantAdded:Connect(registerMapObject))
table.insert(mapConnections, ch.DescendantRemoving:Connect(unregisterMapObject))
end
end)
local wsRemConn = workspace.ChildRemoved:Connect(function(ch)
if not ch then
return
end
if ch == Crown._cachedMap then
task.defer(rebuildMapCache)
elseif isTopWorkspaceContainer(ch) then
unregisterMapObject(ch)
for _, desc in ipairs(ch:GetDescendants()) do
unregisterMapObject(desc)
end
end
end)
table.insert(mapConnections, wsChildConn)
table.insert(mapConnections, wsRemConn)
local map = workspace:FindFirstChild("Map")
or workspace:FindFirstChild("CurrentMap")
or workspace:FindFirstChild("map")
if map then
Crown._cachedMap = map
Crown._CachedMap = map
scanSubtree(map)
local addConn = map.DescendantAdded:Connect(registerMapObject)
local remConn = map.DescendantRemoving:Connect(unregisterMapObject)
table.insert(mapConnections, addConn)
table.insert(mapConnections, remConn)
end
pcall(function()
local csAdd = CollectionService:GetInstanceAddedSignal("BearTrap"):Connect(registerMapObject)
local csRem = CollectionService:GetInstanceRemovedSignal("BearTrap"):Connect(unregisterMapObject)
table.insert(mapConnections, csAdd)
table.insert(mapConnections, csRem)
end)
pcall(function()
local vaultTags = { "vaultbox", "window", "VaultPoint" }
for _, tagName in ipairs(vaultTags) do
for _, inst in ipairs(CollectionService:GetTagged(tagName)) do
registerMapObject(inst)
end
local tAdd = CollectionService:GetInstanceAddedSignal(tagName):Connect(registerMapObject)
local tRem = CollectionService:GetInstanceRemovedSignal(tagName):Connect(function(inst)
if cachedVaultSet[inst] and not isContainerWindowVault(inst) then
removeVaultContainer(inst)
end
end)
table.insert(mapConnections, tAdd)
table.insert(mapConnections, tRem)
end
vaultCtx.NoAuraCount = #CollectionService:GetTagged("NoAura")
local naAdd = CollectionService:GetInstanceAddedSignal("NoAura"):Connect(function()
vaultCtx.NoAuraCount = #CollectionService:GetTagged("NoAura")
end)
local naRem = CollectionService:GetInstanceRemovedSignal("NoAura"):Connect(function()
vaultCtx.NoAuraCount = #CollectionService:GetTagged("NoAura")
end)
table.insert(mapConnections, naAdd)
table.insert(mapConnections, naRem)
end)
Crown.MapConnections = mapConnections
end
rebuildMapCache()
local pooledActiveIds = {}
local pooledActiveTracerIds = {}
local pooledTracerTargets = {}
local pooledSub1 = {}
local pooledSub2 = {}
local pooledDetails = {}
local pooledHideByPrefix = {}
_G.RICK_GEN_TEXT_DIAG = function()
local S = Crown.Settings
print("[RICK-GEN-TEXT] cachedGenerators =", #cachedGenerators, "| Generator ESP_Enabled =", tostring(S["Generator ESP_Enabled"]))
print("[RICK-GEN-TEXT] hide flags: Generator ESP_Hide Text =", tostring(S["Generator ESP_Hide Text"]),
"| global Hide Text =", tostring(S["Hide Text"]),
"| Master Switch_Hide Text =", tostring(S["Master Switch_Hide Text"]),
"| ESP Text Font_Hide Text =", tostring(S["ESP Text Font_Hide Text"]),
"| pooledHideByPrefix.G =", tostring(pooledHideByPrefix.G))
print("[RICK-GEN-TEXT] view flags: name =", tostring(S["Generator ESP_View Name"]), "progress =", tostring(S["Generator ESP_View Progress"]),
"repairing =", tostring(S["Generator ESP_View Repairing Count"]), "completed =", tostring(S["Generator ESP_View Completed Generators"]))
for i, gen in ipairs(cachedGenerators) do
local e = TagPool["G_" .. tostring(i)]
local pos = getPosition(gen)
local cam = workspace.CurrentCamera
local sp, on = nil, nil
if pos and cam then
sp, on = cam:WorldToViewportPoint(pos + Vector3.new(0, 2, 0))
end
if e then
print(("  G_%d %s | prog=%s | alpha=%.2f target=%.2f | labelVisible=%s lastVisible=%s | text=%q | textTrans=%.2f | absPos=%s absSize=%s | screen=%s onScreen=%s | hlOn=%s")
:format(i, gen:GetFullName(), tostring(getGeneratorProgress(gen)), e.Alpha, e.TargetAlpha,
tostring(e.Label.Visible), tostring(e.LastVisible), e.Label.Text, e.Label.TextTransparency,
tostring(e.Label.AbsolutePosition), tostring(e.Label.AbsoluteSize), tostring(sp), tostring(on),
tostring(e.Highlight and e.Highlight.Enabled)))
else
print(("  G_%d %s | belum ada TagPool entry (generator dianggap selesai / posisi nil)"):format(i, gen:GetFullName()))
end
end
end
local pooledSeenChars = {}
local botCtx = { SurvBots = {}, KillerBots = {} }
do
local survBots = botCtx.SurvBots
local killerBots = botCtx.KillerBots
local survSet = {}
local killerSet = {}
local botIds = setmetatable({}, { __mode = "k" })
local nextBotId = 0
local botDirty = true
local lastBotSync = 0
local botConns = {}
local watchedFolders = setmetatable({}, { __mode = "k" })
function botCtx.GetId(model)
local id = botIds[model]
if not id then
nextBotId = nextBotId + 1
id = tostring(nextBotId)
botIds[model] = id
end
return id
end
function botCtx.GetDisplayName(model)
if not model then
return "Bot"
end
local hum = model:FindFirstChildOfClass("Humanoid")
local dn = hum and hum.DisplayName
if type(dn) == "string" and dn ~= "" then
return dn
end
local attr = model:GetAttribute("DisplayName")
if type(attr) == "string" and attr ~= "" then
return attr
end
return model.Name
end
local function isKillerModel(model)
if not model or not model:IsA("Model") then
return false
end
if
model:GetAttribute("Role") == "Killer"
or model:GetAttribute("IsKiller") == true
or model:GetAttribute("Killer") == true
then
return true
end
local mkAttr = model:GetAttribute("MorphedKiller")
if
(mkAttr ~= nil and mkAttr ~= false)
or model:FindFirstChild("MorphedKiller") ~= nil
or model:FindFirstChild("KillerScript") ~= nil
or model:FindFirstChild("KillerRoot") ~= nil
then
return true
end
if hasTagSafe(model, "Killer") or hasTagSafe(model, "KillerBot") then
return true
end
return false
end
local function isBotCandidate(model, wantKiller, requireExplicitBot)
if not model or not model.Parent or not model:IsA("Model") then
return false
end
if not model:IsDescendantOf(workspace) then
return false
end
local lobbyFolder = workspace:FindFirstChild("Lobby")
if lobbyFolder and (model == lobbyFolder or model:IsDescendantOf(lobbyFolder)) then
return false
end
if LocalPlayer and model == LocalPlayer.Character then
return false
end
if Players:GetPlayerFromCharacter(model) ~= nil then
return false
end
local isK = isKillerModel(model)
if wantKiller then
if not isK then
return false
end
else
if isK then
return false
end
if requireExplicitBot then
local isRoundEntity = (model:GetAttribute("RoundBot") == true)
or (model:GetAttribute("BotId") ~= nil)
or (model:GetAttribute("BotNetId") ~= nil)
or (model:GetAttribute("PlayingRound") == true)
or hasTagSafe(model, "PlayingRound")
or (model:FindFirstChild("BotAnimate") ~= nil)
or (model:FindFirstChild("SurvivorScript") ~= nil)
or (model:FindFirstChild("SurvivorRoot") ~= nil)
if not isRoundEntity then
return false
end
end
end
if
model:GetAttribute("IsDead") == true
or model:GetAttribute("Dead") == true
or model:GetAttribute("Escaped") == true
then
return false
end
local hum = model:FindFirstChildOfClass("Humanoid")
if hum and hum.Health <= 0 then
return false
end
if not hum and not wantKiller and not hasTagSafe(model, "SurvivorBot") then
return false
end
return true
end
local function rebuildBots()
table.clear(survBots)
table.clear(killerBots)
for k in pairs(survSet) do
survSet[k] = nil
end
for k in pairs(killerSet) do
killerSet[k] = nil
end
pcall(function()
for _, inst in ipairs(CollectionService:GetTagged("SurvivorBot")) do
if not survSet[inst] and isBotCandidate(inst, false, false) then
survSet[inst] = true
survBots[#survBots + 1] = inst
end
end
end)
pcall(function()
for _, inst in ipairs(CollectionService:GetTagged("Survivor")) do
if not survSet[inst] and isBotCandidate(inst, false, true) then
survSet[inst] = true
survBots[#survBots + 1] = inst
end
end
end)
pcall(function()
for _, inst in ipairs(CollectionService:GetTagged("Killer")) do
if not killerSet[inst] and isBotCandidate(inst, true, false) then
killerSet[inst] = true
killerBots[#killerBots + 1] = inst
end
end
end)
pcall(function()
for _, inst in ipairs(CollectionService:GetTagged("KillerBot")) do
if not killerSet[inst] and isBotCandidate(inst, true, false) then
killerSet[inst] = true
killerBots[#killerBots + 1] = inst
end
end
end)
local kFolder = workspace:FindFirstChild("Killers")
if kFolder then
if not watchedFolders[kFolder] then
watchedFolders[kFolder] = true
local fc1 = kFolder.ChildAdded:Connect(function()
botDirty = true
end)
local fc2 = kFolder.ChildRemoved:Connect(function()
botDirty = true
end)
botConns[#botConns + 1] = fc1
botConns[#botConns + 1] = fc2
table.insert(Crown.Connections, fc1)
table.insert(Crown.Connections, fc2)
end
for _, ch in ipairs(kFolder:GetChildren()) do
if not killerSet[ch] and isBotCandidate(ch, true, false) then
killerSet[ch] = true
killerBots[#killerBots + 1] = ch
end
end
end
end
local function markBotDirty()
botDirty = true
end
local botTags = { "SurvivorBot", "Survivor", "Killer", "KillerBot" }
pcall(function()
for _, tagName in ipairs(botTags) do
local cAdd = CollectionService:GetInstanceAddedSignal(tagName):Connect(markBotDirty)
local cRem = CollectionService:GetInstanceRemovedSignal(tagName):Connect(markBotDirty)
botConns[#botConns + 1] = cAdd
botConns[#botConns + 1] = cRem
end
end)
local pRemBotConn = Players.PlayerRemoving:Connect(function()
botDirty = true
task.delay(0.25, markBotDirty)
task.delay(1.0, markBotDirty)
end)
botConns[#botConns + 1] = pRemBotConn
local ancBotConn = EspContainer.AncestryChanged:Connect(function()
if not EspContainer.Parent then
for i = 1, #botConns do
pcall(function()
botConns[i]:Disconnect()
end)
end
table.clear(botConns)
end
end)
botConns[#botConns + 1] = ancBotConn
for i = 1, #botConns do
table.insert(Crown.Connections, botConns[i])
end
function botCtx.SyncIfNeeded(now)
if botDirty or (now - lastBotSync) >= 1.0 then
botDirty = false
lastBotSync = now
rebuildBots()
end
end
end
local function clearDict(t)
for k in pairs(t) do
t[k] = nil
end
end
local lastMapCheck = 0
Crown._EspRunPhase = function(name, fn)
local ok, err = pcall(fn)
if not ok then
local seen = Crown._EspErrSeen
if not seen then
seen = { n = 0 }
Crown._EspErrSeen = seen
end
local key = name .. ":" .. tostring(err)
if not seen[key] and seen.n < 40 then
seen[key] = true
seen.n = seen.n + 1
warn("[RICK-ESP] fase " .. name .. " error: " .. tostring(err))
end
end
end
Crown._EspStaticPos = function(obj)
local c = Crown._EspSPC
if not c then
c = setmetatable({}, { __mode = "k" })
Crown._EspSPC = c
end
local nowS = os.clock()
local rec = c[obj]
if rec and (nowS - rec[1]) < 0.5 then
return rec[2]
end
local p = getPosition(obj)
if p then
if rec then
rec[1] = nowS
rec[2] = p
else
c[obj] = { nowS, p }
end
end
return p
end
Crown._GenBB = Crown._GenBB or {}
Crown._GenBBClear = function()
for gen, rec in pairs(Crown._GenBB) do
pcall(function()
rec.gui:Destroy()
end)
Crown._GenBB[gen] = nil
end
Crown._GenBBOk = false
end
local genBBWarnAt = 0
local function genBBMake(gen, parentGui)
local part = nil
if gen:IsA("BasePart") then
part = gen
elseif gen:IsA("Model") and gen.PrimaryPart then
part = gen.PrimaryPart
else
part = gen:FindFirstChildWhichIsA("BasePart", true)
end
if not part then
return nil
end
local rec = nil
pcall(function()
local gui = Instance.new("BillboardGui")
gui.Name = "RICK_GenText"
gui.Adornee = part
gui.AlwaysOnTop = true
gui.Size = UDim2.fromOffset(240, 64)
gui.StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0)
gui.MaxDistance = math.huge
gui.LightInfluence = 0
gui.ResetOnSpawn = false
local lbl = Instance.new("TextLabel")
lbl.BackgroundTransparency = 1
lbl.Size = UDim2.fromScale(1, 1)
lbl.Font = Enum.Font.GothamBold
lbl.TextWrapped = true
lbl.TextStrokeTransparency = 0.3
lbl.Text = ""
lbl.Parent = gui
gui.Parent = parentGui
rec = { gui = gui, lbl = lbl, part = part, last = "" }
end)
return rec
end
Crown._GenTextUpdate = function(enabled)
local S = Crown.Settings
local flag = Crown._EspFlag
local hideAll = (S["Master Switch_Hide Text"] == true)
or (S["ESP Text Font_Hide Text"] == true)
or (flag("Generator ESP", "Hide Text", false) == true)
if not enabled or hideAll or Crown._Unloaded then
if next(Crown._GenBB) ~= nil then
Crown._GenBBClear()
end
Crown._GenBBOk = false
return
end
local now = os.clock()
if #cachedGenerators == 0 and now - genBBWarnAt > 10 then
genBBWarnAt = now
warn("[RICK-GEN] Generator ESP aktif tapi tidak ada generator ter-cache (map belum kebaca / bukan Model bernama Generator)")
end
local showName = flag("Generator ESP", "View Name", true)
local showProg = flag("Generator ESP", "View Progress", true)
local showRep = flag("Generator ESP", "View Repairing Count", true)
local showDist = flag("Generator ESP", "View Distance", false)
local showDone = flag("Generator ESP", "View Completed Generators", false)
local gname = getCustomName("Generator ESP", "Generator")
local tColor = getTextColor("Generator ESP")
if flag("Generator ESP", "Text Follow Color", true) then
tColor = getFillColor("Generator ESP")
end
local sColor = getTextStrokeColor("Generator ESP")
local tsz = 14
pcall(function()
tsz = getEspTextSize()
end)
local cam = workspace.CurrentCamera
local camPos = cam and cam.CFrame.Position
local parentGui = (Crown.ScreenGui and Crown.ScreenGui.Parent) or game:GetService("CoreGui")
local any = false
for _, gen in ipairs(cachedGenerators) do
if gen and gen.Parent then
local completed, pct = isGeneratorCompleted(gen)
local rec = Crown._GenBB[gen]
if completed and not showDone then
if rec then
rec.gui.Enabled = false
end
else
if not rec or not rec.gui.Parent then
rec = genBBMake(gen, parentGui)
Crown._GenBB[gen] = rec
end
if rec then
local head = ""
if showName then
head = showProg and (gname .. "-" .. tostring(pct) .. "%") or gname
elseif showProg then
head = tostring(pct) .. "%"
end
local lines = { head }
if showDist and camPos and rec.part and rec.part.Parent then
lines[#lines + 1] = tostring(math.floor((rec.part.Position - camPos).Magnitude * 0.28)) .. "m"
end
if showRep then
local rc = getPlayersRepairingCount(gen)
if rc > 0 then
lines[#lines + 1] = "Repairing-" .. tostring(rc)
end
end
local txt = table.concat(lines, "\n")
if txt == "" then
txt = (gname ~= "" and gname) or "Generator"
end
if rec.last ~= txt then
rec.lbl.Text = txt
rec.last = txt
end
rec.lbl.TextColor3 = tColor
rec.lbl.TextStrokeColor3 = sColor
rec.lbl.TextSize = tsz
rec.gui.Enabled = true
any = true
end
end
end
end
Crown._GenBBOk = any
end
pcall(function()
Crown.UnbindRender("Crown_EspRender")
end)
Crown.BindRender("Crown_EspRender", Enum.RenderPriority.Camera.Value + 15, function(dt)
if Crown._Unloaded or Crown._Teleporting then
return
end
Camera = workspace.CurrentCamera or Camera
if not Camera then
return
end
Crown._EspT0 = os.clock()
local now = tick()
if now - lastMapCheck > 2.0 then
lastMapCheck = now
local currentMap = workspace:FindFirstChild("Map")
or workspace:FindFirstChild("CurrentMap")
or workspace:FindFirstChild("map")
if currentMap ~= Crown._cachedMap then
rebuildMapCache()
end
end
local masterActive = isMasterSwitchEnabled() and isInActiveGameTeam(LocalPlayer)
if not masterActive then
for _, t in pairs(TracerPool) do
if t.Visible then
t.Visible = false
end
end
local allClean = true
for tagId, entry in pairs(TagPool) do
if entry.Alpha > 0.005 then
allClean = false
entry.TargetAlpha = 0.0
entry.Alpha = entry.Alpha + (0.0 - entry.Alpha) * math.clamp(dt * 14, 0, 1)
if entry.Alpha > 0.01 then
if not entry.LastVisible then
entry.Label.Visible = true
entry.LastVisible = true
end
entry.Label.TextTransparency = 1 - entry.Alpha
entry.Label.TextStrokeTransparency = 1 - (entry.Alpha * 0.7)
else
if entry.LastVisible then
entry.Label.Visible = false
entry.LastVisible = false
end
if entry.Highlight and entry.LastHlEnabled then
entry.Highlight.Enabled = false
entry.Highlight.Adornee = nil
entry.LastHlEnabled = false
entry.LastHlAdornee = nil
end
vaultCtx.HideBoxes(entry)
entry.Alpha = 0.0
end
else
if entry.Alpha ~= 0.0 then
entry.Alpha = 0.0
end
if entry.LastVisible then
entry.Label.Visible = false
entry.LastVisible = false
end
if entry.Highlight and entry.LastHlEnabled then
entry.Highlight.Enabled = false
entry.Highlight.Adornee = nil
entry.LastHlEnabled = false
entry.LastHlAdornee = nil
end
vaultCtx.HideBoxes(entry)
end
end
return
end
local camCF = Camera and Camera.CFrame or CFrame.new()
local camPos = camCF.Position
local camLook = camCF.LookVector
botCtx.SyncIfNeeded(now)
clearDict(pooledActiveIds)
local activeIds = pooledActiveIds
local activeFont = getEspFont()
local function espPhaseKiller()
local killerEspEnabled = Crown.Settings["Killer ESP_Enabled"] == true
if killerEspEnabled then
local killerShowDist = isSettingActive("Killer ESP", "View Distance")
local killerShowArch = isSettingActive("Killer ESP", "View Killer")
local killerShowName = isSettingActive("Killer ESP", "View Name")
local killerHighlight = isSettingActive("Killer ESP", "Highlight Silhouette")
local killerFillColor = getFillColor("Killer ESP")
local killerFillTrans = getFillTrans("Killer ESP")
local killerOutlineColor = getOutlineColor("Killer ESP")
local killerOutlineTrans = getOutlineTrans("Killer ESP")
local killerTextColor = getTextColor("Killer ESP")
local killerStrokeColor = getTextStrokeColor("Killer ESP")
local killerName = killerShowName and getCustomName("Killer ESP", "Killer") or ""
local function drawKillerTarget(id, char, isBot)
if not char or pooledSeenChars[char] then
return
end
local pos = getPosition(char)
if not pos then
return
end
pooledSeenChars[char] = true
activeIds[id] = true
local entry = getOrCreateTag(id)
entry.IsTempBot = isBot == true
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = char
entry.HighlightEnabled = killerHighlight
entry.FillColor = killerFillColor
entry.FillTrans = killerFillTrans
entry.OutlineColor = killerOutlineColor
entry.OutlineTrans = killerOutlineTrans
entry.HighlightColor = killerFillColor
entry.HighlightTrans = killerFillTrans
entry.TextColor = killerTextColor
entry.TextStrokeColor = killerStrokeColor
entry.TeamType = "Killer"
if forwardDist > 0 and distSq > 1 and distSq <= 12250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1.5, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local arch = killerShowArch and getKillerArchetype(char) or nil
local tag = ""
if killerShowName then
tag = (killerShowArch and arch) and (killerName .. "-" .. arch)
or killerName
elseif killerShowArch and arch then
tag = arch
end
local distText = killerShowDist and (tostring(math.floor(dist * 0.28)) .. "m") or ""
local newText = tag
if distText ~= "" then
newText = (newText ~= "") and (newText .. "\n" .. distText) or distText
end
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
clearDict(pooledSeenChars)
for _, p in ipairs(Players:GetPlayers()) do
if isKiller(p) and p ~= LocalPlayer then
local char = p.Character or workspace:FindFirstChild(p.Name)
drawKillerTarget("K_" .. p.Name, char, false)
end
end
for _, bot in ipairs(botCtx.KillerBots) do
if bot and bot.Parent and not pooledSeenChars[bot] then
local bHum = bot:FindFirstChildOfClass("Humanoid")
if not bHum or bHum.Health > 0 then
drawKillerTarget("K_BOT_" .. botCtx.GetId(bot), bot, true)
end
end
end
end
end
Crown._EspRunPhase("Killer", espPhaseKiller)
local survEspEnabled = Crown.Settings["Survivor ESP_Enabled"] == true
local survUseHealthColors = isSettingActive("Survivor ESP", "Health State Colors")
local survHealthyColor =
toColor3(Crown.Settings["Survivor ESP_Healthy Color_Color"], Color3.fromRGB(84, 186, 112))
local survInjuredColor =
toColor3(Crown.Settings["Survivor ESP_Injured Color_Color"], Color3.fromRGB(205, 86, 78))
local function espPhaseSurvivor()
if survEspEnabled then
local survShowDist = isSettingActive("Survivor ESP", "View Distance")
local survShowHooks = isSettingActive("Survivor ESP", "Hooks")
local survShowState = isSettingActive("Survivor ESP", "View State")
local survShowItem = isSettingActive("Survivor ESP", "View Item")
local survShowSurvElo = isSettingActive("Survivor ESP", "View Survivor Elo")
local survShowKillElo = isSettingActive("Survivor ESP", "View Killer Elo")
local survHighlight = isSettingActive("Survivor ESP", "Highlight Silhouette")
local survFillColor = getFillColor("Survivor ESP")
local survFillTrans = getFillTrans("Survivor ESP")
local survOutlineColor = getOutlineColor("Survivor ESP")
local survOutlineTrans = getOutlineTrans("Survivor ESP")
local survTextColor = getTextColor("Survivor ESP")
local survStrokeColor = getTextStrokeColor("Survivor ESP")
local survName = getCustomName("Survivor ESP", "Survivor")
local function drawSurvivorTarget(id, char, rawDisplayName, pObj)
if not char or pooledSeenChars[char] then
return
end
local pos = getPosition(char)
if not pos then
return
end
pooledSeenChars[char] = true
activeIds[id] = true
local entry = getOrCreateTag(id)
entry.IsTempBot = (pObj == nil)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
local pState = (survUseHealthColors or survShowState) and getPlayerState(char) or nil
local resolvedFillColor = survFillColor
local resolvedOutlineColor = survOutlineColor
local resolvedTextColor = survTextColor
if survUseHealthColors then
local stateColor = (pState == "Healed") and survHealthyColor or survInjuredColor
resolvedFillColor = stateColor
resolvedOutlineColor = stateColor
resolvedTextColor = stateColor
end
entry.Adornee = char
entry.HighlightEnabled = survHighlight
entry.FillColor = resolvedFillColor
entry.FillTrans = survFillTrans
entry.OutlineColor = resolvedOutlineColor
entry.OutlineTrans = survOutlineTrans
entry.HighlightColor = resolvedFillColor
entry.HighlightTrans = survFillTrans
entry.TextColor = resolvedTextColor
entry.TextStrokeColor = survStrokeColor
entry.TeamType = "Survivor"
if forwardDist > 0 and distSq > 1 and distSq <= 12250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1.5, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local stateStr = survShowState and ("-" .. (pState or getPlayerState(char))) or ""
local displayHeader = rawDisplayName
if survName ~= "Survivor" then
displayHeader = survName .. "-" .. rawDisplayName
end
local line1 = displayHeader .. stateStr
local s1 = 0
if survShowDist then
s1 = s1 + 1
pooledSub1[s1] = tostring(math.floor(dist * 0.28)) .. "m"
end
if survShowHooks then
s1 = s1 + 1
pooledSub1[s1] = "Hooks-" .. getPlayerHooks(char)
end
if survShowItem then
s1 = s1 + 1
pooledSub1[s1] = "Item-" .. getPlayerItem(pObj, char)
end
local s2 = 0
if pObj then
if survShowSurvElo then
s2 = s2 + 1
pooledSub2[s2] = "Surv-" .. getSurvivorElo(pObj)
end
if survShowKillElo then
s2 = s2 + 1
pooledSub2[s2] = "Kill-" .. getKillerElo(pObj)
end
end
local newText = line1
if s1 > 0 then
newText = newText .. "\n" .. table.concat(pooledSub1, "  ", 1, s1)
end
if s2 > 0 then
newText = newText .. "\n" .. table.concat(pooledSub2, " | ", 1, s2)
end
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
clearDict(pooledSeenChars)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer and not isKiller(p) then
local char = p.Character or workspace:FindFirstChild(p.Name)
drawSurvivorTarget("S_" .. p.Name, char, p.DisplayName, p)
end
end
for _, bot in ipairs(botCtx.SurvBots) do
if bot and bot.Parent and not pooledSeenChars[bot] and Players:GetPlayerFromCharacter(bot) == nil then
local bHum = bot:FindFirstChildOfClass("Humanoid")
if not bHum or bHum.Health > 0 then
drawSurvivorTarget(
"S_BOT_" .. botCtx.GetId(bot),
bot,
botCtx.GetDisplayName(bot) .. "-BOT",
nil
)
end
end
end
end
end
Crown._EspRunPhase("Survivor", espPhaseSurvivor)
local function espPhaseMe()
local meEspEnabled = Crown.Settings["Me ESP_Enabled"]
if meEspEnabled and LocalPlayer then
local meHighlight = isSettingActive("Me ESP", "Highlight Silhouette")
local meShowRoleState = isSettingActive("Me ESP", "View Role & State")
local meFillColor = getFillColor("Me ESP")
local meFillTrans = getFillTrans("Me ESP")
local meOutlineColor = getOutlineColor("Me ESP")
local meOutlineTrans = getOutlineTrans("Me ESP")
local meTextColor = getTextColor("Me ESP")
local meStrokeColor = getTextStrokeColor("Me ESP")
local meName = getCustomName("Me ESP", "Me")
local char = LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name)
local pos = getPosition(char)
if pos then
local id = "ME_LocalPlayer"
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = char
entry.HighlightEnabled = meHighlight
entry.FillColor = meFillColor
entry.FillTrans = meFillTrans
entry.OutlineColor = meOutlineColor
entry.OutlineTrans = meOutlineTrans
entry.HighlightColor = meFillColor
entry.HighlightTrans = meFillTrans
entry.TextColor = meTextColor
entry.TextStrokeColor = meStrokeColor
entry.TeamType = isKiller(LocalPlayer) and "Killer" or "Survivor"
if forwardDist > 0 and distSq <= 12250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1.5, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local header = (meName and meName ~= "") and meName or "Me"
local newText = ""
if meShowRoleState then
local roleText = isKiller(LocalPlayer) and "Killer" or "Survivor"
local stateText = getPlayerState(char)
newText = header .. "-" .. roleText .. "-" .. stateText
else
newText = header
end
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
Crown._EspRunPhase("Me", espPhaseMe)
local genEspEnabled = Crown.Settings["Generator ESP_Enabled"] == true
local genShowCompleted = isSettingActive("Generator ESP", "View Completed Generators") == true
local function espPhaseGenerator()
pcall(Crown._GenTextUpdate, false)
if genEspEnabled then
local genShowName = isSettingActive("Generator ESP", "View Name")
local genShowProg = isSettingActive("Generator ESP", "View Progress")
local genShowRep = isSettingActive("Generator ESP", "View Repairing Count")
local genShowDist = isSettingActive("Generator ESP", "View Distance")
local genHighlight = isSettingActive("Generator ESP", "Highlight Silhouette")
local genFillColor = getFillColor("Generator ESP")
local genFillTrans = getFillTrans("Generator ESP")
local genOutlineColor = getOutlineColor("Generator ESP")
local genOutlineTrans = getOutlineTrans("Generator ESP")
local genTextColor = getTextColor("Generator ESP")
if isSettingActive("Generator ESP", "Text Follow Color") then
genTextColor = genFillColor
end
local genStrokeColor = getTextStrokeColor("Generator ESP")
local genName = genShowName and getCustomName("Generator ESP", "Generator") or ""
for i, gen in ipairs(cachedGenerators) do
if gen and gen.Parent and gen:GetAttribute("RepairProgress") ~= nil then
local completed, prePct = false, nil
if not genShowCompleted then
completed, prePct = isGeneratorCompleted(gen)
end
if not completed then
local pos = Crown._EspStaticPos(gen)
if pos then
local id = "G_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = gen
entry.HighlightEnabled = genHighlight
entry.FillColor = genFillColor
entry.FillTrans = genFillTrans
entry.OutlineColor = genOutlineColor
entry.OutlineTrans = genOutlineTrans
entry.HighlightColor = genFillColor
entry.HighlightTrans = genFillTrans
entry.TextColor = genTextColor
entry.TextStrokeColor = genStrokeColor
entry.TeamType = "Objective"
if forwardDist > 0 and distSq <= 12250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 2, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local pct = prePct or getGeneratorProgress(gen)
local repCount = getPlayersRepairingCount(gen)
local head = ""
if genShowName then
head = genShowProg and (genName .. "-" .. tostring(pct) .. "%")
or genName
elseif genShowProg then
head = tostring(pct) .. "%"
end
local dc = 0
if genShowDist then
dc = dc + 1
pooledDetails[dc] = tostring(math.floor(dist * 0.28)) .. "m"
end
if genShowRep and repCount > 0 then
dc = dc + 1
pooledDetails[dc] = "Repairing-" .. tostring(repCount)
end
if head == "" and dc == 0 then
head = genName ~= "" and genName or "Generator"
end
local newText = head
if dc > 0 then
local detailsStr = table.concat(pooledDetails, "  ", 1, dc)
newText = (newText ~= "") and (newText .. "\n" .. detailsStr) or detailsStr
end
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
end
Crown._EspRunPhase("Generator", espPhaseGenerator)
local function espPhaseGate()
local gateEspEnabled = Crown.Settings["Exit Gate ESP_Enabled"] == true
if gateEspEnabled then
local gateShowName = isSettingActive("Exit Gate ESP", "View Name")
local gateShowProg = isSettingActive("Exit Gate ESP", "View Progress")
local gateShowDist = isSettingActive("Exit Gate ESP", "View Distance")
local gateHighlight = isSettingActive("Exit Gate ESP", "Highlight Silhouette")
local gateFillColor = getFillColor("Exit Gate ESP")
local gateFillTrans = getFillTrans("Exit Gate ESP")
local gateOutlineColor = getOutlineColor("Exit Gate ESP")
local gateOutlineTrans = getOutlineTrans("Exit Gate ESP")
local gateTextColor = getTextColor("Exit Gate ESP")
local gateStrokeColor = getTextStrokeColor("Exit Gate ESP")
local gateNameRaw = getCustomName("Exit Gate ESP", "Exit Gate")
local gateName = gateShowName and gateNameRaw or ""
for i, lever in ipairs(cachedGates) do
if lever and lever.Parent then
local pos = Crown._EspStaticPos(lever)
if pos then
local id = "EG_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = lever
entry.HighlightEnabled = gateHighlight
entry.FillColor = gateFillColor
entry.FillTrans = gateFillTrans
entry.OutlineColor = gateOutlineColor
entry.OutlineTrans = gateOutlineTrans
entry.HighlightColor = gateFillColor
entry.HighlightTrans = gateFillTrans
entry.TextColor = gateTextColor
entry.TextStrokeColor = gateStrokeColor
entry.TeamType = "Objective"
local mainPart = lever:FindFirstChild("Main")
if mainPart then
local gameHl = mainPart:FindFirstChildOfClass("Highlight")
if gameHl and gameHl ~= entry.Highlight then
gameHl.Enabled = false
end
end
local directHl = lever:FindFirstChildOfClass("Highlight")
if directHl and directHl ~= entry.Highlight then
directHl.Enabled = false
end
if forwardDist > 0 and distSq <= 12250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1.2, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local actVal = (mainPart and mainPart:FindFirstChild("ActivationProgress"))
or lever:FindFirstChild("ActivationProgress")
local gatePct = math.floor(tonumber(actVal and (actVal.Value or actVal)) or 0)
local newText = ""
if gateShowName then
local dc = 0
if gateShowDist then
dc = dc + 1
pooledDetails[dc] = tostring(math.floor(dist * 0.28)) .. "m"
end
if gateShowProg and gatePct > 0 then
dc = dc + 1
pooledDetails[dc] = "Progress-" .. tostring(gatePct) .. "%"
end
newText = gateName
if dc > 0 then
newText = newText .. "\n" .. table.concat(pooledDetails, "  ", 1, dc)
end
else
local head = gateShowProg and (gateNameRaw .. "-" .. tostring(gatePct) .. "%") or ""
local dc = 0
if gateShowDist then
dc = dc + 1
pooledDetails[dc] = tostring(math.floor(dist * 0.28)) .. "m"
end
newText = head
if dc > 0 then
local detailsStr = table.concat(pooledDetails, "  ", 1, dc)
newText = (newText ~= "") and (newText .. "\n" .. detailsStr) or detailsStr
end
end
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
Crown._EspRunPhase("Gate", espPhaseGate)
local function espPhasePallet()
local palletEspEnabled = Crown.Settings["Pallet ESP_Enabled"] == true
if palletEspEnabled then
local palletShowDist = isSettingActive("Pallet ESP", "View Distance")
local palletHighlight = isSettingActive("Pallet ESP", "Highlight Silhouette")
local palletFillColor = getFillColor("Pallet ESP")
local palletFillTrans = getFillTrans("Pallet ESP")
local palletOutlineColor = getOutlineColor("Pallet ESP")
local palletOutlineTrans = getOutlineTrans("Pallet ESP")
local palletTextColor = getTextColor("Pallet ESP")
local palletStrokeColor = getTextStrokeColor("Pallet ESP")
local palletName = getCustomName("Pallet ESP", "Pallet")
for i, pal in ipairs(cachedPallets) do
if pal and pal.Parent then
local pos = Crown._EspStaticPos(pal)
if pos then
local id = "P_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = pal
entry.HighlightEnabled = palletHighlight
entry.FillColor = palletFillColor
entry.FillTrans = palletFillTrans
entry.OutlineColor = palletOutlineColor
entry.OutlineTrans = palletOutlineTrans
entry.HighlightColor = palletFillColor
entry.HighlightTrans = palletFillTrans
entry.TextColor = palletTextColor
entry.TextStrokeColor = palletStrokeColor
entry.TeamType = "World"
if forwardDist > 0 and distSq <= 250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local distStr = palletShowDist and ("-" .. tostring(math.floor(dist * 0.28)) .. "m")
or ""
local newText = palletName .. distStr
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
Crown._EspRunPhase("Pallet", espPhasePallet)
local function espPhaseHook()
local hookEspEnabled = Crown.Settings["Hook ESP_Enabled"] == true
if hookEspEnabled then
local hookShowDist = isSettingActive("Hook ESP", "View Distance")
local hookHighlight = isSettingActive("Hook ESP", "Highlight Silhouette")
local hookFillColor = getFillColor("Hook ESP")
local hookFillTrans = getFillTrans("Hook ESP")
local hookOutlineColor = getOutlineColor("Hook ESP")
local hookOutlineTrans = getOutlineTrans("Hook ESP")
local hookTextColor = getTextColor("Hook ESP")
local hookStrokeColor = getTextStrokeColor("Hook ESP")
local hookName = getCustomName("Hook ESP", "Hook")
for i, hk in ipairs(cachedHooks) do
if hk and hk.Parent then
local pos = Crown._EspStaticPos(hk)
if pos then
local id = "H_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = hk
entry.HighlightEnabled = hookHighlight
entry.FillColor = hookFillColor
entry.FillTrans = hookFillTrans
entry.OutlineColor = hookOutlineColor
entry.OutlineTrans = hookOutlineTrans
entry.HighlightColor = hookFillColor
entry.HighlightTrans = hookFillTrans
entry.TextColor = hookTextColor
entry.TextStrokeColor = hookStrokeColor
entry.TeamType = "World"
if forwardDist > 0 and distSq <= 250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 2, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local distStr = hookShowDist and ("-" .. tostring(math.floor(dist * 0.28)) .. "m")
or ""
local newText = hookName .. distStr
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
Crown._EspRunPhase("Hook", espPhaseHook)
local function espPhaseVault()
local vaultEspEnabled = Crown.Settings["Vaults ESP_Enabled"] == true
if vaultEspEnabled then
vaultCtx.RefreshExtHl()
local vaultShowDist = isSettingActive("Vaults ESP", "View Distance")
local vaultHighlight = isSettingActive("Vaults ESP", "Highlight Silhouette")
local vaultFillColor = getFillColor("Vaults ESP")
local vaultFillTrans = getFillTrans("Vaults ESP")
local vaultOutlineColor = getOutlineColor("Vaults ESP")
local vaultOutlineTrans = getOutlineTrans("Vaults ESP")
local vaultTextColor = getTextColor("Vaults ESP")
local vaultStrokeColor = getTextStrokeColor("Vaults ESP")
local vaultName = getCustomName("Vaults ESP", "Vault")
for _, vl in ipairs(cachedVaults) do
if vl and vl.Parent then
local info = vaultCtx.GetVisualInfo(vl)
local posPart = info.posPart
local pos = (posPart and posPart.Parent and posPart.Position) or getPosition(vl)
if pos then
local id = "V_" .. tostring(vaultCtx.GetObjId(vl))
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
local firstVis = nil
local visCount = 0
for k = 1, #info.visibleParts do
local vp = info.visibleParts[k]
if vp and vp.Parent and vp.Transparency < 0.85 and vp.Size.Magnitude > 0.25 then
visCount = visCount + 1
if not firstVis then
firstVis = vp
end
end
end
entry.IsVault = true
entry.Adornee = vl
entry.FallbackParts = info.fallbackParts
if vaultHighlight and info.childHighlights then
for k = 1, #info.childHighlights do
local chHl = info.childHighlights[k]
if chHl and chHl.Parent and chHl ~= entry.Highlight and chHl.Enabled then
if vaultCtx.SuppressedChildHls[chHl] then
vaultCtx.PersistentExtHls[chHl] = true
else
vaultCtx.SuppressedChildHls[chHl] = true
chHl.Enabled = false
vaultCtx.ExtHlDirty = true
end
end
end
end
if vaultCtx.HasConflictingExtHighlight(vl) then
entry.CanUseHighlight = false
entry.HlAdornee = nil
elseif vl:IsA("Model") or vl:IsA("BasePart") then
if firstVis then
entry.CanUseHighlight = true
entry.HlAdornee = vl
else
entry.CanUseHighlight = false
entry.HlAdornee = nil
end
else
if visCount == 1 and firstVis then
entry.CanUseHighlight = true
entry.HlAdornee = firstVis
else
entry.CanUseHighlight = false
entry.HlAdornee = nil
end
end
entry.HighlightEnabled = vaultHighlight
entry.FillColor = vaultFillColor
entry.FillTrans = vaultFillTrans
entry.OutlineColor = vaultOutlineColor
entry.OutlineTrans = vaultOutlineTrans
entry.HighlightColor = vaultFillColor
entry.HighlightTrans = vaultFillTrans
entry.TextColor = vaultTextColor
entry.TextStrokeColor = vaultStrokeColor
entry.TeamType = "World"
if distSq <= 250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1, 0))
local isLabelVisible = (forwardDist > 0 and onScreen == true)
if isLabelVisible or distSq <= 3600 then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
entry.LabelOnScreen = isLabelVisible
if isLabelVisible then
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local distStr = vaultShowDist and ("-" .. tostring(math.floor(dist * 0.28)) .. "m")
or ""
local newText = vaultName .. distStr
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
end
else
entry.LabelOnScreen = false
entry.TargetAlpha = 0.0
end
else
entry.LabelOnScreen = false
entry.TargetAlpha = 0.0
end
end
end
end
end
end
Crown._EspRunPhase("Vault", espPhaseVault)
local function espPhaseZombie()
local zombieEspEnabled = Crown.Settings["Zombie ESP_Enabled"] == true
if zombieEspEnabled then
local zombieShowDist = isSettingActive("Zombie ESP", "View Distance")
local zombieHighlight = isSettingActive("Zombie ESP", "Highlight Silhouette")
local zombieFillColor = getFillColor("Zombie ESP")
local zombieFillTrans = getFillTrans("Zombie ESP")
local zombieOutlineColor = getOutlineColor("Zombie ESP")
local zombieOutlineTrans = getOutlineTrans("Zombie ESP")
local zombieTextColor = getTextColor("Zombie ESP")
local zombieStrokeColor = getTextStrokeColor("Zombie ESP")
local zombieName = getCustomName("Zombie ESP", "Zombie")
for i, zmb in ipairs(cachedZombies) do
if zmb and zmb.Parent then
if hasFootstepVolume(zmb) then
local pos = getPosition(zmb)
if pos then
local id = "ZB_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = zmb
entry.HighlightEnabled = zombieHighlight
entry.FillColor = zombieFillColor
entry.FillTrans = zombieFillTrans
entry.OutlineColor = zombieOutlineColor
entry.OutlineTrans = zombieOutlineTrans
entry.HighlightColor = zombieFillColor
entry.HighlightTrans = zombieFillTrans
entry.TextColor = zombieTextColor
entry.TextStrokeColor = zombieStrokeColor
entry.TeamType = "World"
if forwardDist > 0 and distSq <= 250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 1.5, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local distStr = zombieShowDist and ("-" .. tostring(math.floor(dist * 0.28)) .. "m")
or ""
local newText = zombieName .. distStr
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
end
Crown._EspRunPhase("Zombie", espPhaseZombie)
local function espPhaseBearTrap()
local bearTrapEspEnabled = Crown.Settings["Bear Trap ESP_Enabled"] == true
if bearTrapEspEnabled then
local btShowDist = isSettingActive("Bear Trap ESP", "View Distance")
local btShowArmed = isSettingActive("Bear Trap ESP", "View Armed State")
local btHighlight = isSettingActive("Bear Trap ESP", "Highlight Silhouette")
local btFillColor = getFillColor("Bear Trap ESP")
local btFillTrans = getFillTrans("Bear Trap ESP")
local btOutlineColor = getOutlineColor("Bear Trap ESP")
local btOutlineTrans = getOutlineTrans("Bear Trap ESP")
local btTextColor = getTextColor("Bear Trap ESP")
local btStrokeColor = getTextStrokeColor("Bear Trap ESP")
local btName = getCustomName("Bear Trap ESP", "Bear Trap")
for i, trap in ipairs(cachedBearTraps) do
if trap and trap.Parent then
local pos = getPosition(trap)
if pos then
local id = "BT_" .. tostring(i)
activeIds[id] = true
local entry = getOrCreateTag(id)
local toPos = pos - camPos
local forwardDist = toPos.X * camLook.X + toPos.Y * camLook.Y + toPos.Z * camLook.Z
local distSq = toPos.X * toPos.X + toPos.Y * toPos.Y + toPos.Z * toPos.Z
entry.Adornee = trap
entry.HighlightEnabled = btHighlight
entry.FillColor = btFillColor
entry.FillTrans = btFillTrans
entry.OutlineColor = btOutlineColor
entry.OutlineTrans = btOutlineTrans
entry.HighlightColor = btFillColor
entry.HighlightTrans = btFillTrans
entry.TextColor = btTextColor
entry.TextStrokeColor = btStrokeColor
entry.TeamType = "World"
if forwardDist > 0 and distSq <= 250000 then
local screenPos, onScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 0.8, 0))
if onScreen then
local dist = math.sqrt(distSq)
entry.Distance = dist
entry.TargetAlpha = 1.0
if entry.LastScreenX ~= screenPos.X or entry.LastScreenY ~= screenPos.Y then
entry.Label.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
entry.LastScreenX = screenPos.X
entry.LastScreenY = screenPos.Y
end
if entry.LastFont ~= activeFont then
entry.Label.Font = activeFont
entry.LastFont = activeFont
end
local statusText = ""
if btShowArmed then
local isTriggered = trap:GetAttribute("Triggered") == true
local isArmed = trap:GetAttribute("Armed")
if isTriggered then
statusText = "-TRIGGERED"
elseif isArmed == true then
statusText = "-ARMED"
elseif isArmed == false then
statusText = "-DISARMED"
end
end
local distStr = btShowDist and ("-" .. tostring(math.floor(dist * 0.28)) .. "m") or ""
local newText = btName .. statusText .. distStr
if entry.LastText ~= newText then
entry.Label.Text = newText
entry.LastText = newText
end
else
entry.TargetAlpha = 0.0
end
else
entry.TargetAlpha = 0.0
end
end
end
end
end
end
Crown._EspRunPhase("BearTrap", espPhaseBearTrap)
local function espPhaseTracer()
local tracersActive = Crown.Settings["Tracers_Enabled"] == true
clearDict(pooledActiveTracerIds)
local activeTracerIds = pooledActiveTracerIds
if tracersActive then
local originIdx = Crown.Settings["Tracers_Origin"] or 1
local targetIdx = Crown.Settings["Tracers_Filter"] or Crown.Settings["Tracers_Target"] or 1
if type(targetIdx) == "string" then
if targetIdx == "Killer" then
targetIdx = 2
elseif targetIdx == "Survivors" then
targetIdx = 3
elseif targetIdx == "Objectives" then
targetIdx = 4
else
targetIdx = 1
end
end
local tracerThick = tonumber(Crown.Settings["Tracers_Tracer Thickness"]) or 1
local tracerTrans = (tonumber(Crown.Settings["Tracers_Tracer Transparency"]) or 30) / 100
local tracerColor = toColor3(
Crown.Settings["Tracers_Tracer Color_Color"] or Crown.Settings["Tracers_Fill Color_Color"],
Color3.fromRGB(255, 255, 255)
)
local teamColors = isSettingActive("Tracers", "Team Adaptive Colors")
local vSize = ScreenGui.AbsoluteSize
if vSize.X < 10 or vSize.Y < 10 then
vSize = Camera.ViewportSize
end
local x1, y1 = vSize.X * 0.5, vSize.Y
if originIdx == 2 then
x1, y1 = vSize.X * 0.5, vSize.Y * 0.5
elseif originIdx == 3 then
local mPos = UserInputService:GetMouseLocation()
x1, y1 = mPos.X, mPos.Y
elseif originIdx == 4 then
x1, y1 = vSize.X * 0.5, 0
end
local tracerCount = 0
-- pemain yang masih di lobby tidak ditrace kalau kita sendiri sedang di match
local meInLobby = false
if Crown.IsLobbyTargetPlayer then
local okMe, rMe = pcall(Crown.IsLobbyTargetPlayer, LocalPlayer, LocalPlayer.Character)
meInLobby = okMe and rMe == true
end
local function getFeetPos(obj, pos)
if not pos then
return nil
end
local hrp = obj and obj:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") then
local hum = obj:FindFirstChildOfClass("Humanoid")
local hip = (hum and tonumber(hum.HipHeight)) or 2
local off = hrp.Size.Y * 0.5 + hip
if off < 2.9 then
off = 2.9
end
return pos - Vector3.new(0, off, 0)
end
return pos
end
local function pushTracerTarget(tid, tpos, tcol)
tracerCount = tracerCount + 1
local slot = pooledTracerTargets[tracerCount]
if not slot then
slot = {}
pooledTracerTargets[tracerCount] = slot
end
slot.Id = tid
slot.Pos = tpos
slot.Color = tcol
end
if targetIdx == 1 or targetIdx == 2 or targetIdx == 3 then
clearDict(pooledSeenChars)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer then
local isK = isKiller(p)
local matches = false
if targetIdx == 1 then
matches = true
elseif targetIdx == 2 and isK then
matches = true
elseif targetIdx == 3 and not isK then
matches = true
end
if matches then
local char = p.Character or workspace:FindFirstChild(p.Name)
local skipLobby = false
if not meInLobby and Crown.IsLobbyTargetPlayer then
local okL, lb = pcall(Crown.IsLobbyTargetPlayer, p, char)
skipLobby = okL and lb == true
end
local pos = (not skipLobby) and getPosition(char) or nil
if pos then
pooledSeenChars[char] = true
local c = tracerColor
if teamColors then
if isK then
c = Color3.fromRGB(240, 240, 240)
elseif survUseHealthColors then
local tState = getPlayerState(char)
c = (tState == "Healed") and survHealthyColor or survInjuredColor
else
c = Color3.fromRGB(160, 160, 160)
end
end
pushTracerTarget("P_" .. p.Name, getFeetPos(char, pos), c)
end
end
end
end
if targetIdx == 1 or targetIdx == 2 then
for _, bot in ipairs(botCtx.KillerBots) do
if bot and bot.Parent and not pooledSeenChars[bot] then
local bHum = bot:FindFirstChildOfClass("Humanoid")
if not bHum or bHum.Health > 0 then
local pos = getPosition(bot)
if pos then
pooledSeenChars[bot] = true
local c = teamColors and Color3.fromRGB(240, 240, 240) or tracerColor
pushTracerTarget("KB_" .. botCtx.GetId(bot), getFeetPos(bot, pos), c)
end
end
end
end
end
if targetIdx == 1 or targetIdx == 3 then
for _, bot in ipairs(botCtx.SurvBots) do
if
bot
and bot.Parent
and not pooledSeenChars[bot]
and Players:GetPlayerFromCharacter(bot) == nil
then
local bHum = bot:FindFirstChildOfClass("Humanoid")
if not bHum or bHum.Health > 0 then
local pos = getPosition(bot)
if pos then
pooledSeenChars[bot] = true
local c = tracerColor
if teamColors then
if survUseHealthColors then
local tState = getPlayerState(bot)
c = (tState == "Healed") and survHealthyColor or survInjuredColor
else
c = Color3.fromRGB(160, 160, 160)
end
end
pushTracerTarget("SB_" .. botCtx.GetId(bot), getFeetPos(bot, pos), c)
end
end
end
end
end
end
if targetIdx == 4 then
for i, gen in ipairs(cachedGenerators) do
if gen and gen.Parent and gen:GetAttribute("RepairProgress") ~= nil and (genShowCompleted or not isGeneratorCompleted(gen)) then
local pos = Crown._EspStaticPos(gen)
if pos then
pushTracerTarget(
"G_" .. i,
pos,
teamColors and Color3.fromRGB(210, 210, 210) or tracerColor
)
end
end
end
for i, lever in ipairs(cachedGates) do
local pos = Crown._EspStaticPos(lever)
if pos then
pushTracerTarget("EG_" .. i, pos, teamColors and Color3.fromRGB(210, 210, 210) or tracerColor)
end
end
end
for idx = 1, tracerCount do
local tInfo = pooledTracerTargets[idx]
local toTarg = tInfo.Pos - camPos
local fDist = toTarg.X * camLook.X + toTarg.Y * camLook.Y + toTarg.Z * camLook.Z
if fDist > 0 then
local sPos, onScreen = Camera:WorldToViewportPoint(tInfo.Pos)
if onScreen and sPos.Z > 0 then
activeTracerIds[tInfo.Id] = true
local line = getOrCreateTracer(tInfo.Id)
local dx = sPos.X - x1
local dy = sPos.Y - y1
local dist = math.sqrt(dx * dx + dy * dy)
local angle = math.deg(math.atan2(dy, dx))
line.Size = UDim2.new(0, dist, 0, tracerThick)
line.Position = UDim2.new(0, (x1 + sPos.X) * 0.5, 0, (y1 + sPos.Y) * 0.5)
line.Rotation = angle
line.BackgroundColor3 = tInfo.Color
line.BackgroundTransparency = tracerTrans
if not line.Visible then
line.Visible = true
end
end
end
end
end
for tId, line in pairs(TracerPool) do
if not activeTracerIds[tId] and line.Visible then
line.Visible = false
end
end
end
Crown._EspRunPhase("Tracer", espPhaseTracer)
local function espPhaseFinal()
local frameTextSize = getEspTextSize()
local globalHideText = (Crown.Settings["Master Switch_Hide Text"] == true)
or (Crown.Settings["ESP Text Font_Hide Text"] == true)
pooledHideByPrefix.K = globalHideText or (isSettingActive("Killer ESP", "Hide Text") == true)
pooledHideByPrefix.S = globalHideText or (isSettingActive("Survivor ESP", "Hide Text") == true)
pooledHideByPrefix.ME = globalHideText or (isSettingActive("Me ESP", "Hide Text") == true)
pooledHideByPrefix.G = globalHideText or (Crown.Settings["Generator ESP_Hide Text"] == true)
pooledHideByPrefix.EG = globalHideText or (isSettingActive("Exit Gate ESP", "Hide Text") == true)
pooledHideByPrefix.P = globalHideText or (isSettingActive("Pallet ESP", "Hide Text") == true)
pooledHideByPrefix.H = globalHideText or (isSettingActive("Hook ESP", "Hide Text") == true)
pooledHideByPrefix.V = globalHideText or (isSettingActive("Vaults ESP", "Hide Text") == true)
pooledHideByPrefix.ZB = globalHideText or (isSettingActive("Zombie ESP", "Hide Text") == true)
pooledHideByPrefix.BT = globalHideText or (isSettingActive("Bear Trap ESP", "Hide Text") == true)
local tier1Hl = vaultCtx.Tier1Hl
local tier2Hl = vaultCtx.Tier2Hl
local grantedHl = vaultCtx.GrantedHl
local deadTagIds = vaultCtx.DeadTagIds
table.clear(tier1Hl)
table.clear(tier2Hl)
clearDict(grantedHl)
table.clear(deadTagIds)
for tagId, entry in pairs(TagPool) do
if not activeIds[tagId] then
entry.TargetAlpha = 0.0
end
if entry.Alpha > 0.005 or entry.TargetAlpha > 0.005 then
entry.Alpha = entry.Alpha + (entry.TargetAlpha - entry.Alpha) * math.clamp(dt * 14, 0, 1)
if entry.TargetAlpha == 1.0 and entry.Alpha > 0.95 then
entry.Alpha = 1.0
elseif entry.TargetAlpha == 0.0 and entry.Alpha < 0.05 then
entry.Alpha = 0.0
end
if entry.Alpha > 0.01 then
local pref = entry.Prefix
local hideThisText = globalHideText
or (entry.LabelOnScreen == false)
or (pref ~= "" and pooledHideByPrefix[pref] == true)
if hideThisText then
if entry.LastVisible then
entry.Label.Visible = false
entry.LastVisible = false
end
else
if not entry.LastVisible then
entry.Label.Visible = true
entry.LastVisible = true
end
local tszNow = frameTextSize
if entry.LastTextSize ~= tszNow then
entry.Label.TextSize = tszNow
entry.Label.Size = UDim2.new(0, math.floor(tszNow * 14.5), 0, math.floor(tszNow * 3.2))
entry.LastTextSize = tszNow
end
local tColor = entry.TextColor or Color3.fromRGB(255, 255, 255)
if entry.LastTextColor ~= tColor or entry.Label.TextColor3 ~= tColor then
entry.Label.TextColor3 = tColor
entry.LastTextColor = tColor
end
local sColor = entry.TextStrokeColor or Color3.fromRGB(0, 0, 0)
if entry.LastStrokeColor ~= sColor or entry.Label.TextStrokeColor3 ~= sColor then
entry.Label.TextStrokeColor3 = sColor
entry.LastStrokeColor = sColor
end
local targetTextTrans = 1 - entry.Alpha
if math.abs(entry.LastTextTrans - targetTextTrans) > 0.015 or entry.Alpha == 1.0 then
entry.Label.TextTransparency = targetTextTrans
entry.LastTextTrans = targetTextTrans
end
local targetStrokeTrans = 1 - (entry.Alpha * 0.7)
if math.abs(entry.LastStrokeTrans - targetStrokeTrans) > 0.015 or entry.Alpha == 1.0 then
entry.Label.TextStrokeTransparency = targetStrokeTrans
entry.LastStrokeTrans = targetStrokeTrans
end
end
local hlTarget = entry.HlAdornee or entry.Adornee
if
entry.Highlight
and entry.CanUseHighlight ~= false
and entry.HighlightEnabled == true
and hlTarget ~= nil
and hlTarget.Parent ~= nil
and entry.Alpha > 0.1
then
if entry.TeamType == "World" then
table.insert(tier2Hl, entry)
else
table.insert(tier1Hl, entry)
end
end
else
if entry.LastVisible then
entry.Label.Visible = false
entry.LastVisible = false
end
if entry.Highlight and entry.LastHlEnabled then
entry.Highlight.Enabled = false
entry.Highlight.Adornee = nil
entry.LastHlEnabled = false
entry.LastHlAdornee = nil
end
vaultCtx.HideBoxes(entry)
entry.Alpha = 0.0
if
(entry.IsVault or entry.IsTempBot)
and (not activeIds[tagId] or not entry.Adornee or not entry.Adornee.Parent)
then
table.insert(deadTagIds, tagId)
end
end
else
if entry.Alpha ~= 0.0 then
entry.Alpha = 0.0
end
if entry.LastVisible then
entry.Label.Visible = false
entry.LastVisible = false
end
if entry.Highlight and entry.LastHlEnabled then
entry.Highlight.Enabled = false
entry.Highlight.Adornee = nil
entry.LastHlEnabled = false
entry.LastHlAdornee = nil
end
vaultCtx.HideBoxes(entry)
if
(entry.IsVault or entry.IsTempBot)
and (not activeIds[tagId] or not entry.Adornee or not entry.Adornee.Parent)
then
table.insert(deadTagIds, tagId)
end
end
end
if #tier1Hl > 1 then
table.sort(tier1Hl, vaultCtx.CompareDist)
end
if #tier2Hl > 1 then
table.sort(tier2Hl, vaultCtx.CompareDist)
end
vaultCtx.RefreshExtHl()
local occupiedHls = math.max(vaultCtx.ExtActiveCount or 0, vaultCtx.NoAuraCount or 0)
local maxEngineHighlights = math.clamp(29 - occupiedHls, 0, 26)
local activeHighlightCount = 0
for i = 1, #tier1Hl do
if activeHighlightCount >= maxEngineHighlights then
break
end
grantedHl[tier1Hl[i]] = true
activeHighlightCount = activeHighlightCount + 1
end
for i = 1, #tier2Hl do
if activeHighlightCount >= maxEngineHighlights then
break
end
grantedHl[tier2Hl[i]] = true
activeHighlightCount = activeHighlightCount + 1
end
do
local dgi = Crown.EspDiagInfo
dgi.max, dgi.occupied, dgi.t1, dgi.t2, dgi.granted = maxEngineHighlights, occupiedHls, #tier1Hl, #tier2Hl, activeHighlightCount
end
local hlEnableQueue = vaultCtx.HlEnable
local hlEnableCount = 0
for _, entry in pairs(TagPool) do
if entry.Alpha > 0.01 then
local wantsHl = (entry.HighlightEnabled == true)
and (entry.Adornee ~= nil)
and (entry.Adornee.Parent ~= nil)
and (entry.Alpha > 0.1)
local targetHlEnabled = wantsHl and (entry.Highlight ~= nil) and (grantedHl[entry] == true)
local hlTarget = entry.HlAdornee or entry.Adornee
if targetHlEnabled and (not hlTarget or not hlTarget.Parent) then
targetHlEnabled = false
end
local baseFillColor = entry.FillColor or entry.HighlightColor or Color3.fromRGB(255, 255, 255)
local finalOutlineColor = entry.OutlineColor or Color3.fromRGB(255, 255, 255)
local baseFillTrans = math.clamp(entry.FillTrans or entry.HighlightTrans or 0.5, 0, 1)
local targetFillTrans = 1 - (entry.Alpha * (1 - baseFillTrans))
local baseOutlineTrans = math.clamp(entry.OutlineTrans or 0.0, 0, 1)
local targetOutlineTrans = 1 - (entry.Alpha * (1 - baseOutlineTrans))
if targetHlEnabled and entry.Highlight then
hlEnableCount = hlEnableCount + 1
hlEnableQueue[hlEnableCount] = entry
entry._PendHlTarget = hlTarget
entry._PendFillColor = baseFillColor
entry._PendOutlineColor = finalOutlineColor
entry._PendFillTrans = targetFillTrans
entry._PendOutlineTrans = targetOutlineTrans
elseif entry.Highlight then
if entry.LastHlEnabled then
entry.Highlight.Enabled = false
entry.LastHlEnabled = false
end
if entry.LastHlAdornee ~= nil then
entry.Highlight.Adornee = nil
entry.LastHlAdornee = nil
end
end
if entry.IsVault then
local useFallback = wantsHl and not targetHlEnabled
vaultCtx.ApplyBoxes(
entry,
useFallback,
baseFillColor,
finalOutlineColor,
targetFillTrans,
targetOutlineTrans
)
end
end
end
for i = 1, hlEnableCount do
local entry = hlEnableQueue[i]
local hl = entry.Highlight
local hlTarget = entry._PendHlTarget
local baseFillColor = entry._PendFillColor
local finalOutlineColor = entry._PendOutlineColor
local targetFillTrans = entry._PendFillTrans
local targetOutlineTrans = entry._PendOutlineTrans
if entry.LastHlAdornee ~= hlTarget then
hl.Adornee = hlTarget
entry.LastHlAdornee = hlTarget
end
if entry.LastFillColor ~= baseFillColor then
hl.FillColor = baseFillColor
entry.LastFillColor = baseFillColor
end
if entry.LastOutlineColor ~= finalOutlineColor then
hl.OutlineColor = finalOutlineColor
entry.LastOutlineColor = finalOutlineColor
end
if math.abs(entry.LastFillTrans - targetFillTrans) > 0.02 or entry.Alpha == 1.0 then
hl.FillTransparency = targetFillTrans
entry.LastFillTrans = targetFillTrans
end
if math.abs(entry.LastOutlineTrans - targetOutlineTrans) > 0.02 or entry.Alpha == 1.0 then
hl.OutlineTransparency = targetOutlineTrans
entry.LastOutlineTrans = targetOutlineTrans
end
if not entry.LastHlEnabled then
hl.Enabled = true
entry.LastHlEnabled = true
end
hlEnableQueue[i] = nil
end
for i = 1, #deadTagIds do
local deadId = deadTagIds[i]
local deadEntry = TagPool[deadId]
if deadEntry then
if deadEntry.Highlight then
pcall(function()
deadEntry.Highlight.Enabled = false
deadEntry.Highlight.Adornee = nil
deadEntry.Highlight:Destroy()
end)
end
if deadEntry.Label then
pcall(function()
deadEntry.Label:Destroy()
end)
end
if deadEntry.FallbackBoxes then
for j = 1, #deadEntry.FallbackBoxes do
local b = deadEntry.FallbackBoxes[j]
if b then
pcall(function()
b.Visible = false
b.Adornee = nil
b:Destroy()
end)
end
end
end
TagPool[deadId] = nil
end
end
end
Crown._EspRunPhase("Final", espPhaseFinal)
local ep = Crown._EspPerf
if not ep then
ep = { n = 0, sum = 0, max = 0 }
Crown._EspPerf = ep
end
local el = (os.clock() - Crown._EspT0) * 1000
ep.n = ep.n + 1
ep.sum = ep.sum + el
if el > ep.max then
ep.max = el
end
end)
_G.RICK_ESP_PERF = function()
local ep = Crown._EspPerf
if ep and ep.n > 0 then
print(("[RICK-ESP-PERF] frames=%d avg=%.3f ms max=%.3f ms (ESP render callback only)"):format(ep.n, ep.sum / ep.n, ep.max))
else
print("[RICK-ESP-PERF] belum ada data (master switch off / belum di match)")
end
Crown._EspPerf = nil
end
end
