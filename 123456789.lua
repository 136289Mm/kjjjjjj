-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 01 段: 基础服务, 配色, 工具函数, 前向声明 | 原生 Instance.new / 无外链 / 无第三方库
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local CENTER = Vector3.new(0, 900, 0)
local VIEW_POS = Vector3.new(0, 922, 205)
local LAND_POS = Vector3.new(0, 906, 52)

local MARBLE = Color3.fromRGB(240, 242, 250)
local MARBLE2 = Color3.fromRGB(206, 214, 232)
local GOLD = Color3.fromRGB(224, 186, 64)
local WHITE = Color3.fromRGB(255, 255, 255)
local GLASS = Color3.fromRGB(178, 224, 255)
local SLATE = Color3.fromRGB(72, 82, 112)
local VOID = Color3.fromRGB(158, 88, 255)
local CYAN = Color3.fromRGB(0, 238, 255)
local MINT = Color3.fromRGB(96, 255, 176)
local EMBER = Color3.fromRGB(255, 176, 88)
local ACCENT = Color3.fromRGB(150, 232, 226)

local savedCF = nil
local inside = false
local busy = false
local sceneFolder = nil
local ambientRunning = false
local DECOR_FNS = {}
local goToScene = nil
local goBack = nil
local collapseScene = nil
local npcList = {}
local DECOR_COUNT = 0
local decorDone = false
local RESTORE = {}
UI = {}

-- 场景根放段 1, 点球兜底启动不等后面段
local F = Instance.new("Folder")
F.Name = "SonicScene_holy"
UI.scene = F

-- 跨段函数全部前向声明, 后面段用赋值而不是 local function
local introHoly = nil
local travelHoly = nil
local evacHoly = nil
local ambientMap = nil
local startNpcWatch = nil

local function newPart(props)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CastShadow = false
    p.CanQuery = false
    p.CanTouch = false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    for k, v in pairs(props) do
        p[k] = v
    end
    return p
end

local function place(parent, props)
    local p = newPart(props)
    p.Parent = parent
    return p
end

local function getHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function freezeChar(on)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = getHRP()
    if not hum or not hrp then return end
    if on then
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hrp.Anchored = true
    else
        hrp.Anchored = false
        hum.WalkSpeed = 16
        hum.JumpPower = 50
    end
end

local function grabParts(folder, cap)
    local list = {}
    if not folder then return list end
    cap = cap or 80
    for _, p in ipairs(folder:GetDescendants()) do
        if p:IsA("BasePart") then
            table.insert(list, { part = p, target = p.CFrame, orig = p.Transparency })
            if #list >= cap then break end
        end
    end
    return list
end

local function tweenTo(part, goal, dur, style)
    local ok = pcall(function()
        TweenService:Create(part, TweenInfo.new(dur, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal):Play()
    end)
    return ok
end

local function groundY(offset)
    return CENTER.Y + (offset or 0)
end

-- 极简兜底: 只依赖段 1, 不等任何后面段, 点一下必定有反应
local function miniEnter()
    if busy or inside then return end
    local hrp = getHRP()
    if not hrp then return end
    busy = true
    savedCF = hrp.CFrame
    F.Parent = workspace
    sceneFolder = F
    freezeChar(true)
    hrp.CFrame = CFrame.new(LAND_POS, CENTER)
    freezeChar(false)
    inside = true
    if UI.panel then UI.panel.Visible = false end
    if UI.ball then UI.ball.Text = "回" end
    busy = false
end
local function miniBack()
    if busy or not inside then return end
    busy = true
    local hrp = getHRP()
    if hrp and savedCF then
        hrp.CFrame = savedCF
    end
    F.Parent = nil
    sceneFolder = nil
    inside = false
    if UI.panel then UI.panel.Visible = true end
    if UI.ball then UI.ball.Text = "传" end
    busy = false
end
local function decor01(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8407) * 118, 9, math.sin(2.8407) * 118)) * CFrame.Angles(0, -2.8407, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_01_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1577) * 38, 11, math.sin(3.1577) * 38)) * CFrame.Angles(0, -3.1577, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_01_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4747) * 46, 1, math.sin(3.4747) * 46)) * CFrame.Angles(0, -3.4747, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_01_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7917) * 54, 3, math.sin(3.7917) * 54)) * CFrame.Angles(0, -3.7917, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_01_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1087) * 62, 5, math.sin(4.1087) * 62)) * CFrame.Angles(0, -4.1087, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_01_04",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 1) end)
    DECOR_COUNT = DECOR_COUNT + 1
end
table.insert(DECOR_FNS, decor01)
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 02 段: 圆形悬浮球, 横向面板, 左方块右文字 | 原生 Instance.new / 无外链 / 无第三方库
local oldGui = pg:FindFirstChild("SonicMapGui")
if oldGui then oldGui:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SonicMapGui"
gui.ResetOnSpawn = false
pcall(function() gui.IgnoreGuiInset = true end)
gui.Parent = pg

local ball = Instance.new("TextButton")
ball.Size = UDim2.fromOffset(70, 70)
ball.Position = UDim2.new(0.84, 0, 0.5, 0)
ball.BackgroundColor3 = Color3.fromRGB(28, 26, 46)
ball.Text = "S O N I C"
ball.TextColor3 = Color3.fromRGB(255, 255, 255)
ball.TextScaled = true
ball.Font = Enum.Font.GothamBold
ball.Parent = gui

local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = UDim.new(1, 0)
ballCorner.Parent = ball

local ballStroke = Instance.new("UIStroke")
ballStroke.Thickness = 3
ballStroke.Color = Color3.fromRGB(255, 255, 255)
ballStroke.Parent = ball
local ballGrad = Instance.new("UIGradient")
ballGrad.Color = ColorSequence.new(ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(1, MINT))
ballGrad.Parent = ballStroke

-- 横向面板: 宽 620 高 360, 左方块右文字, 不是竖条
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(620, 360)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(16, 16, 26)
panel.BackgroundTransparency = 0.06
panel.Parent = gui
UI.panel = panel
UI.ball = ball

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 22)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Thickness = 2
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Parent = panel
local panelGrad = Instance.new("UIGradient")
panelGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 96)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 196, 64)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 255, 160)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(96, 176, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 96, 255)),
})
panelGrad.Parent = panelStroke

local iconBox = Instance.new("Frame")
iconBox.Size = UDim2.fromOffset(150, 150)
iconBox.Position = UDim2.fromOffset(28, 46)
iconBox.BackgroundColor3 = ACCENT
iconBox.Parent = panel
local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 18)
iconCorner.Parent = iconBox
local iconLabel = Instance.new("TextLabel")
iconLabel.Size = UDim2.fromScale(1, 1)
iconLabel.BackgroundTransparency = 1
iconLabel.Text = "01"
iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
iconLabel.TextScaled = true
iconLabel.Font = Enum.Font.GothamBold
iconLabel.Parent = iconBox

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.fromOffset(400, 44)
titleLabel.Position = UDim2.fromOffset(200, 46)
titleLabel.BackgroundTransparency = 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "圣灵遗迹"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 30
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = panel

local descLabel = Instance.new("TextLabel")
descLabel.Size = UDim2.fromOffset(400, 76)
descLabel.Position = UDim2.fromOffset(200, 96)
descLabel.BackgroundTransparency = 1
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextYAlignment = Enum.TextYAlignment.Top
descLabel.TextWrapped = true
descLabel.Text = "残垣浮空 / 灵柱降世 / 守灵人与圣女低语 / 圣灵座真能坐 / 灵核可点亮"
descLabel.TextColor3 = Color3.fromRGB(186, 194, 214)
descLabel.TextSize = 17
descLabel.Font = Enum.Font.Gotham
descLabel.Parent = panel

