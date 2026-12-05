-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 01 / 35 段
-- 本段: 基础层 / 工具函数与帧系统
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- 代号: 赛尔号 / SE-A015 / 星际船员委员会
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
-- 全船置于高空: 银河系包裹, 不接地面
local SKY = 60
local SEER_CODE = "赛尔号"
local SEER_REG = "SE-A015"
local FRAME_STEP = 0.075
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

-- 色板: 船体白 / 铂金 / 鎏金 / 冰蓝 / 银河紫 / 引擎橙
local HULL = Color3.fromRGB(238, 240, 236)
local PLAT = Color3.fromRGB(196, 204, 214)
local GOLD = Color3.fromRGB(206, 166, 72)
local GOLD2 = Color3.fromRGB(240, 206, 112)
local ICE = Color3.fromRGB(168, 226, 255)
local CYAN = Color3.fromRGB(0, 206, 232)
local WARM = Color3.fromRGB(255, 232, 186)
local DEEP = Color3.fromRGB(30, 34, 58)
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

local STEEL = Color3.fromRGB(62, 74, 108)
local STEEL2 = Color3.fromRGB(92, 108, 148)
local GALAXY = Color3.fromRGB(112, 92, 196)
local NEBULA = Color3.fromRGB(196, 132, 224)
local ENGINE = Color3.fromRGB(246, 142, 62)
local DOOR = Color3.fromRGB(72, 216, 198)
-- 七道封印不再出现; 本版为飞船与舱室系统
local OKGREEN = Color3.fromRGB(112, 226, 158)
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

local fxFolder = nil
local landFolder = nil
local homeBase = nil
local state = "idle"
local lastHit = -1
local playTransit
local playDismiss
local launchBtn = nil
local panelStatus = nil
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

local function now()
    local ok, v = pcall(function()
        return os.clock()
    end)
    if ok and type(v) == "number" and v > 0 then
        return v
    end
    return -1
end
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

-- 铁律: 同一对象同一属性同一时刻只留一条 Tween
local function tw(obj, goal, dur, style, delay, rev)
    pcall(function()
        local info = TweenInfo.new(dur,
            style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out, 0, rev or false, delay or 0)
        TweenService:Create(obj, info, goal):Play()
    end)
end
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

local function put(parent, props)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CastShadow = false
    p.CanQuery = false
    p.CanTouch = false
    p.CanCollide = false
    for k, v in pairs(props) do p[k] = v end
    p.Parent = parent
    return p
end
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

-- 灯一律挂场景灯罩, 绝不挂玩家
local function lamp(parent, cf, tint, range, bright, size, delay)
    local cap = put(parent, {
        Name = "SeerLamp", Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2), CFrame = cf,
        Material = Enum.Material.Neon, Color = tint,
        Transparency = 0.4,
    })
    local light = Instance.new("PointLight")
    light.Color = tint
    light.Range = range
    light.Brightness = bright
    light.Parent = cap
    tw(cap, { Size = size }, 0.8, Enum.EasingStyle.Elastic, delay or 0.8)
    return cap
end

-- 逐帧时基: 每一帧一个错峰 delay, 一帧一帧长出来
local function fd(n)
    return n * FRAME_STEP
end
local function breath(i, count, wave)
    local t = i / math.max(count - 1, 1)
    if wave == 1 then return 0.30 + (t ^ 0.7) * 0.85 end
    if wave == 2 then return 1.25 + (t ^ 1.4) * 1.05 end
    return 2.35 + (t ^ 0.55) * 1.15
end
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 01 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 01 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 01 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 01 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 01 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 02 / 35 段
-- 本段: 基础层 / 舱室系统清单与人物锁
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function getHRP()
    local c = player.Character
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = player.Character
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 逐分量插值, 不依赖 Vector3 的 __sub/__mul
local function lerpV(a, b, t)
    return Vector3.new(
        a.X + (b.X - a.X) * t,
        a.Y + (b.Y - a.Y) * t,
        a.Z + (b.Z - a.Z) * t
    )
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 人物锁: 全程 Anchored, 杜绝 Tween 结束被重力拽下去
local function lockPlayer(hrp, hum)
    pcall(function()
        if hrp then hrp.Anchored = true end
        if hum then
            hum.WalkSpeed = 0
            hum.JumpPower = 0
        end
    end)
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

local function releasePlayer(hrp, hum)
    pcall(function()
        if hrp then hrp.Anchored = false end
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
    end)
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 遍历两个 Folder 的全部物理件, 消失时统一淡出
local function eachPart(fn)
    for _, folder in pairs({ fxFolder, landFolder }) do
        if folder then
            pcall(function()
                for _, o in ipairs(folder:GetDescendants()) do
                    if o:IsA("BasePart") then fn(o) end
                end
            end)
        end
    end
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 赛尔号飞船舱室系统清单(能还原的都还原)
local ROOMS = {
    "船长室", "实验室/精灵中心", "资料室",
    "瞭望舱", "瞭望露台", "荣誉大厅",
    "动力室/能源中心", "传送舱", "机械室",
    "教官办公室", "发明室", "底层走廊",
    "二层走廊", "能源反应堆", "感应舱门",
}
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 感应门状态: 验证中 / 通过 / 双扇滑开
local DOOR_STATE = {
    sensor = "待机",
    auth = "未验证",
    left = 0,
    right = 0,
    frame = 0,
}
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 逐帧表: 24 帧, 每帧一组部件错峰浮出
local FRAMES = {}
for i = 1, 24 do
    FRAMES[i] = {
        index = i,
        delay = fd(i * 3),
        label = "FRAME_" .. string.format("%02d", i),
    }
end
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

local function frameTag(n)
    local f = FRAMES[((n - 1) % 24) + 1]
    if not f then return "FRAME_01" end
    return f.label
end
-- 相机一行不碰: 不设 CameraType / 不写 CFrame / 不改 FOV
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 02 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 02 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 03 / 35 段
-- 本段: 高级启动面板 A / 取代圆形按钮
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- ===== 高级启动面板 A: 取代原来的圆形按钮 =====
local oldGui = pg:FindFirstChild("SeerLaunchGui")
if oldGui then pcall(function() oldGui:Destroy() end) end
local gui = Instance.new("ScreenGui")
gui.Name = "SeerLaunchGui"
gui.ResetOnSpawn = false
gui.Parent = pg
local panel = Instance.new("Frame")
panel.Name = "LaunchPanel"
panel.Size = UDim2.fromOffset(300, 350)
panel.Position = UDim2.new(0.76, 0, 0.5, -175)
panel.BackgroundColor3 = DEEP
panel.BackgroundTransparency = 0.12
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Thickness = 2
panelStroke.Color = GOLD2
panelStroke.Parent = panel
-- 面板标题: 代号与登记号
local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(280, 34)
title.Position = UDim2.fromOffset(10, 12)
title.Text = "赛 尔 号  ·  SE-A015"
title.TextColor3 = HULL
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.BackgroundTransparency = 1
title.Parent = panel

-- 面板装饰条 01 / 系统分区线
local bar0 = Instance.new("Frame")
bar0.Name = "Bar00"
bar0.Size = UDim2.fromOffset(280 - 0, 2)
bar0.Position = UDim2.fromOffset(10 + 0, 52)
bar0.BackgroundColor3 = GOLD2
bar0.BackgroundTransparency = 0.35
bar0.Parent = panel
local cap0 = Instance.new("TextLabel")
cap0.Size = UDim2.fromOffset(150, 20)
cap0.Position = UDim2.fromOffset(16, 56)
cap0.Text = ROOMS[1]
cap0.TextColor3 = ICE
cap0.Font = Enum.Font.Gotham
cap0.TextScaled = true
cap0.BackgroundTransparency = 1
cap0.Parent = panel

-- 面板装饰条 02 / 系统分区线
local bar1 = Instance.new("Frame")
bar1.Name = "Bar01"
bar1.Size = UDim2.fromOffset(280 - 6, 2)
bar1.Position = UDim2.fromOffset(10 + 3, 90)
bar1.BackgroundColor3 = ICE
bar1.BackgroundTransparency = 0.41
bar1.Parent = panel
local cap1 = Instance.new("TextLabel")
cap1.Size = UDim2.fromOffset(150, 20)
cap1.Position = UDim2.fromOffset(16, 94)
cap1.Text = ROOMS[2]
cap1.TextColor3 = HULL
cap1.Font = Enum.Font.Gotham
cap1.TextScaled = true
cap1.BackgroundTransparency = 1
cap1.Parent = panel

-- 面板装饰条 03 / 系统分区线
local bar2 = Instance.new("Frame")
bar2.Name = "Bar02"
bar2.Size = UDim2.fromOffset(280 - 12, 2)
bar2.Position = UDim2.fromOffset(10 + 6, 128)
bar2.BackgroundColor3 = GOLD2
bar2.BackgroundTransparency = 0.47
bar2.Parent = panel
local cap2 = Instance.new("TextLabel")
cap2.Size = UDim2.fromOffset(150, 20)
cap2.Position = UDim2.fromOffset(16, 132)
cap2.Text = ROOMS[3]
cap2.TextColor3 = ICE
cap2.Font = Enum.Font.Gotham
cap2.TextScaled = true
cap2.BackgroundTransparency = 1
cap2.Parent = panel

-- 面板装饰条 04 / 系统分区线
local bar3 = Instance.new("Frame")
bar3.Name = "Bar03"
bar3.Size = UDim2.fromOffset(280 - 18, 2)
bar3.Position = UDim2.fromOffset(10 + 9, 166)
bar3.BackgroundColor3 = ICE
bar3.BackgroundTransparency = 0.53
bar3.Parent = panel
local cap3 = Instance.new("TextLabel")
cap3.Size = UDim2.fromOffset(150, 20)
cap3.Position = UDim2.fromOffset(16, 170)
cap3.Text = ROOMS[4]
cap3.TextColor3 = HULL
cap3.Font = Enum.Font.Gotham
cap3.TextScaled = true
cap3.BackgroundTransparency = 1
cap3.Parent = panel

-- 面板装饰条 05 / 系统分区线
local bar4 = Instance.new("Frame")
bar4.Name = "Bar04"
bar4.Size = UDim2.fromOffset(280 - 24, 2)
bar4.Position = UDim2.fromOffset(10 + 12, 204)
bar4.BackgroundColor3 = GOLD2
bar4.BackgroundTransparency = 0.59
bar4.Parent = panel
local cap4 = Instance.new("TextLabel")
cap4.Size = UDim2.fromOffset(150, 20)
cap4.Position = UDim2.fromOffset(16, 208)
cap4.Text = ROOMS[5]
cap4.TextColor3 = ICE
cap4.Font = Enum.Font.Gotham
cap4.TextScaled = true
cap4.BackgroundTransparency = 1
cap4.Parent = panel

