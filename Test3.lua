--[[
    PynyxDLC — [FPS] Одно касание
    v0.4: контрастное ч/б меню (2 тапа), полноценный ESP, watermark + FPS
]]

local Config = {
    Watermark = { Show = true, Text = "PynyxDLC", ShowFPS = true },
    ESP = {
        Enabled      = true,
        Box          = true,
        Name         = true,
        Distance     = true,
        Health       = true,
        HeadDot      = true,
        SnapLines    = false,
        MaxDist      = 0,        -- 0 = вся карта
        BoxColor     = Color3.fromRGB(0, 255, 0),
        NameColor    = Color3.fromRGB(255, 255, 255),
        DistColor    = Color3.fromRGB(200, 200, 200),
        Thickness    = 1,
        BoxScale     = 0.55,
        TextSize     = 13,
        Transparency = 0.0,
    },
    Menu = {
        Window = 0.35,
        Open   = false,
        Bg     = Color3.fromRGB(10, 10, 10),      -- чёрный
        Border = Color3.fromRGB(255, 255, 255),   -- белый
        Accent = Color3.fromRGB(255, 255, 255),   -- белый акцент
        TextOn = Color3.fromRGB(255, 255, 255),
        TextOff= Color3.fromRGB(150, 150, 150),
    },
}

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer      = Players.LocalPlayer
local Camera           = Workspace.CurrentCamera

local DrawingLib = (typeof and typeof(Drawing) == "table" and Drawing)
                or rawget(_G, "Drawing") or nil

local function newD(class)
    if not DrawingLib then return nil end
    local ok, obj = pcall(DrawingLib.new, class)
    if ok and obj then obj.Visible = false; return obj end
    return nil
end

local function w2s(pos)
    if not Camera then return nil end
    local ok, sp, on = pcall(Camera.WorldToViewportPoint, Camera, pos)
    if ok and on then return sp end
    return nil
end

local function getChar(plr)
    local c = plr.Character
    if not c then return nil end
    local root = c:FindFirstChild("HumanoidRootPart")
    local hum  = c:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return nil end
    return c, root, hum
end

-- ================= WATERMARK + FPS =================
local Watermark = { bg = nil, text = nil, fps = 0 }

local function buildWatermark()
    if not DrawingLib then return end
    Watermark.bg = newD("Square")
    Watermark.bg.Visible = Config.Watermark.Show
    Watermark.bg.Position = Vector2.new(8, 8)
    Watermark.bg.Size = Vector2.new(150, 22)
    Watermark.bg.Color = Color3.fromRGB(0, 0, 0)
    Watermark.bg.Thickness = 1
    Watermark.bg.Transparency = 0.15

    Watermark.text = newD("Text")
    Watermark.text.Visible = Config.Watermark.Show
    Watermark.text.Position = Vector2.new(14, 12)
    Watermark.text.Size = 13
    Watermark.text.Color = Color3.fromRGB(255, 255, 255)
    Watermark.text.Outline = true
    Watermark.text.Text = Config.Watermark.Text .. " | FPS: 0"
end

local function updateWatermark()
    if not Watermark.text then return end
    local vis = Config.Watermark.Show
    Watermark.text.Visible = vis
    if Watermark.bg then Watermark.bg.Visible = vis end
    if vis then
        local s = Config.Watermark.Text
        if Config.Watermark.ShowFPS then
            s = s .. " | FPS: " .. tostring(math.floor(Watermark.fps))
        end
        Watermark.text.Text = s
    end
end

-- ================= ESP =================
local State = {}

