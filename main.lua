-- loader (v32)
local BASE = "https://raw.githubusercontent.com/tuturial043-source/misc-bits-7391/main/"

local env = (getgenv and getgenv()) or _G
env.CHUNK_BASE = BASE

local ok, src = pcall(function()
    return game:HttpGet(BASE .. "d/c.lua")
end)
if not ok or type(src) ~= "string" or #src == 0 then
    return warn("[loader] gagal download core: " .. tostring(src))
end
local fn, err = loadstring(src, "=CORE")
if not fn then
    return warn("[loader] core error: " .. tostring(err))
end
fn()
