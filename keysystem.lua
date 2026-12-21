-- Watermelon Panel | keysystem.lua
local SERVER_URL = "https://watermelon-key-worker.seahstar3.workers.dev" -- CHANGE: your Worker link, no trailing slash -- CHANGE: your Worker link, no trailing slash
local SERVICE_ID = 40646 -- CHANGE: your Platoboost Service ID
local KEY_FILE = "watermelon_key.txt"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")

local req = (syn and syn.request) or http_request or request
local PLATO_HOSTS = { "https://api.platoboost.com", "https://api.platoboost.net" }

local GREEN = Color3.fromRGB(80, 200, 120)
local RED = Color3.fromRGB(255, 110, 110)
local MUTED = Color3.fromRGB(200, 200, 200)

local function getId()
    local ok, id = pcall(function() return Analytics:GetClientId() end)
    return (ok and id) or tostring(Players.LocalPlayer.UserId)
end

-- ===== Own key server =====

local function serverVerify(key)
    if not req then
        return nil, "Your executor does not support HTTP requests."
    end
    local url = SERVER_URL .. "/api/verify?key=" .. HttpService:UrlEncode(key)
        .. "&hwid=" .. HttpService:UrlEncode(getId())
    local ok, res = pcall(req, { Url = url, Method = "GET" })
    if not ok or not res then
        return nil, "Cannot reach the key server."
    end
    local ok2, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
    if not ok2 or type(data) ~= "table" then
        return nil, "Bad response from the key server."
    end
    return data
end

-- ===== Platoboost (fallback for free keys) =====

local function platoCall(method, path, body)
    for _, host in ipairs(PLATO_HOSTS) do
        local ok, res = pcall(req, {
            Url = host .. path,
            Method = method,
            Headers = { ["Content-Type"] = "application/json" },
            Body = body and HttpService:JSONEncode(body) or nil,
        })
        if ok and res then
            if res.StatusCode == 200 then
                local ok2, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
                if ok2 then return data end
            elseif res.StatusCode == 429 then
                return nil, "Too many requests, please wait a moment."
            end
        end
    end
    return nil, "Cannot reach Platoboost."
end

local function getLink()
    local data, err = platoCall("POST", "/public/start", {
        service = SERVICE_ID,
        identifier = getId(),
    })
    if data and data.success and data.data and data.data.url then
        return data.data.url
    end
    return nil, err or "No link was returned."
end

local function platoVerify(key)
    local id = getId()
    local path = "/public/whitelist/" .. SERVICE_ID
        .. "?identifier=" .. id
        .. "&key=" .. HttpService:UrlEncode(key)
    local data, err = platoCall("GET", path)
    if data and data.success and data.data and data.data.valid then
        return true
    end

    -- try to redeem it if it is a brand new key
    local r = platoCall("POST", "/public/redeem/" .. SERVICE_ID, {
        identifier = id,
        key = key,
    })
    if r and r.success and r.data and r.data.valid then
        return true
    end

    return false, err or "Invalid or expired key."
end

-- ===== Combined check =====
-- returns: ok, tier, info   (on failure: false, nil, reason)

local function checkKey(key)
    local data, err = serverVerify(key)

    if data then
        if data.valid then
            return true, data.tier or "free", {
                daysLeft = data.daysLeft,
                expiresAt = data.expiresAt,
                source = "server",
            }
        end
        -- The server knows this key but rejects it (expired, other device...)
        if data.reason and data.reason ~= "Invalid key" then
            return false, nil, data.reason
        end
    end

    -- Unknown to our server: try Platoboost
    local pok, perr = platoVerify(key)
    if pok then
        return true, "free", { source = "platoboost" }
    end

    if not data then
        return false, nil, "Invalid key. (" .. tostring(err) .. ")"
    end
    return false, nil, perr or "Invalid or expired key."
end

