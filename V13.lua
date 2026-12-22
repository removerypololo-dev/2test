-- PynyxDLC V13 | Roblox Luau UI + Clickable Watermark + Full ESP & WH (Players & NPCs)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Brand = "PynyxDLC",
    ESP = {
        Master = true,
        Players = true,
        NPCs = true,
        Boxes = true,
        Tracers = true,
        Names = true,
        Skeletons = true,
    },
}

local State = {
    MenuOpen = false,
    FpsAccum = 0,
    FpsFrames = 0,
    FpsValue = 60,
    Visuals = {}, -- [Instance] = entry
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
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Watermark Button (Top-Left, Clickable)
local HudButton = Instance.new("TextButton")
HudButton.Name = "WatermarkHUD"
HudButton.Size = UDim2.fromOffset(210, 28)
HudButton.Position = UDim2.fromOffset(8, 6)
HudButton.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
HudButton.BackgroundTransparency = 0.12
HudButton.BorderSizePixel = 0
HudButton.AutoButtonColor = false
HudButton.Text = ""
HudButton.Parent = ScreenGui

local hudCorner = Instance.new("UICorner")
hudCorner.CornerRadius = UDim.new(0, 6)
hudCorner.Parent = HudButton

local hudStroke = Instance.new("UIStroke")
hudStroke.Color = Color3.fromRGB(240, 240, 240)
hudStroke.Thickness = 1
hudStroke.Transparency = 0.3
hudStroke.Parent = HudButton

local HudLabel = Instance.new("TextLabel")
HudLabel.Size = UDim2.new(1, -12, 1, 0)
HudLabel.Position = UDim2.fromOffset(6, 0)
HudLabel.BackgroundTransparency = 1
HudLabel.Font = Enum.Font.Code
HudLabel.TextSize = 11
HudLabel.TextXAlignment = Enum.TextXAlignment.Left
HudLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
HudLabel.Text = "60 FPS | PynyxDLC | 11:49:15"
HudLabel.Parent = HudButton

-- Monochrome Animated Menu
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MenuFrame.Size = UDim2.fromOffset(280, 290)
MenuFrame.Position = UDim2.fromScale(0.5, 0.53)
MenuFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
MenuFrame.BackgroundTransparency = 1
MenuFrame.Visible = false
MenuFrame.BorderSizePixel = 0
MenuFrame.Parent = ScreenGui

local menuScale = Instance.new("UIScale")
menuScale.Scale = 0.9
menuScale.Parent = MenuFrame

local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(0, 10)
menuCorner.Parent = MenuFrame

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Thickness = 1.2
menuStroke.Transparency = 0.2
menuStroke.Parent = MenuFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -20, 0, 32)
TitleLabel.Position = UDim2.fromOffset(10, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Text = "PynyxDLC"
TitleLabel.Parent = MenuFrame

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(1, -20, 0, 14)
SubLabel.Position = UDim2.fromOffset(10, 34)
SubLabel.BackgroundTransparency = 1
SubLabel.Font = Enum.Font.Code
SubLabel.TextSize = 9
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
SubLabel.Text = "TAP WATERMARK TO CLOSE"
SubLabel.Parent = MenuFrame

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, -20, 0, 1)
Divider.Position = UDim2.fromOffset(10, 52)
Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Divider.BackgroundTransparency = 0.8
Divider.BorderSizePixel = 0
Divider.Parent = MenuFrame

local ListHolder = Instance.new("Frame")
ListHolder.Size = UDim2.new(1, -20, 1, -62)
ListHolder.Position = UDim2.fromOffset(10, 58)
ListHolder.BackgroundTransparency = 1
ListHolder.Parent = MenuFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.Parent = ListHolder

