local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Lib = {}
Lib.__index = Lib

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local Theme = {
    Accent = rgb(52, 120, 246),
    Rounding = 16,
    BackgroundDim = 0.55,
    ModuleDividers = true,
    AnimateLines = true,
    AnimationSpeed = 1.3,
    Scale = 1,
    PatternStep = 12,
    PatternFps = 20,
    Font = Enum.Font.BuilderSansMedium,
    FontBold = Enum.Font.BuilderSansBold,
    Panels = { Color = rgb(31, 34, 40), Opacity = 0.45, Background = "Flow", LineOpacity = 0.5 },
    Cards = { Color = rgb(23, 25, 30), Opacity = 0.85, Background = "None", LineOpacity = 0.5 },
    TabBar = { Color = rgb(23, 25, 30), Opacity = 0.5, Background = "Flow", LineOpacity = 0.5 },
}
Lib.Theme = Theme

local C = {
    Text = rgb(242, 244, 248),
    TextRow = rgb(208, 213, 224),
    Muted = rgb(168, 174, 186),
    Surface = rgb(42, 46, 54),
    SurfaceHover = rgb(52, 57, 69),
    SwitchOff = rgb(58, 63, 74),
    Knob = rgb(245, 246, 248),
    Popup = rgb(33, 37, 42),
    White = rgb(255, 255, 255),
    Black = rgb(0, 0, 0),
}

local SIZE = { Module = 16, Category = 17, Title = 24, Small = 13 }

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function lerp(a, b, t) return a + (b - a) * t end
local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function easeOut(t) local inv = 1 - t return 1 - inv * inv * inv end
local function accentHover() return Theme.Accent:Lerp(C.White, 0.2) end
local function tr(alpha) return 1 - alpha end

local function corner(parent, r)
    return new("UICorner", { CornerRadius = (r == "full") and UDim.new(1, 0) or UDim.new(0, r) }, parent)
end

local function stroke(parent, color, alpha, thickness)
    return new("UIStroke", {
        Color = color, Transparency = tr(alpha), Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function textWidth(text, size, font)
    return TextService:GetTextSize(text, size, font or Theme.Font, Vector2.new(100000, 100000)).X
end

local function hoverFor(obj)

    local h = { on = false }
    obj.MouseEnter:Connect(function() h.on = true end)
    obj.MouseLeave:Connect(function() h.on = false end)
    return h
end

local function smooth(from, to, dt, speed)
    return from + (to - from) * (1 - math.exp(-speed * math.max(0, dt)))
end

local function makeText(parent, o)
    local t = {}
    local size = o.size or SIZE.Module
    local font = o.font or Theme.Font
    local props = {
        BackgroundTransparency = 1,
        Text = o.text or "",
        TextSize = size,
        Font = font,
        TextColor3 = o.color or C.Text,
        TextXAlignment = o.ax or Enum.TextXAlignment.Left,
        TextYAlignment = o.ay or Enum.TextYAlignment.Center,
        TextWrapped = o.wrap or false,
        TextTruncate = o.truncate or Enum.TextTruncate.None,
        Position = o.pos or UDim2.new(0, 0, 0, 0),
        Size = o.sz or UDim2.new(1, 0, 1, 0),
        AnchorPoint = o.anchor or Vector2.new(0, 0),
        ZIndex = o.z or 1,
        Active = false,
    }
    if o.guard then
        local sp = {}
        for k, v in pairs(props) do sp[k] = v end
        sp.TextColor3 = C.Black
        sp.TextTransparency = 0.451
        sp.ZIndex = (o.z or 1) - 1 > 0 and (o.z or 1) - 1 or 1
        sp.Position = props.Position + UDim2.fromOffset(1, 1)
        t.shadow = new("TextLabel", sp, parent)
    end
    t.main = new("TextLabel", props, parent)
    function t.setText(s) t.main.Text = s if t.shadow then t.shadow.Text = s end end
    function t.setColor(c) t.main.TextColor3 = c end
    function t.setTransparency(v)
        t.main.TextTransparency = v
        if t.shadow then t.shadow.TextTransparency = lerp(0.451, 1, v) end
    end
    function t.setVisible(v) t.main.Visible = v if t.shadow then t.shadow.Visible = v end end
    return t
end

local Draw = {}

function Draw.line(parent, x1, y1, x2, y2, th, color, alpha, store)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    local f = new("Frame", {
        BackgroundColor3 = color, BackgroundTransparency = tr(alpha or 1), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
        Size = UDim2.fromOffset(len + 0.5, th),
        Rotation = math.deg(math.atan2(dy, dx)),
    }, parent)
    if store then store[#store + 1] = { f, "fill" } end
    return f
end

function Draw.circle(parent, cx, cy, r, color, thickness, store)

    local f = new("Frame", {
        BackgroundTransparency = thickness and 1 or 0, BackgroundColor3 = color, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy),
        Size = UDim2.fromOffset(r * 2, r * 2),
    }, parent)
    corner(f, "full")
    if thickness then
        local s = new("UIStroke", { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
        if store then store[#store + 1] = { s, "stroke" } end
    elseif store then
        store[#store + 1] = { f, "fill" }
    end
    return f
end

function Draw.rect(parent, x, y, w, h, color, thickness, radius, store)
    local f = new("Frame", {
        BackgroundTransparency = thickness and 1 or 0, BackgroundColor3 = color, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
    }, parent)
    if radius and radius > 0 then corner(f, radius) end
    if thickness then
        local s = new("UIStroke", { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
        if store then store[#store + 1] = { s, "stroke" } end
    elseif store then
        store[#store + 1] = { f, "fill" }
    end
    return f
end

local function recolor(store, color)
    for _, p in ipairs(store) do
        if p[2] == "stroke" then p[1].Color = color else p[1].BackgroundColor3 = color end
    end
end

local Icons = {}

Icons.crosshair = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    Draw.circle(p, cx, cy, r * 0.62, col, t, st)
    Draw.line(p, cx, cy - r, cx, cy - r * 0.35, t, col, 1, st)
    Draw.line(p, cx, cy + r * 0.35, cx, cy + r, t, col, 1, st)
    Draw.line(p, cx - r, cy, cx - r * 0.35, cy, t, col, 1, st)
    Draw.line(p, cx + r * 0.35, cy, cx + r, cy, t, col, 1, st)
end

Icons.move = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    local head = r * 0.42
    local shaft = r - head * 0.8
    Draw.line(p, cx - shaft, cy, cx + shaft, cy, t, col, 1, st)
    Draw.line(p, cx, cy - shaft, cx, cy + shaft, t, col, 1, st)
    for _, d in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
        local tipx, tipy = cx + d[1] * r, cy + d[2] * r
        local bx, by = tipx - d[1] * head, tipy - d[2] * head
        Draw.line(p, tipx, tipy, bx - d[2] * head, by + d[1] * head, t, col, 1, st)
        Draw.line(p, tipx, tipy, bx + d[2] * head, by - d[1] * head, t, col, 1, st)
    end
end

Icons.grid = function(p, r, col, st)
    local cx, cy = 12, 12
    local g, c = r * 0.18, r * 0.8
    Draw.rect(p, cx - c, cy - c, c - g, c - g, col, nil, 1.5, st)
    Draw.rect(p, cx + g, cy - c, c - g, c - g, col, nil, 1.5, st)
    Draw.rect(p, cx - c, cy + g, c - g, c - g, col, nil, 1.5, st)
    Draw.rect(p, cx + g, cy + g, c - g, c - g, col, nil, 1.5, st)
end

Icons.ring = function(p, r, col, st)
    Draw.circle(p, 12, 12, r * 0.62, col, r * 0.42, st)
end

Icons.eye = function(p, r, col, st)
    local f = new("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, 12),
        Size = UDim2.fromOffset(r * 2, r * 1.25),
    }, p)
    corner(f, "full")
    st[#st + 1] = { new("UIStroke", { Color = col, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f), "stroke" }
    Draw.circle(p, 12, 12, r * 0.3, col, nil, st)
end

Icons.monitor = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    Draw.rect(p, cx - r, cy - r * 0.8, r * 2, r * 1.2, col, t, 2, st)
    Draw.line(p, cx, cy + r * 0.4, cx, cy + r * 0.8, t, col, 1, st)
    Draw.line(p, cx - r * 0.5, cy + r * 0.85, cx + r * 0.5, cy + r * 0.85, t, col, 1, st)
end

Icons.papyrus = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    local rollW, rollH, sheetH = r * 0.36, r * 0.85, r * 0.62
    Draw.rect(p, cx - r, cy - rollH, rollW, rollH * 2, col, t, rollW * 0.5, st)
    Draw.rect(p, cx + r - rollW, cy - rollH, rollW, rollH * 2, col, t, rollW * 0.5, st)
    Draw.line(p, cx - r + rollW, cy - sheetH, cx + r - rollW, cy - sheetH, t, col, 1, st)
    Draw.line(p, cx - r + rollW, cy + sheetH, cx + r - rollW, cy + sheetH, t, col, 1, st)
    Draw.line(p, cx - r * 0.3, cy - r * 0.15, cx + r * 0.3, cy - r * 0.15, t, col, 1, st)
    Draw.line(p, cx - r * 0.3, cy + r * 0.22, cx + r * 0.12, cy + r * 0.22, t, col, 1, st)
end

Icons.house = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    Draw.line(p, cx - r, cy - r * 0.05, cx, cy - r * 0.95, t, col, 1, st)
    Draw.line(p, cx, cy - r * 0.95, cx + r, cy - r * 0.05, t, col, 1, st)
    Draw.rect(p, cx - r * 0.7, cy - r * 0.3, r * 1.4, r * 1.15, col, t, 0, st)
    Draw.rect(p, cx - r * 0.2, cy + r * 0.25, r * 0.4, r * 0.6, col, nil, 0, st)
end

Icons.ankh = function(p, r, col, st)
    local cx, cy, t = 12, 12, 1.5
    local barY = cy - r * 0.15
    local loop = new("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy - r * 0.55), Size = UDim2.fromOffset(r * 1.0, r * 0.95),
    }, p)
    corner(loop, "full")
    st[#st + 1] = { new("UIStroke", { Color = col, Thickness = t, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, loop), "stroke" }
    Draw.line(p, cx - r * 0.72, barY, cx + r * 0.72, barY, t, col, 1, st)
    Draw.line(p, cx, barY, cx, cy + r, t, col, 1, st)
end

Icons.chevron = function(p, r, col, st)
    Draw.line(p, 12 - r, 12 + r * 0.25, 12, 12 - r * 0.25, 1.6, col, 1, st)
    Draw.line(p, 12, 12 - r * 0.25, 12 + r, 12 + r * 0.25, 1.6, col, 1, st)
end

Icons.magnifier = function(p, r, col, st)
    local cx, cy = 12, 12
    Draw.circle(p, cx - r * 0.15, cy - r * 0.15, r * 0.62, col, 1.6, st)
    Draw.line(p, cx + r * 0.3, cy + r * 0.3, cx + r, cy + r, 1.8, col, 1, st)
end

local function makeIcon(parent, name, r, color)
    local holder = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5),
    }, parent)
    local store = {}
    local fn = Icons[name] or Icons.ankh
    fn(holder, r, color, store)
    return { holder = holder, store = store, setColor = function(c) recolor(store, c) end }
end

local function chevronGlyph(parent, kind, r, color, th)

    local holder = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5),
    }, parent)
    local st = {}
    th = th or 2
    if kind == "left" then
        Draw.line(holder, 12 + r * 0.5, 12 - r, 12 - r * 0.5, 12, th, color, 1, st)
        Draw.line(holder, 12 - r * 0.5, 12, 12 + r * 0.5, 12 + r, th, color, 1, st)
    elseif kind == "right" then
        Draw.line(holder, 12 - r * 0.5, 12 - r, 12 + r * 0.5, 12, th, color, 1, st)
        Draw.line(holder, 12 + r * 0.5, 12, 12 - r * 0.5, 12 + r, th, color, 1, st)
    elseif kind == "up" then
        Draw.line(holder, 12 - r, 12 + r * 0.5, 12, 12 - r * 0.5, 1.6, color, 1, st)
        Draw.line(holder, 12, 12 - r * 0.5, 12 + r, 12 + r * 0.5, 1.6, color, 1, st)
    else
        Draw.line(holder, 12 - r, 12 - r * 0.5, 12, 12 + r * 0.5, 1.6, color, 1, st)
        Draw.line(holder, 12, 12 + r * 0.5, 12 + r, 12 - r * 0.5, 1.6, color, 1, st)
    end
    return holder, st
end

local function checkGlyph(parent, r, color)
    local holder = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5),
    }, parent)
    Draw.line(holder, 12 - r, 12, 12 - r * 0.3, 12 + r * 0.7, 1.8, color, 1)
    Draw.line(holder, 12 - r * 0.3, 12 + r * 0.7, 12 + r, 12 - r * 0.7, 1.8, color, 1)
    return holder
end

local Pattern = {}
Pattern.__index = Pattern

function Pattern.new(parent, surface, banner)
    local self = setmetatable({}, Pattern)
    self.surface = surface
    self.container = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true, ZIndex = 1, Active = false,
    }, parent)
    self.pool = {}
    self.used = 0
    self.lastUpdate = 0
    return self
end

function Pattern:_seg(x1, y1, x2, y2, fade, color, alpha)
    self.used = self.used + 1
    local f = self.pool[self.used]
    if not f then
        f = new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color }, self.container)
        self.pool[self.used] = f
    end
    local dx, dy = x2 - x1, y2 - y1
    f.Visible = true
    f.BackgroundColor3 = color
    f.BackgroundTransparency = tr(alpha * fade)
    f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 0.6, 1)
    f.Rotation = math.deg(math.atan2(dy, dx))
end

function Pattern:update(force)
    local s = self.surface
    if s.Background == "None" or not s.Background then
        for i = 1, #self.pool do self.pool[i].Visible = false end
        return
    end
    local now = os.clock()
    if not force and Theme.AnimateLines and now - self.lastUpdate < 1 / Theme.PatternFps then return end
    if not force and not Theme.AnimateLines and self.drawnOnce then return end
    self.lastUpdate = now
    self.drawnOnce = true

    local w, h = self.container.AbsoluteSize.X / Theme.Scale, self.container.AbsoluteSize.Y / Theme.Scale
    if w < 4 or h < 4 then return end
    local rounding = Theme.Rounding
    local edge = math.max(8, rounding)
    local time = Theme.AnimateLines and (now * Theme.AnimationSpeed) or 0
    local color = C.White:Lerp(Theme.Accent, 0.25)
    local alpha = 0.16 * (s.LineOpacity or 0.5)
    self.used = 0

    local function seg(ax, ay, bx, by)
        local mx, my = (ax + bx) / 2, (ay + by) / 2
        if my < 0 or my > h or mx < 0 or mx > w then return end
        local fade = 1
        fade = fade * math.min(1, math.min(my, h - my) / edge)
        fade = fade * math.min(1, math.min(mx, w - mx) / edge)
        if fade <= 0.02 then return end
        self:_seg(ax, ay, bx, by, fade, color, alpha)
    end

    local kind = s.Background
    if kind == "Flow" then
        local step = Theme.PatternStep
        local gap = 10
        local phase = time * 0.25
        local first = math.floor((-40) / gap)
        local last = math.ceil((h + 40) / gap)
        for i = first, last do
            local px, py = 0, 0
            local lx = 0
            while lx <= w + step do
                local u = lx
                local worldY = i * gap + math.sin(u * 0.018 + i * 0.35 + phase) * 14 + math.sin(u * 0.007 - i * 0.2 - phase * 0.6) * 10
                if lx > 0 then seg(px, py, lx, worldY) end
                px, py = lx, worldY
                lx = lx + step
            end
        end
    elseif kind == "Rings" then
        local cx, cy = w + 10, -30
        local gap = 14
        local offset = (time * 4) % gap
        local farthest = math.sqrt(math.max(math.abs(cx), math.abs(cx - w)) ^ 2 + math.max(math.abs(cy), math.abs(cy - h)) ^ 2)
        local r = 24 + offset
        while r <= farthest do
            local segments = math.max(24, math.floor(r * 0.35))
            local px, py = cx + r, cy
            for i = 1, segments do
                local a = math.pi * 2 * i / segments
                local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
                seg(px, py, x, y)
                px, py = x, y
            end
            r = r + gap
        end
    elseif kind == "Grid" then
        local cell, step = 16, 8
        local drift = (time * 3) % cell
        local gx = (drift) % cell
        while gx <= w do
            local gy = 0
            while gy < h do seg(gx, gy, gx, gy + step) gy = gy + step end
            gx = gx + cell
        end
        local gy = (drift) % cell
        while gy <= h do
            local gx2 = 0
            while gx2 < w do seg(gx2, gy, gx2 + step, gy) gx2 = gx2 + step end
            gy = gy + cell
        end
    end

    for i = self.used + 1, #self.pool do self.pool[i].Visible = false end
