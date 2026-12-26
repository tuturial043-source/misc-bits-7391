-- RICK module: InitAutoDisarm
-- Survivor side: automatically disarms armed Butcher bear traps in range through
-- ReplicatedStorage.Remotes.Killers.Butcher.DisarmTrap.
-- The remote NAME comes from remotes_dump_v42.txt; its ARGUMENTS are not in that dump, so they are
-- learned from one real manual disarm (Learn button) and replayed for other traps.
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller
local toastMsg = E.toastMsg

return function()
    local CollectionService = game:GetService("CollectionService")
    local HttpService = game:GetService("HttpService")
    local Workspace = game:GetService("Workspace")
    local G = (getgenv and getgenv()) or _G

    local CONFIG = {
        -- source: remotes_dump_v42.txt line 133, RemoteEvent. Argument signature: UNKNOWN (learned at runtime).
        DISARM_REMOTE_PATH = { "Remotes", "Killers", "Butcher", "DisarmTrap" },
        -- source: InitEspEngine.lua (BearTrap tag, Armed / Triggered attributes on the trap instance)
        TRAP_TAG = "BearTrap",
        ATTR_ARMED = "Armed",
        ATTR_TRIGGERED = "Triggered",
        SAVE_FILE = "RICK_AutoDisarm.json",
        -- uncalibrated timing / range values (tune in game)
        SCAN_GAP_S = 0.12,
        DIAG_GAP_S = 3,
        TRY_GAP_S = 2.5,
        MAX_TRIES = 3,
        BLACKLIST_S = 20,
        VERIFY_WAIT_S = 1.2,
        RANGE_SLACK = 3,
        HINT_GAP_S = 20,
        -- learn mode
        LEARN_WAIT_S = 40,
        LEARN_IDLE_S = 1.5,
        LEARN_MAX_S = 12,
        TRAP_NEAR_STUDS = 12,
        NEAREST_TRAP_STUDS = 40,
        MAX_STEPS = 12,
        MAX_ARGS = 8,
    }

    local KEY_ON = "Auto Disarm Trap_Auto Disarm Trap"
    local KEY_RANGE = "Auto Disarm Trap_Disarm Range"
    local KEY_SIG = "Auto Disarm Trap_Fallback Signature"
    local KEY_HOLD = "Auto Disarm Trap_Disarm Hold"
    local SIG_GUESS = "Trap instance (unverified)"

    local BUSY_CHAR_ATTRS = {
        "Knocked", "IsHooked", "IsCarried", "IsDead", "Trapped", "downed", "hooked",
        "IsStunned", "Immobile", "isvaulting", "issliding", "Repairing", "Healing",
    }
    local BUSY_CI_ATTRS = {
        "isVaulting", "isSliding", "isRepairing", "isHealing", "isUnhooking",
        "isCarried", "isDisarming", "isExiting",
    }

    local function log(msg)
        print("[RICK-AutoDisarm] " .. tostring(msg))
    end

    local function notify(title, msg, kind, tag)
        pcall(toastMsg, title, msg, kind, nil, tag)
    end

    local function setting(key, default)
        local v = Crown.Settings and Crown.Settings[key]
        if v == nil then
            return default
        end
        return v
    end

    local function pivotOf(inst)
        local ok, cf = pcall(function()
            if inst:IsA("Model") then
                return inst:GetPivot()
            end
            if inst:IsA("BasePart") then
                return inst.CFrame
            end
            return nil
        end)
        if ok and typeof(cf) == "CFrame" then
            local p = cf.Position
            if p.X == p.X and p.Y == p.Y and p.Z == p.Z then
                return cf
            end
        end
        return nil
    end

    ---------------------------------------------------------------- remote
    local disarmRemote = nil
    local function getRemote()
        if disarmRemote and disarmRemote.Parent then
            return disarmRemote
        end
        disarmRemote = nil
        local node = ReplicatedStorage
        for _, name in ipairs(CONFIG.DISARM_REMOTE_PATH) do
            node = node and node:FindFirstChild(name)
        end
        if node and node:IsA("RemoteEvent") then
            disarmRemote = node
        end
        return disarmRemote
    end

    ---------------------------------------------------------------- traps
    local named = setmetatable({}, { __mode = "k" })
    local function considerNamed(inst)
        if (inst:IsA("Model") or inst:IsA("BasePart"))
            and string.find(string.lower(inst.Name), "beartrap", 1, true) then
            named[inst] = true
        end
    end
    task.spawn(function()
        local count = 0
        for _, d in ipairs(Workspace:GetDescendants()) do
            considerNamed(d)
            count += 1
            if count % 1500 == 0 then
                task.wait()
            end
        end
    end)
    table.insert(Crown.Connections, Workspace.DescendantAdded:Connect(considerNamed))

    local function collectTraps()
        local list, seen = {}, {}
        local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, CONFIG.TRAP_TAG)
        if ok then
            for _, t in ipairs(tagged) do
                if not seen[t] then
                    seen[t] = true
                    list[#list + 1] = t
                end
            end
        end
        for t in pairs(named) do
            if t.Parent and not seen[t] then
                seen[t] = true
                list[#list + 1] = t
            end
        end
        return list
    end

    local function isCandidate(n)
        if not (n:IsA("Model") or n:IsA("BasePart")) then
            return false
        end
        return CollectionService:HasTag(n, CONFIG.TRAP_TAG) or n:GetAttribute(CONFIG.ATTR_ARMED) ~= nil
    end

    local function trapRootOf(inst)
        local n = inst
        while n and n ~= Workspace and n ~= game do
            if isCandidate(n) then
                return n
            end
            n = n.Parent
        end
        return nil
    end

    -- the whole trap object, not one of its parts: prefer a tagged / Armed ancestor, else the top "beartrap" one
    local function rootOf(inst)
        local strong, weak = nil, nil
        local n = inst
        while n and n ~= Workspace and n ~= game do
            if n:IsA("Model") or n:IsA("BasePart") then
                if isCandidate(n) then
                    strong = n
                end
                local name = string.lower(n.Name)
                if string.find(name, "beartrap", 1, true) and string.sub(name, -5) ~= "traps" then
                    weak = n
                end
            end
            n = n.Parent
        end
        return strong or weak
    end

    ---------------------------------------------------------------- countdown overlay
    local KEY_OVERLAY = "Auto Disarm Trap_Timer Overlay"
    local overlay, overlayFill, overlayText
    local overlayStart, overlayDur = nil, 0

    if G.RICK_DISARM_GUI then
        pcall(G.RICK_DISARM_GUI.Destroy, G.RICK_DISARM_GUI)
    end

    local function hideOverlay()
        overlayStart = nil
        if overlay then
            overlay.Enabled = false
        end
    end

    local function buildOverlay()
        overlay = Instance.new("ScreenGui")
        overlay.Name = "CrownDisarmTimer"
        overlay.ResetOnSpawn = false
        overlay.DisplayOrder = 50
        local box = Instance.new("Frame", overlay)
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.68)
        box.Size = UDim2.fromOffset(220, 40)
        box.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
        box.BackgroundTransparency = 0.2
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
        overlayText = Instance.new("TextLabel", box)
        overlayText.BackgroundTransparency = 1
        overlayText.Size = UDim2.new(1, 0, 0, 24)
        overlayText.Font = Enum.Font.GothamBold
        overlayText.TextSize = 14
        overlayText.TextColor3 = Color3.new(1, 1, 1)
        local track = Instance.new("Frame", box)
        track.Position = UDim2.new(0, 10, 1, -12)
        track.Size = UDim2.new(1, -20, 0, 6)
        track.BackgroundColor3 = Color3.fromRGB(40, 48, 66)
        track.BorderSizePixel = 0
        overlayFill = Instance.new("Frame", track)
        overlayFill.Size = UDim2.fromScale(0, 1)
        overlayFill.BackgroundColor3 = Color3.fromRGB(77, 125, 255)
        overlayFill.BorderSizePixel = 0
        local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
        if not pcall(function()
            overlay.Parent = parent
        end) then
            overlay.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
        G.RICK_DISARM_GUI = overlay
    end

    local function showOverlay(duration)
        if setting(KEY_OVERLAY, true) ~= true then
            return
        end
        if not overlay or not overlay.Parent then
            buildOverlay()
        end
        overlayStart, overlayDur = os.clock(), math.max(duration, 0.1)
        overlay.Enabled = true
    end

    table.insert(Crown.Connections, game:GetService("RunService").Heartbeat:Connect(function()
        if not overlayStart then
            return
        end
        local elapsed = os.clock() - overlayStart
        if elapsed > overlayDur + 0.4 or Crown._Unloaded then
            hideOverlay()
            return
        end
        overlayText.Text = string.format("DISARM  %.1fs left", math.max(0, overlayDur - elapsed))
        overlayFill.Size = UDim2.fromScale(math.clamp(elapsed / overlayDur, 0, 1), 1)
    end))

    ---------------------------------------------------------------- passive timing from a manual disarm
    local TIMING_FILE = "RICK_AutoDisarm_timing.json"
    local measured = nil -- { hold = seconds, path = names from the trap root to the "begin" argument }
    local pending = nil -- manual "begin" still waiting for its "commit"

    local function loadTiming()
        pcall(function()
            if isfile(TIMING_FILE) then
                local m = HttpService:JSONDecode(readfile(TIMING_FILE))
                if type(m) == "table" and type(m.hold) == "number" and m.hold > 0.3 and m.hold < 20
                    and type(m.path) == "table" then
                    measured = m
                end
            end
        end)
    end

    -- called from the hook for the game's own DisarmTrap calls; must not yield
    local function observe(args, now)
        if args[1] == "begin" and typeof(args[2]) == "Instance" then
            local arg = args[2]
            local root = rootOf(arg) or arg
            local path, node = {}, arg
            while node and node ~= root do
                table.insert(path, 1, node.Name)
                node = node.Parent
            end
            pending = { t = now, path = path }
            local info = string.format("manual begin: %s %s root=%s tagged=%s",
                arg.ClassName, arg:GetFullName(), root:GetFullName(),
                tostring(CollectionService:HasTag(root, CONFIG.TRAP_TAG)))
            for k, v in pairs(root:GetAttributes()) do
                info = info .. " " .. k .. "=" .. tostring(v)
            end
            task.defer(log, info)
            if measured then
                task.defer(showOverlay, measured.hold)
            end
        elseif args[1] == "commit" and pending then
            local hold = now - pending.t
            if hold > 0.3 and hold < 20 then
                measured = { hold = hold, path = pending.path }
                task.defer(function()
                    pcall(function()
                        writefile(TIMING_FILE, HttpService:JSONEncode(measured))
                    end)
                    local msg = string.format("Measured disarm time: %.2f s", hold)
                    log(msg)
                    notify("Auto Disarm", msg, "success", "autodisarm")
                end)
            end
            pending = nil
            task.defer(hideOverlay)
        end
    end

    local function nearestTrap(maxDist)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return nil
        end
        local best, bestD = nil, maxDist
        for _, t in ipairs(collectTraps()) do
            if t.Parent and t:GetAttribute(CONFIG.ATTR_ARMED) ~= nil then
                local cf = pivotOf(t)
                if cf then
                    local d = (cf.Position - hrp.Position).Magnitude
                    if d <= bestD then
                        best, bestD = t, d
                    end
                end
            end
        end
        return best
    end

    local function isBusy(char, ignoreDisarming)
        for _, a in ipairs(BUSY_CHAR_ATTRS) do
            if char:GetAttribute(a) == true then
                return true
            end
        end
        local ci = char:FindFirstChild("CheckInterractable")
        if ci then
            for _, a in ipairs(BUSY_CI_ATTRS) do
                if not (ignoreDisarming and a == "isDisarming") and ci:GetAttribute(a) == true then
                    return true
                end
            end
        end
        if LocalPlayer:GetAttribute("Knocked") == true or LocalPlayer:GetAttribute("IsHooked") == true then
            return true
        end
        if Crown._IsInteractingPrompt then
            return true
        end
        return false
    end

    ---------------------------------------------------------------- learned macro
    local learned = nil
    local KNOWN_TOKEN = {
        c = true, ["nil"] = true, trap = true, trapdesc = true, player = true,
        char = true, vrel = true, vabs = true, cfrel = true, cfabs = true,
    }

    local function validMacro(m)
        if type(m) ~= "table" or m.v ~= 1 or type(m.steps) ~= "table" then
            return false
        end
        if #m.steps < 1 or #m.steps > CONFIG.MAX_STEPS then
            return false
        end
        for _, s in ipairs(m.steps) do
            if type(s) ~= "table" or type(s.dt) ~= "number" or s.dt < 0 or s.dt > CONFIG.LEARN_MAX_S + 1 then
                return false
            end
            if type(s.n) ~= "number" or s.n < 0 or s.n > CONFIG.MAX_ARGS or type(s.args) ~= "table" then
                return false
            end
            for i = 1, s.n do
                local t = s.args[i]
                if type(t) ~= "table" or not KNOWN_TOKEN[t.k] then
                    return false
                end
            end
        end
        return true
    end

    local function saveMacro(m)
        if type(writefile) ~= "function" then
            return
        end
        pcall(function()
            writefile(CONFIG.SAVE_FILE, HttpService:JSONEncode(m))
        end)
    end

    local function loadMacro()
        if type(isfile) ~= "function" or type(readfile) ~= "function" then
            return
        end
        local ok, raw = pcall(function()
            if isfile(CONFIG.SAVE_FILE) then
                return readfile(CONFIG.SAVE_FILE)
            end
            return nil
        end)
        if not ok or type(raw) ~= "string" then
            return
        end
        local ok2, m = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok2 and validMacro(m) then
            learned = m
        end
    end

    local function forget()
        learned = nil
        pcall(function()
            delfile("RICK_AutoDisarm_timing.json")
        end)
        if G.RICK_DISARM_CLEAR then
            G.RICK_DISARM_CLEAR()
        end
        if type(delfile) == "function" and type(isfile) == "function" then
            pcall(function()
                if isfile(CONFIG.SAVE_FILE) then
                    delfile(CONFIG.SAVE_FILE)
                end
            end)
        end
        notify("Auto Disarm", "Learned disarm forgotten.", "info", "autodisarm")
    end

    ---------------------------------------------------------------- encode / decode args
    local function finite(x)
        return type(x) == "number" and x == x and x > -1e7 and x < 1e7
    end

    local function allFinite(list)
        for _, x in ipairs(list) do
            if not finite(x) then
                return false
            end
        end
        return true
    end

    local function encodeArg(a, trap, trapCF)
        if a == nil then
            return { k = "nil" }
        end
        local ta = typeof(a)
        if ta == "number" then
            if finite(a) then
                return { k = "c", v = a }
            end
            return nil, "non-finite number argument"
        end
        if ta == "string" or ta == "boolean" then
            return { k = "c", v = a }
        end
        if ta == "Instance" then
            if a == LocalPlayer then
                return { k = "player" }
            end
            if a == LocalPlayer.Character then
                return { k = "char" }
            end
            if trap then
                if a == trap then
                    return { k = "trap" }
                end
                local path, node = {}, a
                while node and node ~= trap and node ~= Workspace and node ~= game do
                    table.insert(path, 1, node.Name)
                    node = node.Parent
                end
                if node == trap then
                    return { k = "trapdesc", path = path }
                end
            end
            return nil, "Instance argument not related to the trap: " .. a:GetFullName()
        end
        if ta == "Vector3" then
            local list = { a.X, a.Y, a.Z }
            if not allFinite(list) then
                return nil, "non-finite Vector3 argument"
            end
            if trapCF and (a - trapCF.Position).Magnitude <= CONFIG.TRAP_NEAR_STUDS then
                local o = a - trapCF.Position
                return { k = "vrel", v = { o.X, o.Y, o.Z } }
            end
            return { k = "vabs", v = list }
        end
        if ta == "CFrame" then
            if trapCF and (a.Position - trapCF.Position).Magnitude <= CONFIG.TRAP_NEAR_STUDS then
                local comps = { trapCF:ToObjectSpace(a):GetComponents() }
                if not allFinite(comps) then
                    return nil, "non-finite CFrame argument"
                end
                return { k = "cfrel", v = comps }
            end
            local comps = { a:GetComponents() }
            if not allFinite(comps) then
                return nil, "non-finite CFrame argument"
            end
            return { k = "cfabs", v = comps }
        end
        return nil, "unsupported argument type: " .. ta
    end

    local function resolveToken(tok, trap, cf)
        local k = tok.k
        if k == "c" then
            return true, tok.v
        end
        if k == "nil" then
            return true, nil
        end
        if k == "trap" then
            return true, trap
        end
        if k == "trapdesc" then
            local node = trap
            for _, nm in ipairs(tok.path or {}) do
                node = node and node:FindFirstChild(nm)
            end
            if node then
                return true, node
            end
            return false
        end
        if k == "player" then
            return true, LocalPlayer
        end
        if k == "char" then
            local c = LocalPlayer.Character
            if c then
                return true, c
            end
            return false
        end
        local v = tok.v
        if type(v) ~= "table" then
            return false
        end
        if k == "vrel" and #v == 3 then
            return true, cf.Position + Vector3.new(v[1], v[2], v[3])
        end
        if k == "vabs" and #v == 3 then
            return true, Vector3.new(v[1], v[2], v[3])
        end
        if k == "cfrel" and #v == 12 then
            return true, cf * CFrame.new(table.unpack(v))
        end
        if k == "cfabs" and #v == 12 then
            return true, CFrame.new(table.unpack(v))
        end
        return false
    end

    ---------------------------------------------------------------- learn mode
    local learning = false
    local learnExpires = 0
    local learnSteps, learnStart, learnLast, learnTrap, learnTrapCF, learnFail, learnOthers

    local function resetLearn()
        learnSteps, learnStart, learnLast = {}, nil, nil
        learnTrap, learnTrapCF, learnFail = nil, nil, nil
        learnOthers = {}
    end
    resetLearn()

    -- runs inside the __namecall hook, always under pcall
    local function recordCall(self, ...)
        local args = table.pack(...)
        local now = os.clock()
        local remote = getRemote()
        if remote and self == remote then
            observe(args, now)
        end
        if not learning then
            return
        end
        if remote and self == remote then
            if args.n > CONFIG.MAX_ARGS then
                learnFail = "DisarmTrap call has too many arguments (" .. args.n .. ")"
                return
            end
            if not learnStart then
                learnStart = now
                for i = 1, args.n do
                    local a = args[i]
                    if typeof(a) == "Instance" then
                        local root = trapRootOf(a)
                        if root then
                            learnTrap = root
                            break
                        end
                    end
                end
                if not learnTrap then
                    learnTrap = nearestTrap(CONFIG.NEAREST_TRAP_STUDS)
                end
                learnTrapCF = learnTrap and pivotOf(learnTrap) or nil
            end
            if #learnSteps >= CONFIG.MAX_STEPS then
                learnFail = "too many DisarmTrap calls in one disarm"
                return
            end
            local toks = {}
            for i = 1, args.n do
                local tok, why = encodeArg(args[i], learnTrap, learnTrapCF)
                if not tok then
                    learnFail = why
                    return
                end
                toks[i] = tok
            end
            learnSteps[#learnSteps + 1] = { dt = now - learnStart, n = args.n, args = toks }
            learnLast = now
        elseif typeof(self) == "Instance" and self.ClassName == "RemoteEvent" then
            for i = 1, args.n do
                local a = args[i]
                if typeof(a) == "Instance" and trapRootOf(a) then
                    learnOthers[self:GetFullName()] = true
                    break
                end
            end
        end
    end

    local function sortedNames(set)
        local out = {}
        for n in pairs(set) do
            out[#out + 1] = n
        end
        table.sort(out)
        return out
    end

    local function finishLearn(ok, why)
        local steps, others = learnSteps, learnOthers
        learning = false
        resetLearn()
        local otherNames = sortedNames(others)
        local otherNote = (#otherNames > 0)
            and (" Other trap-related remotes seen (not replayed): " .. table.concat(otherNames, ", "))
            or ""
        if not ok then
            notify("Auto Disarm", "Learn failed: " .. tostring(why), "error", "autodisarm")
            log("learn failed: " .. tostring(why) .. otherNote)
            return
        end
        local macro = { v = 1, steps = steps }
        if not validMacro(macro) then
            notify("Auto Disarm", "Learn failed: captured data did not validate.", "error", "autodisarm")
            return
        end
        learned = macro
        saveMacro(macro)
        local msg = string.format("Learned %d DisarmTrap call(s).", #steps)
        notify("Auto Disarm", msg, "success", "autodisarm")
        log(msg .. otherNote)
    end

    local function ensureHook()
        if G.RICK_AUTODISARM_HOOKED then
            return true
        end
        if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
            return false
        end
        local nc = (type(newcclosure) == "function" and newcclosure) or function(f)
            return f
        end
        local old
        local ok = pcall(function()
            old = hookmetamethod(game, "__namecall", nc(function(self, ...)
                local method = getnamecallmethod()
                if method == "FireServer" then
                    local cb = G.RICK_AUTODISARM_CB
                    if cb and cb.active() and not (type(checkcaller) == "function" and checkcaller()) then
                        pcall(cb.record, self, ...)
                        if type(setnamecallmethod) == "function" then
                            setnamecallmethod("FireServer")
                        end
                    end
                end
                return old(self, ...)
            end))
        end)
        if ok and old then
            G.RICK_AUTODISARM_HOOKED = true
            return true
        end
        return false
    end

    G.RICK_AUTODISARM_CB = {
        active = function()
            return not Crown._Unloaded
        end,
        record = recordCall,
    }
    if not ensureHook() then
        log("no hookmetamethod: the disarm time cannot be measured, set the Disarm Hold slider by hand")
    end

    local function startLearn()
        if not getRemote() then
            notify("Auto Disarm", "DisarmTrap remote not found under Remotes.Killers.Butcher.", "error", "autodisarm")
            return
        end
        if not ensureHook() then
            notify("Auto Disarm", "Learn needs hookmetamethod and getnamecallmethod; this executor lacks them.", "error", "autodisarm")
            return
        end
        resetLearn()
        learning = true
        learnExpires = os.clock() + CONFIG.LEARN_WAIT_S
        notify("Auto Disarm", "Learn ON: disarm one Butcher trap yourself now.", "info", "autodisarm")
    end

    local function pollLearn()
        if not learning then
            return
        end
        local now = os.clock()
        if learnFail then
            finishLearn(false, learnFail)
        elseif learnStart then
            if now - learnLast >= CONFIG.LEARN_IDLE_S or now - learnStart >= CONFIG.LEARN_MAX_S then
                finishLearn(true)
            end
        elseif now >= learnExpires then
            finishLearn(false, "no DisarmTrap call seen within " .. CONFIG.LEARN_WAIT_S .. "s (the disarm may use another remote)")
        end
    end

    ---------------------------------------------------------------- replay
    local function runMacro(macro, trap, range)
        local remote = getRemote()
        if not remote then
            return false, "DisarmTrap remote not found"
        end
        local cf = pivotOf(trap)
        if not cf then
            return false, "trap has no position"
        end
        local t0 = os.clock()
        for idx, step in ipairs(macro.steps) do
            local waitS = step.dt - (os.clock() - t0)
            if waitS > 0 then
                task.wait(waitS)
            end
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if Crown._Unloaded or not trap.Parent or not hrp then
                return false, "aborted (trap gone or character missing)"
            end
            if (hrp.Position - cf.Position).Magnitude > range + CONFIG.RANGE_SLACK + (idx > 1 and 6 or 0) then
                return false, "aborted (moved out of range)"
            end
            if idx == 1 and isBusy(char, true) then
                return false, "aborted (player busy)"
            end
            local args = {}
            for i = 1, step.n do
                local okTok, v = resolveToken(step.args[i], trap, cf)
                if not okTok then
                    return false, "could not resolve argument " .. i .. " of step " .. idx
                end
                args[i] = v
            end
            local okFire, err = pcall(remote.FireServer, remote, table.unpack(args, 1, step.n))
            if not okFire then
                return false, tostring(err)
            end
        end
        return true
    end

    ---------------------------------------------------------------- known signature
    -- Signature dari capture user:
    --   DisarmTrap:FireServer("begin", trap)  -> muncul PlayerGui.TrapDisarm
    --   DisarmTrap:FireServer("commit")       -> selesai
    local guiDumped = false
    local function trapGui()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        return pg and pg:FindFirstChild("TrapDisarm")
    end
    local function dumpGui(g)
        if guiDumped then
            return
        end
        guiDumped = true
        local n = 0
        log("PlayerGui.TrapDisarm ditemukan, isi (maks 40):")
        for _, d in ipairs(g:GetDescendants()) do
            n += 1
            if n > 40 then
                break
            end
            local extra = ""
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                extra = " text=" .. tostring(d.Text)
            end
            log("  " .. d.ClassName .. " " .. d:GetFullName():gsub("^.-TrapDisarm", "TrapDisarm") .. extra)
        end
    end

    local function runKnownDisarm(trap, range)
        local remote = getRemote()
        if not remote then
            return false, "DisarmTrap remote not found"
        end
        local cf = pivotOf(trap)
        if not cf then
            return false, "trap has no position"
        end
        local target = trap
        if measured then
            for _, name in ipairs(measured.path) do
                target = target and target:FindFirstChild(name)
            end
            target = target or trap
        end
        local okB, errB = pcall(remote.FireServer, remote, "begin", target)
        if not okB then
            return false, tostring(errB)
        end
        -- tunggu GUI TrapDisarm muncul (tanda server menerima "begin")
        local t0 = os.clock()
        local gui = nil
        while os.clock() - t0 < 1.5 do
            gui = trapGui()
            if gui then
                break
            end
            task.wait(0.05)
        end
        if gui then
            pcall(dumpGui, gui)
        else
            log("GUI TrapDisarm tidak muncul setelah begin (server mungkin menolak: kejauhan / trap bukan target)")
        end
        -- tahan sebentar seperti disarm manual, lalu commit
        -- measured time wins over the slider; 0.15 s margin so "commit" is never early
        local hold = measured and (measured.hold + 0.15)
            or math.clamp(tonumber(setting(KEY_HOLD, 1.5)) or 1.5, 0.2, 8)
        local t1 = os.clock()
        showOverlay(hold)
        while os.clock() - t1 < hold do
            if Crown._Unloaded then
                return false, "unloaded"
            end
            if not trap.Parent then
                return true -- trap sudah hilang / selesai
            end
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then
                return false, "aborted (character missing)"
            end
            if char:GetAttribute("Knocked") == true or char:GetAttribute("IsHooked") == true
                or char:GetAttribute("IsCarried") == true then
                return false, "aborted (player down)"
            end
            if (hrp.Position - cf.Position).Magnitude > range + CONFIG.RANGE_SLACK + 6 then
                return false, "aborted (moved out of range)"
            end
            task.wait(0.05)
        end
        local okC, errC = pcall(remote.FireServer, remote, "commit")
        if not okC then
            return false, tostring(errC)
        end
        return true
    end

    local function fireGuess(trap)
        local remote = getRemote()
        if not remote then
            return false, "DisarmTrap remote not found"
        end
        local ok, err = pcall(remote.FireServer, remote, trap)
        return ok, err
    end

    ---------------------------------------------------------------- main loop
    local state = setmetatable({}, { __mode = "k" })
    local inFlight = false
    local lastHint = 0

    local lastDiag = 0
    local function diag(force)
        local now = os.clock()
        if not force and now - lastDiag < CONFIG.DIAG_GAP_S then
            return
        end
        lastDiag = now
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local total, armedN, nearest = 0, 0, math.huge
        for _, trap in ipairs(collectTraps()) do
            total += 1
            if trap:GetAttribute(CONFIG.ATTR_ARMED) ~= false then
                armedN += 1
            end
            local cf = pivotOf(trap)
            if cf and hrp then
                nearest = math.min(nearest, (cf.Position - hrp.Position).Magnitude)
            end
        end
        log(string.format("diag on=%s inMatch=%s killer=%s busy=%s traps=%d notDisarmed=%d nearest=%.1f range=%s",
            tostring(setting(KEY_ON, false)), tostring(Crown.InActiveMatch),
            tostring(type(isKiller) == "function" and isKiller(LocalPlayer)),
            tostring(char and isBusy(char, false)), total, armedN,
            nearest == math.huge and -1 or nearest, tostring(math.min(tonumber(setting(KEY_RANGE, 5)) or 5, 5))))
    end
    G.RICK_DISARM_DIAG = function() diag(true) end

    local function autoStep()
        if setting(KEY_ON, false) ~= true then
            return
        end
        if Crown.InActiveMatch ~= true then
            diag(false)
            return
        end
        if learning or inFlight then
            return
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum and hum.Health > 0) then
            return
        end
        if type(isKiller) == "function" and isKiller(LocalPlayer) then
            return
        end
        if isBusy(char, false) then
            return
        end
        local range = math.clamp(tonumber(setting(KEY_RANGE, 5)) or 5, 1, 5)
        local now = os.clock()
        local best, bestD = nil, math.huge
        if pending and now - pending.t < 12 then
            return -- do not interfere with a manual disarm
        end
        for _, raw in ipairs(collectTraps()) do
            local trap = rootOf(raw) or raw
            if trap.Parent
                and trap:GetAttribute(CONFIG.ATTR_ARMED) ~= false
                and trap:GetAttribute(CONFIG.ATTR_TRIGGERED) ~= true then
                local st = state[trap]
                local blocked = st and st.blocked and st.blocked > now
                local recent = st and st.last and (now - st.last) < CONFIG.TRY_GAP_S
                if not blocked and not recent then
                    local cf = pivotOf(trap)
                    if cf then
                        local d = (cf.Position - hrp.Position).Magnitude
                        if d == d and d <= range and d < bestD then
                            best, bestD = trap, d
                        end
                    end
                end
            end
        end
        if not best then
            diag(false)
            return
        end
        -- learned macro wins; otherwise the signature the user captured: DisarmTrap("begin", trap).
        -- "commit" was dropped on the user's request.
        -- macro hasil Learn dipakai hanya kalau lengkap (>= 2 langkah: begin + commit);
        -- selain itu pakai signature bawaan begin -> tunggu TrapDisarm -> commit.
        local macro = (not measured and learned and #learned.steps >= 2) and learned or nil
        inFlight = true
        task.spawn(function()
            pcall(function()
                local st = state[best]
                if not st then
                    st = { tries = 0 }
                    state[best] = st
                end
                st.tries += 1
                st.last = os.clock()
                local ok, why
                if macro then
                    showOverlay(macro.steps[#macro.steps].dt)
                    ok, why = runMacro(macro, best, range)
                else
                    ok, why = runKnownDisarm(best, range)
                end
                hideOverlay()
                if ok then
                    task.wait(CONFIG.VERIFY_WAIT_S)
                    local armed = best.Parent and best:GetAttribute(CONFIG.ATTR_ARMED)
                    if (not best.Parent) or armed == false then
                        st.tries = 0
                        notify("Auto Disarm", "Trap disarmed.", "success", "autodisarm")
                    elseif armed == nil and st.tries < CONFIG.MAX_TRIES then
                        log("commit sent, but this trap has no Armed attribute: result cannot be verified")
                    elseif st.tries >= CONFIG.MAX_TRIES then
                        st.blocked = os.clock() + CONFIG.BLACKLIST_S
                        st.tries = 0
                        notify("Auto Disarm", "Trap still armed after " .. CONFIG.MAX_TRIES .. " tries. Re-learn, or the game needs extra steps.", "warning", "autodisarm")
                        log("trap still armed after " .. CONFIG.MAX_TRIES .. " tries (" .. (macro and "learned macro" or "guess") .. ")")
                    end
                else
                    log("disarm attempt failed: " .. tostring(why))
                    if st.tries >= CONFIG.MAX_TRIES then
                        st.blocked = os.clock() + CONFIG.BLACKLIST_S
                        st.tries = 0
                    end
                end
            end)
            inFlight = false
        end)
    end

    loadMacro()
    loadTiming()
    G.RICK_DISARM_CLEAR = function()
        measured = nil
    end

    Crown.AutoDisarmLearn = startLearn
    Crown.AutoDisarmForget = forget
    Crown.AutoDisarm = {
        Status = function()
            return {
                learned = learned ~= nil,
                steps = learned and #learned.steps or 0,
                hooked = G.RICK_AUTODISARM_HOOKED == true,
                learning = learning,
                remote = getRemote() ~= nil,
            }
        end,
    }

    task.spawn(function()
        while not Crown._Unloaded do
            task.wait(CONFIG.SCAN_GAP_S)
            pcall(pollLearn)
            pcall(autoStep)
        end
    end)
end
