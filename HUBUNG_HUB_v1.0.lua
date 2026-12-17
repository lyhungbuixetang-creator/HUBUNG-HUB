--[[
    HUBUNG HUB v1.0
    Stand Upright: Rebooted - UI starter
    Designed for Roblox Studio / experiences you own or are authorized to test.

    This is a UI framework only. It does not exploit the live game, bypass
    authentication, modify server health, or automate gameplay.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("HUBUNG_HUB")
if old then old:Destroy() end

local COLORS = {
    bg = Color3.fromRGB(13, 12, 20),
    panel = Color3.fromRGB(23, 20, 35),
    panel2 = Color3.fromRGB(32, 27, 49),
    purple = Color3.fromRGB(163, 91, 255),
    purpleDark = Color3.fromRGB(104, 52, 176),
    text = Color3.fromRGB(245, 239, 255),
    muted = Color3.fromRGB(170, 157, 194),
    green = Color3.fromRGB(93, 220, 151),
    red = Color3.fromRGB(255, 105, 125),
}

local gui = Instance.new("ScreenGui")
gui.Name = "HUBUNG_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = object
end

local function stroke(object, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.purple
    s.Transparency = transparency or 0.35
    s.Thickness = 1
    s.Parent = object
end

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(560, 360),
    Position = UDim2.new(0.5, -280, 0.5, -180),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
}, gui)
corner(main, 14)
stroke(main, COLORS.purple, 0.15)

local scale = Instance.new("UIScale")
scale.Scale = UserInputService.TouchEnabled and 0.82 or 1
scale.Parent = main

local top = make("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
corner(top, 14)

make("Frame", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, top)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 5),
    Size = UDim2.fromOffset(260, 26),
    Font = Enum.Font.GothamBlack,
    Text = "HUBUNG HUB",
    TextColor3 = COLORS.text,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(19, 30),
    Size = UDim2.fromOffset(260, 16),
    Font = Enum.Font.Gotham,
    Text = "STAND UPRIGHT: REBOOTED  •  v1.0",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local minimize = make("TextButton", {
    Name = "Minimize",
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -78, 0, 12),
    BackgroundColor3 = COLORS.panel2,
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextColor3 = COLORS.text,
    TextSize = 18,
    AutoButtonColor = true,
}, top)
corner(minimize, 8)

local close = make("TextButton", {
    Name = "Close",
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -38, 0, 12),
    BackgroundColor3 = Color3.fromRGB(75, 31, 55),
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextColor3 = COLORS.text,
    TextSize = 20,
    AutoButtonColor = true,
}, top)
corner(close, 8)

local sidebar = make("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(12, 66),
    Size = UDim2.new(0, 145, 1, -78),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
corner(sidebar, 10)

local content = make("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(168, 66),
    Size = UDim2.new(1, -180, 1, -78),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
corner(content, 10)

local pageTitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 12),
    Size = UDim2.new(1, -32, 0, 28),
    Font = Enum.Font.GothamBold,
    Text = "Dashboard",
    TextColor3 = COLORS.text,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local pageBody = make("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 50),
    Size = UDim2.new(1, -28, 1, -62),
}, content)

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 9)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = pageBody

local function clearBody()
    for _, child in ipairs(pageBody:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end

local function infoCard(title, description)
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, pageBody)
    corner(card, 9)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = COLORS.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 30),
        Size = UDim2.new(1, -24, 0, 28),
        Font = Enum.Font.Gotham,
        Text = description,
        TextColor3 = COLORS.muted,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, card)
end

local function makePage(name)
    clearBody()
    pageTitle.Text = name

    if name == "Dashboard" then
        infoCard("Welcome, " .. player.DisplayName, "HUBUNG HUB is ready. This starter build contains the interface and safe client-side utilities.")
        infoCard("Status", "UI loaded successfully • No key system • Mobile-friendly layout")
        infoCard("Notice", "Gameplay features such as server-side invulnerability require an authorized test place and server scripts.")
    elseif name == "Utilities" then
        infoCard("Rejoin", "Use Roblox's built-in menu to leave and rejoin the experience.")
        infoCard("Character refresh", "Respawning is controlled by the experience. Use the game's normal reset option.")
        infoCard("Performance", "Keep graphics settings appropriate for your device using Roblox settings.")
    elseif name == "Combat" then
        infoCard("Combat tools", "No attack automation or hitbox manipulation is included in this public-game UI starter.")
        infoCard("Practice", "Use the game's training area and normal combat controls.")
    elseif name == "Player" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local healthText = humanoid and string.format("%d / %d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth)) or "Character not loaded"
        infoCard("Character health", healthText .. " • Read-only status")
        infoCard("God Mode", "Not available in another creator's live game. In your own test place, implement this securely on the server.")
    elseif name == "Settings" then
        infoCard("Interface", "Use the minimize button to collapse the hub. Tap the purple launcher to reopen it.")
        infoCard("Version", "HUBUNG HUB v1.0 • UI starter")
    end
end

local tabs = {"Dashboard", "Player", "Combat", "Utilities", "Settings"}
for index, tabName in ipairs(tabs) do
    local button = make("TextButton", {
        Name = tabName .. "Tab",
        Position = UDim2.fromOffset(9, 10 + (index - 1) * 43),
        Size = UDim2.new(1, -18, 0, 34),
        BackgroundColor3 = tabName == "Dashboard" and COLORS.purpleDark or COLORS.panel2,
        Text = tabName,
        Font = Enum.Font.GothamSemibold,
        TextColor3 = COLORS.text,
        TextSize = 11,
        AutoButtonColor = true,
    }, sidebar)
    corner(button, 8)

    button.MouseButton1Click:Connect(function()
        for _, child in ipairs(sidebar:GetChildren()) do
            if child:IsA("TextButton") then child.BackgroundColor3 = COLORS.panel2 end
        end
        button.BackgroundColor3 = COLORS.purpleDark
        makePage(tabName)
    end)
end

-- Dragging support for mouse and touch.
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local launcher = make("TextButton", {
    Name = "OpenHub",
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 18, 0.5, -27),
    BackgroundColor3 = COLORS.purpleDark,
    Text = "H",
    Font = Enum.Font.GothamBlack,
    TextColor3 = COLORS.text,
    TextSize = 24,
    Visible = false,
}, gui)
corner(launcher, 27)
stroke(launcher, COLORS.purple, 0.1)

local isMinimized = false
minimize.MouseButton1Click:Connect(function()
    isMinimized = true
    main.Visible = false
    launcher.Visible = true
end)

launcher.MouseButton1Click:Connect(function()
    isMinimized = false
    launcher.Visible = false
    main.Visible = true
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

makePage("Dashboard")
print("HUBUNG HUB v1.0 loaded.")
