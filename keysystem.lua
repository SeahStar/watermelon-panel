-- Watermelon Panel | keysystem.lua
local SERVICE_ID = 40646 -- PALITAN: Platoboost Service ID mo
local KEY_FILE = "watermelon_key.txt"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")

local req = (syn and syn.request) or http_request or request
local HOSTS = { "https://api.platoboost.com", "https://api.platoboost.net" }

local function getId()
    local ok, id = pcall(function() return Analytics:GetClientId() end)
    return (ok and id) or tostring(Players.LocalPlayer.UserId)
end

local function call(method, path, body)
    for _, host in ipairs(HOSTS) do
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
                return nil, "Masyadong maraming request, maghintay sandali."
            end
        end
    end
    return nil, "Hindi maabot ang Platoboost."
end

local function getLink()
    local data, err = call("POST", "/public/start", {
        service = SERVICE_ID,
        identifier = getId(),
    })
    if data and data.success and data.data and data.data.url then
        return data.data.url
    end
    return nil, err or "Walang link na bumalik."
end

local function verify(key)
    local id = getId()
    local path = "/public/whitelist/" .. SERVICE_ID
        .. "?identifier=" .. id
        .. "&key=" .. HttpService:UrlEncode(key)
    local data, err = call("GET", path)
    if data and data.success and data.data and data.data.valid then
        return true
    end

    -- subukan i-redeem kung bagong key pa lang
    local r = call("POST", "/public/redeem/" .. SERVICE_ID, {
        identifier = id,
        key = key,
    })
    if r and r.success and r.data and r.data.valid then
        return true
    end

    return false, err or "Invalid o expired ang key."
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function round(o, r)
    make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function build(onSuccess)
    local gui = make("ScreenGui", {
        Name = "WatermelonKey",
        ResetOnSpawn = false,
    }, (gethui and gethui()) or game:GetService("CoreGui"))

    local frame = make("Frame", {
        Size = UDim2.fromOffset(300, 210),
        Position = UDim2.new(0.5, -150, 0.5, -105),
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
        Size = UDim2.new(1, -20, 0, 22),
        BackgroundTransparency = 1,
        Text = "Ilagay ang key mo.",
        TextColor3 = Color3.fromRGB(200, 200, 200),
        Font = Enum.Font.Gotham,
        TextSize = 13,
    }, frame)

    local box = make("TextBox", {
        Position = UDim2.fromOffset(15, 70),
        Size = UDim2.new(1, -30, 0, 38),
        BackgroundColor3 = Color3.fromRGB(38, 38, 44),
        PlaceholderText = "Paste key dito...",
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = Color3.fromRGB(140, 140, 140),
        Font = Enum.Font.Gotham,
        TextSize = 14,
        ClearTextOnFocus = false,
    }, frame)
    round(box)

    local getBtn = make("TextButton", {
        Position = UDim2.fromOffset(15, 122),
        Size = UDim2.new(0.5, -20, 0, 38),
        BackgroundColor3 = Color3.fromRGB(60, 160, 90),
        Text = "Get Key",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, frame)
    round(getBtn)

    local verBtn = make("TextButton", {
        Position = UDim2.new(0.5, 5, 0, 122),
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
        status.Text = "Kumukuha ng link..."
        task.spawn(function()
            local link, err = getLink()
            if link then
                if setclipboard then setclipboard(link) end
                status.Text = "Nakopya ang link! Buksan sa browser."
            else
                status.Text = err
            end
            busy = false
        end)
    end)

    verBtn.MouseButton1Click:Connect(function()
        if busy then return end
        local key = box.Text:gsub("%s+", "")
        if key == "" then
            status.Text = "Walang key na nilagay."
            return
        end
        busy = true
        status.Text = "Chine-check ang key..."
        task.spawn(function()
            local ok, err = verify(key)
            if ok then
                if writefile then pcall(writefile, KEY_FILE, key) end
                status.Text = "Valid! Binubuksan ang panel..."
                task.wait(0.6)
                gui:Destroy()
                onSuccess("free")
            else
                status.Text = err or "Invalid ang key."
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
    -- auto-login kung may naka-save na valid na key
    if isfile and readfile and isfile(KEY_FILE) then
        local saved = readfile(KEY_FILE)
        if saved ~= "" and verify(saved) then
            return onSuccess("free")
        end
    end
    build(onSuccess)
end

return M