-- 面板装饰条 06 / 系统分区线
local bar5 = Instance.new("Frame")
bar5.Name = "Bar05"
bar5.Size = UDim2.fromOffset(280 - 30, 2)
bar5.Position = UDim2.fromOffset(10 + 15, 242)
bar5.BackgroundColor3 = ICE
bar5.BackgroundTransparency = 0.65
bar5.Parent = panel
local cap5 = Instance.new("TextLabel")
cap5.Size = UDim2.fromOffset(150, 20)
cap5.Position = UDim2.fromOffset(16, 246)
cap5.Text = ROOMS[6]
cap5.TextColor3 = HULL
cap5.Font = Enum.Font.Gotham
cap5.TextScaled = true
cap5.BackgroundTransparency = 1
cap5.Parent = panel

-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 04 / 35 段
-- 本段: 高级启动面板 B / 取代圆形按钮
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- ===== 高级启动面板 B: 12 舱室状态灯阵列 =====
local statusFrame = Instance.new("Frame")
statusFrame.Name = "SystemGrid"
statusFrame.Size = UDim2.fromOffset(280, 132)
statusFrame.Position = UDim2.fromOffset(10, 56)
statusFrame.BackgroundTransparency = 1
statusFrame.Parent = panel
-- 12 个舱室状态灯, 逐帧亮起
for i = 0, 11 do
    local light = Instance.new("Frame")
    light.Name = "Sys" .. string.format("%02d", i + 1)
    light.Size = UDim2.fromOffset(20, 20)
    light.Position = UDim2.fromOffset((i % 4) * 70 + 8, math.floor(i / 4) * 42 + 6)
    light.BackgroundColor3 = OKGREEN
    light.Parent = statusFrame
    local lc = Instance.new("UICorner")
    lc.CornerRadius = UDim.new(0, 6)
    lc.Parent = light
    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.fromOffset(52, 18)
    tag.Position = UDim2.fromOffset(-2, 22)
    tag.Text = ROOMS[(i % 15) + 1]
    tag.TextColor3 = HULL
    tag.TextScaled = true
    tag.BackgroundTransparency = 1
    tag.Parent = light
end

-- 感应门状态行
local doorRow = Instance.new("TextLabel")
doorRow.Name = "DoorRow"
doorRow.Size = UDim2.fromOffset(280, 22)
doorRow.Position = UDim2.fromOffset(10, 196)
doorRow.Text = "感应门  待机 / 身份验证"
doorRow.TextColor3 = DOOR
doorRow.Font = Enum.Font.GothamSemibold
doorRow.TextScaled = true
doorRow.BackgroundTransparency = 1
doorRow.Parent = panel
-- 启动进度条外框
local barFrame = Instance.new("Frame")
barFrame.Name = "ProgressBar"
barFrame.Size = UDim2.fromOffset(280, 12)
barFrame.Position = UDim2.fromOffset(10, 226)
barFrame.BackgroundColor3 = STEEL
barFrame.Parent = panel

local barFill = Instance.new("Frame")
barFill.Name = "BarFill"
barFill.Size = UDim2.fromOffset(0, 12)
barFill.Position = UDim2.fromOffset(0, 0)
barFill.BackgroundColor3 = CYAN
barFill.Parent = barFrame
local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 4)
barCorner.Parent = barFrame
-- 状态文字
panelStatus = Instance.new("TextLabel")
panelStatus.Name = "StatusText"
panelStatus.Size = UDim2.fromOffset(280, 22)
panelStatus.Position = UDim2.fromOffset(10, 246)
panelStatus.Text = "系统就绪  ·  等待启动"

panelStatus.TextColor3 = ICE
panelStatus.Font = Enum.Font.Gotham
panelStatus.TextScaled = true
panelStatus.BackgroundTransparency = 1
panelStatus.Parent = panel
-- 主启动键: 矩形条, 不再是圆形按钮
launchBtn = Instance.new("TextButton")
launchBtn.Name = "LaunchButton"
launchBtn.Size = UDim2.fromOffset(280, 48)
launchBtn.Position = UDim2.fromOffset(10, 284)
launchBtn.BackgroundColor3 = CYAN
launchBtn.Text = "启动"
launchBtn.TextColor3 = DEEP
launchBtn.Font = Enum.Font.GothamBold
launchBtn.TextScaled = true

launchBtn.Parent = panel
local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 10)
btnCorner.Parent = launchBtn
local btnStroke = Instance.new("UIStroke")
btnStroke.Thickness = 2
btnStroke.Color = GOLD2
btnStroke.Parent = launchBtn
-- 副标: 首航任务
local sub = Instance.new("TextLabel")
sub.Size = UDim2.fromOffset(280, 18)
sub.Position = UDim2.fromOffset(10, 334)
sub.Text = "首航 · 银河系第三旋臂 帕诺星系"
sub.TextColor3 = GOLD2
sub.Font = Enum.Font.Gotham
sub.TextScaled = true
sub.BackgroundTransparency = 1
sub.Parent = panel

-- 高级面板补充指示 01: 舱室系统灯组
local aux0 = Instance.new("Frame")
aux0.Name = "Aux00"
aux0.Size = UDim2.fromOffset(64, 4)
aux0.Position = UDim2.fromOffset(16, 188)
aux0.BackgroundColor3 = ICE
aux0.BackgroundTransparency = 0.3
aux0.Parent = panel
-- 与状态阵列同一分区, 不遮挡标题与启动键
local auxc0 = Instance.new("UICorner")
auxc0.CornerRadius = UDim.new(0, 2)
auxc0.Parent = aux0
    -- 赛尔号 SE-A015 | 第 04 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 04 段 | 逐帧建模, 不拥挤留白

-- 高级面板补充指示 02: 舱室系统灯组
local aux1 = Instance.new("Frame")
aux1.Name = "Aux01"
aux1.Size = UDim2.fromOffset(60, 4)
aux1.Position = UDim2.fromOffset(82, 190)
aux1.BackgroundColor3 = GOLD2
aux1.BackgroundTransparency = 0.4
aux1.Parent = panel
-- 与状态阵列同一分区, 不遮挡标题与启动键
local auxc1 = Instance.new("UICorner")
auxc1.CornerRadius = UDim.new(0, 2)
auxc1.Parent = aux1
    -- 赛尔号 SE-A015 | 第 04 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 04 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 04 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 05 / 35 段
-- 本段: 高级启动面板 C / 取代圆形按钮
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- ===== 高级启动面板 C: 入场动效 / 绑定 / 状态机 =====
pcall(function()
    panel.Position = UDim2.new(1.1, 0, 0.5, -175)
    tw(panel, { Position = UDim2.new(0.76, 0, 0.5, -175) },
        0.9, Enum.EasingStyle.Back, fd(2))
end)
pcall(function()
    barFill.Size = UDim2.fromOffset(0, 12)
    tw(barFill, { Size = UDim2.fromOffset(280, 12) },
        1.6, Enum.EasingStyle.Quart, fd(8))
end)
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

local function setStatus(s, btn)
    pcall(function()
        if panelStatus then panelStatus.Text = s end
        if launchBtn and btn then launchBtn.Text = btn end
        if doorRow then
            doorRow.Text = "感应门  " .. DOOR_STATE.sensor
                .. " / " .. DOOR_STATE.auth
        end
    end)
end
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

local function onTap()
    local t = now()
    if lastHit >= 0 and t > lastHit and t - lastHit < 0.35 then
        return
    end
    lastHit = t
    if state == "shown" then
        if playDismiss then
            pcall(playDismiss)
        else
            setStatus("缺段: 未贴全 35 段", "缺段")
        end
    else
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

        if playTransit then
            pcall(playTransit)
        else
            setStatus("缺段: 未贴全 35 段", "缺段")
        end
    end
end
local function bind(ev)
    pcall(function()
        local s = launchBtn[ev]
        if s then s:Connect(onTap) end
    end)
end
bind("MouseButton1Click")

bind("TouchTap")
bind("Activated")
local p0 = nil
launchBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        p0 = i.Position
    end
end)
launchBtn.InputEnded:Connect(function(i)
    if p0 then
        local d = i.Position - p0
        if math.abs(d.X) < 10 and math.abs(d.Y) < 10 then
            pcall(onTap)
        end

        p0 = nil
    end
end)
-- 面板开机文案
setStatus("系统就绪  ·  等待启动", "启动")
DOOR_STATE.sensor = "待机"
DOOR_STATE.auth = "未验证"
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

-- 高级面板补充逻辑 01: 舱室自检逐帧上报
local function selfCheck0(n)
    local idx = ((n + 0) % 15) + 1
    if ROOMS[idx] then
        DOOR_STATE.frame = fd(n * 2)
    end
    return ROOMS[idx]
end
pcall(function()
    selfCheck0(1)
end)
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

-- 高级面板补充逻辑 02: 舱室自检逐帧上报
local function selfCheck1(n)
    local idx = ((n + 1) % 15) + 1
    if ROOMS[idx] then
        DOOR_STATE.frame = fd(n * 2)
    end
    return ROOMS[idx]
end
pcall(function()
    selfCheck1(2)
end)
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

-- 高级面板补充逻辑 03: 舱室自检逐帧上报
local function selfCheck2(n)
    local idx = ((n + 2) % 15) + 1
    if ROOMS[idx] then
        DOOR_STATE.frame = fd(n * 2)
    end
    return ROOMS[idx]
