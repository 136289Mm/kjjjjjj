-- ===== 优越 第 01 / 21 段 =====
-- ============================================================
-- 优越  |  李佳 (yuh5710t)
-- 纯本地 / 零网络 / 零 require / 零 WaitForChild 死等 / 纯原生 Instance.new
-- 12 标签 / 209 条功能 / 24 条判定 / 8 套圆圈几何 / 5 套锁定动画
-- 11 套预设 / 三档锁定 / 三档外观 / NPC 全 Model 兜底
-- 执行器「执行文件」直接跑本文件最稳
-- 镜头档默认关闭, 正式服仅建议自己测试地图使用
-- ============================================================
-- ============================================================
-- 优越  |  李佳 (yuh5710t)
-- 纯本地 / 零网络 / 零 require / 零 WaitForChild 死等
-- 形状优先: 4 套圆圈皮肤 / 匀速旋转 / 进圈 0.25s 锁定合拢
-- 三档锁定: ①纯视觉 ②准星辅助 ③镜头软跟随(默认关, 仅自己测试地图)
-- NPC: 全部 Model 兜底, 无 Humanoid 标「未知」
-- 左 8 标签右功能 | 圆形悬浮球(可拖/点恢复) | × 删除
-- 建议: 执行器「执行文件」直接跑本文件
-- ============================================================
if not game:IsLoaded() then
    game.Loaded:Wait()
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G

local UI_NAME = "YOUYUE_Prime"
pcall(function()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    for _, root in ipairs({ pg, CoreGui }) do
        if root then
            local o = root:FindFirstChild(UI_NAME)
            if o then
                o:Destroy()
            end
        end
    end
    RunService:UnbindFromRenderStep("YY_Ring")
    RunService:UnbindFromRenderStep("YY_Orb")
end)

local P = {
    conns = {}, tabs = {}, navs = {}, rowObjs = {}, listRows = {},
    items = {}, cands = {}, npcCands = {}, highlights = {},
    curTab = 1, minimized = false,
    ringSpin = 0, ringScale = 1, holder = nil, holder2 = nil,
    holderScale = nil, gapSegs = {}, corners = {}, cross = nil,
    nameTag = nil, skin = 1, skinObjs = {},
    lock = { state = "idle", t = 0, held = 0, switchCd = 0, key = nil },
    best = nil, manualKey = nil, manualLock = false, holdKey = false,
    crossPos = nil, crossTarget = nil, orbPulse = true,
    scanAcc = 0, npcAcc = 0, fpsAcc = 0, fpsFrames = 0, fps = 0,
    pingAcc = 0, pingMs = 0, listAcc = 0,
    states = {},
}
GENV.YouYue = P

local C = {
    surface = Color3.fromRGB(255, 255, 255),
    surface2 = Color3.fromRGB(247, 249, 252),
    line = Color3.fromRGB(224, 230, 240),
    text = Color3.fromRGB(24, 31, 46),
    sub = Color3.fromRGB(118, 132, 156),
    acc = Color3.fromRGB(47, 107, 255),
    acc2 = Color3.fromRGB(96, 160, 255),
    pale = Color3.fromRGB(224, 236, 255),
    good = Color3.fromRGB(22, 163, 74),
    warn = Color3.fromRGB(214, 158, 46),
    bad = Color3.fromRGB(210, 70, 70),
    white = Color3.fromRGB(255, 255, 255),
}
local FONT = Enum.Font.Gotham
pcall(function()
    FONT = Enum.Font.SourceHanSans or Enum.Font.Gotham
end)

local function corner(o, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 10)
    c.Parent = o
    return c
end
local function stroke(o, col, th)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = col or C.line
    s.Thickness = th or 1
    s.Parent = o
    return s
end
local function addConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(P.conns, c)
    return c
end
local function label(parent, txt, sz, col, z, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = tostring(txt)
    l.TextColor3 = col or C.text
    l.TextSize = sz or 10
    l.Font = bold and Enum.Font.GothamBold or FONT
    l.TextScaled = false
    l.ZIndex = z or 23
    l.Parent = parent
    return l
end
local function button(parent, txt, z)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = C.surface
    b.BorderSizePixel = 0
    b.Text = tostring(txt)
    b.TextColor3 = C.text
    b.TextSize = 10
    b.Font = FONT
    b.AutoButtonColor = false
    b.TextScaled = false
    b.ZIndex = z or 24
    b.Parent = parent
    corner(b, 7)
    stroke(b, C.line, 1)
    return b
end
local function fmt(n)
    local s = tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if s:sub(1, 1) == "," then
        s = s:sub(2)
    end
    return s
end
local function bool(v)
    return v and "是" or "否"
end
local function clamp(v, a, b)
    return math.max(a, math.min(b, v))
end
local function easeOut(u)
    return 1 - (1 - u) * (1 - u) * (1 - u)
end
local function copy(text, what)
    if type(setclipboard) == "function" then
        pcall(function()
            setclipboard(tostring(text))
        end)
        P.toast((what or "结果") .. " 已复制")
    else
        P.toast(tostring(text))
    end
end
-- ===== 优越 第 02 / 21 段 =====
-- 二、通知 / 根节点 / 主窗骨架 / 顶栏 / 拖拽
local Screen = Instance.new("ScreenGui")
Screen.Name = UI_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 120
local hui = LP:FindFirstChildOfClass("PlayerGui")
if type(gethui) == "function" then
    pcall(function()
        hui = gethui() or hui
    end)
end
if not hui then
    hui = CoreGui
end
Screen.Parent = hui
P.Screen = Screen

local Root = Instance.new("Frame")
Root.Name = "Root"
Root.Size = UDim2.fromScale(1, 1)
Root.BackgroundTransparency = 1
Root.BorderSizePixel = 0
Root.Active = false
Root.Parent = Screen
P.Root = Root

local activeToast = nil
function P.toast(text)
    if P.states.toastOn == false then
        return
    end
    if activeToast then
        pcall(function()
            activeToast:Destroy()
        end)
        activeToast = nil
    end
    local wrap = Instance.new("Frame")
    wrap.AnchorPoint = Vector2.new(1, 1)
    wrap.Position = UDim2.new(1, 260, 1, -16)
    wrap.Size = UDim2.fromOffset(244, 40)
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.Active = false
    wrap.ZIndex = 400
    wrap.Parent = Root
    local f = Instance.new("Frame")
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundColor3 = C.surface
    f.BorderSizePixel = 0
    f.ZIndex = 401
    f.Parent = wrap
    corner(f, 10)
    stroke(f, C.line, 1)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(3, 20)
    bar.Position = UDim2.new(0, 8, 0.5, -10)
    bar.BackgroundColor3 = C.acc
    bar.BorderSizePixel = 0
    bar.ZIndex = 402
    bar.Parent = f
    corner(bar, 2)
    local lb = label(f, tostring(text), 10, C.text, 402)
    lb.Size = UDim2.new(1, -26, 1, 0)
    lb.Position = UDim2.fromOffset(18, 0)
    lb.TextXAlignment = Enum.TextXAlignment.Left
    activeToast = wrap
    TweenService:Create(wrap,
        TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -14, 1, -16) }):Play()
    task.delay(2.0, function()
        if not wrap or not wrap.Parent then
            return
        end
        TweenService:Create(wrap,
            TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 260, 1, -16) }):Play()
        task.delay(0.22, function()
            if wrap then
                wrap:Destroy()
            end
            if activeToast == wrap then
                activeToast = nil
            end
        end)
    end)
end

local Win = Instance.new("Frame")
Win.AnchorPoint = Vector2.new(0.5, 0.5)
Win.Position = UDim2.new(0.5, 0, 0.5, 0)
Win.Size = UDim2.fromOffset(540, 364)
Win.BackgroundTransparency = 1
Win.BorderSizePixel = 0
Win.Visible = false
Win.ZIndex = 18
Win.Parent = Root
P.Win = Win
local Scale = Instance.new("UIScale")
Scale.Parent = Win
local vp = Camera and Camera.ViewportSize or Vector2.new(800, 600)
Scale.Scale = clamp(math.min(vp.X / 620, vp.Y / 440), 0.55, 1)

local Main = Instance.new("Frame")
Main.Size = UDim2.fromScale(1, 1)
Main.BackgroundColor3 = C.surface
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Active = true
Main.ZIndex = 20
Main.Parent = Win
corner(Main, 14)
stroke(Main, C.line, 1)
P.Main = Main

local Head = Instance.new("Frame")
Head.Size = UDim2.new(1, 0, 0, 44)
Head.BackgroundColor3 = C.surface2
Head.BorderSizePixel = 0
Head.ZIndex = 21
Head.Parent = Main
local HL = Instance.new("Frame")
HL.AnchorPoint = Vector2.new(0, 1)
HL.Position = UDim2.new(0, 0, 1, 0)
HL.Size = UDim2.new(1, 0, 0, 1)
HL.BackgroundColor3 = C.line
HL.BorderSizePixel = 0
HL.ZIndex = 22
HL.Parent = Head
local Title = label(Head, "优越  |  形状锁定  |  NPC 全 Model", 11, C.text, 22, true)
Title.Position = UDim2.fromOffset(12, 0)
Title.Size = UDim2.fromOffset(380, 44)
Title.TextXAlignment = Enum.TextXAlignment.Left
local Credit = label(Head, "李佳 (yuh5710t)", 9, C.sub, 22)
Credit.AnchorPoint = Vector2.new(1, 0.5)
Credit.Position = UDim2.new(1, -76, 0.5, 0)
Credit.Size = UDim2.fromOffset(120, 20)
Credit.TextXAlignment = Enum.TextXAlignment.Right
-- ===== 优越 第 03 / 21 段 =====
-- 三、顶栏按钮 / 内容容器 / 圆形悬浮球 / 删除入口
local MinBtn = button(Head, "-", 24)
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -44, 0.5, 0)
MinBtn.Size = UDim2.fromOffset(26, 26)
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Activated:Connect(function()
    P.minimize()
end)
local DelBtn = button(Head, "x", 24)
DelBtn.AnchorPoint = Vector2.new(1, 0.5)
DelBtn.Position = UDim2.new(1, -12, 0.5, 0)
DelBtn.Size = UDim2.fromOffset(26, 26)
DelBtn.TextSize = 13
DelBtn.Font = Enum.Font.GothamBold
DelBtn.TextColor3 = C.bad
DelBtn.Activated:Connect(function()
    P.Unload()
end)

local Side = Instance.new("Frame")
Side.Position = UDim2.fromOffset(10, 50)
Side.Size = UDim2.fromOffset(128, 290)
Side.BackgroundTransparency = 1
Side.BorderSizePixel = 0
Side.ZIndex = 21
Side.Parent = Main
local SL = Instance.new("UIListLayout")
SL.Padding = UDim.new(0, 2)
SL.SortOrder = Enum.SortOrder.LayoutOrder
SL.Parent = Side
P.Side = Side

local Rows = Instance.new("ScrollingFrame")
Rows.Name = "Rows"
Rows.Position = UDim2.fromOffset(146, 50)
Rows.Size = UDim2.fromOffset(382, 290)
Rows.BackgroundTransparency = 1
Rows.BorderSizePixel = 0
Rows.ScrollBarThickness = 3
Rows.ScrollBarImageColor3 = C.line
Rows.CanvasSize = UDim2.fromOffset(0, 0)
Rows.ZIndex = 21
Rows.Parent = Main
local RL = Instance.new("UIListLayout")
RL.Padding = UDim.new(0, 4)
RL.SortOrder = Enum.SortOrder.LayoutOrder
RL.Parent = Rows
P.Rows = Rows
P.RL = RL
function P.SyncCanvas()
    if P.Rows and P.RL then
        P.Rows.CanvasSize = UDim2.fromOffset(0, P.RL.AbsoluteContentSize.Y + 16)
    end
end
addConn(RL:GetPropertyChangedSignal("AbsoluteContentSize"), function()
    P.SyncCanvas()
end)

local Bar = Instance.new("Frame")
Bar.AnchorPoint = Vector2.new(0, 1)
Bar.Position = UDim2.new(0, 0, 1, 0)
Bar.Size = UDim2.new(1, 0, 0, 24)
Bar.BackgroundColor3 = C.surface2
Bar.BorderSizePixel = 0
Bar.ZIndex = 22
Bar.Parent = Main
local St = label(Bar, "就绪", 9, C.sub, 23)
St.Position = UDim2.fromOffset(10, 0)
St.Size = UDim2.fromOffset(360, 24)
St.TextXAlignment = Enum.TextXAlignment.Left
P.StatusLabel = St
local Tp = label(Bar, "FPS --  Ping --", 9, C.text, 23)
Tp.AnchorPoint = Vector2.new(1, 0.5)
Tp.Position = UDim2.new(1, -10, 0.5, 0)
Tp.Size = UDim2.fromOffset(150, 24)
Tp.TextXAlignment = Enum.TextXAlignment.Right
P.TechLabel = Tp

local dragInput, pressPos, winStart = nil, nil, nil
Head.InputBegan:Connect(function(input)
    local ut = input.UserInputType
    if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then
        return
    end
    if dragInput then
        return
    end
    dragInput, pressPos, winStart = input, input.Position, Win.Position
end)
addConn(UIS.InputChanged, function(input)
    if input ~= dragInput then
        return
    end
    local d = input.Position - pressPos
    if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
        Win.Position = UDim2.new(winStart.X.Scale,
            winStart.X.Offset + d.X, winStart.Y.Scale, winStart.Y.Offset + d.Y)
    end
end)
addConn(UIS.InputEnded, function(input)
    if input ~= dragInput then
        return
    end
    dragInput = nil
end)

local Orb = Instance.new("TextButton")
Orb.Name = "YY_Orb"
Orb.AnchorPoint = Vector2.new(0.5, 0.5)
Orb.Position = UDim2.new(0.5, 0, 0, 46)
Orb.Size = UDim2.fromOffset(52, 52)
Orb.BackgroundColor3 = C.surface
Orb.BorderSizePixel = 0
Orb.Text = "+"
Orb.TextColor3 = C.acc
Orb.TextSize = 20
Orb.Font = Enum.Font.GothamBold
Orb.AutoButtonColor = false
Orb.TextScaled = false
Orb.Visible = false
Orb.ZIndex = 70
Orb.Parent = Root
corner(Orb, 999)
stroke(Orb, C.line, 1)
P.Orb = Orb
-- ===== 优越 第 04 / 21 段 =====
-- 四、圆球拖动 / 最小化 / 恢复 / 统一行渲染器
local orbInput, orbPress, orbStart, orbMoved = nil, nil, nil, false
Orb.InputBegan:Connect(function(input)
    local ut = input.UserInputType
    if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then
        return
    end
    orbInput, orbPress, orbStart, orbMoved = input, input.Position, Orb.Position, false
end)
addConn(UIS.InputChanged, function(input)
    if input ~= orbInput then
        return
    end
    local d = input.Position - orbPress
    if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
        orbMoved = true
        Orb.Position = UDim2.new(orbStart.X.Scale,
            orbStart.X.Offset + d.X, orbStart.Y.Scale, orbStart.Y.Offset + d.Y)
    end
end)
addConn(UIS.InputEnded, function(input)
    if input ~= orbInput then
        return
    end
    orbInput = nil
end)
Orb.Activated:Connect(function()
    if orbMoved then
        orbMoved = false
        return
    end
    P.restore()
end)

function P.minimize()
    if P.minimized then
        return
    end
    P.minimized = true
    Win.Visible = false
    Orb.Visible = true
    P.toast("已收成圆形悬浮球 | 点一下恢复")