local function ensure(plr)
    if State[plr] then return State[plr] end
    local t = {
        box   = newD("Square"),
        name  = newD("Text"),
        dist  = newD("Text"),
        hpBg  = newD("Square"),
        hpFg  = newD("Square"),
        head  = newD("Circle"),
        line  = newD("Line"),
    }
    if t.box then t.box.Thickness = Config.ESP.Thickness; t.box.Color = Config.ESP.BoxColor end
    if t.name then t.name.Size = Config.ESP.TextSize; t.name.Center = true; t.name.Outline = true; t.name.Color = Config.ESP.NameColor end
    if t.dist then t.dist.Size = Config.ESP.TextSize - 1; t.dist.Center = true; t.dist.Outline = true; t.dist.Color = Config.ESP.DistColor end
    if t.hpBg then t.hpBg.Color = Color3.fromRGB(0,0,0) end
    if t.hpFg then t.hpFg.Color = Color3.fromRGB(0,255,0) end
    if t.head then t.head.Color = Config.ESP.BoxColor; t.head.Thickness = 1; t.head.Filled = true end
    if t.line then t.line.Color = Config.ESP.BoxColor; t.line.Thickness = 1 end
    State[plr] = t
    return t
end

local function hide(t)
    for _, o in pairs(t) do if o then o.Visible = false end end
end

local function applyStyle(t)
    if t.box then
        t.box.Thickness = Config.ESP.Thickness
        t.box.Color = Config.ESP.BoxColor
        t.box.Transparency = Config.ESP.Transparency
    end
    if t.name then t.name.Size = Config.ESP.TextSize; t.name.Color = Config.ESP.NameColor end
    if t.dist then t.dist.Size = Config.ESP.TextSize - 1; t.dist.Color = Config.ESP.DistColor end
    if t.head then t.head.Color = Config.ESP.BoxColor end
    if t.line then t.line.Color = Config.ESP.BoxColor end
end

local function draw(plr, t)
    if not Config.ESP.Enabled then hide(t); return end
    local c, root, hum = getChar(plr)
    if not c then hide(t); return end
    local head = c:FindFirstChild("Head")
    if not head then hide(t); return end

    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
    if Config.ESP.MaxDist > 0 and dist > Config.ESP.MaxDist then hide(t); return end

    local top = head.Position + Vector3.new(0, 0.5, 0)
    local bot = root.Position - Vector3.new(0, 2.5, 0)
    local sTop, sBot = w2s(top), w2s(bot)
    if not sTop or not sBot then hide(t); return end

    local h = math.abs(sBot.Y - sTop.Y)
    local w = h * Config.ESP.BoxScale
    local x = sTop.X - w/2
    local y = sTop.Y

    applyStyle(t)

    if Config.ESP.Box and t.box then
        t.box.Visible = true
        t.box.Position = Vector2.new(x, y)
        t.box.Size = Vector2.new(w, h)
    elseif t.box then t.box.Visible = false end

    if Config.ESP.Name and t.name then
        t.name.Visible = true
        t.name.Position = Vector2.new(sTop.X, y - Config.ESP.TextSize - 3)
        t.name.Text = plr.DisplayName or plr.Name
    elseif t.name then t.name.Visible = false end

    if Config.ESP.Distance and t.dist then
        t.dist.Visible = true
        t.dist.Position = Vector2.new(sTop.X, y + h + 3)
        t.dist.Text = string.format("%dm", math.floor(dist / 3))
    elseif t.dist then t.dist.Visible = false end

    if Config.ESP.Health and t.hpBg and t.hpFg then
        local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        t.hpBg.Visible = true; t.hpBg.Position = Vector2.new(x - 5, y); t.hpBg.Size = Vector2.new(3, h)
        t.hpFg.Visible = true; t.hpFg.Position = Vector2.new(x - 5, y + h*(1-hp)); t.hpFg.Size = Vector2.new(3, h*hp)
        t.hpFg.Color = Color3.fromRGB(math.floor(255*(1-hp)), math.floor(255*hp), 0)
    elseif t.hpBg then
        t.hpBg.Visible = false; if t.hpFg then t.hpFg.Visible = false end
    end

    if Config.ESP.HeadDot and t.head then
        local sHead = w2s(head.Position)
        if sHead then
            t.head.Visible = true
            t.head.Position = sHead
            t.head.Radius = math.max(2, h * 0.04)
        else t.head.Visible = false end
    elseif t.head then t.head.Visible = false end

    if Config.ESP.SnapLines and t.line then
        local vs = Camera.ViewportSize
        t.line.Visible = true
        t.line.From = Vector2.new(vs.X/2, vs.Y)
        t.line.To = Vector2.new(sTop.X, y)
    elseif t.line then t.line.Visible = false end