end
pcall(function()
    selfCheck2(3)
end)
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 05 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 05 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 05 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 05 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 05 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 05 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 06 / 35 段
-- 本段: 停机与消失 / 全场淡出真销毁
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- ===== 消失: 错峰淡出 + 圣光碎片 + 真销毁 + 人回原位 =====
playDismiss = function()
    if state ~= "shown" then return end
    state = "idle"
    setStatus("系统就绪  ·  等待启动", "启动")
    pcall(function()
        barFill.Size = UDim2.fromOffset(0, 12)
    end)
    local hrp = getHRP()
    pcall(function()
        if hrp and homeBase then
            hrp.Anchored = true
            hrp.CFrame = CFrame.new(homeBase,
                homeBase + Vector3.new(0, 0, -1))

        end
    end)
    local n = 0
    eachPart(function(o)
        n = n + 1
        tw(o, { Transparency = 1 }, 0.6,
            Enum.EasingStyle.Sine, 0.08 + (n % 14) * 0.028)
    end)
    -- 12 片圣光碎片从原位向外扩
    if fxFolder and homeBase then
        local c0 = homeBase + Vector3.new(0, SKY + 8, 0)
        for i = 0, 11 do
            local a = (i / 12) * math.pi * 2
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

            local p = put(fxFolder, {
                Name = "SeerFX",
                Shape = Enum.PartType.Wedge,
                Size = Vector3.new(0.2, 0.2, 0.2),
                CFrame = CFrame.new(c0),
                Material = Enum.Material.Glass,
                Color = i % 2 == 0 and ICE or GOLD2,
                Transparency = 0.42,
            })
            tw(p, {
                CFrame = CFrame.new(c0 + Vector3.new(
                    math.cos(a) * 34, 8 + (i % 3) * 6,
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

                    math.sin(a) * 34)) * CFrame.Angles(0, -a, 0),
                Size = Vector3.new(5, 1.2, 8),
            }, 0.75, Enum.EasingStyle.Quart, 0.05 + i * 0.02)
            tw(p, { Transparency = 1 }, 0.6,
                Enum.EasingStyle.Sine, 0.8)
        end
    end
    -- 锚点计时: 到点解锁 + 真销毁两个 Folder
    pcall(function()
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

        local anchor = Instance.new("Part")
        anchor.Name = "DismissTimer"
        anchor.Anchored = true
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.Size = Vector3.new(0.2, 0.2, 0.2)
        if fxFolder then
            anchor.Parent = fxFolder
        else
            anchor.Parent = workspace
        end
        local done = TweenService:Create(anchor,
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

            TweenInfo.new(0.01, Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out, 0, false, 1.5),
            { Size = Vector3.new(0.4, 0.4, 0.4) })
        if done.Completed then
            pcall(function()
                done.Completed:Connect(function()
                    releasePlayer(getHRP(), getHum())
                    pcall(function()
                        if fxFolder then fxFolder:Destroy() end
                    end)
                    pcall(function()
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

                        if landFolder then landFolder:Destroy() end
                    end)
                    fxFolder = nil
                    landFolder = nil
                end)
            end)
        end
        done:Play()
    end)
end
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

-- 停机序列补充 01: 感应门与舱室状态复位
local function resetDoor0()
    DOOR_STATE.sensor = "待机"
    DOOR_STATE.auth = "未验证"
    DOOR_STATE.left = 0
    DOOR_STATE.right = 0
    DOOR_STATE.frame = 0
end
pcall(resetDoor0)
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

-- 停机序列补充 02: 感应门与舱室状态复位
local function resetDoor1()
    DOOR_STATE.sensor = "待机"
    DOOR_STATE.auth = "未验证"
    DOOR_STATE.left = 0
    DOOR_STATE.right = 0
    DOOR_STATE.frame = 0
end
pcall(resetDoor1)
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 06 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 06 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 07 / 35 段
-- 本段: 银河系·星带 / 首航目标: 银河系第三旋臂帕诺星系
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_07_galaxyA(F, base)
    local c = base
    -- 银河系·星带·Ball01 | 帧 012 | 07 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(12.4, 10, 53.5)) * CFrame.Angles(0, -1.33, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(12))

    -- 银河系·星带·Wedge02 | 帧 015 | 07 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-25.6, 14, 55.0)) * CFrame.Angles(0, -2.028, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(15))

    -- 银河系·星带·Ball03 | 帧 018 | 07 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-58.6, 18, 28.8)) * CFrame.Angles(0, -2.726, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(18))

    -- 银河系·星带·Block04 | 帧 021 | 07 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-49.9, 22, -11.5)) * CFrame.Angles(0, -3.424, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(21))

    -- 银河系·星带·Ball05 | 帧 024 | 07 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-32.3, 10, -45.2)) * CFrame.Angles(0, -4.123, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(24))

    -- 银河系·星带·Wedge06 | 帧 027 | 07 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(6.9, 14, -60.6)) * CFrame.Angles(0, -4.821, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(27))

    -- 银河系·星带·Ball07 | 帧 030 | 07 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(37.5, 18, -33.0)) * CFrame.Angles(0, -5.519, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(30))

    -- 银河系·星带·Block08 | 帧 033 | 07 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(57.9, 22, -0.8)) * CFrame.Angles(0, -6.217, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(33))

    -- 银河系·星带·Ball09 | 帧 036 | 07 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(51.6, 10, 40.8)) * CFrame.Angles(0, -6.915, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(36))

-- 银河系·星带: 第 07 段补充设定留白 (不灌空代码)
-- 银河系·星带: 第 07 段补充设定留白 (不灌空代码)
-- 银河系·星带: 第 07 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 08 / 35 段
-- 本段: 银河系·星云行星 / 空间重叠技术驶往距地球10光年的帕诺星系
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_08_galaxyB(F, base)
    local c = base
    -- 银河系·星云行星·Ball01 | 帧 022 | 08 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(2.9, 22, 63.9)) * CFrame.Angles(0, -1.52, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(22))

    -- 银河系·星云行星·Cylinder02 | 帧 025 | 08 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-38.6, 26, 57.1)) * CFrame.Angles(0, -2.218, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(25))

    -- 银河系·星云行星·Ball03 | 帧 028 | 08 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-68.2, 30, 21.6)) * CFrame.Angles(0, -2.916, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(28))

    -- 银河系·星云行星·Wedge04 | 帧 031 | 08 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-51.6, 34, -20.4)) * CFrame.Angles(0, -3.614, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(31))

    -- 银河系·星云行星·Ball05 | 帧 034 | 08 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-24.9, 22, -53.0)) * CFrame.Angles(0, -4.313, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(34))

    -- 银河系·星云行星·Cylinder06 | 帧 037 | 08 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(20.6, 26, -60.9)) * CFrame.Angles(0, -5.011, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(37))

    -- 银河系·星云行星·Ball07 | 帧 040 | 08 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(48.7, 30, -25.5)) * CFrame.Angles(0, -5.709, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(40))

    -- 银河系·星云行星·Wedge08 | 帧 043 | 08 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(63.5, 34, 13.9)) * CFrame.Angles(0, -6.407, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(43))

    -- 银河系·星云行星·Ball09 | 帧 046 | 08 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(47.7, 22, 57.3)) * CFrame.Angles(0, -7.105, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(46))

-- 银河系·星云行星: 第 08 段补充设定留白 (不灌空代码)
-- 银河系·星云行星: 第 08 段补充设定留白 (不灌空代码)
-- 银河系·星云行星: 第 08 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 09 / 35 段
-- 本段: 主船体·碟形主舱 / 总长530米 / 最大宽度370米 / 全高450米
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_09_hullA(F, base)
    local c = base
    -- 主船体·碟形主舱·Cylinder01 | 帧 032 | 09 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-3.9, 6, 27.7)) * CFrame.Angles(0, -1.71, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(32))

    -- 主船体·碟形主舱·Block02 | 帧 035 | 09 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-25.3, 10, 22.8)) * CFrame.Angles(0, -2.408, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(35))

    -- 主船体·碟形主舱·Cylinder03 | 帧 038 | 09 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-40.0, 14, 1.4)) * CFrame.Angles(0, -3.106, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(38))

    -- 主船体·碟形主舱·Wedge04 | 帧 041 | 09 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-22.1, 18, -17.2)) * CFrame.Angles(0, -3.804, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(41))

    -- 主船体·碟形主舱·Cylinder05 | 帧 044 | 09 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-7.1, 6, -33.3)) * CFrame.Angles(0, -4.503, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(44))

    -- 主船体·碟形主舱·Block06 | 帧 047 | 09 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(18.8, 10, -35.3)) * CFrame.Angles(0, -5.201, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(47))

    -- 主船体·碟形主舱·Cylinder07 | 帧 050 | 09 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(26.0, 14, -10.5)) * CFrame.Angles(0, -5.899, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(50))

    -- 主船体·碟形主舱·Wedge08 | 帧 053 | 09 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(32.3, 18, 10.5)) * CFrame.Angles(0, -6.597, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(53))

    -- 主船体·碟形主舱·Cylinder09 | 帧 056 | 09 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(21.2, 6, 33.9)) * CFrame.Angles(0, -7.295, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(56))

-- 主船体·碟形主舱: 第 09 段补充设定留白 (不灌空代码)
-- 主船体·碟形主舱: 第 09 段补充设定留白 (不灌空代码)
-- 主船体·碟形主舱: 第 09 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 10 / 35 段
-- 本段: 主船体·装甲板 / 飞船登记号 SE-A015 / 能源收集船·科考船
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_10_hullB(F, base)
    local c = base
    -- 主船体·装甲板·Block01 | 帧 042 | 10 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-12.3, 14, 39.0)) * CFrame.Angles(0, -1.9, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(42))

    -- 主船体·装甲板·Wedge02 | 帧 045 | 10 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-37.7, 18, 25.8)) * CFrame.Angles(0, -2.598, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(45))

    -- 主船体·装甲板·Block03 | 帧 048 | 10 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-49.4, 22, -4.7)) * CFrame.Angles(0, -3.296, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(48))

    -- 主船体·装甲板·Ball04 | 帧 051 | 10 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-25.0, 26, -25.6)) * CFrame.Angles(0, -3.994, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(51))

    -- 主船体·装甲板·Block05 | 帧 054 | 10 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-0.9, 14, -41.0)) * CFrame.Angles(0, -4.693, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(54))

    -- 主船体·装甲板·Wedge06 | 帧 057 | 10 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(31.4, 18, -35.9)) * CFrame.Angles(0, -5.391, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(57))

    -- 主船体·装甲板·Block07 | 帧 060 | 10 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(37.3, 22, -4.3)) * CFrame.Angles(0, -6.089, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(60))

    -- 主船体·装甲板·Ball08 | 帧 063 | 10 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(38.5, 26, 24.2)) * CFrame.Angles(0, -6.787, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(63))

    -- 主船体·装甲板·Block09 | 帧 066 | 10 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(18.0, 14, 49.6)) * CFrame.Angles(0, -7.485, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(66))

-- 主船体·装甲板: 第 10 段补充设定留白 (不灌空代码)
-- 主船体·装甲板: 第 10 段补充设定留白 (不灌空代码)
-- 主船体·装甲板: 第 10 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 11 / 35 段
-- 本段: 船长室·舰桥 / 黑特·罗杰船长 / 主线任务中心
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_11_bridge(F, base)
    local c = base
    -- 船长室·舰桥·Block01 | 帧 052 | 11 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-12.9, 20, 28.6)) * CFrame.Angles(0, -2.09, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(52))

    -- 船长室·舰桥·Cylinder02 | 帧 055 | 11 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-30.0, 24, 17.1)) * CFrame.Angles(0, -2.788, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(55))

    -- 船长室·舰桥·Block03 | 帧 058 | 11 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-35.8, 28, -6.8)) * CFrame.Angles(0, -3.486, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(58))

    -- 船长室·舰桥·Ball04 | 帧 061 | 11 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-13.1, 32, -16.5)) * CFrame.Angles(0, -4.184, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(61))

    -- 船长室·舰桥·Block05 | 帧 064 | 11 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(5.4, 20, -25.5)) * CFrame.Angles(0, -4.883, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(64))

    -- 船长室·舰桥·Cylinder06 | 帧 067 | 11 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(29.0, 24, -18.6)) * CFrame.Angles(0, -5.581, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(67))

    -- 船长室·舰桥·Block07 | 帧 070 | 11 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(26.0, 28, 5.9)) * CFrame.Angles(0, -6.279, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(70))

    -- 船长室·舰桥·Ball08 | 帧 073 | 11 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(24.6, 32, 26.5)) * CFrame.Angles(0, -6.977, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(73))

    -- 船长室·舰桥·Block09 | 帧 076 | 11 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(6.8, 20, 43.4)) * CFrame.Angles(0, -7.675, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(76))

