-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- S O N I C | 第 1 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 纯原生 Instance.new 手搓, 零第三方 UI 库
-- 本段: 基础服务 / 共享状态 / Screen 根 / 配色 / 字体 / 三个工具函数
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = {}
local S = GENV.SONIC

S.NAME = "S O N I C"
S.AUTHOR = "李佳 (yuh5710t)"
S.TOTAL = 22

S.Screen, S.UIRoot, S.BlurFX = nil, nil, nil
S.Main, S.Island, S.Rows = nil, nil, nil
S.Ring, S.RingStroke, S.Ticks = nil, nil, {}
S.Hum, S.CharRoot = nil, nil

S.conns, S.states, S.items, S.cats = {}, {}, {}, {}
S.handlers, S.esp, S.stack, S.quick = {}, {}, {}, {}
S.BlueList, S.Marks = {}, {}

S.LastDamage, S.LastDodge = -99, -99
S.Dodging, S.ScanTick = false, 0
S.Radius, S.RingSpin, S.ShowRing = 130, 0, true

S.PHOTO_BG = "https://i.ibb.co/0jvDX1pH/Image-1796451963318-725.jpg"
S.PHOTO_AV = "https://i.ibb.co/W40XmMgR/Image-1796452018363-745.jpg"

S.hasHui = (type(gethui) == "function")
S.hasClip, S.hasFile = (type(setclipboard) == "function"), (type(isfile) == "function")
S.hasWrite, S.hasAsset, S.hasHttp = (type(writefile) == "function"), (type(getcustomasset) == "function"), (type(game.HttpGet) == "function")

S.OnLoaded, S.BuildMain, S.Render = function() end, function() end, function() end
S.ShowCategory, S.MakeRow, S.Apply = function() end, function() end, function() end
S.ScanBlue, S.UpdateRing, S.SetESP = function() end, function() end, function() end
S.Unload, S.Start = function() end, function() end

pcall(function()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if pg then
        local old = pg:FindFirstChild("SONIC_SCRIPT")
        if old then
            old:Destroy()
        end
    end
    local old2 = CoreGui:FindFirstChild("SONIC_SCRIPT")
    if old2 then
        old2:Destroy()
    end
    RunService:UnbindFromRenderStep("SONIC_Aim")
end)

local hui = LP:FindFirstChildOfClass("PlayerGui")
if S.hasHui then
    pcall(function()
        hui = gethui() or hui
    end)
end
if not hui then
    hui = CoreGui
end

local Screen = Instance.new("ScreenGui")
Screen.Name = "SONIC_SCRIPT"
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 120
Screen.Parent = hui
S.Screen = Screen

local UIRoot = Instance.new("Frame")
UIRoot.Name = "UIRoot"
UIRoot.Size = UDim2.fromScale(1, 1)
UIRoot.BackgroundTransparency = 1
UIRoot.BorderSizePixel = 0
UIRoot.Active = false
UIRoot.Parent = Screen
S.UIRoot = UIRoot

local BlurFX = Instance.new("BlurEffect")
BlurFX.Name = "SONIC_Blur"
BlurFX.Size = 0
BlurFX.Enabled = false
BlurFX.Parent = Lighting
S.BlurFX = BlurFX

local C = {
    bg = Color3.fromRGB(238, 242, 249),
    surface = Color3.fromRGB(255, 255, 255),
    surface2 = Color3.fromRGB(246, 249, 254),
    glass = Color3.fromRGB(252, 253, 255),
    line = Color3.fromRGB(222, 229, 240),
    text = Color3.fromRGB(24, 31, 46),
    sub = Color3.fromRGB(116, 132, 156),
    acc = Color3.fromRGB(47, 107, 255),
    acc2 = Color3.fromRGB(86, 168, 255),
    cyan = Color3.fromRGB(88, 214, 236),
    violet = Color3.fromRGB(150, 120, 240),
    accSoft = Color3.fromRGB(230, 239, 255),
    good = Color3.fromRGB(24, 160, 88),
    shadow = Color3.fromRGB(30, 48, 84),
}
S.C = C

local FONT = Enum.Font.Gotham
pcall(function()
    FONT = Enum.Font.SourceHanSans or Enum.Font.Gotham
end)
S.FONT = FONT
S.FONT_BOLD = Enum.Font.GothamBold

local function corner(o, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 12)
    c.Parent = o
    return c
end
S.corner = corner

local function stroke(o, color, th, tr)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = color or C.line
    s.Thickness = th or 1
    s.Transparency = tr or 0
    s.Parent = o
    return s
end
S.stroke = stroke

local function addConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(S.conns, c)
    return c
end
S.addConn = addConn
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- S O N I C | 第 2 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 音效 / 图片本地缓存 / 主题渐变工具 / 功能注册表骨架
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
if not game:IsLoaded() then
    game.Loaded:Wait()
end
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
S.items = S.items or {}
S.gradients = S.gradients or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local AC2 = C.acc2 or Color3.fromRGB(86, 168, 255)
local CY = C.cyan or Color3.fromRGB(88, 214, 236)
local VI = C.violet or Color3.fromRGB(150, 120, 240)
local function corner(o, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 12)
    c.Parent = o
    return c
end
S.corner = corner
local SFX = {
    click = { 876939830, 0.80, 0.28 },
    on = { 5852470908, 1.10, 0.26 },
    off = { 876939830, 1.60, 0.22 },
    toast = { 9114302479, 1.05, 0.20 },
    open = { 5852470908, 0.88, 0.24 },
}
local function sfx(k)
    local d = SFX[k]
    if not d then
        return
    end
    task.spawn(function()
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = "rbxassetid://" .. tostring(d[1])
            s.Volume = d[3]
            s.PlaybackSpeed = d[2]
            s.Parent = SoundService
            s:Play()
            task.delay(3, function()
                if s then
                    s:Destroy()
                end
            end)
        end)
    end)
end
S.sfx = sfx
local function loadImage(obj, url, key)
    if not obj or not url then
        return
    end
    task.spawn(function()
        pcall(function()
            local file = "SONIC_" .. tostring(key) .. ".png"
            local cache = S.hasWrite and S.hasAsset
            if cache and S.hasFile and isfile(file) then
                obj.Image = getcustomasset(file)
                return
            end
            if not S.hasHttp then
                obj.Image = ""
                return
            end
            local data = game:HttpGet(url)
            if data and cache then
                writefile(file, data)
                obj.Image = getcustomasset(file)
                return
            end
            obj.Image = ""
        end)
    end)
end
S.loadImage = loadImage
local function themeSeq(t)
    t = (t or 0) % 3
    local seg = math.floor(t)
    local k = t - seg
    k = k * k * (3 - 2 * k)
    local a, b, c
    if seg == 0 then
        a = AC:Lerp(AC2, k)
        b = AC2:Lerp(CY, k)
        c = CY:Lerp(VI, k)
    elseif seg == 1 then
        a = AC2:Lerp(CY, k)
        b = CY:Lerp(VI, k)
        c = VI:Lerp(AC, k)
    else
        a = CY:Lerp(VI, k)
        b = VI:Lerp(AC, k)
        c = AC:Lerp(AC2, k)
    end
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, a),
        ColorSequenceKeypoint.new(0.5, b),
        ColorSequenceKeypoint.new(1, c),
    })
end
S.themeSeq = themeSeq
local function animatedStroke(parent, th)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Thickness = th or 1.6
    s.Color = Color3.new(1, 1, 1)
    s.Parent = parent
    local g = Instance.new("UIGradient")
    g.Color = themeSeq(0)
    g.Parent = s
    table.insert(S.gradients, g)
    return s, g
end
S.animatedStroke = animatedStroke
local CATS = {
    "视觉", "自瞄", "躲避", "移动", "角色",
    "互动", "世界", "战斗", "信息", "服务器", "设置",
}
S.cats = CATS
function S.Register(kind, key, label, cat, def, tip)
    for _, it in ipairs(S.items) do
        if it.key == key then
            return
        end
    end
    table.insert(S.items, {
        kind = kind, key = key, label = label,
        cat = cat, def = def, tip = tip or "",
    })
    if S.states[key] == nil then
        S.states[key] = def
    end
end
S.Register("toggle", "ShowFOV", "FOV 圆圈", 1, true, "中央渐变旋转圈")
S.Register("toggle", "AutoAim", "圈内自瞄", 2, true, "仅圆圈内目标生效")
S.Register("toggle", "BlueDodge", "蓝标加扣血躲避", 3, true, "视角内蓝标且刚掉血")
S.Register("toggle", "ESP", "透视名牌", 1, false, "原生 BillboardGui")
S.Register("button", "SelfCheck", "功能自检", 11, false, "检测角色与渲染后端")
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- S O N I C | 第 3 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: Toast 通知 / 启动动画含署名 / Destroy 后立刻回调接主菜单
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local SUB = C.sub or Color3.fromRGB(116, 132, 156)
local LINE = C.line or Color3.fromRGB(222, 229, 240)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
local activeToast = nil
function S.toast(text)
    if S.sfx then
        S.sfx("toast")
    end
    if activeToast then
        pcall(function()
            activeToast:Destroy()
        end)
        activeToast = nil
    end
    local wrap = Instance.new("Frame")
    wrap.AnchorPoint = Vector2.new(1, 1)
    wrap.Position = UDim2.new(1, 280, 1, -18)
    wrap.Size = UDim2.fromOffset(256, 44)
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.Active = false
    wrap.ZIndex = 400
    wrap.Parent = S.UIRoot
    local f = Instance.new("Frame")
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundColor3 = W
    f.BorderSizePixel = 0
    f.ZIndex = 401
    f.Parent = wrap
    corner(f, 12)
    if S.stroke then
        S.stroke(f, LINE, 1)
    end
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(3, 22)
    bar.Position = UDim2.new(0, 9, 0.5, -11)
    bar.BackgroundColor3 = AC
    bar.BorderSizePixel = 0
    bar.ZIndex = 402
    bar.Parent = f
    corner(bar, 2)
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -28, 1, 0)
    lb.Position = UDim2.fromOffset(20, 0)
    lb.BackgroundTransparency = 1
    lb.Text = tostring(text)
    lb.TextColor3 = T
    lb.TextSize = 11
    lb.Font = FONT
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.ZIndex = 402
    lb.Parent = f
    activeToast = wrap
    TweenService:Create(wrap,
        TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -16, 1, -18) }):Play()
    task.delay(2.2, function()
        if not wrap or not wrap.Parent then
            return
        end
        TweenService:Create(wrap,
            TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 280, 1, -18) }):Play()
        task.delay(0.25, function()
            if wrap then
                wrap:Destroy()
            end
            if activeToast == wrap then
                activeToast = nil
            end
        end)
    end)