end

local KEY_LABELS = {
    Space = "SPACE", Return = "ENTER", Escape = "ESC", Tab = "TAB", Backspace = "BKSP", Insert = "INS", Delete = "DEL",
    Right = "RIGHT", Left = "LEFT", Down = "DOWN", Up = "UP", PageUp = "PGUP", PageDown = "PGDN", Home = "HOME", End = "END",
    LeftShift = "L SHIFT", RightShift = "R SHIFT", LeftControl = "L CTRL", RightControl = "R CTRL",
    LeftAlt = "L ALT", RightAlt = "R ALT", KeypadEnter = "NUM ENTER",
}

local function keyLabel(key)
    if key == nil then return "None" end
    if type(key) == "string" then return KEY_LABELS[key] or key:upper() end
    return "?"
end

local function bindFromInput(input)
    local t = input.UserInputType
    if t == Enum.UserInputType.Keyboard then
        return input.KeyCode.Name
    elseif t == Enum.UserInputType.MouseButton1 then return "MB1"
    elseif t == Enum.UserInputType.MouseButton2 then return "MB2"
    elseif t == Enum.UserInputType.MouseButton3 then return "MB3"
    end
    return nil
end

local function bindMatches(bind, input)
    return bind ~= nil and bindFromInput(input) == bind
end

local function inside(frame, pos)
    local p, s = frame.AbsolutePosition, frame.AbsoluteSize
    return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

function Lib.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Lib)
    self.Categories = {}
    self.Modules = {}
    self._steps = {}
    self._anims = {}
    self._panels = {}
    self._scrollers = {}
    self.ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
    self.Tabs = opts.Tabs or { "Modules" }
    self.tab = 1
    self.OnTab = opts.OnTab
    self.visible = false
    self.openedAt = os.clock()
    self.viewAt = os.clock()
    self.hoverTip = nil

    local parent = opts.Parent
    if not parent then
        local ok, hui = pcall(function() return gethui and gethui() end)
        if ok and hui then parent = hui
        else
            local ok2, core = pcall(function() return game:GetService("CoreGui") end)
            parent = (ok2 and core) or Players.LocalPlayer:WaitForChild("PlayerGui")
        end
    end

    self.gui = new("ScreenGui", {
        Name = "AnubisUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = opts.DisplayOrder or 100,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = false,
    }, parent)
    self.root = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, self.gui)
    self.uiScale = new("UIScale", { Scale = Theme.Scale }, self.root)

    local function layer(z, active)
        return new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z, Active = false }, self.root)
    end
    self.dim = new("Frame", { BackgroundColor3 = C.Black, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0, Active = true, BorderSizePixel = 0 }, self.root)
    self.panelLayer = layer(1)
    self.cardLayer = layer(3)
    self.tabLayer = layer(4)
    self.pickerLayer = layer(5)
    self.popLayer = layer(6)
    self.tipLayer = layer(7)

    self.pages = {}
    for i = 2, #self.Tabs do
        self.pages[i] = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 2 }, self.root)
    end

    self:_measure()
    self.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:_measure()
        self:_layoutChrome()
    end)

    self:_buildTabBar()
    self:_buildTooltip()
    self:_bindInput()

    self._loop = RunService.Heartbeat:Connect(function(dt) self:_frame(dt) end)
    return self
end

function Lib:_measure()
    local a = self.root.AbsoluteSize
    self.size = Vector2.new(a.X / Theme.Scale, a.Y / Theme.Scale)
end

local function adelta(dt)
    return Theme.AnimationSpeed <= 0 and 1 or dt * Theme.AnimationSpeed
end

local function elapsed(since, durationMs)
    if Theme.AnimationSpeed <= 0 then return 1 end
    return math.min(1, (os.clock() - since) * Theme.AnimationSpeed / (durationMs / 1000))
end

function Lib:_step(owner, fn)
    self._steps[#self._steps + 1] = { owner = owner, fn = fn }
end

function Lib:_anim(owner, init, speed, apply)
    local a = { v = init, t = init, speed = speed, owner = owner, apply = apply }
    self._anims[#self._anims + 1] = a
    apply(init)
    return a
end

function Lib:_frame(dt)
    if not self.visible then return end
    local adt = adelta(dt)

    local anims = self._anims
    for i = #anims, 1, -1 do
        local a = anims[i]
        if a.owner.Parent == nil then
            table.remove(anims, i)
        elseif a.v ~= a.t then
            local nv
            if Theme.AnimationSpeed <= 0 then nv = a.t else nv = smooth(a.v, a.t, adt, a.speed) end
            if math.abs(nv - a.t) < 0.001 then nv = a.t end
            a.v = nv
            a.apply(nv)
        end
    end

    local steps = self._steps
    for i = #steps, 1, -1 do
        local s = steps[i]
        if s.owner.Parent == nil then
            table.remove(steps, i)
        else
            s.fn(adt, dt)
        end
    end

    for i = #self._scrollers, 1, -1 do
        local sc = self._scrollers[i]
        if sc.frame.Parent == nil then
            table.remove(self._scrollers, i)
        else
            sc.step(adt)
        end
    end
    self:_frameChrome(dt, adt)
end

function Lib:_scroller(frame, bar)

    local sc = { frame = frame, cur = 0, target = 0, hover = hoverFor(frame), held = false }
    frame.ScrollingEnabled = false
    frame.ScrollBarThickness = 0
    frame.ScrollBarImageTransparency = 1
    local barHover = hoverFor(bar)

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sc.held = true
            sc.dragFrom = sc.target
            sc.dragMouse = UserInputService:GetMouseLocation().Y
        end
    end)

    function sc.range()
        return math.max(0, frame.CanvasSize.Y.Offset - frame.AbsoluteSize.Y / Theme.Scale)
    end

    function sc.step(adt)
        local view = frame.AbsoluteSize.Y / Theme.Scale
        local max = sc.range()
        if sc.held then
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                sc.held = false
            else
                local barH = math.max(24, view * view / (view + max))
                local travel = math.max(1, view - barH)
                local my = UserInputService:GetMouseLocation().Y
                sc.target = sc.dragFrom + (my - sc.dragMouse) / Theme.Scale * max / travel
            end
        end
        sc.target = clamp(sc.target, 0, max)
        if sc.held then sc.cur = sc.target else sc.cur = smooth(sc.cur, sc.target, adt, 16) end
        if math.abs(sc.cur - sc.target) < 0.3 then sc.cur = sc.target end
        frame.CanvasPosition = Vector2.new(0, sc.cur)
        if max > 0.5 then
            local barH = math.max(24, view * view / (view + max))
            local travel = math.max(1, view - barH)
            local hot = sc.held or barHover.on
            bar.Visible = true
            bar.Size = UDim2.fromOffset(hot and 4.5 or 2.5, barH)
            bar.Position = UDim2.new(1, -(hot and 6 or 4) + (hot and 0 or 0), 0, frame.Position.Y.Offset + travel * (sc.cur / max))
            bar.BackgroundTransparency = tr(hot and 0.4 or 0.2)
        else
            bar.Visible = false
        end
    end

    self._scrollers[#self._scrollers + 1] = sc
    return sc
end

function Lib:_switch(parent, pos, w, h, initial, speed)
    local track = new("Frame", { Position = pos, Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.SwitchOff, BorderSizePixel = 0 }, parent)
    corner(track, "full")
    local r = h / 2
    local kr = r - 2.5
    local shadow = new("Frame", { BackgroundColor3 = C.Black, BackgroundTransparency = tr(0.2), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(kr * 2, kr * 2) }, track)
    corner(shadow, "full")
    local knob = new("Frame", { BackgroundColor3 = C.Knob, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(kr * 2, kr * 2), ZIndex = 2 }, track)
    corner(knob, "full")
    local anim = self:_anim(track, initial and 1 or 0, speed or 14, function(v)
        track.BackgroundColor3 = C.SwitchOff:Lerp(Theme.Accent, v)
        local cx = r + (w - 2 * r) * v
        knob.Position = UDim2.fromOffset(cx, r)
        shadow.Position = UDim2.fromOffset(cx, r + 1)
    end)
    return { frame = track, anim = anim, set = function(b) anim.t = b and 1 or 0 end }
end

function Lib:_chip(parent, pos, w, h, text, active, textSize, onClick)
    local btn = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.Surface, BorderSizePixel = 0,
        Position = pos, Size = UDim2.fromOffset(w, h),
    }, parent)
    corner(btn, 7)
    local label = makeText(btn, { text = text, size = textSize or SIZE.Module, color = active and C.White or C.Text, ax = Enum.TextXAlignment.Center, z = 2 })
    local chip = { frame = btn, label = label, active = active, held = false }
    local function paint(v)
        local bg
        if chip.active then bg = Theme.Accent:Lerp(accentHover(), v * 0.35) else bg = C.Surface:Lerp(C.SurfaceHover, v) end
        if chip.held then bg = bg:Lerp(C.Black, 0.12) end
        btn.BackgroundColor3 = bg
        label.setColor(chip.active and C.White or C.Text)
    end
    local hover = hoverFor(btn)
    chip.anim = self:_anim(btn, 0, 18, paint)
    btn.MouseButton1Down:Connect(function() chip.held = true paint(chip.anim.v) end)
    btn.MouseButton1Up:Connect(function() chip.held = false paint(chip.anim.v) end)
    btn.MouseLeave:Connect(function() chip.held = false end)
    self:_step(btn, function() chip.anim.t = hover.on and 1 or 0 end)
    if onClick then btn.Activated:Connect(onClick) end
    function chip.setActive(a) chip.active = a paint(chip.anim.v) end
    function chip.setText(s) label.setText(s) end
    return chip
end

function Lib:_slider(parent, pos, width, min, max, value, snap, onChange)
    local hit = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = pos, Size = UDim2.fromOffset(width, 18) }, parent)
    local trackH, inset = 4, 7
    local track = new("Frame", { BackgroundColor3 = C.SurfaceHover, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, 9 - trackH / 2), Size = UDim2.fromOffset(width - inset * 2, trackH) }, hit)
    corner(track, "full")
    local fill = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.fromOffset(0, trackH), ZIndex = 2 }, track)
    corner(fill, "full")
    local glow = new("Frame", { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2 }, track)
    corner(glow, "full")
    local kshadow = new("Frame", { BackgroundColor3 = C.Black, BackgroundTransparency = tr(0.25), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }, track)
    corner(kshadow, "full")
    local knob = new("Frame", { BackgroundColor3 = C.Knob, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }, track)
    corner(knob, "full")

    local s = { value = value, frame = hit, dragging = false }
    local hover = hoverFor(hit)
    local focusAnim
    local function paint()
        local f = focusAnim and focusAnim.v or 0
        local t = (max - min) < 1e-6 and 0 or clamp((s.value - min) / (max - min), 0, 1)
        local tw = width - inset * 2
        local fx = t * tw
        local kr = 6.5 + 1.5 * f
        fill.Size = UDim2.fromOffset(fx, trackH)
        fill.BackgroundColor3 = Theme.Accent
        fill.Visible = fx > 0.5
        glow.BackgroundColor3 = Theme.Accent
        glow.BackgroundTransparency = tr(0.25 * f)
        glow.Size = UDim2.fromOffset((kr + 4) * 2, (kr + 4) * 2)
        glow.Position = UDim2.fromOffset(fx, trackH / 2)
        glow.Visible = f > 0.01
        kshadow.Size = UDim2.fromOffset(kr * 2, kr * 2)
        kshadow.Position = UDim2.fromOffset(fx, trackH / 2 + 1)
        knob.Size = UDim2.fromOffset(kr * 2, kr * 2)
        knob.Position = UDim2.fromOffset(fx, trackH / 2)
    end
    focusAnim = self:_anim(hit, 0, 16, function() paint() end)
    function s.set(v) s.value = v paint() end
    paint()

    hit.MouseButton1Down:Connect(function()
        s.dragging = true
        self.drag = function(mouseX)
            local t = clamp((mouseX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
            local nv = min + t * (max - min)
            if snap then nv = snap(nv) end
            if nv ~= s.value then s.value = nv paint() onChange(nv) end
        end
        self.drag(UserInputService:GetMouseLocation().X)
    end)
    self:_step(hit, function()
        if s.dragging and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            s.dragging = false
            self.drag = nil
            if self._pendingRefresh then self._pendingRefresh() end
        end
        focusAnim.t = (hover.on or s.dragging) and 1 or 0
    end)
    return s
end

local function inputPos() return UserInputService:GetMouseLocation() end

function Lib:_buildTooltip()
    local f = new("Frame", {
        BackgroundColor3 = C.Popup, BorderSizePixel = 0, Visible = false, AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0), ZIndex = 10,
    }, self.tipLayer)
    corner(f, 8)
    stroke(f, C.White, 0.078, 1)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, f)
    new("UISizeConstraint", { MaxSize = Vector2.new(300, math.huge) }, f)
    local l = new("TextLabel", {
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0),
        Text = "", TextSize = SIZE.Module, Font = Theme.Font, TextColor3 = C.Text, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11,
    }, f)
    new("UISizeConstraint", { MaxSize = Vector2.new(280, math.huge) }, l)
    self.tip = { frame = f, label = l, since = 0, current = nil }
end

function Lib:_showTip(text)

    local t = self.tip
    if t.current ~= text then t.current = text t.since = os.clock() end
    t.hovered = os.clock()
end

function Lib:_tooltipStep()
    local t = self.tip
    if not t then return end
    if t.hovered and os.clock() - t.hovered < 0.1 and t.current and os.clock() - t.since > 0.4 and not self.popup then
        t.label.Text = t.current
        local m = inputPos()
        local p = Vector2.new(m.X, m.Y) / Theme.Scale
        local sz = t.frame.AbsoluteSize / Theme.Scale
        local x = math.min(p.X + 14, self.size.X - sz.X - 6)
        local y = math.min(p.Y + 18, self.size.Y - sz.Y - 6)
        t.frame.Position = UDim2.fromOffset(x, y)
        t.frame.Visible = true
    else
        t.frame.Visible = false
    end
end

local PANEL_W, HEADER_H, ROW_STRIDE, ROW_H, ROW_INSET = 212, 42, 32, 30, 6
local SEARCH_TOP, SEARCH_H, SEARCH_GAP = 38, 30, 8

local function rowListHeight(n) return n * ROW_STRIDE - 2 + 6 end