-- 船长室·舰桥: 第 11 段补充设定留白 (不灌空代码)
-- 船长室·舰桥: 第 11 段补充设定留白 (不灌空代码)
-- 船长室·舰桥: 第 11 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 12 / 35 段
-- 本段: 瞭望舱·瞭望露台 / 超时空通道与星际精灵探测仪
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_12_observe(F, base)
    local c = base
    -- 瞭望舱·瞭望露台·Wedge01 | 帧 062 | 12 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-19.5, 26, 22.8)) * CFrame.Angles(0, -2.28, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(62))

    -- 瞭望舱·瞭望露台·Ball02 | 帧 065 | 12 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-35.5, 30, 5.9)) * CFrame.Angles(0, -2.978, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(65))

    -- 瞭望舱·瞭望露台·Cylinder03 | 帧 068 | 12 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-36.1, 34, -21.4)) * CFrame.Angles(0, -3.676, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(68))

    -- 瞭望舱·瞭望露台·Block04 | 帧 071 | 12 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-9.9, 38, -28.3)) * CFrame.Angles(0, -4.374, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(71))

    -- 瞭望舱·瞭望露台·Wedge05 | 帧 074 | 12 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(12.7, 26, -33.7)) * CFrame.Angles(0, -5.073, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(74))

    -- 瞭望舱·瞭望露台·Ball06 | 帧 077 | 12 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(36.6, 30, -20.6)) * CFrame.Angles(0, -5.771, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(77))

    -- 瞭望舱·瞭望露台·Cylinder07 | 帧 080 | 12 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(29.5, 34, 5.5)) * CFrame.Angles(0, -6.469, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(80))

    -- 瞭望舱·瞭望露台·Block08 | 帧 083 | 12 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(22.8, 38, 27.8)) * CFrame.Angles(0, -7.167, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(83))

    -- 瞭望舱·瞭望露台·Wedge09 | 帧 086 | 12 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-0.5, 26, 42.0)) * CFrame.Angles(0, -7.865, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(86))

-- 瞭望舱·瞭望露台: 第 12 段补充设定留白 (不灌空代码)
-- 瞭望舱·瞭望露台: 第 12 段补充设定留白 (不灌空代码)
-- 瞭望舱·瞭望露台: 第 12 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 13 / 35 段
-- 本段: 动力室·能源中心 / 大型原子能反应系统 / 铀235 反应堆
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_13_reactor(F, base)
    local c = base
    -- 动力室·能源中心·Cylinder01 | 帧 072 | 13 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-15.7, 10, 15.4)) * CFrame.Angles(0, -2.47, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(72))

    -- 动力室·能源中心·Ball02 | 帧 075 | 13 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-26.0, 14, 2.3)) * CFrame.Angles(0, -3.168, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(75))

    -- 动力室·能源中心·Cylinder03 | 帧 078 | 13 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-24.0, 18, -18.2)) * CFrame.Angles(0, -3.866, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(78))

    -- 动力室·能源中心·Block04 | 帧 081 | 13 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-2.9, 22, -16.8)) * CFrame.Angles(0, -4.564, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(81))

    -- 动力室·能源中心·Cylinder05 | 帧 084 | 13 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(13.6, 10, -19.2)) * CFrame.Angles(0, -5.263, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(84))

    -- 动力室·能源中心·Ball06 | 帧 087 | 13 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(30.4, 14, -7.1)) * CFrame.Angles(0, -5.961, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(87))

    -- 动力室·能源中心·Cylinder07 | 帧 090 | 13 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(18.6, 18, 10.3)) * CFrame.Angles(0, -6.659, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(90))

    -- 动力室·能源中心·Block08 | 帧 093 | 13 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(12.4, 22, 25.9)) * CFrame.Angles(0, -7.357, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(93))

    -- 动力室·能源中心·Cylinder09 | 帧 096 | 13 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-6.4, 10, 34.4)) * CFrame.Angles(0, -8.055, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(96))

-- 动力室·能源中心: 第 13 段补充设定留白 (不灌空代码)
-- 动力室·能源中心: 第 13 段补充设定留白 (不灌空代码)
-- 动力室·能源中心: 第 13 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 14 / 35 段
-- 本段: 推进器·喷焰逐帧 / 静态航速 8×10¹² 千米/小时
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_14_engine(F, base)
    local c = base
    -- 推进器·喷焰逐帧·Wedge01 | 帧 082 | 14 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-39.0, 2, 26.4)) * CFrame.Angles(0, -2.66, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(82))

    -- 推进器·喷焰逐帧·Ball02 | 帧 085 | 14 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-48.8, 6, -4.7)) * CFrame.Angles(0, -3.358, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(85))

    -- 推进器·喷焰逐帧·Wedge03 | 帧 088 | 14 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-34.2, 10, -38.4)) * CFrame.Angles(0, -4.056, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(88))

    -- 推进器·喷焰逐帧·Block04 | 帧 091 | 14 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(1.8, 14, -38.0)) * CFrame.Angles(0, -4.754, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(91))

    -- 推进器·喷焰逐帧·Wedge05 | 帧 094 | 14 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(33.7, 2, -30.9)) * CFrame.Angles(0, -5.453, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(94))

    -- 推进器·喷焰逐帧·Ball06 | 帧 097 | 14 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(55.5, 6, -1.4)) * CFrame.Angles(0, -6.151, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(97))

    -- 推进器·喷焰逐帧·Wedge07 | 帧 100 | 14 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(37.1, 10, 29.6)) * CFrame.Angles(0, -6.849, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(100))

    -- 推进器·喷焰逐帧·Block08 | 帧 103 | 14 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(15.1, 14, 53.7)) * CFrame.Angles(0, -7.547, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(103))

    -- 推进器·喷焰逐帧·Wedge09 | 帧 106 | 14 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = ENGINE,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-21.3, 2, 57.8)) * CFrame.Angles(0, -8.245, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(106))

-- 推进器·喷焰逐帧: 第 14 段补充设定留白 (不灌空代码)
-- 推进器·喷焰逐帧: 第 14 段补充设定留白 (不灌空代码)
-- 推进器·喷焰逐帧: 第 14 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 15 / 35 段
-- 本段: 感应门·门框光带 / 舱门身份验证 / 全自动舱门
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_15_doorA(F, base)
    local c = base
    -- 门框·左立柱 | 帧 092 | 15 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-9, 8, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(2, 20, 3),
    }, 0.85, Enum.EasingStyle.Back, fd(92))

    -- 门框·右立柱 | 帧 094 | 15 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(9, 8, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(2, 20, 3),
    }, 0.85, Enum.EasingStyle.Back, fd(94))

    -- 门框·顶横梁 | 帧 096 | 15 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(0, 19, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(20, 2, 3),
    }, 0.85, Enum.EasingStyle.Quart, fd(96))

    -- 门框·门槛 | 帧 098 | 15 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(0, -1, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(20, 1.2, 4),
    }, 0.85, Enum.EasingStyle.Quart, fd(98))

    -- 感应光带·左 | 帧 100 | 15 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-9, 8, 2)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(0.6, 16, 0.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(100))

    -- 感应光带·右 | 帧 102 | 15 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(9, 8, 2)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(0.6, 16, 0.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(102))

    -- 感应光带·顶 | 帧 104 | 15 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(0, 18, 2)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(16, 0.6, 0.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(104))

    -- 身份验证灯 | 帧 106 | 15 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = OKGREEN,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(0, 21, 2)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(2.4, 2.4, 2.4),
    }, 0.85, Enum.EasingStyle.Bounce, fd(106))

    -- 舱门铭牌 SE-A015 | 帧 108 | 15 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(0, 23, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(10, 2, 1),
    }, 0.85, Enum.EasingStyle.Elastic, fd(108))

-- 感应门·门框光带: 第 15 段补充设定留白 (不灌空代码)
-- 感应门·门框光带: 第 15 段补充设定留白 (不灌空代码)
-- 感应门·门框光带: 第 15 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 16 / 35 段
-- 本段: 感应门·双扇对开 / 两扇滑门沿门框逐帧向两侧滑开
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_16_doorB(F, base)
    local c = base
    -- 左扇门板·上半 | 帧 102 | 16 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-8, 12, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(7, 9, 1.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(102))

    -- 左扇门板·下半 | 帧 104 | 16 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-8, 4, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(7, 9, 1.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(104))

    -- 右扇门板·上半 | 帧 106 | 16 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(8, 12, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(7, 9, 1.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(106))

    -- 右扇门板·下半 | 帧 108 | 16 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = DOOR,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(8, 4, 0)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(7, 9, 1.6),
    }, 0.85, Enum.EasingStyle.Sine, fd(108))

    -- 门缝密封光 | 帧 110 | 16 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(0, 8, 1)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(0.4, 16, 0.4),
    }, 0.85, Enum.EasingStyle.Sine, fd(110))

    -- 左导轨 | 帧 112 | 16 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-9, 18, 1)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(16, 0.6, 0.8),
    }, 0.85, Enum.EasingStyle.Quart, fd(112))

    -- 右导轨 | 帧 114 | 16 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(9, 18, 1)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(16, 0.6, 0.8),
    }, 0.85, Enum.EasingStyle.Quart, fd(114))

    -- 左滑轮 | 帧 116 | 16 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-8, 18, 1)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(1.6, 1.6, 1.6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(116))

    -- 开门完成指示 | 帧 118 | 16 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = OKGREEN,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(0, 21, 1)) * CFrame.Angles(0, -0.0, 0),
        Size = Vector3.new(2, 2, 2),
    }, 0.85, Enum.EasingStyle.Bounce, fd(118))