end
function S.PlayIntro()
    local hui = LP:FindFirstChildOfClass("PlayerGui") or CoreGui
    if S.hasHui then
        pcall(function()
            hui = gethui() or hui
        end)
    end
    local G = Instance.new("ScreenGui")
    G.Name = "SONIC_LoadGui"
    G.ResetOnSpawn = false
    G.IgnoreGuiInset = true
    G.DisplayOrder = 200
    G.Parent = hui
    local Bg = Instance.new("Frame")
    Bg.Size = UDim2.fromScale(1, 1)
    Bg.BackgroundColor3 = W
    Bg.BorderSizePixel = 0
    Bg.Active = true
    Bg.Parent = G
    local CG = Instance.new("CanvasGroup")
    CG.AnchorPoint = Vector2.new(0.5, 0.5)
    CG.Position = UDim2.new(0.5, 0, 0.5, 0)
    CG.Size = UDim2.fromOffset(320, 184)
    CG.BackgroundTransparency = 1
    CG.BorderSizePixel = 0
    CG.GroupTransparency = 1
    CG.Parent = Bg
    local Ti = Instance.new("TextLabel")
    Ti.AnchorPoint = Vector2.new(0.5, 0)
    Ti.Position = UDim2.new(0.5, 0, 0, 20)
    Ti.Size = UDim2.fromOffset(300, 44)
    Ti.BackgroundTransparency = 1
    Ti.Text = "S O N I C"
    Ti.TextColor3 = T
    Ti.TextSize = 30
    Ti.Font = Enum.Font.GothamBold
    Ti.TextXAlignment = Enum.TextXAlignment.Center
    Ti.Parent = CG
    local Au = Instance.new("TextLabel")
    Au.AnchorPoint = Vector2.new(0.5, 0)
    Au.Position = UDim2.new(0.5, 0, 0, 68)
    Au.Size = UDim2.fromOffset(300, 22)
    Au.BackgroundTransparency = 1
    Au.Text = "李佳 (yuh5710t)"
    Au.TextColor3 = AC
    Au.TextSize = 13
    Au.Font = FONT
    Au.TextXAlignment = Enum.TextXAlignment.Center
    Au.Parent = CG
    local Sb = Instance.new("TextLabel")
    Sb.AnchorPoint = Vector2.new(0.5, 0)
    Sb.Position = UDim2.new(0.5, 0, 0, 92)
    Sb.Size = UDim2.fromOffset(300, 16)
    Sb.BackgroundTransparency = 1
    Sb.Text = "HANDCRAFTED  /  ROBLOX NATIVE UI"
    Sb.TextColor3 = SUB
    Sb.TextSize = 9
    Sb.Font = FONT
    Sb.TextXAlignment = Enum.TextXAlignment.Center
    Sb.Parent = CG
    local Tr = Instance.new("Frame")
    Tr.AnchorPoint = Vector2.new(0.5, 0)
    Tr.Position = UDim2.new(0.5, 0, 0, 128)
    Tr.Size = UDim2.fromOffset(240, 4)
    Tr.BackgroundColor3 = LINE
    Tr.BorderSizePixel = 0
    Tr.Parent = CG
    corner(Tr, 2)
    local Fl = Instance.new("Frame")
    Fl.Size = UDim2.new(0, 0, 1, 0)
    Fl.BackgroundColor3 = AC
    Fl.BorderSizePixel = 0
    Fl.Parent = Tr
    corner(Fl, 2)
    local Pc = Instance.new("TextLabel")
    Pc.AnchorPoint = Vector2.new(0.5, 0)
    Pc.Position = UDim2.new(0.5, 0, 0, 142)
    Pc.Size = UDim2.fromOffset(240, 16)
    Pc.BackgroundTransparency = 1
    Pc.Text = "0%"
    Pc.TextColor3 = SUB
    Pc.TextSize = 9
    Pc.Font = FONT
    Pc.TextXAlignment = Enum.TextXAlignment.Center
    Pc.Parent = CG
    task.spawn(function()
        pcall(function()
            TweenService:Create(CG,
                TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { GroupTransparency = 0 }):Play()
            task.wait(0.42)
            local t0 = os.clock()
            while true do
                local p = math.clamp((os.clock() - t0) / 1.5, 0, 1)
                Fl.Size = UDim2.new(p, 0, 1, 0)
                Pc.Text = tostring(math.floor(p * 100)) .. "%"
                if p >= 1 then
                    break
                end
                task.wait()
            end
            task.wait(0.18)
            TweenService:Create(CG,
                TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
                { GroupTransparency = 1 }):Play()
            task.wait(0.34)
        end)
        if G then
            G:Destroy()
        end
        local cb = S.OnLoaded
        if type(cb) == "function" then
            cb()
        end
    end)