end
function P.restore()
    if not P.minimized then
        return
    end
    P.minimized = false
    Orb.Visible = false
    Win.Visible = true
end
addConn(UIS.InputBegan, function(input, gpe)
    if gpe then
        return
    end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if P.minimized then
            P.restore()
        else
            P.minimize()
        end
    end
end)

local function fire(key, val, text)
    P.Apply(key, val, text or key)
end
function P.MkBase(it, parent, order)
    local lab = it.label
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -4, 0, 30)
    Row.BackgroundColor3 = C.surface
    Row.BorderSizePixel = 0
    Row.LayoutOrder = order
    Row.ZIndex = 22
    Row.Parent = parent
    corner(Row, 8)
    stroke(Row, C.line, 1)
    local Lb = label(Row, lab, 10, C.text, 23)
    Lb.Position = UDim2.fromOffset(10, 0)
    Lb.Size = UDim2.new(1, -150, 1, 0)
    Lb.TextXAlignment = Enum.TextXAlignment.Left
    return Row
end
function P.RowToggle(it, Row)
    local key, lab = it.key, it.label
        local Tr = Instance.new("Frame")
        Tr.AnchorPoint = Vector2.new(1, 0.5)
        Tr.Position = UDim2.new(1, -10, 0.5, 0)
        Tr.Size = UDim2.fromOffset(32, 17)
        Tr.BackgroundColor3 = P.states[key] and C.acc or C.line
        Tr.BorderSizePixel = 0
        Tr.ZIndex = 23
        Tr.Parent = Row
        corner(Tr, 9)
        local Kn = Instance.new("Frame")
        Kn.Size = UDim2.fromOffset(11, 11)
        Kn.Position = UDim2.fromOffset(P.states[key] and 18 or 3, 3)
        Kn.BackgroundColor3 = C.surface
        Kn.BorderSizePixel = 0
        Kn.ZIndex = 24
        Kn.Parent = Tr
        corner(Kn, 999)
        local Hit = Instance.new("TextButton")
        Hit.Size = UDim2.fromScale(1, 1)
        Hit.BackgroundTransparency = 1
        Hit.Text = ""
        Hit.AutoButtonColor = false
        Hit.ZIndex = 25
        Hit.Parent = Tr
        Hit.Activated:Connect(function()
            local v = not P.states[key]
            P.states[key] = v
            Tr.BackgroundColor3 = v and C.acc or C.line
            Kn.Position = UDim2.fromOffset(v and 18 or 3, 3)
            fire(key, v, lab)
        end)
        it.ui = { track = Tr, knob = Kn }
    end
-- ===== 优越 第 05 / 21 段 =====
-- 五、行渲染器续: slider / select / button / info
function P.RowSlider(it, Row)
    local key, lab = it.key, it.label
    local lo, hi = it.min or 1, it.max or 100
        local v0 = tonumber(P.states[key]) or lo
        local Num = label(Row, tostring(math.floor(v0)), 10, C.acc, 23)
        Num.AnchorPoint = Vector2.new(1, 0.5)
        Num.Position = UDim2.new(1, -8, 0.5, 0)
        Num.Size = UDim2.fromOffset(34, 20)
        Num.TextXAlignment = Enum.TextXAlignment.Right
        local Trk = Instance.new("Frame")
        Trk.AnchorPoint = Vector2.new(1, 0.5)
        Trk.Position = UDim2.new(1, -48, 0.5, 0)
        Trk.Size = UDim2.fromOffset(76, 5)
        Trk.BackgroundColor3 = C.line
        Trk.BorderSizePixel = 0
        Trk.ZIndex = 23
        Trk.Parent = Row
        corner(Trk, 3)
        local Fl = Instance.new("Frame")
        Fl.Size = UDim2.fromScale(clamp((v0 - lo) / (hi - lo), 0.02, 1), 1)
        Fl.BackgroundColor3 = C.acc
        Fl.BorderSizePixel = 0
        Fl.ZIndex = 24
        Fl.Parent = Trk
        corner(Fl, 3)
        local function setVal(rel)
            local n = math.floor(clamp(lo + rel * (hi - lo), lo, hi) + 0.5)
            P.states[key] = n
            Num.Text = tostring(n)
            Fl.Size = UDim2.fromScale(clamp((n - lo) / (hi - lo), 0.02, 1), 1)
            fire(key, n, lab)
        end
        local Hit = Instance.new("TextButton")
        Hit.Size = UDim2.fromOffset(90, 24)
        Hit.AnchorPoint = Vector2.new(1, 0.5)
        Hit.Position = UDim2.new(1, -4, 0.5, 0)
        Hit.BackgroundTransparency = 1
        Hit.Text = ""
        Hit.AutoButtonColor = false
        Hit.ZIndex = 25
        Hit.Parent = Row
        Hit.InputBegan:Connect(function(inp)
            local ut = inp.UserInputType
            if ut ~= Enum.UserInputType.Touch and ut ~= Enum.UserInputType.MouseButton1 then
                return
            end
            P.slider = { track = Trk, lo = lo, hi = hi, set = setVal }
            setVal((inp.Position.X - Trk.AbsolutePosition.X) / Trk.AbsoluteSize.X)
        end)
        it.ui = { num = Num, fill = Fl }
    end
function P.RowSelect(it, Row)
    local key, lab = it.key, it.label
    local opts = it.options or { "默认" }
        local B = button(Row, tostring(opts[P.states[key] or 1]), 23)
        B.AnchorPoint = Vector2.new(1, 0.5)
        B.Position = UDim2.new(1, -8, 0.5, 0)
        B.Size = UDim2.fromOffset(126, 20)
        B.TextColor3 = C.acc
        B.TextSize = 9
        B.Activated:Connect(function()
            local n = (tonumber(P.states[key]) or 1) % #opts + 1
            P.states[key] = n
            B.Text = tostring(opts[n])
            fire(key, n, lab)
        end)
        it.ui = { btn = B, opts = opts }
    end
function P.RowButton(it, Row)
    local lab = it.label
    local B = button(Row, "RUN", 23)
        B.AnchorPoint = Vector2.new(1, 0.5)
        B.Position = UDim2.new(1, -8, 0.5, 0)
        B.Size = UDim2.fromOffset(58, 20)
        B.BackgroundColor3 = C.acc
        B.TextColor3 = C.white
        B.TextSize = 9
        B.Activated:Connect(function()
            fire(key, true, lab)
        end)
    end
function P.RowInfo(it, Row)
    local V = label(Row, tostring(it.tip or ""), 9, C.sub, 23)
        V.AnchorPoint = Vector2.new(1, 0.5)
        V.Position = UDim2.new(1, -8, 0.5, 0)
        V.Size = UDim2.fromOffset(140, 20)
        V.TextXAlignment = Enum.TextXAlignment.Right
        it.ui = { val = V }
    end
function P.MakeRow(it, parent, order)
    local Row = P.MkBase(it, parent, order)
    if it.kind == "toggle" then
        P.RowToggle(it, Row)
    elseif it.kind == "slider" then
        P.RowSlider(it, Row)
    elseif it.kind == "button" then
        P.RowButton(it, Row)
    elseif it.kind == "select" then
        P.RowSelect(it, Row)
    elseif it.kind == "info" then
        P.RowInfo(it, Row)
    end
end
addConn(UIS.InputChanged, function(inp)
    if not P.slider then
        return
    end
    local x = nil
    if inp.UserInputType == Enum.UserInputType.Touch then
        x = inp.Position.X
    elseif inp.UserInputType == Enum.UserInputType.MouseMovement then
        x = UIS:GetMouseLocation().X
    end
    if not x then
        return
    end
    local t = P.slider.track
    if not t or not t.Parent then
        return
    end
    P.slider.set((x - t.AbsolutePosition.X) / t.AbsoluteSize.X)
end)
addConn(UIS.InputEnded, function(inp)
    if not P.slider then
        return
    end
    if inp.UserInputType == Enum.UserInputType.Touch
        or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        P.slider = nil
    end
end)
-- ===== 优越 第 06 / 21 段 =====
-- 六、功能注册表 A: 目标 / 圆圈 / 锁定模式 / 锁定档位
P.cats = { "目标", "圆圈", "锁定模式", "锁定档位", "判定中心", "视觉功效", "角色功效", "世界功效", "NPC", "信息", "预设", "设置" }
function P.Register(kind, key, lab, cat, def, tip, extra)
    local it = {
        kind = kind, key = key, label = lab,
        cat = cat, tip = tip or "",
    }
    if extra then
        for k, v in pairs(extra) do
            it[k] = v
        end
    end
    table.insert(P.items, it)
    if P.states[key] == nil then
        P.states[key] = def
    end
end
local R = P.Register
local SKINS = { "缺口弧环", "双弧反向", "分段刻度", "收缩合拢" }
local STRATS = { "最近距离", "中心优先", "最低血量", "最高血量" }
local PARTS = { "自动", "头部", "躯干", "根部件" }
local TRIGS = { "进圈自动", "点列表", "按住RAlt", "F切换" }
local TIERS = { "①纯视觉", "②准星辅助", "③镜头软跟随" }
P.SKINS, P.STRATS, P.PARTS, P.TRIGS, P.TIERS = SKINS, STRATS, PARTS, TRIGS, TIERS

R("info", "i_target", "当前锁定目标", 1, 0, "无")
R("info", "i_cands", "候选 / 圈内 / NPC", 1, 0, "0 / 0 / 0")
R("info", "i_state", "锁定状态机", 1, 0, "idle")
R("button", "lockNearest", "锁定最近目标", 1, false, "手动锁一次")
R("button", "unlockNow", "解除锁定", 1, false, "回到 idle")
R("button", "copyBest", "复制当前目标名", 1, false, "setclipboard")
R("toggle", "showHL", "目标不穿墙高亮", 1, true, "Highlight")
R("toggle", "showName", "锁定名签", 1, true, "中心下方浮现")
R("toggle", "showRing", "显示圆圈", 2, true, "总开关")
R("select", "skin", "圆圈形状", 2, 1, "4 套形状皮肤", { options = SKINS })
R("slider", "radius", "圆圈半径", 2, 130, "50-300", { min = 50, max = 300 })
R("slider", "spin", "旋转速度", 2, 55, "度/秒, 匀速不停", { min = 0, max = 150 })
R("slider", "lineW", "弧线粗细", 2, 2, "1-6 px", { min = 1, max = 6 })
R("slider", "shrink", "锁定收缩比", 2, 82, "百分比", { min = 50, max = 100 })
R("slider", "lockTime", "锁定动画时长", 2, 25, "秒 x100", { min = 8, max = 60 })
R("button", "previewLock", "预览锁定动画", 2, false, "手动播一次")
R("select", "strategy", "选目标策略", 3, 1, "4 种", { options = STRATS })
R("select", "part", "锁定部位", 3, 1, "4 种", { options = PARTS })
R("select", "trigger", "触发方式", 3, 1, "4 种", { options = TRIGS })
R("toggle", "teamCheck", "过滤同队", 3, false, "队友不锁")
R("toggle", "friendCheck", "过滤好友", 3, false, "好友不锁")
R("toggle", "ignoreDead", "过滤死亡", 3, true, "血量<=0")
R("toggle", "onlyInCircle", "只要圈内", 3, true, "圈外不参与")
R("toggle", "includeUnknown", "未知Model可锁", 3, true, "无Humanoid")
R("slider", "hysteresis", "迟滞带宽", 3, 6, "进0.96r 出1.06r", { min = 0, max = 20 })
R("slider", "switchCd", "切目标冷却", 3, 40, "秒 x100", { min = 0, max = 150 })
R("slider", "minLock", "最短锁定时长", 3, 35, "秒 x100", { min = 0, max = 150 })
R("select", "tier", "锁定档位", 4, 1, "三档共用选目标", { options = TIERS })
R("toggle", "cameraTier", "镜头档总开关", 4, false, "默认关, 仅测试地图")
R("slider", "smooth", "平滑度", 4, 12, "指数插值", { min = 1, max = 40 })
R("slider", "lead", "预瞄提前量", 4, 0, "秒 x100", { min = 0, max = 60 })
R("slider", "crossLerp", "准星跟随速度", 4, 25, "秒 x100", { min = 1, max = 100 })
R("toggle", "centerDot", "中心点", 4, true, "准星中心")
R("button", "resetAim", "复位准星与镜头", 4, false, "清手动锁")

-- 七、功能注册表 B: NPC / 外观 / 信息 / 设置 / 导航 / 分类切换
R("toggle", "npcOn", "启用 NPC 全Model", 9, true, "workspace 扫描")
R("slider", "npcMax", "NPC 数量上限", 9, 60, "10-200", { min = 10, max = 200 })
R("slider", "npcScan", "结构扫描间隔", 9, 6, "秒 x10", { min = 1, max = 30 })
R("toggle", "npcUnknown", "未知Model进候选", 9, true, "标「未知」")
R("toggle", "npcAliveOnly", "有血NPC过滤死亡", 9, true, "Humanoid.Health")
R("info", "i_npc", "NPC / 未知 / 上限", 9, 0, "0 / 0 / 60")
R("button", "rescanNPC", "立即重扫 Model", 9, false, "不等节流")
R("button", "copyNPCList", "复制NPC名单", 9, false, "名字+类型")
R("toggle", "cornerOn", "四角 L 形角标", 6, true, "锁定时合拢")
R("toggle", "gapOn", "锁定补合缺口", 6, true, "合拢成整环")
R("toggle", "tickOn", "4 根主刻度", 6, true, "刻度环用")
R("slider", "segCount", "弧段数", 6, 48, "24-64", { min = 24, max = 64 })
R("slider", "gapDeg", "缺口角度", 6, 40, "度", { min = 0, max = 90 })
R("slider", "cornerDist", "角标外移", 6, 14, "px", { min = 0, max = 40 })
R("button", "previewSkin", "逐套预览形状", 6, false, "循环切换")
R("info", "i_fps", "FPS / Ping", 10, 0, "-- / --")
R("info", "i_pos", "自身坐标", 10, 0, "--")
R("info", "i_job", "JobId", 10, 0, "--")
R("info", "i_skin", "形状 / 档位", 10, 0, "缺口弧环 / ①纯视觉")
R("info", "i_lock", "锁定目标 / 距离", 10, 0, "无")
R("button", "selfCheck", "功能自检", 10, false, "逐项核对")
R("button", "copyJobId", "复制 JobId", 10, false, "setclipboard")
R("toggle", "orbPulse", "圆球呼吸", 12, true, "极简")
R("toggle", "toastOn", "Toast 通知", 12, true, "右下")
R("button", "minimizeNow", "最小化成圆球", 12, false, "RightShift 同效")
R("button", "resetPos", "面板回中心", 12, false, "位置复位")
R("button", "unload", "删除脚本", 12, false, "连高亮一起清")

for i, name in ipairs(P.cats) do
    local B = button(Side, name, 22)
    B.Size = UDim2.new(1, 0, 0, 22)
    B.LayoutOrder = i
    B.Activated:Connect(function()
        P.ShowCategory(i)
    end)
    P.navs[i] = B
end

function P.ShowCategory(cat)
    local Rows = P.Rows
    if not Rows then
        return
    end
    P.curTab = cat or P.curTab or 1
    for i, b in ipairs(P.navs) do
        if b and b.Parent then
            b.BackgroundColor3 = (i == P.curTab) and C.acc or C.surface
            b.TextColor3 = (i == P.curTab) and C.white or C.text
        end
    end
    for _, c in ipairs(Rows:GetChildren()) do
        if not c:IsA("UIListLayout") then
            c:Destroy()
        end
    end
    P.rowObjs, P.listRows = {}, {}
    local n = 0
    if P.curTab == 1 and P.BuildList then
        n = P.BuildList(Rows, n)
    end
    for _, it in ipairs(P.items) do
        if it.cat == P.curTab then
            n = n + 1
            P.MakeRow(it, Rows, n)
            P.rowObjs[it.key] = it.ui
        end
    end
    P.SyncCanvas()
    P.RefreshInfo()
