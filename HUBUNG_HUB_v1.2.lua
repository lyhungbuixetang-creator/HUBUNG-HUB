--[[
    HUBUNG HUB v1.2
    LocalScript for Roblox Studio / experiences you own or are authorized to test.
    Features:
      - Responsive draggable UI with Dashboard, Player, Utilities, Diagnostics, Settings
      - Live HP / position / movement speed / velocity / network ping monitor
      - Optional HP and coordinate overlays
      - Local camera FOV presets with reset
      - Clean character/event connection handling
    This is a client-side utility panel, not an exploit. It does not implement
    auto-farm, ESP against other players, remote abuse, anti-cheat bypass,
    server-side god mode, or combat automation.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("HUBUNG_HUB")
if oldGui then oldGui:Destroy() end

local C = {
    bg = Color3.fromRGB(12, 11, 19),
    panel = Color3.fromRGB(22, 19, 33),
    card = Color3.fromRGB(32, 27, 47),
    cardHover = Color3.fromRGB(43, 35, 62),
    purple = Color3.fromRGB(166, 104, 255),
    purpleDark = Color3.fromRGB(105, 57, 170),
    white = Color3.fromRGB(246, 241, 255),
    muted = Color3.fromRGB(174, 163, 195),
    green = Color3.fromRGB(104, 225, 157),
    red = Color3.fromRGB(255, 105, 125),
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, obj)
end

local function outline(obj, color, transparency)
    make("UIStroke", {
        Color = color or C.purple,
        Transparency = transparency or 0.35,
        Thickness = 1,
    }, obj)
end

local gui = make("ScreenGui", {
    Name = "HUBUNG_HUB",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(590, 420),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, gui)
round(main, 16)
outline(main, C.purple, 0.12)

local scale = make("UIScale", {Scale = 1}, main)
local function updateScale()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 700)
    scale.Scale = math.clamp(math.min(viewport.X / 680, viewport.Y / 500), 0.58, 1)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local top = make("Frame", {
    Name = "TopBar", Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, main)
round(top, 16)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -14), Size = UDim2.new(1, 0, 0, 14),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, top)

make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 6),
    Size = UDim2.fromOffset(270, 27), Text = "HUBUNG HUB",
    Font = Enum.Font.GothamBlack, TextSize = 20,
    TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
}, top)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(19, 33),
    Size = UDim2.fromOffset(310, 15), Text = "STAND UPRIGHT: REBOOTED  •  v1.2",
    Font = Enum.Font.Gotham, TextSize = 9,
    TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(34, 30), Position = UDim2.new(1, -78, 0, 14),
    BackgroundColor3 = C.card, Text = "—", Font = Enum.Font.GothamBold,
    TextSize = 18, TextColor3 = C.white, AutoButtonColor = true,
}, top)
round(minimize, 8)
local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 30), Position = UDim2.new(1, -38, 0, 14),
    BackgroundColor3 = Color3.fromRGB(77, 32, 54), Text = "×",
    Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = C.white,
}, top)
round(close, 8)

