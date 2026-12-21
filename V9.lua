--[[
    PynyxDLC v0.8 — PURPLE REWORK
    Roblox Studio / Luau
    --------------------------------
    Features:
      - Purple responsive menu
      - ESP for training NPCs only
      - NPC Highlight and Billboard information
      - Centered FOV circle
      - Smooth camera assist for training NPCs
      - Mobile menu toggle
      - Double-tap menu toggle
      - RightShift menu toggle
      - Draggable window
      - Minimize / restore
      - ESP and AIM tabs
      - Adjustable settings
      - FPS watermark

    INSTALL:
      StarterPlayer > StarterPlayerScripts

    NPC SETUP:
      Workspace > TrainingNPCs > Dummy
      Dummy requires:
        Humanoid
        HumanoidRootPart
        Head
]]

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

--==================================================
-- CONFIG
--==================================================

local Config = {
    Enabled = true,

    NPC = true,
    Box = true,
    Name = true,
    Distance = true,
    Health = true,
    HeadDot = true,

    MaxDist = 0,
    BoxScale = 0.55,
    TextSize = 13,

    ShowWatermark = true,
    ShowFPS = true,

    AIM = {
        Enabled = false,
        AutoAim = true,
        HoldKey = false,

        FOV = 120,
        Smooth = 0.2,

        WallCheck = true,
        Part = "Head",
        ShowFOV = true,
    },

    Menu = {
        Background = Color3.fromRGB(16, 8, 30),
        Header = Color3.fromRGB(32, 16, 58),
        Accent = Color3.fromRGB(170, 95, 255),
        Accent2 = Color3.fromRGB(120, 60, 220),

        Text = Color3.fromRGB(245, 240, 255),
        TextDim = Color3.fromRGB(180, 170, 200),

        ToggleOff = Color3.fromRGB(55, 40, 85),
        DoubleTapWindow = 0.35,
    }
}

--==================================================
-- HELPERS
--==================================================

local function create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent

    return object
end

local function corner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6)
    }, object)
end

local function outline(object, color, thickness)
    return create("UIStroke", {
        Color = color or Config.Menu.Accent,
        Thickness = thickness or 1
    }, object)
end

local function getCamera()
    return Workspace.CurrentCamera
end

local function getTrainingFolder()
    return Workspace:FindFirstChild("TrainingNPCs")
end

local function isTrainingNPC(model)
    if not model or not model:IsA("Model") then
        return false
    end

    local folder = getTrainingFolder()

    if folder and model:IsDescendantOf(folder) then
        return true
    end

    return model:GetAttribute("TrainingTarget") == true
end

local function getHumanoid(model)
    return model and model:FindFirstChildOfClass("Humanoid")
end

local function getRoot(model)
    return model and model:FindFirstChild("HumanoidRootPart")
end

local function getHead(model)
    return model and model:FindFirstChild("Head")
end

--==================================================
-- GUI ROOT
--==================================================

local GUI = create("ScreenGui", {
    Name = "PynyxDLC",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--==================================================
-- WATERMARK
--==================================================

local Watermark = create("Frame", {
    Size = UDim2.fromOffset(180, 30),
    Position = UDim2.fromOffset(10, 10),

    BackgroundColor3 = Config.Menu.Background,
    BackgroundTransparency = 0.1,

    BorderSizePixel = 0
}, GUI)

corner(Watermark, 7)
outline(Watermark, Config.Menu.Accent, 1)

local WatermarkText = create("TextLabel", {
    Size = UDim2.fromScale(1, 1),

    BackgroundTransparency = 1,

    Text = "PynyxDLC | FPS: 0",
    TextColor3 = Config.Menu.Accent,

    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Watermark)

--==================================================
-- MOBILE MENU BUTTON
--==================================================

local MenuToggle = create("TextButton", {
    Size = UDim2.fromOffset(44, 44),
    Position = UDim2.new(1, -56, 0, 10),

    BackgroundColor3 = Config.Menu.Header,

    Text = "≡",
    TextColor3 = Config.Menu.Accent,

    TextSize = 24,
    Font = Enum.Font.GothamBold,

    AutoButtonColor = false,
    BorderSizePixel = 0,

    ZIndex = 100
}, GUI)

corner(MenuToggle, 9)
outline(MenuToggle, Config.Menu.Accent, 1.5)

--==================================================
-- MAIN WINDOW
--==================================================

local camera = getCamera()
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)

local MENU_W = math.clamp(math.floor(viewport.X * 0.85), 280, 390)
local MENU_H = math.clamp(math.floor(viewport.Y * 0.75), 350, 600)

local Menu = create("Frame", {
    Size = UDim2.fromOffset(MENU_W, MENU_H),

    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),

    BackgroundColor3 = Config.Menu.Background,
    BorderSizePixel = 0,

    Active = true,
    Visible = true,

    ZIndex = 10
}, GUI)

corner(Menu, 12)
outline(Menu, Config.Menu.Accent, 1.5)

--==================================================
-- HEADER
--==================================================

local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 44),

    BackgroundColor3 = Config.Menu.Header,
    BorderSizePixel = 0,

    Active = true,
    ZIndex = 11
}, Menu)