local authorLabel = Instance.new("TextLabel")
authorLabel.Size = UDim2.fromOffset(400, 26)
authorLabel.Position = UDim2.fromOffset(200, 174)
authorLabel.BackgroundTransparency = 1
authorLabel.TextXAlignment = Enum.TextXAlignment.Left
authorLabel.Text = "作者: 李佳 (yuh5710t)  |  原生手搓 / 无外链"
authorLabel.TextColor3 = GOLD
authorLabel.TextSize = 14
authorLabel.Font = Enum.Font.Gotham
authorLabel.Parent = panel

-- 圆球点击: 球造出来的这一段就地绑死, 后面段全断也能点
local function bind(obj, ev, fn)
    pcall(function()
        local sig = obj[ev]
        if sig then sig:Connect(fn) end
    end)
end
local lastBall = -1
-- 有些执行器 tick() 被劫持成固定值, 原来的 0.35 秒去重会把每一次点击都吞掉。
-- 用 os.clock 为主, 时钟不前进时直接放行, 绝不永久吞点击。
local function now()
    local ok, v = pcall(function() return os.clock() end)
    if ok and type(v) == "number" and v > 0 then return v end
    local ok2, v2 = pcall(function() return tick() end)
    if ok2 and type(v2) == "number" then return v2 end
    return 0
end
local function openPanel()
    panel.Visible = true
    ball.Visible = true
end

-- 圆球点一下直接启动, 再点一下收图回来
local function onBall()
    local t = now()
    if lastBall >= 0 and t > lastBall and t - lastBall < 0.05 then return end
    lastBall = t
    if busy then return end
    if inside then
        if goBack then
            ball.Text = "收图"
            task.spawn(goBack)
        else
            miniBack()
        end
        return
    end
    if goToScene then
        panel.Visible = false
        ball.Text = "启动中"
        titleLabel.TextColor3 = MINT
        task.spawn(goToScene)
    else
        -- 主流程没跑到也能进能回, 不再显示"未跑完"让人干点
        ball.Text = "极简模式"
        miniEnter()
    end
end
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)

-- 终极兜底: 不依赖任何 RBXScriptSignal 名称, 只看按下和抬起的位置
-- 有些执行器 MouseButton1Click / TouchTap / Activated 三个全不触发, 这条一定在
local function bindTap(obj, fn)
    local p0 = nil
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            p0 = i.Position
        end
    end)
    obj.InputEnded:Connect(function(i)
        if p0 then
            local d = i.Position - p0
            if math.abs(d.X) < 10 and math.abs(d.Y) < 10 then fn() end
            p0 = nil
        end
    end)
end
bindTap(ball, onBall)
local function decor02(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6815) * 110, 5, math.sin(5.6815) * 110)) * CFrame.Angles(0, -5.6815, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_02_00",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 2) end)
end
table.insert(DECOR_FNS, decor02)
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 03 段: 一键启动 / 撤离 / 最小化放大, 三连点击就地绑定, 拖拽防抖 | 原生 Instance.new / 无外链 / 无第三方库

-- 默认就绪, 打勾不再是启动门槛; 点球或点"一键启动"都是一下就走
local picked = true
local checkBtn = Instance.new("TextButton")
checkBtn.Size = UDim2.fromOffset(170, 50)
checkBtn.Position = UDim2.fromOffset(28, 232)
checkBtn.BackgroundColor3 = MINT
checkBtn.Text = "[x] 已就绪 点球即走"
checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
checkBtn.TextSize = 18
checkBtn.Font = Enum.Font.GothamBold
checkBtn.Parent = panel
local checkCorner = Instance.new("UICorner")
checkCorner.CornerRadius = UDim.new(0, 14)
checkCorner.Parent = checkBtn

local goBtn = Instance.new("TextButton")
goBtn.Size = UDim2.fromOffset(200, 50)
goBtn.Position = UDim2.fromOffset(214, 232)
goBtn.BackgroundColor3 = ACCENT
goBtn.Text = "一键启动"
goBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
goBtn.TextSize = 19
goBtn.Font = Enum.Font.GothamBold
goBtn.Parent = panel
local goCorner = Instance.new("UICorner")
goCorner.CornerRadius = UDim.new(0, 14)
goCorner.Parent = goBtn

local backBtn = Instance.new("TextButton")
backBtn.Size = UDim2.fromOffset(150, 50)
backBtn.Position = UDim2.fromOffset(430, 232)
backBtn.BackgroundColor3 = Color3.fromRGB(64, 44, 76)
backBtn.Text = "撤离返回"
backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
backBtn.TextSize = 18
backBtn.Font = Enum.Font.GothamBold
backBtn.Parent = panel
local backCorner = Instance.new("UICorner")
backCorner.CornerRadius = UDim.new(0, 14)
backCorner.Parent = backBtn

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(34, 34)
minBtn.Position = UDim2.fromOffset(536, 14)
minBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 84)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.TextSize = 22
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = panel
local bigBtn = Instance.new("TextButton")
bigBtn.Size = UDim2.fromOffset(34, 34)
bigBtn.Position = UDim2.fromOffset(576, 14)
bigBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 84)
bigBtn.Text = "+"
bigBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
bigBtn.TextSize = 20
bigBtn.Font = Enum.Font.GothamBold
bigBtn.Parent = panel

local lastCheck = -1
local function onCheck()
    if lastCheck >= 0 and now() > lastCheck and now() - lastCheck < 0.35 then return end
    lastCheck = now()
    checkBtn.Text = "[x] 已就绪 点球即走"
    checkBtn.BackgroundColor3 = MINT
    ball.Text = "点我即走"
    task.delay(0.8, function() ball.Text = "S O N I C" end)
end
bind(checkBtn, "MouseButton1Click", onCheck)
bind(checkBtn, "TouchTap", onCheck)
bind(checkBtn, "Activated", onCheck)
bindTap(checkBtn, onCheck)

local lastGo = -1
local function onGo()
    if lastGo >= 0 and now() > lastGo and now() - lastGo < 0.4 then return end
    lastGo = now()
    if busy or inside then return end
    picked = true
    checkBtn.Text = "[x] 已就绪 点球即走"
    checkBtn.BackgroundColor3 = MINT
    if goToScene then
        panel.Visible = false
        ball.Text = "启动中"
        task.spawn(goToScene)
    end
end
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)
bindTap(goBtn, onGo)

local lastBack = -1
local function onBack()
    if lastBack >= 0 and now() > lastBack and now() - lastBack < 0.4 then return end
    lastBack = now()
    if goBack then task.spawn(goBack) end
end
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)
bindTap(backBtn, onBack)

local function onMin()
    panel.Visible = false
    ball.Visible = true
end
bind(minBtn, "MouseButton1Click", onMin)
bind(minBtn, "TouchTap", onMin)
bind(minBtn, "Activated", onMin)
bindTap(minBtn, onMin)
local enlarged = false
local lastBig = -1
local function onBig()
    if lastBig >= 0 and now() > lastBig and now() - lastBig < 0.35 then return end
    lastBig = now()
    enlarged = not enlarged
    panel.Size = enlarged and UDim2.fromOffset(760, 430) or UDim2.fromOffset(620, 360)
end
bind(bigBtn, "MouseButton1Click", onBig)
bind(bigBtn, "TouchTap", onBig)
bind(bigBtn, "Activated", onBig)
bindTap(bigBtn, onBig)

local dragging, dragInput, dragStart, startPos
ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ball.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
ball.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)