function Lib:_maxListHeight()
    return math.max(120, self.size.Y * 0.62 - HEADER_H)
end

function Lib:_panelPosFor(index, count)
    local sw, sh = self.size.X, self.size.Y
    local w, gap = PANEL_W, 14
    local columns = math.max(1, math.floor((sw - 40 + gap) / (w + gap)))
    local inRow = math.min(columns, count)
    local rowW = inRow * (w + gap) - gap
    local startX = math.max(20, (sw - rowW) / 2)
    return Vector2.new(startX + (index % columns) * (w + gap), 28 + math.floor(index / columns) * sh * 0.45)
end

function Lib:_placePanels()
    local count = #self._panels
    for i, p in ipairs(self._panels) do
        if not p.moved then
            p.pos = self:_panelPosFor(i - 1, count)
            p.holder.Position = UDim2.fromOffset(p.pos.X, p.pos.Y)
        end
    end
end

local function normalizeSearch(v) return (v or ""):lower():match("^%s*(.-)%s*$") end

function Lib:_buildShadow(parent, layers, baseRounding, x, y, w, h, dy)
    local list = {}
    for i = 1, layers do
        local e = 2.5 * i
        local f = new("Frame", {
            BackgroundColor3 = C.Black, BackgroundTransparency = tr(0.078), BorderSizePixel = 0,
            Position = UDim2.fromOffset(x - e, y - e + dy), Size = UDim2.fromOffset(w + e * 2, h + e * 2),
        }, parent)
        local c = corner(f, baseRounding + e)
        list[i] = { frame = f, corner = c, e = e }
    end
    return list
end

local function resizeShadow(list, rounding, x, y, w, h, dy)
    for _, s in ipairs(list) do
        s.corner.CornerRadius = UDim.new(0, rounding + s.e)
        s.frame.Position = UDim2.fromOffset(x - s.e, y - s.e + dy)
        s.frame.Size = UDim2.fromOffset(w + s.e * 2, h + s.e * 2)
    end
end

function Lib:_newPanel(opts)
    local self_ = self
    local p = {
        id = opts.id, title = opts.title, isSearch = opts.isSearch, category = opts.category,
        open = 1, collapsed = opts.collapsed or false, moved = false, pos = Vector2.new(20, 28),
        searchBodyH = 0, showCategory = opts.showCategory, rowsKey = nil, scrollTarget = 0,
    }
    self._panels[#self._panels + 1] = p

    p.holder = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 28), Size = UDim2.fromOffset(PANEL_W, HEADER_H) }, self.panelLayer)
    p.shadows = self:_buildShadow(p.holder, 4, Theme.Rounding, 0, 0, PANEL_W, HEADER_H, 4)
    p.group = new("CanvasGroup", {
        BackgroundColor3 = Theme.Panels.Color, BackgroundTransparency = tr(Theme.Panels.Opacity), BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 2,
    }, p.holder)
    p.groupCorner = corner(p.group, Theme.Rounding)
    p.pattern = Pattern.new(p.group, Theme.Panels)

    p.band = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, HEADER_H), ZIndex = 2 }, p.group)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.945), NumberSequenceKeypoint.new(1, 1) }),
    }, p.band)

    local guard = Theme.Panels.Opacity < 0.55
    local iconName = opts.icon or "ankh"
    p.icon = makeIcon(p.group, iconName, 7, C.Muted)
    p.icon.holder.Position = UDim2.fromOffset(21, HEADER_H / 2)
    p.icon.holder.ZIndex = 3
    p.titleText = makeText(p.group, {
        text = opts.title, size = SIZE.Category, font = Theme.FontBold, color = C.Text, guard = guard,
        pos = UDim2.fromOffset(37, 0), sz = UDim2.new(1, -70, 0, HEADER_H), z = 4,
    })

    p.headerBtn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEADER_H), ZIndex = 3 }, p.group)
    p.headerBtn.MouseButton1Down:Connect(function()
        local m = UserInputService:GetMouseLocation() / Theme.Scale
        self.panelDrag = { panel = p, off = m - p.pos }
        p.holder.ZIndex = 10
        for _, o in ipairs(self._panels) do if o ~= p then o.holder.ZIndex = 1 end end
    end)

    if not opts.isSearch then
        p.fold = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(PANEL_W - 31, HEADER_H / 2 - 11), Size = UDim2.fromOffset(22, 22), ZIndex = 5 }, p.group)
        p.chev, p.chevStore = chevronGlyph(p.fold, "right", 4, C.Muted, 1.6)
        p.chev.Position = UDim2.fromOffset(11, 11)
        local headerHover = hoverFor(p.headerBtn)
        local foldHover = hoverFor(p.fold)
        p.hoverAnim = self:_anim(p.holder, 0, 18, function(v) recolor(p.chevStore, C.Muted:Lerp(C.Text, v)) end)
        self:_step(p.holder, function() p.hoverAnim.t = (headerHover.on or foldHover.on) and 1 or 0 end)
        p.fold.Activated:Connect(function() p.collapsed = not p.collapsed end)
        p.headerBtn.MouseButton2Click:Connect(function() p.collapsed = not p.collapsed end)
    else

        local box = new("TextBox", {
            BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(8, SEARCH_TOP), Size = UDim2.fromOffset(PANEL_W - 16, SEARCH_H),
            Text = "", PlaceholderText = "Search modules...", PlaceholderColor3 = C.Muted, TextColor3 = C.Text,
            Font = Theme.Font, TextSize = SIZE.Module, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 4,
        }, p.group)
        corner(box, 8)
        new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
        local sstroke = stroke(box, Theme.Accent, 0, 1.2)
        sstroke.Enabled = false
        box.Focused:Connect(function() sstroke.Enabled = true sstroke.Transparency = 0.2 end)
        box.FocusLost:Connect(function() sstroke.Enabled = false end)
        p.searchBox = box
    end

    p.rows = new("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, opts.isSearch and (SEARCH_TOP + SEARCH_H + SEARCH_GAP) or HEADER_H),
        Size = UDim2.fromOffset(PANEL_W, 10), CanvasSize = UDim2.fromOffset(0, 0), ZIndex = 3, ClipsDescendants = true,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, p.group)
    p.bar = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, Size = UDim2.fromOffset(2.5, 24), ZIndex = 6, Visible = false }, p.group)
    corner(p.bar, "full")
    p.scroller = self:_scroller(p.rows, p.bar)
    p.scroller.isPanel = true

    if opts.isSearch then
        p.empty = makeText(p.rows, { text = "No results", size = SIZE.Module, color = C.Muted, ax = Enum.TextXAlignment.Center, guard = guard, pos = UDim2.fromOffset(0, 4), sz = UDim2.fromOffset(PANEL_W, 24), z = 4 })
        p.empty.setVisible(false)
    end

    self:_step(p.holder, function(adt) self:_panelStep(p, adt) end)
    self:_placePanels()
    return p
end

function Lib:_panelModules(p)
    if p.isSearch then
        local q = normalizeSearch(p.searchBox.Text)
        if q ~= p.lastQuery then
            p.lastQuery = q
            local res = {}
            if q ~= "" then
                for _, m in ipairs(self.Modules) do
                    if m.Name:lower():find(q, 1, true) then res[#res + 1] = m end
                end
            end
            p.results = res
        end
        return p.results or {}
    end
    return p.category.Modules
end

function Lib:_panelStep(p, adt)
    if p.dragging then return end
    local mods = self:_panelModules(p)

    local key = #mods
    local sig = p.isSearch and (p.lastQuery .. "|" .. #mods) or tostring(#mods)
    if sig ~= p.sig then
        p.sig = sig
        self:_buildRows(p, mods, p.showCategory)
    end

    local maxH = self:_maxListHeight()
    local listH
    if p.isSearch then
        local q = p.lastQuery
        local target = (q == "") and 0 or (#mods == 0 and 34 or math.min(rowListHeight(#mods), maxH))
        p.searchBodyH = smooth(p.searchBodyH, target, adt, 14)
        if math.abs(p.searchBodyH - target) < 0.5 then p.searchBodyH = target end
        listH = p.searchBodyH
        p.empty.setVisible(q ~= "" and #mods == 0 and listH >= 20)
        p.rows.Visible = listH >= 1
        p.rows.Size = UDim2.fromOffset(PANEL_W, math.max(1, listH))
        local h = SEARCH_TOP + SEARCH_H + SEARCH_GAP + listH
        self:_setPanelHeight(p, h)
    else
        listH = math.min(rowListHeight(#mods), maxH)
        local target = p.collapsed and 0 or 1
        p.open = smooth(p.open, target, adt, 14)
        if math.abs(p.open - target) < 0.002 then p.open = target end
        p.rows.Visible = p.open > 0
        p.rows.Size = UDim2.fromOffset(PANEL_W, math.max(1, listH))
        p.chev.Rotation = p.open * 90
        self:_setPanelHeight(p, HEADER_H + listH * p.open)
    end
    p.pattern:update()
end

function Lib:_setPanelHeight(p, h)
    if p.h ~= h then
        p.h = h
        p.holder.Size = UDim2.fromOffset(PANEL_W, h)
        resizeShadow(p.shadows, Theme.Rounding, 0, 0, PANEL_W, h, 4)
    end
end

function Lib:_buildRows(p, mods, showCategory)
    for _, c in ipairs(p.rows:GetChildren()) do
        if c ~= p.empty and not (p.empty and (c == p.empty.main or c == p.empty.shadow)) then c:Destroy() end
    end
    p.rows.CanvasSize = UDim2.fromOffset(0, #mods * ROW_STRIDE + 4)
    p.scroller.target = 0
    p.scroller.cur = 0
    local guard = Theme.Panels.Opacity < 0.55
    local rowObjs = {}
    local rowW = PANEL_W - ROW_INSET * 2

    for i, m in ipairs(mods) do
        local y = (i - 1) * ROW_STRIDE
        local row = { module = m, hover = 0, on = nil, emph = 0 }
        rowObjs[i] = row

        row.btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(ROW_INSET, y), Size = UDim2.fromOffset(rowW, ROW_H), ZIndex = 3 }, p.rows)
        row.hoverFill = new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, row.btn)
        corner(row.hoverFill, 6)
        row.onFill = new("Frame", { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, row.btn)
        corner(row.onFill, 6)
        row.name = makeText(row.btn, { text = m.Name, size = SIZE.Module, color = C.TextRow, guard = guard, truncate = Enum.TextTruncate.AtEnd, pos = UDim2.fromOffset(10, 0), sz = UDim2.new(1, -30, 1, 0), z = 6 })
        row.trail = makeText(row.btn, { text = "", size = SIZE.Small, color = C.Muted, guard = guard, ax = Enum.TextXAlignment.Right, pos = UDim2.new(0, 0, 0, 0), sz = UDim2.new(1, -10, 1, 0), z = 6 })
        if m.IsAction then
            row.chev = chevronGlyph(row.btn, "right", 4, C.Muted, 2)
            row.chev.Position = UDim2.new(1, -14, 0.5, 0)
            row.chev.ZIndex = 6
        end

        if i > 1 then
            row.divider = new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(ROW_INSET + 8, y - 1), Size = UDim2.fromOffset(rowW - 16, 1), ZIndex = 2 }, p.rows)
            new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.859), NumberSequenceKeypoint.new(1, 1) }) }, row.divider)
        end

        local hv = hoverFor(row.btn)
        row.btn.Activated:Connect(function()
            if self.card then return end
            if m.IsAction then m:_click() else m:Toggle() end
        end)
        row.btn.MouseButton2Click:Connect(function()
            if not self.card then self:_openCard(m) end
        end)

        row.lastTrail = nil
        self:_step(row.btn, function(adt)
            local hoverT = (hv.on and not self.card) and 1 or 0
            local onT = m.Enabled and 1 or 0
            local changed = false
            if row.on == nil then row.on = onT changed = true end
            local nh = smooth(row.hover, hoverT, adt * 1, 18)
            if math.abs(nh - hoverT) < 0.001 then nh = hoverT end
            local no = smooth(row.on, onT, adt, 14)
            if math.abs(no - onT) < 0.001 then no = onT end
            if nh ~= row.hover or no ~= row.on or changed or row.dirty then
                row.hover, row.on, row.dirty = nh, no, false
                row.emph = math.max(nh, no)
                row.hoverFill.BackgroundTransparency = tr(0.071 * nh)
                row.onFill.BackgroundColor3 = Theme.Accent:Lerp(accentHover(), nh * 0.3)
                row.onFill.BackgroundTransparency = tr(no)
                row.name.setColor(C.TextRow:Lerp(C.Text, nh):Lerp(C.White, no))
                row.trail.setColor(C.Muted:Lerp(C.White, no))
                if row.chev then recolor({}, C.Muted) end
            end
            if hv.on and not self.card then
                local d = m.Description
                self:_showTip((d and d ~= "") and (d .. "\nRight-click for settings") or "Right-click for settings")
            end

            local trailing
            if showCategory then trailing = m.Category.Name
            elseif m.Key then trailing = keyLabel(m.Key) end
            if trailing ~= row.lastTrail then
                row.lastTrail = trailing
                row.trail.setText(trailing or "")
                local tw = trailing and textWidth(trailing, SIZE.Small) or 0
                row.name.main.Size = UDim2.new(1, -((trailing == nil and not m.IsAction) and 20 or 28) - tw - 2, 1, 0)
                if row.name.shadow then row.name.shadow.Size = row.name.main.Size end
            end

            if row.divider then
                local above = rowObjs[i - 1]
                local fade = 1 - math.max(row.emph, above and above.emph or 0)
                if not Theme.ModuleDividers then fade = 0 end
                row.divider.BackgroundTransparency = tr(fade)
            end
        end)
    end
    p.rowObjs = rowObjs
end

function Lib:_buildTabBar()
    local tabs = self.Tabs
    local h, inner, padX = 44, 4, 20
    local widths, total = {}, inner * 2
    for i, name in ipairs(tabs) do
        widths[i] = textWidth(name, SIZE.Module) + padX * 2
        total = total + widths[i]
    end
    self.tabWidths, self.tabTotal, self.tabH = widths, total, h
    local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(total, h) }, self.tabLayer)
    self.tabHolder = holder
    self.tabShadows = self:_buildShadow(holder, 4, h / 2, 0, 0, total, h, 4)
    local group = new("CanvasGroup", {
        BackgroundColor3 = Theme.TabBar.Color, BackgroundTransparency = tr(Theme.TabBar.Opacity), BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 2,
    }, holder)
    corner(group, "full")
    stroke(group, C.White, 0.071, 1)
    self.tabGroup = group
    self.tabPattern = Pattern.new(group, Theme.TabBar)
    local pillH = h - inner * 2
    self.tabInd = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Position = UDim2.fromOffset(inner, inner), Size = UDim2.fromOffset(widths[1], pillH), ZIndex = 3 }, group)
    corner(self.tabInd, "full")
    self.tabIndX, self.tabIndW = inner, widths[1]
    self.tabLabels = {}
    local guard = Theme.TabBar.Opacity < 0.55
    local x = inner
    for i, name in ipairs(tabs) do
        local btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(x, inner), Size = UDim2.fromOffset(widths[i], pillH), ZIndex = 4 }, group)
        local lab = makeText(btn, { text = name, size = SIZE.Module, color = C.Muted, ax = Enum.TextXAlignment.Center, guard = guard, z = 5 })
        local hv = hoverFor(btn)
        self.tabLabels[i] = { btn = btn, text = lab, hover = 0, hv = hv, x = x }
        btn.Activated:Connect(function() self:SetTab(i) end)
        x = x + widths[i]
    end
end