corner(Header, 10)

local Title = create("TextLabel", {
    Size = UDim2.new(1, -55, 1, 0),
    Position = UDim2.fromOffset(13, 0),

    BackgroundTransparency = 1,

    Text = "PYNYXDLC  /  PURPLE REWORK",
    TextColor3 = Config.Menu.Accent,

    TextSize = 14,
    Font = Enum.Font.GothamBold,

    TextXAlignment = Enum.TextXAlignment.Left,

    ZIndex = 12
}, Header)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(32, 28),
    Position = UDim2.new(1, -39, 0, 8),

    BackgroundColor3 = Config.Menu.Accent2,

    Text = "—",
    TextColor3 = Color3.new(1, 1, 1),

    TextSize = 17,
    Font = Enum.Font.GothamBold,

    AutoButtonColor = false,
    ZIndex = 12
}, Header)

corner(Close, 6)

--==================================================
-- TABS
--==================================================

local TabsBar = create("Frame", {
    Size = UDim2.new(1, -20, 0, 34),
    Position = UDim2.fromOffset(10, 51),

    BackgroundTransparency = 1,
    ZIndex = 11
}, Menu)

local function makeTab(name, x)
    local button = create("TextButton", {
        Size = UDim2.fromOffset(100, 32),
        Position = UDim2.fromOffset(x, 0),

        BackgroundColor3 = Config.Menu.ToggleOff,

        Text = name,
        TextColor3 = Config.Menu.Text,

        TextSize = 13,
        Font = Enum.Font.GothamBold,

        AutoButtonColor = false,
        ZIndex = 12
    }, TabsBar)

    corner(button, 6)
    outline(button, Config.Menu.Accent, 1)

    return button
end

local TabESP = makeTab("ESP", 0)
local TabAIM = makeTab("AIM", 108)

--==================================================
-- SCROLL AREA
--==================================================

local Scroll = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 94),

    Size = UDim2.new(1, -20, 1, -105),

    BackgroundTransparency = 1,
    BorderSizePixel = 0,

    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Config.Menu.Accent,

    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),

    ScrollingDirection = Enum.ScrollingDirection.Y,

    ZIndex = 11
}, Menu)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Scroll)

--==================================================
-- TAB MANAGEMENT
--==================================================

local CurrentTab = "ESP"

local function setTab(name)
    CurrentTab = name

    TabESP.BackgroundColor3 =
        name == "ESP"
        and Config.Menu.Accent2
        or Config.Menu.ToggleOff

    TabAIM.BackgroundColor3 =
        name == "AIM"
        and Config.Menu.Accent2
        or Config.Menu.ToggleOff

    for _, object in ipairs(Scroll:GetChildren()) do
        if object:IsA("GuiObject") then
            local tab = object:GetAttribute("Tab")

            if tab then
                object.Visible = tab == name
            end
        end
    end

    Scroll.CanvasPosition = Vector2.zero
end

TabESP.Activated:Connect(function()
    setTab("ESP")
end)

TabAIM.Activated:Connect(function()
    setTab("AIM")
end)

--==================================================
-- TOGGLE CONTROL
--==================================================

