-- PynyxDLC V16 | Full Rework: Anchored ESP + Centered FOV + WallCheck Aimbot + Draggable UI
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Brand = "PynyxDLC",
    Version = "V16",
    EspInterval = 0.01,
    ESP = {
        Master = true,
        Players = true,
        NPCs = true,
        Boxes = true,
        CornerBoxes = false,
        Tracers = true,
        Names = true,
        HealthText = true,
        Skeletons = true,
        MaxDistance = 450,
    },
    Aimbot = {
        Enabled = true,
        Players = true,
        NPCs = true,
        WallCheck = true,
        TargetBone = "Head", -- "Head" or "HumanoidRootPart"
        Priority = "FOV",    -- "FOV" or "Distance"
        FOV = 115,
        ShowFOV = true,
        Smoothness = 0.22,
        MaxDistance = 350,
    },
}

local State = {
    MenuOpen = false,
    FpsAccum = 0,
    FpsFrames = 0,
    FpsValue = 60,
    EspAccum = 0,
    Visuals = {},
    Connections = {},
}

local function track(conn)
    table.insert(State.Connections, conn)
    return conn
end

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local oldGui = CoreGui:FindFirstChild("PynyxDLC_Gui")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PynyxDLC_Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Top-Left Clickable Watermark
local HudButton = Instance.new("TextButton")
HudButton.Name = "WatermarkHUD"
HudButton.Size = UDim2.fromOffset(218, 28)
HudButton.Position = UDim2.fromOffset(8, 6)
HudButton.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
HudButton.BackgroundTransparency = 0.12
HudButton.BorderSizePixel = 0
HudButton.AutoButtonColor = false
HudButton.Text = ""
HudButton.Parent = ScreenGui

Instance.new("UICorner", HudButton).CornerRadius = UDim.new(0, 6)
local hudStroke = Instance.new("UIStroke", HudButton)
hudStroke.Color = Color3.fromRGB(245, 245, 245)
hudStroke.Thickness = 1
hudStroke.Transparency = 0.25

local HudLabel = Instance.new("TextLabel")
HudLabel.Size = UDim2.new(1, -12, 1, 0)
HudLabel.Position = UDim2.fromOffset(6, 0)
HudLabel.BackgroundTransparency = 1
HudLabel.Font = Enum.Font.Code
HudLabel.TextSize = 11
HudLabel.TextXAlignment = Enum.TextXAlignment.Left
HudLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
HudLabel.Text = "60 FPS | PynyxDLC | 00:00:00"
HudLabel.Parent = HudButton

-- Main Draggable Monochrome Menu
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.AnchorPoint = Vector2.new(0, 0)
MenuFrame.Size = UDim2.fromOffset(340, 355)
MenuFrame.Position = UDim2.fromOffset(220, 70)
MenuFrame.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
MenuFrame.BackgroundTransparency = 1
MenuFrame.Visible = false
MenuFrame.BorderSizePixel = 0
MenuFrame.Parent = ScreenGui

local menuScale = Instance.new("UIScale", MenuFrame)
menuScale.Scale = 0.92
Instance.new("UICorner", MenuFrame).CornerRadius = UDim.new(0, 10)
local menuStroke = Instance.new("UIStroke", MenuFrame)
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Thickness = 1.2
menuStroke.Transparency = 0.18