-- 启动直接把横向面板开出来, 不用先赌圆球能不能点
openPanel()
local function decor03(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.239) * 102, 1, math.sin(2.239) * 102)) * CFrame.Angles(0, -2.239, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_03_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.556) * 110, 3, math.sin(2.556) * 110)) * CFrame.Angles(0, -2.556, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_03_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.873) * 118, 5, math.sin(2.873) * 118)) * CFrame.Angles(0, -2.873, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_03_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.19) * 38, 7, math.sin(3.19) * 38)) * CFrame.Angles(0, -3.19, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_03_03",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 3) end)
    DECOR_COUNT = DECOR_COUNT + 1
    task.wait(0)
    -- 本段装饰件压在地面 / 内壁上, 不悬空
    -- 装饰件关碰撞关阴影, 手机端不卡
end
table.insert(DECOR_FNS, decor03)
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 04 段: 专属启动动画与常驻环境动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 专属启动动画 + 环境常动, 不是死板静态堆块
introHoly = function(F)
    local parts = grabParts(F, 84)
    for i, d in ipairs(parts) do
        local a = math.rad(i * 8.3)
        d.part.CFrame = d.target + Vector3.new(math.cos(a) * 280, math.sin(a) * 150 + 120, math.sin(a) * 280)
        d.part.Transparency = 1
    end
    -- 24 根灵柱从上方逐根降下, 错峰落地
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local x = math.cos(a) * 96
        local z = math.sin(a) * 96
        local col = place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 46, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 140, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.92 })
        col.Name = "SpiritPillar"
        tweenTo(col, { CFrame = CFrame.new(CENTER + Vector3.new(x, 26, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Transparency = 0.32 }, 1.25, Enum.EasingStyle.Quart)
        task.wait(0.038)
    end
    -- 残垣四面八方飞回原位, 物理方块不是贴图
    for i, d in ipairs(parts) do
        tweenTo(d.part, { CFrame = d.target, Transparency = d.orig }, 1.7, Enum.EasingStyle.Bounce)
        task.wait(0.012)
    end
    task.wait(1.9)
end
ambientMap = function()
task.spawn(function()
    local t = 0
    while ambientRunning and sceneFolder and sceneFolder.Parent do
        t = t + 0.08
        local F = sceneFolder
        for _, c in ipairs(F:GetDescendants()) do
            if c.Name == "RuneRing" then
                pcall(function() c.CFrame = c.CFrame * CFrame.Angles(0, math.rad(0.7), 0) end)
            end
            if c.Name == "SpiritLamp" then
                pcall(function() c.Transparency = 0.2 + math.sin(t * 2 + c.Position.X) * 0.14 end)
            end
            if c.Name == "SoulMote" then
                pcall(function() c.CFrame = c.CFrame + Vector3.new(math.sin(t + c.Position.X) * 0.08, math.cos(t * 0.8 + c.Position.Z) * 0.12, math.sin(t * 0.7 + c.Position.Y) * 0.08) end)
            end
            if c.Name == "HolyBanner" then
                pcall(function() c.CFrame = c.CFrame * CFrame.Angles(0, math.rad(math.sin(t) * 0.9), 0) end)
            end
            if c.Name == "SpiritPillar" then
                pcall(function() c.Transparency = 0.3 + math.sin(t * 1.6 + c.Position.Z) * 0.12 end)
            end
        end
        task.wait(0.09)
    end
end)
end
local function decor04(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0798) * 94, 9, math.sin(5.0798) * 94)) * CFrame.Angles(0, -5.0798, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_04_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3968) * 102, 11, math.sin(5.3968) * 102)) * CFrame.Angles(0, -5.3968, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_04_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7138) * 110, 1, math.sin(5.7138) * 110)) * CFrame.Angles(0, -5.7138, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_04_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0308) * 118, 3, math.sin(6.0308) * 118)) * CFrame.Angles(0, -6.0308, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_04_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0646) * 38, 5, math.sin(0.0646) * 38)) * CFrame.Angles(0, -0.0646, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_04_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3816) * 46, 7, math.sin(0.3816) * 46)) * CFrame.Angles(0, -0.3816, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_04_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6986) * 54, 9, math.sin(0.6986) * 54)) * CFrame.Angles(0, -0.6986, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_04_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0156) * 62, 11, math.sin(1.0156) * 62)) * CFrame.Angles(0, -1.0156, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_04_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3326) * 70, 1, math.sin(1.3326) * 70)) * CFrame.Angles(0, -1.3326, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_04_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6496) * 78, 3, math.sin(1.6496) * 78)) * CFrame.Angles(0, -1.6496, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_04_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9666) * 86, 5, math.sin(1.9666) * 86)) * CFrame.Angles(0, -1.9666, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_04_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2836) * 94, 7, math.sin(2.2836) * 94)) * CFrame.Angles(0, -2.2836, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_04_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6006) * 102, 9, math.sin(2.6006) * 102)) * CFrame.Angles(0, -2.6006, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_04_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9176) * 110, 11, math.sin(2.9176) * 110)) * CFrame.Angles(0, -2.9176, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_04_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2346) * 118, 1, math.sin(3.2346) * 118)) * CFrame.Angles(0, -3.2346, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_04_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5516) * 38, 3, math.sin(3.5516) * 38)) * CFrame.Angles(0, -3.5516, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_04_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8686) * 46, 5, math.sin(3.8686) * 46)) * CFrame.Angles(0, -3.8686, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_04_16",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 4) end)
    DECOR_COUNT = DECOR_COUNT + 1
end
table.insert(DECOR_FNS, decor04)
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 05 段: 贴地地基与外圈铺装 | 原生 Instance.new / 无外链 / 无第三方库
-- 地基: 全部贴地, 不悬空, 装饰件关碰撞关阴影
-- 三层同心残台, 全部贴地, 不做悬空底盘
for i = 0, 2 do
    local r = 112 - i * 14
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, r * 2, r * 2), CFrame = CFrame.new(CENTER + Vector3.new(0, -4 - i * 6, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = i == 0 and MARBLE2 or MARBLE, Transparency = 0.08 })
end
-- 灵池: 半透明玻璃圆盘, 站上去能看见下方玩家在动
place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 156, 156), CFrame = CFrame.new(CENTER + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.46 })
-- 24 块断裂石板, 高低错落贴地
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    local r = 60 + (i % 3) * 18
    place(F, { Size = Vector3.new(12, 1.5, 8), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 4.2, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad(((i % 3) - 1) * 3)), Material = Enum.Material.Slate, Color = MARBLE2 })