local sidebar = make("Frame", {
    Name = "Sidebar", Position = UDim2.fromOffset(12, 70),
    Size = UDim2.new(0, 148, 1, -82), BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(sidebar, 11)

local content = make("Frame", {
    Name = "Content", Position = UDim2.fromOffset(170, 70),
    Size = UDim2.new(1, -182, 1, -82), BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(content, 11)

local pageTitle = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 12),
    Size = UDim2.new(1, -32, 0, 28), Text = "Dashboard",
    Font = Enum.Font.GothamBold, TextSize = 17,
    TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local body = make("ScrollingFrame", {
    Name = "PageBody", BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.fromOffset(14, 50), Size = UDim2.new(1, -28, 1, -62),
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 4, ScrollBarImageColor3 = C.purple,
}, content)
local layout = make("UIListLayout", {
    Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

local function clearBody()
    for _, child in ipairs(body:GetChildren()) do
        if child ~= layout then child:Destroy() end
    end
end

local function infoCard(title, description, height)
    local card = make("Frame", {
        Size = UDim2.new(1, -4, 0, height or 76),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, body)
    round(card, 9)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 20), Text = title,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    local desc = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 31),
        Size = UDim2.new(1, -24, 1, -37), Text = description,
        Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, card)
    return card, desc
end

local function actionCard(title, description, buttonText, callback)
    local card = make("Frame", {
        Size = UDim2.new(1, -4, 0, 94),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, body)
    round(card, 9)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 18), Text = title,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 28),
        Size = UDim2.new(1, -24, 0, 25), Text = description,
        Font = Enum.Font.Gotham, TextSize = 9, TextWrapped = true,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, card)
    local button = make("TextButton", {
        Position = UDim2.new(0, 12, 1, -33), Size = UDim2.new(1, -24, 0, 25),
        BackgroundColor3 = C.purpleDark, Text = buttonText,
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.white,
    }, card)
    round(button, 7)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function getCharacter()
    return player.Character
end
local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function readHealth()
    local h = getHumanoid()
    if not h then return "Character not loaded" end
    return string.format("%d / %d HP", math.max(0, math.floor(h.Health)), math.floor(h.MaxHealth))
end

local function readPosition()
    local root = getRoot()
    if not root then return "Waiting for character..." end
    local p = root.Position
    return string.format("X %.1f   Y %.1f   Z %.1f", p.X, p.Y, p.Z)
end

local function readSpeed()
    local root = getRoot()
    if not root then return "—" end
    local v = root.AssemblyLinearVelocity
    return string.format("%.1f studs/s", Vector3.new(v.X, 0, v.Z).Magnitude)
end

local function readPing()
    local ok, value = pcall(function()
        return player:GetNetworkPing() * 1000
    end)
    if ok and type(value) == "number" then
        return string.format("%.0f ms", value)
    end
    return "Unavailable"
end

local healthOverlay = make("TextLabel", {
    Name = "HealthOverlay", Visible = false,
    Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(190, 34),
    BackgroundColor3 = C.panel, BackgroundTransparency = 0.06,
    TextColor3 = C.white, Font = Enum.Font.GothamBold,
    TextSize = 12, Text = "HP: loading...", ZIndex = 20,
}, gui)
round(healthOverlay, 9)
outline(healthOverlay, C.purple, 0.2)

local coordsOverlay = make("TextLabel", {
    Name = "CoordsOverlay", Visible = false,
    Position = UDim2.fromOffset(16, 56), Size = UDim2.fromOffset(250, 30),
    BackgroundColor3 = C.panel, BackgroundTransparency = 0.06,
    TextColor3 = C.white, Font = Enum.Font.GothamBold,
    TextSize = 10, Text = "POS: loading...", ZIndex = 20,
}, gui)
round(coordsOverlay, 9)
outline(coordsOverlay, C.purple, 0.2)

local currentFov = 70
if workspace.CurrentCamera then currentFov = workspace.CurrentCamera.FieldOfView end
local originalFov = currentFov
local function setFov(value)
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = math.clamp(value, 50, 110)
        currentFov = camera.FieldOfView
    end
end

local activePage = "Dashboard"
local playerLabels, diagLabels
local function makePage(name) end

local function updateReadouts()
    local hp = readHealth()
    local pos = readPosition()
    healthOverlay.Text = "HP: " .. hp
    coordsOverlay.Text = "POS: " .. pos
end

local tabs = {"Dashboard", "Player", "Utilities", "Diagnostics", "Settings"}
local tabButtons = {}

function makePage(name)
    activePage = name
    clearBody()
    pageTitle.Text = name

    if name == "Dashboard" then
        infoCard("Welcome, " .. player.DisplayName, "HUBUNG HUB v1.2 is online. Your personal utility panel is ready.")
        infoCard("What's new", "Live HP, coordinates, movement speed, ping monitor, responsive sizing and cleaner event handling.")
        infoCard("Quick status", "Client-side tools only. Server-owned stats and rewards remain controlled by the experience.")
        actionCard("Open Player Monitor", "View your character's current HP, position and movement speed.", "Open Player tab", function()
            makePage("Player")
            for _, b in pairs(tabButtons) do b.BackgroundColor3 = C.card end
            if tabButtons.Player then tabButtons.Player.BackgroundColor3 = C.purpleDark end
        end)
    elseif name == "Player" then
        local _, hp = infoCard("Health", readHealth(), 62)
        local _, pos = infoCard("World position", readPosition(), 62)
        local _, speed = infoCard("Movement speed", readSpeed(), 62)
        actionCard("HP overlay", "Display your own live health in the corner of the screen.", healthOverlay.Visible and "Turn HP overlay off" or "Turn HP overlay on", function()
            healthOverlay.Visible = not healthOverlay.Visible
            makePage("Player")
        end)
        actionCard("Coordinates overlay", "Display your own character coordinates on screen.", coordsOverlay.Visible and "Hide coordinates" or "Show coordinates", function()
            coordsOverlay.Visible = not coordsOverlay.Visible
            makePage("Player")
        end)
        -- These labels are refreshed by the single shared update loop below.
        playerLabels = {hp, pos, speed}
    elseif name == "Utilities" then
        actionCard("Camera FOV 70", "Standard local camera field of view.", "Set FOV 70", function() setFov(70) end)
        actionCard("Camera FOV 85", "Wider local camera view.", "Set FOV 85", function() setFov(85) end)
        actionCard("Camera FOV 100", "Extra-wide local camera view. May feel distorted on mobile.", "Set FOV 100", function() setFov(100) end)
        actionCard("Restore original FOV", "Return to the camera field of view captured when HUBUNG HUB started.", "Restore FOV", function() setFov(originalFov) end)
    elseif name == "Diagnostics" then
        local _, ping = infoCard("Network ping", readPing(), 62)
        local _, fpsHint = infoCard("Performance", "Use Roblox's built-in performance stats for FPS and detailed network diagnostics.", 72)
        local _, session = infoCard("Session", "Player: " .. player.Name .. "\nPlace ID: " .. tostring(game.PlaceId), 76)
        diagLabels = {ping}
    elseif name == "Settings" then
        actionCard("Toggle HP overlay", "Quickly show or hide your health indicator.", healthOverlay.Visible and "Disable HP overlay" or "Enable HP overlay", function()
            healthOverlay.Visible = not healthOverlay.Visible
            makePage("Settings")
        end)
        actionCard("Toggle coordinate overlay", "Quickly show or hide your position indicator.", coordsOverlay.Visible and "Disable coordinates" or "Enable coordinates", function()
            coordsOverlay.Visible = not coordsOverlay.Visible
            makePage("Settings")
        end)
        actionCard("Reset camera FOV", "Restore the original local camera setting.", "Reset FOV", function() setFov(originalFov) end)
        infoCard("About", "HUBUNG HUB v1.2 • No key system • Mobile-friendly • LocalScript")
    end
end

for index, tabName in ipairs(tabs) do
    local button = make("TextButton", {
        Name = tabName .. "Tab",
        Position = UDim2.fromOffset(9, 10 + (index - 1) * 43),
        Size = UDim2.new(1, -18, 0, 34),
        BackgroundColor3 = index == 1 and C.purpleDark or C.card,
        Text = tabName, Font = Enum.Font.GothamSemibold,
        TextColor3 = C.white, TextSize = 11,
    }, sidebar)
    round(button, 8)
    tabButtons[tabName] = button
    button.MouseButton1Click:Connect(function()
        for _, b in pairs(tabButtons) do b.BackgroundColor3 = C.card end
        button.BackgroundColor3 = C.purpleDark
        makePage(tabName)
    end)
end

-- One shared update loop avoids stacking duplicate health listeners on page changes.
local updateAccumulator = 0
local updateConnection = RunService.Heartbeat:Connect(function(dt)
    updateAccumulator += dt
    if updateAccumulator < 0.2 then return end
    updateAccumulator = 0
    updateReadouts()

    local labels = playerLabels
    if activePage == "Player" and labels then
        if labels[1] and labels[1].Parent then labels[1].Text = readHealth() end
        if labels[2] and labels[2].Parent then labels[2].Text = readPosition() end
        if labels[3] and labels[3].Parent then labels[3].Text = readSpeed() end
    end
    local diag = diagLabels
    if activePage == "Diagnostics" and diag and diag[1] and diag[1].Parent then
        diag[1].Text = readPing()
    end
end)

-- Drag window with mouse or touch.
local dragging = false
local dragInput, dragStart, startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local launcher = make("TextButton", {
    Name = "OpenHub", Visible = false,
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 18, 0.5, -27),
    BackgroundColor3 = C.purpleDark, Text = "H",
    Font = Enum.Font.GothamBlack, TextSize = 24, TextColor3 = C.white,
}, gui)
round(launcher, 27)
outline(launcher, C.purple, 0.1)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    launcher.Visible = true
end)
launcher.MouseButton1Click:Connect(function()
    launcher.Visible = false
    main.Visible = true
end)
close.MouseButton1Click:Connect(function()
    updateConnection:Disconnect()
    gui:Destroy()
    playerLabels = nil
    diagLabels = nil
end)

makePage("Dashboard")
print("HUBUNG HUB v1.2 loaded successfully")
