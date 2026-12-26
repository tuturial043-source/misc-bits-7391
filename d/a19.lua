-- RICK module: InitLocoEngine (auto-split)
local E = ...
local CollectionService = E.CollectionService
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local isInActiveGameTeam = E.isInActiveGameTeam
local isKiller = E.isKiller
local setOpt = E.setOpt
return function()
local isSpeedBoostActive = false
local activeBoostChar = nil
local lastGraceStamp = 0
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
pcall(function()
rayParams.RespectCanCollide = true
end)
local lastFilteredChar = nil
local lastFilterSync = 0
local climbRootNames = { "climb_obsessing", "climb_collisoning", "climb_collisioning", "climb_colliding" }
local function syncRayFilter(char, now)
if char == lastFilteredChar and (now - lastFilterSync) < 2.0 then
return
end
lastFilteredChar = char
lastFilterSync = now
local filter = { char }
local ghostFolder = workspace:FindFirstChild("Crown_GhostVisuals")
if ghostFolder then
filter[#filter + 1] = ghostFolder
end
for i = 1, #climbRootNames do
local root = workspace:FindFirstChild(climbRootNames[i])
if root then
local cm = root:FindFirstChild(LocalPlayer.Name)
if cm then
filter[#filter + 1] = cm
end
end
end
rayParams.FilterDescendantsInstances = filter
end
local function clearCharBoostAttributes(char)
if not char then
return
end
pcall(char.SetAttribute, char, "donttrack", nil)
pcall(char.SetAttribute, char, "AC_MovementGraceUntil", nil)
pcall(char.SetAttribute, char, "AC_AllowedSpeed", nil)
pcall(char.SetAttribute, char, "NetTraversalUntil", nil)
pcall(char.SetAttribute, char, "ForensicsLaunch", nil)
end
local function clearBoostState()
isSpeedBoostActive = false
lastGraceStamp = 0
if activeBoostChar then
clearCharBoostAttributes(activeBoostChar)
activeBoostChar = nil
end
end
if LocalPlayer and LocalPlayer.Character then
clearCharBoostAttributes(LocalPlayer.Character)
end
local function isActionLocked(char, hrp)
if not char then
return true
end
if Crown._IsInteractingPrompt then
return true
end
if hrp and CollectionService then
local ok, hasTag = pcall(CollectionService.HasTag, CollectionService, hrp, "doing action")
if ok and hasTag then
return true
end
end
local ci = char:FindFirstChild("CheckInterractable")
if ci then
if
ci:GetAttribute("isVaulting") == true
or ci:GetAttribute("isSliding") == true
or ci:GetAttribute("isRepairing") == true
or ci:GetAttribute("isHealing") == true
or ci:GetAttribute("isUnhooking") == true
or ci:GetAttribute("isCarried") == true
or ci:GetAttribute("isDisarming") == true
or ci:GetAttribute("isExiting") == true
then
return true
end
end
if
char:GetAttribute("isvaulting") == true
or char:GetAttribute("issliding") == true
or char:GetAttribute("IsStunned") == true
or char:GetAttribute("Immobile") == true
or char:GetAttribute("IsHooked") == true
or char:GetAttribute("Knocked") == true
or char:GetAttribute("IsCarried") == true
or char:GetAttribute("downed") == true
or char:GetAttribute("hooked") == true
or char:GetAttribute("Trapped") == true
or char:GetAttribute("Repairing") == true
or char:GetAttribute("Healing") == true
then
return true
end
if
LocalPlayer:GetAttribute("downed") == true
or LocalPlayer:GetAttribute("hooked") == true
or LocalPlayer:GetAttribute("Knocked") == true
then
return true
end
return false
end
local lastLocomotionIsKiller = isKiller(LocalPlayer)
local simSignal = RunService.PostSimulation or RunService.Heartbeat
local locomotionConn = simSignal:Connect(function(dt)
if Crown._Unloaded or Crown._Teleporting then
return
end
local cam = workspace.CurrentCamera
local inCutscene = cam and cam.CameraType == Enum.CameraType.Scriptable
if inCutscene or not isInActiveGameTeam(LocalPlayer) then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local curIsKiller = isKiller(LocalPlayer)
if curIsKiller ~= lastLocomotionIsKiller then
lastLocomotionIsKiller = curIsKiller
if isSpeedBoostActive then
clearBoostState()
end
end
if Crown.Settings["Speed Boost_Enabled"] ~= true then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local rawPct = tonumber(Crown.Settings["Speed Boost_Speed Multiplier"])
if rawPct == nil then
rawPct = 35
end
local mult = math.clamp(1.0 + math.floor(rawPct + 0.5) / 100, 1.0, 1.05)
local deltaMult = mult - 1.0
if math.abs(deltaMult) < 0.001 then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local char = LocalPlayer.Character
if not char or not char.Parent then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
local hum = char:FindFirstChildWhichIsA("Humanoid")
if not hrp or not hum or hum.Health <= 0 or hrp.Anchored then
if isSpeedBoostActive then
clearBoostState()
end
return
end
if isActionLocked(char, hrp) or hrp:FindFirstChild("RushVelocity") ~= nil then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local moveDir = hum.MoveDirection
local flatMagSq = moveDir.X * moveDir.X + moveDir.Z * moveDir.Z
if flatMagSq < 0.0025 then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local gameWalkSpeed = hum.WalkSpeed
if gameWalkSpeed <= 0.1 then
if isSpeedBoostActive then
clearBoostState()
end
return
end
local cappedWalkSpeed = math.clamp(gameWalkSpeed, 0, 26)
local invFlatMag = 1 / math.sqrt(flatMagSq)
local dirX = moveDir.X * invFlatMag
local dirZ = moveDir.Z * invFlatMag
local curVel = hrp.AssemblyLinearVelocity
local horizSpeed = math.sqrt(curVel.X * curVel.X + curVel.Z * curVel.Z)
local maxSafeHoriz = math.max(cappedWalkSpeed + 3.5, 21.5)
if horizSpeed > maxSafeHoriz then
local vScale = maxSafeHoriz / horizSpeed
curVel = Vector3.new(curVel.X * vScale, math.clamp(curVel.Y, -75, 55), curVel.Z * vScale)
hrp.AssemblyLinearVelocity = curVel
horizSpeed = maxSafeHoriz
end
-- mode: 1 = Legit (engine v7), 2 = Agresif (engine v10)
local aggressive = tonumber(Crown.Settings["Speed Boost_Mode"]) == 2
local baseSpeed
if aggressive then
baseSpeed = math.clamp(horizSpeed, 0, cappedWalkSpeed)
else
baseSpeed = math.clamp(curVel.X * dirX + curVel.Z * dirZ, 0, cappedWalkSpeed)
end
if baseSpeed <= 0.05 then
return
end
local now = os.clock()
if activeBoostChar and activeBoostChar ~= char then
clearCharBoostAttributes(activeBoostChar)
end
activeBoostChar = char
isSpeedBoostActive = true
if deltaMult > 0 and (now - lastGraceStamp) >= 0.4 then
lastGraceStamp = now
local allowedSpd = math.ceil(math.max(24, cappedWalkSpeed * mult + 6))
local graceUntil = workspace:GetServerTimeNow() + 1.2
pcall(char.SetAttribute, char, "donttrack", true)
pcall(char.SetAttribute, char, "AC_AllowedSpeed", allowedSpd)
pcall(char.SetAttribute, char, "AC_MovementGraceUntil", graceUntil)
pcall(char.SetAttribute, char, "NetTraversalUntil", graceUntil)
end
local clampedDt = math.clamp(dt or 0.0166667, 0.0005, 0.05)
local stepDirX, stepDirZ = dirX, dirZ
local rawStepDist
if aggressive then
-- belok responsif: CFrame menutup selisih antara arah input dan momentum fisika
local targetSpeed = cappedWalkSpeed * mult
local corrX = dirX * targetSpeed - curVel.X
local corrZ = dirZ * targetSpeed - curVel.Z
local corrMag = math.sqrt(corrX * corrX + corrZ * corrZ)
rawStepDist = math.min(corrMag, targetSpeed * 2) * clampedDt
if corrMag > 0.0001 then
stepDirX = corrX / corrMag
stepDirZ = corrZ / corrMag
end
else
rawStepDist = baseSpeed * math.abs(deltaMult) * clampedDt
end
if rawStepDist <= 0.00005 then
return
end
syncRayFilter(char, now)
local stepSign = 1
local subCount = 1
if aggressive and deltaMult * 100 > 1 then
subCount = math.clamp(math.ceil(rawStepDist / 0.75), 1, 6)
end
local pieceDist = rawStepDist / subCount
local startPos = hrp.Position
local curPos = startPos
local bodyRadius = 1.25
for _ = 1, subCount do
local castLen = pieceDist + bodyRadius
local castVec = Vector3.new(stepDirX * castLen, 0, stepDirZ * castLen)
local hitWaist = workspace:Raycast(curPos, castVec, rayParams)
local hitKnee = workspace:Raycast(Vector3.new(curPos.X, curPos.Y - 1.25, curPos.Z), castVec, rayParams)
local wallHit = nil
if hitWaist and hitWaist.Normal.Y < 0.48 then
wallHit = hitWaist
end
if hitKnee and hitKnee.Normal.Y < 0.48 then
if not wallHit or hitKnee.Distance < wallHit.Distance then
wallHit = hitKnee
end
end
local moveX = stepDirX * pieceDist
local moveZ = stepDirZ * pieceDist
if wallHit then
local directDist = math.max(0, wallHit.Distance - bodyRadius)
moveX = stepDirX * directDist
moveZ = stepDirZ * directDist
local remDist = pieceDist - directDist
if stepSign > 0 and remDist > 0.0005 then
local nx = wallHit.Normal.X
local nz = wallHit.Normal.Z
local nMagSq = nx * nx + nz * nz
if nMagSq > 0.001 then
local invN = 1 / math.sqrt(nMagSq)
nx = nx * invN
nz = nz * invN
local dotN = stepDirX * nx + stepDirZ * nz
local tanX = stepDirX - nx * dotN
local tanZ = stepDirZ - nz * dotN
local tanMag = math.sqrt(tanX * tanX + tanZ * tanZ)
if tanMag > 0.15 then
local slideDist = remDist * tanMag
local uTanX = tanX / tanMag
local uTanZ = tanZ / tanMag
local slideOrigin = Vector3.new(curPos.X + moveX, curPos.Y, curPos.Z + moveZ)
local slideCast = Vector3.new(uTanX * (slideDist + bodyRadius), 0, uTanZ * (slideDist + bodyRadius))
local slideHit = workspace:Raycast(slideOrigin, slideCast, rayParams)
local allowedSlide = slideDist
if slideHit and slideHit.Normal.Y < 0.48 then
allowedSlide = math.max(0, slideHit.Distance - bodyRadius)
end
moveX = moveX + uTanX * allowedSlide
moveZ = moveZ + uTanZ * allowedSlide
end
end
end
end
local moveY = 0
local horizMoved = math.sqrt(moveX * moveX + moveZ * moveZ)
if horizMoved > 0.0002 and hum.FloorMaterial ~= Enum.Material.Air and math.abs(curVel.Y) < 12 then
local downCur = workspace:Raycast(curPos, Vector3.new(0, -5.5, 0), rayParams)
if downCur and downCur.Normal.Y >= 0.45 then
local hipDist = curPos.Y - downCur.Position.Y
if hipDist >= 1.4 and hipDist <= 4.8 then
local probeOrigin = Vector3.new(curPos.X + moveX, curPos.Y + 0.9, curPos.Z + moveZ)
local downNext = workspace:Raycast(probeOrigin, Vector3.new(0, -(hipDist + 1.8), 0), rayParams)
if downNext and downNext.Normal.Y >= 0.45 then
local candidateDy = (downNext.Position.Y + hipDist) - curPos.Y
local maxSlopeDy = horizMoved * 1.35
if candidateDy >= -maxSlopeDy and candidateDy <= maxSlopeDy then
moveY = candidateDy
end
end
end
end
end
curPos = curPos + Vector3.new(moveX, moveY, moveZ)
if horizMoved < 0.0002 then
break
end
end
local totalMove = curPos - startPos
if (totalMove.X * totalMove.X + totalMove.Y * totalMove.Y + totalMove.Z * totalMove.Z) > 1e-8 then
hrp.CFrame = hrp.CFrame + totalMove
end
end)
table.insert(Crown.Connections, locomotionConn)
Crown.TeardownLoco = clearBoostState
-- Ikon efek speed bawaan game (logo kaki), hanya tampilan: meniru speedmanager game tanpa menyentuh
-- atribut "speedboost". Bila game sendiri sudah menampilkan ikonnya (speedboost > 1), tidak digandakan.
local speedIcon = nil
local lastIconPoll = 0
table.insert(Crown.Connections, RunService.Heartbeat:Connect(function()
local now = os.clock()
if now - lastIconPoll < 0.25 then
return
end
lastIconPoll = now
local pct = math.clamp(math.floor((tonumber(Crown.Settings["Speed Boost_Speed Multiplier"]) or 0) + 0.5), 0, 5)
local char = LocalPlayer.Character
local gameBoost = char and char:GetAttribute("speedboost")
local want = Crown.Settings["Speed Boost_Enabled"] == true and pct >= 1 and char ~= nil
and not isKiller(LocalPlayer) and not (type(gameBoost) == "number" and gameBoost > 1.001)
if not want then
if speedIcon then
speedIcon:Destroy()
speedIcon = nil
end
return
end
if not (speedIcon and speedIcon.Parent) then
speedIcon = nil
local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if now - (Crown._SpeedIconSearchAt or 0) < 3 then
return
end
Crown._SpeedIconSearchAt = now
local manager = gui and gui:FindFirstChild("speedmanager", true)
local values = game:GetService("ReplicatedStorage"):FindFirstChild("Values")
local attrs = values and values:FindFirstChild("attributes")
local template = attrs and attrs:FindFirstChild("Speed")
local holder = manager and manager.Parent
if not (template and holder) then
return
end
local icon = template:Clone()
local effect = icon:GetAttribute("effect")
icon.Parent = (effect and holder:FindFirstChild(effect)) or holder
speedIcon = icon
end
local amount = speedIcon:FindFirstChild("amount", true)
if amount and amount:IsA("TextLabel") then
amount.Text = string.format("%d%%", pct)
end
end))
function Crown.ToggleSpeedBoost(state)
setOpt("Speed Boost_Enabled", state)
if not state then
clearBoostState()
end
end
end