function Lib:SetTab(i)
    if i == self.tab then return end
    self:_closeCard(true)
    self.tab = i
    self.viewAt = os.clock()
    for k, page in pairs(self.pages) do page.Visible = (k == i) end
    if self.OnTab then self.OnTab(i, self.Tabs[i]) end
end

function Lib:_frameChrome(dt, adt)
    if not self.visible then return end
    local open = easeOut(elapsed(self.openedAt, 240))
    local view = easeOut(elapsed(self.viewAt, 260))
    local alpha = math.max(0.01, open * view)
    self.open, self.view, self.alpha = open, view, alpha

    self.dim.BackgroundTransparency = tr(Theme.BackgroundDim * open)

    local showPanels = (self.card == nil) and self.tab == 1
    self.panelLayer.Visible = showPanels
    for _, p in ipairs(self._panels) do
        p.group.GroupTransparency = 1 - alpha
        for _, s in ipairs(p.shadows) do s.frame.BackgroundTransparency = tr(0.078 * alpha) end
    end

    local d = self.panelDrag
    if d then
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            self.panelDrag = nil
            d.panel.dragging = false
        else
            local m = UserInputService:GetMouseLocation() / Theme.Scale
            local np = m - d.off
            if (np - d.panel.pos).Magnitude > 0.5 then d.panel.moved = true end
            d.panel.pos = np
            d.panel.holder.Position = UDim2.fromOffset(np.X, np.Y)
        end
    end

    local tl = self.tabLabels
    local sel = tl[self.tab]
    local tx, tw = sel.x, self.tabWidths[self.tab]
    self.tabIndX = smooth(self.tabIndX, tx, adt, 18)
    self.tabIndW = smooth(self.tabIndW, tw, adt, 18)
    self.tabInd.Position = UDim2.fromOffset(self.tabIndX, 4)
    self.tabInd.Size = UDim2.fromOffset(self.tabIndW, self.tabH - 8)
    self.tabInd.BackgroundColor3 = Theme.Accent
    local indCentre = self.tabIndX + self.tabIndW / 2
    for i, t in ipairs(tl) do
        t.hover = smooth(t.hover, t.hv.on and 1 or 0, adt, 18)
        local centre = t.x + self.tabWidths[i] / 2
        local cover = math.max(0, 1 - math.abs(centre - indCentre) / math.max(1, self.tabWidths[i] / 2))
        t.text.setColor(C.Muted:Lerp(C.Text, t.hover):Lerp(C.White, cover))
    end
    self.tabGroup.GroupTransparency = 1 - math.max(0.01, open)
    self.tabPattern:update()
    self:_layoutTab(open)

    if self.cardFrame then self:_cardFrame(adt) end
    self:_tooltipStep()
end

function Lib:_layoutTab(open)
    local x = (self.size.X - self.tabTotal) / 2
    local y = self.size.Y - self.tabH - 26 + 16 * (1 - (open or 1))
    self.tabHolder.Position = UDim2.fromOffset(x, y)
end

function Lib:_layoutChrome()
    self:_layoutTab(self.open or 1)
    self:_layoutCard()
end

function Lib:_closePopup()
    if self.popup then
        self.popup.frame:Destroy()
        self.popup = nil
    end
end

local function popupPositionFor(self, anchor)
    local p = (anchor.AbsolutePosition - self.popLayer.AbsolutePosition) / Theme.Scale
    local s = anchor.AbsoluteSize / Theme.Scale
    return p, s
end

function Lib:_openDropdown(anchor, options, current, onPick)
    self:_closePopup()
    local pos, size = popupPositionFor(self, anchor)
    local itemH, pad = 30, 4
    local contentH = #options * (itemH + 2) - 2 + pad * 2
    local h = math.min(contentH, 280)
    local roomBelow = self.size.Y - (pos.Y + size.Y)
    local above = roomBelow < 290 and pos.Y > roomBelow
    local y = above and (pos.Y - 4 - h) or (pos.Y + size.Y + 4)

    local frame = new("CanvasGroup", {
        BackgroundColor3 = C.Popup, BorderSizePixel = 0, Position = UDim2.fromOffset(pos.X, y),
        Size = UDim2.fromOffset(size.X, h), GroupTransparency = 1, Active = true,
    }, self.popLayer)
    corner(frame, 10)
    stroke(frame, C.White, 0.078, 1)
    local list = new("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.fromOffset(0, contentH), ScrollBarThickness = 2, ScrollBarImageColor3 = C.White,
        ScrollBarImageTransparency = 0.8, TopImage = "", BottomImage = "", MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
    }, frame)

    local popup = { frame = frame, kind = "dropdown", t = 0, y = y, above = above }
    self.popup = popup
    for i, opt in ipairs(options) do
        local selected = (opt == current)
        local btn = new("TextButton", {
            Text = "", AutoButtonColor = false, BackgroundColor3 = C.SurfaceHover, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(pad, pad + (i - 1) * (itemH + 2)), Size = UDim2.fromOffset(size.X - 8, itemH),
        }, list)
        corner(btn, 6)
        local label = makeText(btn, { text = opt, size = SIZE.Module, color = selected and Theme.Accent or C.Text, truncate = Enum.TextTruncate.AtEnd, pos = UDim2.fromOffset(10, 0), sz = UDim2.new(1, -34, 1, 0), z = 3 })
        if selected then
            local ck = checkGlyph(btn, 5, Theme.Accent)
            ck.Position = UDim2.new(1, -14, 0.5, 0)
        end
        local hv = hoverFor(btn)
        local a = self:_anim(btn, 0, 20, function(v) btn.BackgroundTransparency = 1 - v end)
        self:_step(btn, function() a.t = hv.on and 1 or 0 end)
        btn.Activated:Connect(function()
            self:_closePopup()
            onPick(opt)
        end)
    end
    self:_step(frame, function(adt)
        popup.t = smooth(popup.t, 1, adt, 22)
        frame.GroupTransparency = 1 - math.max(0.05, popup.t)
        local slide = 6 * (1 - popup.t)
        frame.Position = UDim2.fromOffset(pos.X, y + (above and slide or -slide))
    end)
end

function Lib:_openContext(setting)
    self:_closePopup()
    local m = UserInputService:GetMouseLocation() / Theme.Scale
    local modified = not setting:IsDefault()
    local w = 190
    local frame = new("CanvasGroup", {
        BackgroundColor3 = C.Popup, BorderSizePixel = 0, Position = UDim2.fromOffset(m.X, m.Y),
        Size = UDim2.fromOffset(w, 78), Active = true,
    }, self.popLayer)
    corner(frame, 8)
    stroke(frame, C.White, 0.078, 1)
    makeText(frame, { text = setting.Name, size = SIZE.Module, color = C.Muted, pos = UDim2.fromOffset(10, 6), sz = UDim2.new(1, -20, 0, 20), truncate = Enum.TextTruncate.AtEnd })
    new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = tr(0.1), BorderSizePixel = 0, Position = UDim2.fromOffset(6, 32), Size = UDim2.new(1, -12, 0, 1) }, frame)
    if modified then
        local btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.SurfaceHover, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 40), Size = UDim2.new(1, -12, 0, 30) }, frame)
        corner(btn, 6)
        makeText(btn, { text = "Reset to default", size = SIZE.Module, color = C.Text, pos = UDim2.fromOffset(8, 0), sz = UDim2.new(1, -16, 1, 0), z = 3 })
        local hv = hoverFor(btn)
        self:_step(btn, function() btn.BackgroundTransparency = hv.on and 0 or 1 end)
        btn.Activated:Connect(function() self:_closePopup() setting:Reset() end)
    else
        makeText(frame, { text = "Already at default", size = SIZE.Module, color = C.Muted, pos = UDim2.fromOffset(14, 40), sz = UDim2.new(1, -28, 0, 30) })
    end
    self.popup = { frame = frame, kind = "context" }
end

function Lib:_closePicker()
    if self.picker then
        self.picker.frame:Destroy()
        self.picker = nil
        self.drag = nil
    end
end

local function toHex(c) return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end

function Lib:_openPicker(m, setting)
    self:_closePicker()
    local W, H = 270, 330
    local frame = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(260, 90), Size = UDim2.fromOffset(W, H) }, self.pickerLayer)
    self:_buildShadow(frame, 3, 10, 0, 0, W, H, 4)
    local win = new("Frame", { BackgroundColor3 = Color3.fromRGB(26, 29, 35), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2, Active = true }, frame)
    corner(win, 10)
    stroke(win, C.White, 0.078, 1)

    local title = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, -34, 0, 32), ZIndex = 3 }, win)
    makeText(title, { text = "Color - " .. m.Name .. " / " .. setting.Name, size = SIZE.Small + 1, color = C.Text, truncate = Enum.TextTruncate.AtEnd, pos = UDim2.fromOffset(14, 0), sz = UDim2.new(1, -14, 1, 0), z = 4 })
    local closeBtn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.new(1, -30, 0, 4), Size = UDim2.fromOffset(24, 24), ZIndex = 4 }, win)
    Draw.line(closeBtn, 8, 8, 16, 16, 1.6, C.Muted, 1)
    Draw.line(closeBtn, 8, 16, 16, 8, 1.6, C.Muted, 1)
    closeBtn.Activated:Connect(function() self:_closePicker() end)

    local picker = { frame = frame, setting = setting }
    self.picker = picker
    local h, s, v = setting.Value:ToHSV()
    local alpha = setting.Alpha or 1

    local sv = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, Position = UDim2.fromOffset(15, 40), Size = UDim2.fromOffset(240, 150), ZIndex = 3 }, win)
    corner(sv, 6)
    local white = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, sv)
    corner(white, 6)
    new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
    local black = new("Frame", { BackgroundColor3 = C.Black, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, sv)
    corner(black, 6)
    new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)
    local svMark = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), ZIndex = 6 }, sv)
    corner(svMark, "full")
    stroke(svMark, C.White, 1, 2)

    local hue = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.White, BorderSizePixel = 0, Position = UDim2.fromOffset(15, 202), Size = UDim2.fromOffset(240, 16), ZIndex = 3 }, win)
    corner(hue, "full")
    local kp = {}
    for i = 0, 6 do kp[#kp + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 == 1 and 0.999 or i / 6, 1, 1)) end
    new("UIGradient", { Color = ColorSequence.new(kp) }, hue)
    local hueMark = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 20), ZIndex = 4 }, hue)
    corner(hueMark, 3)

    local ab = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(60, 64, 72), BorderSizePixel = 0, Position = UDim2.fromOffset(15, 228), Size = UDim2.fromOffset(240, 16), ZIndex = 3 }, win)
    corner(ab, "full")
    local abFill = new("Frame", { BackgroundColor3 = setting.Value, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, ab)
    corner(abFill, "full")
    new("UIGradient", { Transparency = NumberSequence.new(1, 0) }, abFill)
    local abMark = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 20), ZIndex = 5 }, ab)
    corner(abMark, 3)

    local preview = new("Frame", { BackgroundColor3 = setting.Value, BorderSizePixel = 0, Position = UDim2.fromOffset(15, 256), Size = UDim2.fromOffset(44, 28), ZIndex = 3 }, win)
    corner(preview, 7)
    stroke(preview, C.White, 0.15, 1)
    local readout = makeText(win, { text = "", size = SIZE.Module, color = C.Text, pos = UDim2.fromOffset(70, 256), sz = UDim2.fromOffset(185, 28), z = 3 })

    local function apply(fire)
        local c = Color3.fromHSV(h, s, v)
        setting.Value, setting.Alpha = c, alpha
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svMark.Position = UDim2.fromOffset(s * 240, (1 - v) * 150)
        hueMark.Position = UDim2.fromOffset(h * 240, 8)
        abFill.BackgroundColor3 = c
        abMark.Position = UDim2.fromOffset(alpha * 240, 8)
        preview.BackgroundColor3 = c
        preview.BackgroundTransparency = tr(alpha)
        readout.setText(string.format("%s   A %d", toHex(c), math.floor(alpha * 255 + 0.5)))
        if fire then setting:_fire() end
    end
    apply(false)

    local function dragIn(frameObj, fn)
        frameObj.MouseButton1Down:Connect(function()
            local function upd()
                local m2 = UserInputService:GetMouseLocation()
                local p, sz = frameObj.AbsolutePosition, frameObj.AbsoluteSize
                fn(clamp((m2.X - p.X) / sz.X, 0, 1), clamp((m2.Y - p.Y) / sz.Y, 0, 1))
                apply(true)
            end
            self.drag = function() upd() end
            upd()
        end)
    end
    dragIn(sv, function(x, y) s = x v = 1 - y end)
    dragIn(hue, function(x) h = math.min(x, 0.999) end)
    dragIn(ab, function(x) alpha = x end)

    title.MouseButton1Down:Connect(function()
        local m2 = UserInputService:GetMouseLocation() / Theme.Scale
        local off = m2 - Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
        self.drag = function()
            local mm = UserInputService:GetMouseLocation() / Theme.Scale
            frame.Position = UDim2.fromOffset(mm.X - off.X, mm.Y - off.Y)
        end
    end)
end

local function cardRounding() return math.min(28, Theme.Rounding * 2.2) end

local function formatNumber(st)
    local decimals = 0
    if st.Step and st.Step > 0 then
        local str = string.format("%.6f", st.Step)
        str = str:gsub("0+$", "")
        str = str:gsub("%.$", "")
        local dot = str:find("%.", 1, false)
        decimals = dot and (#str - dot) or 0
    elseif (st.Max - st.Min) < 20 then
        decimals = 2
    end
    return string.format("%." .. decimals .. "f", st.Value)
end

function Lib:_closeCard(immediate)
    if not self.card then return end
    self:_closePopup()
    self:_closePicker()
    self.listening = nil
    if self.cardRoot then self.cardRoot:Destroy() end
    self.cardRoot, self.cardFrame, self.cardGroup, self.cardDimFrame = nil, nil, nil, nil
    for _, s in ipairs(self.card.Settings) do s.refresh = nil end
    self.card = nil
    self.viewAt = os.clock()
end

function Lib:_openCard(m)
    self:_closeCard(true)
    self.card = m
    self.viewAt = os.clock()
    self.cardJustOpened = true

    self.cardRoot = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, self.cardLayer)
    self.cardDimFrame = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.Black, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, self.cardRoot)
    self.cardDimFrame.MouseButton1Down:Connect(function()
        if self.cardJustOpened then return end
        if not self.listening and not self.picker and not self.popup then self:_closeCard() end
    end)
    self.cardFrame = new("Frame", { BackgroundTransparency = 1, ZIndex = 2 }, self.cardRoot)
    self:_buildCard()
end

function Lib:_cardGeometry()
    local sw, sh = self.size.X, self.size.Y
    local reserved = 86
    local w = math.min(sw - 32, 460)
    local h = math.min(sh - reserved - 32, 760)
    local x = math.max(16, (sw - w) / 2)
    local y = math.max(16, (sh - reserved - h) / 2 + 8)
    return x, y, w, h
end

function Lib:_layoutCard()
    if not self.card or not self.cardFrame then return end
    local x, y, w, h = self:_cardGeometry()
    if self.cardBuiltW and math.abs(self.cardBuiltW - w) > 0.5 then
        self:_buildCard()
        return
    end
    self.cardFrame.Position = UDim2.fromOffset(x, y + 24 * (1 - (self.view or 1)))
    self.cardFrame.Size = UDim2.fromOffset(w, h)
end