local function addToggle(label, getter, setter, tab)
    local button = create("TextButton", {
        Size = UDim2.new(1, -5, 0, 38),

        BackgroundColor3 = Config.Menu.ToggleOff,

        Text = "",
        AutoButtonColor = false,

        BorderSizePixel = 0,
        ZIndex = 12
    }, Scroll)

    button:SetAttribute("Tab", tab)

    corner(button, 6)
    outline(button, Config.Menu.Accent2, 1)

    create("TextLabel", {
        Size = UDim2.new(0.72, 0, 1, 0),
        Position = UDim2.fromOffset(10, 0),

        BackgroundTransparency = 1,

        Text = label,
        TextColor3 = Config.Menu.Text,

        TextSize = 13,
        Font = Enum.Font.GothamMedium,

        TextXAlignment = Enum.TextXAlignment.Left,

        ZIndex = 13
    }, button)

    local value = create("TextLabel", {
        Size = UDim2.fromOffset(44, 22),
        Position = UDim2.new(1, -54, 0.5, -11),

        BackgroundColor3 = Config.Menu.Accent,

        TextColor3 = Color3.fromRGB(15, 10, 25),

        TextSize = 11,
        Font = Enum.Font.GothamBold,

        ZIndex = 13
    }, button)

    corner(value, 5)

    local function refresh()
        local enabled = getter()

        value.Text = enabled and "ON" or "OFF"

        value.BackgroundColor3 =
            enabled
            and Config.Menu.Accent
            or Color3.fromRGB(70, 55, 105)

        value.TextColor3 =
            enabled
            and Color3.fromRGB(15, 10, 25)
            or Config.Menu.TextDim
    end

    refresh()

    button.Activated:Connect(function()
        setter(not getter())
        refresh()
    end)
end

--==================================================
-- SLIDER CONTROL
--==================================================

local function addSlider(label, getter, setter, minimum, maximum, step, tab)
    local holder = create("Frame", {
        Size = UDim2.new(1, -5, 0, 55),

        BackgroundColor3 = Config.Menu.ToggleOff,
        BorderSizePixel = 0,

        ZIndex = 12
    }, Scroll)

    holder:SetAttribute("Tab", tab)

    corner(holder, 6)
    outline(holder, Config.Menu.Accent2, 1)

    create("TextLabel", {
        Size = UDim2.new(0.7, 0, 0, 21),
        Position = UDim2.fromOffset(10, 3),

        BackgroundTransparency = 1,

        Text = label,
        TextColor3 = Config.Menu.Text,

        TextSize = 12,
        Font = Enum.Font.GothamMedium,

        TextXAlignment = Enum.TextXAlignment.Left,

        ZIndex = 13
    }, holder)

    local value = create("TextLabel", {
        Size = UDim2.fromOffset(50, 20),
        Position = UDim2.new(1, -58, 0, 3),

        BackgroundTransparency = 1,

        TextColor3 = Config.Menu.Accent,

        TextSize = 11,
        Font = Enum.Font.GothamBold,

        ZIndex = 13
    }, holder)

    local bar = create("TextButton", {
        Size = UDim2.new(1, -20, 0, 8),
        Position = UDim2.fromOffset(10, 34),

        BackgroundColor3 = Color3.fromRGB(70, 55, 105),

        Text = "",
        AutoButtonColor = false,

        ZIndex = 13
    }, holder)

    corner(bar, 5)

    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),

        BackgroundColor3 = Config.Menu.Accent,
        BorderSizePixel = 0,

        ZIndex = 14
    }, bar)

    corner(fill, 5)

    local function refresh()
        local current = getter()

        local alpha = math.clamp(
            (current - minimum) / (maximum - minimum),
            0,
            1
        )

        fill.Size = UDim2.fromScale(alpha, 1)
        value.Text = tostring(current)
    end

    local dragging = false

    local function setFromPosition(position)
        local width = math.max(bar.AbsoluteSize.X, 1)

        local alpha = math.clamp(
            (position.X - bar.AbsolutePosition.X) / width,
            0,
            1
        )

        local newValue = minimum + alpha * (maximum - minimum)

        newValue = math.floor(newValue / step + 0.5) * step

        setter(math.clamp(newValue, minimum, maximum))

        refresh()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            setFromPosition(input.Position)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging then
            if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

                setFromPosition(input.Position)
            end
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false
        end
    end)

    refresh()
end

--==================================================
-- ESP SETTINGS
--==================================================

