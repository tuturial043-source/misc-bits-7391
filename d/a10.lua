local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller
local toastMsg = E.toastMsg
return function()
  if Crown._FlaskAimInstalled then
    return
  end

  local KEY = "The Cure_"
  local st = {
    prepAt = 0,
    throwAt = 0,
    solved = nil,
    FT = nil,
    ftTried = false,
    toasted = false,
    loggedNoVec = {},
  }

  local function setting(name, default)
    local v = Crown.Settings[KEY .. name]
    if v == nil then
      return default
    end
    return v
  end

  local function enabled()
    return setting("Flask Silent Aim", false) == true
  end

  local function dlog(...)
    if setting("Flask Debug Log", false) == true then
      print("[RICK Flask]", ...)
    end
  end

  local function getFT()
    if st.FT then
      return st.FT
    end
    if st.ftTried then
      return nil
    end
    st.ftTried = true
    pcall(function()
      st.FT = require(ReplicatedStorage.Modules.Killers.Cure.FlaskTrajectory)
    end)
    return st.FT
  end

  local function windowActive()
    local now = os.clock()
    if st.prepAt > st.throwAt and (now - st.prepAt) < 20 then
      return true
    end
    return (now - st.throwAt) < 0.45
  end

  local function myChar()
    return LocalPlayer.Character
  end

  local function camLook(cam)
    return cam.CFrame.LookVector
  end

  local function pickTarget(origin, look)
    local maxRange = tonumber(setting("Flask Max Range", 220)) or 220
    local best, bestAng = nil, math.huge
    for _, pl in ipairs(Players:GetPlayers()) do
      if pl ~= LocalPlayer then
        local ch = pl.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
        local skip = false
        if not (hum and hrp) or hum.Health <= 0 then
          skip = true
        elseif isKiller(pl) then
          skip = true
        elseif Crown.IsLobbyTargetPlayer then
          local okL, lob = pcall(Crown.IsLobbyTargetPlayer, pl, ch)
          if okL and lob then
            skip = true
          end
        end
        if not skip then
          local to = hrp.Position - origin
          local dist = to.Magnitude
          if dist > 1 and dist <= maxRange then
            local cosA = math.clamp(look:Dot(to.Unit), -1, 1)
            local ang = math.deg(math.acos(cosA))
            if cosA > 0 and ang < bestAng then
              best, bestAng = { char = ch, hrp = hrp, dist = dist }, ang
            end
          end
        end
      end
    end
    return best
  end

  local function predictedPos(tgt)
    local pos = tgt.hrp.Position + Vector3.new(0, 0.5, 0)
    if setting("Flask Predict Move", true) == true then
      local vel = tgt.hrp.AssemblyLinearVelocity or Vector3.zero
      local flight = math.clamp(tgt.dist / 70, 0.15, 1.3)
      pos = pos + Vector3.new(vel.X, 0, vel.Z) * flight
    end
    return pos
  end

  local function solvePitch(origin, flat, aimPos, traceFn)
    local function landing(pitchDeg)
      local p = math.rad(pitchDeg)
      local dir = Vector3.new(flat.X * math.cos(p), math.sin(p), flat.Z * math.cos(p)).Unit
      local pts = traceFn(origin, dir)
      local last = pts and pts[#pts]
      if not last then
        return math.huge, dir
      end
      return (last - aimPos).Magnitude, dir
    end
    local bestErr, bestPitch, bestDir = math.huge, 0, nil
    local p = -20
    while p <= 70 do
      local err, dir = landing(p)
      if err < bestErr then
        bestErr, bestPitch, bestDir = err, p, dir
      end
      p = p + 6
    end
    if not bestDir then
      return nil, math.huge
    end
    local lo, hi = bestPitch - 6, bestPitch + 6
    for _ = 1, 6 do
      local m1 = lo + (hi - lo) / 3
      local m2 = hi - (hi - lo) / 3
      local e1 = landing(m1)
      local e2 = landing(m2)
      if e1 < e2 then
        hi = m2
      else
        lo = m1
      end
    end
    local err, dir = landing((lo + hi) / 2)
    if err < bestErr then
      return dir, err
    end
    return bestDir, bestErr
  end

  local function solveAim()
    local now = os.clock()
    if st.solved and (now - st.solved.t) < 0.25 then
      return st.solved
    end
    local ch = myChar()
    local cam = workspace.CurrentCamera
    if not ch or not cam then
      return nil
    end
    local origin = ch:GetAttribute("CamPos")
    if typeof(origin) ~= "Vector3" then
      origin = cam.CFrame.Position
    end
    local look = ch:GetAttribute("CamLook")
    if typeof(look) ~= "Vector3" or look.Magnitude < 0.1 then
      look = camLook(cam)
    end
    look = look.Unit
    local tgt = pickTarget(origin, look)
    if not tgt then
      return nil
    end
    local aimPos = predictedPos(tgt)
    local flatV = Vector3.new(aimPos.X - origin.X, 0, aimPos.Z - origin.Z)
    if flatV.Magnitude < 0.5 then
      return nil
    end
    local flat = flatV.Unit
    local maxMiss = tonumber(setting("Flask Max Miss (stud)", 9)) or 9
    local dir, err
    local FT = getFT()
    if FT then
      local traceFn = function(o, d)
        local res = FT.trace(o, d, function(pp, dd)
          return FT.cast(workspace, pp, dd, { ch })
        end)
        return res and res.Points
      end
      local okS, d, e = pcall(solvePitch, origin, flat, aimPos, traceFn)
      if okS then
        dir, err = d, e
      end
    end
    if not dir then
      local dist = flatV.Magnitude
      local pitch = math.clamp(dist * 0.0035, 0.02, 0.9) + math.atan2(aimPos.Y - origin.Y, dist)
      dir = Vector3.new(flat.X * math.cos(pitch), math.sin(pitch), flat.Z * math.cos(pitch)).Unit
      err = 0
    end
    if err > maxMiss then
      dlog("target found but trajectory falls short (miss " .. string.format("%.1f", err) .. " stud)")
      return nil
    end
    st.solved = { t = now, dir = dir, origin = origin, target = aimPos, char = tgt.char }
    dlog("lock", tgt.char.Name, "miss", string.format("%.1f", err))
    return st.solved
  end

  local function rewriteArgs(args, why)
    local sol = solveAim()
    if not sol then
      return false
    end
    local changed = false
    for i = 1, args.n do
      local a = args[i]
      if typeof(a) == "Vector3" then
        local m = a.Magnitude
        if m > 0.5 and m < 1.5 then
          args[i] = sol.dir
          changed = true
        end
      elseif typeof(a) == "CFrame" then
        args[i] = CFrame.lookAt(a.Position, a.Position + sol.dir)
        changed = true
      end
    end
    if changed then
      if not st.toasted then
        st.toasted = true
        pcall(
          toastMsg,
          "The Cure",
          "Flask Silent Aim locked: " .. tostring(sol.char and sol.char.Name or "target"),
          "success"
        )
      end
      dlog("rewrite", why)
    elseif not st.loggedNoVec[why] then
      st.loggedNoVec[why] = true
      local types = {}
      for i = 1, args.n do
        types[#types + 1] = i .. "=" .. typeof(args[i])
      end
      print(
        "[RICK Flask] "
          .. why
          .. " has no direction argument (Vector3/CFrame): "
          .. table.concat(types, ", ")
          .. " -> enable 'Flask Debug Log', throw a flask and send the log"
      )
    end
    return changed
  end

  local function isCureRemote(r)
    return typeof(r) == "Instance" and r.Parent ~= nil and r.Parent.Name == "Cure"
  end

  local function isCamRemote(r)
    if typeof(r) ~= "Instance" or not r:IsA("RemoteEvent") then
      return false
    end
    local n = string.lower(r.Name)
    return n:find("cam", 1, true) ~= nil or n:find("aim", 1, true) ~= nil or n:find("look", 1, true) ~= nil
  end

  local okHook = Crown._HookGuard(function(old, self, ...)
    local method = getnamecallmethod()
    if (method ~= "FireServer" and method ~= "fireServer") or typeof(self) ~= "Instance" then
      return old(self, ...)
    end
    local packed = table.pack(...)
    local newArgs = nil

    pcall(function()
      local name = self.Name
      local cureRemote = isCureRemote(self)
      if cureRemote then
        if name == "PrepareFlask" then
          st.prepAt = os.clock()
          st.solved = nil
          dlog("PrepareFlask")
        elseif name == "ThrowFlask" then
          st.throwAt = os.clock()
        end
      end
      if not enabled() then
        return
      end
      local camRemote = (not cureRemote) and windowActive() and isCamRemote(self)
      local cureThrowWindow = cureRemote and name ~= "PrepareFlask" and (name == "ThrowFlask" or windowActive())
      if not cureThrowWindow and not camRemote then
        return
      end
      local why = tostring(self.Parent and self.Parent.Name or "?") .. "." .. name
      local args = table.pack(table.unpack(packed, 1, packed.n))
      if rewriteArgs(args, why) then
        newArgs = args
      end
    end)

    if type(setnamecallmethod) == "function" then
      pcall(setnamecallmethod, method)
    end
    if newArgs then
      return old(self, table.unpack(newArgs, 1, newArgs.n))
    end
    return old(self, ...)
  end)

  do
    local RunService = E.RunService
    local lastPre = 0
    local preConn = RunService.Heartbeat:Connect(function()
      if not enabled() or st.prepAt <= st.throwAt then
        return
      end
      local now = os.clock()
      if (now - st.prepAt) > 20 or (now - lastPre) < 0.15 then
        return
      end
      lastPre = now
      pcall(solveAim)
    end)
    table.insert(Crown.Connections, preConn)
  end

  if okHook then
    Crown._FlaskAimInstalled = true
  else
    warn("[RICK] Flask Silent Aim: namecall hook failed (executor not supported)")
  end
end