-- Drag Handle Header
local Header = Instance.new("TextButton")
Header.Name = "DragHeader"
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Header.Text = ""
Header.AutoButtonColor = false
Header.BorderSizePixel = 0
Header.Parent = MenuFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.54, -12, 1, 0)
TitleLabel.Position = UDim2.fromOffset(12, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Text = Config.Brand .. " " .. Config.Version
TitleLabel.Parent = Header

local VisualsTabBtn = Instance.new("TextButton")
VisualsTabBtn.Size = UDim2.fromOffset(68, 24)
VisualsTabBtn.Position = UDim2.new(1, -148, 0.5, -12)
VisualsTabBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
VisualsTabBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
VisualsTabBtn.Font = Enum.Font.GothamBold
VisualsTabBtn.TextSize = 10
VisualsTabBtn.Text = "VISUALS"
VisualsTabBtn.BorderSizePixel = 0
VisualsTabBtn.Parent = Header
Instance.new("UICorner", VisualsTabBtn).CornerRadius = UDim.new(0, 5)

local AimbotTabBtn = Instance.new("TextButton")
AimbotTabBtn.Size = UDim2.fromOffset(68, 24)
AimbotTabBtn.Position = UDim2.new(1, -76, 0.5, -12)
AimbotTabBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
AimbotTabBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
AimbotTabBtn.Font = Enum.Font.GothamBold
AimbotTabBtn.TextSize = 10
AimbotTabBtn.Text = "AIMBOT"
AimbotTabBtn.BorderSizePixel = 0
AimbotTabBtn.Parent = Header
Instance.new("UICorner", AimbotTabBtn).CornerRadius = UDim.new(0, 5)

-- Dragging Logic
do
    local dragging = false
    local dragStart = Vector2.zero
    local startPos = UDim2.new()

    Header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
            startPos = MenuFrame.Position
        end
    end)

    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
            local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
            local maxX = math.max(0, vp.X - MenuFrame.AbsoluteSize.X)
            local maxY = math.max(0, vp.Y - MenuFrame.AbsoluteSize.Y)
            local newX = math.clamp(startPos.X.Offset + delta.X, 0, maxX)
            local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, maxY)
            MenuFrame.Position = UDim2.fromOffset(newX, newY)
        end
    end))

    track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local VisualsPage = Instance.new("ScrollingFrame")
VisualsPage.Size = UDim2.new(1, -20, 1, -56)
VisualsPage.Position = UDim2.fromOffset(10, 50)
VisualsPage.BackgroundTransparency = 1
VisualsPage.ScrollBarThickness = 3
VisualsPage.ScrollBarImageColor3 = Color3.fromRGB(220, 220, 220)
VisualsPage.CanvasSize = UDim2.fromOffset(0, 0)
VisualsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
VisualsPage.Parent = MenuFrame
local visLayout = Instance.new("UIListLayout", VisualsPage)
visLayout.Padding = UDim.new(0, 6)

local AimbotPage = Instance.new("ScrollingFrame")
AimbotPage.Size = UDim2.new(1, -20, 1, -56)
AimbotPage.Position = UDim2.fromOffset(10, 50)
AimbotPage.BackgroundTransparency = 1
AimbotPage.ScrollBarThickness = 3
AimbotPage.ScrollBarImageColor3 = Color3.fromRGB(220, 220, 220)
AimbotPage.CanvasSize = UDim2.fromOffset(0, 0)
AimbotPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
AimbotPage.Visible = false
AimbotPage.Parent = MenuFrame
local aimLayout = Instance.new("UIListLayout", AimbotPage)
aimLayout.Padding = UDim.new(0, 6)

local function switchTab(tabName)
    local isVis = (tabName == "VISUALS")
    VisualsPage.Visible = isVis
    AimbotPage.Visible = not isVis
    tween(VisualsTabBtn, TweenInfo.new(0.14), {
        BackgroundColor3 = isVis and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(28, 28, 28),
        TextColor3 = isVis and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(220, 220, 220),
    })
    tween(AimbotTabBtn, TweenInfo.new(0.14), {
        BackgroundColor3 = (not isVis) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(28, 28, 28),
        TextColor3 = (not isVis) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(220, 220, 220),
    })
end

VisualsTabBtn.MouseButton1Click:Connect(function() switchTab("VISUALS") end)
AimbotTabBtn.MouseButton1Click:Connect(function() switchTab("AIMBOT") end)