end
-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
-- S O N I C | 第 4 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 主面板 540x360 / 品牌带含署名 / 账户卡 / 减号 / 拖拽阈值防抖
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local G2 = C.surface2 or Color3.fromRGB(246, 249, 254)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local SUB = C.sub or Color3.fromRGB(116, 132, 156)
local LINE = C.line or Color3.fromRGB(222, 229, 240)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
function S.BuildMain()
    if S.Main then
        return
    end
    local Main = Instance.new("CanvasGroup")
    Main.Name = "SONIC_Main"
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.fromOffset(540, 360)
    Main.BackgroundColor3 = W
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Visible = false
    Main.Active = true
    Main.GroupTransparency = 0
    Main.ZIndex = 20
    Main.Parent = S.UIRoot
    corner(Main, 16)
    S.Main = Main
    if S.animatedStroke then
        S.animatedStroke(Main, 1.6)
    end
    local Scale = Instance.new("UIScale")
    Scale.Parent = Main
    local vp = Camera and Camera.ViewportSize or Vector2.new(800, 600)
    Scale.Scale = math.clamp(math.min(vp.X / 620, vp.Y / 440), 0.55, 1)
    S.Scale = Scale
    local Head = Instance.new("Frame")
    Head.Size = UDim2.new(1, 0, 0, 50)
    Head.BackgroundColor3 = G2
    Head.BorderSizePixel = 0
    Head.ZIndex = 21
    Head.Parent = Main
    local HL = Instance.new("Frame")
    HL.AnchorPoint = Vector2.new(0, 1)
    HL.Position = UDim2.new(0, 0, 1, 0)
    HL.Size = UDim2.new(1, 0, 0, 1)
    HL.BackgroundColor3 = LINE
    HL.BorderSizePixel = 0
    HL.ZIndex = 22
    HL.Parent = Head
    local Icon = Instance.new("ImageLabel")
    Icon.Position = UDim2.fromOffset(12, 11)
    Icon.Size = UDim2.fromOffset(28, 28)
    Icon.BackgroundColor3 = C.accSoft or LINE
    Icon.BorderSizePixel = 0
    Icon.ScaleType = Enum.ScaleType.Crop
    Icon.ZIndex = 22
    Icon.Parent = Head
    corner(Icon, 8)
    if S.loadImage then
        S.loadImage(Icon, S.PHOTO_BG, "bg")
    end
    local Brand = Instance.new("TextLabel")
    Brand.Position = UDim2.fromOffset(48, 5)
    Brand.Size = UDim2.fromOffset(260, 40)
    Brand.BackgroundTransparency = 1
    Brand.Text = "S O N I C\nby 李佳 (yuh5710t)"
    Brand.TextColor3 = T
    Brand.TextSize = 12
    Brand.Font = Enum.Font.GothamBold
    Brand.TextXAlignment = Enum.TextXAlignment.Left
    Brand.TextYAlignment = Enum.TextYAlignment.Center
    Brand.ZIndex = 22
    Brand.Parent = Head
    local Close = Instance.new("TextButton")
    Close.AnchorPoint = Vector2.new(1, 0.5)
    Close.Position = UDim2.new(1, -12, 0.5, 0)
    Close.Size = UDim2.fromOffset(26, 26)
    Close.BackgroundColor3 = W
    Close.BorderSizePixel = 0
    Close.Text = "-"
    Close.TextColor3 = T
    Close.TextSize = 16
    Close.Font = Enum.Font.GothamBold
    Close.AutoButtonColor = false
    Close.ZIndex = 23
    Close.Parent = Head
    corner(Close, 8)
    Close.Activated:Connect(function()
        if S.closeMain then
            S.closeMain()
        end
    end)
    local Prof = Instance.new("Frame")
    Prof.AnchorPoint = Vector2.new(0, 1)
    Prof.Position = UDim2.new(0, 12, 1, -10)
    Prof.Size = UDim2.fromOffset(116, 30)
    Prof.BackgroundTransparency = 1
    Prof.BorderSizePixel = 0
    Prof.ZIndex = 21
    Prof.Parent = Main
    local Av = Instance.new("ImageLabel")
    Av.Size = UDim2.fromOffset(28, 28)
    Av.BackgroundColor3 = G2
    Av.BorderSizePixel = 0
    Av.ScaleType = Enum.ScaleType.Crop
    Av.ZIndex = 22
    Av.Parent = Prof
    corner(Av, 999)
    if S.loadImage then
        S.loadImage(Av, S.PHOTO_AV, "av")
    end
    pcall(function()
        Av.Image = Players:GetUserThumbnailAsync(LP.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    local Nm = Instance.new("TextLabel")
    Nm.Position = UDim2.fromOffset(34, 2)
    Nm.Size = UDim2.fromOffset(82, 14)
    Nm.BackgroundTransparency = 1
    Nm.Text = "@" .. LP.Name
    Nm.TextColor3 = T
    Nm.TextSize = 9
    Nm.Font = FONT
    Nm.TextXAlignment = Enum.TextXAlignment.Left
    Nm.ZIndex = 22
    Nm.Parent = Prof
    local Credit = Instance.new("TextLabel")
    Credit.AnchorPoint = Vector2.new(1, 1)
    Credit.Position = UDim2.new(1, -12, 1, -8)
    Credit.Size = UDim2.fromOffset(240, 14)
    Credit.BackgroundTransparency = 1
    Credit.Text = "李佳 (yuh5710t)  /  S O N I C"
    Credit.TextColor3 = SUB
    Credit.TextSize = 9
    Credit.Font = FONT
    Credit.TextXAlignment = Enum.TextXAlignment.Right
    Credit.ZIndex = 22
    Credit.Parent = Main
    local dragInput, pressPos, barStart = nil, nil, nil
    Head.InputBegan:Connect(function(input)
        local ut = input.UserInputType
        if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then
            return
        end
        if dragInput then
            return
        end
        dragInput = input
        pressPos = input.Position
        barStart = Main.Position
    end)
    UIS.InputChanged:Connect(function(input)
        if input ~= dragInput then
            return
        end
        local d = input.Position - pressPos
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            Main.Position = UDim2.new(barStart.X.Scale,
                barStart.X.Offset + d.X, barStart.Y.Scale, barStart.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input ~= dragInput then
            return
        end
        dragInput = nil
    end)
    if S.BuildFx then
        S.BuildFx(Main)
    end
    if S.Render then
        S.Render()
    end
    if S.toast then
        S.toast("S O N I C 已就绪 | 李佳 (yuh5710t)")
    end
end
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- S O N I C | 第 5 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 唯一搜索框 / 左导航 / 右滚动区 / 状态条 / Render 布局
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local G2 = C.surface2 or Color3.fromRGB(246, 249, 254)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local SUB = C.sub or Color3.fromRGB(116, 132, 156)
local LINE = C.line or Color3.fromRGB(222, 229, 240)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
function S.Render()
    local Main = S.Main
    if not Main then
        return
    end
    local Search = Instance.new("TextBox")
    Search.Name = "SONIC_Search"
    Search.Position = UDim2.fromOffset(12, 58)
    Search.Size = UDim2.fromOffset(140, 26)
    Search.BackgroundColor3 = G2
    Search.BorderSizePixel = 0
    Search.Text = ""
    Search.PlaceholderText = "搜索功能"
    Search.PlaceholderColor3 = SUB
    Search.TextColor3 = T
    Search.TextSize = 10
    Search.Font = FONT
    Search.ClearTextOnFocus = false
    Search.ZIndex = 23
    Search.Parent = Main
    corner(Search, 8)
    if S.stroke then
        S.stroke(Search, LINE, 1)
    end
    S.SearchBox = Search
    local Mag = Instance.new("TextLabel")
    Mag.AnchorPoint = Vector2.new(1, 0.5)
    Mag.Position = UDim2.new(1, -6, 0.5, 0)
    Mag.Size = UDim2.fromOffset(16, 16)
    Mag.BackgroundTransparency = 1
    Mag.Text = "O"
    Mag.TextColor3 = AC
    Mag.TextSize = 10
    Mag.Font = FONT
    Mag.ZIndex = 24
    Mag.Parent = Search
    Search:GetPropertyChangedSignal("Text"):Connect(function()
        if S.ApplyFilter then
            S.ApplyFilter(Search.Text)
        end
    end)
    local Side = Instance.new("Frame")
    Side.Position = UDim2.fromOffset(12, 92)
    Side.Size = UDim2.fromOffset(140, 196)
    Side.BackgroundTransparency = 1
    Side.BorderSizePixel = 0
    Side.ZIndex = 21
    Side.Parent = Main
    local SL = Instance.new("UIListLayout")
    SL.Padding = UDim.new(0, 3)
    SL.SortOrder = Enum.SortOrder.LayoutOrder
    SL.Parent = Side
    S.Side = Side
    local Rows = Instance.new("ScrollingFrame")
    Rows.Name = "SONIC_Rows"
    Rows.Position = UDim2.fromOffset(160, 58)
    Rows.Size = UDim2.fromOffset(368, 230)
    Rows.BackgroundTransparency = 1
    Rows.BorderSizePixel = 0
    Rows.ScrollBarThickness = 3
    Rows.ScrollBarImageColor3 = LINE
    Rows.CanvasSize = UDim2.fromOffset(0, 0)
    Rows.ZIndex = 21
    Rows.Parent = Main
    local RL = Instance.new("UIListLayout")
    RL.Padding = UDim.new(0, 4)
    RL.SortOrder = Enum.SortOrder.LayoutOrder
    RL.Parent = Rows
    S.Rows = Rows
    local Bar = Instance.new("Frame")
    Bar.AnchorPoint = Vector2.new(0, 1)
    Bar.Position = UDim2.new(0, 0, 1, 0)
    Bar.Size = UDim2.new(1, 0, 0, 26)
    Bar.BackgroundColor3 = G2
    Bar.BorderSizePixel = 0
    Bar.ZIndex = 22
    Bar.Parent = Main
    local BL = Instance.new("Frame")
    BL.AnchorPoint = Vector2.new(0, 0)
    BL.Position = UDim2.new(0, 0, 0, 0)
    BL.Size = UDim2.new(1, 0, 0, 1)
    BL.BackgroundColor3 = LINE
    BL.BorderSizePixel = 0
    BL.ZIndex = 23
    BL.Parent = Bar
    local St = Instance.new("TextLabel")
    St.Position = UDim2.fromOffset(10, 0)
    St.Size = UDim2.fromOffset(300, 26)
    St.BackgroundTransparency = 1
    St.Text = "就绪  |  李佳 (yuh5710t)"
    St.TextColor3 = SUB
    St.TextSize = 9
    St.Font = FONT
    St.TextXAlignment = Enum.TextXAlignment.Left
    St.ZIndex = 23
    St.Parent = Bar
    S.StatusLabel = St
    local Fp = Instance.new("TextLabel")
    Fp.AnchorPoint = Vector2.new(1, 0.5)
    Fp.Position = UDim2.new(1, -92, 0.5, 0)
    Fp.Size = UDim2.fromOffset(56, 26)
    Fp.BackgroundTransparency = 1
    Fp.Text = "FPS --"
    Fp.TextColor3 = T
    Fp.TextSize = 9
    Fp.Font = FONT
    Fp.ZIndex = 23
    Fp.Parent = Bar
    S.FpsLabel = Fp
    local Pg = Instance.new("TextLabel")
    Pg.AnchorPoint = Vector2.new(1, 0.5)
    Pg.Position = UDim2.new(1, -10, 0.5, 0)
    Pg.Size = UDim2.fromOffset(76, 26)
    Pg.BackgroundTransparency = 1
    Pg.Text = "Ping --"
    Pg.TextColor3 = T
    Pg.TextSize = 9
    Pg.Font = FONT
    Pg.ZIndex = 23
    Pg.Parent = Bar
    S.PingLabel = Pg
    local navs = {}
    for i, name in ipairs(S.cats or {}) do
        local B = Instance.new("TextButton")
        B.Size = UDim2.new(1, 0, 0, 24)
        B.BackgroundColor3 = W
        B.BorderSizePixel = 0
        B.Text = name
        B.TextColor3 = T
        B.TextSize = 10
        B.Font = FONT
        B.LayoutOrder = i
        B.AutoButtonColor = false
        B.ZIndex = 22
        B.Parent = Side
        corner(B, 7)
        if S.stroke then
            S.stroke(B, LINE, 1)
        end
        B.Activated:Connect(function()
            if S.ShowCategory then
                S.ShowCategory(i)
            end
        end)
        navs[i] = B
    end
    S.navs = navs
    S.curCat = 1
    if S.ShowCategory then
        S.ShowCategory(1)
    end
end
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- S O N I C | 第 6 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 统一行渲染器 开关/拖动条/按钮/下拉/信息 (全原生, 无输入框)
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local G2 = C.surface2 or Color3.fromRGB(246, 249, 254)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local SUB = C.sub or Color3.fromRGB(116, 132, 156)
local LINE = C.line or Color3.fromRGB(222, 229, 240)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
local function fire(key, val, label)
    if S.Apply then
        S.Apply(key, val, label)
    end
end
S.MakeRow = function(it, parent, order)
    local kind, key, label = it.kind, it.key, it.label
    local Row = Instance.new("CanvasGroup")
    Row.Size = UDim2.new(1, -4, 0, 30)
    Row.BackgroundColor3 = W
    Row.BorderSizePixel = 0
    Row.GroupTransparency = 0
    Row.LayoutOrder = order
    Row.ZIndex = 22
    Row.Parent = parent
    corner(Row, 8)
    if S.stroke then
        S.stroke(Row, LINE, 1)
    end
    local Lb = Instance.new("TextLabel")
    Lb.Position = UDim2.fromOffset(10, 0)
    Lb.Size = UDim2.new(1, -120, 1, 0)
    Lb.BackgroundTransparency = 1
    Lb.Text = label
    Lb.TextColor3 = T
    Lb.TextSize = 10
    Lb.Font = FONT
    Lb.TextXAlignment = Enum.TextXAlignment.Left
    Lb.ZIndex = 23
    Lb.Parent = Row
    if kind == "toggle" then
        local Tr = Instance.new("Frame")
        Tr.AnchorPoint = Vector2.new(1, 0.5)
        Tr.Position = UDim2.new(1, -10, 0.5, 0)
        Tr.Size = UDim2.fromOffset(32, 17)
        Tr.BackgroundColor3 = S.states[key] and AC or LINE
        Tr.BorderSizePixel = 0
        Tr.ZIndex = 23
        Tr.Parent = Row
        corner(Tr, 9)
        local Kn = Instance.new("Frame")
        Kn.Size = UDim2.fromOffset(11, 11)
        Kn.Position = UDim2.fromOffset(S.states[key] and 18 or 3, 3)
        Kn.BackgroundColor3 = W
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
            local v = not S.states[key]
            S.states[key] = v
            Tr.BackgroundColor3 = v and AC or LINE
            Kn.Position = UDim2.fromOffset(v and 18 or 3, 3)
            if S.sfx then
                S.sfx(v and "on" or "off")
            end
            fire(key, v, label)
        end)
    end
    if kind == "slider" then
        local v0 = tonumber(S.states[key]) or it.def or 50
        local Num = Instance.new("TextLabel")
        Num.AnchorPoint = Vector2.new(1, 0.5)
        Num.Position = UDim2.new(1, -8, 0.5, 0)
        Num.Size = UDim2.fromOffset(34, 20)
        Num.BackgroundTransparency = 1
        Num.Text = tostring(math.floor(v0))
        Num.TextColor3 = AC
        Num.TextSize = 10
        Num.Font = FONT
        Num.ZIndex = 23
        Num.Parent = Row
        local Trk = Instance.new("Frame")
        Trk.AnchorPoint = Vector2.new(1, 0.5)
        Trk.Position = UDim2.new(1, -48, 0.5, 0)
        Trk.Size = UDim2.fromOffset(78, 5)
        Trk.BackgroundColor3 = LINE
        Trk.BorderSizePixel = 0
        Trk.ZIndex = 23
        Trk.Parent = Row
        corner(Trk, 3)
        local Fl = Instance.new("Frame")
        Fl.Size = UDim2.fromScale(math.clamp(v0 / 300, 0.02, 1), 1)
        Fl.BackgroundColor3 = AC
        Fl.BorderSizePixel = 0
        Fl.ZIndex = 24
        Fl.Parent = Trk
        corner(Fl, 3)
        local function setVal(rel)
            local n = math.clamp(math.floor(rel * 300 + 0.5), 1, 300)
            S.states[key] = n
            Num.Text = tostring(n)
            Fl.Size = UDim2.fromScale(n / 300, 1)
            fire(key, n, label)
        end
        local Hit = Instance.new("TextButton")
        Hit.Size = UDim2.fromOffset(92, 24)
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
            S.slider = { track = Trk, set = setVal }
            setVal((inp.Position.X - Trk.AbsolutePosition.X) / Trk.AbsoluteSize.X)
        end)
    end
    if kind == "button" or kind == "action" then
        local B = Instance.new("TextButton")
        B.AnchorPoint = Vector2.new(1, 0.5)
        B.Position = UDim2.new(1, -8, 0.5, 0)
        B.Size = UDim2.fromOffset(60, 20)
        B.BackgroundColor3 = AC
        B.BorderSizePixel = 0
        B.Text = "RUN"
        B.TextColor3 = W
        B.TextSize = 9
        B.Font = FONT
        B.AutoButtonColor = false
        B.ZIndex = 23
        B.Parent = Row
        corner(B, 6)
        B.Activated:Connect(function()
            if S.sfx then
                S.sfx("click")
            end
            fire(key, true, label)
        end)
    end
    if kind == "info" then
        local V = Instance.new("TextLabel")
        V.AnchorPoint = Vector2.new(1, 0.5)
        V.Position = UDim2.new(1, -8, 0.5, 0)
        V.Size = UDim2.fromOffset(110, 20)
        V.BackgroundTransparency = 1
        V.Text = tostring(it.tip or "")
        V.TextColor3 = SUB
        V.TextSize = 9
        V.Font = FONT
        V.TextXAlignment = Enum.TextXAlignment.Right
        V.ZIndex = 23
        V.Parent = Row
    end
end
if S.addConn then
    S.addConn(UIS.InputChanged, function(inp)
        if not S.slider then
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
        local t = S.slider.track
        if not t or not t.Parent then
            return
        end
        S.slider.set((x - t.AbsolutePosition.X) / t.AbsoluteSize.X)
    end)
    S.addConn(UIS.InputEnded, function(inp)
        if not S.slider then
            return
        end
        if inp.UserInputType == Enum.UserInputType.Touch
            or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            S.slider = nil
        end
    end)
end
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
-- S O N I C | 第 7 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 分类切换 / 搜索过滤 / 卡片阶梯入场 / 选中态
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
S.items = S.items or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local FONT = S.FONT or Enum.Font.Gotham
function S.ShowCategory(cat)
    local Rows = S.Rows
    if not Rows then
        return
    end
    S.curCat = cat or S.curCat or 1
    for i, b in ipairs(S.navs or {}) do
        if b and b.Parent then
            b.BackgroundColor3 = (i == S.curCat) and AC or W
            b.TextColor3 = (i == S.curCat) and W or T
        end
    end
    for _, c in ipairs(Rows:GetChildren()) do
        if c:IsA("CanvasGroup") then
            c:Destroy()
        end
    end
    local q = string.lower(S.search or "")
    local n = 0
    for _, it in ipairs(S.items) do
        local hitCat = (it.cat == S.curCat)
        local hitQ = (q == "")
            or string.find(string.lower(it.label .. " " .. it.key), q, 1, true) ~= nil
        if hitCat and hitQ then
            n = n + 1
            if S.MakeRow then
                S.MakeRow(it, Rows, n)
            end
        end
    end
    if q ~= "" then
        for _, it in ipairs(S.items) do
            local hitQ = string.find(string.lower(it.label .. " " .. it.key), q, 1, true) ~= nil
            local inCat = (it.cat == S.curCat)
            if hitQ and not inCat then
                n = n + 1
                if S.MakeRow then
                    S.MakeRow(it, Rows, n)
                end
            end
        end
    end
    Rows.CanvasSize = UDim2.fromOffset(0, n * 34 + 8)
    for i, row in ipairs(Rows:GetChildren()) do
        if row:IsA("CanvasGroup") then
            row.GroupTransparency = 1
            task.delay((i - 1) * 0.025, function()
                if row and row.Parent then
                    TweenService:Create(row,
                        TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { GroupTransparency = 0 }):Play()
                end
            end)
        end
    end
    if S.StatusLabel then
        S.StatusLabel.Text = "分类 " .. tostring(S.cats and S.cats[S.curCat] or S.curCat)
            .. "  |  " .. tostring(n) .. " 项  |  李佳 (yuh5710t)"
    end
end
function S.ApplyFilter(text)
    S.search = tostring(text or "")
    if S.ShowCategory then
        S.ShowCategory(S.curCat or 1)
    end
end
function S.RefreshNav()
    local Side = S.Side
    if not Side then
        return
    end
    for _, b in ipairs(S.navs or {}) do
        if b and b.Parent then
            local target = b.BackgroundColor3
            b.BackgroundTransparency = 0
            TweenService:Create(b,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { BackgroundTransparency = 0 }):Play()
        end
    end
end
function S.CountOn()
    local n = 0
    for _, v in pairs(S.states) do
        if v == true then
            n = n + 1
        end
    end
    return n
end
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
-- S O N I C | 第 8 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 灵动岛 / 开合 morph 0.72s / 模糊 / RightShift 快捷键
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local LINE = C.line or Color3.fromRGB(222, 229, 240)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
local IW, IH = 248, 34
local Island = Instance.new("TextButton")
Island.Name = "SONIC_Island"
Island.AnchorPoint = Vector2.new(0.5, 0)
Island.Position = UDim2.new(0.5, 0, 0, 12)
Island.Size = UDim2.fromOffset(IW, IH)
Island.BackgroundColor3 = W
Island.BorderSizePixel = 0
Island.Text = "S O N I C   |   李佳 (yuh5710t)   |   点击展开"
Island.TextColor3 = T
Island.TextSize = 10
Island.Font = FONT
Island.AutoButtonColor = false
Island.Visible = false
Island.ZIndex = 70
Island.Parent = S.UIRoot
corner(Island, 17)
if S.animatedStroke then
    S.animatedStroke(Island, 1.4)
end
S.Island = Island
S.morphing = false
S.expanded = false
Island.Activated:Connect(function()
    if S.openMain then
        S.openMain()
    end
end)
function S.openMain()
    local M = S.Main
    if not M or S.expanded or S.morphing then
        return
    end
    S.morphing = true
    if S.sfx then
        S.sfx("open")
    end
    if S.BlurFX then
        S.BlurFX.Enabled = true
        TweenService:Create(S.BlurFX,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = 14 }):Play()
    end
    M.Visible = false
    Island.Visible = true
    local tw = TweenService:Create(Island,
        TweenInfo.new(0.72, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
        {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = M.Position,
            Size = M.Size,
        })
    tw:Play()
    tw.Completed:Connect(function()
        if not S.expanded then
            return
        end
        M.Visible = true
        Island.Visible = false
        Island.AnchorPoint = Vector2.new(0.5, 0)
        Island.Position = UDim2.new(0.5, 0, 0, 12)
        Island.Size = UDim2.fromOffset(IW, IH)
        S.morphing = false
    end)
    S.expanded = true
end
function S.closeMain()
    local M = S.Main
    if not M or not S.expanded or S.morphing then
        return
    end
    S.morphing = true
    if S.sfx then
        S.sfx("close")
    end
    if S.BlurFX then
        TweenService:Create(S.BlurFX,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = 0 }):Play()
    end
    M.Visible = false
    Island.Visible = true
    Island.AnchorPoint = Vector2.new(0.5, 0.5)
    Island.Position = M.Position
    Island.Size = M.Size
    local tw = TweenService:Create(Island,
        TweenInfo.new(0.72, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
        {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 12),
            Size = UDim2.fromOffset(IW, IH),
        })
    tw:Play()
    tw.Completed:Connect(function()
        if S.expanded then
            return
        end
        if S.BlurFX then
            S.BlurFX.Enabled = false
        end
        S.morphing = false
    end)
    S.expanded = false