end
-- 20 块贴地符文
for i = 0, 19 do
    local a = (i / 20) * math.pi * 2
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 44, 4.6, math.sin(a) * 44)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.3 })
end
-- 外沿 24 段矮栏, 不挡往下看
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    local x = math.cos(a) * 108
    local z = math.sin(a) * 108
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 6, z)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(8, 2, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 9.5, z)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
end
local function decor05(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6373) * 86, 5, math.sin(1.6373) * 86)) * CFrame.Angles(0, -1.6373, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_05_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9543) * 94, 7, math.sin(1.9543) * 94)) * CFrame.Angles(0, -1.9543, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_05_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2713) * 102, 9, math.sin(2.2713) * 102)) * CFrame.Angles(0, -2.2713, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_05_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5883) * 110, 11, math.sin(2.5883) * 110)) * CFrame.Angles(0, -2.5883, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_05_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9053) * 118, 1, math.sin(2.9053) * 118)) * CFrame.Angles(0, -2.9053, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_05_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2223) * 38, 3, math.sin(3.2223) * 38)) * CFrame.Angles(0, -3.2223, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_05_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5393) * 46, 5, math.sin(3.5393) * 46)) * CFrame.Angles(0, -3.5393, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_05_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8563) * 54, 7, math.sin(3.8563) * 54)) * CFrame.Angles(0, -3.8563, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_05_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1733) * 62, 9, math.sin(4.1733) * 62)) * CFrame.Angles(0, -4.1733, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_05_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4903) * 70, 11, math.sin(4.4903) * 70)) * CFrame.Angles(0, -4.4903, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_05_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8073) * 78, 1, math.sin(4.8073) * 78)) * CFrame.Angles(0, -4.8073, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_05_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1243) * 86, 3, math.sin(5.1243) * 86)) * CFrame.Angles(0, -5.1243, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_05_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4413) * 94, 5, math.sin(5.4413) * 94)) * CFrame.Angles(0, -5.4413, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_05_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7583) * 102, 7, math.sin(5.7583) * 102)) * CFrame.Angles(0, -5.7583, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_05_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0753) * 110, 9, math.sin(6.0753) * 110)) * CFrame.Angles(0, -6.0753, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_05_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1091) * 118, 11, math.sin(0.1091) * 118)) * CFrame.Angles(0, -0.1091, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_05_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4261) * 38, 1, math.sin(0.4261) * 38)) * CFrame.Angles(0, -0.4261, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_05_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7431) * 46, 3, math.sin(0.7431) * 46)) * CFrame.Angles(0, -0.7431, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_05_17",
    })
    local d18 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0601) * 54, 5, math.sin(1.0601) * 54)) * CFrame.Angles(0, -1.0601, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_05_18",
    })
    local d19 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3771) * 62, 7, math.sin(1.3771) * 62)) * CFrame.Angles(0, -1.3771, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_05_19",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 5) end)
    DECOR_COUNT = DECOR_COUNT + 1
    task.wait(0)
end
table.insert(DECOR_FNS, decor05)
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 06 段: 主体建筑与分组模型 | 原生 Instance.new / 无外链 / 无第三方库
-- 主体建模: 分组 Model, 先设属性后设 Parent
-- 中央圣灵祭坛: 四层圆台 + 双锥灵核 + 八块悬浮碎晶 + 自转符文环
for i = 0, 3 do
    local r = 38 - i * 8
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, r * 2, r * 2), CFrame = CFrame.new(CENTER + Vector3.new(0, 6 + i * 3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
end
local coreA = place(F, { Size = Vector3.new(10, 10, 10), CFrame = CFrame.new(CENTER + Vector3.new(0, 26, 0)) * CFrame.Angles(0, math.rad(45), math.rad(45)), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.2 })
coreA.Name = "SpiritCore"
local coreB = place(F, { Size = Vector3.new(7, 7, 7), CFrame = CFrame.new(CENTER + Vector3.new(0, 26, 0)) * CFrame.Angles(math.rad(45), 0, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.28 })
local coreLight = Instance.new("PointLight")
coreLight.Color = ACCENT
coreLight.Range = 100
coreLight.Brightness = 2
coreLight.Parent = coreA
for i = 0, 7 do
    local a = (i / 8) * math.pi * 2
    place(F, { Shape = Enum.PartType.Wedge, Size = Vector3.new(4, 8 + (i % 3) * 3, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 30, 34 + (i % 3) * 5, math.sin(a) * 30)) * CFrame.Angles(0, -a, math.rad(12)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.26 })
end
local ring = place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.5, 96, 96), CFrame = CFrame.new(CENTER + Vector3.new(0, 44, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.55 })
ring.Name = "RuneRing"
-- 四角残塔, 层层收口
for i = 0, 3 do
    local a = (i / 4) * math.pi * 2 + math.rad(45)
    local x = math.cos(a) * 82
    local z = math.sin(a) * 82
    for j = 0, 3 do
        local h = 30 - j * 6
        place(F, { Size = Vector3.new(14 - j * 2, 5, 14 - j * 2), CFrame = CFrame.new(CENTER + Vector3.new(x, 6 + j * 7, z)) * CFrame.Angles(0, -a, math.rad((j % 2) * 4)), Material = Enum.Material.Marble, Color = j % 2 == 0 and WHITE or MARBLE2 })
    end
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(CENTER + Vector3.new(x, 36, z)), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.2 })
end
-- 12 根断柱 + 柱间残拱
for i = 0, 11 do
    local a = (i / 12) * math.pi * 2
    local x = math.cos(a) * 72
    local z = math.sin(a) * 72
    local h = 16 + (i % 4) * 5
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 6, 6), CFrame = CFrame.new(CENTER + Vector3.new(x, h * 0.5 + 4, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(CENTER + Vector3.new(x, h + 5, z)), Material = Enum.Material.Metal, Color = GOLD })
    if i % 2 == 0 then
        place(F, { Size = Vector3.new(16, 3, 5), CFrame = CFrame.new(CENTER + Vector3.new(x, h + 8, z)) * CFrame.Angles(0, -a, math.rad(8)), Material = Enum.Material.Marble, Color = MARBLE2 })
    end
end
-- 圣灵座: 真 Seat 能坐, 台基 + 坐面 + 靠背 + 双扶手 + 金冠
local seatBase = place(F, { Size = Vector3.new(30, 5, 26), CFrame = CFrame.new(CENTER + Vector3.new(0, 9, -30)), Material = Enum.Material.Marble, Color = WHITE })
place(F, { Size = Vector3.new(26, 3, 6), CFrame = seatBase.CFrame + Vector3.new(0, 3, 11), Material = Enum.Material.Marble, Color = MARBLE2 })
local seat = Instance.new("Seat")
seat.Name = "HolySeat"
seat.Anchored = true
seat.Size = Vector3.new(14, 3, 12)
seat.CFrame = seatBase.CFrame + Vector3.new(0, 4.5, 0)
seat.Material = Enum.Material.Marble
seat.Color = MARBLE2
seat.Parent = F
place(F, { Size = Vector3.new(16, 24, 5), CFrame = seatBase.CFrame + Vector3.new(0, 16, -10), Material = Enum.Material.Marble, Color = WHITE })
for s = -1, 1, 2 do
    place(F, { Size = Vector3.new(4, 12, 12), CFrame = seatBase.CFrame + Vector3.new(s * 10, 9, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = seatBase.CFrame + Vector3.new(s * 10, 16, 4), Material = Enum.Material.Metal, Color = GOLD })
end
place(F, { Size = Vector3.new(20, 3, 4), CFrame = seatBase.CFrame + Vector3.new(0, 29, -10), Material = Enum.Material.Metal, Color = GOLD })
for i = -2, 2 do
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = seatBase.CFrame + Vector3.new(i * 4, 32, -10), Material = Enum.Material.Metal, Color = GOLD })
end
-- 8 盏灵灯 + 灯挂在场景件上, 玩家身上一块特效都不生成
for i = 0, 7 do
    local a = (i / 8) * math.pi * 2
    local x = math.cos(a) * 58
    local z = math.sin(a) * 58
    local lamp = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(CENTER + Vector3.new(x, 12, z)), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.2 })
    lamp.Name = "SpiritLamp"
    local pl = Instance.new("PointLight")
    pl.Color = ACCENT
    pl.Range = 54
    pl.Brightness = 2
    pl.Parent = lamp
end
-- 18 颗魂屑缓慢飘, 6 面灵旗
for i = 0, 17 do
    local a = (i / 18) * math.pi * 2
    local r = 34 + (i % 4) * 16
    local m = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 18 + (i % 5) * 6, math.sin(a) * r)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.3 })
    m.Name = "SoulMote"
end
for i = 0, 5 do
    local a = (i / 6) * math.pi * 2
    local b = place(F, { Size = Vector3.new(9, 16, 1), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 88, 20, math.sin(a) * 88)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(224, 232, 240), Transparency = 0.12 })
    b.Name = "HolyBanner"