addToggle(
    "ESP Enabled",
    function() return Config.Enabled end,
    function(v) Config.Enabled = v end,
    "ESP"
)

addToggle(
    "Training NPC",
    function() return Config.NPC end,
    function(v) Config.NPC = v end,
    "ESP"
)

addToggle(
    "Box ESP",
    function() return Config.Box end,
    function(v) Config.Box = v end,
    "ESP"
)

addToggle(
    "Name",
    function() return Config.Name end,
    function(v) Config.Name = v end,
    "ESP"
)

addToggle(
    "Distance",
    function() return Config.Distance end,
    function(v) Config.Distance = v end,
    "ESP"
)

addToggle(
    "Health Bar",
    function() return Config.Health end,
    function(v) Config.Health = v end,
    "ESP"
)

addToggle(
    "Head Dot",
    function() return Config.HeadDot end,
    function(v) Config.HeadDot = v end,
    "ESP"
)

addSlider(
    "Max Distance",
    function() return Config.MaxDist end,
    function(v) Config.MaxDist = v end,
    0, 5000, 100,
    "ESP"
)

addSlider(
    "Box Scale",
    function() return Config.BoxScale end,
    function(v) Config.BoxScale = v end,
    0.3, 1, 0.05,
    "ESP"
)

addSlider(
    "Text Size",
    function() return Config.TextSize end,
    function(v) Config.TextSize = v end,
    10, 20, 1,
    "ESP"
)

--==================================================
-- AIM SETTINGS
--==================================================

addToggle(
    "Camera Assist Enabled",
    function() return Config.AIM.Enabled end,
    function(v) Config.AIM.Enabled = v end,
    "AIM"
)

addToggle(
    "Auto Assist",
    function() return Config.AIM.AutoAim end,
    function(v) Config.AIM.AutoAim = v end,
    "AIM"
)

addToggle(
    "Hold to Assist",
    function() return Config.AIM.HoldKey end,
    function(v) Config.AIM.HoldKey = v end,
    "AIM"
)

addToggle(
    "Wall Check",
    function() return Config.AIM.WallCheck end,
    function(v) Config.AIM.WallCheck = v end,
    "AIM"
)

addToggle(
    "Show FOV Circle",
    function() return Config.AIM.ShowFOV end,
    function(v) Config.AIM.ShowFOV = v end,
    "AIM"
)

addSlider(
    "FOV Radius",
    function() return Config.AIM.FOV end,
    function(v) Config.AIM.FOV = v end,
    20, 400, 5,
    "AIM"
)

addSlider(
    "Smooth",
    function() return Config.AIM.Smooth end,
    function(v) Config.AIM.Smooth = v end,
    0.05, 1, 0.05,
    "AIM"
)

--==================================================
-- AIM PART SELECTOR
--==================================================

do
    local holder = create("TextButton", {
        Size = UDim2.new(1, -5, 0, 38),

        BackgroundColor3 = Config.Menu.ToggleOff,

        Text = "",
        AutoButtonColor = false,

        ZIndex = 12
    }, Scroll)

    holder:SetAttribute("Tab", "AIM")

    corner(holder, 6)
    outline(holder, Config.Menu.Accent2, 1)

    create("TextLabel", {
        Size = UDim2.new(0.65, 0, 1, 0),
        Position = UDim2.fromOffset(10, 0),

        BackgroundTransparency = 1,

        Text = "Target Part",
        TextColor3 = Config.Menu.Text,

        TextSize = 12,
        Font = Enum.Font.GothamMedium,

        TextXAlignment = Enum.TextXAlignment.Left,

        ZIndex = 13
    }, holder)

    local parts = {
        "Head",
        "HumanoidRootPart",
        "UpperTorso",
        "Nearest"
    }

    local index = 1

    local value = create("TextLabel", {
        Size = UDim2.fromOffset(115, 24),
        Position = UDim2.new(1, -123, 0.5, -12),

        BackgroundColor3 = Config.Menu.Accent,

        Text = parts[index],
        TextColor3 = Color3.fromRGB(15, 10, 25),

        TextSize = 11,
        Font = Enum.Font.GothamBold,

        ZIndex = 13
    }, holder)

    corner(value, 5)

    holder.Activated:Connect(function()
        index = index % #parts + 1

        Config.AIM.Part = parts[index]
        value.Text = parts[index]
    end)