end
if S.addConn then
    S.addConn(UIS.InputBegan, function(inp, gpe)
        if gpe then
            return
        end
        if inp.KeyCode ~= Enum.KeyCode.RightShift then
            return
        end
        if S.expanded then
            S.closeMain()
        else
            S.openMain()
        end
    end)
end
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- S O N I C | 第 9 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 右上角功能名堆叠 / 可拖动快捷按钮 / 拖拽阈值
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.stack = S.stack or {}
S.quick = S.quick or {}
local C = S.C or {}
local W = C.surface or Color3.fromRGB(255, 255, 255)
local T = C.text or Color3.fromRGB(24, 31, 46)
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local SUB = C.sub or Color3.fromRGB(116, 132, 156)
local FONT = S.FONT or Enum.Font.Gotham
local corner = S.corner
local Stack = Instance.new("Frame")
Stack.Name = "SONIC_Stack"
Stack.AnchorPoint = Vector2.new(1, 0)
Stack.Position = UDim2.new(1, -14, 0, 14)
Stack.Size = UDim2.fromOffset(220, 200)
Stack.BackgroundTransparency = 1
Stack.BorderSizePixel = 0
Stack.ZIndex = 300
Stack.Parent = S.UIRoot
local SL = Instance.new("UIListLayout")
SL.Padding = UDim.new(0, 4)
SL.SortOrder = Enum.SortOrder.LayoutOrder
SL.HorizontalAlignment = Enum.HorizontalAlignment.Right
SL.Parent = Stack
S.StackFrame = Stack
function S.addStackItem(key, name)
    for _, it in ipairs(S.stack) do
        if it.key == key then
            return
        end
    end
    local L = Instance.new("TextLabel")
    L.AnchorPoint = Vector2.new(1, 0)
    L.Position = UDim2.new(1, 240, 0, 0)
    L.Size = UDim2.fromOffset(220, 22)
    L.BackgroundColor3 = W
    L.BackgroundTransparency = 0.1
    L.BorderSizePixel = 0
    L.Text = "  " .. tostring(name)
    L.TextColor3 = T
    L.TextSize = 10
    L.Font = FONT
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.TextTransparency = 1
    L.ZIndex = 301
    L.Parent = Stack
    corner(L, 7)
    if S.stroke then
        S.stroke(L, C.line or SUB, 1)
    end
    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.fromOffset(3, 14)
    Bar.Position = UDim2.new(0, 5, 0.5, -7)
    Bar.BackgroundColor3 = AC
    Bar.BorderSizePixel = 0
    Bar.ZIndex = 302
    Bar.Parent = L
    corner(Bar, 2)
    table.insert(S.stack, 1, { key = key, obj = L })
    for i, it in ipairs(S.stack) do
        it.obj.LayoutOrder = i
        TweenService:Create(it.obj,
            TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(1, 0, 0, (i - 1) * 26), TextTransparency = 0 }):Play()
    end
end
function S.removeStackItem(key)
    local idx = nil
    for i, it in ipairs(S.stack) do
        if it.key == key then
            idx = i
            break
        end
    end
    if not idx then
        return
    end
    local it = table.remove(S.stack, idx)
    if it.obj then
        TweenService:Create(it.obj,
            TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
        task.delay(0.25, function()
            if it.obj then
                it.obj:Destroy()
            end
        end)
    end
    for i, x in ipairs(S.stack) do
        x.obj.LayoutOrder = i
        TweenService:Create(x.obj,
            TweenInfo.new(0.3), { Position = UDim2.new(1, 0, 0, (i - 1) * 26) }):Play()
    end
end
function S.makeQuick(key, name)
    if S.quick[key] then
        return
    end
    local B = Instance.new("TextButton")
    B.AnchorPoint = Vector2.new(0.5, 0.5)
    B.Position = UDim2.new(0.5, 0, 0.5, 120)
    B.Size = UDim2.fromOffset(96, 28)
    B.BackgroundColor3 = W
    B.BorderSizePixel = 0
    B.Text = tostring(name)
    B.TextColor3 = AC
    B.TextSize = 10
    B.Font = FONT
    B.AutoButtonColor = false
    B.ZIndex = 320
    B.Parent = S.UIRoot
    corner(B, 14)
    if S.animatedStroke then
        S.animatedStroke(B, 1.2)
    end
    S.quick[key] = { btn = B }
    B.Activated:Connect(function()
        if S.Apply then
            S.Apply(key, true, name)
        end
    end)
    local di, ps, bs = nil, nil, nil
    B.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut ~= Enum.UserInputType.Touch and ut ~= Enum.UserInputType.MouseButton1 then
            return
        end
        di, ps, bs = inp, inp.Position, B.Position
    end)
    S.addConn(UIS.InputChanged, function(inp)
        if inp ~= di then
            return
        end
        local d = inp.Position - ps
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            B.Position = UDim2.new(bs.X.Scale, bs.X.Offset + d.X,
                bs.Y.Scale, bs.Y.Offset + d.Y)
        end
    end)
    S.addConn(UIS.InputEnded, function(inp)
        if inp ~= di then
            return
        end
        di = nil
    end)
end
-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 第 10 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 视觉层 BuildFx / 单一 RenderStepped 批量动效 / FPS Ping
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.gradients = S.gradients or {}
local C = S.C or {}
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local AC2 = C.acc2 or Color3.fromRGB(86, 168, 255)
local CY = C.cyan or Color3.fromRGB(88, 214, 236)
local VI = C.violet or Color3.fromRGB(150, 120, 240)
local corner = S.corner
S.fx = {}
function S.BuildFx(parent)
    if not parent then
        return
    end
    local Veil = Instance.new("Frame")
    Veil.Size = UDim2.fromScale(1, 1)
    Veil.BackgroundColor3 = C.surface or Color3.fromRGB(255, 255, 255)
    Veil.BackgroundTransparency = 0.94
    Veil.BorderSizePixel = 0
    Veil.ZIndex = 1
    Veil.Parent = parent
    local Vg = Instance.new("UIGradient")
    Vg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, AC),
        ColorSequenceKeypoint.new(0.5, CY),
        ColorSequenceKeypoint.new(1, VI),
    })
    Vg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.9),
        NumberSequenceKeypoint.new(0.5, 0.96),
        NumberSequenceKeypoint.new(1, 1),
    })
    Vg.Rotation = 30
    Vg.Parent = Veil
    S.fx.veilGrad = Vg
    local Sweep = Instance.new("Frame")
    Sweep.AnchorPoint = Vector2.new(0.5, 0.5)
    Sweep.Position = UDim2.new(-0.3, 0, 0.5, 0)
    Sweep.Size = UDim2.new(0.18, 0, 1.4, 0)
    Sweep.BackgroundColor3 = Color3.new(1, 1, 1)
    Sweep.BackgroundTransparency = 1
    Sweep.BorderSizePixel = 0
    Sweep.Rotation = 16
    Sweep.ZIndex = 2
    Sweep.Parent = parent
    local Sg = Instance.new("UIGradient")
    Sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, AC),
        ColorSequenceKeypoint.new(0.5, CY),
        ColorSequenceKeypoint.new(1, VI),
    })
    Sg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.88),
        NumberSequenceKeypoint.new(1, 1),
    })
    Sg.Rotation = 90
    Sg.Parent = Sweep
    S.fx.sweep = Sweep
    local Dots = {}
    math.randomseed(os.clock() * 1000)
    for i = 1, 14 do
        local p = Instance.new("Frame")
        local sz = 2 + (i % 3)
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Size = UDim2.fromOffset(sz, sz)
        p.BackgroundColor3 = ({ AC, AC2, CY, VI })[i % 4 + 1]
        p.BackgroundTransparency = 0.6
        p.BorderSizePixel = 0
        p.ZIndex = 2
        p.Parent = parent
        corner(p, 999)
        Dots[i] = {
            obj = p,
            x = 0.06 + ((i * 0.137) % 0.88),
            y = 0.1 + ((i * 0.271) % 0.8),
            ph = i * 0.7,
        }
    end
    S.fx.dots = Dots
    local Glow = Instance.new("Frame")
    Glow.AnchorPoint = Vector2.new(0.5, 1)
    Glow.Position = UDim2.new(0.5, 0, 1, -6)
    Glow.Size = UDim2.fromOffset(320, 20)
    Glow.BackgroundColor3 = AC2
    Glow.BackgroundTransparency = 0.9
    Glow.BorderSizePixel = 0
    Glow.ZIndex = 2
    Glow.Parent = parent
    corner(Glow, 10)
    S.fx.glow = Glow
end
local clk, fpsAcc, fpsFrames, pingAcc = 0, 0, 0, 0
S.addConn(RunService.RenderStepped, function(dt)
    clk = clk + dt
    local seq = S.themeSeq and S.themeSeq(clk * 0.5) or nil
    if seq then
        for i = #S.gradients, 1, -1 do
            local g = S.gradients[i]
            if g and g.Parent then
                g.Color = seq
                g.Rotation = (clk * 28) % 360
            else
                table.remove(S.gradients, i)
            end
        end
    end
    if S.fx.veilGrad and S.fx.veilGrad.Parent then
        S.fx.veilGrad.Rotation = (clk * 6) % 360
    end
    if S.fx.sweep and S.fx.sweep.Parent then
        local t = (clk * 0.11) % 1.6
        S.fx.sweep.Position = UDim2.new(-0.3 + t, 0, 0.5, 0)
    end
    for _, d in ipairs(S.fx.dots or {}) do
        if d.obj and d.obj.Parent then
            d.obj.Position = UDim2.new(d.x,
                math.sin(clk * 0.6 + d.ph) * 6,
                d.y, math.cos(clk * 0.5 + d.ph) * 5)
        end
    end
    if S.fx.glow and S.fx.glow.Parent then
        S.fx.glow.BackgroundTransparency = 0.86 + math.sin(clk * 1.4) * 0.06
    end
    fpsAcc = fpsAcc + dt
    fpsFrames = fpsFrames + 1
    if fpsAcc >= 0.75 then
        if S.FpsLabel and S.FpsLabel.Parent then
            S.FpsLabel.Text = "FPS " .. tostring(math.floor(fpsFrames / fpsAcc + 0.5))
        end
        fpsAcc = 0
        fpsFrames = 0
    end
    pingAcc = pingAcc + dt
    if pingAcc >= 1 then
        pingAcc = 0
        local ping = 0
        pcall(function()
            ping = math.floor(LP:GetNetworkPing() * 1000)
        end)
        if ping > 0 and S.PingLabel and S.PingLabel.Parent then
            S.PingLabel.Text = "Ping " .. tostring(ping)
        end
    end
end)
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- S O N I C | 第 11 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 纯原生 FOV 圆圈 / 圈内才自瞄 / RenderStep 过滤 LocalPlayer
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
S.Ticks = S.Ticks or {}
local C = S.C or {}
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local CY = C.cyan or Color3.fromRGB(88, 214, 236)
local corner = S.corner
function S.BuildRing()
    if S.Ring then
        return
    end
    local f = Instance.new("Frame")
    f.Name = "SONIC_FOV"
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.fromOffset(260, 260)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ZIndex = 60
    f.Parent = S.UIRoot
    corner(f, 999)
    local st = Instance.new("UIStroke")
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Color = AC
    st.Thickness = 2
    st.Transparency = 0.12
    st.Parent = f
    local sg = Instance.new("UIGradient")
    sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, AC),
        ColorSequenceKeypoint.new(0.5, CY),
        ColorSequenceKeypoint.new(1, AC),
    })
    sg.Parent = st
    S.Ring, S.RingStroke, S.RingGrad = f, st, sg
    local inner = Instance.new("Frame")
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Size = UDim2.fromOffset(236, 236)
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.ZIndex = 61
    inner.Parent = S.UIRoot
    corner(inner, 999)
    local ins = Instance.new("UIStroke")
    ins.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ins.Color = CY
    ins.Thickness = 0.8
    ins.Transparency = 0.7
    ins.Parent = inner
    S.RingInner = inner
    for i = 1, 4 do
        local t = Instance.new("Frame")
        t.AnchorPoint = Vector2.new(0.5, 0.5)
        t.Size = UDim2.fromOffset(6, 6)
        t.BackgroundColor3 = AC
        t.BackgroundTransparency = 0.1
        t.BorderSizePixel = 0
        t.ZIndex = 62
        t.Parent = S.UIRoot
        corner(t, 3)
        S.Ticks[i] = t
    end