function Lib:_cardFrame(adt)
    if not self.card then return end
    local view = self.view or 1
    self.cardJustOpened = false
    self.cardDimFrame.BackgroundTransparency = tr(0.333 * view)
    if self.cardGroup then self.cardGroup.GroupTransparency = 1 - self.alpha end
    if self.cardShadow then
        for _, s in ipairs(self.cardShadow) do s.frame.BackgroundTransparency = tr(0.078 * self.alpha) end
    end
    self:_layoutCard()
    if self.cardPattern then self.cardPattern:update() end
    for _, fn in ipairs(self.cardSteps or {}) do fn(adt) end

    local sig = {}
    for _, st in ipairs(self.card.Settings) do sig[#sig + 1] = st:IsVisible() and "1" or "0" end
    sig = table.concat(sig)
    if sig ~= self.cardSig then
        if self.drag then
            self._pendingRefresh = function() self._pendingRefresh = nil self:_buildCard(true) end
        else
            self:_buildCard(true)
        end
    end
end

function Lib:_buildCard(keepScroll)
    local m = self.card
    if not m then return end
    local savedScroll = keepScroll and self.cardScroller and self.cardScroller.target or 0
    self:_closePopup()
    for _, c in ipairs(self.cardFrame:GetChildren()) do c:Destroy() end
    for i = #self._scrollers, 1, -1 do if self._scrollers[i].isCard then table.remove(self._scrollers, i) end end
    self.cardSteps = {}
    self.cardAreas = {}

    local x, y, w, h = self:_cardGeometry()
    self.cardBuiltW = w
    self.cardFrame.Position = UDim2.fromOffset(x, y + 24 * (1 - (self.view or 1)))
    self.cardFrame.Size = UDim2.fromOffset(w, h)
    local R = cardRounding()
    self.cardShadow = self:_buildShadow(self.cardFrame, 6, R, 0, 0, w, h, 4)
    local group = new("CanvasGroup", {
        BackgroundColor3 = Theme.Cards.Color, BackgroundTransparency = tr(Theme.Cards.Opacity), BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 2, Active = true,
    }, self.cardFrame)
    corner(group, R)
    stroke(group, C.White, 0.071, 1)
    self.cardGroup = group
    self.cardPattern = Pattern.new(group, Theme.Cards)

    local pad, top, btn = 24, 22, 32
    local contentW = w - pad * 2
    local guard = Theme.Cards.Opacity < 0.55

    local back = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(pad - 4, top), Size = UDim2.fromOffset(btn, btn), ZIndex = 4 }, group)
    corner(back, "full")
    local bch = chevronGlyph(back, "left", 5, C.Text, 2)
    bch.Position = UDim2.fromOffset(btn / 2 - 1, btn / 2)
    bch.ZIndex = 5
    local bhv = hoverFor(back)
    local ba = self:_anim(back, 0, 18, function(v) back.BackgroundColor3 = C.Surface:Lerp(C.SurfaceHover, v) end)
    self.cardSteps[#self.cardSteps + 1] = function() ba.t = bhv.on and 1 or 0 end
    back.Activated:Connect(function() self:_closeCard() end)

    local titleX = pad + btn + 8
    makeText(group, { text = m.Name, size = SIZE.Title, font = Theme.FontBold, color = C.Text, guard = guard, pos = UDim2.fromOffset(titleX, top), sz = UDim2.fromOffset(w - titleX - pad - 60, btn), truncate = Enum.TextTruncate.AtEnd, z = 4 })

    if m.IsAction then
        self:_chip(group, UDim2.fromOffset(w - pad - 72, top + (btn - 30) / 2), 72, 30, "Open", true, SIZE.Module, function() m:_click() end).frame.ZIndex = 4
    else
        local swW, swH = 46, 26
        local sw = self:_switch(group, UDim2.fromOffset(w - pad - swW, top + (btn - swH) / 2), swW, swH, m.Enabled, 14)
        sw.frame.ZIndex = 4
        local hit = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, sw.frame)
        hit.Activated:Connect(function() m:Toggle() end)
        self.cardSteps[#self.cardSteps + 1] = function() sw.set(m.Enabled) end
    end

    local yy = top + btn + 12
    if m.Description and m.Description ~= "" then
        local tsz = TextService:GetTextSize(m.Description, SIZE.Module, Theme.Font, Vector2.new(w - pad * 2, 100000))
        makeText(group, { text = m.Description, size = SIZE.Module, color = C.Muted, wrap = true, ay = Enum.TextYAlignment.Top, pos = UDim2.fromOffset(pad, yy), sz = UDim2.fromOffset(w - pad * 2, tsz.Y + 2), z = 4 })
        yy = yy + tsz.Y + 4
    end
    yy = yy + 12
    new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = tr(0.059), BorderSizePixel = 0, Position = UDim2.fromOffset(pad, yy), Size = UDim2.fromOffset(w - pad * 2, 1), ZIndex = 4 }, group)

    local body = new("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, yy + 1), Size = UDim2.fromOffset(w, math.max(1, h - yy - 1 - 10)),
        CanvasSize = UDim2.fromOffset(0, 0), ZIndex = 3, ClipsDescendants = true,
    }, group)
    local bar = new("Frame", { BackgroundColor3 = C.White, BorderSizePixel = 0, Size = UDim2.fromOffset(2.5, 24), ZIndex = 9, Visible = false }, group)
    corner(bar, "full")
    local sc = self:_scroller(body, bar)
    sc.isCard = true
    self.cardScroller = sc

    local cy = 0
    local dividerPending = false

    local function sectionLabel(text)
        cy = cy + 16
        local lab = makeText(body, { text = text, size = SIZE.Small, color = C.Muted, ay = Enum.TextYAlignment.Top, pos = UDim2.fromOffset(pad, cy), sz = UDim2.fromOffset(contentW, 16), z = 4 })
        local labelY = cy
        cy = cy + 13 + 4
        dividerPending = false
        return labelY
    end

    local function rowStart()
        local ry = cy
        if dividerPending then
            new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = tr(0.059), BorderSizePixel = 0, Position = UDim2.fromOffset(pad, ry), Size = UDim2.fromOffset(contentW, 1), ZIndex = 4 }, body)
        end
        dividerPending = true
        return ry
    end

    local function rowLabel(text, startY, rowH, z)
        return makeText(body, { text = text, size = SIZE.Module, color = C.Text, pos = UDim2.fromOffset(pad, startY), sz = UDim2.fromOffset(contentW * 0.55, rowH), z = z or 5 })
    end

    local labelY = sectionLabel("Settings")
    do
        local small = SIZE.Small
        local confirmKey = "reset:" .. m.Id
        local function label() return (self.pendingConfirm == confirmKey and os.clock() - self.pendingConfirmAt < 3) and "Confirm reset" or "Reset all" end
        local chipW = textWidth("Confirm reset", small) + 18
        local chipH = small + 8
        local chip = self:_chip(body, UDim2.fromOffset(pad + contentW - chipW, labelY + (small - chipH) / 2 + 1), chipW, chipH, "Reset all", false, small, function()
            if self.pendingConfirm == confirmKey and os.clock() - self.pendingConfirmAt < 3 then
                self.pendingConfirm = nil
                m:ResetSettings()
            else
                self.pendingConfirm = confirmKey
                self.pendingConfirmAt = os.clock()
            end
        end)
        chip.frame.ZIndex = 5
        chip.label.main.ZIndex = 6
        self.cardSteps[#self.cardSteps + 1] = function()
            chip.frame.Visible = m:HasModified()
            local confirming = self.pendingConfirm == confirmKey and os.clock() - self.pendingConfirmAt < 3
            chip.setText(label())
            chip.setActive(confirming)
        end
    end

    local any = false
    local visibleSig = {}
    for _, st in ipairs(m.Settings) do
        local vis = st:IsVisible()
        visibleSig[#visibleSig + 1] = vis and "1" or "0"
        if vis then
            any = true
            local startY = rowStart()
            local rowH = 46
            local topLabel = false
            st.refresh = nil

            if st.Type == "Toggle" then
                local area = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(pad, startY), Size = UDim2.fromOffset(contentW, rowH), ZIndex = 6 }, body)
                local fillF = new("Frame", { BackgroundColor3 = C.White, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(pad - 10, startY + 3), Size = UDim2.fromOffset(contentW + 20, rowH - 6), ZIndex = 3 }, body)
                corner(fillF, 10)
                rowLabel(st.Name, startY, rowH)
                local sw = self:_switch(body, UDim2.fromOffset(pad + contentW - 40, startY + (rowH - 22) / 2), 40, 22, st.Value, 16)
                sw.frame.ZIndex = 5
                local hv = hoverFor(area)
                local a = self:_anim(area, 0, 18, function(v) fillF.BackgroundTransparency = tr(0.039 * v) end)
                self.cardSteps[#self.cardSteps + 1] = function() a.t = hv.on and 1 or 0 sw.set(st.Value) end
                area.Activated:Connect(function() st:Set(not st.Value) end)

            elseif st.Type == "Slider" then
                rowH = 64
                topLabel = true
                makeText(body, { text = st.Name, size = SIZE.Module, color = C.Text, pos = UDim2.fromOffset(pad, startY + 10), sz = UDim2.fromOffset(contentW * 0.6, 20), z = 5 })
                local valText = formatNumber(st)
                local pillH = SIZE.Small + 8
                local pillW = textWidth(valText, SIZE.Small) + 16
                local pill = new("Frame", { BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(pad + contentW - pillW, startY + 8), Size = UDim2.fromOffset(pillW, pillH), ZIndex = 5 }, body)
                corner(pill, "full")
                local pillText = makeText(pill, { text = valText, size = SIZE.Small, color = C.Text, ax = Enum.TextXAlignment.Center, z = 6 })
                local slider = self:_slider(body, UDim2.fromOffset(pad - 7, startY + 36), contentW + 14, st.Min, st.Max, st.Value, function(v) return st:Snap(v) end, function(v) st:Set(v) end)
                slider.frame.ZIndex = 5
                st.refresh = function()
                    slider.set(st.Value)
                    local t = formatNumber(st)
                    local pw = textWidth(t, SIZE.Small) + 16
                    pill.Size = UDim2.fromOffset(pw, pillH)
                    pill.Position = UDim2.fromOffset(pad + contentW - pw, startY + 8)
                    pillText.setText(t)
                end

            elseif st.Type == "Dropdown" then
                rowLabel(st.Name, startY, rowH)
                local widest = 0
                for _, o in ipairs(st.Options) do widest = math.max(widest, textWidth(o, SIZE.Module)) end
                local dropW = math.min(contentW * 0.6, math.max(120, widest + 44))
                local dropH = 30
                local btn2 = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(pad + contentW - dropW, startY + (rowH - dropH) / 2), Size = UDim2.fromOffset(dropW, dropH), ZIndex = 5 }, body)
                corner(btn2, 7)
                local ds = stroke(btn2, Theme.Accent, 0.8, 1.2)
                ds.Enabled = false
                local lab = makeText(btn2, { text = st.Value, size = SIZE.Module, color = C.Text, truncate = Enum.TextTruncate.AtEnd, pos = UDim2.fromOffset(10, 0), sz = UDim2.new(1, -34, 1, 0), z = 6 })
                local chev = chevronGlyph(btn2, "down", 4, C.Muted, 1.6)
                chev.Position = UDim2.new(1, -14, 0.5, 0)
                chev.ZIndex = 6
                local hv = hoverFor(btn2)
                local a = self:_anim(btn2, 0, 18, function(v) btn2.BackgroundColor3 = C.Surface:Lerp(C.SurfaceHover, v) end)
                self.cardSteps[#self.cardSteps + 1] = function()
                    local open = self.popup and self.popup.kind == "dropdown" and self.popup.owner == btn2
                    a.t = (hv.on or open) and 1 or 0
                    ds.Enabled = open and true or false
                end
                btn2.Activated:Connect(function()
                    if self.popup and self.popup.owner == btn2 then self:_closePopup() return end
                    self:_openDropdown(btn2, st.Options, st.Value, function(opt) st:Set(opt) end)
                    if self.popup then self.popup.owner = btn2 end
                end)
                st.refresh = function() lab.setText(st.Value) end

            elseif st.Type == "Color" then
                rowLabel(st.Name, startY, rowH)
                local swW, swH = 44, 24
                local sw = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(pad + contentW - swW, startY + (rowH - swH) / 2), Size = UDim2.fromOffset(swW, swH), ZIndex = 5 }, body)
                corner(sw, 7)
                local col = new("Frame", { BackgroundColor3 = st.Value, BackgroundTransparency = tr(st.Alpha or 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, sw)
                corner(col, 7)
                local border = stroke(sw, C.White, 0.149, 1)
                local hv = hoverFor(sw)
                self.cardSteps[#self.cardSteps + 1] = function()
                    border.Transparency = tr(hv.on and 0.4 or 0.149)
                    col.BackgroundColor3 = st.Value
                    col.BackgroundTransparency = tr(st.Alpha or 1)
                    if hv.on then self:_showTip(toHex(st.Value)) end
                end
                sw.Activated:Connect(function() self:_openPicker(m, st) end)

            elseif st.Type == "Keybind" then
                rowLabel(st.Name, startY, rowH)
                local keyW, chipH = 96, 30
                local chip
                chip = self:_chip(body, UDim2.fromOffset(pad + contentW - keyW, startY + (rowH - chipH) / 2), keyW, chipH, keyLabel(st.Value), false, SIZE.Module, function()
                    if self.listening and self.listening.target == st then self.listening = nil return end
                    self.listening = { kind = "setting", target = st, since = os.clock() }
                end)
                chip.frame.ZIndex = 5
                chip.label.main.ZIndex = 6
                self.cardSteps[#self.cardSteps + 1] = function()
                    local l = self.listening and self.listening.target == st
                    chip.setText(l and "Press a key..." or keyLabel(st.Value))
                    chip.setActive(l and true or false)
                end

            elseif st.Type == "Textbox" then
                topLabel = true
                rowH = 34 + 16 + 16 + 12
                makeText(body, { text = st.Name, size = SIZE.Module, color = C.Text, pos = UDim2.fromOffset(pad, startY + 10), sz = UDim2.fromOffset(contentW, 20), z = 5 })
                local box = new("TextBox", {
                    BackgroundColor3 = C.Surface, BorderSizePixel = 0, Position = UDim2.fromOffset(pad, startY + 34), Size = UDim2.fromOffset(contentW, 32),
                    Text = st.Value, PlaceholderText = st.Placeholder or "", PlaceholderColor3 = C.Muted, TextColor3 = C.Text, Font = Theme.Font,
                    TextSize = SIZE.Module, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true, ZIndex = 5,
                }, body)
                corner(box, 8)
                new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, box)
                local hv = hoverFor(box)
                local bs = stroke(box, Theme.Accent, 0.8, 1.2)
                bs.Enabled = false
                self.cardSteps[#self.cardSteps + 1] = function()
                    box.BackgroundColor3 = hv.on and C.SurfaceHover or C.Surface
                    bs.Enabled = box:IsFocused()
                end
                box.FocusLost:Connect(function() st:Set(box.Text) end)
                st.refresh = function() if not box:IsFocused() then box.Text = st.Value end end

            elseif st.Type == "Button" then
                rowH = 46 + 6
                local c2 = self:_chip(body, UDim2.fromOffset(pad, startY + (rowH - 36) / 2), contentW, 36, st.Name, false, SIZE.Module, function() if st.Callback then st.Callback() end end)
                c2.frame.ZIndex = 5
                c2.label.main.ZIndex = 6
            end

            if st.Type ~= "Button" then
                local labelCy = topLabel and (startY + 10 + SIZE.Module / 2) or (startY + rowH / 2)
                local dot = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(pad - 11, labelCy), Size = UDim2.fromOffset(6, 6), ZIndex = 7 }, body)
                corner(dot, "full")
                local dotHit = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(pad - 11, labelCy), Size = UDim2.fromOffset(12, 12), ZIndex = 7 }, body)
                local dhv = hoverFor(dotHit)
                self.cardSteps[#self.cardSteps + 1] = function()
                    local modified = not st:IsDefault()
                    dot.Visible = modified
                    dot.BackgroundColor3 = Theme.Accent
                    if modified and dhv.on then self:_showTip("Modified - right-click the row to reset") end
                end
                self.cardAreas[#self.cardAreas + 1] = { frame = body, setting = st, y0 = startY, y1 = startY + rowH, x0 = pad - 10, x1 = pad + contentW + 10 }
            end

            cy = startY + rowH
        end
    end

    if not any then
        makeText(body, { text = "This module has no settings.", size = SIZE.Module, color = C.Muted, pos = UDim2.fromOffset(pad, cy + 8), sz = UDim2.fromOffset(contentW, 20), z = 4 })
        cy = cy + 8 + 22
    end

    sectionLabel("Keybind")
    do
        local startY = rowStart()
        local rowH = 46
        rowLabel("Key", startY, rowH)
        local chipH, keyW, modeW, gap = 30, 96, 76, 8
        local chipY = startY + (rowH - chipH) / 2
        if not m.IsAction then
            local mode = self:_chip(body, UDim2.fromOffset(pad + contentW - keyW - gap - modeW, chipY), modeW, chipH, m.HoldMode and "Hold" or "Toggle", false, SIZE.Module, function()
                m.HoldMode = not m.HoldMode
            end)
            mode.frame.ZIndex = 5
            mode.label.main.ZIndex = 6
            self.cardSteps[#self.cardSteps + 1] = function() mode.setText(m.HoldMode and "Hold" or "Toggle") end
        end
        local chip = self:_chip(body, UDim2.fromOffset(pad + contentW - keyW, chipY), keyW, chipH, keyLabel(m.Key), false, SIZE.Module, function()
            if self.listening and self.listening.target == m then self.listening = nil return end
            self.listening = { kind = "module", target = m, since = os.clock() }
        end)
        chip.frame.ZIndex = 5
        chip.label.main.ZIndex = 6
        self.cardSteps[#self.cardSteps + 1] = function()
            local l = self.listening and self.listening.target == m
            chip.setText(l and "Press a key..." or keyLabel(m.Key))
            chip.setActive(l and true or false)
        end
        cy = startY + rowH
    end

    cy = cy + 18
    body.CanvasSize = UDim2.fromOffset(0, cy)
    sc.target = math.min(savedScroll, sc.range())
    sc.cur = sc.target
    self.cardSig = table.concat(visibleSig)
end

function Lib:_bindInput()
    local UIS = UserInputService
    self._conns = {}
    local function c(sig, fn) self._conns[#self._conns + 1] = sig:Connect(fn) end

    c(UIS.InputBegan, function(input, gp) self:_onInputBegan(input, gp) end)
    c(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if self.drag then
                self.drag = nil
                if self._pendingRefresh then self._pendingRefresh() end
            end
        end
        for _, m in ipairs(self.Modules) do
            if m.HoldMode and not m.IsAction and m.Key and bindMatches(m.Key, input) then m:SetEnabled(false) end
        end
    end)
    c(UIS.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            if self.drag then
                local mp = UIS:GetMouseLocation()
                self.drag(mp.X, mp.Y)
            end
        elseif input.UserInputType == Enum.UserInputType.MouseWheel and self.visible then
            if self.popup and self.popup.kind == "dropdown" then return end
            for _, sc in ipairs(self._scrollers) do
                if sc.hover.on and sc.frame.Parent and not (self.card and sc.isPanel) and not (not self.card and sc.isCard) then
                    sc.target = sc.target - input.Position.Z * 56
                    break
                end
            end
        end
    end)
end

function Lib:_onInputBegan(input, gp)
    local UIS = UserInputService
    local utype = input.UserInputType

    if utype == Enum.UserInputType.Keyboard and input.KeyCode == self.ToggleKey and not UIS:GetFocusedTextBox() then
        self:Toggle()
        return
    end

    if self.listening then
        if os.clock() - self.listening.since < 0.12 then return end
        if utype == Enum.UserInputType.MouseButton1 and os.clock() - self.listening.since < 0.25 then return end
        local bind = bindFromInput(input)
        if bind then
            local l = self.listening
            self.listening = nil
            if input.KeyCode == Enum.KeyCode.Escape then bind = nil end
            if l.kind == "module" then l.target.Key = bind else l.target:Set(bind) end
        end
        return
    end

    if self.visible then
        if utype == Enum.UserInputType.MouseButton1 or utype == Enum.UserInputType.MouseButton2 then
            local mp = UIS:GetMouseLocation()
            if self.popup and not inside(self.popup.frame, mp) then
                local wasDropdown = self.popup.kind == "dropdown"
                self:_closePopup()
                if utype == Enum.UserInputType.MouseButton1 and wasDropdown then return end
            end
            if utype == Enum.UserInputType.MouseButton2 and self.card and self.cardAreas and not self.popup and not self.picker then
                local body = self.cardScroller and self.cardScroller.frame
                if body and body.Parent and inside(body, mp) then
                    local scroll = body.CanvasPosition.Y
                    for _, a in ipairs(self.cardAreas) do
                        local bp = body.AbsolutePosition
                        local x0 = bp.X + a.x0 * Theme.Scale
                        local x1 = bp.X + a.x1 * Theme.Scale
                        local y0 = bp.Y + (a.y0 - scroll) * Theme.Scale
                        local y1 = bp.Y + (a.y1 - scroll) * Theme.Scale
                        if mp.X >= x0 and mp.X <= x1 and mp.Y >= y0 and mp.Y <= y1 then
                            self:_openContext(a.setting)
                            break
                        end
                    end
                end
            end
        end

        if utype == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                if self.picker then self:_closePicker()
                elseif self.popup then self:_closePopup()
                elseif self.card then self:_closeCard() end
                return
            end
            if input.KeyCode == Enum.KeyCode.F and UIS:IsKeyDown(Enum.KeyCode.LeftControl) and self.tab == 1 and not self.card and self.searchPanel then
                task.defer(function() self.searchPanel.searchBox:CaptureFocus() end)
                return
            end
        end
    end

    if gp then return end
    for _, m in ipairs(self.Modules) do
        if m.Key and bindMatches(m.Key, input) then
            if m.IsAction then m:_click()
            elseif m.HoldMode then m:SetEnabled(true)
            else m:Toggle() end
        end
    end
end

local Setting = {}
Setting.__index = Setting

function Setting:Get() return self.Value, self.Alpha end
function Setting:IsVisible() return self.VisibleWhen == nil or self.VisibleWhen() end

function Setting:Snap(v)
    local clamped = clamp(v, self.Min, self.Max)
    if not self.Step or self.Step <= 0 then return clamped end
    local k = math.floor((clamped - self.Min) / self.Step + 0.5 + 1e-9)
    return clamp(self.Min + k * self.Step, self.Min, self.Max)
end

function Setting:IsDefault()
    if self.Type == "Color" then
        return self.Value == self.DefaultValue and (self.Alpha or 1) == (self.DefaultAlpha or 1)
    end
    return self.Value == self.Default
end

function Setting:_fire()
    if self.Callback then
        local ok, err = pcall(self.Callback, self.Value, self.Alpha)
        if not ok then warn("[AnubisUI] callback error: " .. tostring(err)) end
    end
    if self.refresh then self.refresh() end
end

function Setting:Set(v, alpha)
    if self.Type == "Slider" then v = self:Snap(v) end
    if self.Type == "Color" then
        self.Value = v
        if alpha then self.Alpha = alpha end
        self:_fire()
        return
    end
    if self.Value == v then return end
    self.Value = v
    self:_fire()
end

function Setting:Reset()
    if self.Type == "Color" then
        self.Value, self.Alpha = self.DefaultValue, self.DefaultAlpha
        self:_fire()
    else
        self:Set(self.Default)
        if self.refresh then self.refresh() end
    end
end

local Module = {}
Module.__index = Module

function Module:SetEnabled(b)
    if self.Enabled == b then return end
    self.Enabled = b
    if self.Callback then
        local ok, err = pcall(self.Callback, b)
        if not ok then warn("[AnubisUI] callback error: " .. tostring(err)) end
    end
end

function Module:Toggle() self:SetEnabled(not self.Enabled) end
function Module:GetEnabled() return self.Enabled end

function Module:SetKey(k)
    if typeof(k) == "EnumItem" then k = k.Name end
    self.Key = k
end

function Module:_click()
    if self.ActionFn then
        local ok, err = pcall(self.ActionFn)
        if not ok then warn("[AnubisUI] action error: " .. tostring(err)) end
    end
end

function Module:HasModified()
    for _, s in ipairs(self.Settings) do
        if s.Type ~= "Button" and not s:IsDefault() then return true end
    end
    return false
end

function Module:ResetSettings()
    for _, s in ipairs(self.Settings) do
        if s.Type ~= "Button" then s:Reset() end
    end
end

local function newSetting(self, typ, o)
    local s = setmetatable({
        Type = typ, Name = o.Name or typ, Callback = o.Callback, VisibleWhen = o.Visible,
    }, Setting)
    self.Settings[#self.Settings + 1] = s
    return s
end

function Module:AddToggle(o)
    local s = newSetting(self, "Toggle", o)
    s.Value = o.Default and true or false
    s.Default = s.Value
    return s
end

function Module:AddSlider(o)
    local s = newSetting(self, "Slider", o)
    s.Min, s.Max, s.Step = o.Min or 0, o.Max or 100, o.Step or 0
    s.Value = s:Snap(o.Default or s.Min)
    s.Default = s.Value
    return s
end

function Module:AddDropdown(o)
    local s = newSetting(self, "Dropdown", o)
    s.Options = o.Options or {}
    s.Value = o.Default or s.Options[1]
    s.Default = s.Value
    return s
end
Module.AddMode = Module.AddDropdown

function Module:AddColor(o)
    local s = newSetting(self, "Color", o)
    s.Value = o.Default or Color3.new(1, 1, 1)
    s.Alpha = o.Alpha or 1
    s.DefaultValue, s.DefaultAlpha = s.Value, s.Alpha
    return s
end

function Module:AddKeybind(o)
    local s = newSetting(self, "Keybind", o)
    local d = o.Default
    if typeof(d) == "EnumItem" then d = d.Name end
    s.Value = d
    s.Default = d
    return s
end

function Module:AddTextbox(o)
    local s = newSetting(self, "Textbox", o)
    s.Value = o.Default or ""
    s.Default = s.Value
    s.Placeholder = o.Placeholder
    return s
end

function Module:AddButton(o)
    local s = newSetting(self, "Button", o)
    return s
end

local Category = {}
Category.__index = Category

function Category:AddModule(o)
    local m = setmetatable({
        Name = o.Name or "Module", Description = o.Description, Category = self, Enabled = false,
        Callback = o.Callback, HoldMode = o.HoldMode or false, Settings = {},
        IsAction = o.Action ~= nil, ShowInList = o.ShowInList ~= false, ActionFn = o.Action, Id = self.Name .. ":" .. (o.Name or "Module"), UI = self.UI,
    }, Module)
    if typeof(o.Key) == "EnumItem" then m.Key = o.Key.Name else m.Key = o.Key end
    self.Modules[#self.Modules + 1] = m
    self.UI.Modules[#self.UI.Modules + 1] = m
    if o.Default then m.Enabled = true end
    return m
end

function Lib:AddCategory(name, icon, opts)
    opts = opts or {}
    local cat = setmetatable({ Name = name, Icon = icon or "ankh", Modules = {}, UI = self }, Category)
    self.Categories[#self.Categories + 1] = cat
    if not self.searchPanel then
        self.searchPanel = self:_newPanel({ id = "search", title = "Search", icon = "magnifier", isSearch = true, showCategory = true })
    end
    cat.panel = self:_newPanel({ id = name, title = name, icon = cat.Icon, category = cat, collapsed = opts.Collapsed })

    local panels = self._panels
    for i, p in ipairs(panels) do
        if p == self.searchPanel then table.remove(panels, i) break end
    end
    panels[#panels + 1] = self.searchPanel
    self:_placePanels()
    return cat
end

function Lib:Open()
    if self.visible then return end
    self.visible = true
    self.gui.Enabled = true
    self.openedAt = os.clock()
    self.viewAt = os.clock()
    task.defer(function()
        self:_measure()
        self:_placePanels()
        self:_layoutChrome()
    end)
end

function Lib:Close()
    if not self.visible then return end
    self:_closeCard(true)
    self:_closePopup()
    self:_closePicker()
    self.listening = nil
    self.visible = false
    self.gui.Enabled = false
end

function Lib:Toggle()
    if self.visible then self:Close() else self:Open() end
end

function Lib:SetAccent(color)
    Theme.Accent = color
    for _, a in ipairs(self._anims) do
        if a.owner.Parent then a.apply(a.v) end
    end
    for _, p in ipairs(self._panels) do
        for _, r in ipairs(p.rowObjs or {}) do r.dirty = true end
    end
    if self.card then self:_buildCard(true) end
end

function Lib:ApplyTheme()
    self.uiScale.Scale = Theme.Scale
    self:_measure()
    for _, p in ipairs(self._panels) do
        p.group.BackgroundColor3 = Theme.Panels.Color
        p.group.BackgroundTransparency = tr(Theme.Panels.Opacity)
        p.groupCorner.CornerRadius = UDim.new(0, Theme.Rounding)
        p.h = nil
        p.pattern.surface = Theme.Panels
        p.pattern:update(true)
        p.sig = nil
    end
    self.tabGroup.BackgroundColor3 = Theme.TabBar.Color
    self.tabGroup.BackgroundTransparency = tr(Theme.TabBar.Opacity)
    self:SetAccent(Theme.Accent)
    self:_placePanels()
    self:_layoutChrome()
end

function Lib:Destroy()
    if self._loop then self._loop:Disconnect() end
    for _, c in ipairs(self._conns or {}) do c:Disconnect() end
    self.gui:Destroy()
end

Lib.Setting = Setting
Lib.Module = Module

local Hud = {}
Hud.__index = Hud

local H_VALUE = rgb(245, 245, 247)
local H_LABEL = rgb(163, 163, 171)
local H_CHAR = {}

local function round(v) return math.floor(v + 0.5) end
local function px(base, scale) return math.max(6, round(base * scale)) end
local function sstep(t) t = clamp(t, 0, 1) return t * t * (3 - 2 * t) end

local function charWidth(ch, size, font)
    local key = ch .. "|" .. size .. "|" .. tostring(font)
    local w = H_CHAR[key]
    if not w then
        if ch == " " then w = size * 0.28 else w = textWidth(ch, size, font) end
        H_CHAR[key] = w
    end
    return w
end

local function digitCell(size, font)
    local key = "cell|" .. size .. "|" .. tostring(font)
    local c = H_CHAR[key]
    if not c then
        c = 0
        for d = 0, 9 do c = math.max(c, charWidth(tostring(d), size, font)) end
        H_CHAR[key] = c
    end
    return c
end

local function tabularWidth(text, size, font)
    local cell = digitCell(size, font)
    local w = 0
    for i = 1, #text do
        local ch = text:sub(i, i)
        if ch:match("%d") then w = w + cell else w = w + charWidth(ch, size, font) end
    end
    return w
end

local function drawTabular(parent, text, size, font, x, y, h, color, guard)
    local cell = digitCell(size, font)
    local cx = 0
    for i = 1, #text do
        local ch = text:sub(i, i)
        local isDigit = ch:match("%d") ~= nil
        local w = isDigit and cell or charWidth(ch, size, font)
        if ch ~= " " then
            local function mk(ox, oy, col, transp, z)
                new("TextLabel", {
                    BackgroundTransparency = 1, Text = ch, TextSize = size, Font = font, TextColor3 = col, TextTransparency = transp,
                    Position = UDim2.fromOffset(x + cx + ox, y + oy), Size = UDim2.fromOffset(w, h),
                    TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = z,
                }, parent)
            end
            if guard then mk(1, 1, C.Black, 0.451, 2) end
            mk(0, 0, color, 0, 3)
        end
        cx = cx + w
    end
    return cx
end

local function drawText(parent, text, size, font, x, y, h, color, guard)
    local w = textWidth(text, size, font)
    local function mk(ox, oy, col, transp, z)
        new("TextLabel", {
            BackgroundTransparency = 1, Text = text, TextSize = size, Font = font, TextColor3 = col, TextTransparency = transp,
            Position = UDim2.fromOffset(x + ox, y + oy), Size = UDim2.fromOffset(w + 2, h),
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = z,
        }, parent)
    end
    if guard then mk(1, 1, C.Black, 0.451, 2) end
    mk(0, 0, color, 0, 3)
    return w
end

function Hud.new(ui)
    local self = setmetatable({}, Hud)
    self.ui = ui
    self.visible = true
    self.Rounding = 8

    self.ModuleList = {
        Enabled = true,
        Scale = 0.8,
        Side = "Right",
        Anchor = "Top",
        Margin = Vector2.new(10, 10),
        Surface = { Color = rgb(22, 24, 29), Opacity = 0.6 },
    }

    self.InfoBar = {
        Enabled = true,
        Scale = 1.15,
        Top = 21.5,
        Time = true,
        Fps = true,
        Ping = true,
        Surface = { Color = rgb(22, 24, 29), Opacity = 0.85, Background = "None", LineOpacity = 0.5 },
    }

    self.gui = new("ScreenGui", {
        Name = "AnubisHud", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 90,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, ui.gui.Parent)

    self.listRoot = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, self.gui)
    self.shadowGroups = {}
    for k = 1, 3 do
        self.shadowGroups[k] = new("CanvasGroup", { BackgroundTransparency = 1, GroupTransparency = tr(0.051), ZIndex = 1 }, self.listRoot)
    end
    self.fillGroup = new("CanvasGroup", { BackgroundTransparency = 1, GroupTransparency = tr(self.ModuleList.Surface.Opacity), ZIndex = 2 }, self.listRoot)
    self.textLayer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, self.listRoot)
    self.rows = {}
    self.order = {}

    self.barRoot = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, self.gui)
    self.barHolder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10) }, self.barRoot)
    self.barShadows = {}
    for k = 1, 3 do
        local f = new("Frame", { BackgroundColor3 = C.Black, BorderSizePixel = 0, ZIndex = 1 }, self.barHolder)
        self.barShadows[k] = { f = f, c = corner(f, 8) }
    end
    self.barFill = new("CanvasGroup", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, self.barHolder)
    self.barFillCorner = corner(self.barFill, 8)
    self.barStroke = stroke(self.barFill, C.White, 0.09, 1)
    self.barPattern = Pattern.new(self.barFill, self.InfoBar.Surface)
    self.barContent = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, self.barHolder)

    self:_initWatchers()
    self.frames, self.acc, self.fps, self.ping = 0, 0, 0, 0
    self.barSig = nil
    self.barW, self.barH = 10, 10

    self._conn = RunService.RenderStepped:Connect(function(dt) self:_update(dt) end)
    return self
end

local H_WARN = rgb(255, 69, 58)

function Hud:_initWatchers()
    self.Watchers = {
        Enabled = true, Scale = 1, X = 10, Y = 43, Title = "PLAYERS", Text = "WATCHING YOU", MaxRows = 8,
        Surface = { Color = rgb(22, 24, 29), Opacity = 0.2, Background = "Flow", LineOpacity = 1 },
    }
    self.wList = {}
    self.wSince = {}
    self.wRoot = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, self.gui)
    self.wHolder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10) }, self.wRoot)
    self.wShadows = {}
    for k = 1, 3 do
        local f = new("Frame", { BackgroundColor3 = C.Black, BorderSizePixel = 0, ZIndex = 1 }, self.wHolder)
        self.wShadows[k] = { f = f, c = corner(f, 8) }
    end
    self.wFill = new("CanvasGroup", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, self.wHolder)
    self.wFillCorner = corner(self.wFill, 8)
    self.wPattern = Pattern.new(self.wFill, self.Watchers.Surface)
    self.wContent = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, self.wHolder)
    self.wSig = nil
