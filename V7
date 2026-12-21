--[[
    PynyxDLC v0.7.1 — PURPLE FIX + AUTO AIM + MOBILE TOGGLE
    - Menu visible on load
    - Mobile toggle button (top-right)
    - Double tap screen = toggle menu
    - FOV circle strictly centered
    - Auto-aim: nearest target inside circle
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

local DrawingLib = (typeof and typeof(Drawing) == "table" and Drawing) or rawget(_G, "Drawing") or nil

-- ================= CONFIG =================
local Config = {
    Enabled = true, Players = true, NPC = true,
    Box = true, Name = true, Distance = true, Health = true, HeadDot = true, SnapLines = false,
    ThroughWalls = true,
    MaxDist = 0, BoxScale = 0.55, TextSize = 13,
    Color = Color3.fromRGB(255,255,255),
    ShowWatermark = true, ShowFPS = true,

    AIM = {
        Enabled = false,
        AutoAim = true,
        HoldKey = false,
        Key = Enum.KeyCode.E,
        FOV = 120,
        Smooth = 0.2,
        WallCheck = true,
        TeamCheck = true,
        Part = "Head",
        ShowFOV = true,
    },

    Menu = {
        Background = Color3.fromRGB(16, 8, 30),
        Header     = Color3.fromRGB(32, 16, 58),
        Accent     = Color3.fromRGB(170, 95, 255),
        Accent2    = Color3.fromRGB(120, 60, 220),
        Text       = Color3.fromRGB(245, 240, 255),
        TextDim    = Color3.fromRGB(180, 170, 200),
        ToggleOff  = Color3.fromRGB(55, 40, 85),
        DoubleTapWindow = 0.35,
    },
}

-- ================= GUI =================
local GUI = Instance.new("ScreenGui")
GUI.Name = "PynyxDLC"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999

pcall(function()
    local core = game:GetService("CoreGui")
    GUI.Parent = core
end)
if not GUI.Parent then
    GUI.Parent = LP:WaitForChild("PlayerGui")
end

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, r)
    create("UICorner", { CornerRadius = UDim.new(0, r or 6) }, obj)
end

local function stroke(obj, color, thickness)
    return create("UIStroke", { Color = color or Config.Menu.Accent, Thickness = thickness or 1 }, obj)
end

-- ================= WATERMARK =================
local Watermark = create("Frame", {
    Size = UDim2.fromOffset(170, 27),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Config.Menu.Background,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
}, GUI)
corner(Watermark, 6); stroke(Watermark, Config.Menu.Accent, 1)
create("TextLabel", {
    Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
    Text = "PynyxDLC | FPS: 0", TextColor3 = Config.Menu.Accent,
    TextSize = 12, Font = Enum.Font.GothamBold,
}, Watermark)
local WatermarkText = Watermark:FindFirstChildOfClass("TextLabel")

-- ================= MOBILE TOGGLE BUTTON =================
local MenuToggle = create("TextButton", {
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.new(1, -52, 0, 10),
    BackgroundColor3 = Config.Menu.Header,
    Text = "≡",
    TextColor3 = Config.Menu.Accent,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    ZIndex = 1000,
}, GUI)
corner(MenuToggle, 8); stroke(MenuToggle, Config.Menu.Accent, 1.5)

-- ================= MENU =================
local cam = Workspace.CurrentCamera
local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)

local MENU_W = math.clamp(math.floor(vs.X * 0.85), 260, 340)
local MENU_H = math.clamp(math.floor(vs.Y * 0.72), 320, 560)

local Menu = create("Frame", {
    Size = UDim2.fromOffset(MENU_W, MENU_H),
    Position = UDim2.new(0.5, -math.floor(MENU_W/2), 0.5, -math.floor(MENU_H/2)),
    BackgroundColor3 = Config.Menu.Background,
    BorderSizePixel = 0,
    Active = true,
    Visible = true,
    ZIndex = 10,
}, GUI)
corner(Menu, 10); stroke(Menu, Config.Menu.Accent, 1.5)

local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = Config.Menu.Header,
    BorderSizePixel = 0,
    ZIndex = 11,
}, Menu)
corner(Header, 10)