local function addToggle(parent, labelText, initialState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 28)
    btn.BackgroundColor3 = initialState and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(21, 21, 21)
    btn.TextColor3 = initialState and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(230, 230, 230)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Text = "  " .. labelText .. (initialState and "  [ON]" or "  [OFF]")
    btn.Parent = parent

    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = initialState and 0.15 or 0.75

    local active = initialState
    btn.MouseButton1Click:Connect(function()
        active = not active
        callback(active)
        btn.Text = "  " .. labelText .. (active and "  [ON]" or "  [OFF]")
        tween(btn, TweenInfo.new(0.14), {
            BackgroundColor3 = active and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(21, 21, 21),
            TextColor3 = active and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(230, 230, 230),
        })
        tween(stroke, TweenInfo.new(0.14), {
            Transparency = active and 0.15 or 0.75,
        })
    end)
end

local function addSlider(parent, labelText, minVal, maxVal, defaultVal, decimals, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -4, 0, 40)
    holder.BackgroundColor3 = Color3.fromRGB(19, 19, 19)
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", holder)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = 0.8

    local fmt = decimals and ("%." .. tostring(decimals) .. "f") or "%d"
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -12, 0, 18)
    label.Position = UDim2.fromOffset(8, 2)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color3.fromRGB(235, 235, 235)
    label.Text = string.format("%s: " .. fmt, labelText, defaultVal)
    label.Parent = holder

    local barBg = Instance.new("TextButton")
    barBg.Size = UDim2.new(1, -16, 0, 8)
    barBg.Position = UDim2.fromOffset(8, 24)
    barBg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    barBg.Text = ""
    barBg.AutoButtonColor = false
    barBg.BorderSizePixel = 0
    barBg.Parent = holder
    Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

    local ratio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(ratio, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
    fill.BorderSizePixel = 0
    fill.Parent = barBg
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function setFromX(xPos)
        local r = math.clamp((xPos - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
        fill.Size = UDim2.new(r, 0, 1, 0)
        local raw = minVal + (maxVal - minVal) * r
        local val = decimals and (math.floor(raw * (10 ^ decimals) + 0.5) / (10 ^ decimals)) or math.floor(raw + 0.5)
        label.Text = string.format("%s: " .. fmt, labelText, val)
        callback(val)
    end

    barBg.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(inp.Position.X)
        end
    end)

    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            setFromX(inp.Position.X)
        end
    end))

    track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local function addCycle(parent, labelText, options, currentVal, callback)
    local idx = 1
    for i, opt in ipairs(options) do
        if opt == currentVal then idx = i break end
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(21, 21, 21)
    btn.TextColor3 = Color3.fromRGB(235, 235, 235)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Text = string.format("  %s: < %s >", labelText, options[idx])
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = 0.72

    btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        local val = options[idx]
        btn.Text = string.format("  %s: < %s >", labelText, val)
        callback(val)
    end)
end

-- Visuals Controls
addToggle(VisualsPage, "Master ESP / WH", Config.ESP.Master, function(v) Config.ESP.Master = v end)
addToggle(VisualsPage, "Players ESP", Config.ESP.Players, function(v) Config.ESP.Players = v end)
addToggle(VisualsPage, "NPCs / Mobs ESP", Config.ESP.NPCs, function(v) Config.ESP.NPCs = v end)
addToggle(VisualsPage, "Full Boxes", Config.ESP.Boxes, function(v) Config.ESP.Boxes = v end)
addToggle(VisualsPage, "Tracers", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end)
addToggle(VisualsPage, "Name & Distance", Config.ESP.Names, function(v) Config.ESP.Names = v end)
addToggle(VisualsPage, "Health Tag", Config.ESP.HealthText, function(v) Config.ESP.HealthText = v end)
addToggle(VisualsPage, "Skeletons", Config.ESP.Skeletons, function(v) Config.ESP.Skeletons = v end)
addSlider(VisualsPage, "ESP Max Dist", 50, 1000, Config.ESP.MaxDistance, nil, function(v) Config.ESP.MaxDistance = v end)