end
-- 圣灵碑: 三块碑面 + 碑座, 作者署名留在段头
for i = 0, 2 do
    local x = (i - 1) * 16
    place(F, { Size = Vector3.new(12, 20, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 16, -64)), Material = Enum.Material.Slate, Color = SLATE })
    place(F, { Size = Vector3.new(14, 3, 6), CFrame = CFrame.new(CENTER + Vector3.new(x, 5, -64)), Material = Enum.Material.Marble, Color = MARBLE2 })
end
local function decor06(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.478) * 78, 1, math.sin(4.478) * 78)) * CFrame.Angles(0, -4.478, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_06_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.795) * 86, 3, math.sin(4.795) * 86)) * CFrame.Angles(0, -4.795, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_06_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.112) * 94, 5, math.sin(5.112) * 94)) * CFrame.Angles(0, -5.112, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_06_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.429) * 102, 7, math.sin(5.429) * 102)) * CFrame.Angles(0, -5.429, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_06_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.746) * 110, 9, math.sin(5.746) * 110)) * CFrame.Angles(0, -5.746, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_06_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.063) * 118, 11, math.sin(6.063) * 118)) * CFrame.Angles(0, -6.063, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_06_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0969) * 38, 1, math.sin(0.0969) * 38)) * CFrame.Angles(0, -0.0969, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_06_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4139) * 46, 3, math.sin(0.4139) * 46)) * CFrame.Angles(0, -0.4139, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_06_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7309) * 54, 5, math.sin(0.7309) * 54)) * CFrame.Angles(0, -0.7309, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_06_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0479) * 62, 7, math.sin(1.0479) * 62)) * CFrame.Angles(0, -1.0479, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_06_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3649) * 70, 9, math.sin(1.3649) * 70)) * CFrame.Angles(0, -1.3649, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_06_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6819) * 78, 11, math.sin(1.6819) * 78)) * CFrame.Angles(0, -1.6819, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_06_11",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
end
table.insert(DECOR_FNS, decor06)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 07 段: 菜鸟 NPC, 自做对话气泡, 近距说话 | 原生 Instance.new / 无外链 / 无第三方库
-- 菜鸟 NPC: 与玩家角色同高(约 5 studs), 只穿件衣服, 不做巨像
local function makeBubble(head, name, lines)
    local bb = Instance.new("BillboardGui")
    bb.Name = "Talk_" .. name
    bb.Size = UDim2.fromOffset(280, 84)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.MaxDistance = 42
    bb.Enabled = false
    bb.Parent = head
    local box = Instance.new("Frame")
    box.Size = UDim2.fromScale(1, 1)
    box.BackgroundColor3 = Color3.fromRGB(18, 18, 30)
    box.BackgroundTransparency = 0.12
    box.Parent = bb
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 16)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Thickness = 2
    bs.Color = ACCENT
    bs.Parent = box
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = box
    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.fromScale(1, 1)
    lab.BackgroundTransparency = 1
    lab.TextColor3 = Color3.fromRGB(255, 255, 255)
    lab.TextSize = 15
    lab.TextWrapped = true
    lab.Font = Enum.Font.Gotham
    lab.TextXAlignment = Enum.TextXAlignment.Left
    lab.Parent = box
    local idx = 1
    local shown = 0
    local function say()
        if not lines or #lines == 0 then return end
        lab.Text = name .. ": " .. lines[idx]
        idx = idx % #lines + 1
        bb.Enabled = true
        shown = tick()
        task.delay(3.4, function()
            if tick() - shown >= 3.3 then bb.Enabled = false end
        end)
    end
    return say
end

local function spawnNoob(F, name, pos, outfit, lines, hood)
    local M = Instance.new("Model")
    M.Name = name
    local root = place(M, { Size = Vector3.new(1.6, 1.8, 0.9), CFrame = CFrame.new(pos + Vector3.new(0, 2.4, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(226, 214, 198) })
    local headPart = place(M, { Shape = Enum.PartType.Ball, Size = Vector3.new(1.15, 1.15, 1.15), CFrame = CFrame.new(pos + Vector3.new(0, 3.9, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(240, 214, 186) })
    -- 一件衣服: 略大于躯干的薄外套
    place(M, { Size = Vector3.new(1.75, 1.55, 1.02), CFrame = CFrame.new(pos + Vector3.new(0, 2.45, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit, Transparency = 0.06 })
    place(M, { Size = Vector3.new(1.8, 0.22, 1.05), CFrame = CFrame.new(pos + Vector3.new(0, 1.72, 0)), Material = Enum.Material.Metal, Color = GOLD })
    for s = -1, 1, 2 do
        place(M, { Size = Vector3.new(0.42, 1.6, 0.5), CFrame = CFrame.new(pos + Vector3.new(s * 1.08, 2.4, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
        place(M, { Size = Vector3.new(0.55, 1.7, 0.62), CFrame = CFrame.new(pos + Vector3.new(s * 0.42, 0.85, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(58, 60, 78) })
        place(M, { Size = Vector3.new(0.62, 0.28, 0.9), CFrame = CFrame.new(pos + Vector3.new(s * 0.42, 0.14, 0.1)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(32, 34, 46) })
    end
    if hood then
        place(M, { Size = Vector3.new(1.35, 0.55, 1.3), CFrame = CFrame.new(pos + Vector3.new(0, 4.35, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
        place(M, { Size = Vector3.new(0.85, 0.16, 0.12), CFrame = CFrame.new(pos + Vector3.new(0, 3.95, 0.56)), Material = Enum.Material.Neon, Color = CYAN })
    else
        place(M, { Size = Vector3.new(1.25, 0.3, 1.25), CFrame = CFrame.new(pos + Vector3.new(0, 4.42, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
    end
    M.PrimaryPart = root
    M.Parent = F
    local say = makeBubble(headPart, name, lines)
    table.insert(npcList, { model = M, root = root, say = say, last = 0 })
    return M
end

spawnNoob(F, "守灵人", CENTER + Vector3.new(-18, 8, 20), Color3.fromRGB(96, 122, 168), { "灵柱未熄 遗迹尚在", "莫惊池底沉睡之名", "圣灵座可歇脚" }, true)
spawnNoob(F, "守灵人", CENTER + Vector3.new(18, 8, 20), Color3.fromRGB(96, 122, 168), { "风穿残拱 魂不散", "点亮灵核 需近前三步" }, true)
spawnNoob(F, "圣女", CENTER + Vector3.new(-10, 8, 2), Color3.fromRGB(224, 196, 214), { "茶还温着 大人", "石阶慢些 莫踩裙角" }, false)
spawnNoob(F, "圣女", CENTER + Vector3.new(10, 8, 2), Color3.fromRGB(224, 196, 214), { "帘子刚换了新的", "要添一盏灵灯吗" }, false)
spawnNoob(F, "迷途魂", CENTER + Vector3.new(0, 8, 44), Color3.fromRGB(150, 232, 226), { "我记不得来路了", "光往那边去了" }, true)

-- 近距说话: 顶层不 spawn 常驻循环, 改成函数, 由主流程进图时启动
startNpcWatch = function()
    while inside and sceneFolder and sceneFolder.Parent and gui and gui.Parent do
        if inside and #npcList > 0 then
            local hrp = getHRP()
            if hrp then
                for _, n in ipairs(npcList) do
                    if n.root and n.root.Parent then
                        local d = (n.root.Position - hrp.Position).Magnitude
                        if d < 16 and tick() - n.last > 4.2 then
                            n.last = tick()
                            pcall(n.say)
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end
local function decor07(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0356) * 70, 9, math.sin(1.0356) * 70)) * CFrame.Angles(0, -1.0356, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_07_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3526) * 78, 11, math.sin(1.3526) * 78)) * CFrame.Angles(0, -1.3526, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_07_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6696) * 86, 1, math.sin(1.6696) * 86)) * CFrame.Angles(0, -1.6696, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_07_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9866) * 94, 3, math.sin(1.9866) * 94)) * CFrame.Angles(0, -1.9866, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_07_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3036) * 102, 5, math.sin(2.3036) * 102)) * CFrame.Angles(0, -2.3036, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_07_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6206) * 110, 7, math.sin(2.6206) * 110)) * CFrame.Angles(0, -2.6206, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_07_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9376) * 118, 9, math.sin(2.9376) * 118)) * CFrame.Angles(0, -2.9376, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_07_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2546) * 38, 11, math.sin(3.2546) * 38)) * CFrame.Angles(0, -3.2546, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_07_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5716) * 46, 1, math.sin(3.5716) * 46)) * CFrame.Angles(0, -3.5716, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_07_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8886) * 54, 3, math.sin(3.8886) * 54)) * CFrame.Angles(0, -3.8886, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_07_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2056) * 62, 5, math.sin(4.2056) * 62)) * CFrame.Angles(0, -4.2056, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_07_10",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor07)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 08 段: 座位与近距交互 | 原生 Instance.new / 无外链 / 无第三方库
-- 交互: 座位 / 近距门 / 可拨弄物件, 全部双保险触发
-- 圣灵座: 坐下有专属反馈
local holySeat = F:FindFirstChild("HolySeat", true)
if holySeat then
    holySeat:GetPropertyChangedSignal("Occupant"):Connect(function()
        if holySeat.Occupant then
            ball.Text = "已落座"
            task.delay(1.2, function() ball.Text = "回" end)
        end
    end)
end

-- 点亮灵核: 走近 16 格出提示, 触发一圈符文升起
local core = F:FindFirstChild("SpiritCore", true)
if not core then
    core = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), CFrame = CFrame.new(CENTER + Vector3.new(0, 26, 0)), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.2 })