local Title = create("TextLabel", {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -50, 1, 0),
    BackgroundTransparency = 1,
    Text = "PYNYXDLC  /  PURPLE",
    TextColor3 = Config.Menu.Accent,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12,
}, Header)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(30, 26),
    Position = UDim2.new(1, -38, 0, 8),
    BackgroundColor3 = Config.Menu.Accent2,
    Text = "—",
    TextColor3 = Color3.fromRGB(255,255,255),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    ZIndex = 12,
}, Header)
corner(Close, 5)

local TabsBar = create("Frame", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.fromOffset(10, 46),
    BackgroundTransparency = 1,
    ZIndex = 11,
}, Menu)

local function makeTab(text, xoffset)
    local btn = create("TextButton", {
        Size = UDim2.fromOffset(90, 30),
        Position = UDim2.fromOffset(xoffset, 0),
        BackgroundColor3 = Config.Menu.ToggleOff,
        Text = text,
        TextColor3 = Config.Menu.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 12,
    }, TabsBar)
    corner(btn, 6); stroke(btn, Config.Menu.Accent, 1)
    return btn
end

local TabESP = makeTab("ESP", 0)
local TabAIM = makeTab("AIM", 96)

local Scroll = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 84),
    Size = UDim2.new(1, -20, 1, -94),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0,0,0,0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 11,
}, Menu)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

local CurrentTab = "ESP"
local function setTab(name)
    CurrentTab = name
    TabESP.BackgroundColor3 = (name == "ESP") and Config.Menu.Accent2 or Config.Menu.ToggleOff
    TabAIM.BackgroundColor3 = (name == "AIM") and Config.Menu.Accent2 or Config.Menu.ToggleOff
    for _, obj in ipairs(Scroll:GetChildren()) do
        if obj:IsA("GuiObject") and obj:GetAttribute("Tab") then
            obj.Visible = (obj:GetAttribute("Tab") == name)
        end
    end
    Layout:ApplyLayout()
end
TabESP.Activated:Connect(function() setTab("ESP") end)
TabAIM.Activated:Connect(function() setTab("AIM") end)

-- ================= CONTROLS =================
local function addToggle(label, getter, setter, tab)
    local button = create("TextButton", {
        Size = UDim2.new(1, -5, 0, 36),
        BackgroundColor3 = Config.Menu.ToggleOff,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 12,
    }, Scroll)
    corner(button, 6); stroke(button, Config.Menu.Accent2, 1)
    button:SetAttribute("Tab", tab or "ESP")

    create("TextLabel", {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Config.Menu.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
    }, button)

    local value = create("TextLabel", {
        Position = UDim2.new(1, -53, 0.5, -11),
        Size = UDim2.fromOffset(43, 22),
        BackgroundColor3 = Config.Menu.Accent,
        TextColor3 = Color3.fromRGB(0,0,0),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 13,
    }, button)
    corner(value, 4)

    local function refresh()
        local on = getter()
        value.Text = on and "ON" or "OFF"
        value.BackgroundColor3 = on and Config.Menu.Accent or Color3.fromRGB(70,55,105)
        value.TextColor3 = on and Color3.fromRGB(15,10,25) or Config.Menu.TextDim
    end
    refresh()
    button.Activated:Connect(function()
        setter(not getter()); refresh()
    end)
end

local function addSlider(label, getter, setter, min, max, step, tab)
    local holder = create("Frame", {
        Size = UDim2.new(1, -5, 0, 53),
        BackgroundColor3 = Config.Menu.ToggleOff,
        BorderSizePixel = 0,
        ZIndex = 12,
    }, Scroll)
    corner(holder, 6); stroke(holder, Config.Menu.Accent2, 1)
    holder:SetAttribute("Tab", tab or "ESP")

    create("TextLabel", {
        Position = UDim2.fromOffset(9, 3),
        Size = UDim2.new(0.7, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Config.Menu.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
    }, holder)

    local value = create("TextLabel", {
        Position = UDim2.new(1, -55, 0, 3),
        Size = UDim2.fromOffset(45, 20),
        BackgroundTransparency = 1,
        TextColor3 = Config.Menu.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 13,
    }, holder)

    local bar = create("TextButton", {
        Position = UDim2.fromOffset(10, 31),
        Size = UDim2.new(1, -20, 0, 7),
        BackgroundColor3 = Color3.fromRGB(70, 55, 105),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 13,
    }, holder)
    corner(bar, 5)

    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Config.Menu.Accent,
        BorderSizePixel = 0,
        ZIndex = 14,
    }, bar)
    corner(fill, 5)

    local function refresh()
        local v = getter()
        local alpha = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.fromScale(alpha, 1)
        value.Text = tostring(v)
    end

    local dragging = false
    local function setFromPos(pos)
        local alpha = math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = min + alpha * (max - min)
        v = math.floor(v / step + 0.5) * step
        setter(math.clamp(v, min, max)); refresh()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromPos(input.Position)
        end
    end)
    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            setFromPos(input.Position)
        end
    end)
    refresh()
