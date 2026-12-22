-- PynyxDLC | Roblox Luau UI + HUD + Toggleable ESP/WH
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Brand = "PynyxDLC",
    DoubleTapWindow = 0.30,
    ESP = {
        Master = true,
        Boxes = true,
        Tracers = true,
        Names = true,
    },
}

local State = {
    MenuOpen = false,
    LastTapTime = 0,
    FpsAccum = 0,
    FpsFrames = 0,
    FpsValue = 60,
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

-- Cleanup previous instance if re-executed
local oldGui = CoreGui:FindFirstChild("PynyxDLC_Gui")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PynyxDLC_Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Top-Left Animated Monochrome HUD (FPS | Name | Time)
local HudFrame = Instance.new("Frame")
HudFrame.Name = "TopLeftHUD"
HudFrame.Size = UDim2.fromOffset(250, 34)
HudFrame.Position = UDim2.fromOffset(14, 14)
HudFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
HudFrame.BackgroundTransparency = 0.08
HudFrame.BorderSizePixel = 0
HudFrame.Parent = ScreenGui

local hudCorner = Instance.new("UICorner")
hudCorner.CornerRadius = UDim.new(0, 8)
hudCorner.Parent = HudFrame

local hudStroke = Instance.new("UIStroke")
hudStroke.Color = Color3.fromRGB(235, 235, 235)
hudStroke.Thickness = 1
hudStroke.Transparency = 0.45
hudStroke.Parent = HudFrame

local HudLabel = Instance.new("TextLabel")
HudLabel.Size = UDim2.new(1, -16, 1, 0)
HudLabel.Position = UDim2.fromOffset(8, 0)
HudLabel.BackgroundTransparency = 1
HudLabel.Font = Enum.Font.Code
HudLabel.TextSize = 13
HudLabel.TextXAlignment = Enum.TextXAlignment.Left
HudLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
HudLabel.Text = "60 FPS | " .. Config.Brand .. " | 00:00:00"
HudLabel.Parent = HudFrame

-- Monochrome Animated Menu
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MenuFrame.Size = UDim2.fromOffset(310, 235)
MenuFrame.Position = UDim2.fromScale(0.5, 0.54)
MenuFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
MenuFrame.BackgroundTransparency = 1
MenuFrame.Visible = false
MenuFrame.BorderSizePixel = 0
MenuFrame.Parent = ScreenGui

local menuScale = Instance.new("UIScale")
menuScale.Scale = 0.88
menuScale.Parent = MenuFrame

local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(0, 12)
menuCorner.Parent = MenuFrame

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Thickness = 1.2
menuStroke.Transparency = 0.25
menuStroke.Parent = MenuFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -24, 0, 36)
TitleLabel.Position = UDim2.fromOffset(12, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Text = Config.Brand
TitleLabel.Parent = MenuFrame

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(1, -24, 0, 18)
SubLabel.Position = UDim2.fromOffset(12, 40)
SubLabel.BackgroundTransparency = 1
SubLabel.Font = Enum.Font.Code
SubLabel.TextSize = 11
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.TextColor3 = Color3.fromRGB(165, 165, 165)
SubLabel.Text = "DOUBLE TAP SCREEN TO TOGGLE"
SubLabel.Parent = MenuFrame

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, -24, 0, 1)
Divider.Position = UDim2.fromOffset(12, 64)
Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Divider.BackgroundTransparency = 0.82
Divider.BorderSizePixel = 0
Divider.Parent = MenuFrame

local ListHolder = Instance.new("Frame")
ListHolder.Size = UDim2.new(1, -24, 1, -78)
ListHolder.Position = UDim2.fromOffset(12, 72)
ListHolder.BackgroundTransparency = 1
ListHolder.Parent = MenuFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.Parent = ListHolder

local function createToggleRow(labelText, initialState, onToggle)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = initialState and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
    row.BorderSizePixel = 0
    row.AutoButtonColor = false
    row.Font = Enum.Font.GothamMedium
    row.TextSize = 13
    row.TextColor3 = initialState and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(230, 230, 230)
    row.Text = "  " .. labelText .. (initialState and "  [ON]" or "  [OFF]")
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.Parent = ListHolder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = row

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = initialState and 0.1 or 0.75
    stroke.Parent = row

    local active = initialState
    row.MouseButton1Click:Connect(function()
        active = not active
        onToggle(active)

        row.Text = "  " .. labelText .. (active and "  [ON]" or "  [OFF]")
        tween(row, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = active and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24),
            TextColor3 = active and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(230, 230, 230),
        })
        tween(stroke, TweenInfo.new(0.18), {
            Transparency = active and 0.1 or 0.75,
        })
    end)
end