end

setTab("ESP")

--==================================================
-- WINDOW DRAG
--==================================================

local dragging = false
local dragStart
local startPosition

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
    if dragging then
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            Menu.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,

                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

--==================================================
-- MINIMIZE
--==================================================

local minimized = false

Close.Activated:Connect(function()
    minimized = not minimized

    Menu.Size = minimized
        and UDim2.fromOffset(MENU_W, 44)
        or UDim2.fromOffset(MENU_W, MENU_H)

    Close.Text = minimized and "+" or "—"

    TabsBar.Visible = not minimized
    Scroll.Visible = not minimized
end)

--==================================================
-- MENU VISIBILITY
--==================================================

local function toggleMenu()
    Menu.Visible = not Menu.Visible
end

MenuToggle.Activated:Connect(toggleMenu)

local lastTap = 0

UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end

    if input.UserInputType == Enum.UserInputType.Touch then
        local now = os.clock()

        if now - lastTap <= Config.Menu.DoubleTapWindow then
            toggleMenu()
            lastTap = 0
        else
            lastTap = now
        end
    end
end)

--==================================================
-- FOV CIRCLE
--==================================================

local FOVCircle = create("Frame", {
    Size = UDim2.fromOffset(2, 2),

    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),

    BackgroundTransparency = 1,

    Visible = false,

    ZIndex = 2
}, GUI)

local FOVStroke = create("UIStroke", {
    Color = Config.Menu.Accent,
    Thickness = 1.5,
    Transparency = 0
}, FOVCircle)

corner(FOVCircle, 999)

--==================================================
-- NPC ESP CACHE
--==================================================

local ESP = {}
local NPCList = {}

local function removeESP(model)
    local data = ESP[model]

    if not data then
        return
    end

    for _, object in pairs(data) do
        if typeof(object) == "Instance" then
            object:Destroy()
        end
    end

    ESP[model] = nil
end

local function createESP(model)
    if ESP[model] then
        return
    end

    if not isTrainingNPC(model) then
        return
    end

    local humanoid = getHumanoid(model)
    local root = getRoot(model)
    local head = getHead(model)

    if not humanoid or not root or not head then
        return
    end

    local data = {}

    data.Highlight = create("Highlight", {
        Adornee = model,

        FillColor = Config.Menu.Accent,
        OutlineColor = Config.Menu.Accent,

        FillTransparency = 0.85,
        OutlineTransparency = 0,

        DepthMode = Enum.HighlightDepthMode.Occluded,

        Enabled = false
    }, GUI)

    data.Billboard = create("BillboardGui", {
        Adornee = root,

        Size = UDim2.fromOffset(130, 150),

        StudsOffset = Vector3.new(0, 1.5, 0),

        AlwaysOnTop = true,
        Enabled = false
    }, GUI)

    data.Box = create("Frame", {
        Size = UDim2.fromScale(0.8, 0.8),
        Position = UDim2.fromScale(0.1, 0.1),

        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, data.Billboard)

    data.BoxStroke = outline(
        data.Box,
        Config.Menu.Accent,
        1.5
    )

    data.Name = create("TextLabel", {
        Size = UDim2.new(1, 30, 0, 20),
        Position = UDim2.new(0, -15, 0, -20),

        BackgroundTransparency = 1,

        TextColor3 = Color3.new(1, 1, 1),
        TextStrokeTransparency = 0,

        Font = Enum.Font.GothamBold,
        TextSize = 13
    }, data.Billboard)

    data.Distance = create("TextLabel", {
        Size = UDim2.new(1, 30, 0, 18),
        Position = UDim2.new(0, -15, 1, 0),

        BackgroundTransparency = 1,

        TextColor3 = Color3.fromRGB(210, 210, 210),
        TextStrokeTransparency = 0,

        Font = Enum.Font.Gotham,
        TextSize = 11
    }, data.Billboard)

    data.HealthBG = create("Frame", {
        Size = UDim2.new(0, 5, 0.8, 0),
        Position = UDim2.new(0, -8, 0.1, 0),

        BackgroundColor3 = Color3.fromRGB(35, 35, 35),
        BorderSizePixel = 0
    }, data.Billboard)

    data.HealthFG = create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),

        Size = UDim2.fromScale(1, 1),

        BackgroundColor3 = Color3.fromRGB(0, 255, 0),
        BorderSizePixel = 0
    }, data.HealthBG)

    data.HeadDot = create("Frame", {
        Size = UDim2.fromOffset(7, 7),
        Position = UDim2.new(0.5, -3, 0.03, 0),

        BackgroundColor3 = Config.Menu.Accent,
        BorderSizePixel = 0
    }, data.Billboard)

    corner(data.HeadDot, 20)

    ESP[model] = data