end

local function runESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            draw(plr, ensure(plr))
        end
    end
end

-- ================= МЕНЮ (ч/б, 2 тапа) =================
local Menu = {
    open = false,
    frame = nil, border = nil, title = nil, divider = nil, hint = nil,
    toggles = {}, sliders = {},
    X = 0, Y = 0, W = 280,
}

local function isInRect(rect, pos)
    return pos.X >= rect.x and pos.X <= rect.x + rect.w
       and pos.Y >= rect.y and pos.Y <= rect.y + rect.h
end

local function buildMenu()
    if not DrawingLib then
        warn("[PynyxDLC] Drawing API недоступен — меню/ESP не отрисуются.")
        return
    end
    local vs = Camera.ViewportSize
    local W = Menu.W
    local X = vs.X - W - 16
    local Y = 90
    Menu.X, Menu.Y = X, Y

    -- фон
    Menu.frame = newD("Square")
    Menu.frame.Visible = false
    Menu.frame.Position = Vector2.new(X, Y)
    Menu.frame.Size = Vector2.new(W, 40)
    Menu.frame.Color = Config.Menu.Bg
    Menu.frame.Thickness = 0
    Menu.frame.Transparency = 0
    Menu.frame.Filled = true

    -- рамка
    Menu.border = newD("Square")
    Menu.border.Visible = false
    Menu.border.Position = Vector2.new(X, Y)
    Menu.border.Size = Vector2.new(W, 40)
    Menu.border.Color = Config.Menu.Border
    Menu.border.Thickness = 2
    Menu.border.Transparency = 0
    Menu.border.Filled = false

    -- заголовок
    Menu.title = newD("Text")
    Menu.title.Visible = false
    Menu.title.Position = Vector2.new(X + 12, Y + 10)
    Menu.title.Text = "PYNYXDLC // ESP"
    Menu.title.Size = 15
    Menu.title.Color = Config.Menu.Accent
    Menu.title.Outline = true

    Menu.hint = newD("Text")
    Menu.hint.Visible = false
    Menu.hint.Position = Vector2.new(X + W - 110, Y + 11)
    Menu.hint.Text = "2x tap = close"
    Menu.hint.Size = 11
    Menu.hint.Color = Color3.fromRGB(160,160,160)
    Menu.hint.Outline = true

    -- разделитель
    Menu.divider = newD("Square")
    Menu.divider.Visible = false
    Menu.divider.Position = Vector2.new(X + 10, Y + 32)
    Menu.divider.Size = Vector2.new(W - 20, 1)
    Menu.divider.Color = Color3.fromRGB(255, 255, 255)
    Menu.divider.Thickness = 0
    Menu.divider.Filled = true
    Menu.divider.Transparency = 0.4

    local cy = Y + 42

    local function addToggle(label, get, set)
        local box = newD("Square")
        box.Visible = false
        box.Position = Vector2.new(X + 12, cy + 4)
        box.Size = Vector2.new(16, 16)
        box.Thickness = 2
        box.Color = Color3.fromRGB(255, 255, 255)
        box.Filled = false
        box.Transparency = 0

        local fill = newD("Square")
        fill.Visible = false
        fill.Position = Vector2.new(X + 16, cy + 8)
        fill.Size = Vector2.new(8, 8)
        fill.Thickness = 0
        fill.Color = Color3.fromRGB(255, 255, 255)
        fill.Filled = true
        fill.Transparency = 0

        local txt = newD("Text")
        txt.Visible = false
        txt.Position = Vector2.new(X + 38, cy + 4)
        txt.Size = 14
        txt.Color = Color3.fromRGB(255, 255, 255)
        txt.Outline = true
        txt.Text = label

        local val = newD("Text")
        val.Visible = false
        val.Position = Vector2.new(X + W - 44, cy + 4)
        val.Size = 13
        val.Color = Color3.fromRGB(255, 255, 255)
        val.Outline = true
        val.Text = get() and "ON" or "OFF"

        table.insert(Menu.toggles, {
            box=box, fill=fill, txt=txt, val=val,
            rect={ x=X+8, y=cy, w=W-16, h=24 },
            get=get, set=set
        })
        cy = cy + 28
    end

    local function addSlider(label, get, set, min, max, step, fmt)
        local lbl = newD("Text")
        lbl.Visible = false
        lbl.Position = Vector2.new(X + 12, cy)
        lbl.Size = 13
        lbl.Color = Color3.fromRGB(255, 255, 255)
        lbl.Outline = true
        lbl.Text = label

        local valTxt = newD("Text")
        valTxt.Visible = false
        valTxt.Position = Vector2.new(X + W - 60, cy)
        valTxt.Size = 12
        valTxt.Color = Color3.fromRGB(255, 255, 255)
        valTxt.Outline = true
        valTxt.Text = fmt(get())

        local barBg = newD("Square")
        barBg.Visible = false
        barBg.Position = Vector2.new(X + 12, cy + 18)
        barBg.Size = Vector2.new(W - 24, 8)
        barBg.Thickness = 1
        barBg.Color = Color3.fromRGB(90, 90, 90)
        barBg.Filled = true
        barBg.Transparency = 0.2

        local barFg = newD("Square")
        barFg.Visible = false
        barFg.Position = Vector2.new(X + 12, cy + 18)
        barFg.Size = Vector2.new(0, 8)
        barFg.Thickness = 0
        barFg.Color = Color3.fromRGB(255, 255, 255)
        barFg.Filled = true
        barFg.Transparency = 0

        table.insert(Menu.sliders, {
            lbl=lbl, valTxt=valTxt, barBg=barBg, barFg=barFg,
            rect={ x=X+12, y=cy+14, w=W-24, h=16 },
            get=get, set=set, min=min, max=max, step=step, fmt=fmt
        })
        cy = cy + 36
    end

    -- === функции ESP ===
    addToggle("ESP Enabled", function() return Config.ESP.Enabled end,  function(v) Config.ESP.Enabled = v end)
    addToggle("Box",         function() return Config.ESP.Box end,      function(v) Config.ESP.Box = v end)
    addToggle("Name",        function() return Config.ESP.Name end,     function(v) Config.ESP.Name = v end)
    addToggle("Distance",    function() return Config.ESP.Distance end, function(v) Config.ESP.Distance = v end)
    addToggle("Health",      function() return Config.ESP.Health end,   function(v) Config.ESP.Health = v end)
    addToggle("HeadDot",     function() return Config.ESP.HeadDot end,  function(v) Config.ESP.HeadDot = v end)
    addToggle("SnapLines",   function() return Config.ESP.SnapLines end,function(v) Config.ESP.SnapLines = v end)

    addSlider("Thickness",    function() return Config.ESP.Thickness end,    function(v) Config.ESP.Thickness = v end,    1, 5, 1, function(v) return tostring(v) end)
    addSlider("Text Size",    function() return Config.ESP.TextSize end,     function(v) Config.ESP.TextSize = v end,     10, 20, 1, function(v) return tostring(v) end)
    addSlider("Box Scale",    function() return Config.ESP.BoxScale end,     function(v) Config.ESP.BoxScale = v end,     0.3, 0.9, 0.05, function(v) return string.format("%.2f", v) end)
    addSlider("Max Dist",     function() return Config.ESP.MaxDist end,      function(v) Config.ESP.MaxDist = v end,      0, 5000, 100, function(v) return v == 0 and "INF" or tostring(math.floor(v)) end)
    addSlider("Transparency", function() return Config.ESP.Transparency end, function(v) Config.ESP.Transparency = v end, 0, 0.9, 0.05, function(v) return string.format("%.2f", v) end)

    local H = (cy + 10) - Y
    Menu.frame.Size = Vector2.new(W, H)
    Menu.border.Size = Vector2.new(W, H)
