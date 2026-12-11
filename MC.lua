-- >>>>>>>>>> 第 01 段 / 共 17 段 —— 环境·配置·配色·APP 容器 <<<<<<<<<<
-- SONIC · 纯白亚克力灵动岛 · 石墨冷蓝打光抽屉 · 无拉扯自瞄 · 分层 ESP
-- 红线：只做打光与配色，不堆 UI 特效；不碰血量/速度/击杀；不自动开火；零网络零 Remote。
if not game:IsLoaded() then game.Loaded:Wait() end

local APP = { conns = {}, esp = {}, pool = {}, fx = {}, rowSeq = 0, time = 0 }
APP.P      = game:GetService("Players")
APP.RS     = game:GetService("RunService")
APP.UIS    = game:GetService("UserInputService")
APP.TS     = game:GetService("TweenService")
APP.CG     = game:GetService("CoreGui")
APP.LGT    = game:GetService("Lighting")
APP.LP     = APP.P.LocalPlayer
APP.CAM    = workspace.CurrentCamera
APP.UI_NAME = "SONIC"

APP.toast = function(_) end
APP.Unload = function() end
APP.Start = function() end
APP.selfCheck = function() return "" end

local UI_NAME = APP.UI_NAME
pcall(function()
    local pg = APP.LP:FindFirstChildOfClass("PlayerGui")
    for _, root in ipairs({ pg, APP.CG }) do
        if root then
            for _, n in ipairs({ UI_NAME, "SONIC_Island", "DB_Ninja_Prime", "DB_Ninja_Prime_V2" }) do
                local old = root:FindFirstChild(n)
                if old then old:Destroy() end
            end
        end
    end
    for _, k in ipairs({ "SONIC_AIM", "SONIC_ESP", "SONIC_MAIN", "SONIC_MOTION", "DBPrimeAim" }) do
        APP.RS:UnbindFromRenderStep(k)
    end
end)

local hui = APP.LP:FindFirstChildOfClass("PlayerGui")
pcall(function()
    if type(gethui) == "function" then
        local h = gethui()
        if h then hui = h end
    end
end)
if not hui then hui = APP.CG end
APP.hui = hui

local FONT = Enum.Font.Gotham
pcall(function() FONT = Enum.Font.BuilderSansExtraBold end)
APP.FONT = FONT

APP.drawingOK = false
pcall(function()
    local d = Drawing.new("Circle")
    if d then APP.drawingOK = true; d:Remove() end
end)
APP.backend = APP.drawingOK and "Drawing" or "GUI"

local CFG = {
    menuTint     = 2,
    glassAlpha   = 0.72,
    panelW       = 440,
    panelH       = 320,
    islandTop    = 8,
    islandOn     = true,
    showFps      = true,
    dimOn        = false,
    scanline     = false,
    borderBreath = false,
    hueLight     = false,
    aimOn        = false,
    aimMode      = 1,
    aimKey       = Enum.KeyCode.RightAlt,
    FOVRadius    = 130,
    aimSpeed     = 0.80,
    maxDegPerSec = 420,
    deadZone     = 6,
    pitchLimit   = 89.5,
    stickiness   = 0.85,
    minLockTime  = 0.22,
    switchCd     = 0.18,
    enterScale   = 0.96,
    exitScale    = 1.06,
    predict      = true,
    bulletSpeed  = 320,
    predictScale = 1.0,
    partMode     = 1,
    teamCheck    = true,
    friendCheck  = false,
    deadCheck    = true,
    visibleOnly  = false,
    npcOn        = true,
    maxDist      = 350,
    minDist      = 0,
    hpMin        = 0,
    hpMax        = 1000,
    fovCone      = 180,
    speedMin     = 0,
    strategy     = 1,
    ringSpin     = 14,
    ringStable   = true,
    ringHot      = true,
    espOn        = true,
    espBox       = true,
    espHealth    = true,
    espHpNum     = false,
    espName      = true,
    espDist      = true,
    espWeapon    = false,
    espSpeed     = false,
    espSkel      = false,
    espTrail     = false,
    espHead      = false,
    espOffline   = false,
    espLine      = false,
    espTeamColor = true,
    espMax       = 24,
    espDistLim   = 500,
    espTick      = 0.10,
    crossOn      = true,
    crossHit     = true,
    fxOn         = true,
}
APP.CFG = CFG

local AIM_MODE_NAME = { "档1 纯视觉", "档2 准星", "档3 镜头" }
local STRAT_NAME = {
    "最近距离", "屏幕中心", "最低血量", "最高威胁",
    "粘性优先", "最高速度", "最近命中", "随机轮换",
}
local PART_NAME = { "头部", "胸口", "随机部位" }
APP.AIM_MODE_NAME, APP.STRAT_NAME, APP.PART_NAME = AIM_MODE_NAME, STRAT_NAME, PART_NAME

local function mc()
    if CFG.menuTint == 1 then
        return {
            bg = Color3.fromRGB(246, 248, 252),
            card = Color3.fromRGB(255, 255, 255),
            text = Color3.fromRGB(24, 32, 46),
            sub = Color3.fromRGB(110, 124, 146),
            line = Color3.fromRGB(220, 228, 240),
            light = Color3.fromRGB(255, 255, 255),
            accent = Color3.fromRGB(60, 110, 200),
        }
    end
    return {
        bg = Color3.fromRGB(13, 19, 31),
        card = Color3.fromRGB(20, 29, 45),
        text = Color3.fromRGB(232, 240, 252),
        sub = Color3.fromRGB(132, 150, 178),
        line = Color3.fromRGB(58, 82, 116),
        light = Color3.fromRGB(120, 165, 225),
        accent = Color3.fromRGB(96, 170, 255),
    }
end
APP.mc = mc

local function addConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(APP.conns, c)
    return c
end
APP.addConn = addConn
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 02 段 / 共 17 段 —— 视觉工具库·亚克力·打光·无彩色 <<<<<<<<<<
local CFG, mc = APP.CFG, APP.mc

local function corner(o, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 10)
    c.Parent = o
    return c
end
local function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = col
    s.Thickness = th or 1
    s.Transparency = tr or 0.7
    s.Parent = o
    return s
end
local function acrylic(parent, opts)
    opts = opts or {}
    local c = mc()
    local f = Instance.new("Frame")
    f.BackgroundColor3 = opts.bg or c.card
    f.BackgroundTransparency = opts.alpha or (1 - CFG.glassAlpha)
    f.BorderSizePixel = 0
    f.Size = opts.size or UDim2.fromOffset(100, 40)
    f.Position = opts.pos or UDim2.fromOffset(0, 0)
    f.AnchorPoint = opts.anchor or Vector2.new(0, 0)
    f.ZIndex = opts.z or 10
    f.Parent = parent
    corner(f, opts.r or 12)
    stroke(f, c.line, 1, 0.72)
    local hi = Instance.new("Frame")
    hi.Size = UDim2.new(1, -2, 0, 1)
    hi.Position = UDim2.fromOffset(1, 1)
    hi.BackgroundColor3 = c.light
    hi.BackgroundTransparency = 0.78
    hi.BorderSizePixel = 0
    hi.ZIndex = f.ZIndex + 1
    hi.Parent = f
    return f
end
local function label(parent, txt, size, col, opts)
    opts = opts or {}
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = tostring(txt)
    l.TextColor3 = col
    l.TextSize = size or 11
    l.Font = APP.FONT
    l.TextXAlignment = opts.xa or Enum.TextXAlignment.Left
    l.TextYAlignment = opts.ya or Enum.TextYAlignment.Center
    l.TextScaled = false
    l.TextWrapped = opts.wrap or false
    l.Size = opts.size or UDim2.fromOffset(200, 18)
    l.Position = opts.pos or UDim2.fromOffset(0, 0)
    l.AnchorPoint = opts.anchor or Vector2.new(0, 0)
    l.ZIndex = opts.z or 12
    l.Parent = parent
    l:SetAttribute("MenuText", true)
    if opts.sub then l:SetAttribute("MenuSub", true) end
    return l
end
local function divider(parent, y, w, z)
    local d = Instance.new("Frame")
    d.Size = UDim2.fromOffset(w or 400, 1)
    d.Position = UDim2.fromOffset(12, y)
    d.BackgroundColor3 = mc().line
    d.BackgroundTransparency = 0.6
    d.BorderSizePixel = 0
    d.ZIndex = z or 12
    d.Parent = parent
    return d
end
APP.corner, APP.stroke, APP.acrylic = corner, stroke, acrylic
APP.label, APP.divider = label, divider
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 03 段 / 共 17 段 —— ScreenGui·根节点·纯白灵动岛（顶部正中） <<<<<<<<<<
local CFG, mc, addConn = APP.CFG, APP.mc, APP.addConn
local corner, stroke, acrylic, label = APP.corner, APP.stroke, APP.acrylic, APP.label
local UIS, TS = APP.UIS, APP.TS

local Screen = Instance.new("ScreenGui")
Screen.Name = APP.UI_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 120
Screen.Parent = APP.hui
APP.Screen = Screen

local Root = Instance.new("Frame")
Root.Size = UDim2.fromScale(1, 1)
Root.BackgroundTransparency = 1
Root.BorderSizePixel = 0
Root.Active = false
Root.Parent = Screen
APP.Root = Root

local Dimmer = Instance.new("Frame")
Dimmer.Size = UDim2.fromScale(1, 1)
Dimmer.BackgroundColor3 = Color3.fromRGB(4, 8, 16)
Dimmer.BackgroundTransparency = 1
Dimmer.BorderSizePixel = 0
Dimmer.ZIndex = 5
Dimmer.Parent = Root
APP.Dimmer = Dimmer

local ToastLayer = Instance.new("Frame")
ToastLayer.Size = UDim2.fromScale(1, 1)
ToastLayer.BackgroundTransparency = 1
ToastLayer.BorderSizePixel = 0
ToastLayer.ZIndex = 400
ToastLayer.Active = false
ToastLayer.Parent = Root
APP.ToastLayer = ToastLayer