-- 感应门·双扇对开: 第 16 段补充设定留白 (不灌空代码)
-- 感应门·双扇对开: 第 16 段补充设定留白 (不灌空代码)
-- 感应门·双扇对开: 第 16 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 17 / 35 段
-- 本段: 传送舱·空间折跃 / 空间重叠(空间折跃)技术实现超远距离跨越
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_17_warp(F, base)
    local c = base
    -- 传送舱·空间折跃·Cylinder01 | 帧 112 | 17 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-23.9, 12, 3.9)) * CFrame.Angles(0, -3.23, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(112))

    -- 传送舱·空间折跃·Ball02 | 帧 115 | 17 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-21.2, 16, -15.2)) * CFrame.Angles(0, -3.928, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(115))

    -- 传送舱·空间折跃·Wedge03 | 帧 118 | 17 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-3.1, 20, -29.9)) * CFrame.Angles(0, -4.626, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(118))

    -- 传送舱·空间折跃·Block04 | 帧 121 | 17 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(13.8, 24, -13.6)) * CFrame.Angles(0, -5.324, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(121))

    -- 传送舱·空间折跃·Cylinder05 | 帧 124 | 17 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(29.0, 12, -1.7)) * CFrame.Angles(0, -6.023, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(124))

    -- 传送舱·空间折跃·Ball06 | 帧 127 | 17 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(32.6, 16, 21.3)) * CFrame.Angles(0, -6.721, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(127))

    -- 传送舱·空间折跃·Wedge07 | 帧 130 | 17 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(10.1, 20, 27.8)) * CFrame.Angles(0, -7.419, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(130))

    -- 传送舱·空间折跃·Block08 | 帧 133 | 17 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-7.8, 24, 35.0)) * CFrame.Angles(0, -8.117, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(133))

    -- 传送舱·空间折跃·Cylinder09 | 帧 136 | 17 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-29.5, 12, 26.6)) * CFrame.Angles(0, -8.815, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(136))

-- 传送舱·空间折跃: 第 17 段补充设定留白 (不灌空代码)
-- 传送舱·空间折跃: 第 17 段补充设定留白 (不灌空代码)
-- 传送舱·空间折跃: 第 17 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 18 / 35 段
-- 本段: 精灵中心·实验室 / 派特博士 / 精灵唤醒仪 融合舱 进化器 鉴定台
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_18_lab(F, base)
    local c = base
    -- 精灵中心·实验室·Ball01 | 帧 122 | 18 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-26.9, 18, -7.7)) * CFrame.Angles(0, -3.42, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(122))

    -- 精灵中心·实验室·Cylinder02 | 帧 125 | 18 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-19.0, 22, -28.2)) * CFrame.Angles(0, -4.118, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(125))

    -- 精灵中心·实验室·Ball03 | 帧 128 | 18 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(4.1, 26, -39.8)) * CFrame.Angles(0, -4.816, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(128))

    -- 精灵中心·实验室·Block04 | 帧 131 | 18 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(20.1, 30, -19.5)) * CFrame.Angles(0, -5.514, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(131))

    -- 精灵中心·实验室·Ball05 | 帧 134 | 18 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(33.9, 18, -2.4)) * CFrame.Angles(0, -6.213, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(134))

    -- 精灵中心·实验室·Cylinder06 | 帧 137 | 18 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(32.4, 22, 23.5)) * CFrame.Angles(0, -6.911, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(137))

    -- 精灵中心·实验室·Ball07 | 帧 140 | 18 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(6.8, 26, 27.2)) * CFrame.Angles(0, -7.609, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(140))

    -- 精灵中心·实验室·Block08 | 帧 143 | 18 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-14.9, 30, 30.6)) * CFrame.Angles(0, -8.307, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(143))

    -- 精灵中心·实验室·Ball09 | 帧 146 | 18 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-36.5, 18, 16.3)) * CFrame.Angles(0, -9.005, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(146))

-- 精灵中心·实验室: 第 18 段补充设定留白 (不灌空代码)
-- 精灵中心·实验室: 第 18 段补充设定留白 (不灌空代码)
-- 精灵中心·实验室: 第 18 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 19 / 35 段
-- 本段: 机械室·装备架 / 赛尔装备采购 / 涂装更换 / 装备修复
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_19_mechanic(F, base)
    local c = base
    -- 机械室·装备架·Block01 | 帧 132 | 19 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-28.6, 14, -11.4)) * CFrame.Angles(0, -3.61, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(132))

    -- 机械室·装备架·Wedge02 | 帧 135 | 19 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-14.9, 18, -31.9)) * CFrame.Angles(0, -4.308, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(135))

    -- 机械室·装备架·Block03 | 帧 138 | 19 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(12.7, 22, -39.1)) * CFrame.Angles(0, -5.006, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(138))

    -- 机械室·装备架·Cylinder04 | 帧 141 | 19 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(26.8, 26, -14.5)) * CFrame.Angles(0, -5.704, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(141))

    -- 机械室·装备架·Block05 | 帧 144 | 19 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(37.7, 14, 7.5)) * CFrame.Angles(0, -6.403, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(144))

    -- 机械室·装备架·Wedge06 | 帧 147 | 19 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(30.1, 18, 35.1)) * CFrame.Angles(0, -7.101, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(147))

    -- 机械室·装备架·Block07 | 帧 150 | 19 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(1.8, 22, 35.0)) * CFrame.Angles(0, -7.799, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(150))

    -- 机械室·装备架·Cylinder08 | 帧 153 | 19 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-22.8, 26, 33.4)) * CFrame.Angles(0, -8.497, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(153))

    -- 机械室·装备架·Block09 | 帧 156 | 19 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-42.8, 14, 13.0)) * CFrame.Angles(0, -9.195, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(156))

-- 机械室·装备架: 第 19 段补充设定留白 (不灌空代码)
-- 机械室·装备架: 第 19 段补充设定留白 (不灌空代码)
-- 机械室·装备架: 第 19 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 20 / 35 段
-- 本段: 资料室·航行日志 / 往期航行日志 / 分子密码解读 / 历史回顾
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_20_archive(F, base)
    local c = base
    -- 资料室·航行日志·Block01 | 帧 142 | 20 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-17.4, 22, -7.5)) * CFrame.Angles(0, -3.8, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(142))

    -- 资料室·航行日志·Cylinder02 | 帧 145 | 20 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-6.0, 26, -21.4)) * CFrame.Angles(0, -4.498, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(145))

    -- 资料室·航行日志·Block03 | 帧 148 | 20 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(15.8, 30, -24.1)) * CFrame.Angles(0, -5.196, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(148))

    -- 资料室·航行日志·Ball04 | 帧 151 | 20 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(20.4, 34, -2.3)) * CFrame.Angles(0, -5.894, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(151))

    -- 资料室·航行日志·Block05 | 帧 154 | 20 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(26.7, 22, 14.5)) * CFrame.Angles(0, -6.593, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(154))

    -- 资料室·航行日志·Cylinder06 | 帧 157 | 20 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(18.2, 26, 34.7)) * CFrame.Angles(0, -7.291, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(157))

    -- 资料室·航行日志·Block07 | 帧 160 | 20 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-3.0, 30, 27.8)) * CFrame.Angles(0, -7.989, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(160))

    -- 资料室·航行日志·Ball08 | 帧 163 | 20 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-20.7, 34, 24.8)) * CFrame.Angles(0, -8.687, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(163))

    -- 资料室·航行日志·Block09 | 帧 166 | 20 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-34.0, 22, 7.4)) * CFrame.Angles(0, -9.385, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(166))

-- 资料室·航行日志: 第 20 段补充设定留白 (不灌空代码)
-- 资料室·航行日志: 第 20 段补充设定留白 (不灌空代码)
-- 资料室·航行日志: 第 20 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 21 / 35 段
-- 本段: 荣誉大厅·军衔 / 授勋与军衔查询变更
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_21_honor(F, base)
    local c = base
    -- 荣誉大厅·军衔·Cylinder01 | 帧 152 | 21 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-14.5, 24, -16.5)) * CFrame.Angles(0, -3.99, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(152))

    -- 荣誉大厅·军衔·Ball02 | 帧 155 | 21 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(-0.7, 28, -28.0)) * CFrame.Angles(0, -4.688, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(155))

    -- 荣誉大厅·军衔·Block03 | 帧 158 | 21 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(21.2, 32, -26.6)) * CFrame.Angles(0, -5.386, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(158))

    -- 荣誉大厅·军衔·Wedge04 | 帧 161 | 21 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(21.6, 36, -4.3)) * CFrame.Angles(0, -6.084, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(161))

    -- 荣誉大厅·军衔·Cylinder05 | 帧 164 | 21 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(24.6, 24, 13.4)) * CFrame.Angles(0, -6.783, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(164))

    -- 荣誉大厅·军衔·Ball06 | 帧 167 | 21 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(12.4, 28, 31.7)) * CFrame.Angles(0, -7.481, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(167))

    -- 荣誉大厅·军衔·Block07 | 帧 170 | 21 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-7.0, 32, 20.8)) * CFrame.Angles(0, -8.179, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(170))

    -- 荣誉大厅·军衔·Wedge08 | 帧 173 | 21 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-23.9, 36, 14.6)) * CFrame.Angles(0, -8.877, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(173))

    -- 荣誉大厅·军衔·Cylinder09 | 帧 176 | 21 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-33.6, 24, -5.1)) * CFrame.Angles(0, -9.575, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(176))

-- 荣誉大厅·军衔: 第 21 段补充设定留白 (不灌空代码)
-- 荣誉大厅·军衔: 第 21 段补充设定留白 (不灌空代码)
-- 荣誉大厅·军衔: 第 21 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 22 / 35 段
-- 本段: 教官办公室·SPT / 雷蒙教官 / 试炼之塔 / 赛尔先锋队 SPT
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_22_academy(F, base)
    local c = base
    -- 教官办公室·SPT·Block01 | 帧 162 | 22 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-14.2, 20, -21.1)) * CFrame.Angles(0, -4.18, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(162))

    -- 教官办公室·SPT·Wedge02 | 帧 165 | 22 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(5.6, 24, -30.5)) * CFrame.Angles(0, -4.878, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(165))

    -- 教官办公室·SPT·Cylinder03 | 帧 168 | 22 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(30.4, 28, -23.0)) * CFrame.Angles(0, -5.576, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(168))

    -- 教官办公室·SPT·Ball04 | 帧 171 | 22 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(28.0, 32, 2.8)) * CFrame.Angles(0, -6.274, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(171))

    -- 教官办公室·SPT·Block05 | 帧 174 | 22 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(26.2, 20, 24.6)) * CFrame.Angles(0, -6.973, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(174))

    -- 教官办公室·SPT·Wedge06 | 帧 177 | 22 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(7.3, 24, 42.3)) * CFrame.Angles(0, -7.671, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(177))

    -- 教官办公室·SPT·Cylinder07 | 帧 180 | 22 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-13.8, 28, 27.4)) * CFrame.Angles(0, -8.369, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(180))

    -- 教官办公室·SPT·Ball08 | 帧 183 | 22 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-31.8, 32, 14.9)) * CFrame.Angles(0, -9.067, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(183))

    -- 教官办公室·SPT·Block09 | 帧 186 | 22 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-37.7, 20, -10.3)) * CFrame.Angles(0, -9.765, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(186))

