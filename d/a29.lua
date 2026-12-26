-- RICK module: InitAutoPalletDrop -> panel "Auto Drop Pallet"
-- Dari remote spy (user):
--   Remotes.Pallet.PalletDropEvent:FireServer(PalletPointSlide, nil, nil, requestId, character)
-- requestId: di log berbentuk GUID. DIASUMSIKAN dibuat client per permintaan (sama seperti HealRequestId
-- pada protokol heal); belum dikonfirmasi. Bila server menolak, lihat warning "[PalletDrop]".
-- REACH (jarak kita ke titik pallet) belum dikalibrasi.
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller

return function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local HttpService = game:GetService("HttpService")

    local KEY_ON = "Auto Drop Pallet_Auto Drop"
    local KEY_DIST = "Auto Drop Pallet_Killer Distance"
    local REACH = 6          -- stud: HRP kita ke PalletPointSlide
    local SCAN_S = 3         -- cari ulang daftar pallet
    local RETRY_S = 6        -- jeda per pallet setelah dicoba

    local points, lastScan, lastTick = {}, -SCAN_S, 0
    local tried = setmetatable({}, { __mode = "k" })

    local function scan()
        points = {}
        local map = workspace:FindFirstChild("Map")
        if not map then
            return
        end
        for _, d in ipairs(map:GetDescendants()) do
            if d.Name == "PalletPointSlide" and d:IsA("BasePart") and d.Parent and d.Parent.Name == "Intact" then
                points[#points + 1] = d
            end
        end
    end

    local function hrpOf(char)
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function killerNear(pos, radius)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and isKiller(plr) then
                local k = hrpOf(plr.Character)
                if k and (k.Position - pos).Magnitude <= radius then
                    return true
                end
            end
        end
        return false
    end

    local function drop(point, char)
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local folder = remotes and remotes:FindFirstChild("Pallet")
        local remote = folder and folder:FindFirstChild("PalletDropEvent")
        if not remote then
            warn("[PalletDrop] remote Remotes.Pallet.PalletDropEvent tidak ditemukan")
            return
        end
        local requestId = string.lower(HttpService:GenerateGUID(false))
        remote:FireServer(point, nil, nil, requestId, char)
        task.delay(1.5, function()
            if point.Parent and point.Parent.Name == "Intact" and point:IsDescendantOf(workspace) then
                warn("[PalletDrop] pallet masih berdiri 1.5 dtk setelah FireServer (ditolak server atau jarak terlalu jauh)")
            end
        end)
    end

    table.insert(Crown.Connections, RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - lastTick < 0.1 then
            return
        end
        lastTick = now
        if Crown.Settings[KEY_ON] ~= true or isKiller(LocalPlayer) then
            return
        end
        local char = LocalPlayer.Character
        local hrp = hrpOf(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum and hum.Health > 0) then
            return
        end
        if now - lastScan >= SCAN_S then
            lastScan = now
            scan()
        end
        local radius = tonumber(Crown.Settings[KEY_DIST]) or 9
        for _, point in ipairs(points) do
            if point.Parent and point.Parent.Name == "Intact"
                and (not tried[point] or now - tried[point] >= RETRY_S)
                and (point.Position - hrp.Position).Magnitude <= REACH
                and killerNear(point.Position, radius) then
                tried[point] = now
                drop(point, char)
                break
            end
        end
    end))
end