local Island = acrylic(Root, {
    size = UDim2.fromOffset(200, 36),
    pos = UDim2.new(0.5, 0, 0, CFG.islandTop),
    anchor = Vector2.new(0.5, 0),
    r = 18, z = 300, alpha = 0.38,
    bg = Color3.fromRGB(255, 255, 255),
})
Island.Name = "SONIC_Island"
APP.Island = Island
stroke(Island, Color3.fromRGB(255, 255, 255), 1, 0.55)

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(6, 6)
dot.Position = UDim2.fromOffset(12, 15)
dot.BackgroundColor3 = Color3.fromRGB(120, 170, 235)
dot.BorderSizePixel = 0
dot.ZIndex = 302
dot.Parent = Island
corner(dot, 999)
APP.islandDot = dot

local islandTitle = label(Island, "SONIC", 11, Color3.fromRGB(28, 36, 50), {
    pos = UDim2.fromOffset(26, 4), size = UDim2.fromOffset(70, 14), z = 302,
})
local islandSub = label(Island, "档1 纯视觉 · -- FPS · ESP 0", 8, Color3.fromRGB(110, 126, 148), {
    pos = UDim2.fromOffset(26, 19), size = UDim2.fromOffset(160, 12), z = 302, sub = true,
})
APP.islandTitle, APP.islandSub = islandTitle, islandSub

local IslandHit = Instance.new("TextButton")
IslandHit.Size = UDim2.fromScale(1, 1)
IslandHit.BackgroundTransparency = 1
IslandHit.Text = ""
IslandHit.AutoButtonColor = false
IslandHit.ZIndex = 303
IslandHit.Parent = Island
APP.IslandHit = IslandHit

local islandCenter = UDim2.new(0.5, 0, 0, CFG.islandTop)
local dragInput, dragStart, barStart, moved = nil, nil, nil, false
IslandHit.InputBegan:Connect(function(inp)
    local ut = inp.UserInputType
    if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then return end
    dragInput, dragStart, barStart, moved = inp, inp.Position, Island.Position, false
end)
addConn(UIS.InputChanged, function(inp)
    if inp ~= dragInput then return end
    local d = inp.Position - dragStart
    if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
    Island.Position = UDim2.new(barStart.X.Scale, barStart.X.Offset + d.X,
        barStart.Y.Scale, barStart.Y.Offset + d.Y)
end)
addConn(UIS.InputEnded, function(inp)
    if inp ~= dragInput then return end
    dragInput = nil
    APP.islandDragMoved = moved
    if moved then
        TS:Create(Island, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = islandCenter }):Play()
    end
end)
APP.islandCenter = islandCenter
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 04 段 / 共 17 段 —— Toast·启动打光·FPS 独立采样 <<<<<<<<<<
local CFG, addConn = APP.CFG, APP.addConn
local RS, TS = APP.RS, APP.TS
local acrylic, label = APP.acrylic, APP.label

function APP.toast(msg)
    pcall(function()
        local w = acrylic(APP.ToastLayer, {
            size = UDim2.fromOffset(240, 40),
            pos = UDim2.new(1, -14, 1, -14),
            anchor = Vector2.new(1, 1), r = 10, z = 401, alpha = 0.30,
            bg = Color3.fromRGB(255, 255, 255),
        })
        label(w, tostring(msg), 10, Color3.fromRGB(28, 36, 50), {
            pos = UDim2.fromOffset(10, 0), size = UDim2.fromOffset(200, 40), z = 402,
        })
        local x = Instance.new("TextButton")
        x.AnchorPoint = Vector2.new(1, 0.5)
        x.Position = UDim2.new(1, -6, 0.5, 0)
        x.Size = UDim2.fromOffset(20, 20)
        x.BackgroundTransparency = 1
        x.Text = "x"
        x.TextColor3 = Color3.fromRGB(110, 126, 148)
        x.TextSize = 13
        x.Font = APP.FONT
        x.AutoButtonColor = false
        x.ZIndex = 403
        x.Parent = w
        local dead = false
        local function kill()
            if dead then return end
            dead = true
            pcall(function() w:Destroy() end)
        end
        x.Activated:Connect(kill)
        task.delay(3.2, kill)
    end)
end

