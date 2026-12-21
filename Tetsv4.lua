
--[[
    PynyxDLC v0.5
    BLACK & WHITE EDITION

    Features:
    - Draggable menu
    - Mobile support
    - FPS watermark
    - ESP ON/OFF
    - Player ESP
    - NPC ESP
    - Box
    - Name
    - Distance
    - Health
    - Head Dot
    - SnapLines
    - Through Walls
    - Max Distance
    - Adjustable colors
]]

-- SERVICES

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer

-- CONFIG

local Config = {
    Enabled = true,
    Players = true,
    NPC = true,

    Box = true,
    Name = true,
    Distance = true,
    Health = true,
    HeadDot = true,
    SnapLines = false,

    ThroughWalls = true,

    MaxDist = 0,
    BoxScale = 0.55,
    TextSize = 13,

    Color = Color3.fromRGB(255,255,255),
    Background = Color3.fromRGB(8,8,8),
    Accent = Color3.fromRGB(255,255,255),

    ShowWatermark = true,
    ShowFPS = true
}

-- GUI

local GUI = Instance.new("ScreenGui")
GUI.Name = "PynyxDLC"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true

local function getGuiParent()
    local ok, core = pcall(function()
        return game:GetService("CoreGui")
    end)

    if ok and core then
        local success = pcall(function()
            GUI.Parent = core
        end)

        if success then
            return true
        end
    end

    GUI.Parent = LP:WaitForChild("PlayerGui")
end

getGuiParent()

-- HELPERS

local function create(class, props, parent)
    local obj = Instance.new(class)

    for k, v in pairs(props or {}) do
        obj[k] = v
    end

    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6)
    }, obj)
end

local function stroke(obj, color, thickness)
    return create("UIStroke", {
        Color = color or Config.Accent,
        Thickness = thickness or 1
    }, obj)
end

-- WATERMARK

local Watermark = create("Frame", {
    Size = UDim2.fromOffset(170, 27),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Config.Background,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0
}, GUI)

corner(Watermark, 5)
stroke(Watermark, Config.Accent, 1)

local WatermarkText = create("TextLabel", {
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    Text = "PynyxDLC | FPS: 0",
    TextColor3 = Config.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Watermark)

-- MENU

local Menu = create("Frame", {
    Size = UDim2.fromOffset(290, 420),
    Position = UDim2.new(0.5, -145, 0.5, -210),
    BackgroundColor3 = Config.Background,
    BorderSizePixel = 0
}, GUI)

corner(Menu, 9)
stroke(Menu, Config.Accent, 1.5)

local Header = create("Frame", {
    Size = UDim2.new(1,0,0,43),
    BackgroundColor3 = Color3.fromRGB(24,24,24),
    BorderSizePixel = 0
}, Menu)

corner(Header, 9)

local Title = create("TextLabel", {
    Position = UDim2.fromOffset(12,0),
    Size = UDim2.new(1,-60,1,0),
    BackgroundTransparency = 1,
    Text = "PYNYXDLC  /  ESP",
    TextColor3 = Config.Accent,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(30,27),
    Position = UDim2.new(1,-37,0,8),
    BackgroundColor3 = Color3.fromRGB(45,45,45),
    Text = "—",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    Font = Enum.Font.GothamBold
}, Header)

corner(Close,5)

-- DRAGGING

local dragging = false
local dragStart
local startPosition
local dragInput

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Menu.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart

        Menu.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false

Close.Activated:Connect(function()
    minimized = not minimized

    Menu.Size = minimized
        and UDim2.fromOffset(290,43)
        or UDim2.fromOffset(290,420)

    Close.Text = minimized and "+" or "—"

    for _, obj in ipairs(Menu:GetChildren()) do
        if obj ~= Header and obj ~= Menu:FindFirstChildOfClass("UIStroke") then
            obj.Visible = not minimized
        end
    end
end)

-- SETTINGS SCROLL

local Scroll = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10,53),
    Size = UDim2.new(1,-20,1,-63),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0,0,0,0)
}, Menu)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Scroll)

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Scroll.CanvasSize = UDim2.fromOffset(
        0,
        Layout.AbsoluteContentSize.Y + 12
    )
end)

-- TOGGLES