-- Aimbot Controls
addToggle(AimbotPage, "Aimbot Enabled", Config.Aimbot.Enabled, function(v) Config.Aimbot.Enabled = v end)
addToggle(AimbotPage, "Wall Check (Raycast)", Config.Aimbot.WallCheck, function(v) Config.Aimbot.WallCheck = v end)
addToggle(AimbotPage, "Target Players", Config.Aimbot.Players, function(v) Config.Aimbot.Players = v end)
addToggle(AimbotPage, "Target NPCs", Config.Aimbot.NPCs, function(v) Config.Aimbot.NPCs = v end)
addToggle(AimbotPage, "Show FOV Circle", Config.Aimbot.ShowFOV, function(v) Config.Aimbot.ShowFOV = v end)
addCycle(AimbotPage, "Aim Bone", { "Head", "HumanoidRootPart" }, Config.Aimbot.TargetBone, function(v) Config.Aimbot.TargetBone = v end)
addCycle(AimbotPage, "Priority", { "FOV", "Distance" }, Config.Aimbot.Priority, function(v) Config.Aimbot.Priority = v end)
addSlider(AimbotPage, "FOV Radius", 25, 320, Config.Aimbot.FOV, nil, function(v) Config.Aimbot.FOV = v end)
addSlider(AimbotPage, "Smoothness", 0.05, 0.90, Config.Aimbot.Smoothness, 2, function(v) Config.Aimbot.Smoothness = v end)
addSlider(AimbotPage, "Max Distance", 50, 800, Config.Aimbot.MaxDistance, nil, function(v) Config.Aimbot.MaxDistance = v end)

local function setMenuVisible(open)
    State.MenuOpen = open
    local info = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    if open then
        MenuFrame.Visible = true
        MenuFrame.BackgroundTransparency = 1
        menuScale.Scale = 0.92
        tween(MenuFrame, info, { BackgroundTransparency = 0.06 })
        tween(menuScale, info, { Scale = 1 })
        tween(hudStroke, info, { Transparency = 0.05 })
    else
        local outT = tween(MenuFrame, info, { BackgroundTransparency = 1 })
        tween(menuScale, info, { Scale = 0.92 })
        tween(hudStroke, info, { Transparency = 0.25 })
        outT.Completed:Connect(function()
            if not State.MenuOpen then
                MenuFrame.Visible = false
            end
        end)
    end
end

HudButton.MouseButton1Click:Connect(function()
    setMenuVisible(not State.MenuOpen)
end)

-- Drawing API Setup (Centered FOV + ESP)
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"

local fovCircle = hasDrawing and Drawing.new("Circle") or nil
if fovCircle then
    fovCircle.Visible = false
    fovCircle.Thickness = 1.5
    fovCircle.NumSides = 72
    fovCircle.Filled = false
    fovCircle.Color = Color3.fromRGB(255, 255, 255)
    fovCircle.Transparency = 0.9
end