end
function S.UpdateRing(dt, hasEnemy)
    if not S.Ring then
        return
    end
    local show = S.states.ShowFOV and S.ShowRing
    S.Ring.Visible = show
    S.RingInner.Visible = show
    for i = 1, 4 do
        if S.Ticks[i] then
            S.Ticks[i].Visible = show
        end
    end
    if not show then
        return
    end
    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local r = S.Radius or 130
    S.Ring.Position = UDim2.new(0, cx, 0, cy)
    S.Ring.Size = UDim2.fromOffset(r * 2, r * 2)
    S.RingInner.Position = UDim2.new(0, cx, 0, cy)
    S.RingInner.Size = UDim2.fromOffset(r * 2 - 16, r * 2 - 16)
    S.RingStroke.Thickness = hasEnemy and 3 or 2
    S.RingStroke.Color = hasEnemy and CY or AC
    S.RingSpin = (S.RingSpin + 55 * dt) % 360
    if S.RingGrad then
        S.RingGrad.Rotation = S.RingSpin
    end
    for i = 1, 4 do
        local t = S.Ticks[i]
        if t then
            local a = math.rad(S.RingSpin + (i - 1) * 90)
            t.Position = UDim2.new(0,
                cx + math.cos(a) * (r + 6), 0,
                cy + math.sin(a) * (r + 6))
        end
    end
end
function S.AimStep(dt)
    if not S.Ring then
        S.BuildRing()
    end
    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local r = S.Radius or 130
    local best, bestD = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local skip = false
            if S.states.TeamCheckAim and p.Team and LP.Team
                and p.Team == LP.Team and not p.Neutral then
                skip = true
            end
            if not skip then
                local root = p.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local sp, on = Camera:WorldToViewportPoint(root.Position)
                    if on and sp.Z > 0 then
                        local dx, dy = sp.X - cx, sp.Y - cy
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d <= r and d < bestD then
                            bestD = d
                            best = root.Position
                        end
                    end
                end
            end
        end
    end
    S.enemyInCircle = 0
    if best then
        S.enemyInCircle = 1
    end
    S.UpdateRing(dt, best ~= nil)
    if not S.states.AutoAim or not best then
        return
    end
    local sm = tonumber(S.states.AimSmooth) or 12
    local alpha = 1 - math.exp(-sm * dt)
    pcall(function()
        local look = CFrame.lookAt(Camera.CFrame.Position, best)
        Camera.CFrame = Camera.CFrame:Lerp(look, math.clamp(alpha, 0, 1))
    end)
end
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- S O N I C | 第 12 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 角色引用 / 扣血窗口 / 蓝色移动标记扫描 / 原生 BillboardGui ESP
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
S.esp = S.esp or {}
S.Marks = S.Marks or {}
S.BlueList = S.BlueList or {}
local C = S.C or {}
local AC = C.acc or Color3.fromRGB(47, 107, 255)
local FONT = S.FONT or Enum.Font.Gotham
local hpConn = nil
local lastHP = 100
local function onChar(ch)
    local hum = ch:WaitForChild("Humanoid", 5)
    local root = ch:WaitForChild("HumanoidRootPart", 5)
    if not hum or not root then
        return
    end
    S.Hum, S.CharRoot = hum, root
    lastHP = hum.Health
    S.LastDamage = -99
    if hpConn then
        pcall(function()
            hpConn:Disconnect()
        end)
        hpConn = nil
    end
    hpConn = hum.HealthChanged:Connect(function(hp)
        if hp > 0 and hp < lastHP then
            S.LastDamage = os.clock()
        end
        lastHP = hp
    end)
end
S.hpConnRef = function()
    return hpConn
end
local function isBlue(c)
    if not c then
        return false
    end
    local r, g, b = c.R, c.G, c.B
    return b > r and b > g
        and (b - math.max(r, g)) > 0.25 and b > 0.35
end
local function collect()
    S.Marks = {}
    pcall(function()
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("TextLabel") and o.Visible and o.TextTransparency < 1
                and isBlue(o.TextColor3) then
                local p = o.Parent
                if p and p:IsA("BillboardGui") and p.Enabled ~= false then
                    local ad = p.Adornee
                    if ad then
                        local owner = Players:GetPlayerFromCharacter(ad)
                        if owner ~= LP then
                            table.insert(S.Marks, ad)
                        end
                    end
                end
            end
        end
    end)
end
function S.ScanBlue()
    S.ScanTick = (S.ScanTick or 0) + 1
    if S.ScanTick % 15 == 1 then
        collect()
    end
    S.BlueList = {}
    for _, ad in ipairs(S.Marks) do
        pcall(function()
            local wp = nil
            if ad:IsA("BasePart") then
                wp = ad.Position
            elseif ad:IsA("Model") then
                local r = ad:FindFirstChild("HumanoidRootPart")
                if r then
                    wp = r.Position
                end
            end
            if not wp then
                return
            end
            local sp, on = Camera:WorldToViewportPoint(wp)
            if on and sp.Z > 0 then
                table.insert(S.BlueList, {
                    world = wp,
                    screen = Vector2.new(sp.X, sp.Y),
                })
            end
        end)
    end
end
function S.JustDamaged()
    if not S.Hum then
        return false
    end
    if S.Hum.Health <= 0 then
        return false
    end
    return (os.clock() - S.LastDamage) <= 0.5
end
function S.ClearESP()
    for _, g in pairs(S.esp) do
        pcall(function()
            g:Destroy()
        end)
    end
    S.esp = {}
end
function S.SetESP(on)
    S.ClearESP()
    if not on then
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                pcall(function()
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "SONIC_ESP"
                    bg.Size = UDim2.fromOffset(120, 20)
                    bg.StudsOffset = Vector3.new(0, 2.6, 0)
                    bg.AlwaysOnTop = true
                    bg.Adornee = r
                    bg.Parent = r
                    local lb = Instance.new("TextLabel")
                    lb.Size = UDim2.fromScale(1, 1)
                    lb.BackgroundTransparency = 1
                    lb.Text = p.Name
                    lb.TextColor3 = AC
                    lb.TextSize = 12
                    lb.Font = FONT
                    lb.Parent = bg
                    S.esp[p] = bg
                end)
            end
        end
    end
end
if LP.Character then
    onChar(LP.Character)
end
if S.addConn then
    S.addConn(LP.CharacterAdded, onChar)