end

-- ================= ESP TAB =================
addToggle("ESP Enabled", function() return Config.Enabled end, function(v) Config.Enabled = v end, "ESP")
addToggle("Players", function() return Config.Players end, function(v) Config.Players = v end, "ESP")
addToggle("NPC", function() return Config.NPC end, function(v) Config.NPC = v end, "ESP")
addToggle("Box ESP", function() return Config.Box end, function(v) Config.Box = v end, "ESP")
addToggle("Name", function() return Config.Name end, function(v) Config.Name = v end, "ESP")
addToggle("Distance", function() return Config.Distance end, function(v) Config.Distance = v end, "ESP")
addToggle("Health Bar", function() return Config.Health end, function(v) Config.Health = v end, "ESP")
addToggle("Head Dot", function() return Config.HeadDot end, function(v) Config.HeadDot = v end, "ESP")
addToggle("SnapLines", function() return Config.SnapLines end, function(v) Config.SnapLines = v end, "ESP")
addToggle("Through Walls", function() return Config.ThroughWalls end, function(v) Config.ThroughWalls = v end, "ESP")
addSlider("Max Distance", function() return Config.MaxDist end, function(v) Config.MaxDist = v end, 0, 5000, 100, "ESP")
addSlider("Box Scale", function() return Config.BoxScale end, function(v) Config.BoxScale = v end, 0.3, 1, 0.05, "ESP")
addSlider("Text Size", function() return Config.TextSize end, function(v) Config.TextSize = v end, 10, 20, 1, "ESP")

-- ================= AIM TAB =================
addToggle("AIM Enabled", function() return Config.AIM.Enabled end, function(v) Config.AIM.Enabled = v end, "AIM")
addToggle("Auto Aim (always)", function() return Config.AIM.AutoAim end, function(v) Config.AIM.AutoAim = v end, "AIM")
addToggle("Hold to Aim", function() return Config.AIM.HoldKey end, function(v) Config.AIM.HoldKey = v end, "AIM")
addToggle("Wall Check", function() return Config.AIM.WallCheck end, function(v) Config.AIM.WallCheck = v end, "AIM")
addToggle("Team Check", function() return Config.AIM.TeamCheck end, function(v) Config.AIM.TeamCheck = v end, "AIM")
addToggle("Show FOV Circle", function() return Config.AIM.ShowFOV end, function(v) Config.AIM.ShowFOV = v end, "AIM")
addSlider("FOV Radius", function() return Config.AIM.FOV end, function(v) Config.AIM.FOV = v end, 20, 400, 5, "AIM")
addSlider("Smooth (1=max)", function() return Config.AIM.Smooth end, function(v) Config.AIM.Smooth = v end, 0.05, 1, 0.05, "AIM")