end

function P.SetInfo(key, text)
    local ui = P.rowObjs[key]
    if ui and ui.val and ui.val.Parent then
        ui.val.Text = tostring(text)
    end
end
-- ===== 优越 第 07 / 21 段 =====
-- 八、圆圈形状引擎: 4 套皮肤 / 弧段 / 角标 / 准星 / 名签
local function arcSeg(parent, r, aDeg, len, th, col, z)
    local a = math.rad(aDeg)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.fromOffset(len, th)
    f.Position = UDim2.fromOffset(r + math.cos(a) * r, r + math.sin(a) * r)
    f.Rotation = aDeg + 90
    f.BackgroundColor3 = col
    f.BorderSizePixel = 0
    f.ZIndex = z
    f.Parent = parent
    return f
end
local function newHolder(r, z)
    local h = Instance.new("Frame")
    h.AnchorPoint = Vector2.new(0.5, 0.5)
    h.Size = UDim2.fromOffset(r * 2, r * 2)
    h.BackgroundTransparency = 1
    h.BorderSizePixel = 0
    h.ZIndex = z
    h.Parent = Root
    table.insert(P.skinObjs, h)
    return h
end
local function ringInto(holder, r, n, gapDeg, lenScale, th, col, z, useGap, halfOnly)
    local step = 360 / n
    local len = (2 * math.pi * r / n) * (lenScale or 0.72)
    for i = 1, n do
        if halfOnly and i > math.floor(n / 2) then
            break
        end
        local a = (i - 1) * step
        local d1 = math.abs(((a - 90 + 180) % 360) - 180)
        local d2 = math.abs(((a - 270 + 180) % 360) - 180)
        local inGap = useGap and (d1 < gapDeg / 2 or d2 < gapDeg / 2)
        local f = arcSeg(holder, r, a, len, th, col, z)
        if inGap then
            f.Visible = false
            table.insert(P.gapSegs, f)
        end
        table.insert(P.skinObjs, f)
    end
end
function P.ClearRing()
    for _, o in ipairs(P.skinObjs) do
        pcall(function()
            o:Destroy()
        end)
    end
    P.skinObjs, P.gapSegs, P.corners = {}, {}, {}
    P.holder, P.holder2, P.holderScale = nil, nil, nil
    if P.cross then
        pcall(function()
            P.cross:Destroy()
        end)
        P.cross = nil
    end
    if P.nameTag then
        pcall(function()
            P.nameTag:Destroy()
        end)
        P.nameTag = nil
    end
end
function P.BuildRing()
    P.ClearRing()
    local r = P.states.radius or 130
    local th = P.states.lineW or 2
    local n = P.states.segCount or 48
    local gap = P.states.gapDeg or 40
    local skin = P.states.skin or 1
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2

    local H = newHolder(r, 60)
    H.Position = UDim2.new(0, cx, 0, cy)
    local us = Instance.new("UIScale")
    us.Parent = H
    P.holder, P.holderScale = H, us
    if skin == 1 then
        ringInto(H, r, n, gap, 0.72, th, C.acc, 62, P.states.gapOn)
    elseif skin == 2 then
        ringInto(H, r, n, 0, 0.86, th, C.acc, 62, false, true)
        local H2 = newHolder(r - 12, 60)
        H2.Position = UDim2.new(0, cx, 0, cy)
        P.holder2 = H2
        ringInto(H2, r - 12, n, 0, 0.86, th, C.acc2, 62, false, true)
    elseif skin == 3 then
        ringInto(H, r, 12, 0, 0.24, th + 1, C.acc, 62, false)
        if P.states.tickOn then
            for i = 1, 4 do
                local a = (i - 1) * 90
                local f = arcSeg(H, r, a, 18, th + 2, C.acc2, 63)
                table.insert(P.skinObjs, f)
            end
        end
    else
        ringInto(H, r, n, 0, 0.80, th, C.acc, 62, false)
    end

    for i = 1, 4 do
        local CF = Instance.new("Frame")
        CF.AnchorPoint = Vector2.new(0.5, 0.5)
        CF.Size = UDim2.fromOffset(18, 18)
        CF.BackgroundTransparency = 1
        CF.BorderSizePixel = 0
        CF.ZIndex = 64
        CF.Parent = Root
        local a = Instance.new("Frame")
        a.Size = UDim2.fromOffset(12, 2)
        a.Position = UDim2.fromOffset(0, 0)
        a.BackgroundColor3 = C.acc
        a.BorderSizePixel = 0
        a.ZIndex = 65
        a.Parent = CF
        local b = Instance.new("Frame")
        b.Size = UDim2.fromOffset(2, 12)
        b.Position = UDim2.fromOffset(0, 0)
        b.BackgroundColor3 = C.acc
        b.BorderSizePixel = 0
        b.ZIndex = 65
        b.Parent = CF
        table.insert(P.corners, CF)
        table.insert(P.skinObjs, CF)
    end

    local Cross = Instance.new("Frame")
    Cross.AnchorPoint = Vector2.new(0.5, 0.5)
    Cross.Size = UDim2.fromOffset(24, 24)
    Cross.BackgroundTransparency = 1
    Cross.BorderSizePixel = 0
    Cross.ZIndex = 66
    Cross.Parent = Root
    for i = 1, 4 do
        local ln = Instance.new("Frame")
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BackgroundColor3 = C.acc
        ln.BorderSizePixel = 0
        ln.ZIndex = 67
        ln.Parent = Cross
        if i <= 2 then
            ln.Size = UDim2.fromOffset(7, 1)
            ln.Position = UDim2.new(0.5, (i == 1) and -8 or 8, 0.5, 0)
        else
            ln.Size = UDim2.fromOffset(1, 7)
            ln.Position = UDim2.new(0.5, 0, 0.5, (i == 3) and -8 or 8)
        end
    end
    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(0.5, 0, 0.5, 0)
    dot.Size = UDim2.fromOffset(2, 2)
    dot.BackgroundColor3 = C.acc
    dot.BorderSizePixel = 0
    dot.ZIndex = 68
    dot.Parent = Cross
    corner(dot, 999)
    P.cross = Cross

    local Tag = label(Root, "", 10, C.acc, 68, true)
    Tag.AnchorPoint = Vector2.new(0.5, 0)
    Tag.Size = UDim2.fromOffset(240, 18)
    Tag.TextTransparency = 1
    P.nameTag = Tag
end
-- ===== 优越 第 08 / 21 段 =====
-- 九、锁定动画状态机 / 单一 RenderStep 视觉驱动
function P.LockTick(dt)
    local L = P.lock
    local b = P.best
    local allow = P.TriggerAllowed()
    local key = (allow and b) and b.key or nil
    if P.previewUntil and os.clock() < P.previewUntil then
        key = "预览"
    end
    local dur = (P.states.lockTime or 25) / 100
    local shrink = (P.states.shrink or 82) / 100
    L.switchCd = math.max(0, L.switchCd - dt)
    if L.state == "idle" then
        P.ringScale = P.ringScale + (1 - P.ringScale) * math.min(1, dt * 10)
        if key then
            L.state, L.t, L.key, L.held = "locking", 0, key, 0
        end
    elseif L.state == "locking" then
        L.t = L.t + dt
        local u = clamp(L.t / math.max(0.05, dur), 0, 1)
        P.ringScale = 1 - (1 - shrink) * easeOut(u)
        if u >= 1 then
            L.state, L.held = "locked", 0
        end
    elseif L.state == "locked" then
        L.held = L.held + dt
        P.ringScale = shrink
        if not key then
            L.state, L.t = "releasing", 0
        elseif key ~= L.key
            and L.held >= (P.states.minLock or 35) / 100
            and L.switchCd <= 0 then
            L.state, L.key = "locking", key
            L.t = dur * 0.55
            L.switchCd = (P.states.switchCd or 40) / 100
        end
    elseif L.state == "releasing" then
        L.t = L.t + dt
        local u = clamp(L.t / 0.22, 0, 1)
        P.ringScale = shrink + (1 - shrink) * u
        if u >= 1 then
            L.state, L.key = "idle", nil
        end
    end
end

function P.StepVisual(dt)
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2
    local show = P.states.showRing
    P.ringSpin = (P.ringSpin + (P.states.spin or 55) * dt) % 360
    if P.holder then
        P.holder.Visible = show
        P.holder.Position = UDim2.new(0, cx, 0, cy)
        P.holder.Rotation = P.ringSpin
    end
    if P.holder2 then
        P.holder2.Visible = show
        P.holder2.Position = UDim2.new(0, cx, 0, cy)
        P.holder2.Rotation = -P.ringSpin * 0.7
    end
    if P.holderScale then
        P.holderScale.Scale = P.ringScale
    end

    local dur = (P.states.lockTime or 25) / 100
    local L = P.lock
    local locked = (L.state == "locked" or L.state == "locking")
    local u = 0
    if L.state == "locking" then
        u = easeOut(clamp(L.t / math.max(0.05, dur), 0, 1))
    elseif L.state == "locked" then
        u = 1
    elseif L.state == "releasing" then
        u = 1 - clamp(L.t / 0.22, 0, 1)
    end
    for _, f in ipairs(P.gapSegs) do
        f.Visible = show and u > 0.02
        f.BackgroundTransparency = 1 - u
    end

    local r = P.states.radius or 130
    local cd = P.states.cornerDist or 14
    local dist = r + cd - u * (cd + 12)
    for i, cf in ipairs(P.corners) do
        local a = math.rad(45 + (i - 1) * 90)
        cf.Visible = show and P.states.cornerOn
        cf.Position = UDim2.new(0, cx + math.cos(a) * dist, 0,
            cy + math.sin(a) * dist)
        cf.Rotation = 45 + (i - 1) * 90 + P.ringSpin * 0.15
    end

    if P.cross then
        P.cross.Visible = show and P.states.centerDot
        local target = P.crossTarget or Vector2.new(cx, cy)
        if not P.crossPos then
            P.crossPos = Vector2.new(cx, cy)
        end
        local k = clamp(1 - math.exp(-(P.states.crossLerp or 25) / 100 * 20 * dt), 0, 1)
        P.crossPos = P.crossPos:Lerp(target, k)
        P.cross.Position = UDim2.new(0, P.crossPos.X, 0, P.crossPos.Y)
        P.cross.Rotation = u * 45
    end

    if P.nameTag then
        local b = P.best
        local nm = (locked and b) and (b.name .. "   " .. fmt(b.dist) .. "m") or ""
        P.nameTag.Text = nm
        P.nameTag.Visible = show and locked and P.states.showName and nm ~= ""
        P.nameTag.Position = UDim2.new(0, cx, 0,
            cy + r * 0.32 + (1 - u) * 12)
        P.nameTag.TextTransparency = 1 - u
    end
end
-- ===== 优越 第 09 / 21 段 =====
-- 十、玩家扫描 / NPC 全 Model 兜底 / 候选合并 / 选目标策略
function P.ScanPlayers()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local ch = p.Character
            local root = ch:FindFirstChild("HumanoidRootPart")
            if root then
                table.insert(out, {
                    key = "P:" .. p.Name, name = p.Name, model = ch,
                    root = root, head = ch:FindFirstChild("Head"),
                    torso = ch:FindFirstChild("UpperTorso"),
                    hum = ch:FindFirstChildOfClass("Humanoid"),
                    kind = "玩家", player = p,
                })
            end
        end
    end
    P.playerCands = out