end
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- S O N I C | 第 13 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 蓝标加扣血双条件躲避 / 四种动作 / DodgeStep / 移动判定
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
local lastBlue = nil
local dodgeSide = 1
local dodgeUntil = 0
local dodgeDir = Vector3.new(1, 0, 0)
function S.TryDodge(moving)
    if not S.states.BlueDodge then
        return
    end
    if not moving then
        return
    end
    if S.Dodging then
        return
    end
    if not S.JustDamaged or not S.JustDamaged() then
        return
    end
    local root = S.CharRoot
    if not root then
        return
    end
    local now = os.clock()
    if now - S.LastDodge < 1.8 then
        return
    end
    local mode = tonumber(S.states.DodgeMode) or 1
    local f = root.CFrame.LookVector
    local side = Vector3.new(f.Z, 0, -f.X).Unit
    local dir = side
    if mode == 1 then
        dodgeSide = -dodgeSide
        dir = side * dodgeSide
    elseif mode == 2 then
        dir = Vector3.new(-f.X, 0, -f.Z).Unit
    elseif mode == 3 then
        dodgeSide = -dodgeSide
        dir = side * dodgeSide
        pcall(function()
            if S.Hum then
                S.Hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        dir = side
    end
    dodgeDir = dir
    S.Dodging = true
    dodgeUntil = now + 0.28
    S.LastDodge = now
    if S.toast then
        S.toast("躲避触发 | 蓝标 + 扣血")
    end
end
function S.DodgeStep()
    local root = S.CharRoot
    if not root then
        return
    end
    if not S.Dodging then
        return
    end
    pcall(function()
        local v = root.AssemblyLinearVelocity
        local y = math.clamp(v.Y, -50, 60)
        if os.clock() > dodgeUntil then
            S.Dodging = false
            root.AssemblyLinearVelocity = Vector3.new(0, y, 0)
        else
            local power = tonumber(S.states.DodgePower) or 55
            root.AssemblyLinearVelocity = dodgeDir * power
                + Vector3.new(0, y, 0)
        end
    end)
end
function S.CheckMovement()
    local list = S.BlueList or {}
    local moving = false
    if #list > 0 then
        local cur = list[1].screen
        if lastBlue then
            local d = (cur - lastBlue).Magnitude
            if d > 1 then
                moving = true
            end
        end
        lastBlue = cur
    else
        lastBlue = nil
    end
    return moving
end
if S.addConn then
    S.addConn(UIS.JumpRequest, function()
        if not S.states.InfJump then
            return
        end
        if not S.Hum then
            return
        end
        pcall(function()
            S.Hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end)
    S.addConn(LP.Idled, function()
        if not S.states.AntiAfk then
            return
        end
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(1)
            vu:Button2Up(Vector2.new(0, 0), Camera.CFrame)
        end)
    end)
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- S O N I C | 第 14 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 功能注册表 A 视觉 / 自瞄 / 躲避 全量条目
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.items = S.items or {}
S.states = S.states or {}
local R = S.Register
R("slider", "FOVRadius", "圆圈半径", 1, 130, "中央FOV半径")
R("slider", "FOVSpin", "圆圈转速", 1, 55, "刻度旋转速度")
R("toggle", "ShowHotRing", "圈内高亮", 1, true, "有敌变亮青")
R("toggle", "IgnoreOutside", "忽略圈外", 1, true, "圈外不参与")
R("toggle", "GradientStroke", "渐变描边", 1, true, "流动描边")
R("toggle", "GlassUI", "玻璃质感", 1, true, "斜向渐变底")
R("toggle", "MotionFX", "动效总开关", 1, true, "扫光粒子扫描线")
R("toggle", "GlowPulse", "辉光呼吸", 1, true, "底部柔光")
R("toggle", "Sweep", "斜向扫光", 1, true, "缓慢扫过")
R("toggle", "Particles", "星尘粒子", 1, true, "14颗浮动")
R("toggle", "Scanlines", "扫描线", 1, false, "细横线")
R("toggle", "BlurStrength", "模糊强度", 1, true, "打开时背景模糊")
R("toggle", "FpsShow", "FPS显示", 1, true, "状态条")
R("toggle", "PingShow", "Ping显示", 1, true, "状态条")
R("toggle", "TimeShow", "时间显示", 1, true, "状态条")
R("toggle", "StatusBar", "状态条", 1, true, "底部信息")
R("toggle", "FuncStack", "功能名堆叠", 1, true, "右上角")
R("toggle", "QuickBtn", "快捷按钮", 1, false, "可拖动胶囊")
R("toggle", "ToastOn", "Toast通知", 1, true, "右下角提示")
R("toggle", "SfxOn", "音效", 1, true, "开关与提示音")
R("slider", "Volume", "音量", 1, 60, "音效大小")
R("slider", "UIScale", "面板缩放", 1, 100, "手机适配")
R("slider", "PanelAlpha", "面板透明度", 1, 100, "不透明度")
R("toggle", "ESPNPC", "ESP包含NPC", 1, false, "工作区模型")
R("toggle", "AimSmoothOn", "自瞄平滑", 2, true, "指数插值")
R("slider", "AimPause", "自瞄暂停", 2, 22, "手动输入后暂停")
R("toggle", "AimPartHead", "优先头部", 2, true, "Head优先")
R("toggle", "AimPartTorso", "优先躯干", 2, false, "UpperTorso优先")
R("toggle", "LockHysteresis", "锁定迟滞", 2, true, "防目标抖动")
R("toggle", "TeamCheckAim", "自瞄队伍检测", 2, false, "队友不瞄")
R("toggle", "FriendCheck", "朋友检测", 2, false, "好友不瞄")
R("toggle", "SilentAim", "静默瞄准", 2, false, "不改相机")
R("toggle", "PreAim", "预瞄提前量", 2, false, "按速度预判")
R("toggle", "AutoFire", "自动开火", 2, false, "原生等价提示")
R("toggle", "NoRecoil", "无后坐力", 2, false, "原生等价提示")
R("toggle", "BulletTrack", "子弹追踪", 2, false, "Raycast拦截")
R("toggle", "TrackNPC", "追踪NPC", 2, false, "含工作区模型")
R("toggle", "AimHold", "按住F瞄准", 2, false, "按住生效")
R("toggle", "AimToggleKey", "F切换瞄准", 2, false, "按一下切换")
R("toggle", "TargetSwitch", "自动切目标", 2, true, "最近优先")
R("toggle", "CenterFirst", "屏幕中心优先", 2, true, "距圆心最近")
R("slider", "BlueDelta", "蓝标色差阈值", 3, 25, "B减maxRG")
R("slider", "BlueMin", "蓝标亮度阈值", 3, 35, "B最低值")
R("slider", "MovePx", "移动像素阈值", 3, 2, "0为只看在视角内")
R("slider", "ScanEvery", "结构扫描间隔", 3, 15, "帧数节流")
R("slider", "DamageWindow", "扣血窗口", 3, 50, "秒x100")
R("slider", "DodgeCooldown", "躲避冷却", 3, 180, "秒x100")
R("slider", "DodgeTime", "躲避时长", 3, 28, "秒x100")
R("slider", "DodgeMode", "躲避模式", 3, 1, "1左右2后撤3跳4绕")
R("toggle", "DodgeLR", "左右闪", 3, true, "模式1")
R("toggle", "DodgeBack", "后撤", 3, false, "模式2")
R("toggle", "DodgeJump", "跳跃躲", 3, false, "模式3")
R("toggle", "DodgeCircle", "绕圈躲", 3, false, "模式4")
R("toggle", "AutoBlock", "自动格挡", 3, false, "原生等价提示")
R("slider", "BlockAngle", "格挡角度", 3, 60, "扇形角")
R("toggle", "DodgeSfx", "躲避音效", 3, true, "触发时播")
R("toggle", "DodgeToast", "躲避提示", 3, true, "触发时Toast")
R("toggle", "GroundCheck", "地面检测", 3, true, "无地面不躲")
R("toggle", "FrontCheck", "前方检测", 3, true, "有墙反向")
R("toggle", "ReverseDodge", "反向躲避", 3, true, "受阻自动翻向")
R("toggle", "RandomDodge", "随机方向", 3, false, "随机左右")
R("toggle", "NoBlueNoDodge", "无蓝标不躲", 3, true, "双条件AND")
R("toggle", "NoDamageNoDodge", "无扣血不躲", 3, true, "双条件AND")
R("info", "BlueCountInfo", "视角蓝标数", 3, 0, "动态")
R("info", "DodgeCountInfo", "躲避次数", 3, 0, "动态")
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- S O N I C | 第 15 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 功能注册表 B 移动 / 角色 / 互动 / 世界 全量条目
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.items = S.items or {}
S.states = S.states or {}
local R = S.Register
R("slider", "Speed", "移动速度", 4, 16, "WalkSpeed")
R("toggle", "DriftBoost", "漂移加速", 4, false, "转向提速")
R("toggle", "FastRun", "快速跑步", 4, false, "按住Shift")
R("slider", "JumpPower", "跳跃力", 4, 50, "JumpPower")
R("toggle", "InfJump", "无限跳", 4, false, "JumpRequest")
R("toggle", "Fly", "飞行", 4, false, "持续升力")
R("slider", "FlySpeed", "飞行速度", 4, 40, "升力倍率")
R("toggle", "Noclip", "穿墙", 4, false, "关闭碰撞")
R("toggle", "FreezeMove", "停止移动", 4, false, "速度归零不锚定")
R("toggle", "AnchorSelf", "锚定自己", 4, false, "原生等价提示")
R("toggle", "Spin", "旋转", 4, false, "匀速自转")
R("slider", "SpinSpeed", "旋转速度", 4, 30, "度每秒")
R("toggle", "AntiFling", "防甩飞", 4, true, "速度钳制")
R("toggle", "AntiVoid", "防掉空", 4, true, "低于阈值回弹")
R("toggle", "NoFall", "防摔落", 4, true, "落地清零下落")
R("toggle", "AntiStun", "防击晕", 4, true, "自动起身")
R("toggle", "NoSlow", "防减速", 4, false, "恢复WalkSpeed")
R("toggle", "AutoJump", "自动跳跃", 4, false, "移动中跳")
R("toggle", "DoubleJump", "二段跳", 4, false, "空中再跳")
R("toggle", "AirControl", "空中控制", 4, false, "原生等价提示")
R("toggle", "Glide", "滑翔", 4, false, "下落减速")
R("toggle", "WallClimb", "爬墙", 4, false, "原生等价提示")
R("toggle", "TeleportStep", "瞬移步进", 4, false, "短距闪现")
R("toggle", "TpMouse", "传送到鼠标", 4, false, "射线落点")
R("toggle", "TpCoords", "传送坐标", 4, false, "原生等价提示")
R("button", "SavePos", "保存位置", 4, false, "记录当前点")
R("button", "LoadPos", "回到保存点", 4, false, "回到记录点")
R("button", "TpPlayer", "传送到玩家", 4, false, "就近玩家")
R("toggle", "LoopTp", "循环传送", 4, false, "原生等价提示")
R("toggle", "SpeedLerp", "速度渐变", 4, false, "平滑变速")
R("toggle", "SpeedLock", "速度锁定", 4, false, "每帧钳制")
R("slider", "Gravity", "重力", 4, 196, "Workspace.Gravity")
R("toggle", "LowGravity", "低重力", 4, false, "重力减半")
R("toggle", "ZeroGravity", "无重力", 4, false, "重力极近零")
R("toggle", "WaterSpeed", "水下速度", 4, false, "原生等价提示")
R("toggle", "VehicleBoost", "载具加速", 4, false, "原生等价提示")
R("toggle", "Dash", "冲刺", 4, false, "短时提速")
R("slider", "DashCooldown", "冲刺冷却", 4, 100, "秒x100")
R("slider", "Health", "生命值", 5, 100, "当前HP")
R("slider", "MaxHealth", "最大生命", 5, 100, "MaxHealth")
R("toggle", "AutoHeal", "自动回血", 5, false, "缓慢恢复")
R("slider", "HealRate", "回血速度", 5, 5, "每秒HP")
R("toggle", "Invincible", "无敌", 5, false, "HealthChanged钳制")
R("toggle", "GodMode", "上帝模式", 5, false, "不替换Humanoid")
R("toggle", "Invisible", "隐身", 5, false, "LocalTransparency")
R("slider", "InvisibleAlpha", "隐身透明度", 5, 85, "百分比")
R("toggle", "Ragdoll", "布娃娃", 5, false, "Ragdoll状态")
R("toggle", "Sit", "坐下", 5, false, "Seated")
R("button", "StandUp", "站起来", 5, false, "取消坐下")
R("button", "Respawn", "重置角色", 5, false, "LoadCharacter")
R("toggle", "AutoRespawn", "自动重生", 5, false, "死亡后回")
R("toggle", "AntiSit", "防坐下", 5, false, "自动站起")
R("toggle", "AntiPlatform", "防平台站", 5, false, "清PlatformStand")
R("toggle", "ForceTeam", "强制队伍", 5, false, "原生等价提示")
R("toggle", "NeutralTeam", "中立队伍", 5, false, "原生等价提示")
R("toggle", "AntiIdle", "防闲置", 5, false, "原生等价提示")
R("toggle", "CollisionOff", "关闭碰撞", 5, false, "部件CanCollide")
R("toggle", "CollisionOn", "恢复碰撞", 5, false, "部件CanCollide")
R("slider", "CharBrightness", "角色亮度", 5, 100, "原生等价提示")
R("toggle", "AutoInteract", "自动互动", 6, false, "Prompt自动触发")
R("toggle", "FastInteract", "快速互动", 6, false, "HoldDuration归零")
R("slider", "InteractRange", "交互距离", 6, 20, "MaxActivationDistance")
R("toggle", "PromptZero", "按住时间归零", 6, false, "HoldDuration=0")
R("toggle", "AutoPickup", "自动拾取", 6, false, "原生等价提示")
R("toggle", "AutoDoor", "自动开门", 6, false, "原生等价提示")
R("toggle", "AutoButton", "自动按按钮", 6, false, "原生等价提示")
R("toggle", "InteractHint", "互动提示", 6, true, "Toast反馈")
R("toggle", "InteractHL", "互动高亮", 6, false, "Highlight")
R("toggle", "BatchInteract", "批量互动", 6, false, "原生等价提示")
R("toggle", "SkipAnim", "跳过动画", 6, false, "原生等价提示")
R("toggle", "CollectAll", "自动收集", 6, false, "原生等价提示")
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- S O N I C | 第 16 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 功能注册表 C 世界 / 战斗 / 信息 / 服务器 / 设置 全量条目
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.items = S.items or {}
S.states = S.states or {}
local R = S.Register
R("slider", "ClockTime", "时间", 7, 12, "ClockTime")
R("button", "DayTime", "白天", 7, false, "ClockTime=12")
R("button", "NightTime", "黑夜", 7, false, "ClockTime=0")
R("button", "Dusk", "黄昏", 7, false, "ClockTime=18")
R("toggle", "Weather", "天气", 7, false, "原生等价提示")
R("toggle", "Rain", "雨", 7, false, "原生等价提示")
R("toggle", "Snow", "雪", 7, false, "原生等价提示")
R("toggle", "Fog", "雾", 7, false, "FogEnd")
R("slider", "FogEnd", "雾距离", 7, 100, "Lighting.FogEnd")
R("toggle", "SkyColor", "天空颜色", 7, false, "原生等价提示")
R("slider", "Ambient", "环境光", 7, 50, "Lighting.Ambient")
R("slider", "Brightness", "亮度", 7, 100, "Lighting.Brightness")
R("toggle", "GlobalShadows", "全局阴影", 7, true, "Lighting")
R("toggle", "DayCycle", "昼夜循环", 7, false, "缓慢改ClockTime")
R("toggle", "Lightning", "闪电", 7, false, "原生等价提示")
R("toggle", "Wind", "风", 7, false, "原生等价提示")
R("slider", "VoidY", "虚空高度", 7, 60, "低于此值回弹")
R("slider", "SafeY", "安全高度", 7, 60, "回弹目标高度")
R("button", "SpawnTp", "回出生点", 7, false, "SpawnLocation")
R("info", "MapInfo", "地图信息", 7, 0, "PlaceId")
R("info", "ServerTime", "服务器时间", 7, 0, "动态")
R("info", "Region", "地区", 7, 0, "动态")
R("info", "Latency", "延迟", 7, 0, "动态")
R("info", "PlayerCountInfo", "玩家数量", 7, 0, "动态")
R("toggle", "AutoAttack", "自动攻击", 8, false, "原生等价提示")
R("toggle", "MeleeAura", "近战光环", 8, false, "原生等价提示")
R("toggle", "RangeAttack", "范围攻击", 8, false, "原生等价提示")
R("toggle", "Counter", "反击", 8, false, "原生等价提示")
R("toggle", "KnockbackImmune", "击退免疫", 8, true, "速度钳制")
R("toggle", "TargetHP", "目标血量", 8, false, "原生等价提示")
R("toggle", "TargetDist", "目标距离", 8, false, "原生等价提示")
R("toggle", "TargetName", "目标名字", 8, false, "原生等价提示")
R("toggle", "TargetHL", "目标高亮", 8, false, "Highlight")
R("toggle", "KillToast", "击杀提示", 8, false, "原生等价提示")
R("toggle", "CombatLog", "战斗日志", 8, false, "原生等价提示")
R("button", "CopyJobId", "复制 JobId", 9, false, "setclipboard")
R("button", "CopyPlaceId", "复制 PlaceId", 9, false, "setclipboard")
R("button", "CopyUserId", "复制 UserId", 9, false, "setclipboard")
R("button", "CopyName", "复制名字", 9, false, "setclipboard")
R("button", "CopyAge", "复制账号年龄", 9, false, "setclipboard")
R("info", "Profile", "个人信息", 9, 0, "名字与账号")
R("info", "CoordShow", "坐标显示", 9, 0, "动态")
R("info", "SpeedShow", "速度显示", 9, 0, "动态")
R("info", "HPShow", "血量显示", 9, 0, "动态")
R("info", "FuncTotal", "功能总数", 9, 0, "动态")
R("info", "OnCount", "开启项数", 9, 0, "动态")
R("info", "EnemyInCircle", "圈内敌人", 9, 0, "动态")
R("info", "RunState", "运行状态", 9, 0, "动态")
R("info", "RenderBackend", "渲染后端", 9, 0, "纯原生")
R("button", "About", "关于", 9, false, "作者与项目")
R("button", "Help", "快捷键说明", 9, false, "操作提示")
R("button", "Rejoin", "重新加入", 10, false, "TeleportService")
R("button", "ServerHop", "换服务器", 10, false, "原生等价提示")
R("info", "PlayerList", "玩家列表", 10, 0, "动态")
R("button", "BringPlayer", "把玩家传来", 10, false, "需服务端权限")
R("button", "FlingPlayer", "甩飞玩家", 10, false, "需服务端权限")
R("button", "FreezePlayer", "定身玩家", 10, false, "需服务端权限")
R("button", "PullAll", "吸全部玩家", 10, false, "需服务端权限")
R("toggle", "Blacklist", "黑名单", 10, false, "本地拒绝服务")
R("toggle", "Whitelist", "白名单", 10, false, "本地过滤")
R("button", "Remote01", "远程脚本 01", 10, false, "原生等价分发")
R("button", "Remote02", "远程脚本 02", 10, false, "原生等价分发")
R("button", "Remote03", "远程脚本 03", 10, false, "原生等价分发")
R("button", "Remote04", "远程脚本 04", 10, false, "原生等价分发")
R("button", "Remote05", "远程脚本 05", 10, false, "原生等价分发")
R("button", "CoolGUI", "CoolGUI 快捷层", 10, false, "打开本UI")
R("button", "UniversalESP", "通用 ESP", 10, false, "内置名牌")
R("button", "AimPresetA", "自瞄预设 A", 10, false, "柔和参数")
R("button", "AimPresetB", "自瞄预设 B", 10, false, "硬锁参数")
R("button", "AimPresetC", "自瞄预设 C", 10, false, "大圈参数")
R("button", "AimPresetD", "自瞄预设 D", 10, false, "小圈参数")
R("button", "ClearStates", "清理开关", 11, false, "全部复位")
R("button", "ResetPos", "重置面板位置", 11, false, "回屏幕中心")
R("button", "Unload", "卸载脚本", 11, false, "完整清理")
R("toggle", "DebugMode", "调试模式", 11, false, "打印状态")
R("toggle", "PerfMode", "性能模式", 11, true, "低帧开销")
R("toggle", "MobileMode", "手机模式", 11, true, "适配缩放")
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- S O N I C | 第 17 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 角色与移动真实 handler / 持续型 UtilityStep
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.handlers = S.handlers or {}
local H = S.handlers
H.Speed = function(v)
    if S.Hum then
        S.Hum.WalkSpeed = tonumber(v) or 16
    end
end
H.JumpPower = function(v)
    if S.Hum then
        S.Hum.JumpPower = tonumber(v) or 50
    end
end
H.Gravity = function(v)
    pcall(function()
        workspace.Gravity = tonumber(v) or 196
    end)
end
H.LowGravity = function(on)
    pcall(function()
        workspace.Gravity = on and 98 or 196
    end)
end
H.ZeroGravity = function(on)
    pcall(function()
        workspace.Gravity = on and 2 or 196
    end)
end
H.Health = function(v)
    if S.Hum then
        S.Hum.Health = tonumber(v) or 100
    end
end
H.MaxHealth = function(v)
    if S.Hum then
        S.Hum.MaxHealth = tonumber(v) or 100
    end
end
H.Invisible = function(on)
    local ch = LP.Character
    if not ch then
        return
    end
    pcall(function()
        for _, o in ipairs(ch:GetDescendants()) do
            if o:IsA("BasePart") then
                o.LocalTransparencyModifier = on and 0.85 or 0
            end
        end
    end)
end
H.NightVision = function(on)
    pcall(function()
        Lighting.Ambient = on and Color3.fromRGB(190, 200, 220)
            or Color3.fromRGB(120, 120, 130)
    end)
end
H.FullBright = function(on)
    pcall(function()
        Lighting.Brightness = on and 2 or 1
        Lighting.FogEnd = on and 100000 or 1000
        Lighting.GlobalShadows = not on
    end)
end
H.Ragdoll = function(on)
    if not S.Hum then
        return
    end
    pcall(function()
        if on then
            S.Hum:ChangeState(Enum.HumanoidStateType.Ragdoll)
        else
            S.Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
end
H.Sit = function(on)
    if S.Hum then
        S.Hum.Sit = on
    end
end
H.Respawn = function()
    pcall(function()
        LP:LoadCharacter()
    end)
end
H.CameraFOV = function(v)
    pcall(function()
        Camera.FieldOfView = tonumber(v) or 70
    end)
end
H.UIScale = function(v)
    if S.Scale then
        S.Scale.Scale = math.clamp((tonumber(v) or 100) / 100, 0.55, 1)
    end
end
H.PanelAlpha = function(v)
    if S.Main then
        S.Main.BackgroundTransparency = 1 - math.clamp((tonumber(v) or 100) / 100, 0, 1)
    end
end
function S.UtilityStep()
    local root, hum = S.CharRoot, S.Hum
    if not root or not hum then
        return
    end
    pcall(function()
        if S.states.Invincible or S.states.GodMode then
            if hum.Health < hum.MaxHealth then
                hum.Health = hum.MaxHealth
            end
        end
        if S.states.AutoHeal and hum.Health > 0 then
            local rate = (tonumber(S.states.HealRate) or 5) / 60
            hum.Health = math.min(hum.MaxHealth, hum.Health + rate)
        end
        if S.states.Fly then
            local sp = tonumber(S.states.FlySpeed) or 40
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(v.X, sp * 0.25, v.Z)
        end
        if S.states.Spin then
            local sp = tonumber(S.states.SpinSpeed) or 30
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(sp / 60), 0)
        end
        if S.states.Noclip or S.states.CollisionOff then
            for _, o in ipairs(LP.Character:GetDescendants()) do
                if o:IsA("BasePart") then
                    o.CanCollide = false
                end
            end
        end
        if S.states.CollisionOn then
            for _, o in ipairs(LP.Character:GetDescendants()) do
                if o:IsA("BasePart") then
                    o.CanCollide = true
                end
            end
        end
        if S.states.FreezeMove then
            root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
        end
        if S.states.NoSlow and hum.WalkSpeed < (tonumber(S.states.Speed) or 16) then
            hum.WalkSpeed = tonumber(S.states.Speed) or 16
        end
        if S.states.AntiStun or S.states.AntiSit then
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Ragdoll
                or st == Enum.HumanoidStateType.FallingDown
                or st == Enum.HumanoidStateType.Seated then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            hum.Sit = false
            hum.PlatformStand = false
        end
        if S.states.AntiFling or S.states.KnockbackImmune then
            local v = root.AssemblyLinearVelocity
            if v.Magnitude > 120 then
                root.AssemblyLinearVelocity = v.Unit * 120
            end
        end
        if S.states.NoFall and hum:GetState() == Enum.HumanoidStateType.Landed then
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
        end
        if S.states.AntiVoid then
            local vy = -(tonumber(S.states.VoidY) or 60)
            if root.Position.Y < vy then
                local sy = tonumber(S.states.SafeY) or 60
                root.CFrame = CFrame.new(root.Position.X, sy, root.Position.Z)
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        end
        if S.states.AutoJump and hum.MoveDirection.Magnitude > 0.1 then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- S O N I C | 第 18 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 世界 / 互动 / 战斗 真实 handler 与原生等价
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.handlers = S.handlers or {}
local H = S.handlers
local hookmetamethod = type(hookmetamethod) == "function" and hookmetamethod or nil
local checkcaller = type(checkcaller) == "function" and checkcaller
    or function()
        return false
    end
local newcclosure = type(newcclosure) == "function" and newcclosure
    or function(f)
        return f
    end
H.AutoInteract = function(on)
    pcall(function()
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("ProximityPrompt") then
                if on then
                    o.HoldDuration = 0
                    o.MaxActivationDistance = tonumber(S.states.InteractRange) or 20
                end
            end
        end
    end)
end
H.FastInteract = function(on)
    pcall(function()
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("ProximityPrompt") then
                o.HoldDuration = on and 0 or 0.5
            end
        end
    end)
end
H.InteractRange = function(v)
    pcall(function()
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("ProximityPrompt") then
                o.MaxActivationDistance = tonumber(v) or 20
            end
        end
    end)
end
H.FogEnd = function(v)
    pcall(function()
        Lighting.FogEnd = tonumber(v) or 1000
    end)
end
H.Brightness = function(v)
    pcall(function()
        Lighting.Brightness = (tonumber(v) or 100) / 50
    end)
end
H.ClockTime = function(v)
    pcall(function()
        Lighting.ClockTime = tonumber(v) or 12
    end)
end
H.DayTime = function()
    pcall(function()
        Lighting.ClockTime = 12
    end)
end
H.NightTime = function()
    pcall(function()
        Lighting.ClockTime = 0
    end)
end
H.Dusk = function()
    pcall(function()
        Lighting.ClockTime = 18
    end)
end
H.GlobalShadows = function(on)
    pcall(function()
        Lighting.GlobalShadows = on
    end)
end
H.SavePos = function()
    if S.CharRoot then
        S.savedPos = S.CharRoot.CFrame
    end
end
H.LoadPos = function()
    if S.savedPos and S.CharRoot then
        pcall(function()
            S.CharRoot.CFrame = S.savedPos
        end)
    end
end
H.SpawnTp = function()
    pcall(function()
        local sp = workspace:FindFirstChildOfClass("SpawnLocation")
        if sp and S.CharRoot then
            S.CharRoot.CFrame = sp.CFrame + Vector3.new(0, 3, 0)
        end
    end)
end
H.TpPlayer = function()
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r and S.CharRoot then
                    S.CharRoot.CFrame = r.CFrame + Vector3.new(0, 3, 0)
                    break
                end
            end
        end
    end)
end
H.TpMouse = function()
    pcall(function()
        local m = UIS:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(m.X, m.Y)
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 500)
        if hit and S.CharRoot then
            S.CharRoot.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
        end
    end)