end
local corePrompt = Instance.new("ProximityPrompt")
corePrompt.ActionText = "点亮灵核"
corePrompt.ObjectText = "圣灵核"
corePrompt.HoldDuration = 0
corePrompt.MaxActivationDistance = 16
corePrompt.Parent = core
local coreLit = false
corePrompt.Triggered:Connect(function()
    if coreLit then return end
    coreLit = true
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local p = place(F, { Size = Vector3.new(4, 2, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 36, 2, math.sin(a) * 36)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.85 })
        p.Name = "CoreRune"
        tweenTo(p, { CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 36, 14, math.sin(a) * 36)), Transparency = 0.25 }, 1.1, Enum.EasingStyle.Back)
        task.wait(0.04)
    end
    ball.Text = "灵核已亮"
    task.delay(1.4, function() ball.Text = "回" end)
end)

-- 图内回廊门: 走过去回入口, 不依赖其他脚本
local ret = place(F, { Size = Vector3.new(18, 24, 3), CFrame = CFrame.new(CENTER + Vector3.new(0, 14, 96)), Material = Enum.Material.Neon, Color = ACCENT, Transparency = 0.5, CanCollide = false, CanTouch = true })
ret.Name = "HolyReturn"
local lastRet = -1
ret.Touched:Connect(function(hit)
    if busy then return end
    if tick() - lastRet < 2 then return end
    local char = player.Character
    if not char or not hit:IsDescendantOf(char) then return end
    lastRet = tick()
    busy = true
    local hrp = getHRP()
    if hrp then
        freezeChar(true)
        hrp.CFrame = CFrame.new(LAND_POS, CENTER)
        freezeChar(false)
    end
    ball.Text = "回"
    busy = false
end)
local function decor08(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8763) * 62, 5, math.sin(3.8763) * 62)) * CFrame.Angles(0, -3.8763, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_08_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1933) * 70, 7, math.sin(4.1933) * 70)) * CFrame.Angles(0, -4.1933, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_08_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5103) * 78, 9, math.sin(4.5103) * 78)) * CFrame.Angles(0, -4.5103, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_08_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8273) * 86, 11, math.sin(4.8273) * 86)) * CFrame.Angles(0, -4.8273, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_08_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1443) * 94, 1, math.sin(5.1443) * 94)) * CFrame.Angles(0, -5.1443, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_08_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4613) * 102, 3, math.sin(5.4613) * 102)) * CFrame.Angles(0, -5.4613, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_08_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7783) * 110, 5, math.sin(5.7783) * 110)) * CFrame.Angles(0, -5.7783, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_08_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0953) * 118, 7, math.sin(6.0953) * 118)) * CFrame.Angles(0, -6.0953, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_08_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1291) * 38, 9, math.sin(0.1291) * 38)) * CFrame.Angles(0, -0.1291, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_08_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4461) * 46, 11, math.sin(0.4461) * 46)) * CFrame.Angles(0, -0.4461, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_08_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7631) * 54, 1, math.sin(0.7631) * 54)) * CFrame.Angles(0, -0.7631, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_08_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0801) * 62, 3, math.sin(1.0801) * 62)) * CFrame.Angles(0, -1.0801, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_08_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3971) * 70, 5, math.sin(1.3971) * 70)) * CFrame.Angles(0, -1.3971, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_08_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7141) * 78, 7, math.sin(1.7141) * 78)) * CFrame.Angles(0, -1.7141, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_08_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0311) * 86, 9, math.sin(2.0311) * 86)) * CFrame.Angles(0, -2.0311, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_08_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3481) * 94, 11, math.sin(2.3481) * 94)) * CFrame.Angles(0, -2.3481, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_08_15",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 8) end)
    DECOR_COUNT = DECOR_COUNT + 1
    task.wait(0)
    -- 本段装饰件压在地面 / 内壁上, 不悬空
end
table.insert(DECOR_FNS, decor08)
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 09 段: 专属传送入场动画 + 专属撤离收图动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 传送入场动画: 本图专属, 与其余四张不重样
travelHoly = function(hrp, F)
    -- 12 片灵羽逐块从上方旋落铺轨, 不是瞬移
    local rail = Instance.new("Folder")
    rail.Name = "FeatherRail"
    rail.Parent = F
    for i = 0, 11 do
        local t = (i + 1) / 12
        local z = VIEW_POS.Z + (LAND_POS.Z - VIEW_POS.Z) * t
        local pos = Vector3.new(CENTER.X, CENTER.Y - 2 + math.sin(i * 0.5) * 2, z)
        local feather = place(rail, { Shape = Enum.PartType.Wedge, Size = Vector3.new(11, 1.5, 14), CFrame = CFrame.new(pos + Vector3.new(0, 58, 0)) * CFrame.Angles(0, 0, math.rad(20)), Material = Enum.Material.Glass, Color = ACCENT, Transparency = 1 })
        feather.Name = "TravelFeather"
        tweenTo(feather, { CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, 0), Transparency = 0.26 }, 0.8, Enum.EasingStyle.Back)
        task.wait(0.055)
    end
    task.wait(0.85)
    -- 沿轨 8 段推进, 末段 Bounce 压弹落地
    for i = 1, 8 do
        local t = i / 8
        local z = VIEW_POS.Z + (LAND_POS.Z - VIEW_POS.Z) * t
        tweenTo(hrp, { CFrame = CFrame.new(Vector3.new(CENTER.X, CENTER.Y + 6 - 6 * t, z), CENTER) }, 0.18, Enum.EasingStyle.Linear)
        task.wait(0.19)
    end
    tweenTo(hrp, { CFrame = CFrame.new(LAND_POS, CENTER) }, 0.42, Enum.EasingStyle.Bounce)
    task.wait(0.48)
    -- 落地光环 14 块向外扩, 全在场景里, 一块都不挂人身上
    for i = 0, 13 do
        local a = (i / 14) * math.pi * 2
        local ring = place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(LAND_POS + Vector3.new(math.cos(a) * 4, -3, math.sin(a) * 4)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.9 })
        ring.Name = "LandRing"
        tweenTo(ring, { CFrame = CFrame.new(LAND_POS + Vector3.new(math.cos(a) * 26, -3, math.sin(a) * 26)), Transparency = 0.25 }, 1.0, Enum.EasingStyle.Quart)
        task.wait(0.03)
    end
    task.wait(1.05)
    for _, c in ipairs(rail:GetChildren()) do
        if c:IsA("BasePart") then tweenTo(c, { Transparency = 1 }, 0.5) end
    end
    task.wait(0.55)
    pcall(function() rail:Destroy() end)