do
    local holder = create("TextButton", {
        Size = UDim2.new(1, -5, 0, 36),
        BackgroundColor3 = Config.Menu.ToggleOff,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 12,
    }, Scroll)
    corner(holder, 6); stroke(holder, Config.Menu.Accent2, 1)
    holder:SetAttribute("Tab", "AIM")
    create("TextLabel", {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0.65, 0, 1, 0),
        BackgroundTransparency = 1, Text = "AIM Part (tap = cycle)",
        TextColor3 = Config.Menu.Text, TextSize = 12,
        Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
    }, holder)
    local val = create("TextLabel", {
        Position = UDim2.new(1, -110, 0, 6),
        Size = UDim2.fromOffset(100, 24),
        BackgroundColor3 = Config.Menu.Accent,
        TextColor3 = Color3.fromRGB(15,10,25),
        TextSize = 11, Font = Enum.Font.GothamBold, Text = Config.AIM.Part, ZIndex = 13,
    }, holder)
    corner(val, 4)
    local parts = {"Head", "HumanoidRootPart", "UpperTorso", "Nearest"}
    local idx = 1
    holder.Activated:Connect(function()
        idx = idx % #parts + 1
        Config.AIM.Part = parts[idx]; val.Text = Config.AIM.Part
    end)
end

setTab("ESP")

-- ================= DRAGGING =================
local dragging, dragStart, startPosition, dragInput = false, nil, nil, nil
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPosition = Menu.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        Menu.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
Close.Activated:Connect(function()
    minimized = not minimized
    Menu.Size = minimized and UDim2.fromOffset(MENU_W, 42) or UDim2.fromOffset(MENU_W, MENU_H)
    Close.Text = minimized and "+" or "—"
    for _, obj in ipairs(Menu:GetChildren()) do
        if obj ~= Header and not obj:IsA("UIStroke") then obj.Visible = not minimized end
    end
end)

-- ================= MOBILE TOGGLE LOGIC =================
local lastTap = 0
local function toggleMenuVisible()
    Menu.Visible = not Menu.Visible
end

MenuToggle.Activated:Connect(toggleMenuVisible)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        local now = tick()
        if now - lastTap <= Config.Menu.DoubleTapWindow then
            toggleMenuVisible()
            lastTap = 0
        else
            lastTap = now
        end
    elseif input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenuVisible()
    end
end)

-- ================= ESP =================
local ESP = {}
local function removeESP(model)
    local data = ESP[model]; if not data then return end
    for _, o in pairs(data) do if typeof(o) == "Instance" then o:Destroy() end end
    ESP[model] = nil