-- ===== UI =====

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function round(o, r)
    make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function build(onSuccess, initialMsg)
    local gui = make("ScreenGui", {
        Name = "WatermelonKey",
        ResetOnSpawn = false,
    }, (gethui and gethui()) or game:GetService("CoreGui"))

    local frame = make("Frame", {
        Size = UDim2.fromOffset(300, 220),
        Position = UDim2.new(0.5, -150, 0.5, -110),
        BackgroundColor3 = Color3.fromRGB(24, 24, 28),
        Active = true,
        Draggable = true,
    }, gui)
    round(frame, 12)
    make("UIStroke", { Color = Color3.fromRGB(220, 60, 80), Thickness = 1.5 }, frame)

    make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        Text = "🍉 Watermelon Panel",
        TextColor3 = Color3.fromRGB(255, 90, 110),
        Font = Enum.Font.GothamBold,
        TextSize = 18,
    }, frame)

    local status = make("TextLabel", {
        Position = UDim2.fromOffset(10, 38),
        Size = UDim2.new(1, -20, 0, 34),
        BackgroundTransparency = 1,
        Text = initialMsg or "Enter your key.",
        TextColor3 = initialMsg and RED or MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
    }, frame)

    local function setStatus(text, color)
        status.Text = text
        status.TextColor3 = color or MUTED
    end

    local box = make("TextBox", {
        Position = UDim2.fromOffset(15, 80),
        Size = UDim2.new(1, -30, 0, 38),
        BackgroundColor3 = Color3.fromRGB(38, 38, 44),
        PlaceholderText = "Paste your key here...",
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = Color3.fromRGB(140, 140, 140),
        Font = Enum.Font.Gotham,
        TextSize = 14,
        ClearTextOnFocus = false,
    }, frame)
    round(box)

    local getBtn = make("TextButton", {
        Position = UDim2.fromOffset(15, 132),
        Size = UDim2.new(0.5, -20, 0, 38),
        BackgroundColor3 = Color3.fromRGB(60, 160, 90),
        Text = "Get Key",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, frame)
    round(getBtn)

    local verBtn = make("TextButton", {
        Position = UDim2.new(0.5, 5, 0, 132),
        Size = UDim2.new(0.5, -20, 0, 38),
        BackgroundColor3 = Color3.fromRGB(220, 60, 80),
        Text = "Verify",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, frame)
    round(verBtn)

    local closeBtn = make("TextButton", {
        Position = UDim2.new(1, -34, 0, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "X",
        TextColor3 = Color3.fromRGB(180, 180, 180),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
    }, frame)

    local busy = false

    getBtn.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true
        setStatus("Getting your link...")
        task.spawn(function()
            local link, err = getLink()
            if link then
                if setclipboard then setclipboard(link) end
                setStatus("Link copied! Open it in your browser.", GREEN)
            else
                setStatus(err, RED)
            end
            busy = false
        end)
    end)

    verBtn.MouseButton1Click:Connect(function()
        if busy then return end
        local key = box.Text:gsub("%s+", "")
        if key == "" then
            setStatus("Please enter a key.", RED)
            return
        end
        busy = true
        setStatus("Checking your key...")
        task.spawn(function()
            local ok, tier, extra = checkKey(key)
            if ok then
                if writefile then pcall(writefile, KEY_FILE, key) end
                setStatus("Valid! Tier: " .. string.upper(tier), GREEN)
                task.wait(0.6)
                gui:Destroy()
                onSuccess(tier, extra)
            else
                setStatus(extra or "Invalid key.", RED)
                busy = false
            end
        end)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        local env = getgenv and getgenv() or _G
        env.WatermelonLoaded = nil
    end)
end

local M = {}

function M.Start(onSuccess)
    -- Auto login with the saved key
    if isfile and readfile and isfile(KEY_FILE) then
        local saved = readfile(KEY_FILE)
        if saved ~= "" then
            local ok, tier, extra = checkKey(saved)
            if ok then
                return onSuccess(tier, extra)
            end
            return build(onSuccess, extra)
        end
    end
    build(onSuccess)
end

return M