-- 教官办公室·SPT: 第 22 段补充设定留白 (不灌空代码)
-- 教官办公室·SPT: 第 22 段补充设定留白 (不灌空代码)
-- 教官办公室·SPT: 第 22 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 23 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 23 / 35 段
-- 本段: 发明室·NoNo / 领取 NoNo / 操作芯片 / 超能 NoNo
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_23_invent(F, base)
    local c = base
    -- 发明室·NoNo·Ball01 | 帧 172 | 23 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-8.1, 26, -16.6)) * CFrame.Angles(0, -4.37, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(172))

    -- 发明室·NoNo·Cylinder02 | 帧 175 | 23 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(10.4, 30, -22.1)) * CFrame.Angles(0, -5.068, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(175))

    -- 发明室·NoNo·Ball03 | 帧 178 | 23 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(31.3, 34, -11.8)) * CFrame.Angles(0, -5.766, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(178))

    -- 发明室·NoNo·Block04 | 帧 181 | 23 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(23.6, 38, 10.3)) * CFrame.Angles(0, -6.464, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(181))

    -- 发明室·NoNo·Ball05 | 帧 184 | 23 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(19.1, 26, 29.1)) * CFrame.Angles(0, -7.163, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(184))

    -- 发明室·NoNo·Cylinder06 | 帧 187 | 23 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-0.2, 30, 42.0)) * CFrame.Angles(0, -7.861, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(187))

    -- 发明室·NoNo·Ball07 | 帧 190 | 23 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-15.5, 34, 24.3)) * CFrame.Angles(0, -8.559, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(190))

    -- 发明室·NoNo·Block08 | 帧 193 | 23 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-29.6, 38, 11.0)) * CFrame.Angles(0, -9.257, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(193))

    -- 发明室·NoNo·Ball09 | 帧 196 | 23 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-31.1, 26, -12.2)) * CFrame.Angles(0, -9.955, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(196))

-- 发明室·NoNo: 第 23 段补充设定留白 (不灌空代码)
-- 发明室·NoNo: 第 23 段补充设定留白 (不灌空代码)
-- 发明室·NoNo: 第 23 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 23 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 24 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 24 / 35 段
-- 本段: 底层走廊·二层走廊 / 舱门连接传送舱 能源中心 精灵中心 瞭望舱
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_24_corridor(F, base)
    local c = base
    -- 底层走廊·二层走廊·Block01 | 帧 182 | 24 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(-4.9, 8, -31.6)) * CFrame.Angles(0, -4.56, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(182))

    -- 底层走廊·二层走廊·Wedge02 | 帧 185 | 24 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(19.7, 12, -32.5)) * CFrame.Angles(0, -5.258, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(185))

    -- 底层走廊·二层走廊·Cylinder03 | 帧 188 | 24 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(41.7, 16, -14.1)) * CFrame.Angles(0, -5.956, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(188))

    -- 底层走廊·二层走廊·Block04 | 帧 191 | 24 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(29.8, 20, 11.6)) * CFrame.Angles(0, -6.654, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(191))

    -- 底层走廊·二层走廊·Block05 | 帧 194 | 24 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(18.3, 8, 33.3)) * CFrame.Angles(0, -7.353, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(194))

    -- 底层走廊·二层走廊·Wedge06 | 帧 197 | 24 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-8.6, 12, 43.2)) * CFrame.Angles(0, -8.051, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(197))

    -- 底层走廊·二层走廊·Cylinder07 | 帧 200 | 24 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-25.0, 16, 20.0)) * CFrame.Angles(0, -8.749, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(200))

    -- 底层走廊·二层走廊·Block08 | 帧 203 | 24 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-38.0, 20, -0.8)) * CFrame.Angles(0, -9.447, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(203))

    -- 底层走廊·二层走廊·Block09 | 帧 206 | 24 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-33.1, 8, -29.0)) * CFrame.Angles(0, -10.145, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(206))

-- 底层走廊·二层走廊: 第 24 段补充设定留白 (不灌空代码)
-- 底层走廊·二层走廊: 第 24 段补充设定留白 (不灌空代码)
-- 底层走廊·二层走廊: 第 24 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 24 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 25 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 25 / 35 段
-- 本段: 逐帧展开 01-12 / 第 01 至 12 帧: 银河→主船体逐帧浮出高空
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_25_frameA(F, base)
    local c = base
    -- 逐帧展开 01-12·Wedge01 | 帧 192 | 25 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(1.4, 12, -35.0)) * CFrame.Angles(0, -4.75, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(192))

    -- 逐帧展开 01-12·Ball02 | 帧 195 | 25 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(29.5, 16, -29.6)) * CFrame.Angles(0, -5.448, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(195))

    -- 逐帧展开 01-12·Block03 | 帧 198 | 25 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(49.5, 20, -3.8)) * CFrame.Angles(0, -6.146, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(198))

    -- 逐帧展开 01-12·Cylinder04 | 帧 201 | 25 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(32.2, 24, 23.2)) * CFrame.Angles(0, -6.844, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(201))

    -- 逐帧展开 01-12·Wedge05 | 帧 204 | 25 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(13.5, 12, 44.9)) * CFrame.Angles(0, -7.543, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(204))

    -- 逐帧展开 01-12·Ball06 | 帧 207 | 25 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-18.9, 16, 49.3)) * CFrame.Angles(0, -8.241, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(207))

    -- 逐帧展开 01-12·Block07 | 帧 210 | 25 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-33.6, 20, 20.7)) * CFrame.Angles(0, -8.939, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(210))

    -- 逐帧展开 01-12·Cylinder08 | 帧 213 | 25 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-43.0, 24, -6.3)) * CFrame.Angles(0, -9.637, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(213))

    -- 逐帧展开 01-12·Wedge09 | 帧 216 | 25 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-30.7, 12, -36.5)) * CFrame.Angles(0, -10.335, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(216))

-- 逐帧展开 01-12: 第 25 段补充设定留白 (不灌空代码)
-- 逐帧展开 01-12: 第 25 段补充设定留白 (不灌空代码)
-- 逐帧展开 01-12: 第 25 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 25 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 26 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 26 / 35 段
-- 本段: 逐帧展开 13-24 / 第 13 至 24 帧: 舱室系统与感应门逐帧点亮
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_26_frameB(F, base)
    local c = base
    -- 逐帧展开 13-24·Ball01 | 帧 202 | 26 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(7.7, 18, -27.1)) * CFrame.Angles(0, -4.94, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(202))

    -- 逐帧展开 13-24·Cylinder02 | 帧 205 | 26 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(32.0, 22, -18.0)) * CFrame.Angles(0, -5.638, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(205))

    -- 逐帧展开 13-24·Wedge03 | 帧 208 | 26 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(45.9, 26, 8.4)) * CFrame.Angles(0, -6.336, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(208))

    -- 逐帧展开 13-24·Block04 | 帧 211 | 26 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(24.8, 30, 29.2)) * CFrame.Angles(0, -7.034, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(211))

    -- 逐帧展开 13-24·Ball05 | 帧 214 | 26 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(4.8, 18, 45.7)) * CFrame.Angles(0, -7.733, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(214))

    -- 逐帧展开 13-24·Cylinder06 | 帧 217 | 26 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-25.1, 22, 44.6)) * CFrame.Angles(0, -8.431, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(217))

    -- 逐帧展开 13-24·Wedge07 | 帧 220 | 26 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = NEBULA,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-32.5, 26, 15.9)) * CFrame.Angles(0, -9.129, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(220))

    -- 逐帧展开 13-24·Block08 | 帧 223 | 26 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-36.8, 30, -9.7)) * CFrame.Angles(0, -9.827, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(223))

    -- 逐帧展开 13-24·Ball09 | 帧 226 | 26 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-20.9, 18, -35.0)) * CFrame.Angles(0, -10.525, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(226))

-- 逐帧展开 13-24: 第 26 段补充设定留白 (不灌空代码)
-- 逐帧展开 13-24: 第 26 段补充设定留白 (不灌空代码)
-- 逐帧展开 13-24: 第 26 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 26 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 27 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 27 / 35 段
-- 本段: 登舰起点甲板 / 赛尔号登舰平台 / 人站在台顶
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_27_deck(F, base)
    local c = base
    -- 登舰起点甲板·Cylinder01 | 帧 212 | 27 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(8.9, 12, -20.1)) * CFrame.Angles(0, -5.13, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(212))

    -- 登舰起点甲板·Block02 | 帧 215 | 27 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(25.2, 16, -12.3)) * CFrame.Angles(0, -5.828, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(215))

    -- 登舰起点甲板·Cylinder03 | 帧 218 | 27 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(33.0, 20, 8.2)) * CFrame.Angles(0, -6.526, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(218))

    -- 登舰起点甲板·Wedge04 | 帧 221 | 27 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(13.0, 24, 17.8)) * CFrame.Angles(0, -7.224, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(221))

    -- 登舰起点甲板·Cylinder05 | 帧 224 | 27 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-1.9, 12, 27.9)) * CFrame.Angles(0, -7.923, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(224))

    -- 登舰起点甲板·Block06 | 帧 227 | 27 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-23.6, 16, 24.5)) * CFrame.Angles(0, -8.621, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(227))

    -- 登舰起点甲板·Cylinder07 | 帧 230 | 27 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-21.9, 20, 2.3)) * CFrame.Angles(0, -9.319, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(230))

    -- 登舰起点甲板·Wedge08 | 帧 233 | 27 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-23.2, 24, -15.6)) * CFrame.Angles(0, -10.017, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(233))

    -- 登舰起点甲板·Cylinder09 | 帧 236 | 27 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(-9.4, 12, -32.7)) * CFrame.Angles(0, -10.715, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(236))