local function createToggle(labelText, initialState, onToggle)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 26)
    row.BackgroundColor3 = initialState and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22)
    row.BorderSizePixel = 0
    row.AutoButtonColor = false
    row.Font = Enum.Font.GothamMedium
    row.TextSize = 11
    row.TextColor3 = initialState and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(225, 225, 225)
    row.Text = "  " .. labelText .. (initialState and "  [ON]" or "  [OFF]")
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.Parent = ListHolder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = row

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = initialState and 0.15 or 0.75
    stroke.Parent = row

    local active = initialState
    row.MouseButton1Click:Connect(function()
        active = not active
        onToggle(active)
        row.Text = "  " .. labelText .. (active and "  [ON]" or "  [OFF]")
        tween(row, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22),
            TextColor3 = active and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(225, 225, 225),
        })
        tween(stroke, TweenInfo.new(0.15), {
            Transparency = active and 0.15 or 0.75,
        })
    end)
end

local function setMenuVisible(open)
    State.MenuOpen = open
    local info = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    if open then
        MenuFrame.Visible = true
        MenuFrame.Position = UDim2.fromScale(0.5, 0.53)
        MenuFrame.BackgroundTransparency = 1
        menuScale.Scale = 0.9
        tween(MenuFrame, info, {
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 0.08,
        })
        tween(menuScale, info, { Scale = 1 })
        tween(hudStroke, info, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.05 })
    else
        local outTween = tween(MenuFrame, info, {
            Position = UDim2.fromScale(0.5, 0.53),
            BackgroundTransparency = 1,
        })
        tween(menuScale, info, { Scale = 0.9 })
        tween(hudStroke, info, { Color = Color3.fromRGB(240, 240, 240), Transparency = 0.3 })
        outTween.Completed:Connect(function()
            if not State.MenuOpen then
                MenuFrame.Visible = false
            end
        end)
    end
end

-- Watermark Toggle Click
HudButton.MouseButton1Click:Connect(function()
    setMenuVisible(not State.MenuOpen)
end)

createToggle("Master ESP / WH", Config.ESP.Master, function(v) Config.ESP.Master = v end)
createToggle("Players ESP", Config.ESP.Players, function(v) Config.ESP.Players = v end)
createToggle("NPCs / Mobs ESP", Config.ESP.NPCs, function(v) Config.ESP.NPCs = v end)
createToggle("Show Boxes", Config.ESP.Boxes, function(v) Config.ESP.Boxes = v end)
createToggle("Show Tracers", Config.ESP.Tracers, function(v) Config.ESP.Tracers = v end)
createToggle("Show Names & Dist", Config.ESP.Names, function(v) Config.ESP.Names = v end)
createToggle("Show Skeletons", Config.ESP.Skeletons, function(v) Config.ESP.Skeletons = v end)

-- ESP & WH Drawing API Implementation
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"

local function createEspEntry()
    if not hasDrawing then return nil end
    local entry = {
        box = Drawing.new("Square"),
        tracer = Drawing.new("Line"),
        label = Drawing.new("Text"),
        bones = {},
    }
    entry.box.Visible = false
    entry.box.Thickness = 1.4
    entry.box.Filled = false
    entry.box.Color = Color3.fromRGB(255, 255, 255)
    entry.box.Transparency = 0.95

    entry.tracer.Visible = false
    entry.tracer.Thickness = 1.1
    entry.tracer.Color = Color3.fromRGB(220, 220, 220)
    entry.tracer.Transparency = 0.75

    entry.label.Visible = false
    entry.label.Size = 12
    entry.label.Center = true
    entry.label.Outline = true
    entry.label.Color = Color3.fromRGB(255, 255, 255)

    for i = 1, 6 do
        local b = Drawing.new("Line")
        b.Visible = false
        b.Thickness = 1.2
        b.Color = Color3.fromRGB(240, 240, 240)
        b.Transparency = 0.8
        table.insert(entry.bones, b)
    end

    return entry
end

local function hideEsp(entry)
    if not entry then return end
    entry.box.Visible = false
    entry.tracer.Visible = false
    entry.label.Visible = false
    for _, b in ipairs(entry.bones) do
        b.Visible = false
    end
end

local function removeEsp(inst)
    local entry = State.Visuals[inst]
    if entry then
        pcall(function() entry.box:Remove() end)
        pcall(function() entry.tracer:Remove() end)
        pcall(function() entry.label:Remove() end)
        for _, b in ipairs(entry.bones) do
            pcall(function() b:Remove() end)
        end
        State.Visuals[inst] = nil
    end