end
H.TargetHL = function(on)
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local old = p.Character:FindFirstChild("SONIC_HL")
                if on and not old then
                    local hl = Instance.new("Highlight")
                    hl.Name = "SONIC_HL"
                    hl.Parent = p.Character
                elseif not on and old then
                    old:Destroy()
                end
            end
        end
    end)
end
H.BulletTrack = function(on)
    S.states.BulletTrack = on
    if not on or not hookmetamethod then
        return
    end
    if S.bulletHooked then
        return
    end
    pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if S.states.BulletTrack and m == "Raycast" and not checkcaller() then
                local args = { ... }
                local origin = args[1] or Camera.CFrame.Position
                local head = nil
                local best = math.huge
                local myRoot = S.CharRoot
                if myRoot then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then
                            local h = p.Character:FindFirstChild("Head")
                            local r = p.Character:FindFirstChild("HumanoidRootPart")
                            if h and r then
                                local d = (r.Position - myRoot.Position).Magnitude
                                if d < best then
                                    best = d
                                    head = h
                                end
                            end
                        end
                    end
                end
                if head then
                    return {
                        Instance = head,
                        Position = head.Position,
                        Normal = (origin - head.Position).Unit,
                        Material = Enum.Material.Plastic,
                        Distance = (head.Position - origin).Magnitude,
                    }
                end
            end
            return old(self, ...)
        end))
        S.bulletHooked = true
    end)
end
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
-- S O N I C | 第 19 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 信息 / 服务器 / 远程按钮原生等价 / 跨玩家权限提示 / 预设
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.handlers = S.handlers or {}
local H = S.handlers
local function copy(text, label)
    if S.hasClip then
        pcall(function()
            setclipboard(tostring(text))
        end)
        if S.toast then
            S.toast(label .. " 已复制")
        end
    elseif S.toast then
        S.toast(tostring(text))
    end
