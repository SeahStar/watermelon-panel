-- Watermelon Panel | loader.lua
local env = getgenv and getgenv() or _G

if env.WatermelonLoaded then
    warn("[Watermelon] Running na ang panel.")
    return
end
env.WatermelonLoaded = true

local BASE = "https://raw.githubusercontent.com/SeahStar/watermelon-panel/main/"

local function fetch(file)
    local ok, src = pcall(game.HttpGet, game, BASE .. file)
    if not ok then
        return nil, "Hindi ma-fetch: " .. file
    end

    local fn, err = loadstring(src)
    if not fn then
        return nil, "Syntax error sa " .. file .. ": " .. tostring(err)
    end

    local ran, result = pcall(fn)
    if not ran then
        return nil, "Error sa " .. file .. ": " .. tostring(result)
    end

    return result
end

local function fail(msg)
    env.WatermelonLoaded = nil
    warn("[Watermelon] " .. msg)
end

local keysystem, kerr = fetch("keysystem.lua")
if not keysystem then return fail(kerr) end

keysystem.Start(function(tier)
    local panel, perr = fetch("panel.lua")
    if not panel then return fail(perr) end
    panel.Open(tier)
end)
