-- RICK module: InitSpearLongRange (v64) - solver spear Veil dari fisika asli game
-- Sumber: SpearMath, SpearWorld, ProjectileVisualsClient, Animations (dibaca langsung).
--   * Speed = SpearMath.power(lama charge) = clamp(detik * 165, 1, 165); charge minimal 0.7 dtk.
--     Speed ditentukan server dari lama charge; client hanya mengirim Origin dan Direction.
--   * Origin = posisi kamera. Tombak muncul di Origin + Direction * 3 (SpawnOffset).
--   * posisi(t) = awal + v*t + 0.5*g*t^2, g = (0,-98.1,0), umur maksimal 4 dtk.
--   * Kena karakter = garis lintasan memotong kotak part badan. Tembok = part yang tidak transparan.
-- Dipakai HRSilentSpearV4 lewat eng.MoonSolve / eng.LongRangeSolve.
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local Players = E.Players
local RunService = E.RunService
local toastMsg = E.toastMsg

return function()
    local G = (getgenv and getgenv()) or _G
    local CollectionService = game:GetService("CollectionService")

    local PHYS = { Speed = 165, Gravity = Vector3.new(0, -98.1, 0), SpawnOffset = 3, MaxLife = 4, MinCharge = 0.7, ThrowDelay = 0.012 }
    pcall(function()
        local m = require(game:GetService("ReplicatedStorage").Modules.Killers.Veil.SpearMath)
        PHYS.Speed = tonumber(m.Speed) or PHYS.Speed
        PHYS.Gravity = typeof(m.Gravity) == "Vector3" and m.Gravity or PHYS.Gravity
        PHYS.SpawnOffset = tonumber(m.SpawnOffset) or PHYS.SpawnOffset
        PHYS.MaxLife = tonumber(m.MaxLife) or PHYS.MaxLife
        PHYS.MinCharge = tonumber(m.MinimumChargeTime) or PHYS.MinCharge
        PHYS.ThrowDelay = tonumber(m.ThrowStartDelay) or PHYS.ThrowDelay
    end)

    local CONFIG = {
        MAX_RANGE = 1000,
        VEL_CAP = 32,
        SHORT_WINDOW = 0.15,
        LONG_WINDOW = 0.6,
        LONG_WEIGHT_MAX = 0.7,
        AIR_VY = 6,
        AIR_LEAD_MAX_S = 0.25,
        INTERP_S = 0.03,
        STILL = 1.5,        -- target dianggap diam di bawah ini (stud/dtk)
        END_TOL = 1.5,
    }

    local function engine()
        local eng = G.HRSilentSpearV4
        if eng and not eng.Dead then
            return eng
        end
        return nil
    end

    ---------------------------------------------------------------- tembok (meniru SpearWorld.cast)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function ignorable(part)
        if part == workspace.Terrain then
            return false
        end
        local node = part
        while node and node ~= workspace do
            if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then
                return true
            end
            node = node.Parent
        end
        if part.Name == "Plant" then
            return true
        end
        return part.Transparency >= 0.05 and not CollectionService:HasTag(part, "TrueInvis")
    end

    local baseIgnore = {}
    local function refreshIgnore()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                list[#list + 1] = p.Character
            end
        end
        baseIgnore = list
    end

    local function blocked(a, b)
        local seg = b - a
        if seg.Magnitude < 1e-6 then
            return nil
        end
        local list = table.clone(baseIgnore)
        for _ = 1, 32 do
            rayParams.FilterDescendantsInstances = list
            local hit = workspace:Raycast(a, seg, rayParams)
            if not hit then
                return nil
            end
            if not ignorable(hit.Instance) then
                return hit
            end
            list[#list + 1] = hit.Instance
        end
        return { Position = a }
    end

    local function pathClear(origin, dir, speed, T, point)
        local p0 = origin + dir * PHYS.SpawnOffset
        if blocked(origin, p0) then
            return false
        end
        local v = dir * speed
        local n = math.clamp(math.ceil(T * 60), 10, 240)
        local prev = p0
        for i = 1, n do
            local s = T * i / n
            local nextPos = p0 + v * s + PHYS.Gravity * (0.5 * s * s)
            local hit = blocked(prev, nextPos)
            if hit then
                return (hit.Position - point).Magnitude <= CONFIG.END_TOL
            end
            if (nextPos - point).Magnitude <= CONFIG.END_TOL then
                return true
            end
            prev = nextPos
        end
        return true
    end

    ---------------------------------------------------------------- balistik tepat (dengan offset spawn)
    -- cari t dan arah: origin + dir*(offset + speed*t) + 0.5*g*t^2 = point
    local function launch(origin, point, speed, high)
        local delta = point - origin
        local g, off = PHYS.Gravity, PHYS.SpawnOffset
        local function f(t)
            return (delta - g * (0.5 * t * t)).Magnitude - (off + speed * t)
        end
        local maxT = PHYS.MaxLife
        local prevT, prevF = 0, f(0)
        if prevF <= 0 then
            return nil
        end
        local found = 0
        local t = 0.02
        while t <= maxT do
            local v = f(t)
            if (v <= 0) ~= (prevF <= 0) then
                found = found + 1
                if found == (high and 2 or 1) then
                    local lo, hi, flo = prevT, t, prevF
                    for _ = 1, 40 do
                        local mid = (lo + hi) * 0.5
                        local fm = f(mid)
                        if (fm <= 0) == (flo <= 0) then
                            lo, flo = mid, fm
                        else
                            hi = mid
                        end
                    end
                    local r = (lo + hi) * 0.5
                    return (delta - g * (0.5 * r * r)).Unit, r
                end
            end
            prevT, prevF = t, v
            t = t + 0.02
        end
        return nil
    end

    ---------------------------------------------------------------- lama charge -> speed
    local chargeAt = nil
    pcall(function()
        Crown._HookGuard(function(old, self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "fireServer") and typeof(self) == "Instance" then
                local kind, _, stamp = ...
                if kind == "charge" and type(stamp) == "number" and string.find(string.lower(self.Name), "spear", 1, true) then
                    chargeAt = stamp
                end
            end
            return old(self, ...)
        end)
    end)

    local function releaseSpeed()
        local held = nil
        if chargeAt then
            local d = workspace:GetServerTimeNow() - PHYS.ThrowDelay - chargeAt
            if d >= 0 and d < 30 then
                held = d
            end
        end
        held = math.max(held or 1, PHYS.MinCharge)
        return math.clamp(held * PHYS.Speed, 1, PHYS.Speed)
    end

    ---------------------------------------------------------------- kecepatan target
    local samples = { char = nil, list = {} }
    local function addSample(char, root)
        local now = os.clock()
        if samples.char ~= char then
            samples.char, samples.list = char, {}
        end
        local list = samples.list
        list[#list + 1] = { t = now, p = root.Position }
        while #list > 2 and now - list[1].t > CONFIG.LONG_WINDOW + 0.1 do
            table.remove(list, 1)
        end
    end

    local function windowVel(window)
        local list = samples.list
        local last = list[#list]
        if not last then
            return nil
        end
        local first = list[1]
        for i = #list, 1, -1 do
            if last.t - list[i].t >= window then
                first = list[i]
                break
            end
        end
        local span = last.t - first.t
        if span < 0.05 then
            return nil
        end
        return (last.p - first.p) / span
    end

    local function predict(char, root, aim, flightT, leadT)
        local raw = root.AssemblyLinearVelocity
        local short, long = raw, raw
        if samples.char == char then
            short = windowVel(CONFIG.SHORT_WINDOW) or raw
            long = windowVel(CONFIG.LONG_WINDOW) or short
        end
        local w = math.clamp((flightT - 0.3) / 1.0, 0, CONFIG.LONG_WEIGHT_MAX)
        local v = short:Lerp(long, w)
        local flat = Vector3.new(v.X, 0, v.Z)
        if flat.Magnitude > CONFIG.VEL_CAP then
            flat = flat.Unit * CONFIG.VEL_CAP
        elseif flat.Magnitude < 1 then
            flat = Vector3.zero
        end
        local move = flat * leadT
        if move.Magnitude > 0.5 then
            local hit = blocked(root.Position, root.Position + move)
            if hit then
                move = move.Unit * math.max(0, (hit.Position - root.Position).Magnitude - 1.5)
            end
        end
        local dy = 0
        if math.abs(short.Y) > CONFIG.AIR_VY then
            dy = math.clamp(short.Y, -14, 14) * math.min(leadT, CONFIG.AIR_LEAD_MAX_S)
        end
        return aim + move + Vector3.new(0, dy, 0)
    end

    local function isStill(char, root)
        if samples.char ~= char then
            return false
        end
        local list = samples.list
        if #list < 2 or list[#list].t - list[1].t < 0.35 then
            return false
        end
        local long = windowVel(CONFIG.LONG_WINDOW) or root.AssemblyLinearVelocity
        local raw = root.AssemblyLinearVelocity
        return Vector3.new(long.X, 0, long.Z).Magnitude < CONFIG.STILL
            and Vector3.new(raw.X, 0, raw.Z).Magnitude < CONFIG.STILL
            and math.abs(raw.Y) < CONFIG.AIR_VY
    end

    ---------------------------------------------------------------- solver utama
    local function moonOn()
        return Crown.Settings["Veil_Spear Moon"] == true
    end

    local function solveExact(char, origin)
        local eng = engine()
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not eng or not root or typeof(origin) ~= "Vector3" then
            return nil
        end
        local speed = releaseSpeed()
        local rtt = ((Crown.getNetRTTms and Crown.getNetRTTms()) or 90) / 1000
        local lag = math.clamp(rtt, 0.02, 0.6) + CONFIG.INTERP_S
        local trim = math.clamp((tonumber(Crown.Settings["Veil_Lead Trim %"]) or 100) / 100, 0.5, 1.5)
        if eng.Predict == false then
            trim = 0
        end
        refreshIgnore()

        local head = char:FindFirstChild("Head")
        local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or root
        local headPos = (head and head:IsA("BasePart")) and head.Position or torso.Position
        local torsoPos = torso.Position
        local aimMode = tostring(Crown.Settings["Veil_Aim Part"] or "Auto")
        local lowAims = aimMode == "Head" and { headPos, torsoPos } or { torsoPos, headPos }

        local function aimAt(base, high)
            local t = math.max(0.05, (base - origin).Magnitude / speed)
            local point = base
            for _ = 1, 8 do
                point = predict(char, root, base, t, (t + lag) * trim)
                local dir, nt = launch(origin, point, speed, high)
                if not dir then
                    return nil
                end
                local done = math.abs(nt - t) < 0.001
                t = nt
                if done then
                    return dir, t, point
                end
            end
            local dir, nt = launch(origin, point, speed, high)
            return dir, nt, point
        end

        local function finish(dir, t, point, high)
            eng.OutOfRange = false
            eng.Lobbing = high
            if high then
                pcall(toastMsg, "Spear Moon", string.format("%.0f stud, terbang %.1f dtk",
                    (point - origin).Magnitude, t), "info", nil, "spearmoon")
            end
            return dir, dir * speed, speed, point
        end

        local direct = nil
        for _, base in ipairs(lowAims) do
            local dir, t, point = aimAt(base, false)
            if dir then
                if pathClear(origin, dir, speed, t, point) then
                    return finish(dir, t, point, false)
                end
                direct = direct or { dir, t, point }
            end
        end

        local dist = (root.Position - origin).Magnitude
        local moon = moonOn() and dist >= (tonumber(Crown.Settings["Veil_Moon Min Distance"]) or 80)
        local lob = tostring(Crown.Settings["Veil_Wall Lob"] or "Fixed Speed") ~= "Off"
        if (moon or lob) and isStill(char, root) then
            for _, base in ipairs({ headPos, torsoPos, root.Position }) do
                local dir, t, point = aimAt(base, true)
                if dir and pathClear(origin, dir, speed, t, point) then
                    return finish(dir, t, point, true)
                end
            end
        end

        if direct then
            return finish(direct[1], direct[2], direct[3], false)
        end
        eng.OutOfRange = true -- di luar jangkauan speed/umur tombak
        return nil
    end

    ---------------------------------------------------------------- wiring
    table.insert(Crown.Connections, RunService.Heartbeat:Connect(function()
        local eng = engine()
        local char = eng and eng.Enabled and eng.TargetChar
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            addSample(char, root)
        end
    end))

    task.spawn(function()
        while not Crown._Unloaded do
            local eng = engine()
            if eng then
                local on = Crown.Settings["Veil_Long Range Mode"] == true
                eng.LongRange = on or moonOn()
                eng.LongRangeSolve = solveExact
                eng.MoonSolve = solveExact
                eng.MaxRange = (on or moonOn()) and CONFIG.MAX_RANGE or 500
            end
            task.wait(0.25)
        end
    end)
end