function APP.playIntro()
    task.spawn(function()
        pcall(function()
            local g = Instance.new("Frame")
            g.Size = UDim2.fromScale(1, 1)
            g.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            g.BackgroundTransparency = 1
            g.BorderSizePixel = 0
            g.ZIndex = 500
            g.Parent = APP.Root
            local bar = Instance.new("Frame")
            bar.AnchorPoint = Vector2.new(0.5, 0.5)
            bar.Position = UDim2.new(0.5, 0, 0.5, 0)
            bar.Size = UDim2.fromOffset(0, 2)
            bar.BackgroundColor3 = Color3.fromRGB(150, 185, 230)
            bar.BackgroundTransparency = 0.2
            bar.BorderSizePixel = 0
            bar.ZIndex = 501
            bar.Parent = g
            local t = label(g, "SONIC", 22, Color3.fromRGB(30, 40, 56), {
                pos = UDim2.new(0.5, 0, 0.5, 22), anchor = Vector2.new(0.5, 0.5),
                size = UDim2.fromOffset(160, 30), z = 501,
            })
            t.TextXAlignment = Enum.TextXAlignment.Center
            t.TextTransparency = 1
            TS:Create(bar, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Size = UDim2.fromOffset(220, 2) }):Play()
            TS:Create(t, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
            task.wait(0.62)
            TS:Create(bar, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            TS:Create(t, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
            task.wait(0.34)
            pcall(function() g:Destroy() end)
        end)
    end)
end

APP.fps = 60
do
    local acc, frames = 0, 0
    addConn(RS.Heartbeat, function(dt)
        acc = acc + (dt or 0)
        frames = frames + 1
        if acc >= 0.5 then
            APP.fps = math.floor(frames / acc + 0.5)
            acc, frames = 0, 0
            pcall(function()
                APP.islandSub.Text = CFG.showFps
                    and string.format("%s · %d FPS · ESP %d", APP.AIM_MODE_NAME[CFG.aimMode], APP.fps, APP.espCount or 0)
                    or string.format("%s · ESP %d", APP.AIM_MODE_NAME[CFG.aimMode], APP.espCount or 0)
            end)
        end
    end)
end
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 05 段 / 共 17 段 —— 抽屉：只留 2×2 四个格子 <<<<<<<<<<
local CFG, mc = APP.CFG, APP.mc
local acrylic, label = APP.acrylic, APP.label

local Drawer = Instance.new("Frame")
Drawer.AnchorPoint = Vector2.new(0, 0.5)
Drawer.Position = UDim2.new(0, -160, 0.5, 0)
Drawer.Size = UDim2.fromOffset(148, 148)
Drawer.BackgroundTransparency = 1
Drawer.BorderSizePixel = 0
Drawer.Visible = false
Drawer.ZIndex = 20
Drawer.Parent = APP.Root
APP.Drawer = Drawer

local CATS = {
    { key = "AIM",  name = "AIM",  sub = "自瞄",  r = 1, c = 1 },
    { key = "ESP",  name = "ESP",  sub = "透视",  r = 1, c = 2 },
    { key = "FUN",  name = "FUN",  sub = "娱乐",  r = 2, c = 1 },
    { key = "MISC", name = "MISC", sub = "杂类",  r = 2, c = 2 },
}
APP.CATS = CATS
local blocks = {}
for _, it in ipairs(CATS) do
    local b = acrylic(Drawer, {
        size = UDim2.fromOffset(68, 68),
        pos = UDim2.fromOffset((it.c - 1) * 74, (it.r - 1) * 74),
        r = 12, z = 22, alpha = 0.22,
    })
    b.Name = "Block_" .. it.key
    local nm = label(b, it.name, 11, mc().text, {
        pos = UDim2.fromOffset(8, 6), size = UDim2.fromOffset(56, 14), z = 23,
    })
    local sb = label(b, it.sub, 8, mc().sub, {
        pos = UDim2.fromOffset(8, 22), size = UDim2.fromOffset(56, 12), z = 23, sub = true,
    })
    local hit = Instance.new("TextButton")
    hit.Size = UDim2.fromScale(1, 1)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 24
    hit.Parent = b
    blocks[it.key] = { bg = b, hit = hit, name = nm, sub = sb }
end
APP.blocks = blocks
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 06 段 / 共 17 段 —— 玻璃压力板·横向面板·自动滚动高度 <<<<<<<<<<
local CFG, mc, addConn = APP.CFG, APP.mc, APP.addConn
local acrylic, label, divider = APP.acrylic, APP.label, APP.divider
local TS = APP.TS

local Panel = acrylic(APP.Root, {
    size = UDim2.fromOffset(CFG.panelW, CFG.panelH),
    pos = UDim2.new(0, 178, 0.5, 0),
    anchor = Vector2.new(0, 0.5), r = 14, z = 30, alpha = 0.18,
})
Panel.Name = "SONIC_Panel"
Panel.Visible = false
APP.Panel = Panel

local panelTitle = label(Panel, "AIM", 14, mc().text, {
    pos = UDim2.fromOffset(14, 10), size = UDim2.fromOffset(200, 20), z = 31,
})
local panelSub = label(Panel, "无拉扯自瞄", 9, mc().sub, {
    pos = UDim2.fromOffset(14, 30), size = UDim2.fromOffset(300, 14), z = 31, sub = true,
})
APP.panelTitle, APP.panelSub = panelTitle, panelSub
divider(Panel, 48, CFG.panelW - 28, 31)

local Rows = Instance.new("ScrollingFrame")
Rows.Position = UDim2.fromOffset(10, 54)
Rows.Size = UDim2.fromOffset(CFG.panelW - 20, CFG.panelH - 64)
Rows.BackgroundTransparency = 1
Rows.BorderSizePixel = 0
Rows.ScrollBarThickness = 3
Rows.ScrollBarImageColor3 = mc().line
Rows.CanvasSize = UDim2.fromOffset(0, 0)
Rows.ZIndex = 31
Rows.Parent = Panel
local RL = Instance.new("UIListLayout")
RL.Padding = UDim.new(0, 5)
RL.SortOrder = Enum.SortOrder.LayoutOrder
RL.Parent = Rows
APP.Rows, APP.RL = Rows, RL
addConn(RL:GetPropertyChangedSignal("AbsoluteContentSize"), function()
    Rows.CanvasSize = UDim2.fromOffset(0, RL.AbsoluteContentSize.Y + 12)
end)

local panelTargetX = 178
APP.openPanel = function()
    Panel.Visible = true
    Panel.Position = UDim2.new(0, panelTargetX + 26, 0.5, 0)
    pcall(function()
        TS:Create(Panel, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(0, panelTargetX, 0.5, 0) }):Play()
    end)
end
APP.closePanel = function()
    Panel.Visible = false
end
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 07 段 / 共 17 段 —— 控件工厂·行重建·滑块不丢轨道 <<<<<<<<<<
local CFG, mc, addConn = APP.CFG, APP.mc, APP.addConn
local acrylic, label, corner, stroke = APP.acrylic, APP.label, APP.corner, APP.stroke
local UIS = APP.UIS

local function clearRows()
    for _, c in ipairs(APP.Rows:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    APP.slider = nil
end
APP.clearRows = clearRows

local function section(txt, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -4, 0, 20)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.ZIndex = 32
    f.Parent = APP.Rows
    label(f, txt, 9, mc().sub, {
        pos = UDim2.fromOffset(6, 0), size = UDim2.fromOffset(300, 20), z = 32, sub = true,
    })
    return f
end

local function Row(cfg)
    APP.rowSeq = APP.rowSeq + 1
    local o = cfg.order or APP.rowSeq
    local r = acrylic(APP.Rows, {
        size = UDim2.new(1, -4, 0, 34), r = 8, z = 32, alpha = 0.10,
    })
    r.LayoutOrder = o
    local c = mc()
    label(r, cfg.title or "", 10, c.text, {
        pos = UDim2.fromOffset(10, 2), size = UDim2.new(1, -150, 0, 16), z = 33,
    })
    if cfg.desc then
        label(r, cfg.desc, 8, c.sub, {
            pos = UDim2.fromOffset(10, 18), size = UDim2.new(1, -150, 0, 12), z = 33, sub = true,
        })
    end
    local kind = cfg.kind or "info"

    if kind == "toggle" then
        local key = cfg.key
        local on = CFG[key] == true
        local tr = Instance.new("Frame")
        tr.AnchorPoint = Vector2.new(1, 0.5)
        tr.Position = UDim2.new(1, -10, 0.5, 0)
        tr.Size = UDim2.fromOffset(34, 18)
        tr.BackgroundColor3 = on and c.accent or c.line
        tr.BorderSizePixel = 0
        tr.ZIndex = 33
        tr.Parent = r
        corner(tr, 9)
        local kn = Instance.new("Frame")
        kn.Size = UDim2.fromOffset(12, 12)
        kn.Position = UDim2.fromOffset(on and 19 or 3, 3)
        kn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        kn.BorderSizePixel = 0
        kn.ZIndex = 34
        kn.Parent = tr
        corner(kn, 999)
        local hit = Instance.new("TextButton")
        hit.Size = UDim2.fromScale(1, 1)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 35
        hit.Parent = tr
        hit.Activated:Connect(function()
            CFG[key] = not CFG[key]
            tr.BackgroundColor3 = CFG[key] and c.accent or c.line
            kn.Position = UDim2.fromOffset(CFG[key] and 19 or 3, 3)
            if cfg.onChange then pcall(cfg.onChange, CFG[key]) end
        end)

    elseif kind == "slider" then
        local key, lo, hi = cfg.key, cfg.lo or 0, cfg.hi or 100
        local v = cfg.get and cfg.get() or (tonumber(CFG[key]) or lo)
        local num = label(r, cfg.fmt and cfg.fmt(v) or tostring(math.floor(v)), 10, c.accent, {
            pos = UDim2.new(1, -40, 0.5, -8), size = UDim2.fromOffset(34, 16), z = 33,
        })
        num.AnchorPoint = Vector2.new(1, 0.5)
        local trk = Instance.new("Frame")
        trk.AnchorPoint = Vector2.new(1, 0.5)
        trk.Position = UDim2.new(1, -50, 0.5, 0)
        trk.Size = UDim2.fromOffset(88, 5)
        trk.BackgroundColor3 = c.line
        trk.BorderSizePixel = 0
        trk.ZIndex = 33
        trk.Parent = r
        corner(trk, 3)
        local fl = Instance.new("Frame")
        fl.Size = UDim2.fromScale(math.clamp((v - lo) / math.max(1, hi - lo), 0.02, 1), 1)
        fl.BackgroundColor3 = c.accent
        fl.BorderSizePixel = 0
        fl.ZIndex = 34
        fl.Parent = trk
        corner(fl, 3)
        local hit = Instance.new("TextButton")
        hit.AnchorPoint = Vector2.new(1, 0.5)
        hit.Position = UDim2.new(1, -4, 0.5, 0)
        hit.Size = UDim2.fromOffset(100, 26)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 35
        hit.Parent = r
        local function set(rel)
            local n = math.floor(lo + math.clamp(rel, 0, 1) * (hi - lo) + 0.5)
            if cfg.set then cfg.set(n) else CFG[key] = n end
            num.Text = cfg.fmt and cfg.fmt(n) or tostring(n)
            fl.Size = UDim2.fromScale(math.clamp((n - lo) / math.max(1, hi - lo), 0.02, 1), 1)
            if cfg.onChange then pcall(cfg.onChange, n) end
        end
        hit.InputBegan:Connect(function(inp)
            local ut = inp.UserInputType
            if ut ~= Enum.UserInputType.Touch and ut ~= Enum.UserInputType.MouseButton1 then return end
            APP.slider = { trk = trk, set = set }
            set((inp.Position.X - trk.AbsolutePosition.X) / trk.AbsoluteSize.X)
        end)

    elseif kind == "stepper" then
        local key = cfg.key
        local vals = cfg.values or { "开", "关" }
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, -8, 0.5, 0)
        b.Size = UDim2.fromOffset(cfg.w or 116, 22)
        b.BackgroundColor3 = c.card
        b.BorderSizePixel = 0
        b.Text = tostring(cfg.label or vals[CFG[key] or 1])
        b.TextColor3 = c.accent
        b.TextSize = 9
        b.Font = APP.FONT
        b.AutoButtonColor = false
        b.ZIndex = 33
        b.Parent = r
        corner(b, 7)
        stroke(b, c.line, 1, 0.7)
        b.Activated:Connect(function()
            CFG[key] = (CFG[key] or 1) % #vals + 1
            b.Text = tostring(vals[CFG[key]])
            if cfg.onChange then pcall(cfg.onChange, CFG[key]) end
        end)

    elseif kind == "button" then
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, -8, 0.5, 0)
        b.Size = UDim2.fromOffset(cfg.w or 92, 22)
        b.BackgroundColor3 = c.accent
        b.BorderSizePixel = 0
        b.Text = tostring(cfg.label or "RUN")
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextSize = 9
        b.Font = APP.FONT
        b.AutoButtonColor = false
        b.ZIndex = 33
        b.Parent = r
        corner(b, 7)
        b.Activated:Connect(function()
            if cfg.onClick then pcall(cfg.onClick) end
        end)

    else
        local v = label(r, tostring(cfg.value or ""), 9, c.sub, {
            pos = UDim2.new(1, -10, 0.5, -8), anchor = Vector2.new(1, 0.5),
            size = UDim2.fromOffset(130, 16), z = 33, sub = true,
        })
        v.TextXAlignment = Enum.TextXAlignment.Right
    end
    return r
end
APP.Row, APP.section = Row, section

addConn(UIS.InputChanged, function(inp)
    if not APP.slider then return end
    local x = nil
    if inp.UserInputType == Enum.UserInputType.Touch then
        x = inp.Position.X
    elseif inp.UserInputType == Enum.UserInputType.MouseMovement then
        x = UIS:GetMouseLocation().X
    end
    if not x then return end
    local t = APP.slider.trk
    if not t or not t.Parent then return end
    APP.slider.set((x - t.AbsolutePosition.X) / t.AbsoluteSize.X)
end)
addConn(UIS.InputEnded, function(inp)
    if not APP.slider then return end
    if inp.UserInputType == Enum.UserInputType.Touch
        or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        APP.slider = nil
    end
end)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 08 段 / 共 17 段 —— AIM 页：分组排版·参数全可调 <<<<<<<<<<
local CFG = APP.CFG

local function F2(n) return string.format("%.2f", n / 100) end
local function G100(k) return function() return CFG[k] * 100 end end
local function S100(k) return function(n) CFG[k] = n / 100 end end

