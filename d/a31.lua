-- RICK module: InitAntiStun (sisi killer, Jason)
-- Memanggil Remotes.Pallet.Jason.Stunover(karakter sendiri), remote yang sama dengan yang dipanggil game
-- sendiri saat stun selesai (hasil remote spy user). Apakah server menerimanya SEBELUM waktu stun normal
-- belum terverifikasi: modul ini mencetak durasi stun nyata vs durasi animasi di konsol sebagai bukti.
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller

return function()
    -- sumber: log animasi user ('StunAnimation', VM 'stunnedvm')
    local STUN_ANIMS = { ["75857500533792"] = true, ["122052068537406"] = true }
    local RETRY_GAP_S, RETRY_MAX_S = 0.2, 3.0

    local function log(msg)
        print("[RICK-AntiStun] " .. msg)
    end

    local function getRemote()
        local node = ReplicatedStorage
        for _, name in ipairs({ "Remotes", "Pallet", "Jason", "Stunover" }) do
            node = node and node:FindFirstChild(name)
        end
        return node
    end

    -- track stun: ID animasi dikenal, atau nama track/animasi mengandung "stun" (folder Workspace.<karakter>.Animations)
    local function trackIsStun(track)
        local anim = track.Animation
        local id = anim and string.match(tostring(anim.AnimationId), "%d+")
        if id and STUN_ANIMS[id] then
            return true
        end
        local nm = string.lower(tostring(track.Name or "") .. " " .. tostring(anim and anim.Name or ""))
        return nm:find("stun", 1, true) ~= nil
    end

    -- kumpulkan semua track stun yang sedang main (karakter + viewmodel di kamera)
    local animators, animatorsAt, animatorsOwner = {}, 0, nil
    local function animatorList(char)
        local now = os.clock()
        if animatorsOwner ~= char or now - animatorsAt >= 1 then
            animators, animatorsAt, animatorsOwner = {}, now, char
            for _, container in ipairs({ char, workspace.CurrentCamera }) do
                for _, d in ipairs(container:GetDescendants()) do
                    if d:IsA("Animator") then
                        animators[#animators + 1] = d
                    end
                end
            end
        end
        return animators
    end

    local function stunTracks(char)
        local found = {}
        for _, d in ipairs(animatorList(char)) do
                if d.Parent then
                    for _, track in ipairs(d:GetPlayingAnimationTracks()) do
                        if trackIsStun(track) then
                            found[#found + 1] = track
                        end
                    end
                end
            end
        return found
    end

    -- sinyal cadangan: atribut boolean true yang namanya mengandung "stun" (bukan can/has/allow/immune)
    local function stunAttr(char)
        for _, obj in ipairs({ char, LocalPlayer }) do
            local ok, attrs = pcall(function() return obj:GetAttributes() end)
            if ok and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    local kn = string.lower(tostring(k))
                    if v == true and kn:find("stun", 1, true)
                        and not (kn:find("^can") or kn:find("^has") or kn:find("^allow") or kn:find("immune") or kn:find("invul")) then
                        return tostring(k)
                    end
                end
            end
        end
        return nil
    end

    local st = { since = nil, lastFire = 0, sent = 0, expect = nil, via = nil }

    local function fire(char)
        local remote = getRemote()
        if not remote then
            return false
        end
        if remote:IsA("RemoteFunction") then
            task.spawn(function() pcall(remote.InvokeServer, remote, char) end)
        else
            remote:FireServer(char)
        end
        return true
    end

    ---------------------------------------------------------------- diagnostics + client-side recovery
    local base = { walk = 16, jump = 50, snap = {}, at = 0 }
    local forceUntil, reportAt, listed = 0, nil, nil

    local function snapshot(char)
        local out = {}
        local function attrs(prefix, obj)
            if obj then
                for k, v in pairs(obj:GetAttributes()) do
                    out[prefix .. "." .. k] = tostring(v)
                end
            end
        end
        attrs("char", char)
        attrs("player", LocalPlayer)
        attrs("CheckInterractable", char:FindFirstChild("CheckInterractable"))
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            out["Humanoid.WalkSpeed"] = tostring(hum.WalkSpeed)
            out["Humanoid.JumpPower"] = tostring(hum.JumpPower)
            out["Humanoid.PlatformStand"] = tostring(hum.PlatformStand)
            out["Humanoid.AutoRotate"] = tostring(hum.AutoRotate)
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            out["HRP.Anchored"] = tostring(hrp.Anchored)
        end
        return out
    end

    local function reportDiff(char)
        local now, lines = snapshot(char), {}
        for k, v in pairs(now) do
            if base.snap[k] ~= v then
                lines[#lines + 1] = k .. ": " .. tostring(base.snap[k]) .. " -> " .. v
            end
        end
        table.sort(lines)
        log("berubah saat stun: " .. (#lines > 0 and table.concat(lines, " | ") or "(tidak ada)"))
        local folder = char:FindFirstChild("Animations")
        if folder and listed ~= char then
            listed = char
            for _, a in ipairs(folder:GetDescendants()) do
                if a:IsA("Animation") then
                    log("Animations." .. a.Name .. " = " .. a.AnimationId)
                end
            end
        end
    end

    -- only undoes what the client itself holds; a server-side freeze cannot be lifted from here
    local function forceMove(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then
            return
        end
        hrp.Anchored = false
        hum.PlatformStand = false
        hum.AutoRotate = true
        -- VD does not drive movement with WalkSpeed; these are the flags the script already reads
        for _, name in ipairs({ "IsStunned", "MovementLocked" }) do
            if char:GetAttribute(name) == true then
                char:SetAttribute(name, false)
            end
        end
        for _, tr in ipairs(stunTracks(char)) do
            tr:Stop(0)
        end
    end

    local function step()
        local on = Crown.Settings["Jason Anti Stun_Jason Anti Stun"] == true
        local char = LocalPlayer.Character
        if not on or not char or not isKiller(LocalPlayer) then
            st.since = nil
            return
        end
        local now = os.clock()
        local tracks = stunTracks(char)
        local attr = stunAttr(char)
        if reportAt and now >= reportAt then
            reportAt = nil
            reportDiff(char)
        end
        local forcing = now < forceUntil
        if forcing then
            forceMove(char)
        elseif #tracks == 0 and not attr and not st.since and now > forceUntil and now - base.at > 0.3 then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed > 0 then
                base.walk, base.jump, base.at = hum.WalkSpeed, hum.JumpPower, now
                base.snap = snapshot(char)
            end
        end
        if #tracks == 0 and not attr then
            if st.since then
                local real = now - st.since
                local verdict = ""
                if st.expect and st.expect > 0.2 then
                    verdict = real < st.expect * 0.7
                        and string.format(" -> LEBIH CEPAT dari animasi (%.2f s): server MENERIMA", st.expect)
                        or string.format(" -> sama dengan animasi (%.2f s): server kemungkinan MENOLAK/tidak mempercepat", st.expect)
                end
                log(string.format("stun selesai setelah %.2f s (%d Stunover terkirim, via %s)%s", real, st.sent, tostring(st.via), verdict))
                st.since = nil
            end
            return
        end
        if not st.since then
            st.since, st.lastFire, st.sent = now, 0, 0
            st.via = (#tracks > 0) and "anim" or ("attr:" .. tostring(attr))
            st.expect = nil
            reportAt = now + 0.2
            for _, tr in ipairs(tracks) do
                local ln, sp = tr.Length, math.max(tr.Speed, 0.05)
                if ln and ln > 0 then
                    st.expect = math.max(st.expect or 0, ln / sp)
                end
            end
        end
        -- keep forcing for the whole normal stun, even after the tracks were stopped
        if now > forceUntil and st.since == now then
            forceUntil = now + (st.expect or 2)
        end
        local delayS = tonumber(Crown.Settings["Jason Anti Stun_Stun Delay"]) or 0
        local elapsed = now - st.since
        local ready = elapsed >= delayS and elapsed <= delayS + RETRY_MAX_S
        if ready and now - st.lastFire >= RETRY_GAP_S then
            if fire(char) then
                st.lastFire, st.sent = now, st.sent + 1
            end
        end
    end

    task.spawn(function()
        while not Crown._Unloaded do
            task.wait(0.05)
            pcall(step)
        end
    end)
end