end

-- 撤离 / 收地图动画: 本图专属, 与启动、返回都不重样
evacHoly = function(F)
    local parts = grabParts(F, 110)
    -- 第一段: 符文逆旋, 所有件向灵核收拢, 与启动/入场都不重样
    for i, d in ipairs(parts) do
        local a = math.rad(i * 11.3)
        local near = CFrame.new(CENTER + Vector3.new(math.cos(a) * 16, 24, math.sin(a) * 16)) * CFrame.Angles(0, -a, 0)
        tweenTo(d.part, { CFrame = near, Transparency = d.orig }, 0.42, Enum.EasingStyle.Quad)
        task.wait(0.005)
    end
    task.wait(0.5)
    -- 第二段: 化光沿螺旋升天散开
    for i, d in ipairs(parts) do
        local a = math.rad(i * 13.7)
        tweenTo(d.part, { CFrame = d.target + Vector3.new(math.cos(a) * 200, 150 + math.sin(a) * 90, math.sin(a) * 200), Transparency = 1 }, 1.15, Enum.EasingStyle.Quart)
        task.wait(0.006)
    end
    task.wait(1.25)
end
local function decor09(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4339) * 54, 1, math.sin(0.4339) * 54)) * CFrame.Angles(0, -0.4339, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_09_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7509) * 62, 3, math.sin(0.7509) * 62)) * CFrame.Angles(0, -0.7509, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_09_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0679) * 70, 5, math.sin(1.0679) * 70)) * CFrame.Angles(0, -1.0679, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_09_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3849) * 78, 7, math.sin(1.3849) * 78)) * CFrame.Angles(0, -1.3849, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_09_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7019) * 86, 9, math.sin(1.7019) * 86)) * CFrame.Angles(0, -1.7019, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_09_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0189) * 94, 11, math.sin(2.0189) * 94)) * CFrame.Angles(0, -2.0189, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_09_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3359) * 102, 1, math.sin(2.3359) * 102)) * CFrame.Angles(0, -2.3359, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_09_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6529) * 110, 3, math.sin(2.6529) * 110)) * CFrame.Angles(0, -2.6529, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_09_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9699) * 118, 5, math.sin(2.9699) * 118)) * CFrame.Angles(0, -2.9699, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_09_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2869) * 38, 7, math.sin(3.2869) * 38)) * CFrame.Angles(0, -3.2869, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_09_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6039) * 46, 9, math.sin(3.6039) * 46)) * CFrame.Angles(0, -3.6039, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_09_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9209) * 54, 11, math.sin(3.9209) * 54)) * CFrame.Angles(0, -3.9209, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_09_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2379) * 62, 1, math.sin(4.2379) * 62)) * CFrame.Angles(0, -4.2379, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_09_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5549) * 70, 3, math.sin(4.5549) * 70)) * CFrame.Angles(0, -4.5549, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_09_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8719) * 78, 5, math.sin(4.8719) * 78)) * CFrame.Angles(0, -4.8719, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_09_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1889) * 86, 7, math.sin(5.1889) * 86)) * CFrame.Angles(0, -5.1889, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_09_15",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "holy") end)
    pcall(function() F:SetAttribute("Segment", 9) end)
    DECOR_COUNT = DECOR_COUNT + 1
end
table.insert(DECOR_FNS, decor09)
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 10 段: 额外景观层: 悬浮环块 / 地面光纹 / 按图专属附加景观 / 外沿收边 | 原生 Instance.new / 无外链 / 无第三方库
-- 第 10 段: 额外景观层, 五张图各不相同, 让画面更满更耐看
local k = "holy"
local R = 92

-- 通用: 16 块高低错落的悬浮环块, 全在场景半径内, 不挂在玩家身上
for i = 0, 15 do
    local a = (i / 16) * math.pi * 2
    local x = math.cos(a) * R
    local z = math.sin(a) * R
    local h = 14 + (i % 5) * 5
    local p = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(6, 2, 6),
        CFrame = CFrame.new(CENTER + Vector3.new(x, h, z)) * CFrame.Angles(0, -a, 0),
        Material = Enum.Material.Metal,
        Color = ACCENT,
        Transparency = 0.2,
    })
    p.Name = "Halo_" .. i
end

-- 通用: 地面第二层光纹, 24 块贴地小方片
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    local r = 28 + (i % 4) * 16
    place(F, {
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 0.4, math.sin(a) * r)) * CFrame.Angles(0, -a, 0),
        Material = Enum.Material.Neon,
        Color = i % 3 == 0 and GOLD or ACCENT,
        Transparency = 0.3,
    })
end

if k == "sky" then
    -- 云上: 四角小尖塔 + 星点垂链
    for i = 0, 3 do
        local a = (i / 4) * math.pi * 2 + math.rad(45)
        local x = math.cos(a) * 86
        local z = math.sin(a) * 86
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(22, 6, 6), CFrame = CFrame.new(CENTER + Vector3.new(x, 14, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
        place(F, { Shape = Enum.PartType.Wedge, Size = Vector3.new(8, 10, 8), CFrame = CFrame.new(CENTER + Vector3.new(x, 30, z)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
        for j = 0, 3 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(x, 38 + j * 4, z)), Material = Enum.Material.Neon, Color = GLASS, Transparency = 0.2 })
        end
    end
elseif k == "altar" then
    -- 祭坛: 内壁符文柱阵 + 垂链
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local r = 108
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(30, 4, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 16, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.35 })
        for j = 0, 4 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 8), 6 + j * 6, math.sin(a) * (r - 8))), Material = Enum.Material.Metal, Color = GOLD })
        end
    end
elseif k == "forest" then
    -- 森林: 藤架 + 树间灯串
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local r = 74
        local x = math.cos(a) * r
        local z = math.sin(a) * r
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(16, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 9, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.WoodPlanksPlanks, Color = Color3.fromRGB(104, 76, 48) })
        for j = 0, 3 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(x + (j - 1.5) * 4, 17, z)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.2 })
        end
    end
elseif k == "frost" then
    -- 霜光: 极光棱柱环 + 冰晶吊坠, 名字接上常驻变色呼吸
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 70
        local p = place(F, { Shape = Enum.PartType.Wedge, Size = Vector3.new(5, 12 + (i % 3) * 5, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 30, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad(10)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
        p.Name = "Aurora_Extra_" .. i
        place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 12), 8, math.sin(a) * (r - 12))), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.22 })
    end
elseif k == "ember" then
    -- 熔金: 浮金片环 + 熔沟火点, 名字接上红橙呼吸
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 76
        place(F, { Size = Vector3.new(8, 2, 6), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 26 + (i % 4) * 5, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad(18)), Material = Enum.Material.Metal, Color = i % 2 == 0 and GOLD or Color3.fromRGB(196, 136, 72) })
        local f = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 14), 4, math.sin(a) * (r - 14))), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.18 })
        f.Name = "Lava_Extra_" .. i
    end