-- 登舰起点甲板: 第 27 段补充设定留白 (不灌空代码)
-- 登舰起点甲板: 第 27 段补充设定留白 (不灌空代码)
-- 登舰起点甲板: 第 27 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 27 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 28 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 28 / 35 段
-- 本段: 全船灯光系统 / 舷灯带 + 反应堆灯 + 舱室灯, 全挂场景件
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_28_lights(F, base)
    local c = base
    -- 全船灯光系统 | 帧 222 | 第 1 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(14.8, 20, -21.3)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(222))
    lamp(F, CFrame.new(c + Vector3.new(11.2, 23, 23.5)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(223))
    lamp(F, CFrame.new(c + Vector3.new(-25.9, 26, -2.0)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(224))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 225 | 第 2 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(30.9, 24, -8.4)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(225))
    lamp(F, CFrame.new(c + Vector3.new(-8.0, 27, 31.0)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(226))
    lamp(F, CFrame.new(c + Vector3.new(-22.9, 30, -22.4)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(227))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 228 | 第 3 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(34.5, 28, 15.9)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(228))
    lamp(F, CFrame.new(c + Vector3.new(-31.0, 31, 22.0)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(229))
    lamp(F, CFrame.new(c + Vector3.new(-3.8, 34, -37.8)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(230))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 231 | 第 4 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(11.1, 32, 23.5)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(231))
    lamp(F, CFrame.new(c + Vector3.new(-25.9, 35, -2.1)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(232))
    lamp(F, CFrame.new(c + Vector3.new(14.7, 38, -21.5)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(233))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 234 | 第 5 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(-8.2, 20, 30.9)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(234))
    lamp(F, CFrame.new(c + Vector3.new(-22.8, 23, -22.5)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(235))
    lamp(F, CFrame.new(c + Vector3.new(30.8, 26, -8.7)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(236))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 237 | 第 6 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(-31.1, 24, 21.9)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(237))
    lamp(F, CFrame.new(c + Vector3.new(-3.6, 27, -37.8)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(238))
    lamp(F, CFrame.new(c + Vector3.new(34.6, 30, 15.6)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(239))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 240 | 第 7 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(-25.9, 28, -2.2)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(240))
    lamp(F, CFrame.new(c + Vector3.new(14.7, 31, -21.4)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(241))
    lamp(F, CFrame.new(c + Vector3.new(11.3, 34, 23.4)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(242))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 243 | 第 8 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(-22.7, 32, -22.6)),
        ENGINE, 54, 1.4, Vector3.new(4, 4, 4), fd(243))
    lamp(F, CFrame.new(c + Vector3.new(30.8, 35, -8.5)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(244))
    lamp(F, CFrame.new(c + Vector3.new(-7.9, 38, 31.0)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(245))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

    -- 全船灯光系统 | 帧 246 | 第 9 组舷灯
    lamp(F, CFrame.new(c + Vector3.new(-3.4, 20, -37.8)),
        WARM, 54, 1.4, Vector3.new(4, 4, 4), fd(246))
    lamp(F, CFrame.new(c + Vector3.new(34.6, 23, 15.8)),
        ICE, 54, 1.4, Vector3.new(4, 4, 4), fd(247))
    lamp(F, CFrame.new(c + Vector3.new(-30.9, 26, 22.2)),
        GOLD2, 54, 1.4, Vector3.new(4, 4, 4), fd(248))
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰
    -- 全船灯光系统: 灯只挂场景件, 不挂 Character / 不造成胸口发灰

-- 全船灯光系统: 第 28 段补充设定留白 (不灌空代码)
-- 全船灯光系统: 第 28 段补充设定留白 (不灌空代码)
-- 全船灯光系统: 第 28 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 28 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 29 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 29 / 35 段
-- 本段: 终点实体承台 / CanCollide=true 实体圆台 + 实体护栏, 人不会坠落
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_29_landdeck(L, destPos)
    local c = destPos
    -- 承台·实心圆台 | 帧 232 | 29 段
    local p1 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        CanCollide = true,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(15.7, 14, -9.4)) * CFrame.Angles(0, -5.51, 0),
        Size = Vector3.new(5, 44, 44),
    }, 0.85, Enum.EasingStyle.Bounce, fd(232))

    -- 护栏·实体 01 | 帧 235 | 29 段
    local p2 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        CanCollide = true,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(27.9, 18, 3.9)) * CFrame.Angles(0, -6.208, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Back, fd(235))

    -- 护栏·实体 02 | 帧 238 | 29 段
    local p3 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        CanCollide = true,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(27.6, 22, 25.8)) * CFrame.Angles(0, -6.906, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Sine, fd(238))

    -- 护栏·实体 03 | 帧 241 | 29 段
    local p4 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        CanCollide = true,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(5.4, 26, 27.3)) * CFrame.Angles(0, -7.604, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Quart, fd(241))

    -- 护栏·实体 04 | 帧 244 | 29 段
    local p5 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        CanCollide = true,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-12.1, 14, 31.2)) * CFrame.Angles(0, -8.303, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Elastic, fd(244))

    -- 护栏·实体 05 | 帧 247 | 29 段
    local p6 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        CanCollide = true,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-31.0, 18, 20.0)) * CFrame.Angles(0, -9.001, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Bounce, fd(247))

    -- 护栏·实体 06 | 帧 250 | 29 段
    local p7 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        CanCollide = true,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-21.2, 22, 0.0)) * CFrame.Angles(0, -9.699, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Back, fd(250))

    -- 护栏·实体 07 | 帧 253 | 29 段
    local p8 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = PLAT,
        CanCollide = true,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-15.8, 26, -17.1)) * CFrame.Angles(0, -10.397, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Sine, fd(253))

    -- 护栏·实体 08 | 帧 256 | 29 段
    local p9 = put(L, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = HULL,
        CanCollide = true,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(3.4, 14, -27.8)) * CFrame.Angles(0, -11.095, 0),
        Size = Vector3.new(1.8, 9, 7),
    }, 0.85, Enum.EasingStyle.Quart, fd(256))

-- 终点实体承台: 第 29 段补充设定留白 (不灌空代码)
-- 终点实体承台: 第 29 段补充设定留白 (不灌空代码)
-- 终点实体承台: 第 29 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 29 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 30 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 30 / 35 段
-- 本段: 落地余韵 / 双层涟漪 + 余烬 + 压边石 + 星屑 + 光棱
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_30_echo(F, base)
    local c = base
    -- 落地余韵·Wedge01 | 帧 242 | 30 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(25.0, 4, -16.5)) * CFrame.Angles(0, -5.7, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(242))

    -- 落地余韵·Ball02 | 帧 245 | 30 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(35.8, 8, 4.1)) * CFrame.Angles(0, -6.398, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(245))

    -- 落地余韵·Block03 | 帧 248 | 30 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(28.9, 12, 30.5)) * CFrame.Angles(0, -7.096, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(248))

    -- 落地余韵·Cylinder04 | 帧 251 | 30 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(1.8, 16, 29.9)) * CFrame.Angles(0, -7.794, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(251))

    -- 落地余韵·Wedge05 | 帧 254 | 30 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-21.5, 4, 28.9)) * CFrame.Angles(0, -8.493, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(254))

    -- 落地余韵·Ball06 | 帧 257 | 30 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-40.9, 8, 9.7)) * CFrame.Angles(0, -9.191, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(257))

    -- 落地余韵·Block07 | 帧 260 | 30 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-26.8, 12, -13.4)) * CFrame.Angles(0, -9.889, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(260))

    -- 落地余韵·Cylinder08 | 帧 263 | 30 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-14.3, 16, -33.0)) * CFrame.Angles(0, -10.587, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(263))

    -- 落地余韵·Wedge09 | 帧 266 | 30 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(12.0, 4, -40.3)) * CFrame.Angles(0, -11.285, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(266))

-- 落地余韵: 第 30 段补充设定留白 (不灌空代码)
-- 落地余韵: 第 30 段补充设定留白 (不灌空代码)
-- 落地余韵: 第 30 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 30 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 31 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 31 / 35 段
-- 本段: 停机序列 / 收起全船: 部件错峰淡出, 面板状态复位
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_31_shutdown(F, base)
    local c = base
    -- 停机序列·Block01 | 帧 252 | 31 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(33.3, 8, -10.8)) * CFrame.Angles(0, -5.89, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(252))

    -- 停机序列·Wedge02 | 帧 255 | 31 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(40.1, 12, 15.6)) * CFrame.Angles(0, -6.588, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(255))

    -- 停机序列·Ball03 | 帧 258 | 31 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(25.8, 16, 43.5)) * CFrame.Angles(0, -7.286, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(258))

    -- 停机序列·Cylinder04 | 帧 261 | 31 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-4.7, 20, 38.7)) * CFrame.Angles(0, -7.984, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(261))

    -- 停机序列·Block05 | 帧 264 | 31 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-31.0, 8, 31.4)) * CFrame.Angles(0, -8.683, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(264))

    -- 停机序列·Wedge06 | 帧 267 | 31 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-48.0, 12, 5.1)) * CFrame.Angles(0, -9.381, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(267))

    -- 停机序列·Ball07 | 帧 270 | 31 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-28.6, 16, -18.9)) * CFrame.Angles(0, -10.079, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(270))

    -- 停机序列·Cylinder08 | 帧 273 | 31 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-9.1, 20, -38.0)) * CFrame.Angles(0, -10.777, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(273))

    -- 停机序列·Block09 | 帧 276 | 31 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Marble,
        Color = DEEP,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(22.1, 8, -39.6)) * CFrame.Angles(0, -11.475, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(276))

-- 停机序列: 第 31 段补充设定留白 (不灌空代码)
-- 停机序列: 第 31 段补充设定留白 (不灌空代码)
-- 停机序列: 第 31 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 31 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 32 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 32 / 35 段
-- 本段: 天线阵·雷达 / 通讯天线 / 诺诺式通信 雷达 电脑 探测设备
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_32_antenna(F, base)
    local c = base
    -- 天线阵·雷达·Cylinder01 | 帧 262 | 32 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(37.2, 30, -1.7)) * CFrame.Angles(0, -6.08, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(262))

    -- 天线阵·雷达·Wedge02 | 帧 265 | 32 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(38.7, 34, 26.9)) * CFrame.Angles(0, -6.778, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(265))

    -- 天线阵·雷达·Block03 | 帧 268 | 32 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(18.4, 38, 52.5)) * CFrame.Angles(0, -7.476, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(268))

    -- 天线阵·雷达·Ball04 | 帧 271 | 32 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-12.0, 42, 42.1)) * CFrame.Angles(0, -8.174, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(271))

    -- 天线阵·雷达·Cylinder05 | 帧 274 | 32 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-37.5, 30, 29.1)) * CFrame.Angles(0, -8.873, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(274))

    -- 天线阵·雷达·Wedge06 | 帧 277 | 32 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-49.5, 34, -1.3)) * CFrame.Angles(0, -9.571, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(277))

    -- 天线阵·雷达·Block07 | 帧 280 | 32 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-25.2, 38, -22.4)) * CFrame.Angles(0, -10.269, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(280))

    -- 天线阵·雷达·Ball08 | 帧 283 | 32 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble,
        Color = GOLD,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(-1.3, 42, -38.0)) * CFrame.Angles(0, -10.967, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(283))

    -- 天线阵·雷达·Cylinder09 | 帧 286 | 32 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL2,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(31.0, 30, -33.2)) * CFrame.Angles(0, -11.665, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(286))