end

function Hud:SetWatcher(id, name)
    if not self.wList[id] then
        self.wList[id] = { id = id, name = name, since = os.clock(), order = os.clock() }
    else
        self.wList[id].name = name
    end
end

function Hud:RemoveWatcher(id)
    self.wList[id] = nil
end

function Hud:ClearWatchers()
    self.wList = {}
    self.wSince = {}
end

local function fmtElapsed(sec)
    sec = math.max(0, math.floor(sec))
    if sec >= 3600 then return string.format("%d:%02d:%02d", sec // 3600, sec % 3600 // 60, sec % 60) end
    return string.format("%d:%02d", sec // 60, sec % 60)
end

function Hud:_collectPlayers()
    local me = Players.LocalPlayer
    local now = os.clock()
    local lines = {}
    for _, p in ipairs(Players:GetPlayers()) do
      if p ~= me then
        local id = p.UserId
        local watching = self.wList[id] ~= nil
        if watching then
            self.wSince[id] = self.wSince[id] or now
        else
            self.wSince[id] = nil
        end
        lines[#lines + 1] = { id = id, name = p.Name, watching = watching, since = self.wSince[id], self = false, alert = watching and math.max(0, 1 - (now - self.wSince[id]) / 4) or 0 }
      end
    end
    table.sort(lines, function(a, b)
        if a.watching ~= b.watching then return a.watching end
        if a.watching then return a.since < b.since end
        if a.self ~= b.self then return a.self end
        return a.name:lower() < b.name:lower()
    end)
    local total = #lines
    local max = self.Watchers.MaxRows
    local more = 0
    if #lines > max then
        more = #lines - max
        for i = #lines, max + 1, -1 do lines[i] = nil end
    end
    return lines, more, total
end

function Hud:_updateWatchers()
    local cfg = self.Watchers
    if not cfg.Enabled then
        self.wRoot.Visible = false
        self.wSig = nil
        return
    end
    local lines, more, total = self:_collectPlayers()
    if #lines == 0 then
        self.wRoot.Visible = false
        self.wSig = nil
        return
    end
    self.wRoot.Visible = true
    local now = os.clock()
    local sigParts = { cfg.Scale, cfg.X, cfg.Y, self.Rounding, tostring(cfg.Surface.Opacity), more, total }
    for _, w in ipairs(lines) do
        if w.alert > 0 then sigParts[#sigParts + 1] = "a" .. math.floor(now * 20) end
        sigParts[#sigParts + 1] = w.id .. w.name .. (w.watching and math.floor(now - w.since) or "-")
    end
    local sig = table.concat(sigParts, "|")
    if sig ~= self.wSig then
        self.wSig = sig
        self:_buildWatchers(lines, now, more, total)
    end
    self.wPattern:update()
end

function Hud:_buildWatchers(lines, now, more, total)
    local cfg = self.Watchers
    local s = cfg.Scale
    local font = Theme.Font
    local tpx, lpx = px(17, s), px(14, s)
    local rowFull, headH, pad = 22 * s, 20 * s, 8 * s
    local face = math.max(8, round(16 * s / 8) * 8)
    local nRows = #lines + (more > 0 and 1 or 0)

    local count = tostring(total)
    local headerW = textWidth(cfg.Title, lpx, font) + 5 * s + tabularWidth(count, tpx, font)
    local nameCol, stateCol = 0, 0
    local tag = cfg.Text
    local tagW = textWidth(tag, lpx, font)
    for _, w in ipairs(lines) do
        w.nameW = textWidth(w.name, tpx, font)
        nameCol = math.max(nameCol, w.nameW)
        if w.watching then
            w.value = fmtElapsed(now - w.since)
            w.valueW = tabularWidth(w.value, tpx, font)
            stateCol = math.max(stateCol, tagW + 4 * s + w.valueW)
        end
    end
    local rowW = face + 6 * s + nameCol + (stateCol > 0 and 14 * s + stateCol or 0)
    local w = round(pad * 2 + math.max(headerW, rowW, 120 * s))
    local h = round(headH + rowFull * nRows)

    self.wHolder.Position = UDim2.fromOffset(cfg.X, cfg.Y)
    self.wHolder.Size = UDim2.fromOffset(w, h)
    local surf = cfg.Surface
    local r = math.min(self.Rounding, 6) * s
    self.wFill.BackgroundColor3 = surf.Color
    self.wFill.BackgroundTransparency = tr(surf.Opacity)
    self.wFillCorner.CornerRadius = UDim.new(0, r)
    self.wPattern.surface = surf

    local sc = math.max(1, s)
    local geo = {
        { -sc, -0.5 * sc, w + 2 * sc, h + 2 * sc, 0.18, r + sc },
        { -2 * sc, 0.5 * sc, w + 4 * sc, h + 3 * sc, 0.09, r + 2 * sc },
        { -3 * sc, 1.5 * sc, w + 6 * sc, h + 4.5 * sc, 0.047, r + 3 * sc },
    }
    for k = 1, 3 do
        local g, sh = geo[k], self.wShadows[k]
        sh.f.Position = UDim2.fromOffset(g[1], g[2])
        sh.f.Size = UDim2.fromOffset(g[3], g[4])
        sh.f.BackgroundTransparency = tr(g[5])
        sh.c.CornerRadius = UDim.new(0, g[6])
    end

    for _, c in ipairs(self.wContent:GetChildren()) do c:Destroy() end
    local guard = surf.Opacity < 0.55
    local cw = drawText(self.wContent, cfg.Title, lpx, font, pad, 0, headH, H_LABEL, guard)
    drawTabular(self.wContent, count, tpx, font, pad + cw + 5 * s, 0, headH, H_VALUE, guard)

    for i, ln in ipairs(lines) do
        local rowH = round(rowFull)
        local y0 = round(headH + rowFull * (i - 1))
        if ln.watching then
            local glow = 0.14
            if ln.alert > 0 then
                local el = (1 - ln.alert) * 4
                glow = glow + 0.24 * ln.alert * (0.5 + 0.5 * math.cos(el * 2 * math.pi / 0.5))
            end
            local tint = new("Frame", {
                BackgroundColor3 = H_WARN, BackgroundTransparency = tr(glow), BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, y0), Size = UDim2.fromOffset(w, rowH), ZIndex = 3,
            }, self.wContent)
            if i == nRows then corner(tint, r) end
            new("Frame", {
                BackgroundColor3 = H_WARN, BorderSizePixel = 0,
                Position = UDim2.fromOffset(round(3 * s), y0 + round(4 * s)), Size = UDim2.fromOffset(math.max(2, round(2 * s)), rowH - round(8 * s)), ZIndex = 4,
            }, self.wContent)
        end
        local img = new("ImageLabel", {
            BackgroundColor3 = C.Surface, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. ln.id .. "&w=48&h=48",
            Position = UDim2.fromOffset(round(pad), y0 + round((rowH - face) / 2)), Size = UDim2.fromOffset(face, face), ZIndex = 4,
        }, self.wContent)
        corner(img, math.max(1, round(2 * s)))
        stroke(img, C.White, 0.09, 1)
        drawText(self.wContent, ln.name, tpx, font, pad + face + 6 * s, y0, rowH, ln.self and H_LABEL or H_VALUE, guard)
        if ln.watching then
            local sx = w - pad - tagW - 4 * s - ln.valueW
            drawText(self.wContent, tag, lpx, font, sx, y0 + 1, rowH, H_WARN, guard)
            drawTabular(self.wContent, ln.value, tpx, font, sx + tagW + 4 * s, y0, rowH, H_LABEL, guard)
        end
    end
    if more > 0 then
        local y0 = round(headH + rowFull * #lines)
        drawText(self.wContent, "+" .. more .. " more", lpx, font, pad + face + 6 * s, y0, round(rowFull), H_LABEL, guard)
    end
end

function Hud:SetVisible(b)
    self.visible = b and true or false
    self.gui.Enabled = self.visible
end

function Hud:Destroy()
    if self._conn then self._conn:Disconnect() end
    self.gui:Destroy()
end

function Hud:_listed(m)
    if m.IsAction or m.ShowInList == false then return false end
    local cat = m.Category
    if cat and type(cat.Name) == "string" and cat.Name:lower() == "settings" then return false end
    return true
end

function Hud:_readPing()
    local ok, v = pcall(function()
        return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(v) == "number" then return math.max(0, round(v)) end
    return self.ping
end

function Hud:_buildBar(items)
    local cfg = self.InfoBar
    local s = cfg.Scale
    local font = Theme.Font
    local vpx, lpx = px(18, s), px(14, s)
    local segs = {}
    local total = 12 * s * 2

    for i, it in ipairs(items) do
        local vw = tabularWidth(it.value, vpx, font)
        local dw = it.dim and tabularWidth(it.dim, vpx, font) or 0
        local content = vw + dw
        if it.unit then content = content + 4 * s + textWidth(it.unit, lpx, font) end
        local slot = math.ceil(content)
        segs[i] = { it = it, vw = vw, dw = dw, content = content, slot = slot }
        total = total + slot
    end
    if #segs > 1 then total = total + (#segs - 1) * (10 * s * 2 + 1) end

    local w, h = round(total), round(28 * s)
    self.barW, self.barH = w, h
    self.barHolder.Size = UDim2.fromOffset(w, h)

    local surf = cfg.Surface
    local r = self.Rounding * s
    self.barFill.BackgroundColor3 = surf.Color
    self.barFill.BackgroundTransparency = tr(surf.Opacity)
    self.barFillCorner.CornerRadius = UDim.new(0, r)
    self.barPattern.surface = surf

    local sc = math.max(1, s)
    local geo = {
        { -sc, -0.5 * sc, w + 2 * sc, h + 2 * sc, 0.18, r + sc },
        { -2 * sc, 0.5 * sc, w + 4 * sc, h + 3 * sc, 0.09, r + 2 * sc },
        { -3 * sc, 1.5 * sc, w + 6 * sc, h + 4.5 * sc, 0.047, r + 3 * sc },
    }
    for k = 1, 3 do
        local g, sh = geo[k], self.barShadows[k]
        sh.f.Position = UDim2.fromOffset(g[1], g[2])
        sh.f.Size = UDim2.fromOffset(g[3], g[4])
        sh.f.BackgroundTransparency = tr(g[5])
        sh.c.CornerRadius = UDim.new(0, g[6])
    end

    for _, c in ipairs(self.barContent:GetChildren()) do c:Destroy() end
    local guard = surf.Opacity < 0.55
    local valueTop = math.floor((h - vpx) * 0.5)
    local cx = 12 * s

    for i, seg in ipairs(segs) do
        local it = seg.it
        local vx = it.unit and (cx + seg.slot - seg.content) or cx
        drawTabular(self.barContent, it.value, vpx, font, vx, 0, h, H_VALUE, guard)
        vx = vx + seg.vw
        if it.dim then
            drawTabular(self.barContent, it.dim, vpx, font, vx, 0, h, H_LABEL, guard)
            vx = vx + seg.dw
        end
        if it.unit then
            drawText(self.barContent, it.unit, lpx, font, vx + 4 * s, 1 * s, h, H_LABEL, guard)
        end
        cx = cx + seg.slot
        if i < #segs then
            new("Frame", {
                BackgroundColor3 = C.White, BackgroundTransparency = tr(0.122), BorderSizePixel = 0,
                Position = UDim2.fromOffset(round(cx + 10 * s), round(h * 0.5 - 6 * s)), Size = UDim2.fromOffset(1, round(12 * s)), ZIndex = 3,
            }, self.barContent)
            cx = cx + 10 * s * 2 + 1
        end
    end
end

function Hud:_updateBar(dt)
    local cfg = self.InfoBar
    self.barRoot.Visible = cfg.Enabled
    if not cfg.Enabled then return end

    self.acc = self.acc + dt
    self.frames = self.frames + 1
    if self.acc >= 0.5 then
        self.fps = round(self.frames / self.acc)
        self.frames, self.acc = 0, 0
        if cfg.Ping then self.ping = self:_readPing() end
    end

    local items = {}
    local sig = {}
    if cfg.Time then
        local t = os.date("*t")
        items[#items + 1] = { value = string.format("%02d:%02d", t.hour, t.min), dim = string.format(":%02d", t.sec) }
        sig[#sig + 1] = t.hour .. ":" .. t.min .. ":" .. t.sec
    end
    if cfg.Fps then
        items[#items + 1] = { value = tostring(self.fps), unit = "fps" }
        sig[#sig + 1] = "f" .. self.fps
    end
    if cfg.Ping then
        items[#items + 1] = { value = tostring(self.ping), unit = "ms" }
        sig[#sig + 1] = "p" .. self.ping
    end

    if #items == 0 then
        self.barRoot.Visible = false
        return
    end

    local key = table.concat(sig, "|") .. "|" .. cfg.Scale .. "|" .. self.Rounding .. "|" .. tostring(cfg.Surface.Opacity) .. "|" .. tostring(cfg.Surface.Color)
    if key ~= self.barSig then
        self.barSig = key
        self:_buildBar(items)
    end

    local sw = self.gui.AbsoluteSize.X
    self.barHolder.Position = UDim2.fromOffset(round((sw - self.barW) / 2), round(cfg.Top))
    self.barPattern:update()
end

function Hud:_makeRow(m, cfg, s)
    local row = { module = m, anim = 0, shadow = {}, patches = {} }
    local col = cfg.Surface.Color
    row.fill = new("Frame", { BackgroundColor3 = col, BorderSizePixel = 0 }, self.fillGroup)
    row.fillCorner = corner(row.fill, 4)
    for i = 1, 4 do
        row.patches[i] = new("Frame", { BackgroundColor3 = col, BorderSizePixel = 0, Visible = false }, self.fillGroup)
    end
    for k = 1, 3 do
        local f = new("Frame", { BackgroundColor3 = C.Black, BorderSizePixel = 0 }, self.shadowGroups[k])
        row.shadow[k] = { f = f, c = corner(f, 4) }
    end
    row.clip = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true }, self.textLayer)
    local function lbl(col2, z)
        return new("TextLabel", {
            BackgroundTransparency = 1, Text = m.Name, Font = Theme.Font, TextColor3 = col2, ZIndex = z,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, row.clip)
    end
    row.textShadow = lbl(C.Black, 1)
    row.label = lbl(C.White, 2)
    return row
end

function Hud:_destroyRow(row)
    row.fill:Destroy()
    for _, p in ipairs(row.patches) do p:Destroy() end
    for _, sh in ipairs(row.shadow) do sh.f:Destroy() end
    row.clip:Destroy()
end

function Hud:_updateList(dt)
    local cfg = self.ModuleList
    self.listRoot.Visible = cfg.Enabled
    if not cfg.Enabled then return end

    local s = cfg.Scale
    local tpx = px(17, s)
    local rowFull = 18 * s
    local radius = math.min(self.Rounding, 6) * s
    local right = cfg.Side ~= "Left"
    local pad = 6 * s
    local font = Theme.Font
    local k = 1 - math.exp(-12 * dt)

    local changed = false
    for _, m in ipairs(self.ui.Modules) do
        if self:_listed(m) and m.Enabled and not self.rows[m] then
            self.rows[m] = self:_makeRow(m, cfg, s)
            changed = true
        end
    end

    local count = 0
    for m, row in pairs(self.rows) do
        local target = (m.Enabled and self:_listed(m)) and 1 or 0
        if row.anim ~= target then
            local nx = row.anim + (target - row.anim) * k
            if math.abs(nx - target) < 0.005 then nx = target end
            row.anim = nx
            changed = true
        end
        if row.anim == 0 and target == 0 then
            self:_destroyRow(row)
            self.rows[m] = nil
            changed = true
        else
            count = count + 1
            if row.measuredPx ~= tpx or row.measuredName ~= m.Name then
                row.measuredPx, row.measuredName = tpx, m.Name
                row.nameW = textWidth(m.Name, tpx, font)
                row.label.Text = m.Name
                row.textShadow.Text = m.Name
                row.label.TextSize = tpx
                row.textShadow.TextSize = tpx
                changed = true
            end
        end
    end

    local sw, sh = self.gui.AbsoluteSize.X, self.gui.AbsoluteSize.Y
    local layoutKey = sw .. "x" .. sh .. "|" .. s .. "|" .. cfg.Side .. "|" .. cfg.Anchor .. "|" .. cfg.Margin.X .. "|" .. cfg.Margin.Y .. "|" .. self.Rounding
    if layoutKey ~= self.listKey then
        self.listKey = layoutKey
        changed = true
    end
    if not changed then return end

    local order = {}
    for _, row in pairs(self.rows) do order[#order + 1] = row end
    local bottom = cfg.Anchor == "Bottom"
    table.sort(order, function(a, b)
        if a.nameW ~= b.nameW then
            if bottom then return a.nameW < b.nameW end
            return a.nameW > b.nameW
        end
        return a.module.Name < b.module.Name
    end)

    local totalH = 0
    for _, row in ipairs(order) do totalH = totalH + rowFull * sstep(row.anim) end
    local cy = bottom and (sh - cfg.Margin.Y - totalH) or cfg.Margin.Y
    local edgeX = right and (sw - cfg.Margin.X) or cfg.Margin.X

    local steps = {}
    for _, row in ipairs(order) do
        local open = sstep(row.anim)
        local rowH = rowFull * open
        local top = round(cy)
        local bot = round(cy + rowH)
        cy = cy + rowH
        if bot > top then
            local rowW = round(12 * s + row.nameW)
            local slide = round(rowW * (1 - open))
            local l = right and (edgeX - rowW + slide) or (edgeX - slide)
            steps[#steps + 1] = { row = row, l = l, t = top, r = l + rowW, b = bot, a = math.min(1, row.anim * 1.5), rowW = rowW }
        else
            row.fill.Visible = false
            for _, p in ipairs(row.patches) do p.Visible = false end
            for _, shd in ipairs(row.shadow) do shd.f.Visible = false end
            row.clip.Visible = false
        end
    end

    if #steps == 0 then
        for k2 = 1, 3 do self.shadowGroups[k2].Visible = false end
        self.fillGroup.Visible = false
        return
    end
    for k2 = 1, 3 do self.shadowGroups[k2].Visible = true end
    self.fillGroup.Visible = true

    local minL, minT, maxR, maxB = math.huge, math.huge, -math.huge, -math.huge
    for _, q in ipairs(steps) do
        minL = math.min(minL, q.l)
        minT = math.min(minT, q.t)
        maxR = math.max(maxR, q.r)
        maxB = math.max(maxB, q.b)
    end
    local pad2 = 12
    local ox, oy = minL - pad2, minT - pad2
    local gw, gh = maxR - minL + pad2 * 2, maxB - minT + pad2 * 2 + 4
    local function placeGroup(g)
        g.Position = UDim2.fromOffset(ox, oy)
        g.Size = UDim2.fromOffset(gw, gh)
    end
    placeGroup(self.fillGroup)
    for k2 = 1, 3 do placeGroup(self.shadowGroups[k2]) end

    local textInset = math.floor((rowFull - tpx) / 2)
    local spreadBase = math.max(1, s)
    local fillColor = cfg.Surface.Color

    for j, q in ipairs(steps) do
        local row = q.row
        local up, dn = steps[j - 1], steps[j + 1]
        local w, h = q.r - q.l, q.b - q.t
        local tl = (up == nil) or up.l > q.l + 0.5
        local trc = (up == nil) or up.r < q.r - 0.5
        local bl = (dn == nil) or dn.l > q.l + 0.5
        local brc = (dn == nil) or dn.r < q.r - 0.5
        local rr = math.min(radius, h / 2, w / 2)

        row.fill.Visible = true
        row.fill.BackgroundColor3 = fillColor
        row.fill.Position = UDim2.fromOffset(q.l - ox, q.t - oy)
        row.fill.Size = UDim2.fromOffset(w, h)
        row.fill.BackgroundTransparency = tr(q.a)
        row.fillCorner.CornerRadius = UDim.new(0, rr)

        local flags = { tl, trc, bl, brc }
        local pos = {
            { q.l - ox, q.t - oy },
            { q.r - ox - rr, q.t - oy },
            { q.l - ox, q.b - oy - rr },
            { q.r - ox - rr, q.b - oy - rr },
        }
        for i = 1, 4 do
            local p = row.patches[i]
            if flags[i] then
                p.Visible = false
            else
                p.Visible = true
                p.BackgroundColor3 = fillColor
                p.BackgroundTransparency = tr(q.a)
                p.Position = UDim2.fromOffset(pos[i][1], pos[i][2])
                p.Size = UDim2.fromOffset(rr, rr)
            end
        end

        for k2 = 1, 3 do
            local spread = k2 * spreadBase
            local shd = row.shadow[k2]
            local first, last = (j == 1), (j == #steps)
            local top = q.t - (first and spread or 0)
            local bot = q.b + (last and (spread + spreadBase) or 0)
            shd.f.Visible = true
            shd.f.Position = UDim2.fromOffset(q.l - spread - ox, top - oy)
            shd.f.Size = UDim2.fromOffset(w + spread * 2, bot - top)
            shd.f.BackgroundTransparency = tr(q.a)
            shd.c.CornerRadius = UDim.new(0, radius + spread)
        end

        row.clip.Visible = true
        row.clip.Position = UDim2.fromOffset(q.l, q.t)
        row.clip.Size = UDim2.fromOffset(w, h)
        local ty = textInset - (rowFull - h) * 0.5 - (rowFull - tpx) / 2 + (rowFull - tpx) / 2
        local lw = w - pad
        local xAlign = right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
        local lx = right and 0 or pad
        local yoff = -(rowFull - h) * 0.5
        for _, lab in ipairs({ row.label, row.textShadow }) do
            lab.TextXAlignment = xAlign
            lab.Size = UDim2.fromOffset(lw, rowFull)
            lab.Position = UDim2.fromOffset(lx + (lab == row.textShadow and 1 or 0), yoff + (lab == row.textShadow and 1 or 0))
        end
        local ta = row.anim * row.anim
        row.label.TextTransparency = tr(ta)
        row.textShadow.TextTransparency = tr(0.549 * ta)
    end
end

function Hud:_update(dt)
    if not self.visible then return end
    for _, name in ipairs({ "_updateBar", "_updateList", "_updateWatchers" }) do
        local ok, err = pcall(self[name], self, dt)
        if not ok and self._lastErr ~= err then
            self._lastErr = err
            warn("[anubis hud] " .. name .. ": " .. tostring(err))
        end
    end
end

local TweenService = game:GetService("TweenService")

local Library = { Windows = {}, SettingsCategories = {}, Theme = Theme, Lib = Lib, Version = "1.0.0" }

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local ui = Lib.new({
        ToggleKey = cfg.ToggleKeybind or Enum.KeyCode.RightShift,
    })
    ui.gui.Name = "AnubisUI"
    local win = { UI = ui }
    local hud = Hud.new(ui)
    win.Hud = hud

    function win:AddCategory(name, icon, opts)
        local cat = ui:AddCategory(name, icon, opts)
        if type(name) == "string" and name:lower() == "settings" then
            local hm = cat:AddModule({
                Name = "HUD",
                Description = "module list and info bar",
                Default = true,
                Callback = function(on) hud:SetVisible(on) end,
            })
            hm:AddToggle({ Name = "Module list", Default = true, Callback = function(v) hud.ModuleList.Enabled = v end })
            hm:AddToggle({ Name = "Info bar", Default = true, Callback = function(v) hud.InfoBar.Enabled = v end })
            hm:AddToggle({ Name = "Time", Default = true, Callback = function(v) hud.InfoBar.Time = v end })
            hm:AddToggle({ Name = "FPS", Default = true, Callback = function(v) hud.InfoBar.Fps = v end })
            hm:AddToggle({ Name = "Ping", Default = true, Callback = function(v) hud.InfoBar.Ping = v end })
            hm:AddToggle({ Name = "Player list", Default = true, Callback = function(v) hud.Watchers.Enabled = v end })
            Library.SettingsCategories[#Library.SettingsCategories + 1] = cat
            if Library._settingsHook then Library._settingsHook(cat) end
        end
        return cat
    end
    win.AddTab = win.AddCategory
    function win:Show() ui:Open() end
    function win:Hide() ui:Close() end
    function win:Toggle() ui:Toggle() end
    function win:IsVisible() return ui.visible end
    function win:SetAccent(c) ui:SetAccent(c) end
    function win:SetToggleKeybind(k) ui.ToggleKey = k end
    function win:Destroy()
        hud:Destroy()
        ui:Destroy()
        for i, w in ipairs(Library.Windows) do if w == win then table.remove(Library.Windows, i) break end end
    end

    self.Windows[#self.Windows + 1] = win
    ui:Open()
    return win
end

function Library:SetAccent(c)
    for _, w in ipairs(self.Windows) do w:SetAccent(c) end
end

function Library:Notify(a, b)
    local cfg = type(a) == "table" and a or { Title = "anubis", Description = tostring(a), Time = tonumber(b) or 3 }
    if not self._notifyGui then
        local parent = self.Windows[1] and self.Windows[1].UI.gui.Parent
        if not parent then
            local ok, hui = pcall(function() return gethui and gethui() end)
            parent = (ok and hui) or Players.LocalPlayer:WaitForChild("PlayerGui")
        end
        self._notifyGui = new("ScreenGui", { Name = "AnubisNotify", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 200 }, parent)
        local holder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 16), Size = UDim2.fromOffset(280, 600) }, self._notifyGui)
        new("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        self._notifyHolder = holder
    end
    local toast = new("CanvasGroup", {
        BackgroundColor3 = C.Popup, BorderSizePixel = 0, Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1,
    }, self._notifyHolder)
    corner(toast, 10)
    stroke(toast, C.White, 0.078, 1)
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, toast)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, toast)
    new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), Text = cfg.Title or "anubis", Font = Theme.FontBold, TextSize = 16, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1 }, toast)
    if cfg.Description and cfg.Description ~= "" then
        new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = cfg.Description, Font = Theme.Font, TextSize = 14, TextColor3 = C.Muted, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 }, toast)
    end
    local bar = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.fromOffset(3, 0), ZIndex = 2, LayoutOrder = 3 }, toast)
    bar.Visible = false
    TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
    task.delay(cfg.Time or 3, function()
        if toast.Parent then
            local t = TweenService:Create(toast, TweenInfo.new(0.25), { GroupTransparency = 1 })
            t:Play()
            t.Completed:Wait()
            toast:Destroy()
        end
    end)
end

function Library:Unload()
    for i = #self.Windows, 1, -1 do self.Windows[i]:Destroy() end
    if self._notifyGui then self._notifyGui:Destroy() self._notifyGui = nil end
end

return Library