end

if k == "holy" then
    -- 圣灵遗迹: 24 块悬浮残碑 + 12 串魂屑链 + 8 面灵旗立柱
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local r = 74 + (i % 3) * 8
        local p = place(F, { Size = Vector3.new(5, 10 + (i % 4) * 4, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 30 + (i % 5) * 4, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad((i % 3 - 1) * 6)), Material = Enum.Material.Slate, Color = MARBLE2, Transparency = 0.18 })
        p.Name = "FloatingStele_" .. i
    end
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local r = 52
        for j = 0, 3 do
            local q = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 12 + j * 5, math.sin(a) * r)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.3 })
            q.Name = "SoulChain_" .. i
        end
    end
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local r = 100
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(26, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 15, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })
        local f = place(F, { Size = Vector3.new(7, 12, 1), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 30, math.sin(a) * r)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(226, 238, 244), Transparency = 0.14 })
        f.Name = "HolyBanner"
    end
end

-- 一圈细立柱收边, 让外沿不空
for i = 0, 19 do
    local a = (i / 20) * math.pi * 2
    local r = 116
    place(F, { Size = Vector3.new(2, 6, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 3, math.sin(a) * r)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
end
local function decor10(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2746) * 46, 9, math.sin(3.2746) * 46)) * CFrame.Angles(0, -3.2746, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_10_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5916) * 54, 11, math.sin(3.5916) * 54)) * CFrame.Angles(0, -3.5916, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_10_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9086) * 62, 1, math.sin(3.9086) * 62)) * CFrame.Angles(0, -3.9086, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_10_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2256) * 70, 3, math.sin(4.2256) * 70)) * CFrame.Angles(0, -4.2256, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_10_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5426) * 78, 5, math.sin(4.5426) * 78)) * CFrame.Angles(0, -4.5426, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_10_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8596) * 86, 7, math.sin(4.8596) * 86)) * CFrame.Angles(0, -4.8596, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_10_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1766) * 94, 9, math.sin(5.1766) * 94)) * CFrame.Angles(0, -5.1766, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_10_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4936) * 102, 11, math.sin(5.4936) * 102)) * CFrame.Angles(0, -5.4936, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_10_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8106) * 110, 1, math.sin(5.8106) * 110)) * CFrame.Angles(0, -5.8106, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_10_08",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor10)
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 圣灵遗迹
-- 第 11 段: 主流程, 状态机, 兜底绑定 | 原生 Instance.new / 无外链 / 无第三方库
-- 主流程: 赋值前向声明, 统一调用装饰函数, 状态机收尾
local function buildScene()
    -- 顶层建模段已经把所有零件挂进 F, 这里只把它接进 workspace
    F.Parent = workspace
    sceneFolder = F
    if not decorDone then
        decorDone = true
        for _, fn in ipairs(DECOR_FNS) do
            pcall(fn, F)
        end
        -- 记下初始位姿, 第二次进图能完整复位
        for _, c in ipairs(F:GetDescendants()) do
            if c:IsA("BasePart") then
                RESTORE[c] = { cf = c.CFrame, tr = c.Transparency }
            end
        end
    end
    return F
end

local function startAmbient()
    if ambientRunning then return end
    ambientRunning = true
    if ambientMap then task.spawn(ambientMap) end
end

goToScene = function()
    if busy or inside then return end
    busy = true
    local hrp = getHRP()
    if not hrp then
        busy = false
        return
    end
    savedCF = hrp.CFrame
    freezeChar(true)
    hrp.CFrame = CFrame.new(VIEW_POS, CENTER)
    panel.Visible = false
    ball.Visible = true
    ball.Text = "入场"
    local F = buildScene()
    startAmbient()
    if startNpcWatch then pcall(function() task.spawn(startNpcWatch) end) end
    pcall(function() introHoly(F) end)
    pcall(function() travelHoly(hrp, F) end)
    freezeChar(false)
    inside = true
    ball.Text = "回"
    busy = false
end

collapseScene = function()
    if not sceneFolder then return end
    ambientRunning = false
    pcall(function() evacHoly(F) end)
    -- 进场动画会生成一批临时方块(轨道、落地光环等), 收图时统一清掉,
    -- 否则反复进出会越堆越多, 第二次进图画面就不干净了
    for _, c in ipairs(sceneFolder:GetDescendants()) do
        if c:IsA("BasePart") and not RESTORE[c] then
            pcall(function() c:Destroy() end)
        end
    end
    -- 撤离动画把建模件散开了, 逐件复位, 第二次进图画面完整
    for c, d in pairs(RESTORE) do
        pcall(function()
            c.CFrame = d.cf
            c.Transparency = d.tr
        end)
    end
    sceneFolder.Parent = nil
    sceneFolder = nil
    ambientRunning = false
end

goBack = function()
    if busy then return end
    busy = true
    ball.Text = "收图"
    local hrp = getHRP()
    if hrp then freezeChar(true) end
    collapseScene()
    if hrp and savedCF then
        hrp.CFrame = savedCF
    end
    if hrp then freezeChar(false) end
    inside = false
    ball.Text = "传"
    openPanel()
    busy = false
end

-- 第 11 段尾段再补一次双保险, 点击主绑定仍在第 2 段就地完成
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)
bindTap(goBtn, onGo)
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)
bindTap(backBtn, onBack)

-- 诊断出口: 让校验能确认跨段动画函数真的挂上了
pcall(function()
    _G.SONIC_DIAG = {
        intro = introHoly, travel = travelHoly, evac = evacHoly,
        ambient = ambientMap, npc = startNpcWatch,
        go = goToScene, back = goBack,
    }
end)
local function decor11(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1153) * 38, 5, math.sin(6.1153) * 38)) * CFrame.Angles(0, -6.1153, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_11_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1492) * 46, 7, math.sin(0.1492) * 46)) * CFrame.Angles(0, -0.1492, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_11_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4662) * 54, 9, math.sin(0.4662) * 54)) * CFrame.Angles(0, -0.4662, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_11_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7832) * 62, 11, math.sin(0.7832) * 62)) * CFrame.Angles(0, -0.7832, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_11_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1002) * 70, 1, math.sin(1.1002) * 70)) * CFrame.Angles(0, -1.1002, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_11_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4172) * 78, 3, math.sin(1.4172) * 78)) * CFrame.Angles(0, -1.4172, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_11_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7342) * 86, 5, math.sin(1.7342) * 86)) * CFrame.Angles(0, -1.7342, 0),
        Material = Enum.Material.Marble,
        Color = WHITE,
        Name = "HOLY_P02_11_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(3, 8, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0512) * 94, 7, math.sin(2.0512) * 94)) * CFrame.Angles(0, -2.0512, 0),
        Material = Enum.Material.Glass,
        Color = MINT,
        Name = "HOLY_P03_11_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 6, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3682) * 102, 9, math.sin(2.3682) * 102)) * CFrame.Angles(0, -2.3682, 0),
        Material = Enum.Material.Slate,
        Color = MARBLE2,
        Name = "HOLY_P00_11_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(2, 3, 2),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6852) * 110, 11, math.sin(2.6852) * 110)) * CFrame.Angles(0, -2.6852, 0),
        Material = Enum.Material.Neon,
        Color = ACCENT,
        Name = "HOLY_P01_11_09",
    })
end
table.insert(DECOR_FNS, decor11)
-- >>>>>>>>>> 第 11 段结束 / 全部完成 <<<<<<<<<<