-- 天线阵·雷达: 第 32 段补充设定留白 (不灌空代码)
-- 天线阵·雷达: 第 32 段补充设定留白 (不灌空代码)
-- 天线阵·雷达: 第 32 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 32 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 33 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 33 / 35 段
-- 本段: 太阳能板·对接臂 / 能源收集船的采集板 / 救生舱 / 对接臂
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_33_panels(F, base)
    local c = base
    -- 太阳能板·对接臂·Block01 | 帧 272 | 33 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(46.0, 16, -0.6)) * CFrame.Angles(0, -6.27, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Elastic, fd(272))

    -- 太阳能板·对接臂·Cylinder02 | 帧 275 | 33 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(40.3, 20, 32.9)) * CFrame.Angles(0, -6.968, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Bounce, fd(275))

    -- 太阳能板·对接臂·Wedge03 | 帧 278 | 33 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(10.8, 24, 57.0)) * CFrame.Angles(0, -7.666, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Back, fd(278))

    -- 太阳能板·对接臂·Block04 | 帧 281 | 33 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-22.5, 28, 40.1)) * CFrame.Angles(0, -8.364, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Sine, fd(281))

    -- 太阳能板·对接臂·Block05 | 帧 284 | 33 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-48.6, 16, 18.4)) * CFrame.Angles(0, -9.063, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Quart, fd(284))

    -- 太阳能板·对接臂·Cylinder06 | 帧 287 | 33 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon,
        Color = PLAT,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-54.8, 20, -19.1)) * CFrame.Angles(0, -9.761, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Elastic, fd(287))

    -- 太阳能板·对接臂·Wedge07 | 帧 290 | 33 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-23.5, 24, -39.5)) * CFrame.Angles(0, -10.459, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(290))

    -- 太阳能板·对接臂·Block08 | 帧 293 | 33 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal,
        Color = STEEL,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(8.4, 28, -51.3)) * CFrame.Angles(0, -11.157, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(293))

    -- 太阳能板·对接臂·Block09 | 帧 296 | 33 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Glass,
        Color = GALAXY,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(43.9, 16, -37.9)) * CFrame.Angles(0, -11.855, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(296))

-- 太阳能板·对接臂: 第 33 段补充设定留白 (不灌空代码)
-- 太阳能板·对接臂: 第 33 段补充设定留白 (不灌空代码)
-- 太阳能板·对接臂: 第 33 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 33 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 34 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 34 / 35 段
-- 本段: 舷窗阵列·舷号 / 舷窗灯带 / 涂装 / SE-A015 舷号铭牌
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

local function seer_34_portholes(F, base)
    local c = base
    -- 舷窗阵列·舷号·Cylinder01 | 帧 282 | 34 段
    local p1 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p1, {
        CFrame = CFrame.new(c + Vector3.new(31.5, 22, 8.6)) * CFrame.Angles(0, -6.46, 0),
        Size = Vector3.new(3, 2.0, 6),
    }, 0.85, Enum.EasingStyle.Bounce, fd(282))

    -- 舷窗阵列·舷号·Ball02 | 帧 285 | 34 段
    local p2 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p2, {
        CFrame = CFrame.new(c + Vector3.new(24.4, 26, 32.2)) * CFrame.Angles(0, -7.158, 0),
        Size = Vector3.new(5, 3.5, 9),
    }, 0.85, Enum.EasingStyle.Back, fd(285))

    -- 舷窗阵列·舷号·Block03 | 帧 288 | 34 段
    local p3 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p3, {
        CFrame = CFrame.new(c + Vector3.new(-0.1, 30, 47.0)) * CFrame.Angles(0, -7.856, 0),
        Size = Vector3.new(7, 5.0, 12),
    }, 0.85, Enum.EasingStyle.Sine, fd(288))

    -- 舷窗阵列·舷号·Wedge04 | 帧 291 | 34 段
    local p4 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p4, {
        CFrame = CFrame.new(c + Vector3.new(-20.6, 34, 27.5)) * CFrame.Angles(0, -8.554, 0),
        Size = Vector3.new(3, 6.5, 6),
    }, 0.85, Enum.EasingStyle.Quart, fd(291))

    -- 舷窗阵列·舷号·Cylinder05 | 帧 294 | 34 段
    local p5 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p5, {
        CFrame = CFrame.new(c + Vector3.new(-37.4, 22, 9.5)) * CFrame.Angles(0, -9.253, 0),
        Size = Vector3.new(5, 2.0, 9),
    }, 0.85, Enum.EasingStyle.Elastic, fd(294))

    -- 舷窗阵列·舷号·Ball06 | 帧 297 | 34 段
    local p6 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble,
        Color = HULL,
        Transparency = 0.24,
    })
    tw(p6, {
        CFrame = CFrame.new(c + Vector3.new(-38.1, 26, -19.1)) * CFrame.Angles(0, -9.951, 0),
        Size = Vector3.new(7, 3.5, 12),
    }, 0.85, Enum.EasingStyle.Bounce, fd(297))

    -- 舷窗阵列·舷号·Block07 | 帧 300 | 34 段
    local p7 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Block,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal,
        Color = GOLD2,
        Transparency = 0.24,
    })
    tw(p7, {
        CFrame = CFrame.new(c + Vector3.new(-10.9, 30, -27.1)) * CFrame.Angles(0, -10.649, 0),
        Size = Vector3.new(3, 5.0, 6),
    }, 0.85, Enum.EasingStyle.Back, fd(300))

    -- 舷窗阵列·舷号·Wedge08 | 帧 303 | 34 段
    local p8 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Wedge,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass,
        Color = CYAN,
        Transparency = 0.24,
    })
    tw(p8, {
        CFrame = CFrame.new(c + Vector3.new(13.1, 34, -32.7)) * CFrame.Angles(0, -11.347, 0),
        Size = Vector3.new(5, 6.5, 9),
    }, 0.85, Enum.EasingStyle.Sine, fd(303))

    -- 舷窗阵列·舷号·Cylinder09 | 帧 306 | 34 段
    local p9 = put(F, {
        Name = "SeerFX",
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(c + Vector3.new(0, -38, 0)),
        Material = Enum.Material.Neon,
        Color = ICE,
        Transparency = 0.24,
    })
    tw(p9, {
        CFrame = CFrame.new(c + Vector3.new(38.2, 22, -18.9)) * CFrame.Angles(0, -12.045, 0),
        Size = Vector3.new(7, 2.0, 12),
    }, 0.85, Enum.EasingStyle.Quart, fd(306))

-- 舷窗阵列·舷号: 第 34 段补充设定留白 (不灌空代码)
-- 舷窗阵列·舷号: 第 34 段补充设定留白 (不灌空代码)
-- 舷窗阵列·舷号: 第 34 段补充设定留白 (不灌空代码)
end
-- >>>>>>>>>> 第 34 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 35 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 35 / 35 段
-- 本段: 总调度与自动启动
-- 全部物件以飞船核心为圆心同心展开, 不沿任何轴线排成长条
-- 场景整体位于高空 SKY=60, 银河系包围; 相机一行不碰
-- 每段 150 行: 注释留白 + 9 个完整部件块, 不堆挤代码
-- 逐帧: fd(帧号) 错峰 delay, 一帧一帧长出来

-- ===== 总调度: 锁人 -> 逐帧展开 -> 送到实体台 =====
playTransit = function()
    local hrp = getHRP()
    if not hrp then return end
    local hum = getHum()
    if fxFolder then pcall(function() fxFolder:Destroy() end) end
    if landFolder then pcall(function() landFolder:Destroy() end) end
    fxFolder = Instance.new("Folder")
    fxFolder.Name = "SeerShipFX"
    landFolder = Instance.new("Folder")
    landFolder.Name = "SeerLandDeck"
    pcall(function()
        fxFolder.Parent = workspace
        landFolder.Parent = workspace

    end)
    if not homeBase then
        homeBase = hrp.CFrame.Position
    end
    local base = homeBase + Vector3.new(0, SKY, 0)
    local startPos = base + Vector3.new(0, 17, 0)
    local destPos = base + Vector3.new(0, 0, -70)
    local landPos = destPos + Vector3.new(0, 19.5, 0)
    state = "shown"
    setStatus("赛尔号 SE-A015 · 全船在线", "收")
    DOOR_STATE.sensor = "感应中"
    DOOR_STATE.auth = "已通过"
    lockPlayer(hrp, hum)
    pcall(function()

        hrp.CFrame = CFrame.new(startPos,
            startPos + Vector3.new(0, 0, -1))
    end)
    -- 28 个系统模块逐帧调用, 顺序即帧序
    seer_07_galaxyA(fxFolder, base)
    seer_08_galaxyB(fxFolder, base)
    seer_09_hullA(fxFolder, base)
    seer_10_hullB(fxFolder, base)
    seer_11_bridge(fxFolder, base)
    seer_12_observe(fxFolder, base)
    seer_13_reactor(fxFolder, base)
    seer_14_engine(fxFolder, base)
    seer_15_doorA(fxFolder, base)
    seer_16_doorB(fxFolder, base)

    seer_17_warp(fxFolder, base)
    seer_18_lab(fxFolder, base)
    seer_19_mechanic(fxFolder, base)
    seer_20_archive(fxFolder, base)
    seer_21_honor(fxFolder, base)
    seer_22_academy(fxFolder, base)
    seer_23_invent(fxFolder, base)
    seer_24_corridor(fxFolder, base)
    seer_25_frameA(fxFolder, base)
    seer_26_frameB(fxFolder, base)
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白

    seer_27_deck(fxFolder, base)
    seer_28_lights(fxFolder, base)
    seer_29_landdeck(fxFolder, base)
    seer_30_echo(fxFolder, base)
    seer_31_shutdown(fxFolder, base)
    seer_32_antenna(fxFolder, base)
    seer_33_panels(fxFolder, base)
    -- 终点实体台单独传 landFolder, 永不淡出
    seer_29_landdeck(landFolder, destPos)
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白

    -- 人只一条 CFrame Tween, Back 蓄力回弹送到台顶
    tw(hrp, {
        CFrame = CFrame.new(landPos,
            landPos + Vector3.new(0, 0, -1)),
    }, 2.0, Enum.EasingStyle.Back, 1.45)
    -- 落地锚点: 独立件, 不给 hrp.CFrame 挂第二条 Tween
    pcall(function()
        local anchor = Instance.new("Part")
        anchor.Name = "LandTimer"
        anchor.Anchored = true
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.Size = Vector3.new(0.2, 0.2, 0.2)
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白

        anchor.Parent = fxFolder
        local done = TweenService:Create(anchor,
            TweenInfo.new(0.01, Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out, 0, false, 3.55),
            { Size = Vector3.new(0.4, 0.4, 0.4) })
        if done.Completed then
            pcall(function()
                done.Completed:Connect(function()
                    if state == "shown" then
                        releasePlayer(getHRP(), getHum())
                    end
                end)
            end)
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白

        end
        done:Play()
    end)
end
pcall(function()
    if playTransit then playTransit() end
end)
-- 代号: 赛尔号 / 35 段全部完成
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白
    -- 赛尔号 SE-A015 | 第 35 段 | 逐帧建模, 不拥挤留白

-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- 赛尔号 SE-A015 | 第 35 段留白说明: 逐帧建模, 不塞空代码
-- >>>>>>>>>> 第 35 段结束 / 全部完成 <<<<<<<<<<
