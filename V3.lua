
-- ═══════════════════════════════════════════════════════════════
--  PRISON PUMP ULTIMATE GUI SCRIPT v3.0 - FIXED
--  Dibuat untuk map Prison Pump Roblox
--  Fitur: Auto Train, Auto Farm, Auto Prestige, Auto Food, 
--  ESP, Speed, NoClip, Teleport, Stats, Anti-AFK
-- ═══════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- ═══════════════════════════════════════════════════════════════
--  KONFIGURASI
-- ═══════════════════════════════════════════════════════════════
local Config = {
    AutoTrain = false,
    AutoFarm = false,
    AutoPrestige = false,
    AutoFood = false,
    AutoClick = false,
    InfiniteStamina = false,
    SpeedHack = false,
    NoClip = false,
    ESP = false,
    ESPNames = true,
    ESPDistance = true,
    ESPHealth = true,
    ESPBoxes = false,
    ESPTracers = false,
    FullBright = false,
    AntiAFK = true,
    WalkSpeed = 50,
    JumpPower = 100,
    TrainInterval = 0.1,
    ClickInterval = 0.05,
    SelectedTraining = "Pushups",
    SelectedFood = "Apple",
    SelectedTeleport = "Spawn"
}

local State = {
    isRunning = true,
    connections = {},
    espObjects = {},
    originalWalkSpeed = 16,
    originalJumpPower = 50,
    savedPosition = nil,
    stats = {strength = 0, cash = 0, prestige = 0, food = 100}
}

-- ═══════════════════════════════════════════════════════════════
--  UTILITY FUNCTIONS
-- ═══════════════════════════════════════════════════════════════
local function safeCall(func, ...)
    local success, result = pcall(func, ...)
    if not success then
        warn("[Prison Pump] Error: " .. tostring(result))
    end
    return success, result
end

local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local function getHumanoid()
    local char = getCharacter()
    return char:FindFirstChildOfClass("Humanoid")
end

local function getHRP()
    local char = getCharacter()
    return char:FindFirstChild("HumanoidRootPart")
end

local function createNotification(title, text, duration)
    duration = duration or 3

    local notifGui = Instance.new("ScreenGui")
    notifGui.Name = "PPNotification_" .. tostring(math.random(1, 99999))
    notifGui.Parent = CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 80)
    frame.Position = UDim2.new(1, 20, 0.8, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    frame.BorderSizePixel = 0
    frame.Parent = notifGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 140, 0)
    stroke.Thickness = 2
    stroke.Parent = frame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 0, 25)
    titleLabel.Position = UDim2.new(0, 10, 0, 5)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = frame

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -20, 0, 40)
    textLabel.Position = UDim2.new(0, 10, 0, 30)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.Font = Enum.Font.Gotham
    textLabel.TextSize = 14
    textLabel.TextWrapped = true
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Parent = frame

    TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
        Position = UDim2.new(1, -340, 0.8, 0)
    }):Play()

    task.delay(duration, function()
        TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
            Position = UDim2.new(1, 20, 0.8, 0)
        }):Play()
        task.wait(0.5)
        notifGui:Destroy()
    end)
end