end

--==================================================
-- NPC SCANNING
--==================================================

local function scanNPCs()
    local folder = getTrainingFolder()

    if not folder then
        return
    end

    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") then
            createESP(model)
        end
    end
end

local function updateNPCList()
    table.clear(NPCList)

    local folder = getTrainingFolder()

    if folder then
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") and isTrainingNPC(model) then
                table.insert(NPCList, model)
            end
        end
    end
end

local folder = getTrainingFolder()

if folder then
    folder.ChildAdded:Connect(function(child)
        task.wait(0.2)

        if child:IsA("Model") then
            createESP(child)
            updateNPCList()
        end
    end)

    folder.ChildRemoved:Connect(function(child)
        removeESP(child)
        updateNPCList()
    end)
end

--==================================================
-- ESP UPDATE
--==================================================

local espTimer = 0

RunService.RenderStepped:Connect(function(dt)
    espTimer += dt

    if espTimer >= 1 then
        espTimer = 0

        scanNPCs()
        updateNPCList()
    end

    local character = LP.Character
    local myRoot = character and getRoot(character)

    for model, data in pairs(ESP) do
        if not model.Parent then
            removeESP(model)
            continue
        end

        local humanoid = getHumanoid(model)
        local root = getRoot(model)

        if not humanoid or not root or humanoid.Health <= 0 then
            data.Billboard.Enabled = false
            data.Highlight.Enabled = false
            continue
        end

        local distance = myRoot
            and (root.Position - myRoot.Position).Magnitude
            or 0

        local allowedDistance =
            Config.MaxDist == 0
            or distance <= Config.MaxDist

        local visible =
            Config.Enabled
            and Config.NPC
            and allowedDistance

        data.Billboard.Enabled = visible
        data.Highlight.Enabled = visible

        if not visible then
            continue
        end

        local health = math.clamp(
            humanoid.Health / math.max(humanoid.MaxHealth, 1),
            0,
            1
        )

        data.Highlight.FillColor = Config.Menu.Accent
        data.Highlight.OutlineColor = Config.Menu.Accent

        data.Box.Visible = Config.Box
        data.Box.Size = UDim2.fromScale(
            Config.BoxScale + 0.25,
            0.8
        )

        data.Box.Position = UDim2.fromScale(
            0.5 - (Config.BoxScale + 0.25) / 2,
            0.1
        )

        data.BoxStroke.Color = Config.Menu.Accent

        data.Name.Visible = Config.Name
        data.Name.TextSize = Config.TextSize
        data.Name.Text = model.Name

        data.Distance.Visible = Config.Distance
        data.Distance.Text = string.format(
            "%d studs",
            math.floor(distance)
        )

        data.HealthBG.Visible = Config.Health

        data.HealthFG.Size = UDim2.fromScale(1, health)

        data.HealthFG.BackgroundColor3 = Color3.fromRGB(
            math.floor(255 * (1 - health)),
            math.floor(255 * health),
            0
        )

        data.HeadDot.Visible = Config.HeadDot
        data.HeadDot.BackgroundColor3 = Config.Menu.Accent
    end
end)

--==================================================
-- TARGET PART
--==================================================

local function getTargetPart(model)
    local selected = Config.AIM.Part

    if selected == "Nearest" then
        local cameraNow = getCamera()

        if not cameraNow then
            return nil
        end

        local center = cameraNow.ViewportSize / 2

        local bestPart
        local bestDistance = math.huge

        for _, part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") then
                local screen, onScreen =
                    cameraNow:WorldToViewportPoint(part.Position)

                if onScreen and screen.Z > 0 then
                    local distance = (
                        Vector2.new(screen.X, screen.Y) - center
                    ).Magnitude

                    if distance < bestDistance then
                        bestDistance = distance
                        bestPart = part
                    end
                end
            end
        end

        return bestPart
    end

    return model:FindFirstChild(selected)
        or getHead(model)
        or getRoot(model)