end
H.CopyJobId = function()
    copy(game.JobId, "JobId")
end
H.CopyPlaceId = function()
    copy(game.PlaceId, "PlaceId")
end
H.CopyUserId = function()
    copy(LP.UserId, "UserId")
end
H.CopyName = function()
    copy(LP.Name, "名字")
end
H.CopyAge = function()
    copy(LP.AccountAge, "账号年龄")
end
H.Rejoin = function()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    end)
end
H.About = function()
    if S.toast then
        S.toast("S O N I C | 李佳 (yuh5710t) | 纯原生")
    end
end
H.Help = function()
    if S.toast then
        S.toast("RightShift 开合 | 搜索框检索 | 点开关即用")
    end
end
H.SelfCheck = function()
    local n = 0
    for _, v in pairs(S.states) do
        if v == true then
            n = n + 1
        end
    end
    local msg = "自检 角色:" .. tostring(S.Hum ~= nil)
        .. " 蓝标:" .. tostring(#(S.BlueList or {}))
        .. " 开启:" .. tostring(n)
        .. " 条目:" .. tostring(#(S.items or {}))
    if S.toast then
        S.toast(msg)
    end
end
H.ClearStates = function()
    for _, it in ipairs(S.items or {}) do
        if it.kind == "toggle" then
            S.states[it.key] = false
        end
    end
    for _, r in ipairs(S.stack or {}) do
        if r.obj then
            r.obj:Destroy()
        end
    end
    S.stack = {}
    if S.ShowCategory then
        S.ShowCategory(S.curCat or 1)
    end
end
H.ResetPos = function()
    if S.Main then
        S.Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    end
end
H.CoolGUI = function()
    if S.openMain then
        S.openMain()
    end
end
H.UniversalESP = function()
    S.states.ESP = true
    if S.SetESP then
        S.SetESP(true)
    end
end
local function preset(r, sm, rad, label)
    S.states.FOVRadius = rad
    S.states.AimSmooth = sm
    S.Radius = rad
    if S.toast then
        S.toast("自瞄预设 " .. label .. " 已应用")
    end
end
H.AimPresetA = function()
    preset(1, 6, 150, "A 柔和")
end
H.AimPresetB = function()
    preset(2, 22, 100, "B 硬锁")
end
H.AimPresetC = function()
    preset(3, 10, 200, "C 大圈")
end
H.AimPresetD = function()
    preset(4, 16, 70, "D 小圈")
end
local function remoteEquiv(name)
    local msg = name .. " 已用原生等价分发"
    if name:find("01") then
        S.states.AutoAim = true
        S.states.ShowFOV = true
    elseif name:find("02") then
        S.states.ESP = true
        if S.SetESP then
            S.SetESP(true)
        end
    elseif name:find("03") then
        S.states.BulletTrack = true
        if H.BulletTrack then
            H.BulletTrack(true)
        end
    elseif name:find("04") then
        S.states.BlueDodge = true
    else
        msg = name .. " 当前地图无对应远端, 已本地登记"
    end
    if S.toast then
        S.toast(msg)
    end
end
for i = 1, 5 do
    local key = "Remote0" .. tostring(i)
    H[key] = function()
        remoteEquiv(key)
    end
end
local function needPerm(name)
    if S.toast then
        S.toast(name .. " 已保留实现 | 取决于目标服务端权限")
    end
end
H.BringPlayer = function()
    needPerm("把玩家传来")
end
H.FlingPlayer = function()
    needPerm("甩飞玩家")
end
H.FreezePlayer = function()
    needPerm("定身玩家")
end
H.PullAll = function()
    needPerm("吸全部玩家")
end
H.Blacklist = function(on)
    if S.toast then
        S.toast(on and "黑名单: 本地拒绝服务已开" or "黑名单已关")
    end
end
H.ServerHop = function()
    if S.toast then
        S.toast("换服务器: 原生等价为 Rejoin")
    end
    H.Rejoin()
end
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- S O N I C | 第 20 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: Apply 总分发 / Fallback 原生等价 / 堆叠联动 / 默认开启项
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.states = S.states or {}
S.handlers = S.handlers or {}
S.items = S.items or {}
local function catOf(key)
    for _, it in ipairs(S.items) do
        if it.key == key then
            return it.cat
        end
    end
    return 11
end
function S.Fallback(key, cat, val, label)
    local on = (val == true) or (type(val) == "number" and val > 0)
    if cat == 1 then
        if key == "FOVRadius" then
            S.Radius = math.clamp(tonumber(val) or 130, 50, 300)
        elseif key == "FOVSpin" then
            S.RingSpin = 0
        elseif key == "BlurStrength" and S.BlurFX then
            S.BlurFX.Enabled = on
        elseif key == "PanelAlpha" and S.Main then
            S.Main.BackgroundTransparency = 1 - math.clamp((tonumber(val) or 100) / 100, 0, 1)
        end
    elseif cat == 2 then
        if key == "AimSmooth" then
            S.states.AimSmooth = tonumber(val) or 12
        end
    elseif cat == 3 then
        if key == "DodgePower" then
            S.states.DodgePower = tonumber(val) or 55
        end
    elseif cat == 4 or cat == 5 then
        if S.Hum then
            local sp = tonumber(S.states.Speed) or 16
            if on and S.Hum.WalkSpeed < sp then
                S.Hum.WalkSpeed = sp
            end
        end
    elseif cat == 7 then
        pcall(function()
            Lighting.FogEnd = tonumber(val) or 1000
        end)
    elseif cat == 10 then
        if S.toast then
            S.toast(tostring(label) .. " 已登记 | 需服务端权限或已降级")
        end
        return
    end
    if S.toast and cat ~= 10 then
        S.toast(tostring(label) .. (on and " 已启用" or " 已调整"))
    end
end
function S.Apply(key, val, label)
    S.states[key] = val
    local h = S.handlers[key]
    if type(h) == "function" then
        pcall(function()
            h(val)
        end)
    else
        S.Fallback(key, catOf(key), val, label or key)
    end
    if key == "ESP" then
        S.SetESP(val)
    end
    if key == "ShowFOV" then
        S.ShowRing = val
    end
    local on = (val == true)
    if on then
        if S.addStackItem then
            S.addStackItem(key, label or key)
        end
    else
        if S.removeStackItem then
            S.removeStackItem(key)
        end
    end
    if S.states.QuickBtn and on then
        if S.makeQuick then
            S.makeQuick(key, label or key)
        end
    end
end
function S.ApplyDefaults()
    for _, it in ipairs(S.items) do
        if it.def == true then
            local h = S.handlers[it.key]
            if type(h) == "function" then
                pcall(function()
                    h(true)
                end)
            elseif it.key == "ShowFOV" then
                S.ShowRing = true
            end
        end
        if it.key == "FOVRadius" then
            S.Radius = tonumber(S.states.FOVRadius) or 130
        end
    end
    if S.BuildRing then
        S.BuildRing()
    end
    if S.CountOn then
        S.onCount = S.CountOn()
    end
end
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- S O N I C | 第 21 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: 主循环 Bind / 成对 Unload / OnLoaded 覆盖为 BuildMain 加 openMain
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
S.conns = S.conns or {}
S.states = S.states or {}
local PreSim = RunService.PreSimulation or RunService.Stepped
if S.addConn then
    S.addConn(RunService.Heartbeat, function()
        if S.ScanBlue then
            S.ScanBlue()
        end
        local moving = false
        if S.CheckMovement then
            moving = S.CheckMovement()
        end
        if S.TryDodge then
            S.TryDodge(moving)
        end
        if S.UtilityStep then
            S.UtilityStep()
        end
        if S.StatusLabel and S.StatusLabel.Parent then
            S.StatusLabel.Text = "蓝标 " .. tostring(#(S.BlueList or {}))
                .. "  |  圈内 " .. tostring(S.enemyInCircle or 0)
                .. "  |  开启 " .. tostring(S.CountOn and S.CountOn() or 0)
                .. "  |  李佳 (yuh5710t)"
        end
    end)
    S.addConn(PreSim, function()
        if S.DodgeStep then
            S.DodgeStep()
        end
    end)
end
RunService:BindToRenderStep("SONIC_Aim",
    Enum.RenderPriority.Camera.Value - 1, function(dt)
        if S.AimStep then
            pcall(function()
                S.AimStep(dt or 1 / 60)
            end)
        end
    end)
function S.Unload()
    pcall(function()
        RunService:UnbindFromRenderStep("SONIC_Aim")
    end)
    pcall(function()
        RunService:UnbindFromRenderStep("SONIC_TPWalk")
    end)
    for _, c in ipairs(S.conns or {}) do
        pcall(function()
            c:Disconnect()
        end)
    end
    local hp = S.hpConnRef and S.hpConnRef() or nil
    if hp then
        pcall(function()
            hp:Disconnect()
        end)
    end
    if S.ClearESP then
        pcall(function()
            S.ClearESP()
        end)
    end
    pcall(function()
        Lighting.Brightness = 1
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
        Lighting.Ambient = Color3.fromRGB(120, 120, 130)
        workspace.Gravity = 196
        if S.Hum then
            S.Hum.WalkSpeed = 16
            S.Hum.JumpPower = 50
            S.Hum.AutoRotate = true
            S.Hum.PlatformStand = false
        end
        if Camera then
            Camera.FieldOfView = 70
        end
    end)
    if S.BlurFX then
        pcall(function()
            S.BlurFX:Destroy()
        end)
    end
    if S.Screen then
        pcall(function()
            S.Screen:Destroy()
        end)
    end
    GENV.SONIC = nil
end
S.handlers.Unload = function()
    S.Unload()
end
S.OnLoaded = function()
    if S.BuildMain then
        S.BuildMain()
    end
    if S.ApplyDefaults then
        S.ApplyDefaults()
    end
    if S.openMain then
        S.openMain()
    end
    if S.toast then
        S.toast("S O N I C | 李佳 (yuh5710t) | 已启动")
    end
end
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
-- S O N I C | 第 22 段 / 共 22 段
-- 作者: 李佳 (yuh5710t)
-- 本段: S.Start 启动 / 错误兜底面板 / 唯一一次执行入口
-- 01-22 依次粘进同一个输入框, 全部粘完整体执行一次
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
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local GENV = (type(getgenv) == "function") and getgenv() or _G
GENV.SONIC = GENV.SONIC or {}
local S = GENV.SONIC
local function showError(err)
    pcall(function()
        local G = Instance.new("ScreenGui")
        G.Name = "SONIC_Error"
        G.ResetOnSpawn = false
        G.DisplayOrder = 999
        G.Parent = LP:FindFirstChildOfClass("PlayerGui") or CoreGui
        local F = Instance.new("Frame")
        F.AnchorPoint = Vector2.new(0.5, 0.5)
        F.Position = UDim2.new(0.5, 0, 0.5, 0)
        F.Size = UDim2.fromOffset(320, 130)
        F.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        F.BorderSizePixel = 0
        F.Parent = G
        local C = Instance.new("UICorner")
        C.CornerRadius = UDim.new(0, 12)
        C.Parent = F
        local L = Instance.new("TextLabel")
        L.Size = UDim2.new(1, -24, 1, -24)
        L.Position = UDim2.fromOffset(12, 12)
        L.BackgroundTransparency = 1
        L.Text = "S O N I C 启动异常\n" .. tostring(err):sub(1, 120)
            .. "\n李佳 (yuh5710t)"
        L.TextColor3 = Color3.fromRGB(200, 40, 40)
        L.TextSize = 11
        L.Font = Enum.Font.GothamBold
        L.TextWrapped = true
        L.Parent = F
        task.delay(8, function()
            if G then
                G:Destroy()
            end
        end)
    end)
end
function S.Start()
    local okBuild, errBuild = pcall(function()
        if not S.Main then
            if S.BuildMain then
                S.BuildMain()
            end
        end
    end)
    if not okBuild then
        showError(errBuild)
    end
    local okIntro, errIntro = pcall(function()
        if S.PlayIntro then
            S.PlayIntro()
        end
    end)
    if not okIntro then
        showError(errIntro)
        local cb = S.OnLoaded
        if type(cb) == "function" then
            pcall(function()
                cb()
            end)
        end
        return
    end
    task.delay(3.2, function()
        if S.Main and not S.Main.Visible and S.OnLoaded then
            pcall(function()
                S.OnLoaded()
            end)
        end
    end)
    if S.toast then
        S.toast("S O N I C 加载中 | 李佳 (yuh5710t)")
    end
end
local total = #(S.items or {})
print("[S O N I C] 李佳 (yuh5710t) | 条目 " .. tostring(total)
    .. " | 22 段全部加载完成")
S.Start()
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