end

local function setMenuVisible(vis)
    if not Menu.frame then return end
    Menu.frame.Visible = vis
    Menu.border.Visible = vis
    Menu.title.Visible = vis
    Menu.hint.Visible = vis
    Menu.divider.Visible = vis
    for _, t in ipairs(Menu.toggles) do
        t.box.Visible = vis; t.fill.Visible = vis; t.txt.Visible = vis; t.val.Visible = vis
    end
    for _, s in ipairs(Menu.sliders) do
        s.lbl.Visible = vis; s.valTxt.Visible = vis; s.barBg.Visible = vis; s.barFg.Visible = vis
    end
end

local function refreshMenuValues()
    if not Menu.open then return end
    for _, t in ipairs(Menu.toggles) do
        local on = t.get()
        t.val.Text = on and "ON" or "OFF"
        t.val.Color = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 140, 140)
        t.fill.Visible = on
        t.txt.Color = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
    end
    for _, s in ipairs(Menu.sliders) do
        local v = s.get()
        local k = (v - s.min) / (s.max - s.min)
        k = math.clamp(k, 0, 1)
        s.barFg.Size = Vector2.new((Menu.W - 24) * k, 8)
        s.valTxt.Text = s.fmt(v)
    end
end

local function toggleMenu()
    Menu.open = not Menu.open
    setMenuVisible(Menu.open)
    if Menu.open then refreshMenuValues() end