-- ═══════════════════════════════════════════════════════════════
--  ANTI-AFK
-- ═══════════════════════════════════════════════════════════════
local function setupAntiAFK()
    task.spawn(function()
        while Config.AntiAFK and State.isRunning do
            task.wait(60)
            if Config.AntiAFK then
                safeCall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                end)
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════
--  GUI CREATION
-- ═══════════════════════════════════════════════════════════════
local function createGUI()
    -- Remove old GUI
    local oldGui = CoreGui:FindFirstChild("PrisonPumpUltimate")
    if oldGui then oldGui:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "PrisonPumpUltimate"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = CoreGui

    -- Main Frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 460, 0, 560)
    mainFrame.Position = UDim2.new(0.5, -230, 0.5, -280)
    mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = gui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 16)
    mainCorner.Parent = mainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Color3.fromRGB(255, 130, 0)
    mainStroke.Thickness = 2
    mainStroke.Parent = mainFrame

    -- Title Bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 48)
    titleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 16)
    titleCorner.Parent = titleBar

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.6, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "🔥 PRISON PUMP ULTIMATE"
    titleLabel.TextColor3 = Color3.fromRGB(255, 150, 0)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleBar

    -- Close Button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 36, 0, 36)
    closeBtn.Position = UDim2.new(1, -42, 0, 6)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.Parent = titleBar

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 10)
    closeCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        State.isRunning = false
        for _, conn in pairs(State.connections) do
            if conn then pcall(function() conn:Disconnect() end) end
        end
        gui:Destroy()
    end)

    -- Minimize Button
    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 36, 0, 36)
    minBtn.Position = UDim2.new(1, -84, 0, 6)
    minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    minBtn.Text = "−"
    minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 20
    minBtn.Parent = titleBar

    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 10)
    minCorner.Parent = minBtn

    local isMinimized = false
    minBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, 460, 0, 48)}):Play()
            minBtn.Text = "+"
        else
            TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, 460, 0, 560)}):Play()
            minBtn.Text = "−"
        end
    end)

    -- Tab Frame
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(1, 0, 0, 42)
    tabFrame.Position = UDim2.new(0, 0, 0, 48)
    tabFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 30)
    tabFrame.BorderSizePixel = 0
    tabFrame.Parent = mainFrame

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = tabFrame

    -- Content Frame
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -20, 1, -100)
    contentFrame.Position = UDim2.new(0, 10, 0, 94)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainFrame

    -- ═══════════════════════════════════════════════════════════════
    --  HELPERS
    -- ═══════════════════════════════════════════════════════════════
    local tabs = {}
    local currentTab = nil

    local function createTab(name, icon)
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(0, 95, 1, -4)
        tabBtn.Position = UDim2.new(0, 0, 0, 2)
        tabBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 45)
        tabBtn.Text = icon .. " " .. name
        tabBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.TextSize = 11
        tabBtn.Parent = tabFrame

        local tabCorner = Instance.new("UICorner")
        tabCorner.CornerRadius = UDim.new(0, 8)
        tabCorner.Parent = tabBtn

        local tabContent = Instance.new("ScrollingFrame")
        tabContent.Name = name .. "Content"
        tabContent.Size = UDim2.new(1, 0, 1, 0)
        tabContent.BackgroundTransparency = 1
        tabContent.ScrollBarThickness = 4
        tabContent.ScrollBarImageColor3 = Color3.fromRGB(255, 130, 0)
        tabContent.Visible = false
        tabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
        tabContent.Parent = contentFrame

        local contentLayout = Instance.new("UIListLayout")
        contentLayout.Padding = UDim.new(0, 8)
        contentLayout.Parent = tabContent

        contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            tabContent.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 20)
        end)

        tabBtn.MouseButton1Click:Connect(function()
            if currentTab then
                currentTab.content.Visible = false
                currentTab.button.BackgroundColor3 = Color3.fromRGB(28, 28, 45)
                currentTab.button.TextColor3 = Color3.fromRGB(160, 160, 180)
            end
            tabContent.Visible = true
            tabBtn.BackgroundColor3 = Color3.fromRGB(255, 130, 0)
            tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            currentTab = {content = tabContent, button = tabBtn}
        end)

        table.insert(tabs, {button = tabBtn, content = tabContent})
        return tabContent
    end

    local function createToggle(parent, text, configKey, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -8, 0, 48)
        frame.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
        frame.BorderSizePixel = 0
        frame.Parent = parent

        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 10)
        frameCorner.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.55, 0, 1, 0)
        label.Position = UDim2.new(0, 12, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 56, 0, 28)
        toggleBtn.Position = UDim2.new(1, -68, 0.5, -14)
        toggleBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
        toggleBtn.Text = ""
        toggleBtn.Parent = frame

        local toggleCorner = Instance.new("UICorner")
        toggleCorner.CornerRadius = UDim.new(0, 14)
        toggleCorner.Parent = toggleBtn

        local circle = Instance.new("Frame")
        circle.Size = UDim2.new(0, 22, 0, 22)
        circle.Position = UDim2.new(0, 3, 0.5, -11)
        circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        circle.BorderSizePixel = 0
        circle.Parent = toggleBtn

        local circleCorner = Instance.new("UICorner")
        circleCorner.CornerRadius = UDim.new(1, 0)
        circleCorner.Parent = circle

        local statusLabel = Instance.new("TextLabel")
        statusLabel.Size = UDim2.new(0, 30, 0, 20)
        statusLabel.Position = UDim2.new(1, -38, 0.5, -10)
        statusLabel.BackgroundTransparency = 1
        statusLabel.Text = "OFF"
        statusLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
        statusLabel.Font = Enum.Font.GothamBold
        statusLabel.TextSize = 10
        statusLabel.Parent = frame

        local isOn = Config[configKey] or false

        local function updateToggle()
            if isOn then
                toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
                statusLabel.Text = "ON"
                statusLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
                TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 31, 0.5, -11)}):Play()
            else
                toggleBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
                statusLabel.Text = "OFF"
                statusLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
                TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 3, 0.5, -11)}):Play()
            end
            Config[configKey] = isOn
            if callback then safeCall(callback, isOn) end
        end

        toggleBtn.MouseButton1Click:Connect(function()
            isOn = not isOn
            updateToggle()
        end)

        if isOn then updateToggle() end
        return frame
    end

    local function createSlider(parent, text, min, max, default, configKey, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -8, 0, 65)
        frame.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
        frame.BorderSizePixel = 0
        frame.Parent = parent

        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 10)
        frameCorner.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 22)
        label.Position = UDim2.new(0, 12, 0, 4)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0.4, -16, 0, 22)
        valueLabel.Position = UDim2.new(0.6, 8, 0, 4)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = tostring(default)
        valueLabel.TextColor3 = Color3.fromRGB(255, 150, 0)
        valueLabel.Font = Enum.Font.GothamBold
        valueLabel.TextSize = 14
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.Parent = frame

        local sliderBg = Instance.new("Frame")
        sliderBg.Size = UDim2.new(1, -24, 0, 8)
        sliderBg.Position = UDim2.new(0, 12, 0, 38)
        sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        sliderBg.BorderSizePixel = 0
        sliderBg.Parent = frame

        local sliderBgCorner = Instance.new("UICorner")
        sliderBgCorner.CornerRadius = UDim.new(0, 4)
        sliderBgCorner.Parent = sliderBg

        local sliderFill = Instance.new("Frame")
        sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        sliderFill.BackgroundColor3 = Color3.fromRGB(255, 130, 0)
        sliderFill.BorderSizePixel = 0
        sliderFill.Parent = sliderBg

        local sliderFillCorner = Instance.new("UICorner")
        sliderFillCorner.CornerRadius = UDim.new(0, 4)
        sliderFillCorner.Parent = sliderFill

        local sliderBtn = Instance.new("TextButton")
        sliderBtn.Size = UDim2.new(0, 18, 0, 18)
        sliderBtn.Position = UDim2.new((default - min) / (max - min), -9, 0.5, -9)
        sliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        sliderBtn.Text = ""
        sliderBtn.Parent = sliderBg

        local sliderBtnCorner = Instance.new("UICorner")
        sliderBtnCorner.CornerRadius = UDim.new(1, 0)
        sliderBtnCorner.Parent = sliderBtn

        local dragging = false

        local function updateSlider(input)
            local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (pos * (max - min)))
            sliderFill.Size = UDim2.new(pos, 0, 1, 0)
            sliderBtn.Position = UDim2.new(pos, -9, 0.5, -9)
            valueLabel.Text = tostring(value)
            Config[configKey] = value
            if callback then safeCall(callback, value) end
        end

        sliderBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
            end
        end)

        sliderBg.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateSlider(input)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                updateSlider(input)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        return frame
    end

    local function createDropdown(parent, text, options, configKey, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -8, 0, 58)
        frame.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
        frame.BorderSizePixel = 0
        frame.Parent = parent

        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 10)
        frameCorner.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.45, 0, 0, 22)
        label.Position = UDim2.new(0, 12, 0, 4)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local dropBtn = Instance.new("TextButton")
        dropBtn.Size = UDim2.new(0.5, -10, 0, 32)
        dropBtn.Position = UDim2.new(0.5, 0, 0, 12)
        dropBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
        dropBtn.Text = Config[configKey] or options[1]
        dropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        dropBtn.Font = Enum.Font.GothamSemibold
        dropBtn.TextSize = 12
        dropBtn.Parent = frame

        local dropCorner = Instance.new("UICorner")
        dropCorner.CornerRadius = UDim.new(0, 8)
        dropCorner.Parent = dropBtn

        local arrow = Instance.new("TextLabel")
        arrow.Size = UDim2.new(0, 25, 1, 0)
        arrow.Position = UDim2.new(1, -30, 0, 0)
        arrow.BackgroundTransparency = 1
        arrow.Text = "▼"
        arrow.TextColor3 = Color3.fromRGB(255, 150, 0)
        arrow.Font = Enum.Font.GothamBold
        arrow.TextSize = 12
        arrow.Parent = dropBtn

        local dropFrame = Instance.new("Frame")
        dropFrame.Size = UDim2.new(1, 0, 0, math.min(#options * 30, 150))
        dropFrame.Position = UDim2.new(0, 0, 1, 4)
        dropFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 48)
        dropFrame.BorderSizePixel = 0
        dropFrame.Visible = false
        dropFrame.ZIndex = 10
        dropFrame.Parent = dropBtn

        local dropFrameCorner = Instance.new("UICorner")
        dropFrameCorner.CornerRadius = UDim.new(0, 8)
        dropFrameCorner.Parent = dropFrame

        local dropScroll = Instance.new("ScrollingFrame")
        dropScroll.Size = UDim2.new(1, 0, 1, 0)
        dropScroll.BackgroundTransparency = 1
        dropScroll.ScrollBarThickness = 3
        dropScroll.CanvasSize = UDim2.new(0, 0, 0, #options * 30)
        dropScroll.Parent = dropFrame

        for i, option in ipairs(options) do
            local optionBtn = Instance.new("TextButton")
            optionBtn.Size = UDim2.new(1, 0, 0, 30)
            optionBtn.Position = UDim2.new(0, 0, 0, (i-1) * 30)
            optionBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 48)
            optionBtn.Text = option
            optionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            optionBtn.Font = Enum.Font.Gotham
            optionBtn.TextSize = 12
            optionBtn.ZIndex = 11
            optionBtn.Parent = dropScroll

            optionBtn.MouseEnter:Connect(function()
                optionBtn.BackgroundColor3 = Color3.fromRGB(255, 130, 0)
            end)
            optionBtn.MouseLeave:Connect(function()
                optionBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 48)
            end)

            optionBtn.MouseButton1Click:Connect(function()
                Config[configKey] = option
                dropBtn.Text = option
                dropFrame.Visible = false
                arrow.Text = "▼"
                if callback then safeCall(callback, option) end
            end)
        end

        dropBtn.MouseButton1Click:Connect(function()
            dropFrame.Visible = not dropFrame.Visible
            arrow.Text = dropFrame.Visible and "▲" or "▼"
        end)

        return frame
    end

    local function createButton(parent, text, color, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -8, 0, 42)
        btn.BackgroundColor3 = color or Color3.fromRGB(255, 130, 0)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.Parent = parent

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 10)
        btnCorner.Parent = btn

        btn.MouseButton1Click:Connect(function()
            safeCall(callback)
        end)

        return btn
    end

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 1: AUTO
    -- ═══════════════════════════════════════════════════════════════
    local autoTab = createTab("Auto", "⚡")

    createToggle(autoTab, "Auto Train", "AutoTrain")
    createToggle(autoTab, "Auto Farm Cash", "AutoFarm")
    createToggle(autoTab, "Auto Prestige", "AutoPrestige")
    createToggle(autoTab, "Auto Food/Makan", "AutoFood")
    createToggle(autoTab, "Auto Click", "AutoClick")

    createDropdown(autoTab, "Training:", {"Pushups", "Situps", "Pullups", "Dumbbells", "Bench Press"}, "SelectedTraining")
    createDropdown(autoTab, "Food:", {"Apple", "Banana", "Bread", "Steak", "Energy Drink"}, "SelectedFood")
    createSlider(autoTab, "Train Interval", 0.05, 2, 0.1, "TrainInterval")
    createSlider(autoTab, "Click Interval", 0.01, 1, 0.05, "ClickInterval")

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 2: PLAYER
    -- ═══════════════════════════════════════════════════════════════
    local playerTab = createTab("Player", "👤")

    createToggle(playerTab, "Infinite Stamina", "InfiniteStamina", function(isOn)
        local hum = getHumanoid()
        if hum and isOn then State.originalWalkSpeed = hum.WalkSpeed end
    end)

    createToggle(playerTab, "Speed Hack", "SpeedHack", function(isOn)
        local hum = getHumanoid()
        if hum then
            if isOn then hum.WalkSpeed = Config.WalkSpeed
            else hum.WalkSpeed = State.originalWalkSpeed end
        end
    end)

    createToggle(playerTab, "NoClip", "NoClip")
    createToggle(playerTab, "Full Bright", "FullBright", function(isOn)
        if isOn then
            Lighting.Brightness = 10
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        else
            Lighting.Brightness = 2
            Lighting.GlobalShadows = true
            Lighting.Ambient = Color3.fromRGB(127, 127, 127)
            Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        end
    end)

    createSlider(playerTab, "Walk Speed", 16, 200, 50, "WalkSpeed", function(value)
        if Config.SpeedHack then local hum = getHumanoid() if hum then hum.WalkSpeed = value end end
    end)

    createSlider(playerTab, "Jump Power", 50, 200, 100, "JumpPower", function(value)
        local hum = getHumanoid() if hum then hum.JumpPower = value end
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 3: TELEPORT
    -- ═══════════════════════════════════════════════════════════════
    local tpTab = createTab("Teleport", "📍")

    local locations = {
        ["Spawn"] = Vector3.new(0, 10, 0),
        ["Gym"] = Vector3.new(50, 10, 50),
        ["Canteen"] = Vector3.new(-50, 10, 30),
        ["Yard"] = Vector3.new(100, 10, -50),
        ["Shop"] = Vector3.new(-100, 10, -30),
        ["Boss Area"] = Vector3.new(200, 10, 200),
        ["Secret Room"] = Vector3.new(0, 50, 0),
        ["Roof"] = Vector3.new(0, 100, 0)
    }

    createDropdown(tpTab, "Location:", {"Spawn", "Gym", "Canteen", "Yard", "Shop", "Boss Area", "Secret Room", "Roof"}, "SelectedTeleport")

    createButton(tpTab, "Teleport to Location", Color3.fromRGB(0, 140, 255), function()
        local loc = locations[Config.SelectedTeleport]
        if loc then
            local hrp = getHRP()
            if hrp then
                hrp.CFrame = CFrame.new(loc)
                createNotification("Teleport", "Teleported ke " .. Config.SelectedTeleport, 2)
            end
        end
    end)

    createButton(tpTab, "Teleport to Random Player", Color3.fromRGB(140, 0, 255), function()
        local allPlayers = Players:GetPlayers()
        if #allPlayers > 1 then
            local randomPlayer = allPlayers[math.random(1, #allPlayers)]
            if randomPlayer ~= player and randomPlayer.Character then
                local targetHRP = randomPlayer.Character:FindFirstChild("HumanoidRootPart")
                if targetHRP then
                    local hrp = getHRP()
                    if hrp then
                        hrp.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 5)
                        createNotification("Teleport", "Teleported ke " .. randomPlayer.Name, 2)
                    end
                end
            end
        end
    end)

    createButton(tpTab, "Save Position", Color3.fromRGB(0, 180, 100), function()
        local hrp = getHRP()
        if hrp then
            State.savedPosition = hrp.Position
            createNotification("Position", "Posisi tersimpan!", 2)
        end
    end)

    createButton(tpTab, "Load Position", Color3.fromRGB(180, 100, 0), function()
        if State.savedPosition then
            local hrp = getHRP()
            if hrp then
                hrp.CFrame = CFrame.new(State.savedPosition)
                createNotification("Position", "Kembali ke posisi tersimpan!", 2)
            end
        else
            createNotification("Error", "Belum ada posisi tersimpan!", 2)
        end
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 4: ESP
    -- ═══════════════════════════════════════════════════════════════
    local espTab = createTab("ESP", "👁️")

    createToggle(espTab, "Player ESP", "ESP", function(isOn)
        if not isOn then
            for _, obj in pairs(State.espObjects) do
                if obj then pcall(function() obj:Destroy() end) end
            end
            State.espObjects = {}
        end
    end)

    createToggle(espTab, "Show Names", "ESPNames")
    createToggle(espTab, "Show Distance", "ESPDistance")
    createToggle(espTab, "Show Health", "ESPHealth")
    createToggle(espTab, "Show Boxes", "ESPBoxes")
    createToggle(espTab, "Show Tracers", "ESPTracers")

    createButton(espTab, "Clear All ESP", Color3.fromRGB(200, 50, 50), function()
        for _, obj in pairs(State.espObjects) do
            if obj then pcall(function() obj:Destroy() end) end
        end
        State.espObjects = {}
        createNotification("ESP", "Semua ESP dihapus!", 2)
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 5: STATS
    -- ═══════════════════════════════════════════════════════════════
    local statsTab = createTab("Stats", "📊")

    local statsFrame = Instance.new("Frame")
    statsFrame.Size = UDim2.new(1, -8, 0, 210)
    statsFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
    statsFrame.Parent = statsTab

    local statsCorner = Instance.new("UICorner")
    statsCorner.CornerRadius = UDim.new(0, 10)
    statsCorner.Parent = statsFrame

    local labels = {}
    local statsData = {
        {name = "💪 Strength", key = "strength", color = Color3.fromRGB(255, 165, 0)},
        {name = "💰 Cash", key = "cash", color = Color3.fromRGB(0, 255, 100)},
        {name = "⭐ Prestige", key = "prestige", color = Color3.fromRGB(255, 215, 0)},
        {name = "❤️ Health", key = "health", color = Color3.fromRGB(255, 100, 100)},
        {name = "🎮 FPS", key = "fps", color = Color3.fromRGB(100, 200, 255)}
    }

    for i, stat in ipairs(statsData) do
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 30)
        label.Position = UDim2.new(0, 10, 0, (i-1) * 35 + 10)
        label.BackgroundTransparency = 1
        label.Text = stat.name .. ": Loading..."
        label.TextColor3 = stat.color
        label.Font = Enum.Font.GothamBold
        label.TextSize = 15
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = statsFrame
        labels[stat.key] = label
    end

    -- Update stats loop
    task.spawn(function()
        local lastTime = tick()
        local frameCount = 0

        while State.isRunning do
            task.wait(0.5)

            safeCall(function()
                frameCount = frameCount + 1
                local currentTime = tick()
                if currentTime - lastTime >= 1 then
                    labels.fps.Text = "🎮 FPS: " .. tostring(frameCount)
                    frameCount = 0
                    lastTime = currentTime
                end

                local leaderstats = player:FindFirstChild("leaderstats")
                if leaderstats then
                    local strength = leaderstats:FindFirstChild("Strength") or leaderstats:FindFirstChild("Power")
                    local cash = leaderstats:FindFirstChild("Cash") or leaderstats:FindFirstChild("Money")
                    local prestige = leaderstats:FindFirstChild("Prestige") or leaderstats:FindFirstChild("Rank")

                    if strength then
                        labels.strength.Text = "💪 Strength: " .. tostring(strength.Value)
                        State.stats.strength = strength.Value
                    end
                    if cash then
                        labels.cash.Text = "💰 Cash: " .. tostring(cash.Value)
                        State.stats.cash = cash.Value
                    end
                    if prestige then
                        labels.prestige.Text = "⭐ Prestige: " .. tostring(prestige.Value)
                        State.stats.prestige = prestige.Value
                    end
                end

                local char = getCharacter()
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        labels.health.Text = "❤️ Health: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                    end
                end
            end)
        end
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  TAB 6: MISC
    -- ═══════════════════════════════════════════════════════════════
    local miscTab = createTab("Misc", "⚙️")

    createToggle(miscTab, "Anti-AFK", "AntiAFK")

    createButton(miscTab, "Redeem All Codes", Color3.fromRGB(0, 180, 100), function()
        local codes = {
            "200KBOOM", "150KPumps", "summervibes", "pumpupthejam", "eat2win",
            "BigGains92", "100Klikes", "cellbloxz", "OPpotions99", "crazykano",
            "50KLikes", "iloveprison", "theoldman", "luckyducky", "luckyluke1",
            "musclemania", "inmate001", "shankster", "Pumptime", "Release"
        }

        for _, code in ipairs(codes) do
            safeCall(function()
                local remote = ReplicatedStorage:FindFirstChild("RedeemCode") or 
                              ReplicatedStorage:FindFirstChild("CodeEvent") or
                              ReplicatedStorage:FindFirstChild("Code")
                if remote then
                    remote:FireServer(code)
                end
            end)
            task.wait(0.3)
        end
        createNotification("Codes", "Semua kode dicoba!", 3)
    end)

    createButton(miscTab, "Rejoin Server", Color3.fromRGB(200, 100, 0), function()
        safeCall(function()
            TeleportService:Teleport(game.PlaceId, player)
        end)
    end)

    createButton(miscTab, "Server Hop", Color3.fromRGB(150, 0, 200), function()
        safeCall(function()
            local servers = HttpService:JSONDecode(game:HttpGet(
                "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            ))
            for _, server in ipairs(servers.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, player)
                    break
                end
            end
        end)
    end)

    createButton(miscTab, "Destroy GUI", Color3.fromRGB(200, 50, 50), function()
        State.isRunning = false
        for _, conn in pairs(State.connections) do
            if conn then pcall(function() conn:Disconnect() end) end
        end
        gui:Destroy()
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  AUTO LOOPS
    -- ═══════════════════════════════════════════════════════════════

    -- Auto Train
    task.spawn(function()
        while State.isRunning do
            if Config.AutoTrain then
                safeCall(function()
                    local char = getCharacter()
                    local searchTerms = {
                        Pushups = {"Pushup", "Push up", "Push-up", "Push"},
                        Situps = {"Situp", "Sit up", "Sit-up", "Sit"},
                        Pullups = {"Pullup", "Pull up", "Pull-up", "Pull", "Bar"},
                        Dumbbells = {"Dumbbell", "Dumb bell", "Weight", "Dumb"},
                        ["Bench Press"] = {"Bench", "Press"}
                    }

                    local terms = searchTerms[Config.SelectedTraining] or searchTerms["Pushups"]

                    -- Method 1: ProximityPrompt & ClickDetector
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
                            local parentName = obj.Parent and string.lower(obj.Parent.Name) or ""
                            for _, term in ipairs(terms) do
                                if string.find(parentName, string.lower(term)) then
                                    if obj:IsA("ProximityPrompt") then
                                        fireproximityprompt(obj)
                                    else
                                        fireclickdetector(obj)
                                    end
                                    break
                                end
                            end
                        end
                    end

                    -- Method 2: Remote Events
                    local trainRemote = ReplicatedStorage:FindFirstChild("Train") or 
                                       ReplicatedStorage:FindFirstChild("Workout") or
                                       ReplicatedStorage:FindFirstChild("Exercise") or
                                       ReplicatedStorage:FindFirstChild("Training")
                    if trainRemote then
                        trainRemote:FireServer(Config.SelectedTraining)
                    end

                    -- Method 3: TouchInterest (for touch-based training)
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("TouchInterest") then
                            local parentName = obj.Parent and string.lower(obj.Parent.Name) or ""
                            for _, term in ipairs(terms) do
                                if string.find(parentName, string.lower(term)) then
                                    firetouchinterest(getHRP(), obj.Parent, 0)
                                    task.wait(0.05)
                                    firetouchinterest(getHRP(), obj.Parent, 1)
                                    break
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(Config.TrainInterval)
        end
    end)

    -- Auto Farm
    task.spawn(function()
        while State.isRunning do
            if Config.AutoFarm then
                safeCall(function()
                    -- Method 1: Remote
                    local farmRemote = ReplicatedStorage:FindFirstChild("Farm") or
                                      ReplicatedStorage:FindFirstChild("CollectCash") or
                                      ReplicatedStorage:FindFirstChild("EarnMoney") or
                                      ReplicatedStorage:FindFirstChild("Collect")
                    if farmRemote then
                        farmRemote:FireServer()
                    end

                    -- Method 2: Click cash items
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("ClickDetector") then
                            local name = string.lower(obj.Parent.Name)
                            if string.find(name, "cash") or string.find(name, "money") or string.find(name, "coin") or string.find(name, "bill") then
                                fireclickdetector(obj)
                            end
                        end
                    end

                    -- Method 3: Touch cash
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("TouchInterest") then
                            local name = string.lower(obj.Parent.Name)
                            if string.find(name, "cash") or string.find(name, "money") or string.find(name, "coin") then
                                firetouchinterest(getHRP(), obj.Parent, 0)
                                task.wait(0.05)
                                firetouchinterest(getHRP(), obj.Parent, 1)
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)

    -- Auto Prestige
    task.spawn(function()
        while State.isRunning do
            if Config.AutoPrestige then
                safeCall(function()
                    local prestigeRemote = ReplicatedStorage:FindFirstChild("Prestige") or
                                          ReplicatedStorage:FindFirstChild("Rebirth") or
                                          ReplicatedStorage:FindFirstChild("Reset") or
                                          ReplicatedStorage:FindFirstChild("RankUp")
                    if prestigeRemote then
                        prestigeRemote:FireServer()
                        createNotification("Prestige", "Prestige berhasil!", 2)
                    end
                end)
            end
            task.wait(5)
        end
    end)

    -- Auto Food
    task.spawn(function()
        while State.isRunning do
            if Config.AutoFood then
                safeCall(function()
                    local char = getCharacter()
                    local hum = char:FindFirstChildOfClass("Humanoid")

                    if hum and hum.Health < hum.MaxHealth * 0.7 then
                        local foodItems = {
                            Apple = {"Apple", "Fruit"},
                            Banana = {"Banana"},
                            Bread = {"Bread", "Loaf"},
                            Steak = {"Steak", "Meat", "Beef"},
                            ["Energy Drink"] = {"Energy", "Drink", "Potion", "Soda"}
                        }

                        local terms = foodItems[Config.SelectedFood] or foodItems["Apple"]

                        -- Method 1: ProximityPrompt & ClickDetector
                        for _, obj in pairs(Workspace:GetDescendants()) do
                            if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
                                local name = string.lower(obj.Parent.Name)
                                for _, term in ipairs(terms) do
                                    if string.find(name, string.lower(term)) then
                                        if obj:IsA("ProximityPrompt") then
                                            fireproximityprompt(obj)
                                        else
                                            fireclickdetector(obj)
                                        end
                                        break
                                    end
                                end
                            end
                        end

                        -- Method 2: Remote
                        local eatRemote = ReplicatedStorage:FindFirstChild("Eat") or
                                         ReplicatedStorage:FindFirstChild("Consume") or
                                         ReplicatedStorage:FindFirstChild("Heal") or
                                         ReplicatedStorage:FindFirstChild("Food")
                        if eatRemote then
                            eatRemote:FireServer(Config.SelectedFood)
                        end

                        -- Method 3: Touch
                        for _, obj in pairs(Workspace:GetDescendants()) do
                            if obj:IsA("TouchInterest") then
                                local name = string.lower(obj.Parent.Name)
                                for _, term in ipairs(terms) do
                                    if string.find(name, string.lower(term)) then
                                        firetouchinterest(getHRP(), obj.Parent, 0)
                                        task.wait(0.05)
                                        firetouchinterest(getHRP(), obj.Parent, 1)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(2)
        end
    end)

    -- Auto Click
    task.spawn(function()
        while State.isRunning do
            if Config.AutoClick then
                safeCall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
            end
            task.wait(Config.ClickInterval)
        end
    end)

    -- Infinite Stamina
    task.spawn(function()
        while State.isRunning do
            if Config.InfiniteStamina then
                safeCall(function()
                    local char = getCharacter()
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local stamina = char:FindFirstChild("Stamina") or char:FindFirstChild("Energy")
                        if stamina and stamina:IsA("NumberValue") then
                            stamina.Value = 100
                        end
                    end
                end)
            end
            task.wait(0.5)
        end
    end)

    -- NoClip
    task.spawn(function()
        while State.isRunning do
            if Config.NoClip then
                safeCall(function()
                    local char = getCharacter()
                    for _, part in pairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end)
            end
            task.wait(0.1)
        end
    end)

    -- ESP
    task.spawn(function()
        while State.isRunning do
            if Config.ESP then
                safeCall(function()
                    -- Clear old
                    for _, obj in pairs(State.espObjects) do
                        if obj then pcall(function() obj:Destroy() end) end
                    end
                    State.espObjects = {}

                    for _, targetPlayer in pairs(Players:GetPlayers()) do
                        if targetPlayer ~= player and targetPlayer.Character then
                            local targetChar = targetPlayer.Character
                            local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
                            local targetHum = targetChar:FindFirstChildOfClass("Humanoid")

                            if targetHRP and targetHum then
                                -- Billboard
                                local billboard = Instance.new("BillboardGui")
                                billboard.Name = "ESP_" .. targetPlayer.Name
                                billboard.AlwaysOnTop = true
                                billboard.Size = UDim2.new(0, 200, 0, 50)
                                billboard.StudsOffset = Vector3.new(0, 3, 0)
                                billboard.Adornee = targetHRP
                                billboard.Parent = CoreGui

                                local espText = Instance.new("TextLabel")
                                espText.Size = UDim2.new(1, 0, 1, 0)
                                espText.BackgroundTransparency = 1
                                espText.TextColor3 = Color3.fromRGB(255, 50, 50)
                                espText.Font = Enum.Font.GothamBold
                                espText.TextSize = 14
                                espText.TextStrokeTransparency = 0.5
                                espText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

                                local info = ""
                                if Config.ESPNames then info = targetPlayer.Name end
                                if Config.ESPHealth then
                                    info = info .. " [" .. math.floor(targetHum.Health) .. "/" .. math.floor(targetHum.MaxHealth) .. "]"
                                end
                                if Config.ESPDistance then
                                    local hrp = getHRP()
                                    if hrp then
                                        local dist = math.floor((hrp.Position - targetHRP.Position).Magnitude)
                                        info = info .. " (" .. dist .. "m)"
                                    end
                                end

                                espText.Text = info
                                espText.Parent = billboard
                                table.insert(State.espObjects, billboard)

                                -- Box
                                if Config.ESPBoxes then
                                    local box = Instance.new("BoxHandleAdornment")
                                    box.Name = "ESPBox_" .. targetPlayer.Name
                                    box.Size = targetChar:GetExtentsSize()
                                    box.Color3 = Color3.fromRGB(255, 50, 50)
                                    box.Transparency = 0.7
                                    box.ZIndex = 10
                                    box.AlwaysOnTop = true
                                    box.Adornee = targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("UpperTorso") or targetHRP
                                    box.Parent = CoreGui
                                    table.insert(State.espObjects, box)
                                end

                                -- Tracer
                                if Config.ESPTracers then
                                    local hrp = getHRP()
                                    if hrp then
                                        local tracer = Instance.new("Beam")
                                        tracer.Name = "ESPTracer_" .. targetPlayer.Name
                                        tracer.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
                                        tracer.Width0 = 0.1
                                        tracer.Width1 = 0.1
                                        tracer.FaceCamera = true

                                        local a0 = Instance.new("Attachment")
                                        a0.Position = Vector3.new(0, 0, 0)
                                        a0.Parent = hrp

                                        local a1 = Instance.new("Attachment")
                                        a1.Position = Vector3.new(0, 0, 0)
                                        a1.Parent = targetHRP

                                        tracer.Attachment0 = a0
                                        tracer.Attachment1 = a1
                                        tracer.Parent = CoreGui
                                        table.insert(State.espObjects, tracer)
                                    end
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)

    -- ═══════════════════════════════════════════════════════════════
    --  KEYBINDS
    -- ═══════════════════════════════════════════════════════════════
    local keybindConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            mainFrame.Visible = not mainFrame.Visible
        elseif input.KeyCode == Enum.KeyCode.N then
            Config.NoClip = not Config.NoClip
            createNotification("NoClip", Config.NoClip and "NoClip ON" or "NoClip OFF", 2)
        elseif input.KeyCode == Enum.KeyCode.T then
            local loc = locations[Config.SelectedTeleport]
            if loc then
                local hrp = getHRP()
                if hrp then
                    hrp.CFrame = CFrame.new(loc)
                    createNotification("Quick TP", "Teleported!", 1)
                end
            end
        end
    end)
    table.insert(State.connections, keybindConn)

    -- Character reset handler
    local charConn = player.CharacterAdded:Connect(function(newChar)
        character = newChar
        humanoid = newChar:WaitForChild("Humanoid")
        humanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
        if Config.SpeedHack then humanoid.WalkSpeed = Config.WalkSpeed end
        if Config.InfiniteStamina then State.originalWalkSpeed = humanoid.WalkSpeed end
    end)
    table.insert(State.connections, charConn)

    -- Select first tab
    if tabs[1] then
        tabs[1].button.BackgroundColor3 = Color3.fromRGB(255, 130, 0)
        tabs[1].button.TextColor3 = Color3.fromRGB(255, 255, 255)
        tabs[1].content.Visible = true
        currentTab = {content = tabs[1].content, button = tabs[1].button}
    end

    -- Intro animation
    mainFrame.Size = UDim2.new(0, 0, 0, 0)
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 460, 0, 560),
        Position = UDim2.new(0.5, -230, 0.5, -280)
    }):Play()

    createNotification("Prison Pump Ultimate", "GUI loaded! Tekan RightShift untuk toggle", 4)

    return gui
end

-- ═══════════════════════════════════════════════════════════════
--  INIT
-- ═══════════════════════════════════════════════════════════════
local function init()
    local oldGui = CoreGui:FindFirstChild("PrisonPumpUltimate")
    if oldGui then oldGui:Destroy() end
    setupAntiAFK()
    createGUI()
    print("[Prison Pump Ultimate] Loaded!")
end

init()