end
local function createESP(model)
    if ESP[model] or not model:IsA("Model") or model == LP.Character then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    local head = model:FindFirstChild("Head")
    if not hum or not root or not head then return end
    local data = {}
    data.Highlight = create("Highlight", {
        Adornee = model, FillColor = Config.Color, OutlineColor = Config.Color,
        FillTransparency = 0.85, OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false,
    }, GUI)
    data.Billboard = create("BillboardGui", {
        Adornee = root, Size = UDim2.fromOffset(120,150),
        StudsOffset = Vector3.new(0,1.5,0), AlwaysOnTop = true, Enabled = false,
    }, GUI)
    data.Box = create("Frame", {
        Size = UDim2.fromScale(0.8,0.8), Position = UDim2.fromScale(0.1,0.1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, data.Billboard)
    data.BoxStroke = stroke(data.Box, Config.Color, 1.5)
    data.Name = create("TextLabel", {
        Size = UDim2.new(1,30,0,20), Position = UDim2.new(0,-15,0,-20),
        BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold, TextSize = 13,
    }, data.Billboard)
    data.Distance = create("TextLabel", {
        Size = UDim2.new(1,30,0,18), Position = UDim2.new(0,-15,1,0),
        BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(210,210,210), TextStrokeTransparency = 0,
        Font = Enum.Font.Gotham, TextSize = 11,
    }, data.Billboard)
    data.HealthBG = create("Frame", {
        Size = UDim2.new(0,5,0.8,0), Position = UDim2.new(0,-8,0.1,0),
        BackgroundColor3 = Color3.fromRGB(35,35,35), BorderSizePixel = 0,
    }, data.Billboard)
    data.HealthFG = create("Frame", {
        AnchorPoint = Vector2.new(0,1), Position = UDim2.fromScale(0,1), Size = UDim2.fromScale(1,1),
        BackgroundColor3 = Color3.fromRGB(0,255,0), BorderSizePixel = 0,
    }, data.HealthBG)
    data.HeadDot = create("Frame", {
        Size = UDim2.fromOffset(7,7), Position = UDim2.new(0.5,-3,0.03,0),
        BackgroundColor3 = Config.Color, BorderSizePixel = 0,
    }, data.Billboard)
    corner(data.HeadDot, 20)
    ESP[model] = data
end
local function isPlayerModel(m) return Players:GetPlayerFromCharacter(m) ~= nil end
local function scan()
    if Config.Players then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then createESP(p.Character) end
        end
    end
    if Config.NPC then
        for _, m in ipairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and not isPlayerModel(m) then
                if m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("HumanoidRootPart") then createESP(m) end
            end
        end
    end
end
local scanTimer = 0
RunService.RenderStepped:Connect(function(dt)
    scanTimer += dt
    if scanTimer >= 2 then scanTimer = 0; scan() end
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for model, data in pairs(ESP) do
        if not model.Parent then removeESP(model); continue end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then
            data.Billboard.Enabled = false; data.Highlight.Enabled = false; continue
        end
        local playerModel = isPlayerModel(model)
        local allowed = playerModel and Config.Players or ((not playerModel) and Config.NPC)
        local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
        local visible = Config.Enabled and allowed and (Config.MaxDist == 0 or dist <= Config.MaxDist)
        data.Billboard.Enabled = visible
        data.Highlight.Enabled = visible and Config.ThroughWalls
        if not visible then continue end
        local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        data.Highlight.FillColor = Config.Color; data.Highlight.OutlineColor = Config.Color
        data.Box.Visible = Config.Box; data.BoxStroke.Color = Config.Color
        data.Box.Size = UDim2.fromScale(Config.BoxScale + 0.25, 0.8)
        data.Box.Position = UDim2.fromScale(0.5 - (Config.BoxScale + 0.25)/2, 0.1)
        data.Name.Visible = Config.Name; data.Name.TextSize = Config.TextSize
        local player = Players:GetPlayerFromCharacter(model)
        data.Name.Text = player and player.DisplayName or model.Name
        data.Distance.Visible = Config.Distance
        data.Distance.Text = string.format("%d studs", math.floor(dist))
        data.HealthBG.Visible = Config.Health
        data.HealthFG.Size = UDim2.fromScale(1, hp)
        data.HealthFG.BackgroundColor3 = Color3.fromRGB(math.floor(255*(1-hp)), math.floor(255*hp), 0)
        data.HeadDot.Visible = Config.HeadDot; data.HeadDot.BackgroundColor3 = Config.Color
    end
end)

-- ================= FOV CIRCLE (center) =================
local FOVCircleDrawing = nil
if DrawingLib then
    local ok, c = pcall(DrawingLib.new, "Circle")
    if ok and c then
        FOVCircleDrawing = c
        FOVCircleDrawing.Visible = false
        FOVCircleDrawing.Thickness = 1.5
        FOVCircleDrawing.Color = Config.Menu.Accent
        FOVCircleDrawing.Filled = false
    end
end

local FOVGui = create("Frame", {
    Size = UDim2.fromOffset(2, 2),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Visible = false,
}, GUI)
create("UIStroke", {
    Color = Config.Menu.Accent, Thickness = 1.5, Transparency = 0,
}, FOVGui)
corner(FOVGui, 999)

-- ================= AIM =================
local function isSameTeam(plr)
    if not Config.AIM.TeamCheck then return false end
    if not plr or not plr.Team or not LP.Team then return false end
    return plr.Team == LP.Team
end

local function wallCheck(part)
    if not Config.AIM.WallCheck then return true end
    if not part or not Workspace.CurrentCamera then return false end
    local ok, res = pcall(function()
        local origin = Workspace.CurrentCamera.CFrame.Position
        local dir = part.Position - origin
        local ray = RaycastParams.new()
        ray.FilterDescendantsInstances = {LP.Character}
        ray.FilterType = Enum.RaycastFilterType.Blacklist
        local hit = Workspace:Raycast(origin, dir, ray)
        return hit == nil or hit.Instance == part or hit.Instance:IsDescendantOf(part.Parent)
    end)
    return ok and res or false
end

local function worldToScreen(pos)
    local c = Workspace.CurrentCamera
    if not c then return nil end
    local ok, sp, on = pcall(c.WorldToViewportPoint, c, pos)
    if ok and on then return sp end
    return nil
end

local function getTargetPart(char)
    local name = Config.AIM.Part
    if name == "Nearest" then
        local bestPart, bestD = nil, math.huge
        local c = Workspace.CurrentCamera
        if not c then return nil end
        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") then
                local sp = worldToScreen(p.Position)
                if sp then
                    local d = (sp - c.ViewportSize/2).Magnitude
                    if d < bestD then bestD = d; bestPart = p end
                end
            end
        end
        return bestPart
    end
    return char:FindFirstChild(name) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function findBestTarget()
    local c = Workspace.CurrentCamera
    if not c then return nil end
    local center = c.ViewportSize / 2
    local best, bestDist = nil, math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and not isSameTeam(plr) then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = getTargetPart(char)
                if part and wallCheck(part) then
                    local sp = worldToScreen(part.Position)
                    if sp then
                        local d = (sp - center).Magnitude
                        if d <= Config.AIM.FOV and d < bestDist then best = part; bestDist = d end
                    end
                end
            end
        end
    end
    if Config.NPC then
        for _, model in ipairs(Workspace:GetDescendants()) do
            if model:IsA("Model") and not isPlayerModel(model) then
                local hum = model:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and model:FindFirstChild("HumanoidRootPart") then
                    local part = getTargetPart(model)
                    if part and wallCheck(part) then
                        local sp = worldToScreen(part.Position)
                        if sp then
                            local d = (sp - center).Magnitude
                            if d <= Config.AIM.FOV and d < bestDist then best = part; bestDist = d end
                        end
                    end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    local c = Workspace.CurrentCamera
    if not c then return end
    local center = c.ViewportSize / 2

    if FOVCircleDrawing then
        FOVCircleDrawing.Visible = Config.AIM.ShowFOV and Config.AIM.Enabled
        FOVCircleDrawing.Position = center
        FOVCircleDrawing.Radius = Config.AIM.FOV
        FOVGui.Visible = false
    else
        FOVGui.Visible = Config.AIM.ShowFOV and Config.AIM.Enabled
        FOVGui.Position = UDim2.fromScale(0.5, 0.5)
        FOVGui.AnchorPoint = Vector2.new(0.5, 0.5)
        FOVGui.Size = UDim2.fromOffset(Config.AIM.FOV * 2, Config.AIM.FOV * 2)
    end

    if not Config.AIM.Enabled then return end

    local holdOK = true
    if Config.AIM.HoldKey then
        holdOK = UIS:IsKeyDown(Config.AIM.Key)
              or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end
    if not holdOK and not Config.AIM.AutoAim then return end
    if Config.AIM.HoldKey and not holdOK then return end

    local target = findBestTarget()
    if not target then return end

    local desired = CFrame.lookAt(c.CFrame.Position, target.Position)
    local smooth = math.clamp(Config.AIM.Smooth, 0.02, 1)
    c.CFrame = c.CFrame:Lerp(desired, smooth)
end)

-- ================= PLAYER EVENTS =================
local function connectPlayer(player)
    if player == LP then return end
    player.CharacterAdded:Connect(function(ch)
        task.wait(0.5); createESP(ch)
    end)
    player.CharacterRemoving:Connect(function(ch) removeESP(ch) end)
    if player.Character then createESP(player.Character) end
end
for _, p in ipairs(Players:GetPlayers()) do connectPlayer(p) end
Players.PlayerAdded:Connect(connectPlayer)
Players.PlayerRemoving:Connect(function(p)
    if p.Character then removeESP(p.Character) end
end)

-- ================= FPS =================
local frames, elapsed = 0, 0
RunService.RenderStepped:Connect(function(dt)
    frames += 1; elapsed += dt
    if elapsed >= 0.5 then
        local fps = math.floor(frames / elapsed)
        if Config.ShowWatermark then
            Watermark.Visible = true
            WatermarkText.Text = Config.ShowFPS and ("PynyxDLC | FPS: " .. fps) or "PynyxDLC"
        else Watermark.Visible = false end
        frames = 0; elapsed = 0
    end
end)

-- ================= INIT =================
scan()
setTab("ESP")
print("[PynyxDLC] v0.7.1 loaded")