end
function P.ScanModels()
    local out, seen = {}, {}
    pcall(function()
        for _, m in ipairs(workspace:GetDescendants()) do
            if m:IsA("Model") then
                local sub = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character and m:IsDescendantOf(p.Character) then
                        sub = true
                        break
                    end
                end
                if not sub and not Players:GetPlayerFromCharacter(m) then
                    local hum = m:FindFirstChildOfClass("Humanoid")
                    local part = m.PrimaryPart
                        or m:FindFirstChild("HumanoidRootPart")
                        or m:FindFirstChildOfClass("BasePart")
                    if part and not seen[part] then
                        seen[part] = true
                        table.insert(out, {
                            key = "M:" .. tostring(m.Name) .. ":" .. tostring(#out),
                            name = (m.Name ~= "" and m.Name) or "未命名Model",
                            model = m, root = part,
                            head = m:FindFirstChild("Head"),
                            torso = m:FindFirstChild("UpperTorso"),
                            hum = hum,
                            kind = hum and "NPC" or "未知",
                        })
                    end
                end
            end
        end
    end)
    table.sort(out, function(a, b)
        local da = (a.root.Position - Camera.CFrame.Position).Magnitude
        local db = (b.root.Position - Camera.CFrame.Position).Magnitude
        return da < db
    end)
    local cap = P.states.npcMax or 60
    if #out > cap then
        local t = {}
        for i = 1, cap do
            t[i] = out[i]
        end
        out = t
    end
    P.npcCands = out
end
function P.AimPart(c)
    local m = P.states.part or 1
    if m == 2 and c.head then
        return c.head
    elseif m == 3 and c.torso then
        return c.torso
    elseif m == 4 then
        return c.root
    end
    return c.head or c.torso or c.root
end
function P.PickBest()
    local list = {}
    for _, c in ipairs(P.playerCands or {}) do
        table.insert(list, c)
    end
    if P.states.npcOn then
        for _, c in ipairs(P.npcCands or {}) do
            if P.states.npcUnknown or c.kind ~= "未知" then
                table.insert(list, c)
            end
        end
    end
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2
    local r = P.states.radius or 130
    local hy = (P.states.hysteresis or 6) / 100
    local inR = r * (1 - hy * 0.04)
    local outR = r * (1 + hy * 0.06)
    local cands, inCount = {}, 0
    for _, c in ipairs(list) do
        local ok = (c.root and c.root.Parent) and true or false
        if ok and P.states.ignoreDead and c.hum and c.hum.Health <= 0 then
            ok = false
        end
        if ok and P.states.npcAliveOnly and c.kind == "NPC"
            and c.hum and c.hum.Health <= 0 then
            ok = false
        end
        if ok and P.states.teamCheck and c.player and LP.Team
            and c.player.Team == LP.Team and not c.player.Neutral then
            ok = false
        end
        if ok and P.states.friendCheck and c.player then
            local fr = false
            pcall(function()
                fr = LP:IsFriendsWith(c.player.UserId)
            end)
            if fr then
                ok = false
            end
        end
        if ok then
            local part = P.AimPart(c)
            local sp, on = Camera:WorldToViewportPoint(part.Position)
            c.part, c.screen = part, Vector2.new(sp.X, sp.Y)
            c.dist = (part.Position - Camera.CFrame.Position).Magnitude
            c.onScreen = on and sp.Z > 0
            local dx, dy = sp.X - cx, sp.Y - cy
            c.sd = math.sqrt(dx * dx + dy * dy)
            c.inCircle = c.onScreen
                and c.sd <= (P.lock.state == "idle" and inR or outR)
            if c.inCircle then
                inCount = inCount + 1
            end
            c.vel = Vector3.new(0, 0, 0)
            pcall(function()
                c.vel = part.AssemblyLinearVelocity
            end)
            if c.onScreen and (not P.states.onlyInCircle or c.inCircle) then
                table.insert(cands, c)
            end
        end
    end
    local st = P.states.strategy or 1
    table.sort(cands, function(a, b)
        if st == 1 then
            return a.dist < b.dist
        elseif st == 2 then
            return a.sd < b.sd
        elseif st == 3 then
            return (a.hum and a.hum.Health or 1e9) < (b.hum and b.hum.Health or 1e9)
        end
        return (a.hum and a.hum.Health or 0) > (b.hum and b.hum.Health or 0)
    end)
    P.cands, P.inCircleCount, P.best = cands, inCount, cands[1]
    if P.manualKey then
        for _, c in ipairs(cands) do
            if c.key == P.manualKey then
                P.best = c
                break
            end
        end
    end
end
-- ===== 优越 第 10 / 21 段 =====
-- 十一、触发 / 三档锁定 / 高亮 / 目标列表 / 分发 / 自检
function P.TriggerAllowed()
    local t = P.states.trigger or 1
    local b = P.best
    if t == 1 then
        return b ~= nil and b.inCircle
    elseif t == 2 then
        return P.manualKey ~= nil and b ~= nil
    elseif t == 3 then
        return P.holdKey and b ~= nil
    end
    return P.manualLock and b ~= nil
end
function P.ClearHL()
    for _, h in pairs(P.highlights) do
        pcall(function()
            h:Destroy()
        end)
    end
    P.highlights = {}
end
function P.SetHL(c)
    if P.hlKey == c.key then
        return
    end
    P.ClearHL()
    P.hlKey = c.key
    pcall(function()
        local h = Instance.new("Highlight")
        h.Name = "YY_HL"
        h.FillTransparency = 1
        h.OutlineColor = C.acc
        h.Parent = c.model
        pcall(function()
            h.DepthMode = Enum.HighlightDepthMode.Occluded
        end)
        P.highlights[c.key] = h
    end)
end
function P.StepAim(dt)
    local b = P.best
    local allow = P.TriggerAllowed()
    local tier = P.states.tier or 1
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local center = Vector2.new(vp2.X / 2, vp2.Y / 2)
    P.crossTarget = (tier == 2 and b and allow) and b.screen or center
    if tier == 3 and P.states.cameraTier and b and allow then
        local lead = (P.states.lead or 0) / 100
        local aim = b.part.Position + (b.vel or Vector3.new(0, 0, 0)) * lead
        local alpha = clamp(1 - math.exp(-(P.states.smooth or 12) * dt), 0, 1)
        pcall(function()
            local look = CFrame.lookAt(Camera.CFrame.Position, aim)
            Camera.CFrame = Camera.CFrame:Lerp(look, alpha)
        end)
    end
    if P.states.showHL and b and allow then
        P.SetHL(b)
    else
        P.ClearHL()
        P.hlKey = nil
    end
end
function P.BuildList(parent, n)
    for i = 1, 14 do
        local B = button(parent, "-", 23)
        B.Size = UDim2.new(1, -4, 0, 28)
        B.LayoutOrder = n + i
        B.TextXAlignment = Enum.TextXAlignment.Left
        B.TextSize = 9
        local idx = i
        B.Activated:Connect(function()
            local c = P.cands[idx]
            if not c then
                return
            end
            P.manualKey = c.key
            P.toast("已选 " .. c.name .. " (" .. c.kind .. ")")
            copy(c.name, c.kind)
        end)
        P.listRows[i] = B
    end
    return n + 14
end
function P.RefreshList()
    for i, B in ipairs(P.listRows) do
        if B and B.Parent then
            local c = P.cands[i]
            if c then
                B.Text = "  " .. c.name .. "  |  " .. c.kind
                    .. "  |  " .. fmt(c.dist) .. "m"
                    .. (c.inCircle and "  |  圈内" or "")
                B.TextColor3 = c.inCircle and C.acc or C.text
            else
                B.Text = "  -"
                B.TextColor3 = C.sub
            end
        end
    end
    local npcN, unkN = #(P.npcCands or {}), 0
    for _, c in ipairs(P.npcCands or {}) do
        if c.kind == "未知" then
            unkN = unkN + 1
        end
    end
    P.npcUnknownCount = unkN
    P.SetInfo("i_npc", tostring(npcN) .. " / " .. tostring(unkN)
        .. " / " .. tostring(P.states.npcMax or 60))
end
function P.RefreshInfo()
    local b = P.best
    P.SetInfo("i_target", b and (b.name .. " (" .. b.kind .. ")") or "无")
    P.SetInfo("i_cands", tostring(#(P.cands or {})) .. " / "
        .. tostring(P.inCircleCount or 0) .. " / "
        .. tostring(#(P.npcCands or {})))
    P.SetInfo("i_state", P.lock.state)
    P.SetInfo("i_fps", tostring(P.fps) .. " / " .. tostring(P.pingMs) .. "ms")
    local rp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local pos = rp and rp.Position or Vector3.new(0, 0, 0)
    P.SetInfo("i_pos", tostring(math.floor(pos.X)) .. ", "
        .. tostring(math.floor(pos.Y)) .. ", " .. tostring(math.floor(pos.Z)))
    P.SetInfo("i_job", tostring(game.JobId):sub(1, 18))
    P.SetInfo("i_skin", tostring(P.SKINS[P.states.skin or 1]) .. " / "
        .. tostring(P.TIERS[P.states.tier or 1]))
    P.SetInfo("i_lock", P.lock.key and (tostring(P.lock.key) .. " / "
        .. fmt(b and b.dist or 0) .. "m") or "无")
    if P.StatusLabel and P.StatusLabel.Parent then
        P.StatusLabel.Text = tostring(P.SKINS[P.states.skin or 1])
            .. "  |  " .. tostring(P.TIERS[P.states.tier or 1])
            .. "  |  " .. P.lock.state
            .. "  |  候选 " .. tostring(#(P.cands or {}))
            .. "  |  李佳 (yuh5710t)"
    end
    if P.TechLabel and P.TechLabel.Parent then
        P.TechLabel.Text = "FPS " .. tostring(P.fps) .. "  Ping " .. tostring(P.pingMs)
    end
end
-- ===== 优越 第 11 / 21 段 =====
-- 十二、分发 / 输入 / 主循环 / 卸载 / 启动 / 错误兜底
function P.Apply(key, val, lab)
    P.states[key] = val
    if key == "skin" or key == "radius" or key == "lineW"
        or key == "segCount" or key == "gapDeg" then
        P.BuildRing()
    end
    if key == "tier" and val == 3 and not P.states.cameraTier then
        P.toast("镜头档需先开「镜头档总开关」| 仅自己测试地图")
    end
    if key == "cameraTier" and val == true then
        P.toast("镜头档已启用 | 正式服封号风险, 仅自己测试地图")
    end
    if key == "lockNearest" then
        P.manualKey = P.best and P.best.key or nil
        P.toast(P.manualKey and "已锁定最近" or "无目标")
    elseif key == "unlockNow" then
        P.manualKey, P.manualLock = nil, false
        P.lock.state, P.lock.key = "releasing", nil
        P.lock.t = 0
    elseif key == "copyBest" then
        copy(P.best and P.best.name or "无", "目标名")
    elseif key == "previewLock" then
        P.lock.state, P.lock.t = "locking", 0
        P.lock.key = P.best and P.best.key or "预览"
        P.previewUntil = os.clock() + 0.9
    elseif key == "rescanNPC" then
        P.ScanModels()
        P.PickBest()
        P.toast("Model 重扫完成 | " .. tostring(#(P.npcCands or {})))
    elseif key == "copyNPCList" then
        local t = {}
        for i, c in ipairs(P.npcCands or {}) do
            if i <= 60 then
                table.insert(t, c.name .. " [" .. c.kind .. "]")
            end
        end
        copy(table.concat(t, "\n"), "NPC名单")
    elseif key == "previewSkin" then
        local n = (P.states.skin or 1) % 8 + 1
        P.states.skin = n
        P.BuildRing()
        local ui = P.rowObjs["skin"]
        if ui and ui.btn and ui.btn.Parent then
            ui.btn.Text = tostring(P.SKINS[n])
        end
        P.toast("形状 " .. tostring(n) .. " / 8 : " .. tostring(P.SKINS[n]))
    elseif key == "selfCheck" then
        local msg = "自检 条目:" .. tostring(#P.items)
            .. " 形状:" .. tostring(P.SKINS[P.states.skin or 1])
            .. " 档位:" .. tostring(P.states.tier or 1)
            .. " 候选:" .. tostring(#(P.cands or {}))
            .. " NPC:" .. tostring(#(P.npcCands or {}))
            .. " 状态:" .. P.lock.state
        P.toast(msg)
    elseif key == "copyJobId" then
        copy(game.JobId, "JobId")
    elseif key == "minimizeNow" then
        P.minimize()
    elseif key == "resetPos" then
        Win.Position = UDim2.new(0.5, 0, 0.5, 0)
    elseif key == "resetAim" then
        P.manualKey, P.manualLock, P.holdKey = nil, false, false
        P.crossTarget = nil
        P.toast("准星与手动锁已复位")
    elseif key == "unload" then
        P.Unload()
    end
end
addConn(UIS.InputBegan, function(inp, gpe)
    if gpe then
        return
    end
    if inp.KeyCode == Enum.KeyCode.RightAlt then
        P.holdKey = true
    end
    if inp.KeyCode == Enum.KeyCode.F and P.states.trigger == 4 then
        P.manualLock = not P.manualLock
        P.toast(P.manualLock and "F 锁定开" or "F 锁定关")
    end
end)
addConn(UIS.InputEnded, function(inp)
    if inp.KeyCode == Enum.KeyCode.RightAlt then
        P.holdKey = false
    end
end)
addConn(RunService.Heartbeat, function(dt)
    P.scanAcc = P.scanAcc + dt
    if P.scanAcc >= 0.15 then
        P.ScanPlayers()
        P.PickBest()
        P.RefreshList()
        P.scanAcc = 0
    end
    P.npcAcc = P.npcAcc + dt
    if P.npcAcc >= (P.states.npcScan or 6) / 10 then
        if P.states.npcOn then
            P.ScanModels()
        end
        P.npcAcc = 0
    end
    P.fpsAcc, P.fpsFrames = P.fpsAcc + dt, P.fpsFrames + 1
    if P.fpsAcc >= 0.8 then
        P.fps = math.floor(P.fpsFrames / P.fpsAcc + 0.5)
        P.fpsAcc, P.fpsFrames = 0, 0
    end
    P.pingAcc = P.pingAcc + dt
    if P.pingAcc >= 1.2 then
        pcall(function()
            P.pingMs = math.floor(LP:GetNetworkPing() * 1000)
        end)
        P.pingAcc = 0
    end
    P.RefreshInfo()
end)
RunService:BindToRenderStep("YY_Ring",
    Enum.RenderPriority.Camera.Value - 1, function(dt)
        dt = dt or 1 / 60
        pcall(function()
            P.LockTick(dt)
            P.StepVisual(dt)
            P.StepAim(dt)
        end)
    end)
function P.Unload()
    pcall(function()
        RunService:UnbindFromRenderStep("YY_Ring")
    end)
    for _, c in ipairs(P.conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    P.ClearHL()
    if P.Screen then
        pcall(function()
            P.Screen:Destroy()
        end)
    end
    GENV.YouYue = nil
end-- ===== 优越 第 12 / 21 段 =====
local function showError(err)
    pcall(function()
        local G = Instance.new("ScreenGui")
        G.Name = "YY_Error"
        G.ResetOnSpawn = false
        G.DisplayOrder = 999
        G.Parent = LP:FindFirstChildOfClass("PlayerGui") or CoreGui
        local F = Instance.new("Frame")
        F.AnchorPoint = Vector2.new(0.5, 0.5)
        F.Position = UDim2.new(0.5, 0, 0.5, 0)
        F.Size = UDim2.fromOffset(320, 104)
        F.BackgroundColor3 = C.surface
        F.BorderSizePixel = 0
        F.Parent = G
        local L = Instance.new("TextLabel")
        L.Size = UDim2.new(1, -24, 1, -24)
        L.Position = UDim2.fromOffset(12, 12)
        L.BackgroundTransparency = 1
        L.Text = "优越启动异常\n" .. tostring(err):sub(1, 100)
            .. "\n李佳 (yuh5710t)"
        L.TextColor3 = C.bad
        L.TextSize = 11
        L.Font = FONT
        L.TextWrapped = true
        L.TextScaled = false
        L.Parent = F
        task.delay(8, function()
            if G then
                G:Destroy()
            end
        end)
    end)
end
function P.Start()
    local ok, err = pcall(function()
        P.BuildRing()
        P.ScanPlayers()
        if P.states.npcOn then
            P.ScanModels()
        end
        P.PickBest()
        P.ShowCategory(1)
        Win.Visible = true
        P.RefreshList()
    end)
    if not ok then
        showError(err)
    end
end
-- 启动已移至最终段 (覆盖全部完成后)

-- ============================================================
-- 优越 · 扩展层 1/10 : 12 标签 / 8 形状 / 5 动画 / 11 预设 / 判定中心
-- ============================================================
P.cats = {
    "目标", "圆圈", "锁定模式", "锁定档位",
    "判定中心", "视觉功效", "角色功效", "世界功效",
    "NPC", "信息", "预设", "设置",
}
P.SKINS = { "缺口弧环", "双弧反向", "分段刻度", "收缩合拢",
            "三层同心", "四象限", "螺旋阶梯", "雷达扫扇" }
P.STRATS = { "最近距离", "中心优先", "最低血量", "最高血量",
             "最快移动", "最慢移动", "正对角度", "威胁最高",
             "轮换轮询", "随机抽取" }
P.ANIMS = { "合拢", "脉冲", "分段点亮", "角标收束", "双层错位" }
P.PRESETS = { "极简纸感", "精密工艺", "华丽全效", "广域软锁",
              "狙击硬锁", "近战快切", "团战过滤", "NPC清场",
              "练枪信息", "全判定严格", "恢复默认" }
P.fx, P.grads, P.fxParts, P.ringExtra = {}, {}, {}, {}
P.judge = { pass = 0, deny = 0, reasons = {}, top = "无" }
P.fxLevel = 2
P.roundRobin, P.randSeed = 0, 1
for _, it in ipairs(P.items) do
    if it.key == "skin" then
        it.options = P.SKINS
    elseif it.key == "strategy" then
        it.options = P.STRATS
    end
end
local R2 = P.Register

R2("toggle", "judgeLOS", "遮挡判定(不穿墙)", 5, true, "Raycast")
R2("slider", "fovCone", "视野锥角", 5, 120, "度", { min = 10, max = 180 })
R2("slider", "angMax", "最大偏角", 5, 90, "度", { min = 5, max = 180 })
R2("slider", "distMax", "距离上限", 5, 400, "stud", { min = 50, max = 1000 })
R2("slider", "distMin", "距离下限", 5, 0, "stud", { min = 0, max = 200 })
R2("slider", "hpMin", "血量下限", 5, 0, "%", { min = 0, max = 100 })
R2("slider", "hpMax", "血量上限", 5, 100, "%", { min = 0, max = 100 })
R2("slider", "spdMin", "速度阈值", 5, 0, "stud/s", { min = 0, max = 100 })
R2("toggle", "airOnly", "只要空中目标", 5, false, "")
R2("toggle", "groundOnly", "只要地面目标", 5, false, "")
R2("toggle", "playersOnly", "只要玩家", 5, false, "")
R2("toggle", "npcOnly", "只要NPC", 5, false, "")
R2("toggle", "unknownOnly", "只要未知Model", 5, false, "")
R2("toggle", "friendOnly", "只要好友", 5, false, "")
R2("toggle", "enemyOnly", "只要敌对", 5, false, "")
R2("toggle", "threatScore", "威胁评分排序", 5, false, "")
R2("slider", "wDist", "权重·距离", 5, 30, "", { min = 0, max = 100 })
R2("slider", "wHP", "权重·残血", 5, 30, "", { min = 0, max = 100 })
R2("slider", "wSpd", "权重·速度", 5, 20, "", { min = 0, max = 100 })
R2("slider", "wAng", "权重·正对", 5, 20, "", { min = 0, max = 100 })
R2("toggle", "blockedDeny", "被挡则淘汰", 5, true, "")
R2("toggle", "judgeLog", "判定日志", 5, true, "状态条统计")
R2("toggle", "denyDeadStrict", "死亡严格淘汰", 5, true, "")
R2("slider", "switchJitter", "抖动抑制", 5, 12, "%", { min = 0, max = 50 })
R2("info", "i_pass", "通过 / 淘汰", 5, 0, "0 / 0")
R2("info", "i_topReason", "首要淘汰原因", 5, 0, "无")
R2("info", "i_bestAng", "最优 角度/遮挡/威胁", 5, 0, "--")
R2("button", "judgeReport", "复制判定报告", 5, false, "逐项")
R2("button", "forceRescan", "强制全量重扫", 5, false, "玩家+NPC")
-- ===== 优越 第 13 / 21 段 =====
-- 优越 · 扩展层 2/10 : 视觉功效 26 项 + 角色功效 28 项 (全部真读真写)
R2("select", "anim", "锁定动画", 6, 1, "5 套", { options = P.ANIMS })
R2("select", "fxLevel", "外观强度", 6, 2, "极简/精密/华丽", { options = { "极简", "精密", "华丽" } })
R2("toggle", "glassUI", "玻璃卡底", 6, true, "斜向渐变")
R2("toggle", "gradBorder", "流动渐变描边", 6, true, "四边细线")
R2("toggle", "sweepOn", "极慢扫光", 6, true, "")
R2("toggle", "dustOn", "星尘", 6, true, "16 颗")
R2("toggle", "glowOn", "辉光呼吸", 6, true, "底部三层")
R2("toggle", "scanOn", "扫描线", 6, false, "8 条")
R2("toggle", "linkLine", "目标屏幕连线", 6, false, "中心→目标")
R2("toggle", "boxESP", "目标方框", 6, false, "最多 6 个")
R2("toggle", "hpBar", "目标血条", 6, false, "方框下方")
R2("toggle", "velVec", "速度向量", 6, false, "")
R2("toggle", "headMark", "头部标记", 6, false, "")
R2("slider", "multiMark", "多目标标记数", 6, 3, "1-6", { min = 1, max = 6 })
R2("toggle", "predictOn", "轨迹预测点", 6, false, "")
R2("slider", "predictN", "预测点数", 6, 5, "1-8", { min = 1, max = 8 })
R2("slider", "predictStep", "预测步长", 6, 12, "秒 x100", { min = 2, max = 40 })
R2("toggle", "fanOn", "FOV 扇形", 6, false, "24 段")
R2("slider", "fanDeg", "扇形角度", 6, 60, "度", { min = 10, max = 180 })
R2("toggle", "distArc", "距离弧", 6, false, "")
R2("toggle", "threatColor", "威胁染色", 6, true, "")
R2("slider", "crossSize", "准星尺寸", 6, 24, "px", { min = 8, max = 60 })
R2("slider", "crossBack", "准星回中速度", 6, 25, "", { min = 1, max = 100 })
R2("slider", "pulseAmp", "锁定脉冲幅度", 6, 8, "%", { min = 0, max = 30 })
R2("button", "cycleSkin", "逐套预览 8 形状", 6, false, "循环")
R2("button", "copyVisual", "复制视觉配置", 6, false, "")
R2("slider", "Speed", "移动速度", 7, 16, "WalkSpeed", { min = 1, max = 200 })
R2("slider", "JumpPower", "跳跃力", 7, 50, "", { min = 1, max = 200 })
R2("toggle", "InfJump", "无限跳", 7, false, "JumpRequest")
R2("toggle", "DoubleJump", "二段跳", 7, false, "空中再跳")
R2("toggle", "Fly", "飞行", 7, false, "持续升力")
R2("slider", "FlySpeed", "飞行速度", 7, 40, "", { min = 1, max = 150 })
R2("toggle", "LowGravity", "低重力", 7, false, "重力减半")
R2("toggle", "ZeroGravity", "无重力", 7, false, "")
R2("slider", "Gravity", "重力值(0=不接管)", 7, 0, "", { min = 0, max = 400 })
R2("toggle", "Noclip", "穿墙", 7, false, "CanCollide")
R2("toggle", "AntiFling", "防甩飞", 7, true, "速度钳制")
R2("toggle", "AntiVoid", "防掉空", 7, true, "")
R2("toggle", "NoFall", "防摔落", 7, true, "")
R2("toggle", "AntiStun", "防击晕", 7, true, "")
R2("toggle", "AntiSit", "防坐下", 7, true, "")
R2("toggle", "NoSlow", "防减速", 7, false, "")
R2("toggle", "Invincible", "钳血无敌", 7, false, "不换Humanoid")
R2("toggle", "AutoHeal", "自动回血", 7, false, "")
R2("slider", "HealRate", "回血速度", 7, 5, "HP/s", { min = 1, max = 50 })
R2("toggle", "Invisible", "隐身", 7, false, "本地透明")
R2("slider", "InvisAlpha", "隐身透明度", 7, 85, "%", { min = 0, max = 100 })
R2("toggle", "AutoJump", "自动跳跃", 7, false, "")
R2("toggle", "Glide", "滑翔", 7, false, "下落减速")
R2("toggle", "Spin", "旋转", 7, false, "")
R2("slider", "SpinSpeed", "旋转速度", 7, 30, "度/秒", { min = 1, max = 180 })
R2("toggle", "Dash", "冲刺", 7, false, "短时提速")
R2("slider", "DashPower", "冲刺倍率", 7, 40, "", { min = 1, max = 120 })
R2("toggle", "SpeedLock", "速度锁定", 7, false, "每帧钳制")
R2("toggle", "JumpHeal", "落地补气", 7, false, "落地清下落")

-- 优越 · 扩展层 3/10 : 世界 / NPC / 信息 / 预设 / 设置 / 各页补强
R2("slider", "ClockTime", "时间", 8, 12, "", { min = 0, max = 24 })
R2("button", "DayTime", "白天", 8, false, "ClockTime=12")
R2("button", "NightTime", "黑夜", 8, false, "ClockTime=0")
R2("button", "Dusk", "黄昏", 8, false, "ClockTime=18")
R2("slider", "Brightness", "亮度", 8, 100, "", { min = 0, max = 200 })
R2("slider", "FogEnd", "雾距离", 8, 100, "", { min = 10, max = 1000 })
R2("slider", "Ambient", "环境光", 8, 50, "", { min = 0, max = 100 })
R2("toggle", "FullBright", "全亮", 8, false, "无阴影")
R2("toggle", "GlobalShadows", "全局阴影", 8, true, "")
R2("toggle", "DayCycle", "昼夜循环", 8, false, "")
R2("toggle", "Rain", "雨(本地)", 8, false, "24 粒子")
R2("toggle", "Snow", "雪(本地)", 8, false, "24 粒子")
R2("slider", "VoidY", "虚空高度", 8, 60, "", { min = 10, max = 300 })
R2("slider", "SafeY", "安全高度", 8, 60, "", { min = 10, max = 300 })
R2("button", "SavePos", "保存位置", 8, false, "")
R2("button", "LoadPos", "回到保存点", 8, false, "")
R2("button", "SpawnTp", "回出生点", 8, false, "")
R2("toggle", "npcHL", "NPC 高亮", 9, false, "")
R2("toggle", "npcUnknownMark", "未知标色", 9, true, "")
R2("slider", "npcDistMax", "NPC 距离上限", 9, 300, "", { min = 20, max = 1000 })
R2("toggle", "npcAliveOnly", "NPC 过滤死亡", 9, true, "")
R2("slider", "npcMax", "NPC 上限", 9, 80, "", { min = 10, max = 200 })
R2("button", "copyNPCDetail", "复制NPC详情", 9, false, "名/型/距/血")
R2("info", "i_npc2", "NPC / 未知 / 通过", 9, 0, "0 / 0 / 0")
R2("button", "rescanNPCOnly", "只重扫 NPC", 9, false, "")
R2("info", "i_net", "网速 ↓↑ KB/s", 10, 0, "-- / --")
R2("info", "i_phys", "物理 ↓↑ KB/s", 10, 0, "-- / --")
R2("info", "i_mem", "内存 / 玩家数", 10, 0, "-- / --")
R2("info", "i_ids", "PlaceId / UserId", 10, 0, "--")
R2("info", "i_age", "账号年龄 / 服务时长", 10, 0, "--")
R2("info", "i_selfHP", "自身 HP / 速度", 10, 0, "--")
R2("info", "i_coord", "坐标", 10, 0, "--")
R2("info", "i_counts", "条目 / 形状 / 动画", 10, 0, "--")
R2("button", "copyAllInfo", "复制全部信息", 10, false, "")
R2("button", "copyJobId2", "复制 JobId", 10, false, "")
R2("button", "selfCheck2", "全量功能自检", 10, false, "逐项")

-- 优越 · 扩展层 3/10 续 : 预设 11 套 / 设置 / 各页补强 (全真实动作)
for i, nm in ipairs(P.PRESETS) do
    R2("button", "preset" .. tostring(i), "预设·" .. nm, 11, false, "一键改多状态")
end
R2("button", "presetCycle", "循环套用全部预设", 11, false, "")
R2("button", "exportCfg", "导出配置", 12, false, "复制到剪贴板")
R2("button", "resetCfg", "恢复默认配置", 12, false, "")
R2("slider", "panelScale", "面板缩放", 12, 100, "%", { min = 55, max = 100 })
R2("slider", "panelAlpha", "面板不透明度", 12, 100, "%", { min = 20, max = 100 })
R2("toggle", "orbPulse", "圆球呼吸", 12, true, "")
R2("button", "minimize2", "最小化成圆球", 12, false, "RightShift")
R2("button", "resetPos2", "面板回中心", 12, false, "")
R2("button", "unload2", "删除优越", 12, false, "连雨雪一起清")
R2("toggle", "toastOn", "Toast 通知", 12, true, "")
R2("info", "i_ver", "版本 / 后端", 12, 0, "优越 / 纯原生")
R2("info", "i_target2", "锁定 角度/距离/血量", 1, 0, "--")
R2("info", "i_target3", "锁定 遮挡/速度/威胁", 1, 0, "--")
R2("info", "i_state2", "动画 / 形状 / 档位", 1, 0, "--")
R2("button", "copyTargetDetail", "复制目标详情", 1, false, "")
R2("slider", "innerGap", "内外环间距", 2, 12, "px", { min = 4, max = 40 })
R2("slider", "segLen", "弧段长度比", 2, 72, "%", { min = 20, max = 100 })
R2("slider", "gapFillTime", "缺口补合时长", 2, 25, "秒x100", { min = 8, max = 80 })
R2("slider", "tierCount", "同心层数", 2, 3, "1-5", { min = 1, max = 5 })
R2("toggle", "multiPoll", "多目标轮询", 3, false, "")
R2("slider", "pollEvery", "轮询间隔", 3, 60, "秒x100", { min = 10, max = 300 })
R2("slider", "unlockDelay", "解除延迟", 3, 22, "秒x100", { min = 0, max = 150 })
R2("slider", "triggerDebounce", "触发去抖", 3, 12, "秒x100", { min = 0, max = 100 })
R2("toggle", "cameraFov", "镜头档收窄FOV", 4, false, "")
R2("slider", "cameraFovVal", "FOV目标值", 4, 60, "", { min = 20, max = 100 })
R2("toggle", "cameraReturn", "失焦自动回中", 4, true, "")
R2("slider", "aimAlpha", "镜头插值上限", 4, 85, "%", { min = 5, max = 100 })
-- ===== 优越 第 14 / 21 段 =====
-- 优越 · 扩展层 4/10 : 外观工艺池 (预创建, 运行期只改属性不新建)
local function fxFrame(parent, w, h, z, col, tr)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.fromOffset(w, h)
    f.BackgroundColor3 = col or C.acc
    f.BackgroundTransparency = tr or 0
    f.BorderSizePixel = 0
    f.ZIndex = z or 30
    f.Visible = false
    f.Parent = parent
    return f
end
local function fxGrad(f, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.acc),
        ColorSequenceKeypoint.new(0.5, C.acc2),
        ColorSequenceKeypoint.new(1, C.pale),
    })
    g.Rotation = rot or 0
    g.Parent = f
    table.insert(P.grads, g)
    return g
end
local function pool(parent, n, fn)
    local t = {}
    for i = 1, n do
        t[i] = fn(i)
    end
    return t
end
function P.BuildFx()
    local fx = P.fx
    fx.shadow = fxFrame(Win, 552, 376, 17, C.text, 0.90)
    corner(fx.shadow, 20)
    fx.shadow.Visible = true
    fx.glass = fxFrame(Main, 540, 364, 1, C.white, 0.97)
    fxGrad(fx.glass, 62)
    fx.glass.Visible = true
    fx.topLine = fxFrame(Main, 540, 2, 25, C.acc, 0)
    fxGrad(fx.topLine, 0)
    fx.topLine.Position = UDim2.new(0.5, 0, 0, 44)
    fx.borders = pool(Main, 4, function(i)
        local horizontal = (i <= 2)
        local f = fxFrame(Main, horizontal and 540 or 2,
            horizontal and 2 or 364, 25, C.acc, 0)
        fxGrad(f, 0)
        return f
    end)
    fx.borders[1].Position = UDim2.new(0.5, 0, 0, 1)
    fx.borders[2].Position = UDim2.new(0.5, 0, 1, -1)
    fx.borders[3].Position = UDim2.new(0, 1, 0.5, 0)
    fx.borders[4].Position = UDim2.new(1, -1, 0.5, 0)
    fx.sweep = fxFrame(Main, 90, 520, 2, C.white, 1)
    fx.sweep.Rotation = 18
    local sg = Instance.new("UIGradient")
    sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.acc),
        ColorSequenceKeypoint.new(0.5, C.white),
        ColorSequenceKeypoint.new(1, C.pale),
    })
    sg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.35),
        NumberSequenceKeypoint.new(1, 1),
    })
    sg.Rotation = 90
    sg.Parent = fx.sweep
    fx.dust = pool(Main, 16, function(i)
        local s = 2 + (i % 3)
        local f = fxFrame(Main, s, s, 2,
            ({ C.acc, C.acc2, C.pale })[i % 3 + 1], 0.7)
        corner(f, 999)
        f:SetAttribute("px", 0.06 + ((i * 0.137) % 0.88))
        f:SetAttribute("py", 0.08 + ((i * 0.271) % 0.84))
        f:SetAttribute("ph", i * 0.7)
        return f
    end)
    fx.glow = pool(Win, 3, function(i)
        local f = fxFrame(Win, 200 + i * 26, 200 + i * 26, 1,
            C.acc2, 0.92 + i * 0.02)
        corner(f, 999)
        return f
    end)
    fx.scan = pool(Main, 8, function(i)
        local f = fxFrame(Main, 540, 1, 2, C.acc, 0.94)
        f:SetAttribute("py", (i - 1) * 44)
        return f
    end)
    fx.link = fxFrame(Root, 2, 2, 69, C.acc, 0)
    fx.link.AnchorPoint = Vector2.new(0, 0.5)
    fx.boxes = pool(Root, 6, function()
        local f = fxFrame(Root, 40, 56, 69, C.white, 1)
        local s = Instance.new("UIStroke")
        s.Color = C.acc
        s.Thickness = 1.5
        s.Parent = f
        return f
    end)
    fx.bars = pool(Root, 6, function()
        local bg = fxFrame(Root, 40, 4, 70, C.line, 0)
        local fl = Instance.new("Frame")
        fl.Size = UDim2.fromScale(1, 1)
        fl.BackgroundColor3 = C.good
        fl.BorderSizePixel = 0
        fl.Parent = bg
        bg:SetAttribute("fill", true)
        return bg
    end)
    fx.predict = pool(Root, 8, function()
        local f = fxFrame(Root, 5, 5, 69, C.acc2, 0.3)
        corner(f, 999)
        return f
    end)
    fx.marks = pool(Root, 6, function()
        local f = fxFrame(Root, 10, 10, 70, C.acc, 0)
        corner(f, 999)
        return f
    end)
    fx.heads = pool(Root, 6, function()
        local f = fxFrame(Root, 6, 6, 70, C.warn, 0)
        corner(f, 999)
        return f
    end)
    fx.vels = pool(Root, 6, function()
        local f = fxFrame(Root, 2, 2, 69, C.acc2, 0)
        f.AnchorPoint = Vector2.new(0, 0.5)
        return f
    end)
    fx.fan = pool(Root, 24, function()
        return fxFrame(Root, 3, 3, 61, C.acc2, 0.5)
    end)
    fx.distArc = pool(Root, 24, function()
        return fxFrame(Root, 3, 3, 61, C.pale, 0.5)
    end)
    for i = 1, 24 do
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Size = Vector3.new(0.08, 0.5, 0.08)
        p.Transparency = 1
        p.Parent = workspace
        table.insert(P.fxParts, p)
    end
end
-- ===== 优越 第 15 / 21 段 =====
-- 优越 · 扩展层 5/10 : 8 套圆圈几何 (形状层, 不是配色层)
function P.BuildRing()
    P.ClearRing()
    for _, e in ipairs(P.ringExtra or {}) do
        pcall(function()
            e.obj:Destroy()
        end)
    end
    P.ringExtra = {}
    local r = P.states.radius or 130
    local th = P.states.lineW or 2
    local n = P.states.segCount or 48
    local gap = P.states.gapDeg or 40
    local lenS = (P.states.segLen or 72) / 100
    local ig = P.states.innerGap or 12
    local tiers = P.states.tierCount or 3
    local skin = P.states.skin or 1
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2

    local H = newHolder(r, 60)
    H.Position = UDim2.new(0, cx, 0, cy)
    local us = Instance.new("UIScale")
    us.Parent = H
    P.holder, P.holderScale = H, us

    local function extraHolder(rr, spinMul, colScale)
        local h = newHolder(rr, 60)
        h.Position = UDim2.new(0, cx, 0, cy)
        table.insert(P.ringExtra, { obj = h, spin = spinMul })
        return h
    end
    if skin == 1 then
        ringInto(H, r, n, gap, lenS, th, C.acc, 62, P.states.gapOn)
    elseif skin == 2 then
        ringInto(H, r, n, 0, 0.86, th, C.acc, 62, false, true)
        local H2 = extraHolder(r - ig, -0.7)
        ringInto(H2, r - ig, n, 0, 0.86, th, C.acc2, 62, false, true)
        H2.Rotation = 180
    elseif skin == 3 then
        ringInto(H, r, 12, 0, 0.24, th + 1, C.acc, 62, false)
        if P.states.tickOn then
            for i = 1, 4 do
                local f = arcSeg(H, r, (i - 1) * 90, 18, th + 2, C.acc2, 63)
                table.insert(P.skinObjs, f)
            end
        end
    elseif skin == 4 then
        ringInto(H, r, n, 0, 0.80, th, C.acc, 62, false)
        local H2 = extraHolder(r - ig, 0.35)
        ringInto(H2, r - ig, n, 0, 0.55, th - 1, C.acc2, 62, false)
    elseif skin == 5 then
        ringInto(H, r, n, 0, 0.70, th, C.acc, 62, false)
        for k = 1, math.max(1, tiers - 1) do
            local Hk = extraHolder(r - ig * k, 0.4 + k * 0.25)
            ringInto(Hk, r - ig * k, n, 0, 0.55, th - 1,
                k % 2 == 1 and C.acc2 or C.pale, 62, false)
        end
    elseif skin == 6 then
        for i = 1, 4 do
            local a = (i - 1) * 90 + 45
            local f = arcSeg(H, r, a, (2 * math.pi * r / 4) * 0.78,
                th + 1, i % 2 == 1 and C.acc or C.acc2, 62)
            f.Rotation = a + 90
            table.insert(P.skinObjs, f)
        end
    elseif skin == 7 then
        for i = 1, 24 do
            local a = (i - 1) * 15
            local rr = r - (i % 6) * 4
            local f = arcSeg(H, rr, a, 22, th, C.acc, 62)
            table.insert(P.skinObjs, f)
        end
    else
        ringInto(H, r, n, 0, 0.90, th, C.line, 62, false)
        local H2 = newHolder(r, 61)
        H2.Position = UDim2.new(0, cx, 0, cy)
        P.radarSegs = {}
        for i = 1, 24 do
            local f = arcSeg(H2, r, (i - 1) * 15, 24, th + 1, C.acc, 63)
            table.insert(P.skinObjs, f)
            table.insert(P.radarSegs, f)
        end
        table.insert(P.ringExtra, { obj = H2, spin = 0 })
    end

    for i = 1, 4 do
        local CF = Instance.new("Frame")
        CF.AnchorPoint = Vector2.new(0.5, 0.5)
        CF.Size = UDim2.fromOffset(18, 18)
        CF.BackgroundTransparency = 1
        CF.BorderSizePixel = 0
        CF.ZIndex = 64
        CF.Parent = Root
        local a = Instance.new("Frame")
        a.Size = UDim2.fromOffset(12, 2)
        a.BackgroundColor3 = C.acc
        a.BorderSizePixel = 0
        a.ZIndex = 65
        a.Parent = CF
        local b = Instance.new("Frame")
        b.Size = UDim2.fromOffset(2, 12)
        b.BackgroundColor3 = C.acc
        b.BorderSizePixel = 0
        b.ZIndex = 65
        b.Parent = CF
        table.insert(P.corners, CF)
        table.insert(P.skinObjs, CF)
    end
    local Cross = Instance.new("Frame")
    Cross.AnchorPoint = Vector2.new(0.5, 0.5)
    Cross.Size = UDim2.fromOffset(24, 24)
    Cross.BackgroundTransparency = 1
    Cross.BorderSizePixel = 0
    Cross.ZIndex = 66
    Cross.Parent = Root
    for i = 1, 4 do
        local ln = Instance.new("Frame")
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BackgroundColor3 = C.acc
        ln.BorderSizePixel = 0
        ln.ZIndex = 67
        ln.Parent = Cross
        if i <= 2 then
            ln.Size = UDim2.fromOffset(7, 1)
            ln.Position = UDim2.new(0.5, (i == 1) and -8 or 8, 0.5, 0)
        else
            ln.Size = UDim2.fromOffset(1, 7)
            ln.Position = UDim2.new(0.5, 0, 0.5, (i == 3) and -8 or 8)
        end
    end
    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(0.5, 0, 0.5, 0)
    dot.Size = UDim2.fromOffset(2, 2)
    dot.BackgroundColor3 = C.acc
    dot.BorderSizePixel = 0
    dot.ZIndex = 68
    dot.Parent = Cross
    corner(dot, 999)
    P.cross = Cross
    local Tag = label(Root, "", 10, C.acc, 68, true)
    Tag.AnchorPoint = Vector2.new(0.5, 0)
    Tag.Size = UDim2.fromOffset(240, 18)
    Tag.TextTransparency = 1
    P.nameTag = Tag
end
-- ===== 优越 第 16 / 21 段 =====
-- 优越 · 扩展层 6/10 : 5 套锁定动画 + 圆圈逐帧驱动
function P.StepVisual(dt)
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2
    local show = P.states.showRing
    local anim = P.states.anim or 1
    local amp = (P.states.pulseAmp or 8) / 100
    P.ringSpin = (P.ringSpin + (P.states.spin or 55) * dt) % 360
    if P.holder then
        P.holder.Visible = show
        P.holder.Position = UDim2.new(0, cx, 0, cy)
        P.holder.Rotation = P.ringSpin
    end
    for _, e in ipairs(P.ringExtra or {}) do
        if e.obj then
            e.obj.Visible = show
            e.obj.Position = UDim2.new(0, cx, 0, cy)
            e.obj.Rotation = P.ringSpin * e.spin
        end
    end
    if P.holder2 then
        P.holder2.Visible = show
        P.holder2.Position = UDim2.new(0, cx, 0, cy)
        P.holder2.Rotation = -P.ringSpin * 0.7
    end
    if P.radarSegs then
        local hi = math.floor(P.ringSpin / 15) % 24 + 1
        for i, f in ipairs(P.radarSegs) do
            local d = math.min(math.abs(i - hi), 24 - math.abs(i - hi))
            f.BackgroundColor3 = C.acc
            f.BackgroundTransparency = clamp(d / 8, 0, 1)
        end
    end
    local pulse = 0
    if P.lock.state == "locked" and anim == 2 then
        pulse = math.sin(os.clock() * 7) * amp
    end
    if P.holderScale then
        if anim == 5 then
            P.holderScale.Scale = P.ringScale + pulse * 0.5
        else
            P.holderScale.Scale = P.ringScale + pulse
        end
    end

    local dur = (P.states.lockTime or 25) / 100
    local L = P.lock
    local locked = (L.state == "locked" or L.state == "locking")
    local u = 0
    if L.state == "locking" then
        u = easeOut(clamp(L.t / math.max(0.05, dur), 0, 1))
    elseif L.state == "locked" then
        u = 1
    elseif L.state == "releasing" then
        u = 1 - clamp(L.t / 0.22, 0, 1)
    end
    local fillT = (P.states.gapFillTime or 25) / 100
    for i, f in ipairs(P.gapSegs) do
        if anim == 3 then
            local step = clamp((u * #P.gapSegs - (i - 1)) * 2, 0, 1)
            f.Visible = show and step > 0
            f.BackgroundTransparency = 1 - step
        else
            f.Visible = show and u > 0.02
            f.BackgroundTransparency = 1 - clamp(u / math.max(0.1, fillT / dur), 0, 1)
        end
    end

    local r = P.states.radius or 130
    local cd = P.states.cornerDist or 14
    local dist = r + cd - u * (cd + 12)
    if anim == 4 then
        dist = r + cd - u * (cd + 12) * 1.4
    end
    for i, cf in ipairs(P.corners) do
        local a = math.rad(45 + (i - 1) * 90)
        cf.Visible = show and P.states.cornerOn
        cf.Position = UDim2.new(0, cx + math.cos(a) * dist, 0,
            cy + math.sin(a) * dist)
        cf.Rotation = 45 + (i - 1) * 90 + P.ringSpin * 0.15
        cf.Size = UDim2.fromOffset(18 - u * 6, 18 - u * 6)
    end

    if P.cross then
        local cs = P.states.crossSize or 24
        P.cross.Visible = show and P.states.centerDot
        P.cross.Size = UDim2.fromOffset(cs, cs)
        local target = P.crossTarget or Vector2.new(cx, cy)
        if not P.crossPos then
            P.crossPos = Vector2.new(cx, cy)
        end
        local k = clamp(1 - math.exp(-(P.states.crossBack or 25) / 100 * 20 * dt), 0, 1)
        P.crossPos = P.crossPos:Lerp(target, k)
        P.cross.Position = UDim2.new(0, P.crossPos.X, 0, P.crossPos.Y)
        P.cross.Rotation = (anim == 5) and (u * 90) or (u * 45)
    end

    if P.nameTag then
        local b = P.best
        local nm = (locked and b) and (b.name .. "   " .. fmt(b.dist) .. "m") or ""
        P.nameTag.Text = nm
        P.nameTag.Visible = show and locked and P.states.showName and nm ~= ""
        P.nameTag.Position = UDim2.new(0, cx, 0,
            cy + r * 0.32 + (1 - u) * 12)
        P.nameTag.TextTransparency = 1 - u
    end
    P.FxStep(dt)
end
-- ===== 优越 第 17 / 21 段 =====
-- 优越 · 扩展层 7/10 : 外观工艺逐帧驱动 (极简/精密/华丽 三档)
function P.FxStep(dt)
    local lvl = P.states.fxLevel or 2
    local fx = P.fx or {}
    local t = os.clock()
    P.fxClock = (P.fxClock or 0) + dt
    local seq = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.acc),
        ColorSequenceKeypoint.new(0.5, C.acc2),
        ColorSequenceKeypoint.new(1, C.pale),
    })
    for _, g in ipairs(P.grads or {}) do
        if g and g.Parent then
            g.Color = seq
            g.Rotation = (P.fxClock * 14) % 360
        end
    end
    local showGlass = (lvl >= 2) and P.states.glassUI
    if fx.glass then
        fx.glass.Visible = showGlass
        fx.glass.BackgroundTransparency = 1 -
            clamp((P.states.panelAlpha or 100) / 100, 0.2, 1)
    end
    if fx.shadow then
        fx.shadow.Visible = lvl >= 2
    end
    if fx.topLine then
        fx.topLine.Visible = lvl >= 2 and P.states.gradBorder
    end
    for _, b in ipairs(fx.borders or {}) do
        b.Visible = lvl >= 3 and P.states.gradBorder
    end
    if fx.sweep then
        fx.sweep.Visible = lvl >= 3 and P.states.sweepOn
        fx.sweep.Position = UDim2.new(
            -0.3 + ((P.fxClock * 0.06) % 1.6), 0, 0.5, 0)
    end
    for _, d in ipairs(fx.dust or {}) do
        d.Visible = lvl >= 3 and P.states.dustOn
        if d.Visible then
            local px = d:GetAttribute("px") or 0.5
            local py = d:GetAttribute("py") or 0.5
            local ph = d:GetAttribute("ph") or 0
            d.Position = UDim2.new(px,
                math.sin(P.fxClock * 0.5 + ph) * 5,
                py, math.cos(P.fxClock * 0.4 + ph) * 4)
        end
    end
    for i, g in ipairs(fx.glow or {}) do
        g.Visible = lvl >= 2 and P.states.glowOn
        if g.Visible then
            g.BackgroundTransparency = 0.92
                + math.sin(P.fxClock * 1.2 + i) * 0.03
            g.Position = UDim2.new(0.5, 0, 1, -10)
        end
    end
    for _, s in ipairs(fx.scan or {}) do
        s.Visible = lvl >= 3 and P.states.scanOn
        if s.Visible then
            local py = (s:GetAttribute("py") or 0)
                + (P.fxClock * 18) % 44
            s.Position = UDim2.new(0.5, 0, 0, py)
        end
    end
    if P.Orb and P.Orb.Parent and P.minimized and P.states.orbPulse then
        local k = 1 + math.sin(t * 2.4) * 0.045
        P.Orb.Size = UDim2.fromOffset(52 * k, 52 * k)
    end
    if P.Scale and P.Scale.Parent then
        P.Scale.Scale = clamp((P.states.panelScale or 100) / 100, 0.55, 1)
    end
end
-- ===== 优越 第 18 / 21 段 =====
-- 优越 · 扩展层 8/10 : 全判定引擎 (24 条判定 + 遮挡 + 角度 + 威胁评分)
function P.PickBest()
    local list = {}
    for _, c in ipairs(P.playerCands or {}) do
        table.insert(list, c)
    end
    if P.states.npcOn then
        for _, c in ipairs(P.npcCands or {}) do
            if P.states.npcUnknown or c.kind ~= "未知" then
                table.insert(list, c)
            end
        end
    end
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2
    local r = P.states.radius or 130
    local hy = (P.states.hysteresis or 6) / 100
    local inR = r * (1 - hy * 0.04)
    local outR = r * (1 + hy * 0.06)
    local reasons, pass, deny = {}, 0, 0
    local function drop(why)
        deny = deny + 1
        reasons[why] = (reasons[why] or 0) + 1
    end
    local lpChar = LP.Character
    local origin = Camera.CFrame.Position
    local fwd = Camera.CFrame.LookVector
    local cands, inCount = {}, 0
    for _, c in ipairs(list) do
        local ok, why = true, nil
        local root = c.root
        if not (root and root.Parent) then
            ok, why = false, "部件失效"
        end
        local part = ok and P.AimPart(c) or root
        local sp, on, wp = nil, false, nil
        if ok then
            wp = part.Position
            sp, on = Camera:WorldToViewportPoint(wp)
            if not (on and sp.Z > 0) then
                ok, why = false, "不在屏幕"
            end
        end
        local dx, dy, sd = 0, 0, 0
        if ok then
            dx, dy = sp.X - cx, sp.Y - cy
            sd = math.sqrt(dx * dx + dy * dy)
            local to = (wp - origin).Unit
            c.angle = math.deg(math.acos(clamp(to:Dot(fwd), -1, 1)))
            c.dist = (wp - origin).Magnitude
            c.screen = Vector2.new(sp.X, sp.Y)
            c.part = part
            c.inCircle = sd <= (P.lock.state == "idle" and inR or outR)
            if c.inCircle then
                inCount = inCount + 1
            end
            c.hp = c.hum and c.hum.Health or 100
            c.maxhp = (c.hum and c.hum.MaxHealth > 0)
                and c.hum.MaxHealth or 100
            c.hpp = clamp(c.hp / c.maxhp * 100, 0, 100)
            c.vel = Vector3.new(0, 0, 0)
            pcall(function()
                c.vel = part.AssemblyLinearVelocity
            end)
            c.speed = c.vel.Magnitude
            c.air = wp.Y > (origin.Y + 3)
            c.blocked = false
            if P.states.judgeLOS then
                local rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Exclude
                rp.FilterDescendantsInstances = { lpChar }
                pcall(function()
                    local hit = workspace:Raycast(origin, wp - origin, rp)
                    if hit and not hit.Instance:IsDescendantOf(c.model) then
                        if (hit.Position - origin).Magnitude < (wp - origin).Magnitude - 1.5 then
                            c.blocked = true
                        end
                    end
                end)
            end
        end
        if ok and P.states.blockedDeny and c.blocked then
            ok, why = false, "被遮挡"
        end
        if ok and c.angle > (P.states.angMax or 90) then
            ok, why = false, "偏角过大"
        end
        if ok and c.angle > (P.states.fovCone or 120) / 2 then
            ok, why = false, "视野锥外"
        end
        if ok and c.dist > (P.states.distMax or 400) then
            ok, why = false, "距离过远"
        end
        if ok and c.dist < (P.states.distMin or 0) then
            ok, why = false, "距离过近"
        end
        if ok and c.hpp < (P.states.hpMin or 0) then
            ok, why = false, "血量过低"
        end
        if ok and c.hpp > (P.states.hpMax or 100) then
            ok, why = false, "血量过高"
        end
        if ok and c.speed < (P.states.spdMin or 0) then
            ok, why = false, "速度不足"
        end
        if ok and P.states.ignoreDead and c.hpp <= 0 then
            ok, why = false, "已死亡"
        end
        if ok and P.states.denyDeadStrict and c.hum and c.hum.Health <= 0 then
            ok, why = false, "已死亡"
        end
        if ok and P.states.airOnly and not c.air then
            ok, why = false, "非空中"
        end
        if ok and P.states.groundOnly and c.air then
            ok, why = false, "非地面"
        end
        if ok and P.states.playersOnly and c.kind ~= "玩家" then
            ok, why = false, "非玩家"
        end
        if ok and P.states.npcOnly and c.kind ~= "NPC" then
            ok, why = false, "非NPC"
        end
        if ok and P.states.unknownOnly and c.kind ~= "未知" then
            ok, why = false, "非未知"
        end
        if ok and c.player then
            local fr = false
            pcall(function()
                fr = LP:IsFriendsWith(c.player.UserId)
            end)
            c.friend = fr
            if P.states.friendCheck and fr then
                ok, why = false, "好友"
            end
            if P.states.friendOnly and not fr then
                ok, why = false, "非好友"
            end
            local same = (LP.Team and c.player.Team == LP.Team
                and not c.player.Neutral)
            c.sameTeam = same
            if P.states.teamCheck and same then
                ok, why = false, "同队"
            end
            if P.states.enemyOnly and same then
                ok, why = false, "同队"
            end
        end
        if ok and P.states.npcAliveOnly and c.kind == "NPC"
            and c.hpp <= 0 then
            ok, why = false, "NPC死亡"
        end
        if ok and c.kind ~= "玩家"
            and c.dist > (P.states.npcDistMax or 300) then
            ok, why = false, "NPC过远"
        end
        if ok and P.states.onlyInCircle and not c.inCircle then
            ok, why = false, "圈外"
        end
        if ok then
            local wD = (P.states.wDist or 30) / 100
            local wH = (P.states.wHP or 30) / 100
            local wS = (P.states.wSpd or 20) / 100
            local wA = (P.states.wAng or 20) / 100
            c.threat = wD * (1 - clamp(c.dist / (P.states.distMax or 400), 0, 1)) * 100
                + wH * (1 - c.hpp / 100) * 100
                + wS * clamp(c.speed / 50, 0, 1) * 100
                + wA * (1 - c.angle / 180) * 100
            pass = pass + 1
            table.insert(cands, c)
        else
            drop(why or "未知")
        end
    end
    local st = P.states.strategy or 1
    local function keyOf(c)
        if st == 1 then return -c.dist
        elseif st == 2 then return -((c.screen.X - cx) ^ 2 + (c.screen.Y - cy) ^ 2)
        elseif st == 3 then return -c.hpp
        elseif st == 4 then return c.hpp
        elseif st == 5 then return c.speed
        elseif st == 6 then return -c.speed
        elseif st == 7 then return -c.angle
        elseif st == 8 then return c.threat or 0
        elseif st == 9 then return -((P.roundRobin + c.key:len()) % 97)
        end
        P.randSeed = (P.randSeed * 1103515245 + 12345) % 2147483648
        return P.randSeed
    end
    if st == 9 then
        P.roundRobin = (P.roundRobin + 1) % 97
    end
    table.sort(cands, function(a, b)
        return keyOf(a) > keyOf(b)
    end)
    if P.states.threatScore and st ~= 8 then
        table.sort(cands, function(a, b)
            return (a.threat or 0) > (b.threat or 0)
        end)
    end
    P.cands, P.inCircleCount, P.best = cands, inCount, cands[1]
    if P.manualKey then
        for _, c in ipairs(cands) do
            if c.key == P.manualKey then
                P.best = c
                break
            end
        end
    end
    local top, topN = "无", 0
    for k, v in pairs(reasons) do
        if v > topN then
            top, topN = k, v
        end
    end
    P.judge = { pass = pass, deny = deny, reasons = reasons, top = top }
end
-- ===== 优越 第 19 / 21 段 =====
-- 优越 · 扩展层 9/10 : 视觉功效 / 角色功效 / 世界功效 / 信息 逐帧真实驱动
function P.StepExt(dt)
    local fx = P.fx or {}
    local b = P.best
    local allow = P.TriggerAllowed()
    local vp2 = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    local cx, cy = vp2.X / 2, vp2.Y / 2
    local lvl = P.states.fxLevel or 2
    local showFx = lvl >= 2

    if fx.link then
        fx.link.Visible = showFx and P.states.linkLine and b ~= nil and allow
        if fx.link.Visible then
            local dx, dy = b.screen.X - cx, b.screen.Y - cy
            local len = math.sqrt(dx * dx + dy * dy)
            fx.link.Position = UDim2.new(0, cx, 0, cy)
            fx.link.Size = UDim2.fromOffset(math.max(1, len), 1)
            fx.link.Rotation = math.deg(math.atan2(dy, dx))
        end
    end
    local mkN = P.states.multiMark or 3
    for i = 1, 6 do
        local box, bar, mark = fx.boxes[i], fx.bars[i], fx.marks[i]
        local head, vel = fx.heads[i], fx.vels[i]
        local c = P.cands[i]
        local vis = showFx and c ~= nil and (i <= mkN or P.states.boxESP)
        if box then
            box.Visible = vis and P.states.boxESP
            if box.Visible then
                local sz = clamp(2400 / math.max(20, c.dist), 18, 90)
                box.Position = UDim2.new(0, c.screen.X, 0, c.screen.Y)
                box.Size = UDim2.fromOffset(sz * 0.7, sz)
                local bs = box:FindFirstChildOfClass("UIStroke")
                if bs then
                    bs.Color = (P.states.threatColor
                        and (c.threat or 0) > 55) and C.bad or C.acc
                end
            end
        end
        if bar then
            bar.Visible = vis and P.states.hpBar
            if bar.Visible then
                bar.Position = UDim2.new(0, c.screen.X, 0, c.screen.Y + 34)
                local fill = bar:GetChildren()[1]
                if fill then
                    fill.Size = UDim2.fromScale(clamp(c.hpp / 100, 0.02, 1), 1)
                    fill.BackgroundColor3 = c.hpp < 30 and C.bad or C.good
                end
            end
        end
        if mark then
            mark.Visible = showFx and c ~= nil and i <= mkN
            if mark.Visible then
                mark.Position = UDim2.new(0, c.screen.X, 0, c.screen.Y)
                mark.BackgroundColor3 = (c.kind == "未知") and C.warn or C.acc
            end
        end
        if head then
            head.Visible = vis and P.states.headMark and c.head ~= nil
            if head.Visible then
                local hs = Camera:WorldToViewportPoint(c.head.Position)
                head.Position = UDim2.new(0, hs.X, 0, hs.Y)
            end
        end
        if vel then
            vel.Visible = vis and P.states.velVec and c.speed > 1
            if vel.Visible then
                local v3 = c.vel
                local tip = Camera:WorldToViewportPoint(c.part.Position
                    + Vector3.new(v3.X, 0, v3.Z) * 0.3)
                local dx, dy = tip.X - c.screen.X, tip.Y - c.screen.Y
                local ln = math.sqrt(dx * dx + dy * dy)
                vel.Position = UDim2.new(0, c.screen.X, 0, c.screen.Y)
                vel.Size = UDim2.fromOffset(math.max(1, ln), 2)
                vel.Rotation = math.deg(math.atan2(dy, dx))
            end
        end
    end
    for i = 1, 8 do
        local p = fx.predict[i]
        if p then
            p.Visible = showFx and P.states.predictOn and b ~= nil
                and i <= (P.states.predictN or 5) and allow
            if p.Visible then
                local step = (P.states.predictStep or 12) / 100
                local wp = b.part.Position + b.vel * step * i
                local sp = Camera:WorldToViewportPoint(wp)
                p.Position = UDim2.new(0, sp.X, 0, sp.Y)
                p.BackgroundTransparency = 0.15 + i * 0.09
            end
        end
    end
    local fanDeg = P.states.fanDeg or 60
    for i = 1, 24 do
        local f = fx.fan[i]
        local a = math.rad(P.ringSpin - fanDeg / 2 + (i - 1) * fanDeg / 24)
        local rr = (P.states.radius or 130) * 0.7
        if f then
            f.Visible = showFx and P.states.fanOn
            if f.Visible then
                f.Position = UDim2.new(0, cx + math.cos(a) * rr, 0,
                    cy + math.sin(a) * rr)
                f.BackgroundTransparency = clamp(i / 24, 0, 0.8)
            end
        end
        local d = fx.distArc[i]
        if d then
            d.Visible = showFx and P.states.distArc and b ~= nil
            if d.Visible then
                local a2 = math.rad((i - 1) * 15)
                local rr2 = clamp(b.dist * 0.6, 20, 200)
                d.Position = UDim2.new(0, cx + math.cos(a2) * rr2, 0,
                    cy + math.sin(a2) * rr2)
            end
        end
    end

    local hum, root = P.HumRef, P.RootRef
    pcall(function()
        local ch = LP.Character
        hum = ch and ch:FindFirstChildOfClass("Humanoid")
        root = ch and ch:FindFirstChild("HumanoidRootPart")
        P.HumRef, P.RootRef = hum, root
        if not hum or not root then
            return
        end
        if P.states.SpeedLock or P.states.NoSlow then
            hum.WalkSpeed = P.states.Speed or 16
        end
        if P.states.Invincible and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
        if P.states.AutoHeal and hum.Health > 0 then
            hum.Health = math.min(hum.MaxHealth,
                hum.Health + (P.states.HealRate or 5) * dt)
        end
        local v = root.AssemblyLinearVelocity
        if P.states.Fly then
            root.AssemblyLinearVelocity = Vector3.new(v.X,
                (P.states.FlySpeed or 40) * 0.25, v.Z)
        end
        if P.states.Glide and v.Y < -12 then
            root.AssemblyLinearVelocity = Vector3.new(v.X, -12, v.Z)
        end
        if P.states.AntiFling and v.Magnitude > 120 then
            root.AssemblyLinearVelocity = v.Unit * 120
        end
        if P.states.AntiVoid and root.Position.Y < -(P.states.VoidY or 60) then
            root.CFrame = CFrame.new(root.Position.X,
                P.states.SafeY or 60, root.Position.Z)
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
        if P.states.NoFall or P.states.JumpHeal then
            if hum:GetState() == Enum.HumanoidStateType.Landed then
                root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
            end
        end
        if P.states.AntiStun or P.states.AntiSit then
            hum.Sit = false
            hum.PlatformStand = false
        end
        if P.states.AutoJump and hum.MoveDirection.Magnitude > 0.1
            and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if P.states.Dash then
            local md = hum.MoveDirection
            root.AssemblyLinearVelocity = Vector3.new(
                md.X * (P.states.DashPower or 40), v.Y,
                md.Z * (P.states.DashPower or 40))
        end
        if P.states.Spin then
            root.CFrame = root.CFrame * CFrame.Angles(0,
                math.rad((P.states.SpinSpeed or 30) * dt), 0)
        end
        local touchNoclip = P.states.Noclip or P.wasNoclip
        local touchInvis = P.states.Invisible or P.wasInvis
        if touchNoclip or touchInvis then
            for _, o in ipairs(ch:GetDescendants()) do
                if o:IsA("BasePart") then
                    if touchNoclip then
                        o.CanCollide = not P.states.Noclip
                    end
                    if touchInvis then
                        o.LocalTransparencyModifier = P.states.Invisible
                            and (P.states.InvisAlpha or 85) / 100 or 0
                    end
                end
            end
        end
        P.wasNoclip, P.wasInvis = P.states.Noclip, P.states.Invisible
        local g = 0
        if P.states.ZeroGravity then
            g = 2
        elseif P.states.LowGravity then
            g = 98
        elseif (P.states.Gravity or 0) > 0 then
            g = P.states.Gravity
        end
        if g > 0 then
            workspace.Gravity = g
        end
    end)
    if P.worldOn then
        pcall(function()
            Lighting.ClockTime = P.states.DayCycle
                and ((os.clock() * 0.4) % 24) or (P.states.ClockTime or 12)
            Lighting.Brightness = P.states.FullBright and 2
                or ((P.states.Brightness or 100) / 50)
            Lighting.FogEnd = P.states.FullBright and 100000
                or (P.states.FogEnd or 1000)
            Lighting.GlobalShadows = P.states.GlobalShadows
            local k = (P.states.Ambient or 50) / 100
            Lighting.Ambient = Color3.fromRGB(k * 120, k * 128, k * 140)
        end)
    end
    local weather = P.states.Rain or P.states.Snow
    for i, p in ipairs(P.fxParts or {}) do
        if p and p.Parent then
            p.Transparency = weather and 0.35 or 1
            if weather then
                local cam = Camera.CFrame.Position
                local t2 = os.clock() * (P.states.Snow and 3 or 12)
                local x = ((i * 7.3 + t2) % 24) - 12
                local z = ((i * 3.7) % 24) - 12
                local y = 14 - ((t2 * (i % 3 + 1) + i) % 28)
                p.Position = cam + Vector3.new(x, y, z)
                p.Size = P.states.Snow
                    and Vector3.new(0.16, 0.16, 0.16)
                    or Vector3.new(0.05, 0.6, 0.05)
            end
        end
    end
end
-- ===== 优越 第 20 / 21 段 =====
-- 优越 · 扩展层 10/10 : 预设 / 分发 / 包装 / 唯一启动
function P.Preset(idx)
    local nm = P.PRESETS[idx] or "恢复默认"
    local s = P.states
    if nm == "极简纸感" then
        s.fxLevel, s.glassUI, s.gradBorder, s.sweepOn = 1, false, false, false
        s.dustOn, s.glowOn, s.scanOn = false, false, false
        s.skin, s.anim = 1, 1
    elseif nm == "精密工艺" then
        s.fxLevel, s.glassUI, s.gradBorder, s.sweepOn = 2, true, true, false
        s.dustOn, s.glowOn, s.scanOn = false, true, false
        s.skin, s.anim = 2, 1
    elseif nm == "华丽全效" then
        s.fxLevel, s.glassUI, s.gradBorder, s.sweepOn = 3, true, true, true
        s.dustOn, s.glowOn, s.scanOn = true, true, true
        s.skin, s.anim = 5, 3
        s.linkLine, s.boxESP, s.hpBar = true, true, true
        s.predictOn, s.fanOn, s.distArc = true, true, true
    elseif nm == "广域软锁" then
        s.radius, s.smooth, s.strategy, s.shrink = 220, 6, 2, 88
    elseif nm == "狙击硬锁" then
        s.radius, s.smooth, s.strategy, s.part = 70, 30, 2, 2
        s.judgeLOS, s.angMax, s.distMax = true, 35, 800
    elseif nm == "近战快切" then
        s.radius, s.switchCd, s.minLock, s.strategy = 110, 12, 8, 1
        s.distMax, s.part = 90, 3
    elseif nm == "团战过滤" then
        s.teamCheck, s.friendCheck, s.enemyOnly = true, true, true
        s.blockedDeny, s.judgeLOS = true, true
    elseif nm == "NPC清场" then
        s.npcOn, s.npcUnknown, s.playersOnly = true, true, false
        s.npcOnly, s.npcMax, s.npcHL = false, 120, true
    elseif nm == "练枪信息" then
        s.judgeLog, s.showName, s.linkLine = true, true, true
        s.predictOn, s.hpBar, s.headMark = true, true, true
        s.fxLevel, s.tier = 2, 1
    elseif nm == "全判定严格" then
        s.judgeLOS, s.blockedDeny, s.denyDeadStrict = true, true, true
        s.fovCone, s.angMax, s.distMax = 90, 45, 300
        s.threatScore, s.hysteresis, s.switchJitter = true, 14, 30
    else
        for k, v in pairs({
            fxLevel = 2, skin = 1, anim = 1, radius = 130,
            tier = 1, cameraTier = false, judgeLOS = true,
        }) do
            s[k] = v
        end
    end
    P.BuildRing()
    P.toast("预设已套用 · " .. nm)
end
function P.ExportConfig()
    local keys = {}
    for k in pairs(P.states) do
        table.insert(keys, k)
    end
    table.sort(keys)
    local lines = { "# 优越 · 配置导出 | 李佳 (yuh5710t)" }
    for _, k in ipairs(keys) do
        table.insert(lines, tostring(k) .. "=" .. tostring(P.states[k]))
    end
    copy(table.concat(lines, "\n"), "优越配置")
end
function P.ApplyExt(key, val, lab)
    if key == "anim" or key == "fxLevel" then
        P.fxClock = 0
    end
    if key == "ClockTime" or key == "Brightness" or key == "FogEnd"
        or key == "Ambient" or key == "FullBright" or key == "GlobalShadows"
        or key == "DayCycle" or key == "DayTime" or key == "NightTime"
        or key == "Dusk" then
        P.worldOn = true
    end
    if key == "Speed" or key == "JumpPower" then
        pcall(function()
            local ch = LP.Character
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if h then
                if key == "Speed" then
                    h.WalkSpeed = val
                    P.HumRef = h
                else
                    h.JumpPower = val
                    P.HumRef = h
                end
            end
        end)
    end
    if key == "InfJump" or key == "DoubleJump" then
        P.jumpWanted = val
    end
    if key == "DayTime" then
        P.states.ClockTime = 12
    elseif key == "NightTime" then
        P.states.ClockTime = 0
    elseif key == "Dusk" then
        P.states.ClockTime = 18
    elseif key == "SavePos" then
        P.savedPos = P.RootRef and P.RootRef.CFrame or nil
    elseif key == "LoadPos" then
        if P.savedPos and P.RootRef then
            P.RootRef.CFrame = P.savedPos
        end
    elseif key == "SpawnTp" then
        pcall(function()
            local sp = workspace:FindFirstChildOfClass("SpawnLocation")
            if sp and P.RootRef then
                P.RootRef.CFrame = sp.CFrame + Vector3.new(0, 3, 0)
            end
        end)
    elseif key == "cycleSkin" then
        local n = (P.states.skin or 1) % 8 + 1
        P.states.skin = n
        P.BuildRing()
        local ui = P.rowObjs["skin"]
        if ui and ui.btn and ui.btn.Parent then
            ui.btn.Text = tostring(P.SKINS[n])
        end
        P.toast("形状 " .. tostring(n) .. "/8 · " .. tostring(P.SKINS[n]))
    elseif key == "copyVisual" then
        copy("皮肤=" .. tostring(P.SKINS[P.states.skin or 1])
            .. " 动画=" .. tostring(P.ANIMS[P.states.anim or 1])
            .. " 强度=" .. tostring(P.states.fxLevel or 2)
            .. " 半径=" .. tostring(P.states.radius or 130), "视觉配置")
    elseif key == "judgeReport" then
        local t = { "优越 · 判定报告", "通过=" .. tostring(P.judge.pass),
            "淘汰=" .. tostring(P.judge.deny), "首要=" .. tostring(P.judge.top) }
        for k, v in pairs(P.judge.reasons or {}) do
            table.insert(t, tostring(k) .. "=" .. tostring(v))
        end
        copy(table.concat(t, "\n"), "判定报告")
    elseif key == "forceRescan" or key == "rescanNPCOnly" then
        P.ScanPlayers()
        P.ScanModels()
        P.PickBest()
    elseif key == "copyNPCDetail" then
        local t = {}
        for i, c in ipairs(P.npcCands or {}) do
            if i <= 80 then
                local sp = Camera:WorldToViewportPoint(c.root.Position)
                table.insert(t, c.name .. " [" .. c.kind .. "] "
                    .. fmt((c.root.Position - Camera.CFrame.Position).Magnitude)
                    .. "m 屏:" .. tostring(math.floor(sp.X)))
            end
        end
        copy(table.concat(t, "\n"), "NPC详情")
    elseif key == "copyAllInfo" then
        copy("优越 | JobId=" .. tostring(game.JobId)
            .. " PlaceId=" .. tostring(game.PlaceId)
            .. " UserId=" .. tostring(LP.UserId)
            .. " 条目=" .. tostring(#P.items)
            .. " 形状=" .. tostring(P.SKINS[P.states.skin or 1]), "全部信息")
    elseif key == "copyJobId2" then
        copy(game.JobId, "JobId")
    elseif key == "copyTargetDetail" then
        local b = P.best
        copy(b and (b.name .. " 角度=" .. fmt(b.angle or 0)
            .. " 距离=" .. fmt(b.dist or 0) .. "m 血量=" .. fmt(b.hpp or 0)
            .. "% 速度=" .. fmt(b.speed or 0)
            .. " 遮挡=" .. bool(b.blocked)
            .. " 威胁=" .. fmt(b.threat or 0)) or "无目标", "目标详情")
    elseif key == "selfCheck2" then
        P.toast("优越自检 条目=" .. tostring(#P.items)
            .. " 标签=" .. tostring(#P.cats)
            .. " 形状=" .. tostring(#P.SKINS)
            .. " 动画=" .. tostring(#P.ANIMS)
            .. " 预设=" .. tostring(#P.PRESETS)
            .. " 候选=" .. tostring(#(P.cands or {}))
            .. " NPC=" .. tostring(#(P.npcCands or {})))
    elseif key == "exportCfg" then
        P.ExportConfig()
    elseif key == "resetCfg" then
        P.Preset(11)
    elseif key == "presetCycle" then
        P.presetIdx = (P.presetIdx or 0) % #P.PRESETS + 1
        P.Preset(P.presetIdx)
    elseif key == "minimize2" then
        P.minimize()
    elseif key == "resetPos2" then
        Win.Position = UDim2.new(0.5, 0, 0.5, 0)
    elseif key == "unload2" then
        P.Unload()
    elseif type(key) == "string" and key:sub(1, 6) == "preset" then
        local i = tonumber(key:sub(7))
        if i then
            P.Preset(i)
        end
    end
end
local baseApply = P.Apply
function P.Apply(k, v, l)
    baseApply(k, v, l)
    P.ApplyExt(k, v, l)
end
local baseAim = P.StepAim
function P.StepAim(dt)
    baseAim(dt)
    P.StepExt(dt)
end
local baseRefresh = P.RefreshInfo-- ===== 优越 第 21 / 21 段 =====
function P.RefreshInfo()
    baseRefresh()
    pcall(function()
        P.netIn = math.floor(Stats.DataReceiveKbps or 0)
        P.netOut = math.floor(Stats.DataSendKbps or 0)
        P.physIn = math.floor(Stats.PhysicsReceiveKbps or 0)
        P.physOut = math.floor(Stats.PhysicsSendKbps or 0)
    end)
    pcall(function()
        P.memMB = Stats:GetTotalMemoryUsageMb()
    end)
    local b, j = P.best, P.judge
    P.SetInfo("i_pass", tostring(j.pass) .. " / " .. tostring(j.deny))
    P.SetInfo("i_topReason", tostring(j.top))
    P.SetInfo("i_bestAng", b and (fmt(b.angle or 0) .. "° / "
        .. bool(b.blocked) .. " / " .. fmt(b.threat or 0)) or "--")
    P.SetInfo("i_target2", b and (fmt(b.angle or 0) .. "° / "
        .. fmt(b.dist or 0) .. "m / " .. fmt(b.hpp or 0) .. "%") or "--")
    P.SetInfo("i_target3", b and (bool(b.blocked) .. " / "
        .. fmt(b.speed or 0) .. " / " .. fmt(b.threat or 0)) or "--")
    P.SetInfo("i_state2", tostring(P.ANIMS[P.states.anim or 1]) .. " / "
        .. tostring(P.SKINS[P.states.skin or 1]) .. " / "
        .. tostring(P.TIERS[P.states.tier or 1]))
    P.SetInfo("i_net", tostring(P.netIn or 0) .. " / "
        .. tostring(P.netOut or 0))
    P.SetInfo("i_phys", tostring(P.physIn or 0) .. " / "
        .. tostring(P.physOut or 0))
    P.SetInfo("i_mem", fmt(P.memMB or 0) .. "MB / "
        .. tostring(#Players:GetPlayers()))
    P.SetInfo("i_ids", tostring(game.PlaceId) .. " / " .. tostring(LP.UserId))
    P.SetInfo("i_age", tostring(LP.AccountAge) .. "d / "
        .. fmt(os.clock()) .. "s")
    P.SetInfo("i_selfHP", (P.HumRef and fmt(P.HumRef.Health) or "--")
        .. " / " .. (P.RootRef
            and fmt(P.RootRef.AssemblyLinearVelocity.Magnitude) or "--"))
    local rp = P.RootRef
    local ps = rp and rp.Position or Vector3.new(0, 0, 0)
    P.SetInfo("i_coord", fmt(ps.X) .. ", " .. fmt(ps.Y) .. ", " .. fmt(ps.Z))
    P.SetInfo("i_counts", tostring(#P.items) .. " / "
        .. tostring(#P.SKINS) .. " / " .. tostring(#P.ANIMS))
    local unk, npcPass = 0, 0
    for _, c in ipairs(P.npcCands or {}) do
        if c.kind == "未知" then
            unk = unk + 1
        end
    end
    for _, c in ipairs(P.cands or {}) do
        if c.kind ~= "玩家" then
            npcPass = npcPass + 1
        end
    end
    P.SetInfo("i_npc2", tostring(#(P.npcCands or {})) .. " / "
        .. tostring(unk) .. " / " .. tostring(npcPass))
    P.SetInfo("i_ver", "优越 / 纯原生 Instance.new")
    if P.StatusLabel and P.StatusLabel.Parent then
        P.StatusLabel.Text = "优越  |  "
            .. tostring(P.SKINS[P.states.skin or 1]) .. " / "
            .. tostring(P.ANIMS[P.states.anim or 1]) .. "  |  "
            .. P.lock.state .. "  |  通过 " .. tostring(j.pass)
            .. " 淘汰 " .. tostring(j.deny) .. " (" .. tostring(j.top) .. ")"
            .. "  |  李佳 (yuh5710t)"
    end
end
local baseUnload = P.Unload
function P.Unload()
    for _, o in ipairs(P.fxParts or {}) do
        pcall(function()
            o:Destroy()
        end)
    end
    for _, g in ipairs(P.grads or {}) do
        pcall(function()
            g:Destroy()
        end)
    end
    pcall(function()
        Lighting.ClockTime = 12
        Lighting.Brightness = 1
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
        workspace.Gravity = 196
    end)
    baseUnload()
end
local baseStart = P.Start
function P.Start()
    local ok = pcall(function()
        P.BuildFx()
    end)
    if not ok then
        P.fx = {}
    end
    baseStart()
end
addConn(UIS.JumpRequest, function()
    if not P.HumRef then
        return
    end
    if P.states.InfJump or (P.states.DoubleJump
        and P.HumRef:GetState() ~= Enum.HumanoidStateType.Jumping) then
        pcall(function()
            P.HumRef:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end
end)
P.Start()
print("[优越] 李佳 (yuh5710t) | 标签 " .. tostring(#P.cats)
    .. " | 条目 " .. tostring(#P.items)
    .. " | 形状 " .. tostring(#P.SKINS)
    .. " | 动画 " .. tostring(#P.ANIMS)
    .. " | 预设 " .. tostring(#P.PRESETS))
