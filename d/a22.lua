-- RICK module: InitTrajectoryLine (auto-split)
local E = ...
local Crown = E.Crown
return function()
local rs5 = game:GetService("RunService")
local pl5 = game:GetService("Players")
local TRI_DEPTH = 8.5
local TRI_HALF_W = 5.75
local TRI_W = 0.22
local TRI_DASH = 0.9
local TRI_GAP = 0.55
local TRI_DASHES = {}
do
        local pApex = Vector3.new(0, 0, 0)
        local pLeft = Vector3.new(-TRI_HALF_W, 0, -TRI_DEPTH)
        local pRight = Vector3.new(TRI_HALF_W, 0, -TRI_DEPTH)
        local function addSide(pa, pb)
                local len = (pb - pa).Magnitude
                local n = math.max(3, math.floor(len / (TRI_DASH + TRI_GAP) + 0.5))
                local cell = len / n
                local dl = cell * (TRI_DASH / (TRI_DASH + TRI_GAP))
                local dir = (pb - pa).Unit
                for i = 1, n do
                        local s = (i - 1) * cell + (cell - dl) / 2
                        TRI_DASHES[#TRI_DASHES + 1] = { pa + dir * s, pa + dir * (s + dl) }
                end
        end
        addSide(pApex, pLeft)
        addSide(pApex, pRight)
        addSide(pLeft, pRight)
end
local RING_SEGS = 24
local RING_ACTIVE = 0
local TRAJ_REACH = 4.5
local TRAJ_MARGIN = 1.35
local COL_HIT = Color3.fromRGB(255, 70, 70)
local COL_SAFE = Color3.fromRGB(70, 235, 120)
local COL_IDLE = Color3.fromRGB(235, 238, 245)
local COL_RING = Color3.fromRGB(255, 60, 60)
local trajFolder = nil
local trajAnchor = nil
local trajBeamSet = nil
local trajOwner = nil
local ringFolder = nil
local ringAnchor = nil
local ringBeamSet = nil
local ringOwner = nil
local trajLead = 0.8
local trajGyOff = -3
local ringGyOff = -3
local trajScanAcc, trajBestChar, trajBestD = 0, nil, math.huge
local trajTimer = 0
local function trajClear()
if trajFolder and trajFolder.Parent then
pcall(function()
trajFolder:Destroy()
end)
end
if trajAnchor then
for _, a in ipairs(trajAnchor) do
pcall(function()
a:Destroy()
end)
end
end
if ringFolder and ringFolder.Parent then
pcall(function()
ringFolder:Destroy()
end)
end
if ringAnchor then
for _, a in ipairs(ringAnchor) do
pcall(function()
a:Destroy()
end)
end
end
trajFolder = nil
trajAnchor = nil
trajBeamSet = nil
trajOwner = nil
ringFolder = nil
ringAnchor = nil
ringBeamSet = nil
ringOwner = nil
end
local function trajPick(myHrp, kHrp)
local nowT = os.clock()
local ep = _G.HR7_HEAD_PRED
if ep and ep.t and (nowT - ep.t) < 0.25 then
if ep.conf == true and ep.willHit == false then
return COL_SAFE
end
if ep.willHit == true and ep.tti and ep.tti <= trajLead + 0.4 then
return COL_HIT
end
return COL_IDLE
end
local kv = kHrp.AssemblyLinearVelocity
local mv = myHrp.AssemblyLinearVelocity
local relPx = kHrp.Position.X - myHrp.Position.X
local relPz = kHrp.Position.Z - myHrp.Position.Z
local relVx = kv.X - mv.X
local relVz = kv.Z - mv.Z
local vv = relVx * relVx + relVz * relVz
local pp = relPx * relPx + relPz * relPz
if vv < 36 or pp < 0.01 then
return COL_IDLE
end
local tStar = -(relPx * relVx + relPz * relVz) / vv
local missDist
if tStar < 0 then
missDist = math.sqrt(relPx * relPx + relPz * relPz)
else
local cx5 = relPx + relVx * tStar
local cz5 = relPz + relVz * tStar
missDist = math.sqrt(cx5 * cx5 + cz5 * cz5)
end
if tStar >= 0 and tStar <= trajLead + 0.4 and missDist <= TRAJ_REACH then
return COL_HIT
end
if missDist >= TRAJ_REACH * TRAJ_MARGIN and (tStar < 0 or tStar <= trajLead + 0.4) then
return COL_SAFE
end
return COL_IDLE
end
local trajRP = RaycastParams.new()
trajRP.FilterType = Enum.RaycastFilterType.Exclude
local trajPosGy, trajColApplied = nil, nil
local function trajStep(dt)
if Crown.Settings["Auto Parry_Enabled"] ~= true then
trajClear()
return
end
local myChar = pl5.LocalPlayer and pl5.LocalPlayer.Character
local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
if not myHrp then
trajClear()
return
end
trajScanAcc = trajScanAcc + dt
if trajScanAcc >= 0.25 or trajBestChar == nil then
trajScanAcc = 0
local bestChar, bestD = nil, math.huge
for _, p in ipairs(pl5:GetPlayers()) do
if p ~= pl5.LocalPlayer then
local isK = false
if p:GetAttribute("Role") == "Killer" or p:GetAttribute("IsKiller") == true then
isK = true
end
local ch = p.Character
if ch and not isK and (ch:GetAttribute("Role") == "Killer"
or ch:GetAttribute("IsKiller") == true
or ch:GetAttribute("MorphedKiller") ~= nil
or ch:FindFirstChild("MorphedKiller")
or ch:FindFirstChild("Lookscriptkiller", true)) then
isK = true
end
if not isK and p.Team then
local tn = p.Team.Name:lower()
if tn:find("killer") or tn:find("slasher")
or tn:find("hunter") or tn:find("monster") then
isK = true
end
end
if isK and ch and ch:FindFirstChild("HumanoidRootPart") then
local khu = ch:FindFirstChildOfClass("Humanoid")
if khu and khu.Health > 0 then
local dd = (ch.HumanoidRootPart.Position - myHrp.Position).Magnitude
if dd < bestD then
bestD = dd
bestChar = ch
end
end
end
end
end
if not bestChar then
local kf = workspace:FindFirstChild("Killers")
if kf then
for _, child in ipairs(kf:GetChildren()) do
if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid")
and child:FindFirstChild("HumanoidRootPart") then
local khu = child:FindFirstChildOfClass("Humanoid")
if khu and khu.Health > 0 then
local dd = (child.HumanoidRootPart.Position - myHrp.Position).Magnitude
if dd < bestD then
bestD = dd
bestChar = child
end
end
end
end
end
end
trajBestChar = bestChar
trajBestD = bestD
end
local kChar = trajBestChar
if not kChar or not kChar.Parent or (trajBestD or math.huge) > 60 then
trajClear()
return
end
local kHrp = kChar:FindFirstChild("HumanoidRootPart")
if not kHrp then
return
end
local kv = kHrp.AssemblyLinearVelocity
trajTimer = trajTimer + dt
local needUpd = (trajOwner ~= kChar)
or (trajTimer >= 0.12)
or (trajFolder == nil)
or (trajFolder.Parent == nil)
or (ringOwner ~= myChar)
or (ringFolder == nil)
or (ringFolder.Parent == nil)
if not needUpd then
return
end
trajTimer = 0
local col = trajPick(myHrp, kHrp)
local gy = kHrp.Position.Y - 3
trajRP.FilterDescendantsInstances = { kChar, myChar }
local okR, hit = pcall(workspace.Raycast, workspace, kHrp.Position, Vector3.new(0, -16, 0), trajRP)
if okR and hit then
gy = hit.Position.Y
end
trajGyOff = (gy + 0.1) - kHrp.Position.Y
if RING_ACTIVE > 0 then
local gy2 = myHrp.Position.Y - 3
local okR2, hit2 = pcall(workspace.Raycast, workspace, myHrp.Position, Vector3.new(0, -16, 0), trajRP)
if okR2 and hit2 then
gy2 = hit2.Position.Y
end
ringGyOff = (gy2 + 0.1) - myHrp.Position.Y
end
if trajOwner ~= kChar or not trajFolder or not trajFolder.Parent then
if trajFolder and trajFolder.Parent then
pcall(function()
trajFolder:Destroy()
end)
end
if trajAnchor then
for _, a in ipairs(trajAnchor) do
pcall(function()
a:Destroy()
end)
end
end
trajFolder = Instance.new("Folder")
trajFolder.Name = "RICK_TrajTri"
trajFolder.Parent = workspace
trajAnchor = {}
trajBeamSet = {}
for k = 1, #TRI_DASHES do
local a0 = Instance.new("Attachment")
a0.Name = "RICK_TrajDash" .. k .. "a"
a0.Parent = kHrp
local a1 = Instance.new("Attachment")
a1.Name = "RICK_TrajDash" .. k .. "b"
a1.Parent = kHrp
local b5 = Instance.new("Beam")
b5.Attachment0 = a0
b5.Attachment1 = a1
b5.Color = ColorSequence.new(col)
b5.LightEmission = 1
b5.LightInfluence = 0
b5.FaceCamera = true
b5.Segments = 1
b5.Width0 = TRI_W
b5.Width1 = TRI_W
b5.Transparency = NumberSequence.new(0.12)
b5.Parent = trajFolder
trajBeamSet[k] = b5
trajAnchor[2 * k - 1] = a0
trajAnchor[2 * k] = a1
end
trajPosGy, trajColApplied = nil, nil
trajOwner = kChar
end
if trajPosGy ~= trajGyOff then
trajPosGy = trajGyOff
for k = 1, #TRI_DASHES do
local dsh = TRI_DASHES[k]
trajAnchor[2 * k - 1].Position = Vector3.new(dsh[1].X, trajGyOff, dsh[1].Z)
trajAnchor[2 * k].Position = Vector3.new(dsh[2].X, trajGyOff, dsh[2].Z)
end
end
if trajColApplied ~= col then
trajColApplied = col
local cs = ColorSequence.new(col)
for _, b5 in ipairs(trajBeamSet) do
b5.Color = cs
end
end
if ringOwner ~= myChar or not ringFolder or not ringFolder.Parent then
if ringFolder and ringFolder.Parent then
pcall(function()
ringFolder:Destroy()
end)
end
if ringAnchor then
for _, a in ipairs(ringAnchor) do
pcall(function()
a:Destroy()
end)
end
end
ringFolder = Instance.new("Folder")
ringFolder.Name = "RICK_ParryRing"
ringFolder.Parent = workspace
ringAnchor = {}
ringBeamSet = {}
for i = 1, RING_ACTIVE do
local ang = (i - 1) / RING_SEGS * math.pi * 2
local ang2 = i / RING_SEGS * math.pi * 2
local a0 = Instance.new("Attachment")
a0.Name = "RICK_Ring" .. i .. "a"
a0.Parent = myHrp
local a1 = Instance.new("Attachment")
a1.Name = "RICK_Ring" .. i .. "b"
a1.Parent = myHrp
local b5 = Instance.new("Beam")
b5.Attachment0 = a0
b5.Attachment1 = a1
b5.Color = ColorSequence.new(COL_RING)
b5.LightEmission = 1
b5.LightInfluence = 0
b5.FaceCamera = true
b5.Segments = 1
b5.Width0 = 0.5
b5.Width1 = 0.5
b5.Transparency = NumberSequence.new(0.15)
b5.Parent = ringFolder
ringAnchor[2 * i - 1] = a0
ringAnchor[2 * i] = a1
ringBeamSet[i] = b5
ringAnchor[2 * i - 1].Position = Vector3.new(math.sin(ang) * TRAJ_REACH, ringGyOff, math.cos(ang) * TRAJ_REACH)
ringAnchor[2 * i].Position = Vector3.new(math.sin(ang2) * TRAJ_REACH, ringGyOff, math.cos(ang2) * TRAJ_REACH)
end
ringOwner = myChar
else
for i = 1, RING_ACTIVE do
local ang = (i - 1) / RING_SEGS * math.pi * 2
local ang2 = i / RING_SEGS * math.pi * 2
ringAnchor[2 * i - 1].Position = Vector3.new(math.sin(ang) * TRAJ_REACH, ringGyOff, math.cos(ang) * TRAJ_REACH)
ringAnchor[2 * i].Position = Vector3.new(math.sin(ang2) * TRAJ_REACH, ringGyOff, math.cos(ang2) * TRAJ_REACH)
end
end
end
local trajConn
trajConn = rs5.Heartbeat:Connect(function(dt)
if Crown._Unloaded then
if trajConn then
trajConn:Disconnect()
end
trajClear()
return
end
pcall(trajStep, dt)
end)
table.insert(Crown.Connections, trajConn)
end
