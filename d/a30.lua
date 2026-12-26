-- RICK module: InitInfiniteLunge (killer side)
-- The game's KillerActionController ends a held lunge after
--   (attack.maxHold or 0.6) * (character:GetAttribute("lungeboost") or 1) seconds,
-- so raising that attribute keeps the game's own lunge (animation, WalkSpeed, hit detect) running.
-- Release the attack button to end it. UNVERIFIED: whether the server accepts a longer lunge.
local E = ...
local Crown = E.Crown
local LocalPlayer = E.LocalPlayer
local isKiller = E.isKiller

return function()
    local BOOST = 1000
    local G = (getgenv and getgenv()) or _G
    if G.RICK_LUNGE_GUI then -- button left over from the v47 module
        pcall(G.RICK_LUNGE_GUI.Destroy, G.RICK_LUNGE_GUI)
    end

    local owner, original, applied = nil, nil, false
    local conn
    conn = game:GetService("RunService").Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        if char ~= owner then
            owner, original, applied = char, nil, false
        end
        if not char then
            return
        end
        local on = not Crown._Unloaded and Crown.Settings["Infinite Lunge_Infinite Lunge"] == true
            and isKiller(LocalPlayer)
        if on then
            local current = char:GetAttribute("lungeboost")
            if current ~= BOOST then
                original = current -- also picks up a new value sent by the server
                char:SetAttribute("lungeboost", BOOST)
                applied = true
            end
        elseif applied then
            char:SetAttribute("lungeboost", original)
            applied = false
        end
        if Crown._Unloaded then
            conn:Disconnect()
        end
    end)
    table.insert(Crown.Connections, conn)
end
