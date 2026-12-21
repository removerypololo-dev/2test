--[[
    PynyxDLC — [FPS] Одно касание
    v0.3: watermark (PynyxDLC + FPS), полноценный ESP с гибкой настройкой
    Меню: двойной тап по экрану
]]

local Config = {
    Watermark = { Show = true, Text = "PynyxDLC", ShowFPS = true },
    ESP = {
        Enabled     = true,
        Box         = true,
        Name        = true,
        Distance    = true,
        Health      = true,
        HeadDot     = true,
        SnapLines   = false,
        MaxDist     = 0,        -- 0 = вся карта
        BoxColor    = Color3.fromRGB(0, 255, 0),
        NameColor   = Color3.fromRGB(255, 255, 255),
        DistColor   = Color3.fromRGB(200, 200, 200),
        Thickness   = 1,
        BoxScale    = 0.55,     -- ширина бокса = высота * BoxScale
        TextSize    = 13,
        Transparency= 0.0,
    },
    Menu = { Window = 0.35, Open = false, BgColor = Color3.fromRGB(20,20,25), Accent = Color3.fromRGB(80,160,255) },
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
local Watermark = { bg = nil, text = nil, fps = 0, acc = 0, count = 0 }

local function buildWatermark()
    if not DrawingLib then return end
    local vs = Camera.ViewportSize
    Watermark.bg = newD("Square")
    Watermark.bg.Visible = Config.Watermark.Show
    Watermark.bg.Position = Vector2.new(8, 8)
    Watermark.bg.Size = Vector2.new(170, 24)
    Watermark.bg.Color = Color3.fromRGB(15, 15, 20)
    Watermark.bg.Thickness = 1
    Watermark.bg.Transparency = 0.2

    Watermark.text = newD("Text")
    Watermark.text.Visible = Config.Watermark.Show
    Watermark.text.Position = Vector2.new(14, 13)
    Watermark.text.Size = 14
    Watermark.text.Color = Config.Menu.Accent
    Watermark.text.Outline = true
    Watermark.text.Text = Config.Watermark.Text .. " | FPS: 0"
end

local function updateWatermark()
    if not Watermark.text then return end
    Watermark.text.Visible = Config.Watermark.Show
    if Watermark.bg then Watermark.bg.Visible = Config.Watermark.Show end
    if Config.Watermark.Show then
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

-- ================= МЕНЮ (большая панель, 2 тапа) =================
local Menu = { open = false, frame = nil, title = nil, controls = {}, sliders = {} }

local function addToggle(label, key, default)
    table.insert(Menu.controls, { type = "toggle", label = label, key = key })
end

local function addSlider(label, key, min, max, step, default)
    table.insert(Menu.sliders, { label = label, key = key, min = min, max = max, step = step, val = default })
end

local function buildMenu()
    if not DrawingLib then
        warn("[main] Drawing API недоступен — меню/ESP не отрисуются.")
        return
    end
    local vs = Camera.ViewportSize
    local W, H = 240, 360
    local X, Y = vs.X - W - 12, 60

    Menu.frame = newD("Square")
    Menu.frame.Visible = false
    Menu.frame.Position = Vector2.new(X, Y)
    Menu.frame.Size = Vector2.new(W, H)
    Menu.frame.Color = Config.Menu.BgColor
    Menu.frame.Thickness = 1
    Menu.frame.Transparency = 0.1

    Menu.title = newD("Text")
    Menu.title.Visible = false
    Menu.title.Position = Vector2.new(X + 10, Y + 6)
    Menu.title.Text = "PynyxDLC | ESP Settings"
    Menu.title.Size = 14
    Menu.title.Color = Config.Menu.Accent
    Menu.title.Outline = true

    local cy = Y + 30

    local function addToggle(label, get, set)
        local bg = newD("Square"); bg.Visible = false; bg.Position = Vector2.new(X + 10, cy); bg.Size = Vector2.new(18, 18)
        bg.Color = Color3.fromRGB(40,40,50); bg.Thickness = 1
        local txt = newD("Text"); txt.Visible = false; txt.Position = Vector2.new(X + 32, cy + 1); txt.Size = 13; txt.Outline = true; txt.Color = Color3.fromRGB(230,230,230); txt.Text = label
        local val = newD("Text"); val.Visible = false; val.Position = Vector2.new(X + W - 40, cy + 1); val.Size = 13; val.Outline = true; val.Color = Config.Menu.Accent; val.Text = get() and "ON" or "OFF"
        table.insert(Menu.controls, { bg=bg, txt=txt, val=val, rect=Rect.new(X+10, cy, W-20, 18), get=get, set=set })
        cy = cy + 24
    end

    addToggle("ESP Enabled", function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end)
    addToggle("Box",         function() return Config.ESP.Box end,     function(v) Config.ESP.Box = v end)
    addToggle("Name",        function() return Config.ESP.Name end,    function(v) Config.ESP.Name = v end)
    addToggle("Distance",    function() return Config.ESP.Distance end,function(v) Config.ESP.Distance = v end)
    addToggle("Health",      function() return Config.ESP.Health end,  function(v) Config.ESP.Health = v end)
    addToggle("HeadDot",     function() return Config.ESP.HeadDot end, function(v) Config.ESP.HeadDot = v end)
    addToggle("SnapLines",   function() return Config.ESP.SnapLines end, function(v) Config.ESP.SnapLines = v end)

    -- sliders: Thickness, TextSize, BoxScale, MaxDist, Transparency
    local function addSlider(label, get, set, min, max, step, fmt)
        local lbl = newD("Text"); lbl.Visible = false; lbl.Position = Vector2.new(X + 10, cy); lbl.Size = 13; lbl.Outline = true; lbl.Color = Color3.fromRGB(230,230,230); lbl.Text = label
        local barBg = newD("Square"); barBg.Visible = false; barBg.Position = Vector2.new(X + 10, cy + 18); barBg.Size = Vector2.new(W - 20, 8); barBg.Color = Color3.fromRGB(40,40,50); barBg.Thickness = 1
        local barFg = newD("Square"); barFg.Visible = false; barFg.Position = Vector2.new(X + 10, cy + 18); barFg.Size = Vector2.new(0, 8); barFg.Color = Config.Menu.Accent; barFg.Thickness = 0
        local valTxt = newD("Text"); valTxt.Visible = false; valTxt.Position = Vector2.new(X + W - 60, cy); valTxt.Size = 12; valTxt.Outline = true; valTxt.Color = Config.Menu.Accent; valTxt.Text = fmt(get())
        table.insert(Menu.sliders, { label=lbl, barBg=barBg, barFg=barFg, valTxt=valTxt, rect=Rect.new(X+10, cy+14, W-20, 16), get=get, set=set, min=min, max=max, step=step, fmt=fmt })
        cy = cy + 34
    end

    addSlider("Thickness",    function() return Config.ESP.Thickness end,    function(v) Config.ESP.Thickness = v end, 1, 5, 1, function(v) return tostring(v) end)
    addSlider("Text Size",    function() return Config.ESP.TextSize end,     function(v) Config.ESP.TextSize = v end, 10, 20, 1, function(v) return tostring(v) end)
    addSlider("Box Scale",    function() return Config.ESP.BoxScale end,     function(v) Config.ESP.BoxScale = v end, 0.3, 0.9, 0.05, function(v) return string.format("%.2f", v) end)
    addSlider("Max Dist",     function() return Config.ESP.MaxDist end,      function(v) Config.ESP.MaxDist = v end, 0, 5000, 100, function(v) return v == 0 and "∞" or tostring(math.floor(v)) end)
    addSlider("Transparency", function() return Config.ESP.Transparency end, function(v) Config.ESP.Transparency = v end, 0, 0.9, 0.05, function(v) return string.format("%.2f", v) end)

    Menu.height = cy - Y + 10
    Menu.frame.Size = Vector2.new(W, Menu.height)
end

local function refreshMenu()
    if not Menu.frame then return end
    Menu.frame.Visible = Menu.open
    Menu.title.Visible = Menu.open
    for _, c in ipairs(Menu.controls) do
        if c.bg then c.bg.Visible = Menu.open end
        if c.txt then c.txt.Visible = Menu.open end
        if c.val then c.val.Visible = Menu.open end
    end
    for _, s in ipairs(Menu.sliders) do
        if s.label then s.label.Visible = Menu.open end
        if s.barBg then s.barBg.Visible = Menu.open end
        if s.barFg then s.barFg.Visible = Menu.open end
        if s.valTxt then s.valTxt.Visible = Menu.open end
    end
end

local function updateMenuValues()
    if not Menu.open then return end
    for _, c in ipairs(Menu.controls) do
        if c.val then c.val.Text = c.get() and "ON" or "OFF" end
        if c.bg then c.bg.Color = c.get() and Config.Menu.Accent or Color3.fromRGB(40,40,50) end
    end
    for _, s in ipairs(Menu.sliders) do
        local v = s.get()
        local t = (v - s.min) / (s.max - s.min)
        t = math.clamp(t, 0, 1)
        if s.barFg then s.barFg.Size = Vector2.new((Menu.frame.Size.X - 20) * t, 8) end
        if s.valTxt then s.valTxt.Text = s.fmt(v) end
    end
end

local function toggleMenu()
    Menu.open = not Menu.open
    refreshMenu()
    updateMenuValues()
end

-- ================= INPUT =================
local lastTap = 0
local function isInRect(rect, pos)
    return pos.X >= rect.X and pos.X <= rect.X + rect.Width and pos.Y >= rect.Y and pos.Y <= rect.Y + rect.Height
end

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
        if Menu.open and Menu.frame then
            local p = input.Position
            for _, c in ipairs(Menu.controls) do
                if isInRect(c.rect, p) then
                    c.set(not c.get())
                    updateMenuValues()
                    return
                end
            end
            for _, s in ipairs(Menu.sliders) do
                if isInRect(s.rect, p) then
                    local localX = math.clamp(p.X - s.rect.X, 0, s.rect.Width)
                    local v = s.min + (s.max - s.min) * (localX / s.rect.Width)
                    v = math.floor(v / s.step + 0.5) * s.step
                    s.set(math.clamp(v, s.min, s.max))
                    updateMenuValues()
                    return
                end
            end
        end
    elseif input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end)

-- перетаскивание слайдера
UserInputService.InputChanged:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch and Menu.open then
        local p = input.Position
        for _, s in ipairs(Menu.sliders) do
            if isInRect(s.rect, p) then
                local localX = math.clamp(p.X - s.rect.X, 0, s.rect.Width)
                local v = s.min + (s.max - s.min) * (localX / s.rect.Width)
                v = math.floor(v / s.step + 0.5) * s.step
                s.set(math.clamp(v, s.min, s.max))
                updateMenuValues()
                return
            end
        end
    end
end)

-- ================= LOOP =================
buildWatermark()
buildMenu()
refreshMenu()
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
    updateMenuValues()
end)

print("[PynyxDLC] v0.3 loaded — watermark + ESP + menu")
