-- Watermelon Panel | panel.lua
local BASE = "https://raw.githubusercontent.com/SeahStar/watermelon-panel/main/"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local BG = Color3.fromRGB(24, 24, 28)
local CARD = Color3.fromRGB(38, 38, 44)
local RED = Color3.fromRGB(220, 60, 80)
local GREEN = Color3.fromRGB(60, 160, 90)
local MUTED = Color3.fromRGB(200, 200, 200)

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function round(o, r)
    make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function run(src)
    local fn, err = loadstring(src)
    if not fn then return false, "Syntax error: " .. tostring(err) end
    local ok, e = pcall(fn)
    if not ok then return false, tostring(e) end
    return true
end

local function runInput(text)
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return false, "Walang laman." end
    if text:match("^https?://") then
        local ok, src = pcall(game.HttpGet, game, text)
        if not ok then return false, "Hindi ma-fetch ang link." end
        text = src
    end
    return run(text)
end

local M = {}

function M.Open(tier)
    local gui = make("ScreenGui", {
        Name = "WatermelonPanel",
        ResetOnSpawn = false,
    }, (gethui and gethui()) or game:GetService("CoreGui"))

    local main = make("Frame", {
        Size = UDim2.fromOffset(340, 290),
        Position = UDim2.new(0.5, -170, 0.5, -145),
        BackgroundColor3 = BG,
        Active = true,
        Draggable = true,
        ClipsDescendants = true,
    }, gui)
    round(main, 12)
    make("UIStroke", { Color = RED, Thickness = 1.5 }, main)

    -- header
    make("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -80, 0, 36),
        BackgroundTransparency = 1,
        Text = "🍉 Watermelon Panel",
        TextColor3 = Color3.fromRGB(255, 90, 110),
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, main)

    local minBtn = make("TextButton", {
        Position = UDim2.new(1, -66, 0, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "-",
        TextColor3 = MUTED,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
    }, main)

    local closeBtn = make("TextButton", {
        Position = UDim2.new(1, -34, 0, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "X",
        TextColor3 = MUTED,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
    }, main)

    local content = make("Frame", {
        Position = UDim2.fromOffset(0, 36),
        Size = UDim2.new(1, 0, 1, -36),
        BackgroundTransparency = 1,
    }, main)

    -- status bar
    local status = make("TextLabel", {
        Position = UDim2.new(0, 10, 1, -24),
        Size = UDim2.new(1, -20, 0, 20),
        BackgroundTransparency = 1,
        Text = "Handa na.",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)

    local function setStatus(t) status.Text = t end

    -- tabs
    local tabNames = { "Home", "Scripts", "Executor", "Info" }
    local tabBar = make("Frame", {
        Position = UDim2.fromOffset(10, 2),
        Size = UDim2.new(1, -20, 0, 28),
        BackgroundTransparency = 1,
    }, content)

    local pages, tabBtns = {}, {}

    local function select(name)
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, b in pairs(tabBtns) do
            b.BackgroundColor3 = (n == name) and RED or CARD
        end
    end

    for i, name in ipairs(tabNames) do
        local b = make("TextButton", {
            Position = UDim2.new((i - 1) / 4, 2, 0, 0),
            Size = UDim2.new(0.25, -4, 1, 0),
            BackgroundColor3 = CARD,
            Text = name,
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
        }, tabBar)
        round(b, 6)
        tabBtns[name] = b

        pages[name] = make("Frame", {
            Position = UDim2.fromOffset(10, 36),
            Size = UDim2.new(1, -20, 1, -64),
            BackgroundTransparency = 1,
            Visible = false,
        }, content)

        b.MouseButton1Click:Connect(function() select(name) end)
    end

    local function label(parent, text, y, size)
        return make("TextLabel", {
            Position = UDim2.fromOffset(0, y),
            Size = UDim2.new(1, 0, 0, size or 20),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = MUTED,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, parent)
    end

    -- HOME
    label(pages.Home, "Welcome, " .. Players.LocalPlayer.DisplayName .. "!", 6)
    label(pages.Home, "Tier: " .. tostring(tier), 30)
    label(pages.Home, "Gamitin ang Scripts tab para sa hub scripts, o ang Executor tab para mag-paste ng sarili mong script.", 60, 60)

    -- EXECUTOR
    local box = make("TextBox", {
        Size = UDim2.new(1, 0, 1, -44),
        BackgroundColor3 = CARD,
        Text = "",
        PlaceholderText = "Paste script o raw link dito...",
        PlaceholderColor3 = Color3.fromRGB(140, 140, 140),
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Code,
        TextSize = 13,
        MultiLine = true,
        TextWrapped = true,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, pages.Executor)
    round(box)

    local exec = make("TextButton", {
        Position = UDim2.new(0, 0, 1, -38),
        Size = UDim2.new(0.5, -4, 0, 34),
        BackgroundColor3 = GREEN,
        Text = "Execute",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, pages.Executor)
    round(exec)

    local clear = make("TextButton", {
        Position = UDim2.new(0.5, 4, 1, -38),
        Size = UDim2.new(0.5, -4, 0, 34),
        BackgroundColor3 = RED,
        Text = "Clear",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, pages.Executor)
    round(clear)

    exec.MouseButton1Click:Connect(function()
        setStatus("Tumatakbo...")
        task.spawn(function()
            local ok, err = runInput(box.Text)
            setStatus(ok and "Na-execute." or ("Error: " .. tostring(err)))
        end)
    end)
    clear.MouseButton1Click:Connect(function()
        box.Text = ""
        setStatus("Na-clear.")
    end)

    -- SCRIPTS (galing sa scripts.json)
    local list = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, pages.Scripts)
    make("UIListLayout", { Padding = UDim.new(0, 6) }, list)

    local function addRow(entry)
        local row = make("Frame", {
            Size = UDim2.new(1, -6, 0, 36),
            BackgroundColor3 = CARD,
        }, list)
        round(row, 6)
        make("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -90, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(entry.name or "Unnamed"),
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local go = make("TextButton", {
            Position = UDim2.new(1, -74, 0, 4),
            Size = UDim2.fromOffset(68, 28),
            BackgroundColor3 = GREEN,
            Text = "Run",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 13,
        }, row)
        round(go, 6)
        go.MouseButton1Click:Connect(function()
            setStatus("Nilo-load: " .. tostring(entry.name))
            task.spawn(function()
                local ok, err = runInput(tostring(entry.url or ""))
                setStatus(ok and "Na-execute." or ("Error: " .. tostring(err)))
            end)
        end)
    end

    task.spawn(function()
        local ok, raw = pcall(game.HttpGet, game, BASE .. "scripts.json")
        local ok2, data = false, nil
        if ok then ok2, data = pcall(HttpService.JSONDecode, HttpService, raw) end
        if ok2 and type(data) == "table" and #data > 0 then
            for _, entry in ipairs(data) do addRow(entry) end
        else
            label(list, "Wala pang script sa scripts.json.", 0)
        end
    end)

    -- INFO
    label(pages.Info, "Watermelon Panel", 6)
    label(pages.Info, "Gawa ni SeahStar. Ang paggamit ng executor ay may risk ng ban sa Roblox, kaya sa sarili mong responsibilidad.", 30, 70)

    -- controls
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        content.Visible = not minimized
        main.Size = minimized and UDim2.fromOffset(340, 36) or UDim2.fromOffset(340, 290)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        local env = getgenv and getgenv() or _G
        env.WatermelonLoaded = nil
    end)

    select("Home")
end

return M