local function addToggle(label, key)
    local button = create("TextButton", {
        Size = UDim2.new(1,-5,0,36),
        BackgroundColor3 = Color3.fromRGB(28,28,28),
        BorderSizePixel = 0,
        Text = ""
    }, Scroll)

    corner(button,5)

    create("TextLabel", {
        Position = UDim2.fromOffset(10,0),
        Size = UDim2.new(0.7,0,1,0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    local value = create("TextLabel", {
        Position = UDim2.new(1,-53,0.5,-11),
        Size = UDim2.fromOffset(43,22),
        BackgroundColor3 = Config.Accent,
        TextColor3 = Color3.new(0,0,0),
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, button)

    corner(value,4)

    local function refresh()
        value.Text = Config[key] and "ON" or "OFF"
        value.BackgroundColor3 = Config[key]
            and Config.Accent
            or Color3.fromRGB(65,65,65)

        value.TextColor3 = Config[key]
            and Color3.new(0,0,0)
            or Color3.new(1,1,1)
    end

    refresh()

    button.Activated:Connect(function()
        Config[key] = not Config[key]
        refresh()
    end)
end

-- SLIDERS

local function addSlider(label, key, min, max, step)
    local holder = create("Frame", {
        Size = UDim2.new(1,-5,0,53),
        BackgroundColor3 = Color3.fromRGB(28,28,28),
        BorderSizePixel = 0
    }, Scroll)

    corner(holder,5)

    local title = create("TextLabel", {
        Position = UDim2.fromOffset(9,3),
        Size = UDim2.new(0.7,0,0,20),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)

    local value = create("TextLabel", {
        Position = UDim2.new(1,-55,0,3),
        Size = UDim2.fromOffset(45,20),
        BackgroundTransparency = 1,
        TextColor3 = Config.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, holder)

    local bar = create("TextButton", {
        Position = UDim2.fromOffset(10,31),
        Size = UDim2.new(1,-20,0,7),
        BackgroundColor3 = Color3.fromRGB(65,65,65),
        Text = "",
        AutoButtonColor = false
    }, holder)

    corner(bar,5)

    local fill = create("Frame", {
        Size = UDim2.fromScale(0,1),
        BackgroundColor3 = Config.Accent,
        BorderSizePixel = 0
    }, bar)

    corner(fill,5)

    local function refresh()
        local v = Config[key]
        local alpha = math.clamp((v-min)/(max-min),0,1)

        fill.Size = UDim2.fromScale(alpha,1)

        value.Text = tostring(v)
    end

    local function setValue(input)
        local alpha = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X)
            / bar.AbsoluteSize.X,0,1
        )

        local v = min + alpha*(max-min)
        v = math.floor(v/step + 0.5)*step

        Config[key] = math.clamp(v,min,max)
        refresh()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            setValue(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                local p = UIS:GetMouseLocation()

                if p.X >= bar.AbsolutePosition.X
                and p.X <= bar.AbsolutePosition.X + bar.AbsoluteSize.X
                and p.Y >= bar.AbsolutePosition.Y - 10
                and p.Y <= bar.AbsolutePosition.Y + bar.AbsoluteSize.Y + 10 then
                    setValue(input)
                end
            end
        end
    end)

    refresh()
end

-- SETTINGS

addToggle("ESP Enabled","Enabled")
addToggle("Players","Players")
addToggle("NPC","NPC")
addToggle("Box ESP","Box")
addToggle("Name","Name")
addToggle("Distance","Distance")
addToggle("Health Bar","Health")
addToggle("Head Dot","HeadDot")
addToggle("SnapLines","SnapLines")
addToggle("Through Walls","ThroughWalls")

addSlider("Max Distance", "MaxDist",0,5000,100)
addSlider("Box Scale", "BoxScale",0.3,1,0.05)
addSlider("Text Size", "TextSize",10,20,1)

-- ESP DATA

local ESP = {}

local function removeESP(model)
    local data = ESP[model]
    if not data then return end

    for _, object in pairs(data) do
        if typeof(object) == "Instance" then
            object:Destroy()
        end
    end

    ESP[model] = nil
end

local function createESP(model)
    if ESP[model] then return end
    if not model:IsA("Model") then return end
    if model == LP.Character then return end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    local head = model:FindFirstChild("Head")

    if not hum or not root or not head then return end

    local data = {}

    -- HIGHLIGHT

    data.Highlight = create("Highlight", {
        Name = "PynyxHighlight",
        Adornee = model,
        FillColor = Config.Color,
        OutlineColor = Config.Color,
        FillTransparency = 0.85,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Enabled = false
    }, GUI)

    -- BILLBOARD

    data.Billboard = create("BillboardGui", {
        Name = "PynyxESP",
        Adornee = root,
        Size = UDim2.fromOffset(120,150),
        StudsOffset = Vector3.new(0,1.5,0),
        AlwaysOnTop = true,
        Enabled = false
    }, GUI)

    -- BOX

    data.Box = create("Frame", {
        Size = UDim2.fromScale(0.8,0.8),
        Position = UDim2.fromScale(0.1,0.1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, data.Billboard)

    data.BoxStroke = stroke(data.Box,Config.Color,1.5)

    -- NAME

    data.Name = create("TextLabel", {
        Size = UDim2.new(1,30,0,20),
        Position = UDim2.new(0,-15,0,-20),
        BackgroundTransparency = 1,
        TextColor3 = Color3.new(1,1,1),
        TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13
    }, data.Billboard)

    -- DISTANCE

    data.Distance = create("TextLabel", {
        Size = UDim2.new(1,30,0,18),
        Position = UDim2.new(0,-15,1,0),
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(210,210,210),
        TextStrokeTransparency = 0,
        Font = Enum.Font.Gotham,
        TextSize = 11
    }, data.Billboard)

    -- HEALTH

    data.HealthBG = create("Frame", {
        Size = UDim2.new(0,5,0.8,0),
        Position = UDim2.new(0,-8,0.1,0),
        BackgroundColor3 = Color3.fromRGB(35,35,35),
        BorderSizePixel = 0
    }, data.Billboard)

    data.HealthFG = create("Frame", {
        AnchorPoint = Vector2.new(0,1),
        Position = UDim2.fromScale(0,1),
        Size = UDim2.fromScale(1,1),
        BackgroundColor3 = Color3.fromRGB(0,255,0),
        BorderSizePixel = 0
    }, data.HealthBG)

    -- HEAD DOT

    data.HeadDot = create("Frame", {
        Size = UDim2.fromOffset(7,7),
        Position = UDim2.new(0.5,-3,0.03,0),
        BackgroundColor3 = Config.Color,
        BorderSizePixel = 0
    }, data.Billboard)

    corner(data.HeadDot,20)

    ESP[model] = data
end

-- MODEL DISCOVERY

local function isPlayerModel(model)
    return Players:GetPlayerFromCharacter(model) ~= nil
end

local function scan()
    if Config.Players then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LP and player.Character then
                createESP(player.Character)
            end
        end
    end

    if Config.NPC then
        for _, model in ipairs(Workspace:GetDescendants()) do
            if model:IsA("Model") and not isPlayerModel(model) then
                if model:FindFirstChildOfClass("Humanoid")
                and model:FindFirstChild("HumanoidRootPart") then
                    createESP(model)
                end
            end
        end
    end
end

-- ESP UPDATE

local scanTimer = 0

RunService.RenderStepped:Connect(function(dt)
    scanTimer += dt

    if scanTimer >= 2 then
        scanTimer = 0
        scan()
    end

    local myRoot = LP.Character
        and LP.Character:FindFirstChild("HumanoidRootPart")

    for model, data in pairs(ESP) do
        if not model.Parent then
            removeESP(model)
            continue
        end

        local hum = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")

        if not hum or not root or hum.Health <= 0 then
            data.Billboard.Enabled = false
            data.Highlight.Enabled = false
            continue
        end

        local playerModel = isPlayerModel(model)

        local allowed = playerModel
            and Config.Players
            or (not playerModel and Config.NPC)

        local dist = myRoot
            and (root.Position-myRoot.Position).Magnitude
            or 0

        local visible = Config.Enabled
            and allowed
            and (Config.MaxDist == 0 or dist <= Config.MaxDist)

        data.Billboard.Enabled = visible
        data.Highlight.Enabled = visible and Config.ThroughWalls

        if not visible then continue end

        local hp = math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)

        data.Highlight.FillColor = Config.Color
        data.Highlight.OutlineColor = Config.Color

        data.Box.Visible = Config.Box
        data.BoxStroke.Color = Config.Color

        data.Name.Visible = Config.Name
        data.Name.TextSize = Config.TextSize

        local player = Players:GetPlayerFromCharacter(model)

        data.Name.Text = player
            and player.DisplayName
            or model.Name

        data.Distance.Visible = Config.Distance
        data.Distance.Text = string.format(
            "%d studs",math.floor(dist)
        )

        data.HealthBG.Visible = Config.Health
        data.HealthFG.Size = UDim2.fromScale(1,hp)

        data.HealthFG.BackgroundColor3 = Color3.fromRGB(
            math.floor(255*(1-hp)),
            math.floor(255*hp),
            0
        )

        data.HeadDot.Visible = Config.HeadDot
        data.HeadDot.BackgroundColor3 = Config.Color
    end
end)

-- PLAYER EVENTS

local function connectPlayer(player)
    if player == LP then return end

    player.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        createESP(character)
    end)

    player.CharacterRemoving:Connect(function(character)
        removeESP(character)
    end)

    if player.Character then
        createESP(player.Character)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    connectPlayer(player)
end

Players.PlayerAdded:Connect(connectPlayer)

Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        removeESP(player.Character)
    end
end)

-- FPS

local frames = 0
local elapsed = 0

RunService.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt

    if elapsed >= 0.5 then
        local fps = math.floor(frames/elapsed)

        if Config.ShowWatermark then
            Watermark.Visible = true

            WatermarkText.Text = Config.ShowFPS
                and "PynyxDLC | FPS: "..fps
                or "PynyxDLC"
        else
            Watermark.Visible = false
        end

        frames = 0
        elapsed = 0
    end
end)

-- MENU KEY

UIS.InputBegan:Connect(function(input,gp)
    if gp then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        Menu.Visible = not Menu.Visible
    end
end)

-- INITIALIZE

scan()

print("[PynyxDLC] v0.5 initialized")