end

-- ================= INPUT =================
local lastTap = 0

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        local now = tick()
        if now - lastTap <= Config.Menu.Window then
            toggleMenu()
            lastTap = 0
            return
        end
        lastTap = now

        if Menu.open then
            local p = input.Position
            for _, t in ipairs(Menu.toggles) do
                if isInRect(t.rect, p) then
                    t.set(not t.get())
                    refreshMenuValues()
                    return
                end
            end
            for _, s in ipairs(Menu.sliders) do
                if isInRect(s.rect, p) then
                    local lx = math.clamp(p.X - s.rect.x, 0, s.rect.w)
                    local v = s.min + (s.max - s.min) * (lx / s.rect.w)
                    v = math.floor(v / s.step + 0.5) * s.step
                    s.set(math.clamp(v, s.min, s.max))
                    refreshMenuValues()
                    return
                end
            end
        end
    elseif input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end)

UserInputService.InputChanged:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch and Menu.open then
        local p = input.Position
        for _, s in ipairs(Menu.sliders) do
            if isInRect(s.rect, p) then
                local lx = math.clamp(p.X - s.rect.x, 0, s.rect.w)
                local v = s.min + (s.max - s.min) * (lx / s.rect.w)
                v = math.floor(v / s.step + 0.5) * s.step
                s.set(math.clamp(v, s.min, s.max))
                refreshMenuValues()
                return
            end
        end
    end
end)

-- ================= LOOP =================
buildWatermark()
buildMenu()
updateWatermark()

local lastFps = tick()
local frames = 0

RunService.RenderStepped:Connect(function()
    frames = frames + 1
    local now = tick()
    if now - lastFps >= 0.25 then
        Watermark.fps = frames / (now - lastFps)
        frames = 0
        lastFps = now
        updateWatermark()
    end

    local ok, err = pcall(runESP)
    if not ok then warn("[ESP] " .. tostring(err)) end
    refreshMenuValues()
end)

print("[PynyxDLC] v0.4 loaded — contrast menu + ESP")