end

--==================================================
-- VISIBILITY CHECK
--==================================================

local function isVisible(targetPart)
    if not Config.AIM.WallCheck then
        return true
    end

    local cameraNow = getCamera()

    if not cameraNow or not targetPart then
        return false
    end

    local params = RaycastParams.new()

    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {
        LP.Character
    }

    local origin = cameraNow.CFrame.Position
    local direction = targetPart.Position - origin

    local result = Workspace:Raycast(
        origin,
        direction,
        params
    )

    if not result then
        return true
    end

    return result.Instance:IsDescendantOf(targetPart.Parent)
end

--==================================================
-- TRAINING TARGET SELECTION
--==================================================

local function findTrainingTarget()
    local cameraNow = getCamera()

    if not cameraNow then
        return nil
    end

    local center = cameraNow.ViewportSize / 2

    local bestPart
    local bestDistance = math.huge

    for _, model in ipairs(NPCList) do
        if not model.Parent or not isTrainingNPC(model) then
            continue
        end

        local humanoid = getHumanoid(model)

        if not humanoid or humanoid.Health <= 0 then
            continue
        end

        local part = getTargetPart(model)

        if not part or not isVisible(part) then
            continue
        end

        local screen, onScreen =
            cameraNow:WorldToViewportPoint(part.Position)

        if not onScreen or screen.Z <= 0 then
            continue
        end

        local distance = (
            Vector2.new(screen.X, screen.Y) - center
        ).Magnitude

        if distance <= Config.AIM.FOV
        and distance < bestDistance then

            bestDistance = distance
            bestPart = part
        end
    end

    return bestPart
end

--==================================================
-- CAMERA ASSIST
--==================================================

RunService:BindToRenderStep(
    "PynyxDLC_CameraAssist",
    Enum.RenderPriority.Camera.Value + 1,
    function(dt)
        local cameraNow = getCamera()

        if not cameraNow then
            return
        end

        -- Centered FOV ring
        FOVCircle.Visible =
            Config.AIM.Enabled
            and Config.AIM.ShowFOV

        FOVCircle.Size = UDim2.fromOffset(
            Config.AIM.FOV * 2,
            Config.AIM.FOV * 2
        )

        FOVCircle.Position = UDim2.fromScale(0.5, 0.5)

        if not Config.AIM.Enabled then
            return
        end

        local target = findTrainingTarget()

        if not target then
            return
        end

        -- Smooth training camera movement
        local desired = CFrame.lookAt(
            cameraNow.CFrame.Position,
            target.Position
        )

        local smooth = math.clamp(
            Config.AIM.Smooth,
            0.02,
            1
        )

        local alpha = 1 - math.pow(
            1 - smooth,
            dt * 60
        )

        cameraNow.CFrame = cameraNow.CFrame:Lerp(
            desired,
            alpha
        )
    end
)

--==================================================
-- FPS COUNTER
--==================================================

local frames = 0
local elapsed = 0

RunService.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt

    if elapsed >= 0.5 then
        local fps = math.floor(frames / elapsed)

        Watermark.Visible = Config.ShowWatermark

        if Config.ShowFPS then
            WatermarkText.Text =
                "PynyxDLC | FPS: " .. fps
        else
            WatermarkText.Text = "PynyxDLC"
        end

        frames = 0
        elapsed = 0
    end
end)

--==================================================
-- RESPAWN HANDLING
--==================================================

LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    scanNPCs()
end)

--==================================================
-- CLEANUP
--==================================================

GUI.Destroying:Connect(function()
    pcall(function()
        RunService:UnbindFromRenderStep(
            "PynyxDLC_CameraAssist"
        )
    end)

    for model in pairs(ESP) do
        removeESP(model)
    end
end)

--==================================================
-- INIT
--==================================================

scanNPCs()
updateNPCList()
setTab("ESP")

print("[PynyxDLC] v0.8 PURPLE REWORK loaded")
print("[PynyxDLC] Training NPC ESP ready")