end

local function findTargets()
    local targets = {}
    if Config.ESP.Players then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                targets[p.Character] = { name = p.Name, isNpc = false }
            end
        end
    end
    if Config.ESP.NPCs then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(obj) then
                targets[obj] = { name = obj.Name or "NPC", isNpc = true }
            end
        end
    end
    return targets
end

track(RunService.RenderStepped:Connect(function(dt)
    -- FPS & Time Update
    State.FpsAccum += dt
    State.FpsFrames += 1
    if State.FpsAccum >= 0.25 then
        State.FpsValue = math.max(1, math.floor((State.FpsFrames / State.FpsAccum) + 0.5))
        State.FpsAccum = 0
        State.FpsFrames = 0
    end
    HudLabel.Text = string.format("%d FPS | %s | %s", State.FpsValue, Config.Brand, os.date("%H:%M:%S"))

    -- ESP Render
    if not hasDrawing then return end
    Camera = workspace.CurrentCamera or Camera
    if not Camera or not Config.ESP.Master then
        for _, entry in pairs(State.Visuals) do hideEsp(entry) end
        return
    end

    local localChar = LocalPlayer.Character
    local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
    local vp = Camera.ViewportSize
    local currentTargets = findTargets()

    for inst, info in pairs(currentTargets) do
        if not State.Visuals[inst] then
            State.Visuals[inst] = createEspEntry()
        end
    end

    for inst, entry in pairs(State.Visuals) do
        local targetInfo = currentTargets[inst]
        local root = inst:FindFirstChild("HumanoidRootPart")
        local hum = inst:FindFirstChildOfClass("Humanoid")

        if targetInfo and root and hum and hum.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen and pos.Z > 0 then
                local topPos = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3.1, 0))
                local botPos = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.5, 0))
                local height = math.max(10, math.abs(topPos.Y - botPos.Y))
                local width = height * 0.55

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
                    local dist = localRoot and math.floor((root.Position - localRoot.Position).Magnitude) or 0
                    local labelTag = targetInfo.isNpc and "[NPC]" or ""
                    entry.label.Text = string.format("%s %s [%dm]", labelTag, targetInfo.name, dist)
                    entry.label.Position = Vector2.new(pos.X, topPos.Y - 14)
                    entry.label.Visible = true
                else
                    entry.label.Visible = false
                end

                if Config.ESP.Skeletons then
                    local head = inst:FindFirstChild("Head")
                    local torso = inst:FindFirstChild("UpperTorso") or inst:FindFirstChild("Torso")
                    local lArm = inst:FindFirstChild("LeftHand") or inst:FindFirstChild("Left Arm")
                    local rArm = inst:FindFirstChild("RightHand") or inst:FindFirstChild("Right Arm")
                    local lLeg = inst:FindFirstChild("LeftFoot") or inst:FindFirstChild("Left Leg")
                    local rLeg = inst:FindFirstChild("RightFoot") or inst:FindFirstChild("Right Leg")

                    if head and torso then
                        local parts = {head, torso, lArm, rArm, lLeg, rLeg}
                        local pPos = {}
                        for i, p in ipairs(parts) do
                            local scr = Camera:WorldToViewportPoint(p.Position)
                            pPos[i] = Vector2.new(scr.X, scr.Y)
                        end
                        local connections = {
                            {1, 2}, {2, 3}, {2, 4}, {2, 5}, {2, 6}
                        }
                        for i, conn in ipairs(connections) do
                            local line = entry.bones[i]
                            if line then
                                line.From = pPos[conn[1]]
                                line.To = pPos[conn[2]]
                                line.Visible = true
                            end
                        end
                    else
                        for _, b in ipairs(entry.bones) do b.Visible = false end
                    end
                else
                    for _, b in ipairs(entry.bones) do b.Visible = false end
                end
            else
                hideEsp(entry)
            end
        else
            hideEsp(entry)
            removeEsp(inst)
        end
    end
end))