local BONE_PAIRS = {
    { "Head", "UpperTorso" },
    { "Head", "Torso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "UpperTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "UpperTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local function createEspEntry()
    if not hasDrawing then return nil end
    local e = {
        box = Drawing.new("Square"),
        tracer = Drawing.new("Line"),
        label = Drawing.new("Text"),
        bones = {},
    }
    e.box.Visible = false
    e.box.Thickness = 1.35
    e.box.Filled = false
    e.box.Color = Color3.fromRGB(255, 255, 255)
    e.box.Transparency = 0.95

    e.tracer.Visible = false
    e.tracer.Thickness = 1.15
    e.tracer.Color = Color3.fromRGB(220, 220, 220)
    e.tracer.Transparency = 0.8

    e.label.Visible = false
    e.label.Size = 12
    e.label.Center = true
    e.label.Outline = true
    e.label.Color = Color3.fromRGB(255, 255, 255)

    for _ = 1, #BONE_PAIRS do
        local line = Drawing.new("Line")
        line.Visible = false
        line.Thickness = 1.15
        line.Color = Color3.fromRGB(240, 240, 240)
        line.Transparency = 0.85
        table.insert(e.bones, line)
    end
    return e
end

local function hideEntry(e)
    if not e then return end
    e.box.Visible = false
    e.tracer.Visible = false
    e.label.Visible = false
    for _, b in ipairs(e.bones) do
        b.Visible = false
    end
end

local function removeEntry(inst)
    local e = State.Visuals[inst]
    if e then
        pcall(function() e.box:Remove() end)
        pcall(function() e.tracer:Remove() end)
        pcall(function() e.label:Remove() end)
        for _, b in ipairs(e.bones) do
            pcall(function() b:Remove() end)
        end
        State.Visuals[inst] = nil
    end
end

local function getCoreParts(model)
    local root = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart
    local head = model:FindFirstChild("Head")
    local hum = model:FindFirstChildOfClass("Humanoid")
    return root, head, hum
end

local function collectTargets(allowPlayers, allowNPCs)
    local list = {}
    if allowPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local root, _, hum = getCoreParts(p.Character)
                if root and hum and hum.Health > 0 then
                    table.insert(list, { model = p.Character, name = p.Name, isNpc = false, root = root, hum = hum })
                end
            end
        end
    end
    if allowNPCs then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
                local root, _, hum = getCoreParts(obj)
                if root and hum and hum.Health > 0 then
                    table.insert(list, { model = obj, name = obj.Name, isNpc = true, root = root, hum = hum })
                end
            end
        end
    end
    return list
end

local function isVisibleThroughWalls(cam, localChar, targetModel, targetPos)
    if not Config.Aimbot.WallCheck then
        return true
    end
    local origin = cam.CFrame.Position
    local dir = targetPos - origin
    if dir.Magnitude <= 0.01 then
        return true
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { cam }
    if localChar then table.insert(filter, localChar) end
    if targetModel then table.insert(filter, targetModel) end
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true

    local hit = workspace:Raycast(origin, dir, params)
    return hit == nil
end

local function stepAimbot(cam, vpCenter, localChar, localRoot)
    if not Config.Aimbot.Enabled or not localRoot then return end

    local candidates = collectTargets(Config.Aimbot.Players, Config.Aimbot.NPCs)
    local bestPart = nil
    local bestScore = math.huge

    for _, item in ipairs(candidates) do
        local m = item.model
        local dist = (item.root.Position - localRoot.Position).Magnitude
        if dist <= Config.Aimbot.MaxDistance then
            local aimPart = m:FindFirstChild(Config.Aimbot.TargetBone) or item.root
            if aimPart and aimPart:IsA("BasePart") then
                local scr, onScreen = cam:WorldToViewportPoint(aimPart.Position)
                if onScreen and scr.Z > 0 then
                    local fovDist = (Vector2.new(scr.X, scr.Y) - vpCenter).Magnitude
                    if fovDist <= Config.Aimbot.FOV and isVisibleThroughWalls(cam, localChar, m, aimPart.Position) then
                        local score = (Config.Aimbot.Priority == "Distance") and dist or fovDist
                        if score < bestScore then
                            bestScore = score
                            bestPart = aimPart
                        end
                    end
                end
            end
        end
    end

    if bestPart then
        local desired = CFrame.lookAt(cam.CFrame.Position, bestPart.Position)
        local alpha = math.clamp(1 - Config.Aimbot.Smoothness, 0.05, 1)
        cam.CFrame = cam.CFrame:Lerp(desired, alpha)
    end
end

local function computeAnchoredBox(cam, model, root, head)
    local topWorld = head and (head.Position + Vector3.new(0, head.Size.Y * 0.5 + 0.35, 0))
        or (root.Position + Vector3.new(0, 3.0, 0))
    local botWorld = root.Position - Vector3.new(0, 3.4, 0)

    local topScr, _ = cam:WorldToViewportPoint(topWorld)
    local botScr, _ = cam:WorldToViewportPoint(botWorld)
    local centerScr, _ = cam:WorldToViewportPoint(root.Position)

    if centerScr.Z <= 0 then
        return nil
    end

    local height = math.clamp(math.abs(botScr.Y - topScr.Y), 10, 800)
    local width = height * 0.55
    local centerX = (centerScr.Z > 0) and centerScr.X or ((topScr.X + botScr.X) * 0.5)
    local topY = math.min(topScr.Y, botScr.Y)

    return centerX - width * 0.5, topY, width, height, centerX, topY + height
end

local function updateEsp(cam, vp, localChar, localRoot)
    if not hasDrawing then return end
    if not Config.ESP.Master then
        for _, e in pairs(State.Visuals) do hideEntry(e) end
        return
    end

    local targets = collectTargets(Config.ESP.Players, Config.ESP.NPCs)
    local activeMap = {}

    for _, item in ipairs(targets) do
        local dist = localRoot and (item.root.Position - localRoot.Position).Magnitude or 0
        if dist <= Config.ESP.MaxDistance then
            activeMap[item.model] = item
            if not State.Visuals[item.model] then
                State.Visuals[item.model] = createEspEntry()
            end
        end
    end

    for model, e in pairs(State.Visuals) do
        local info = activeMap[model]
        if info then
            local _, head, hum = getCoreParts(model)
            local x, y, w, h, cx, by = computeAnchoredBox(cam, model, info.root, head)

            if x then
                if Config.ESP.Boxes then
                    e.box.Position = Vector2.new(x, y)
                    e.box.Size = Vector2.new(w, h)
                    e.box.Visible = true
                else
                    e.box.Visible = false
                end

                if Config.ESP.Tracers then
                    e.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                    e.tracer.To = Vector2.new(cx, by)
                    e.tracer.Visible = true
                else
                    e.tracer.Visible = false
                end

                if Config.ESP.Names or Config.ESP.HealthText then
                    local dist = localRoot and math.floor((info.root.Position - localRoot.Position).Magnitude) or 0
                    local prefix = info.isNpc and "[NPC] " or ""
                    local hpPart = Config.ESP.HealthText and (" | HP:" .. math.floor(hum.Health)) or ""
                    local namePart = Config.ESP.Names and (prefix .. info.name .. " [" .. dist .. "m]") or (dist .. "m")
                    e.label.Text = namePart .. hpPart
                    e.label.Position = Vector2.new(cx, y - 14)
                    e.label.Visible = true
                else
                    e.label.Visible = false
                end

                if Config.ESP.Skeletons then
                    for idx, pair in ipairs(BONE_PAIRS) do
                        local line = e.bones[idx]
                        local pA = model:FindFirstChild(pair[1])
                        local pB = model:FindFirstChild(pair[2])
                        if line and pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
                            local sA, _ = cam:WorldToViewportPoint(pA.Position)
                            local sB, _ = cam:WorldToViewportPoint(pB.Position)
                            if sA.Z > 0 and sB.Z > 0 then
                                line.From = Vector2.new(sA.X, sA.Y)
                                line.To = Vector2.new(sB.X, sB.Y)
                                line.Visible = true
                            else
                                line.Visible = false
                            end
                        elseif line then
                            line.Visible = false
                        end
                    end
                else
                    for _, b in ipairs(e.bones) do b.Visible = false end
                end
            else
                hideEntry(e)
            end
        else
            hideEntry(e)
            removeEntry(model)
        end
    end
end

track(RunService.RenderStepped:Connect(function(dt)
    State.FpsAccum += dt
    State.FpsFrames += 1
    if State.FpsAccum >= 0.25 then
        State.FpsValue = math.max(1, math.floor((State.FpsFrames / State.FpsAccum) + 0.5))
        State.FpsAccum = 0
        State.FpsFrames = 0
    end
    HudLabel.Text = string.format("%d FPS | %s | %s", State.FpsValue, Config.Brand, os.date("%H:%M:%S"))

    Camera = workspace.CurrentCamera or Camera
    if not Camera then return end
    local vp = Camera.ViewportSize
    local vpCenter = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

    if fovCircle then
        fovCircle.Position = vpCenter
        fovCircle.Radius = Config.Aimbot.FOV
        fovCircle.Visible = Config.Aimbot.ShowFOV and Config.Aimbot.Enabled
    end

    local localChar = LocalPlayer.Character
    local localRoot = localChar and getCoreParts(localChar)

    stepAimbot(Camera, vpCenter, localChar, localRoot)

    State.EspAccum += dt
    if State.EspAccum >= Config.EspInterval then
        State.EspAccum = State.EspAccum % Config.EspInterval
        updateEsp(Camera, vp, localChar, localRoot)
    end
end))