local function setMenuVisible(open)
    State.MenuOpen = open
    local info = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    if open then
        MenuFrame.Visible = true
        MenuFrame.Position = UDim2.fromScale(0.5, 0.54)
        MenuFrame.BackgroundTransparency = 1
        menuScale.Scale = 0.88
        tween(MenuFrame, info, {
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 0.06,
        })
        tween(menuScale, info, { Scale = 1 })
        tween(hudStroke, info, { Transparency = 0.05 })
    else
        local outTween = tween(MenuFrame, info, {
            Position = UDim2.fromScale(0.5, 0.53),
            BackgroundTransparency = 1,
        })
        tween(menuScale, info, { Scale = 0.90 })
        tween(hudStroke, info, { Transparency = 0.45 })
        outTween.Completed:Connect(function()
            if not State.MenuOpen then
                MenuFrame.Visible = false
            end
        end)
    end
end

createToggleRow("ESP / Wallhack (WH)", Config.ESP.Master, function(v)
    Config.ESP.Master = v
end)
createToggleRow("ESP Boxes", Config.ESP.Boxes, function(v)
    Config.ESP.Boxes = v
end)
createToggleRow("ESP Tracers", Config.ESP.Tracers, function(v)
    Config.ESP.Tracers = v
end)
createToggleRow("ESP Names & Dist", Config.ESP.Names, function(v)
    Config.ESP.Names = v
end)

-- Double-tap handler (touch + mouse fallback)
track(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local now = os.clock()
        if (now - State.LastTapTime) <= Config.DoubleTapWindow then
            State.LastTapTime = 0
            setMenuVisible(not State.MenuOpen)
        else
            State.LastTapTime = now
        end
    end
end))

-- Monochrome ESP / WH rendering (Drawing API if available, safe fallback)
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"

local function createEspEntry(player)
    if not hasDrawing or player == LocalPlayer then
        return nil
    end

    local box = Drawing.new("Square")
    box.Visible = false
    box.Thickness = 1.4
    box.Filled = false
    box.Color = Color3.fromRGB(255, 255, 255)
    box.Transparency = 0.95

    local tracer = Drawing.new("Line")
    tracer.Visible = false
    tracer.Thickness = 1.2
    tracer.Color = Color3.fromRGB(210, 210, 210)
    tracer.Transparency = 0.8

    local label = Drawing.new("Text")
    label.Visible = false
    label.Size = 13
    label.Center = true
    label.Outline = true
    label.Color = Color3.fromRGB(255, 255, 255)

    return { box = box, tracer = tracer, label = label }
end

local function hideEspEntry(entry)
    if not entry then
        return
    end
    entry.box.Visible = false
    entry.tracer.Visible = false
    entry.label.Visible = false
end

local function removeEspEntry(player)
    local entry = State.Visuals[player]
    if entry then
        pcall(function() entry.box:Remove() end)
        pcall(function() entry.tracer:Remove() end)
        pcall(function() entry.label:Remove() end)
        State.Visuals[player] = nil
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        State.Visuals[plr] = createEspEntry(plr)
    end
end

track(Players.PlayerAdded:Connect(function(plr)
    State.Visuals[plr] = createEspEntry(plr)
end))

track(Players.PlayerRemoving:Connect(function(plr)
    removeEspEntry(plr)
end))

local function updateEsp()
    if not hasDrawing then
        return
    end

    Camera = workspace.CurrentCamera or Camera
    if not Camera or not Config.ESP.Master then
        for _, entry in pairs(State.Visuals) do
            hideEspEntry(entry)
        end
        return
    end

    local localChar = LocalPlayer.Character
    local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
    local vp = Camera.ViewportSize

    for plr, entry in pairs(State.Visuals) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if char and hum and hum.Health > 0 and root then
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen and pos.Z > 0 then
                local topPos = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3.0, 0))
                local botPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.4, 0))
                local height = math.max(12, math.abs(topPos.Y - botPos.Y))
                local width = height * 0.56

                if Config.ESP.Boxes then
                    entry.box.Size = Vector2.new(width, height)
                    entry.box.Position = Vector2.new(pos.X - width * 0.5, pos.Y - height * 0.5)
                    entry.box.Visible = true
                else
                    entry.box.Visible = false
                end

                if Config.ESP.Tracers then
                    entry.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                    entry.tracer.To = Vector2.new(pos.X, botPos.Y)
                    entry.tracer.Visible = true
                else
                    entry.tracer.Visible = false
                end

                if Config.ESP.Names then
                    local distText = ""
                    if localRoot then
                        distText = string.format(" [%dm]", math.floor((root.Position - localRoot.Position).Magnitude))
                    end
                    entry.label.Text = plr.Name .. distText
                    entry.label.Position = Vector2.new(pos.X, topPos.Y - 16)
                    entry.label.Visible = true
                else
                    entry.label.Visible = false
                end
            else
                hideEspEntry(entry)
            end
        else
            hideEspEntry(entry)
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

    local timeStr = os.date("%H:%M:%S")
    HudLabel.Text = string.format("%d FPS | %s | %s", State.FpsValue, Config.Brand, timeStr)

    updateEsp()
end))