local function aimPage()
    local L = {}
    L[#L+1] = { kind="section", title="总开关与档位", order=1 }
    L[#L+1] = { kind="toggle", key="aimOn", title="启用自瞄", desc="总开关 · 默认关", order=2 }
    L[#L+1] = { kind="stepper", key="aimMode", title="自瞄档位", desc="档1 不碰相机 · 档3 需按住 RightAlt",
        values=APP.AIM_MODE_NAME, label=APP.AIM_MODE_NAME[CFG.aimMode], order=3 }
    L[#L+1] = { kind="toggle", key="crossOn", title="中心准星", desc="不碰相机", order=4 }
    L[#L+1] = { kind="toggle", key="crossHit", title="锁定命中反馈", desc="仅颜色变化", order=5 }

    L[#L+1] = { kind="section", title="锁定节奏（不拉扯）", order=10 }
    L[#L+1] = { kind="slider", key="FOVRadius", title="FOV 半径", desc="像素 · 环稳定化已开", lo=50, hi=300, order=11 }
    L[#L+1] = { kind="slider", key="aimSpeed", title="平滑系数", desc="非线性 8(1-s)3+0.6", lo=1, hi=100,
        get=G100("aimSpeed"), set=S100("aimSpeed"), fmt=F2, order=12 }
    L[#L+1] = { kind="slider", key="maxDegPerSec", title="最大转角/秒", desc="防止甩飞", lo=60, hi=900, order=13 }
    L[#L+1] = { kind="slider", key="deadZone", title="死区像素", desc="准星附近不修正", lo=0, hi=30, order=14 }
    L[#L+1] = { kind="slider", key="pitchLimit", title="俯仰上限", desc="度 · 防过顶翻转", lo=60, hi=89, order=15 }
    L[#L+1] = { kind="slider", key="ringSpin", title="环旋转速度", desc="度/秒 · 匀速不抖", lo=0, hi=90, order=16 }
    L[#L+1] = { kind="toggle", key="ringStable", title="环坐标稳定化", desc="只在参数变化时重算", order=17 }
    L[#L+1] = { kind="toggle", key="ringHot", title="锁定时环变粗", desc="颜色渐变，不加粒子", order=18 }

    L[#L+1] = { kind="section", title="换人与弹道补偿", order=20 }
    L[#L+1] = { kind="slider", key="stickiness", title="目标粘性", desc="换人需领先分", lo=1, hi=100,
        get=G100("stickiness"), set=S100("stickiness"), fmt=F2, order=21 }
    L[#L+1] = { kind="slider", key="minLockTime", title="最短锁定期", desc="秒", lo=0, hi=80,
        get=G100("minLockTime"), set=S100("minLockTime"), fmt=F2, order=22 }
    L[#L+1] = { kind="slider", key="switchCd", title="切目标冷却", desc="秒", lo=0, hi=60,
        get=G100("switchCd"), set=S100("switchCd"), fmt=F2, order=23 }
    L[#L+1] = { kind="slider", key="enterScale", title="进圈迟滞", desc="默认 0.96", lo=70, hi=100,
        get=G100("enterScale"), set=S100("enterScale"), fmt=F2, order=24 }
    L[#L+1] = { kind="slider", key="exitScale", title="出圈迟滞", desc="默认 1.06", lo=100, hi=140,
        get=G100("exitScale"), set=S100("exitScale"), fmt=F2, order=25 }
    L[#L+1] = { kind="toggle", key="predict", title="速度提前量", desc="读 AssemblyLinearVelocity", order=26 }
    L[#L+1] = { kind="slider", key="bulletSpeed", title="弹速", desc="提前量估算", lo=80, hi=900, order=27 }
    L[#L+1] = { kind="slider", key="predictScale", title="提前量倍率", desc="默认 1.00", lo=0, hi=200,
        get=G100("predictScale"), set=S100("predictScale"), fmt=F2, order=28 }
    L[#L+1] = { kind="stepper", key="partMode", title="锁定部位", desc="判空后取值",
        values=APP.PART_NAME, label=APP.PART_NAME[CFG.partMode], order=29 }

    L[#L+1] = { kind="section", title="判定过滤（10 种）", order=30 }
    L[#L+1] = { kind="stepper", key="strategy", title="选目标策略", desc="8 种评分",
        values=APP.STRAT_NAME, label=APP.STRAT_NAME[CFG.strategy], order=31 }
    L[#L+1] = { kind="toggle", key="teamCheck", title="排除同队", desc="Team + Neutral", order=32 }
    L[#L+1] = { kind="toggle", key="friendCheck", title="排除好友", desc="IsFriendsWith", order=33 }
    L[#L+1] = { kind="toggle", key="deadCheck", title="排除死亡", desc="Humanoid.Health<=0", order=34 }
    L[#L+1] = { kind="toggle", key="visibleOnly", title="仅可见目标", desc="Raycast 不穿墙", order=35 }
    L[#L+1] = { kind="toggle", key="npcOn", title="包含 NPC", desc="workspace Model 兜底", order=36 }
    L[#L+1] = { kind="slider", key="maxDist", title="最大距离", desc="studs", lo=50, hi=1200, order=37 }
    L[#L+1] = { kind="slider", key="minDist", title="最小距离", desc="studs", lo=0, hi=200, order=38 }
    L[#L+1] = { kind="slider", key="fovCone", title="视野锥角度", desc="180 为不限", lo=30, hi=180, order=39 }
    L[#L+1] = { kind="slider", key="speedMin", title="最低速度阈值", desc="低于不锁", lo=0, hi=60, order=40 }
    L[#L+1] = { kind="slider", key="hpMin", title="最低血量", desc="低于不锁", lo=0, hi=200, order=41 }
    L[#L+1] = { kind="slider", key="hpMax", title="最高血量", desc="高于不锁", lo=100, hi=1000, order=42 }

    L[#L+1] = { kind="section", title="预设与工具", order=50 }
    L[#L+1] = { kind="button", label="柔和", w=64, order=51, onClick=function()
        CFG.aimSpeed=0.35; CFG.maxDegPerSec=180; CFG.deadZone=12; CFG.FOVRadius=160; APP.renderCategory("AIM") end }
    L[#L+1] = { kind="button", label="硬锁", w=64, order=52, onClick=function()
        CFG.aimSpeed=0.95; CFG.maxDegPerSec=720; CFG.deadZone=2; CFG.FOVRadius=90; APP.renderCategory("AIM") end }
    L[#L+1] = { kind="button", label="均衡", w=64, order=53, onClick=function()
        CFG.aimSpeed=0.80; CFG.maxDegPerSec=420; CFG.deadZone=6; CFG.FOVRadius=130; APP.renderCategory("AIM") end }
    L[#L+1] = { kind="button", label="大圈", w=64, order=54, onClick=function()
        CFG.FOVRadius=220; APP.renderCategory("AIM") end }
    L[#L+1] = { kind="button", label="小圈", w=64, order=55, onClick=function()
        CFG.FOVRadius=70; APP.renderCategory("AIM") end }
    L[#L+1] = { kind="button", label="复制配置", w=92, order=56, onClick=function() APP.copyConfig() end }
    L[#L+1] = { kind="button", label="判定报告", w=92, order=57, onClick=function() APP.toast(APP.targetReport()) end }
    L[#L+1] = { kind="info", title="当前后端", desc="Drawing / GUI 自动", value=APP.backend, order=58 }
    return L
end
APP.pageAIM = aimPage
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 09 段 / 共 17 段 —— ESP 页：分层开关·判空优先 <<<<<<<<<<
local CFG = APP.CFG

local function espPage()
    local L = {}
    L[#L+1] = { kind="section", title="总开关与显示层", order=1 }
    L[#L+1] = { kind="toggle", key="espOn", title="启用 ESP", desc="总开关", order=2 }
    L[#L+1] = { kind="toggle", key="espBox", title="目标方框", desc="先判空再画", order=3 }
    L[#L+1] = { kind="toggle", key="espHealth", title="血条", desc="Humanoid 不存在即跳过", order=4 }
    L[#L+1] = { kind="toggle", key="espHpNum", title="血量数字", desc="独立开关", order=5 }
    L[#L+1] = { kind="toggle", key="espName", title="名字", desc="玩家名 / NPC 名", order=6 }
    L[#L+1] = { kind="toggle", key="espDist", title="距离", desc="studs", order=7 }
    L[#L+1] = { kind="toggle", key="espWeapon", title="手持工具", desc="Character 子项判空", order=8 }
    L[#L+1] = { kind="toggle", key="espSpeed", title="速度向量", desc="AssemblyLinearVelocity", order=9 }
    L[#L+1] = { kind="toggle", key="espSkel", title="骨骼连线", desc="Head/HRP/四肢判空", order=10 }
    L[#L+1] = { kind="toggle", key="espTrail", title="轨迹预测点", desc="8 点平滑", order=11 }
    L[#L+1] = { kind="toggle", key="espHead", title="头部标记", desc="小圆点", order=12 }
    L[#L+1] = { kind="toggle", key="espOffline", title="死亡/离线标记", desc="灰色显示", order=13 }
    L[#L+1] = { kind="toggle", key="espLine", title="屏幕连线", desc="中心到目标", order=14 }
    L[#L+1] = { kind="toggle", key="espTeamColor", title="队伍配色", desc="仅蓝图不霓虹", order=15 }

    L[#L+1] = { kind="section", title="过滤与性能", order=20 }
    L[#L+1] = { kind="slider", key="espMax", title="最大显示数", desc="超出按距离截断", lo=4, hi=60, order=21 }
    L[#L+1] = { kind="slider", key="espDistLim", title="距离上限", desc="studs", lo=100, hi=2000, order=22 }
    L[#L+1] = { kind="slider", key="espTick", title="刷新间隔", desc="秒", lo=4, hi=30,
        get=function() return CFG.espTick * 100 end,
        set=function(n) CFG.espTick = n / 100 end,
        fmt=function(n) return string.format("%.2f", n / 100) end, order=23 }

    L[#L+1] = { kind="section", title="预设与工具", order=30 }
    L[#L+1] = { kind="button", label="全开", w=64, order=31, onClick=function()
        for _, k in ipairs({"espBox","espHealth","espHpNum","espName","espDist","espWeapon",
            "espSpeed","espSkel","espTrail","espHead","espOffline","espLine"}) do CFG[k]=true end
        APP.renderCategory("ESP") end }
    L[#L+1] = { kind="button", label="极简", w=64, order=32, onClick=function()
        for _, k in ipairs({"espHpNum","espWeapon","espSpeed","espSkel","espTrail",
            "espHead","espOffline","espLine"}) do CFG[k]=false end
        CFG.espBox=true; CFG.espName=true; CFG.espDist=true
        APP.renderCategory("ESP") end }
    L[#L+1] = { kind="button", label="性能", w=64, order=33, onClick=function()
        for _, k in ipairs({"espHpNum","espWeapon","espSpeed","espSkel","espTrail",
            "espHead","espLine"}) do CFG[k]=false end
        CFG.espMax=12; CFG.espTick=0.20
        APP.renderCategory("ESP") end }
    L[#L+1] = { kind="button", label="清空 ESP", w=92, order=34, onClick=function()
        APP.clearESP(); APP.toast("ESP 已清空") end }
    L[#L+1] = { kind="button", label="切换后端", w=92, order=35, onClick=function()
        APP.forceBackend(); APP.toast("后端: " .. tostring(APP.backend)) end }
    L[#L+1] = { kind="info", title="实例池", desc="复用不重建", value=tostring(#APP.pool) .. " 项", order=36 }
    return L
end
APP.pageESP = espPage
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 10 段 / 共 17 段 —— FUN 娱乐页 + MISC 杂类页 <<<<<<<<<<
local CFG = APP.CFG
local FUN_NAME = {
    "彩带爆发", "丢个方块", "气泡文字", "地面光圈", "环绕方块",
    "本地飘雪", "爱心上升", "星光散落", "倒计时牌", "彩虹步伐",
    "旋转光环", "弹跳球", "头顶标记", "一圈小灯", "轨迹拖尾",
    "脉冲圆环", "纸屑雨", "随机礼花",
}
APP.FUN_NAME = FUN_NAME

local function funPage()
    local L = {}
    L[#L+1] = { kind="section", title="本地娱乐 · 18 项（不碰游戏状态）", order=1 }
    L[#L+1] = { kind="toggle", key="fxOn", title="娱乐总开关", desc="全为本地 Part 自动回收", order=2 }
    for i = 1, 18 do
        L[#L+1] = { kind="button", label=FUN_NAME[i], w=116, order=10 + i,
            title=FUN_NAME[i], desc="本地生成 · 自动销毁",
            onClick=function() APP.runFun(i) end }
    end
    L[#L+1] = { kind="button", label="全部来一遍", w=116, order=40, onClick=function()
        for i = 1, 6 do APP.runFun(i) end end }
    L[#L+1] = { kind="button", label="清空娱乐物", w=116, order=41, onClick=function()
        APP.clearFX(); APP.toast("娱乐物已清空") end }
    return L
end
APP.pageFUN = funPage

local function miscPage()
    local L = {}
    L[#L+1] = { kind="section", title="外观 · 只换菜单打光", order=1 }
    L[#L+1] = { kind="stepper", key="menuTint", title="菜单配色", desc="1 纯白 / 2 石墨冷蓝打光",
        values={"纯白", "石墨冷蓝"}, label=CFG.menuTint == 1 and "纯白" or "石墨冷蓝",
        onChange=function(v) APP.applyMenuTint(v); APP.renderCategory(APP.currentCat) end, order=2 }
    L[#L+1] = { kind="slider", key="glassAlpha", title="亚克力通透度", desc="×100", lo=30, hi=95,
        get=function() return CFG.glassAlpha * 100 end,
        set=function(n) CFG.glassAlpha = n / 100 end,
        fmt=function(n) return string.format("%.2f", n / 100) end, order=3 }
    L[#L+1] = { kind="slider", key="panelW", title="面板宽度", desc="px", lo=360, hi=560,
        onChange=function(n) APP.resizePanel(n, CFG.panelH) end, order=4 }
    L[#L+1] = { kind="slider", key="panelH", title="面板高度", desc="px", lo=240, hi=460,
        onChange=function(n) APP.resizePanel(CFG.panelW, n) end, order=5 }
    L[#L+1] = { kind="slider", key="islandTop", title="灵动岛高度", desc="px · 8 为最顶", lo=8, hi=80,
        onChange=function(n) APP.setIslandTop(n) end, order=6 }
    L[#L+1] = { kind="toggle", key="islandOn", title="显示灵动岛", desc="关掉只留按键", order=7 }
    L[#L+1] = { kind="toggle", key="showFps", title="灵动岛显示帧率", desc="每 0.5 秒采样", order=8 }

    L[#L+1] = { kind="section", title="菜单特效（破例保留，默认全关）", order=20 }
    L[#L+1] = { kind="toggle", key="dimOn", title="背景压暗", desc="打开菜单时", order=21 }
    L[#L+1] = { kind="toggle", key="scanline", title="细扫描线", desc="仅菜单层", order=22 }
    L[#L+1] = { kind="toggle", key="borderBreath", title="边框呼吸打光", desc="极慢明暗", order=23 }
    L[#L+1] = { kind="toggle", key="hueLight", title="冷光偏移", desc="只改边光亮度", order=24 }

    L[#L+1] = { kind="section", title="信息与工具", order=30 }
    L[#L+1] = { kind="button", label="复制 JobId", w=104, order=31, onClick=function()
        APP.copyText(tostring(game.JobId), "JobId") end }
    L[#L+1] = { kind="button", label="复制 PlaceId", w=104, order=32, onClick=function()
        APP.copyText(tostring(game.PlaceId), "PlaceId") end }
    L[#L+1] = { kind="button", label="看坐标", w=104, order=33, onClick=function()
        APP.toast(APP.coordText()) end }
    L[#L+1] = { kind="button", label="FPS / Ping", w=104, order=34, onClick=function()
        APP.toast(APP.perfText()) end }
    L[#L+1] = { kind="button", label="环境自检", w=104, order=35, onClick=function()
        APP.toast(APP.selfCheck()) end }
    L[#L+1] = { kind="button", label="重绘菜单", w=104, order=36, onClick=function()
        if APP.currentCat then APP.renderCategory(APP.currentCat) end end }
    L[#L+1] = { kind="info", title="渲染后端", desc="Drawing / GUI", value=APP.backend, order=37 }
    L[#L+1] = { kind="info", title="容器", desc="hui 名称", value=tostring(APP.hui.Name), order=38 }
    L[#L+1] = { kind="button", label="卸载 SONIC", w=104, order=39, onClick=function()
        APP.Unload() end }
    return L
end
APP.pageMISC = miscPage
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 11 段 / 共 17 段 —— 目标判定与扫描：10 种过滤 + 8 种策略 <<<<<<<<<<
local CFG = APP.CFG
local P, CAM, LP = APP.P, APP.CAM, APP.LP

APP.targets = {}
APP.best = nil
APP.report = "暂无目标"
APP.lockTarget = nil
APP.lockSince = 0
APP.lastSwitch = -99
APP.partPick = 1

local function modelOf(o)
    if not o then return nil end
    if o:IsA("Model") then return o end
    local m = o.Parent
    while m and not m:IsA("Model") do m = m.Parent end
    return m
end

local function isVisible(root, model)
    if not CFG.visibleOnly then return true end
    local ok = true
    pcall(function()
        local ch = LP.Character
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastParamsFilterType.Exclude
        params.FilterDescendantsInstances = { ch }
        local origin = CAM.CFrame.Position
        local dir = root.Position - origin
        if dir.Magnitude < 0.1 then return end
        local hit = workspace:Raycast(origin, dir, params)
        if hit and hit.Instance then
            local hm = modelOf(hit.Instance)
            if hm and hm ~= model then ok = false end
        end
    end)
    return ok
end

local function collect()
    local out = {}
    local vp = CAM.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local myChar = LP.Character
    local myTeam = LP.Team

    local function push(model, isPlayer, playerObj)
        if not model or model == myChar then return end
        local hum = nil
        pcall(function() hum = model:FindFirstChildOfClass("Humanoid") end)
        local root = nil
        pcall(function() root = model:FindFirstChild("HumanoidRootPart") end)
        if not root then return end
        if isPlayer and playerObj then
            if CFG.teamCheck and playerObj.Team and myTeam
                and playerObj.Team == myTeam and not playerObj.Neutral then return end
            if CFG.friendCheck then
                local fri = false
                pcall(function() fri = LP:IsFriendsWith(playerObj.UserId) end)
                if fri then return end
            end
        end
        local hp = hum and hum.Health or 100
        if CFG.deadCheck and hp <= 0 then return end
        if hp < CFG.hpMin or hp > CFG.hpMax then return end
        local sp, on = CAM:WorldToViewportPoint(root.Position)
        if not on or sp.Z <= 0 then return end
        local dist = (root.Position - CAM.CFrame.Position).Magnitude
        if dist > CFG.maxDist or dist < CFG.minDist then return end
        local dx, dy = sp.X - cx, sp.Y - cy
        local sd = math.sqrt(dx * dx + dy * dy)
        if CFG.fovCone < 180 then
            local lv = CAM.CFrame.LookVector
            local to = (root.Position - CAM.CFrame.Position).Unit
            local cos = math.clamp(lv:Dot(to), -1, 1)
            if math.deg(math.acos(cos)) * 2 > CFG.fovCone then return end
        end
        local vel = Vector3.new(0, 0, 0)
        pcall(function() vel = root.AssemblyLinearVelocity end)
        if vel.Magnitude < CFG.speedMin then return end
        if not isVisible(root, model) then return end
        local name = isPlayer and playerObj.Name or (model.Name or "NPC")
        table.insert(out, {
            model = model, root = root, hum = hum, name = name,
            isPlayer = isPlayer, player = playerObj, hp = hp,
            dist = dist, sd = sd, sp = Vector2.new(sp.X, sp.Y), vel = vel,
        })
    end

    for _, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP and pl.Character then push(pl.Character, true, pl) end
    end
    if CFG.npcOn then
        pcall(function()
            for _, o in ipairs(workspace:GetChildren()) do
                if o:IsA("Model") and not P:GetPlayerFromCharacter(o) then
                    push(o, false, nil)
                end
            end
        end)
    end
    return out
end

local function score(t, now)
    local s = CFG.strategy
    if s == 1 then return t.dist
    elseif s == 2 then return t.sd
    elseif s == 3 then return t.hp
    elseif s == 4 then return -(t.hp / math.max(1, t.dist)) * 100 - t.vel.Magnitude * 0.3
    elseif s == 5 then
        if APP.lockTarget and APP.lockTarget.root == t.root then return -1000 end
        return t.sd
    elseif s == 6 then return -t.vel.Magnitude
    elseif s == 7 then return t.sd + t.dist * 0.05
    else return math.random(1, 1000) end
end

function APP.scanTargets()
    local list = collect()
    APP.targets = list
    local now = os.clock()
    local r = CFG.FOVRadius
    local cur = APP.lockTarget
    local curOut = true
    if cur and cur.root and cur.root.Parent then
        curOut = cur.sd > r * CFG.exitScale
    end
    local best, bestS = nil, math.huge
    for _, t in ipairs(list) do
        local inR = t.sd <= r * (cur and t.root == cur.root and CFG.exitScale or CFG.enterScale)
        if inR then
            local sc = score(t, now)
            if cur and t.root == cur.root then sc = sc - CFG.stickiness * r end
            if sc < bestS then bestS, best = sc, t end
        end
    end
    if best then
        local canSwitch = (now - APP.lastSwitch) >= CFG.switchCd
            and (now - APP.lockSince) >= CFG.minLockTime
        if (not cur) or (best.root ~= cur.root and canSwitch) or curOut then
            APP.lockTarget = best
            APP.lockSince = now
            APP.lastSwitch = now
            APP.partPick = math.random(1, 3)
        end
        APP.best = APP.lockTarget
    else
        APP.best = nil
        APP.lockTarget = nil
    end
    local b = APP.best
    if b then
        APP.report = string.format("%s | %.0fm | HP %.0f | 屏距 %.0f | %s | %s",
            tostring(b.name), b.dist, b.hp, b.sd,
            b.isPlayer and "玩家" or "NPC", APP.STRAT_NAME[CFG.strategy])
    else
        APP.report = "圈内无有效目标 · 候选 " .. tostring(#list)
    end
end
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 12 段 / 共 17 段 —— 自瞄核心：无拉扯 + FOV 环稳定化 <<<<<<<<<<
local CFG = APP.CFG
local CAM, UIS, RS = APP.CAM, APP.UIS, APP.RS
local Root = APP.Root
local corner, stroke = APP.corner, APP.stroke

local Ring = Instance.new("Frame")
Ring.AnchorPoint = Vector2.new(0.5, 0.5)
Ring.Size = UDim2.fromOffset(CFG.FOVRadius * 2, CFG.FOVRadius * 2)
Ring.BackgroundTransparency = 1
Ring.BorderSizePixel = 0
Ring.Visible = false
Ring.ZIndex = 60
Ring.Parent = Root
corner(Ring, 999)
local RingStroke = stroke(Ring, Color3.fromRGB(180, 205, 240), 1.6, 0.25)
APP.Ring, APP.RingStroke = Ring, RingStroke

local ticks = {}
for i = 1, 4 do
    local t = Instance.new("Frame")
    t.AnchorPoint = Vector2.new(0.5, 0.5)
    t.Size = UDim2.fromOffset(4, 4)
    t.BackgroundColor3 = Color3.fromRGB(150, 185, 230)
    t.BackgroundTransparency = 0.35
    t.BorderSizePixel = 0
    t.Visible = false
    t.ZIndex = 61
    t.Parent = Root
    corner(t, 2)
    ticks[i] = t
end
APP.ticks = ticks

local Mark = Instance.new("Frame")
Mark.AnchorPoint = Vector2.new(0.5, 0.5)
Mark.Size = UDim2.fromOffset(9, 9)
Mark.BackgroundTransparency = 1
Mark.BorderSizePixel = 0
Mark.Visible = false
Mark.ZIndex = 62
Mark.Parent = Root
corner(Mark, 999)
stroke(Mark, Color3.fromRGB(226, 214, 186), 1.4, 0.10)
APP.Mark = Mark

local CrossH = Instance.new("Frame")
CrossH.AnchorPoint = Vector2.new(0.5, 0.5)
CrossH.Size = UDim2.fromOffset(10, 1)
CrossH.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CrossH.BackgroundTransparency = 0.35
CrossH.BorderSizePixel = 0
CrossH.ZIndex = 63
CrossH.Parent = Root
local CrossV = Instance.new("Frame")
CrossV.AnchorPoint = Vector2.new(0.5, 0.5)
CrossV.Size = UDim2.fromOffset(1, 10)
CrossV.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CrossV.BackgroundTransparency = 0.35
CrossV.BorderSizePixel = 0
CrossV.ZIndex = 63
CrossV.Parent = Root
APP.CrossH, APP.CrossV = CrossH, CrossV

APP.ringSpinClock = 0
APP.markSmooth = nil
APP.lastRingR, APP.lastRingVP = -1, nil
APP.ringThick = 1.6

local function aimPart(t)
    if not t or not t.model then return nil end
    local m = CFG.partMode
    if m == 3 then m = APP.partPick end
    local p = nil
    pcall(function()
        if m == 1 then
            p = t.model:FindFirstChild("Head")
        else
            p = t.model:FindFirstChild("UpperTorso")
                or t.model:FindFirstChild("Torso")
        end
        if not p then p = t.model:FindFirstChild("HumanoidRootPart") end
    end)
    return p
end

local function aimPosOf(t)
    local p = aimPart(t)
    if not p then return nil end
    local pos = p.Position
    if CFG.predict and t.root then
        pcall(function()
            local v = t.root.AssemblyLinearVelocity
            local tt = t.dist / math.max(1, CFG.bulletSpeed)
            pos = pos + v * tt * CFG.predictScale
        end)
    end
    return pos
end

function APP.aimStep(dt)
    dt = dt or 1 / 60
    local show = CFG.aimOn
    Ring.Visible = show
    for i = 1, 4 do ticks[i].Visible = show end
    CrossH.Visible = show and CFG.crossOn
    CrossV.Visible = show and CFG.crossOn
    Mark.Visible = show and APP.best ~= nil
    if not show then return end

    local vp = CAM.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local r = CFG.FOVRadius

    -- 环几何稳定化：只在半径或分辨率变化时写 Position / Size
    if CFG.ringStable then
        if APP.lastRingR ~= r or APP.lastRingVP ~= vp then
            APP.lastRingR, APP.lastRingVP = r, vp
            Ring.Position = UDim2.fromOffset(cx, cy)
            Ring.Size = UDim2.fromOffset(r * 2, r * 2)
        end
    else
        Ring.Position = UDim2.fromOffset(cx, cy)
        Ring.Size = UDim2.fromOffset(r * 2, r * 2)
    end
    CrossH.Position = UDim2.fromOffset(cx, cy)
    CrossV.Position = UDim2.fromOffset(cx, cy)

    -- 锁定反馈：只改粗细和颜色，用渐变不硬切
    local want = (APP.best ~= nil and CFG.ringHot) and 2.5 or 1.6
    APP.ringThick = APP.ringThick + (want - APP.ringThick) * math.min(1, dt * 9)
    RingStroke.Thickness = APP.ringThick
    local hot = APP.best ~= nil and CFG.crossHit
    RingStroke.Color = hot and Color3.fromRGB(226, 214, 186) or Color3.fromRGB(180, 205, 240)
    CrossH.BackgroundTransparency = hot and 0.15 or 0.35
    CrossV.BackgroundTransparency = hot and 0.15 or 0.35

    -- 旋转：独立匀速时钟，不跟目标抖
    APP.ringSpinClock = (APP.ringSpinClock + CFG.ringSpin * dt) % 360
    local a0 = math.rad(APP.ringSpinClock)
    for i = 1, 4 do
        local a = a0 + (i - 1) * math.pi / 2
        ticks[i].Position = UDim2.fromOffset(cx + math.cos(a) * (r + 5), cy + math.sin(a) * (r + 5))
    end

    local b = APP.best
    if not b then return end
    local pos = aimPosOf(b)
    if not pos then return end
    local sp, on = CAM:WorldToViewportPoint(pos)
    if not on or sp.Z <= 0 then return end
    local raw = Vector2.new(sp.X, sp.Y)
    if not APP.markSmooth then APP.markSmooth = raw end
    local k = 1 - math.exp(-14 * dt)
    APP.markSmooth = APP.markSmooth + (raw - APP.markSmooth) * k
    Mark.Position = UDim2.fromOffset(APP.markSmooth.X, APP.markSmooth.Y)

    -- 档 2：只移准星图标，不碰相机
    if CFG.aimMode == 2 then
        local mx = APP.markSmooth.X
        local my = APP.markSmooth.Y
        CrossH.Position = UDim2.fromOffset(mx, my)
        CrossV.Position = UDim2.fromOffset(mx, my)
        return
    end
    -- 档 1：纯视觉，到此为止
    if CFG.aimMode ~= 3 then return end

    local held = false
    pcall(function() held = UIS:IsKeyDown(CFG.aimKey) end)
    if not held then return end
    local sdx = APP.markSmooth.X - cx
    local sdy = APP.markSmooth.Y - cy
    if math.sqrt(sdx * sdx + sdy * sdy) <= CFG.deadZone then return end

    -- 唯一一处相机写入：帧率无关 + 最大转角 + 俯仰钳制
    local Camera = CAM
    pcall(function()
        local cur = Camera.CFrame
        local curLV = cur.LookVector
        local desLV = (pos - cur.Position).Unit
        local dot = math.clamp(curLV:Dot(desLV), -1, 1)
        local ang = math.acos(dot)
        local speed = 8 * math.pow(1 - CFG.aimSpeed, 3) + 0.6
        local alpha = 1 - math.exp(-speed * dt)
        local maxAng = math.rad(CFG.maxDegPerSec) * dt
        local kk = 1
        if ang > 0.0001 then kk = math.min(1, maxAng / ang) * alpha end
        local nv = (curLV + (desLV - curLV) * math.clamp(kk, 0, 1)).Unit
        local pitch = math.deg(math.asin(math.clamp(nv.Y, -1, 1)))
        if math.abs(pitch) > CFG.pitchLimit then
            local sign = pitch > 0 and 1 or -1
            local lim = math.sin(math.rad(CFG.pitchLimit)) * sign
            nv = Vector3.new(nv.X, lim, nv.Z).Unit
        end
        Camera.CFrame = CFrame.lookAt(cur.Position, cur.Position + nv)
    end)
end
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 13 段 / 共 17 段 —— ESP 运行时：先判空 + 实例池 + 双后端 <<<<<<<<<<
local CFG = APP.CFG
local CAM, LP = APP.CAM, APP.LP
local Root = APP.Root
local corner = APP.corner

APP.espCount = 0
local ESPRoot = Instance.new("Frame")
ESPRoot.Size = UDim2.fromScale(1, 1)
ESPRoot.BackgroundTransparency = 1
ESPRoot.BorderSizePixel = 0
ESPRoot.ZIndex = 70
ESPRoot.Parent = Root
APP.ESPRoot = ESPRoot

local function makeBox()
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Visible = false
    f.ZIndex = 71
    f.Parent = ESPRoot
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = Color3.fromRGB(150, 185, 230)
    s.Thickness = 1
    s.Transparency = 0.2
    s.Parent = f
    local hpbg = Instance.new("Frame")
    hpbg.BackgroundColor3 = Color3.fromRGB(40, 52, 70)
    hpbg.BackgroundTransparency = 0.4
    hpbg.BorderSizePixel = 0
    hpbg.Visible = false
    hpbg.ZIndex = 72
    hpbg.Parent = f
    local hp = Instance.new("Frame")
    hp.BackgroundColor3 = Color3.fromRGB(110, 210, 150)
    hp.BorderSizePixel = 0
    hp.ZIndex = 73
    hp.Parent = hpbg
    local txt = Instance.new("TextLabel")
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(236, 242, 252)
    txt.TextSize = 9
    txt.Font = APP.FONT
    txt.TextXAlignment = Enum.TextXAlignment.Center
    txt.TextScaled = false
    txt.Visible = false
    txt.ZIndex = 74
    txt.Parent = f
    local dot = Instance.new("Frame")
    dot.BackgroundColor3 = Color3.fromRGB(226, 214, 186)
    dot.BorderSizePixel = 0
    dot.Visible = false
    dot.ZIndex = 73
    dot.Parent = ESPRoot
    corner(dot, 999)
    return { box = f, stroke = s, hpbg = hpbg, hp = hp, txt = txt, dot = dot }
end

local function getBox(i)
    if not APP.pool[i] then APP.pool[i] = makeBox() end
    return APP.pool[i]
end

function APP.clearESP()
    for _, e in ipairs(APP.pool) do
        pcall(function()
            e.box.Visible = false; e.hpbg.Visible = false
            e.txt.Visible = false; e.dot.Visible = false
        end)
    end
    APP.espCount = 0
end

function APP.forceBackend()
    APP.backend = APP.drawingOK and "GUI" or "Drawing"
end

local function hpColor(h)
    if h > 66 then return Color3.fromRGB(110, 210, 150) end
    if h > 33 then return Color3.fromRGB(235, 205, 110) end
    return Color3.fromRGB(235, 120, 120)
end

function APP.espStep()
    APP.clearESP()
    if not CFG.espOn then
        APP.espCount = 0
        return
    end
    local list = {}
    for _, t in ipairs(APP.targets or {}) do
        if t.dist <= CFG.espDistLim then table.insert(list, t) end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    local n = math.min(#list, CFG.espMax)
    for i = 1, n do
        local t = list[i]
        local e = getBox(i)
        pcall(function()
            local root = t.root
            if not root or not root.Parent then return end
            local head = nil
            pcall(function() head = t.model:FindFirstChild("Head") end)
            local feet = root.Position - Vector3.new(0, 3, 0)
            local top = head and head.Position + Vector3.new(0, 0.6, 0) or root.Position + Vector3.new(0, 2.2, 0)
            local sf, of1 = CAM:WorldToViewportPoint(feet)
            local st, of2 = CAM:WorldToViewportPoint(top)
            if not of1 or not of2 or sf.Z <= 0 or st.Z <= 0 then return end
            local x = math.min(sf.X, st.X) - 14
            local y = math.min(sf.Y, st.Y)
            local w = math.abs(st.X - sf.X) + 28
            local h = math.abs(st.Y - sf.Y) + 8
            if CFG.espBox then
                e.box.Visible = true
                e.box.Position = UDim2.fromOffset(x, y)
                e.box.Size = UDim2.fromOffset(w, h)
                local col = Color3.fromRGB(150, 185, 230)
                if CFG.espTeamColor and t.player and LP.Team and t.player.Team == LP.Team then
                    col = Color3.fromRGB(120, 200, 160)
                end
                e.stroke.Color = col
            end
            if CFG.espHealth and t.hum then
                local maxhp = 100
                pcall(function() maxhp = math.max(1, t.hum.MaxHealth) end)
                e.hpbg.Visible = true
                e.hpbg.Position = UDim2.fromOffset(x - 4, y)
                e.hpbg.Size = UDim2.fromOffset(3, h)
                e.hp.Size = UDim2.new(1, 0, math.clamp(t.hp / maxhp, 0, 1), 0)
                e.hp.BackgroundColor3 = hpColor(t.hp)
            end
            local line = ""
            if CFG.espName then line = tostring(t.name) end
            if CFG.espDist then line = line .. "  " .. tostring(math.floor(t.dist)) .. "m" end
            if CFG.espHpNum and t.hum then line = line .. "  " .. tostring(math.floor(t.hp)) end
            if CFG.espSpeed then line = line .. "  " .. tostring(math.floor(t.vel.Magnitude)) end
            if CFG.espWeapon then
                pcall(function()
                    local tool = t.model:FindFirstChildOfClass("Tool")
                    if tool then line = line .. "  " .. tool.Name end
                end)
            end
            if line ~= "" then
                e.txt.Visible = true
                e.txt.Text = line
                e.txt.Position = UDim2.fromOffset(x - 60, y - 14)
                e.txt.Size = UDim2.fromOffset(w + 120, 14)
            end
            if CFG.espHead and head then
                local sh, oh = CAM:WorldToViewportPoint(head.Position)
                if oh and sh.Z > 0 then
                    e.dot.Visible = true
                    e.dot.Position = UDim2.fromOffset(sh.X - 2, sh.Y - 2)
                    e.dot.Size = UDim2.fromOffset(4, 4)
                end
            end
            if CFG.espTrail then
                e.dot.Visible = true
                local tp = root.Position + t.vel * 0.18
                local st2, o2 = CAM:WorldToViewportPoint(tp)
                if o2 and st2.Z > 0 then
                    e.dot.Position = UDim2.fromOffset(st2.X - 2, st2.Y - 2)
                    e.dot.Size = UDim2.fromOffset(4, 4)
                    e.dot.BackgroundColor3 = Color3.fromRGB(150, 185, 230)
                end
            end
        end)
    end
    APP.espCount = n
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 14 段 / 共 17 段 —— 页面切换·抽屉开合·按键第一帧绑定 <<<<<<<<<<
local CFG, mc, addConn = APP.CFG, APP.mc, APP.addConn
local UIS, TS = APP.UIS, APP.TS
local Drawer, Panel, Island = APP.Drawer, APP.Panel, APP.Island
local Row, section = APP.Row, APP.section

APP.currentCat = "AIM"
APP.drawerOpen = false

local PAGE_SUB = {
    AIM = "无拉扯自瞄 · 环稳定化 · 判定过滤",
    ESP = "分层透视 · 判空优先 · 实例池",
    FUN = "本地娱乐 · 不碰游戏状态",
    MISC = "外观打光 · 信息 · 工具",
}

function APP.renderCategory(key)
    key = key or APP.currentCat or "AIM"
    APP.currentCat = key
    APP.clearRows()
    local list
    if key == "AIM" then list = APP.pageAIM()
    elseif key == "ESP" then list = APP.pageESP()
    elseif key == "FUN" then list = APP.pageFUN()
    else list = APP.pageMISC() end
    for _, cfg in ipairs(list) do
        if cfg.kind == "section" then
            section(cfg.title, cfg.order)
        else
            Row(cfg)
        end
    end
    local c = mc()
    APP.panelTitle.Text = key
    APP.panelSub.Text = PAGE_SUB[key] or ""
    APP.panelTitle.TextColor3 = c.text
    APP.panelSub.TextColor3 = c.sub
    APP.Rows.ScrollBarImageColor3 = c.line
    for _, b in pairs(APP.blocks) do
        b.bg.BackgroundColor3 = (b.name.Text == key) and c.accent or c.card
        b.name.TextColor3 = (b.name.Text == key) and Color3.fromRGB(255,255,255) or c.text
    end
    APP.openPanel()
end

function APP.applyMenuTint(mode)
    CFG.menuTint = mode or 2
    local c = mc()
    pcall(function()
        Panel.BackgroundColor3 = c.bg
        for _, b in pairs(APP.blocks) do b.bg.BackgroundColor3 = c.card end
        APP.panelTitle.TextColor3 = c.text
        APP.panelSub.TextColor3 = c.sub
        -- 只改菜单层，绝不碰纯白灵动岛的文字
        for _, host in ipairs({ Panel, Drawer }) do
            for _, o in ipairs(host:GetDescendants()) do
                if o:IsA("TextLabel") and o:GetAttribute("MenuText") then
                    o.TextColor3 = o:GetAttribute("MenuSub") and c.sub or c.text
                end
            end
        end
    end)
end

function APP.resizePanel(w, h)
    CFG.panelW, CFG.panelH = w, h
    Panel.Size = UDim2.fromOffset(w, h)
    APP.Rows.Size = UDim2.fromOffset(w - 20, h - 64)
    for _, d in ipairs(Panel:GetChildren()) do
        if d:IsA("Frame") and d.Size.Y.Offset == 1 then d.Size = UDim2.fromOffset(w - 28, 1) end
    end
end

function APP.setIslandTop(y)
    CFG.islandTop = y
    APP.islandCenter = UDim2.new(0.5, 0, 0, y)
    Island.Position = APP.islandCenter
end

function APP.openDrawer()
    APP.drawerOpen = true
    Drawer.Visible = true
    Drawer.Position = UDim2.new(0, -160, 0.5, 0)
    pcall(function()
        TS:Create(Drawer, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(0, 18, 0.5, 0) }):Play()
    end)
    if CFG.dimOn then APP.Dimmer.BackgroundTransparency = 0.55 end
end

function APP.closeDrawerAll()
    APP.closePanel()
    APP.drawerOpen = false
    Drawer.Visible = false
    APP.Dimmer.BackgroundTransparency = 1
end

function APP.toggleDrawer()
    if APP.drawerOpen then APP.closeDrawerAll() else APP.openDrawer() end
end

for _, it in ipairs(APP.CATS) do
    local b = APP.blocks[it.key]
    addConn(b.hit.Activated, function()
        APP.drawerOpen = true
        Drawer.Visible = true
        APP.renderCategory(it.key)
    end)
end

-- 按键在同步代码里第一帧绑定，不等任何动画 / task.spawn
addConn(UIS.InputBegan, function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightShift
        or inp.KeyCode == Enum.KeyCode.RightControl then
        APP.toggleDrawer()
    end
    if inp.KeyCode == Enum.KeyCode.End then APP.Unload() end
end)
addConn(APP.IslandHit.Activated, function()
    if APP.islandDragMoved then APP.islandDragMoved = false return end
    APP.toggleDrawer()
end)
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 15 段 / 共 17 段 —— 娱乐运行时：18 项本地 Part，自动回收 <<<<<<<<<<
local CFG = APP.CFG
local LP = APP.LP
local FX = Instance.new("Folder")
FX.Name = "SONIC_FX"
FX.Parent = workspace
APP.FX = FX

local function basePos()
    local ch = LP.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if r then return r.Position end
    return APP.CAM.CFrame.Position + APP.CAM.CFrame.LookVector * 8
end

local function part(pos, col, sz, life)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Color = col
    p.Size = sz
    p.CFrame = CFrame.new(pos)
    p.Parent = FX
    task.delay(life or 2.2, function() pcall(function() p:Destroy() end) end)
    return p
end

function APP.clearFX()
    pcall(function()
        for _, o in ipairs(FX:GetChildren()) do o:Destroy() end
    end)
end

function APP.runFun(i)
    if not CFG.fxOn then APP.toast("娱乐总开关已关") return end
    pcall(function()
        local o = basePos()
        local cols = {
            Color3.fromRGB(150,190,240), Color3.fromRGB(226,214,186),
            Color3.fromRGB(120,200,170), Color3.fromRGB(200,180,230),
        }
        if i == 1 then
            for k = 1, 14 do
                local a = math.rad(k * 26)
                local p = part(o + Vector3.new(0,1,0), cols[k%4+1], Vector3.new(0.18,0.5,0.18), 1.8)
                task.spawn(function()
                    for s = 1, 22 do
                        pcall(function()
                            p.CFrame = CFrame.new(o + Vector3.new(math.cos(a)*s*0.14, 1+s*0.10, math.sin(a)*s*0.14))
                        end)
                        task.wait(0.03)
                    end
                end)
            end
        elseif i == 2 then
            local p = part(o + Vector3.new(0,4,0), cols[1], Vector3.new(1,1,1), 2.4)
            task.spawn(function()
                for s = 1, 30 do
                    pcall(function() p.CFrame = CFrame.new(o + Vector3.new(0, 4-s*0.12, 0)) * CFrame.Angles(s*0.2,s*0.15,0) end)
                    task.wait(0.03)
                end
            end)
        elseif i == 3 then
            for k = 1, 5 do part(o + Vector3.new((k-3)*0.5, 2+k*0.3, 0), cols[k%4+1], Vector3.new(0.3,0.3,0.3), 1.5) end
        elseif i == 4 then
            for k = 1, 12 do
                local a = math.rad(k*30)
                part(o + Vector3.new(math.cos(a)*2, 0.05, math.sin(a)*2), cols[1], Vector3.new(0.35,0.05,0.35), 1.8)
            end
        elseif i == 5 then
            for k = 1, 8 do
                local a = math.rad(k*45)
                local p = part(o + Vector3.new(math.cos(a)*2,1,math.sin(a)*2), cols[k%4+1], Vector3.new(0.3,0.3,0.3), 2.2)
                task.spawn(function()
                    for s = 1, 40 do
                        pcall(function()
                            local aa = a + s*0.08
                            p.CFrame = CFrame.new(o + Vector3.new(math.cos(aa)*2, 1+math.sin(s*0.2)*0.3, math.sin(aa)*2))
                        end)
                        task.wait(0.03)
                    end
                end)
            end
        elseif i == 6 then
            for k = 1, 16 do part(o + Vector3.new(math.random(-4,4), 3+math.random(0,4), math.random(-4,4)), Color3.fromRGB(255,255,255), Vector3.new(0.12,0.12,0.12), 2.6) end
        elseif i == 7 then
            for k = 1, 10 do part(o + Vector3.new(math.random(-2,2), 0.5, math.random(-2,2)), Color3.fromRGB(240,170,200), Vector3.new(0.3,0.3,0.1), 2.0) end
        elseif i == 8 then
            for k = 1, 20 do part(o + Vector3.new(math.random(-5,5), 1+math.random(0,5), math.random(-5,5)), cols[k%4+1], Vector3.new(0.1,0.1,0.1), 2.4) end
        elseif i == 9 then
            for k = 1, 3 do part(o + Vector3.new((k-2)*1.2, 3, 0), cols[k], Vector3.new(0.9,1.4,0.15), 2.0) end
        elseif i == 10 then
            for k = 1, 10 do part(o + Vector3.new((k-5)*0.4, 0.05, -1), cols[k%4+1], Vector3.new(0.32,0.06,0.6), 1.8) end
        elseif i == 11 then
            local p = part(o + Vector3.new(0,2,0), cols[2], Vector3.new(2.4,0.1,2.4), 2.2)
            task.spawn(function()
                for s = 1, 44 do
                    pcall(function() p.CFrame = CFrame.new(o + Vector3.new(0,2,0)) * CFrame.Angles(0,s*0.12,0) end)
                    task.wait(0.03)
                end
            end)
        elseif i == 12 then
            local p = part(o + Vector3.new(0,3,0), cols[1], Vector3.new(0.5,0.5,0.5), 2.4)
            task.spawn(function()
                for s = 1, 34 do
                    pcall(function() p.CFrame = CFrame.new(o + Vector3.new(0, 0.4+math.abs(math.sin(s*0.25))*2.6, 0)) end)
                    task.wait(0.03)
                end
            end)
        elseif i == 13 then
            local ch = LP.Character
            local h = ch and ch:FindFirstChild("Head")
            if h then part(h.Position + Vector3.new(0,0.5,0), cols[2], Vector3.new(0.35,0.35,0.35), 2.0) end
        elseif i == 14 then
            for k = 1, 14 do
                local a = math.rad(k*26)
                part(o + Vector3.new(math.cos(a)*3, 0.1, math.sin(a)*3), Color3.fromRGB(255,235,190), Vector3.new(0.18,0.18,0.18), 2.0)
            end
        elseif i == 15 then
            for k = 1, 12 do part(o + Vector3.new(0, 1, -k*0.45), cols[k%4+1], Vector3.new(0.2,0.2,0.2), 1.6) end
        elseif i == 16 then
            for k = 1, 4 do
                local kk = k
                local w0 = 1 + kk * 0.8
                local p = part(o + Vector3.new(0,1,0), cols[kk], Vector3.new(w0,0.06,w0), 1.8)
                task.spawn(function()
                    for s = 1, 26 do
                        pcall(function() p.Size = Vector3.new(w0+s*0.06, 0.06, w0+s*0.06) end)
                        task.wait(0.04)
                    end
                end)
            end
        elseif i == 17 then
            for k = 1, 22 do part(o + Vector3.new(math.random(-5,5), 4+math.random(0,3), math.random(-5,5)), cols[k%4+1], Vector3.new(0.22,0.06,0.14), 2.4) end
        else
            for k = 1, 18 do
                local a = math.rad(k*20)
                part(o + Vector3.new(math.cos(a)*1.5, 1+math.random(0,2), math.sin(a)*1.5), cols[k%4+1], Vector3.new(0.16,0.4,0.16), 1.8)
            end
        end
    end)
end
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 16 段 / 共 17 段 —— 主循环·自检·配置工具·卸载 <<<<<<<<<<
local CFG = APP.CFG
local RS, UIS = APP.RS, APP.UIS

function APP.copyText(txt, tag)
    local ok = false
    pcall(function()
        if type(setclipboard) == "function" then setclipboard(txt) ok = true end
    end)
    APP.toast(ok and (tag .. " 已复制") or tostring(txt))
end

function APP.copyConfig()
    local keys = { "aimMode","aimSpeed","maxDegPerSec","deadZone","FOVRadius","stickiness",
        "minLockTime","switchCd","enterScale","exitScale","predict","bulletSpeed",
        "predictScale","partMode","strategy","maxDist","fovCone","ringSpin" }
    local out = { "SONIC_CFG" }
    for _, k in ipairs(keys) do table.insert(out, k .. "=" .. tostring(CFG[k])) end
    APP.copyText(table.concat(out, " | "), "配置")
end

function APP.targetReport()
    return APP.report or "暂无目标"
end

function APP.coordText()
    local ch = APP.LP.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if not r then return "角色未加载" end
    local p = r.Position
    return string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
end

function APP.perfText()
    local ping = 0
    pcall(function() ping = math.floor(APP.LP:GetNetworkPing() * 1000) end)
    return string.format("FPS %d · Ping %d ms · 后端 %s", APP.fps, ping, APP.backend)
end

function APP.selfCheck()
    local ch = APP.LP.Character ~= nil
    local huiName = "nil"
    pcall(function() huiName = tostring(APP.hui.Name) end)
    return string.format("容器 %s · 角色 %s · 后端 %s · 档 %d · 目标 %d",
        huiName, tostring(ch), APP.backend, CFG.aimMode, #(APP.targets or {}))
end

function APP.menuLight(dt)
    APP.time = APP.time + dt
    if CFG.borderBreath then
        local a = 0.62 + math.sin(APP.time * 0.9) * 0.12
        pcall(function() APP.RingStroke.Thickness = APP.ringThick * (0.9 + a * 0.1) end)
    end
    if CFG.hueLight then
        local g = 0.55 + math.sin(APP.time * 0.5) * 0.08
        pcall(function() APP.islandDot.BackgroundTransparency = g end)
    end
end

APP.scanAcc, APP.espAcc = 0, 0
local MAIN_KEY = "SONIC_MAIN"
RS:BindToRenderStep(MAIN_KEY, Enum.RenderPriority.Camera.Value + 1, function(dt)
    dt = dt or 1 / 60
    APP.scanAcc = APP.scanAcc + dt
    if APP.scanAcc >= 0.12 then
        APP.scanAcc = 0
        pcall(function() APP.scanTargets() end)
    end
    APP.espAcc = APP.espAcc + dt
    if APP.espAcc >= (CFG.espTick or 0.10) then
        APP.espAcc = 0
        pcall(function() APP.espStep() end)
    end
    pcall(function() APP.aimStep(dt) end)
    pcall(function() APP.menuLight(dt) end)
end)

function APP.Unload()
    pcall(function() RS:UnbindFromRenderStep(MAIN_KEY) end)
    for _, c in ipairs(APP.conns or {}) do pcall(function() c:Disconnect() end) end
    APP.conns = {}
    pcall(function() APP.clearESP() end)
    pcall(function() APP.clearFX() end)
    pcall(function() if APP.FX then APP.FX:Destroy() end end)
    pcall(function() if APP.Screen then APP.Screen:Destroy() end end)
    APP.open = false
end
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<

-- >>>>>>>>>> 第 17 段 / 共 17 段 —— 启动入口（按键已在第 14 段同步绑定） <<<<<<<<<<
APP.Start = function()
    pcall(function() APP.applyMenuTint(CFG.menuTint) end)
    pcall(function() APP.playIntro() end)
    pcall(function()
        APP.islandSub.Text = string.format("%s · %d FPS · ESP 0",
            APP.AIM_MODE_NAME[CFG.aimMode], APP.fps)
    end)
end

task.spawn(function()
    pcall(function() APP.Start() end)
end)

return APP
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
