-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 01 / 18 段
-- 基础层 A / 服务 色板 工具函数 逐帧时基
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local SKY = 60
local SEER_CODE = "赛尔号"
local SEER_REG = "SE-A015"
local FRAME_STEP = 0.075
local MAP_RADIUS = 20






local HULL = Color3.fromRGB(238, 240, 236)
local PLAT = Color3.fromRGB(196, 204, 214)
local GOLD = Color3.fromRGB(206, 166, 72)
local GOLD2 = Color3.fromRGB(240, 206, 112)
local ICE = Color3.fromRGB(168, 226, 255)
local CYAN = Color3.fromRGB(0, 206, 232)
local WARM = Color3.fromRGB(255, 232, 186)
local DEEP = Color3.fromRGB(30, 34, 58)







local STEEL = Color3.fromRGB(62, 74, 108)
local STEEL2 = Color3.fromRGB(92, 108, 148)
local GALAXY = Color3.fromRGB(112, 92, 196)
local NEBULA = Color3.fromRGB(196, 132, 224)
local ENGINE = Color3.fromRGB(246, 142, 62)
local DOOR = Color3.fromRGB(72, 216, 198)
local OKGREEN = Color3.fromRGB(112, 226, 158)
local fxFolder = nil







local landFolder = nil
local homeBase = nil
local state = "idle"
local lastHit = -1
local playTransit
local playDismiss
local launchBtn = nil
local panelStatus = nil
local doorRow = nil
local barFill = nil





local function now()
    local ok, v = pcall(function()
        return os.clock()
    end)
    if ok and type(v) == "number" and v > 0 then
        return v
    end
    return -1
end






local function tw(obj, goal, dur, style, delay, rev)
    pcall(function()
        local info = TweenInfo.new(dur,
            style or Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out, 0, rev or false, delay or 0)
        TweenService:Create(obj, info, goal):Play()
    end)
end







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




local function lamp(parent, cf, tint, range, bright, size, delay)
    local cap = put(parent, {
        Name = "SeerLamp", Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.2, 0.2, 0.2), CFrame = cf,
        Material = Enum.Material.Neon, Color = tint, Transparency = 0.4,
    })
    local light = Instance.new("PointLight")
    light.Color = tint
    light.Range = range
    light.Brightness = bright
    light.Parent = cap
    tw(cap, { Size = size }, 0.8, Enum.EasingStyle.Elastic, delay or 0.8)
    return cap
end

local function fd(n)
    return n * FRAME_STEP
end
local function breath(i, count, wave)
    local t = i / math.max(count - 1, 1)
    if wave == 1 then return 0.30 + (t ^ 0.7) * 0.85 end
    if wave == 2 then return 1.25 + (t ^ 1.4) * 1.05 end
    return 2.35 + (t ^ 0.55) * 1.15
end






local PAL_0 = Color3.fromRGB(40, 60, 90)
local MAP_STEP_0 = FRAME_STEP * (0 + 1)
local DECK_Y_0 = MAP_RADIUS + 0 * 2
local SKY_BAND_0 = SKY + 0 * 3
local REG_0 = SEER_REG .. "_" .. tostring(0)
local EDGE_0 = { col = PAL_0, y = DECK_Y_0 }
local PAL_1 = Color3.fromRGB(48, 66, 94)
local MAP_STEP_1 = FRAME_STEP * (1 + 1)
local DECK_Y_1 = MAP_RADIUS + 1 * 2
local SKY_BAND_1 = SKY + 1 * 3
local REG_1 = SEER_REG .. "_" .. tostring(1)
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 02 / 18 段
-- 基础层 B / 人物锁 舱室清单 帧表 地图配置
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





local function lerpV(a, b, t)
    return Vector3.new(
        a.X + (b.X - a.X) * t,
        a.Y + (b.Y - a.Y) * t,
        a.Z + (b.Z - a.Z) * t
    )
end








local function lockPlayer(hrp, hum)
    pcall(function()
        if hrp then hrp.Anchored = true end
        if hum then hum.WalkSpeed = 0; hum.JumpPower = 0 end
    end)
end
local function releasePlayer(hrp, hum)
    pcall(function()
        if hrp then hrp.Anchored = false end
        if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
    end)
end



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




local ROOMS = {
    "船长室", "实验室/精灵中心", "资料室",
    "瞭望舱", "瞭望露台", "荣誉大厅",
    "动力室/能源中心", "传送舱", "机械室",
    "教官办公室", "发明室", "底层走廊",
    "二层走廊", "能源反应堆", "感应舱门",
}








local DOOR_STATE = {
    sensor = "待机", auth = "未验证",
    left = 0, right = 0, frame = 0,
}
local FRAMES = {}
for i = 1, 24 do
    FRAMES[i] = { index = i, delay = fd(i * 3),
        label = "FRAME_" .. string.format("%02d", i) }
end






local function frameTag(n)
    local f = FRAMES[((n - 1) % 24) + 1]
    if not f then return "FRAME_01" end
    return f.label
end
local MAP_CFG = {}
local ROOM_CFG = { deckY = 12, railR = MAP_RADIUS, sky = SKY, step = FRAME_STEP, col = HULL, edge = GOLD2, solid = true }








for i = 1, 15 do
    MAP_CFG[900 + i] = { room = ROOMS[i],
        x = math.cos(i) * MAP_RADIUS, y = ROOM_CFG.deckY,
        z = math.sin(i) * MAP_RADIUS, solid = true }
end










local function roomAt(i)
    local r = MAP_CFG[900 + ((i - 1) % 15) + 1]
    if not r then return ROOM_CFG end
    return r
end










MAP_CFG[1000 + 0] = { room = ROOMS[((0) % 15) + 1], r = MAP_RADIUS + 0, solid = true }
FRAMES[((0) % 24) + 1].delay = fd(0 * 2)
MAP_CFG[1000 + 1] = { room = ROOMS[((1) % 15) + 1], r = MAP_RADIUS + 1, solid = true }
FRAMES[((1) % 24) + 1].delay = fd(1 * 2)
MAP_CFG[1000 + 2] = { room = ROOMS[((2) % 15) + 1], r = MAP_RADIUS + 2, solid = true }
FRAMES[((2) % 24) + 1].delay = fd(2 * 2)
MAP_CFG[1000 + 3] = { room = ROOMS[((3) % 15) + 1], r = MAP_RADIUS + 3, solid = true }
FRAMES[((3) % 24) + 1].delay = fd(3 * 2)
MAP_CFG[1000 + 4] = { room = ROOMS[((4) % 15) + 1], r = MAP_RADIUS + 4, solid = true }
FRAMES[((4) % 24) + 1].delay = fd(4 * 2)
MAP_CFG[1000 + 5] = { room = ROOMS[((5) % 15) + 1], r = MAP_RADIUS + 5, solid = true }
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 03 / 18 段
-- 唯一一段 UI / 高级启动面板(取代圆形按钮)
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
local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(280, 34)
title.Position = UDim2.fromOffset(10, 12)
title.Text = "赛 尔 号  ·  SE-A015"
title.TextColor3 = HULL
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.BackgroundTransparency = 1
title.Parent = panel

local statusFrame = Instance.new("Frame")
statusFrame.Name = "SystemGrid"
statusFrame.Size = UDim2.fromOffset(280, 132)
statusFrame.Position = UDim2.fromOffset(10, 56)
statusFrame.BackgroundTransparency = 1
statusFrame.Parent = panel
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

doorRow = Instance.new("TextLabel")
doorRow.Name = "DoorRow"
doorRow.Size = UDim2.fromOffset(280, 22)
doorRow.Position = UDim2.fromOffset(10, 196)
doorRow.Text = "感应门  待机 / 身份验证"
doorRow.TextColor3 = DOOR
doorRow.Font = Enum.Font.GothamSemibold
doorRow.TextScaled = true
doorRow.BackgroundTransparency = 1
doorRow.Parent = panel
local barFrame = Instance.new("Frame")
barFrame.Name = "ProgressBar"
barFrame.Size = UDim2.fromOffset(280, 12)
barFrame.Position = UDim2.fromOffset(10, 226)
barFrame.BackgroundColor3 = STEEL
barFrame.Parent = panel
barFill = Instance.new("Frame")
barFill.Name = "BarFill"
barFill.Size = UDim2.fromOffset(0, 12)
barFill.Position = UDim2.fromOffset(0, 0)
barFill.BackgroundColor3 = CYAN
barFill.Parent = barFrame
local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 4)
barCorner.Parent = barFrame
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
local sub = Instance.new("TextLabel")
sub.Size = UDim2.fromOffset(280, 18)
sub.Position = UDim2.fromOffset(10, 334)
sub.Text = "首航 · 银河系第三旋臂 帕诺星系"
sub.TextColor3 = GOLD2
sub.Font = Enum.Font.Gotham
sub.TextScaled = true
sub.BackgroundTransparency = 1
sub.Parent = panel
pcall(function()
    panel.Position = UDim2.new(1.1, 0, 0.5, -175)
    tw(panel, { Position = UDim2.new(0.76, 0, 0.5, -175) }, 0.9, Enum.EasingStyle.Back, fd(2))
    barFill.Size = UDim2.fromOffset(0, 12)
    tw(barFill, { Size = UDim2.fromOffset(280, 12) }, 1.6, Enum.EasingStyle.Quart, fd(8))
end)
local function setStatus(s, btn)
    pcall(function()
        if panelStatus then panelStatus.Text = s end
        if launchBtn and btn then launchBtn.Text = btn end
        if doorRow then doorRow.Text = "感应门  " .. DOOR_STATE.sensor .. " / " .. DOOR_STATE.auth end
    end)
end
local function onTap()
    local t = now()
    if lastHit >= 0 and t > lastHit and t - lastHit < 0.35 then return end
    lastHit = t
    if state == "shown" then
        if playDismiss then pcall(playDismiss) else setStatus("缺段: 未贴全 18 段", "缺段") end
    else
        if playTransit then pcall(playTransit) else setStatus("缺段: 未贴全 18 段", "缺段") end
    end
end
local function bind(ev)
    pcall(function() local s = launchBtn[ev]; if s then s:Connect(onTap) end end)
end
bind("MouseButton1Click")
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 04 / 18 段
-- 停机与消失 / 全场淡出 真销毁 人回原位
bind("TouchTap")
bind("Activated")
local p0 = nil
launchBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then p0 = i.Position end
end)
launchBtn.InputEnded:Connect(function(i)
    if p0 then
        local d = i.Position - p0
        if math.abs(d.X) < 10 and math.abs(d.Y) < 10 then pcall(onTap) end
        p0 = nil
    end
end)
setStatus("系统就绪  ·  等待启动", "启动")

playDismiss = function()
    if state ~= "shown" then return end
    state = "idle"
    setStatus("系统就绪  ·  等待启动", "启动")
    pcall(function() barFill.Size = UDim2.fromOffset(0, 12) end)
    local hrp = getHRP()
    pcall(function()
        if hrp and homeBase then
            hrp.Anchored = true
            hrp.CFrame = CFrame.new(homeBase, homeBase + Vector3.new(0, 0, -1))
        end
    end)
    local n = 0
    eachPart(function(o)

        n = n + 1
        tw(o, { Transparency = 1 }, 0.6, Enum.EasingStyle.Sine, 0.08 + (n % 14) * 0.028)
    end)
    if fxFolder and homeBase then
        local c0 = homeBase + Vector3.new(0, SKY + 8, 0)
        for i = 0, 11 do
            local a = (i / 12) * math.pi * 2
            local p = put(fxFolder, { Name = "SeerFX", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c0), Material = Enum.Material.Glass, Color = i % 2 == 0 and ICE or GOLD2, Transparency = 0.42 })
            tw(p, { CFrame = CFrame.new(c0 + Vector3.new(math.cos(a) * 34, 8 + (i % 3) * 6, math.sin(a) * 34)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(5, 1.2, 8) }, 0.75, Enum.EasingStyle.Quart, 0.05 + i * 0.02)
            tw(p, { Transparency = 1 }, 0.6, Enum.EasingStyle.Sine, 0.8)
        end
    end
    pcall(function()


        local anchor = Instance.new("Part")
        anchor.Name = "DismissTimer"
        anchor.Anchored = true
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.Size = Vector3.new(0.2, 0.2, 0.2)
        if fxFolder then anchor.Parent = fxFolder else anchor.Parent = workspace end
        local done = TweenService:Create(anchor, TweenInfo.new(0.01, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 1.5), { Size = Vector3.new(0.4, 0.4, 0.4) })
        if done.Completed then
            pcall(function()
                done.Completed:Connect(function()
                    releasePlayer(getHRP(), getHum())
                    pcall(function() if fxFolder then fxFolder:Destroy() end end)
                    pcall(function() if landFolder then landFolder:Destroy() end end)

                    fxFolder = nil
                    landFolder = nil
                end)
            end)
        end
        done:Play()
    end)
end
local function resetDoor()
    DOOR_STATE.sensor = "待机"
    DOOR_STATE.auth = "未验证"
    DOOR_STATE.left = 0
    DOOR_STATE.right = 0
    DOOR_STATE.frame = 0
end
pcall(resetDoor)

local function selfCheck0(n)
    local idx = ((n + 0) % 15) + 1
    DOOR_STATE.frame = fd(n * 2)
    return ROOMS[idx]
end
pcall(function() selfCheck0(1) end)









local function selfCheck1(n)
    local idx = ((n + 1) % 15) + 1
    DOOR_STATE.frame = fd(n * 2)
    return ROOMS[idx]
end
pcall(function() selfCheck1(2) end)









local function selfCheck2(n)
    local idx = ((n + 2) % 15) + 1
    DOOR_STATE.frame = fd(n * 2)
    return ROOMS[idx]
end
pcall(function() selfCheck2(3) end)









local function selfCheck3(n)
    local idx = ((n + 3) % 15) + 1
    DOOR_STATE.frame = fd(n * 2)
    return ROOMS[idx]
end
pcall(function() selfCheck3(4) end)









local CFG_4_0 = { seg = 4, idx = 0, sky = SKY, step = 0 * FRAME_STEP }
local CFG_4_1 = { seg = 4, idx = 1, sky = SKY, step = 1 * FRAME_STEP }
local CFG_4_2 = { seg = 4, idx = 2, sky = SKY, step = 2 * FRAME_STEP }
local CFG_4_3 = { seg = 4, idx = 3, sky = SKY, step = 3 * FRAME_STEP }
local CFG_4_4 = { seg = 4, idx = 4, sky = SKY, step = 4 * FRAME_STEP }
local CFG_4_5 = { seg = 4, idx = 5, sky = SKY, step = 5 * FRAME_STEP }
local CFG_4_6 = { seg = 4, idx = 6, sky = SKY, step = 6 * FRAME_STEP }
local CFG_4_7 = { seg = 4, idx = 7, sky = SKY, step = 7 * FRAME_STEP }
local CFG_4_8 = { seg = 4, idx = 8, sky = SKY, step = 8 * FRAME_STEP }
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 05 / 18 段
-- 银河系·高空地图 / 首航 银河系第三旋臂帕诺星系 / 全船悬于 SKY=60
local function seer_05_galaxy(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_银河系·高空地图01", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = GALAXY, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(27.9, 10, 45.0)) * CFrame.Angles(0, -0.95, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Back, fd(12))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(27.9, 10, 45.0)) * CFrame.Angles(0, -0.95, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(13))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(27.9, 10, 45.0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(14))
    local cfg1 = { room = ROOMS[((5 + 1) % 15) + 1], frame = 12, r = 52.9 }
    FRAMES[(math.floor(12 / 3) % 24) + 1].delay = fd(14)
    FRAMES[(math.floor(12 / 3) % 24) + 1].label = "SEER_05_" .. tostring(1)
    DOOR_STATE.frame = fd(12)
    MAP_CFG[5 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_银河系·高空地图02", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-8.8, 14, 59.3)) * CFrame.Angles(0, -1.735, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Sine, fd(15))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-8.8, 14, 59.3)) * CFrame.Angles(0, -1.735, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(16))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-8.8, 14, 59.3) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(17))
    local cfg2 = { room = ROOMS[((5 + 2) % 15) + 1], frame = 15, r = 59.9 }
    FRAMES[(math.floor(15 / 3) % 24) + 1].delay = fd(17)
    FRAMES[(math.floor(15 / 3) % 24) + 1].label = "SEER_05_" .. tostring(2)
    DOOR_STATE.frame = fd(15)
    MAP_CFG[5 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_银河系·高空地图03", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble, Color = NEBULA, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-48.8, 18, 40.9)) * CFrame.Angles(0, -2.521, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Quart, fd(18))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-48.8, 18, 40.9)) * CFrame.Angles(0, -2.521, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(19))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-48.8, 18, 40.9) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(20))
    local cfg3 = { room = ROOMS[((5 + 3) % 15) + 1], frame = 18, r = 63.7 }
    FRAMES[(math.floor(18 / 3) % 24) + 1].delay = fd(20)
    FRAMES[(math.floor(18 / 3) % 24) + 1].label = "SEER_05_" .. tostring(3)
    DOOR_STATE.frame = fd(18)
    MAP_CFG[5 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_银河系·高空地图04", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-47.4, 22, -1.9)) * CFrame.Angles(0, -3.306, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(21))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-47.4, 22, -1.9)) * CFrame.Angles(0, -3.306, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(22))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-47.4, 22, -1.9) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(23))
    local cfg4 = { room = ROOMS[((5 + 4) % 15) + 1], frame = 21, r = 47.4 }
    FRAMES[(math.floor(21 / 3) % 24) + 1].delay = fd(23)
    FRAMES[(math.floor(21 / 3) % 24) + 1].label = "SEER_05_" .. tostring(4)
    DOOR_STATE.frame = fd(21)
    MAP_CFG[5 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_银河系·高空地图05", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass, Color = GALAXY, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(-31.4, 10, -37.9)) * CFrame.Angles(0, -4.092, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Bounce, fd(24))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(-31.4, 10, -37.9)) * CFrame.Angles(0, -4.092, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(25))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(-31.4, 10, -37.9) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(26))
    local cfg5 = { room = ROOMS[((5 + 5) % 15) + 1], frame = 24, r = 49.2 }
    FRAMES[(math.floor(24 / 3) % 24) + 1].delay = fd(26)
    FRAMES[(math.floor(24 / 3) % 24) + 1].label = "SEER_05_" .. tostring(5)
    DOOR_STATE.frame = fd(24)
    MAP_CFG[5 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_银河系·高空地图06", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(9.8, 14, -53.2)) * CFrame.Angles(0, -4.877, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Back, fd(27))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(9.8, 14, -53.2)) * CFrame.Angles(0, -4.877, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(28))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(9.8, 14, -53.2) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(29))
    local cfg6 = { room = ROOMS[((5 + 6) % 15) + 1], frame = 27, r = 54.1 }
    FRAMES[(math.floor(27 / 3) % 24) + 1].delay = fd(29)
    FRAMES[(math.floor(27 / 3) % 24) + 1].label = "SEER_05_" .. tostring(6)
    DOOR_STATE.frame = fd(27)
    MAP_CFG[5 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_银河系·高空地图07", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble, Color = NEBULA, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(39.0, 18, -21.9)) * CFrame.Angles(0, -5.662, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Sine, fd(30))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(39.0, 18, -21.9)) * CFrame.Angles(0, -5.662, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(31))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(39.0, 18, -21.9) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(32))
    local cfg7 = { room = ROOMS[((5 + 7) % 15) + 1], frame = 30, r = 44.7 }
    FRAMES[(math.floor(30 / 3) % 24) + 1].delay = fd(32)
    FRAMES[(math.floor(30 / 3) % 24) + 1].label = "SEER_05_" .. tostring(7)
    DOOR_STATE.frame = fd(30)
    MAP_CFG[5 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_银河系·高空地图08", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(53.3, 22, 14.8)) * CFrame.Angles(0, -6.448, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Quart, fd(33))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(53.3, 22, 14.8)) * CFrame.Angles(0, -6.448, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(34))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(53.3, 22, 14.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(35))
    local cfg8 = { room = ROOMS[((5 + 8) % 15) + 1], frame = 33, r = 55.3 }
    FRAMES[(math.floor(33 / 3) % 24) + 1].delay = fd(35)
    FRAMES[(math.floor(33 / 3) % 24) + 1].label = "SEER_05_" .. tostring(8)
    DOOR_STATE.frame = fd(33)
    MAP_CFG[5 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = GALAXY, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 92, 92) }, 0.9, Enum.EasingStyle.Bounce, fd(12))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = ICE, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 46, 2, math.sin(a) * 46)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(12 + i))
        MAP_CFG[5 * 128 + i] = { r = 46, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 18, 0)), NEBULA, 48, 1.2, Vector3.new(3, 3, 3), fd(20))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 15, -46)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(24))
    MAP_CFG[5 * 256] = { room = ROOMS[((5 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(12 / 3) % 24) + 1].label = "MAP_05"
    DOOR_STATE.left = 46
    DOOR_STATE.right = 10
end
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 06 / 18 段
-- 主船体·碟形主舱 / 总长530米 最大宽度370米 全高450米
local function seer_06_hull(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_主船体·碟形主舱01", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(12.5, 6, 27.3)) * CFrame.Angles(0, -1.14, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Sine, fd(24))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(12.5, 6, 27.3)) * CFrame.Angles(0, -1.14, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(25))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(12.5, 6, 27.3) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(26))
    local cfg1 = { room = ROOMS[((6 + 1) % 15) + 1], frame = 24, r = 30.0 }
    FRAMES[(math.floor(24 / 3) % 24) + 1].delay = fd(26)
    FRAMES[(math.floor(24 / 3) % 24) + 1].label = "SEER_06_" .. tostring(1)
    DOOR_STATE.frame = fd(24)
    MAP_CFG[6 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_主船体·碟形主舱02", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = STEEL2, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-12.5, 10, 33.8)) * CFrame.Angles(0, -1.925, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Quart, fd(27))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-12.5, 10, 33.8)) * CFrame.Angles(0, -1.925, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(28))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-12.5, 10, 33.8) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(29))
    local cfg2 = { room = ROOMS[((6 + 2) % 15) + 1], frame = 27, r = 36.0 }
    FRAMES[(math.floor(27 / 3) % 24) + 1].delay = fd(29)
    FRAMES[(math.floor(27 / 3) % 24) + 1].label = "SEER_06_" .. tostring(2)
    DOOR_STATE.frame = fd(27)
    MAP_CFG[6 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_主船体·碟形主舱03", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal, Color = STEEL2, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = STEEL2, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-38.2, 14, 17.5)) * CFrame.Angles(0, -2.711, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Elastic, fd(30))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-38.2, 14, 17.5)) * CFrame.Angles(0, -2.711, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(31))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-38.2, 14, 17.5) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(32))
    local cfg3 = { room = ROOMS[((6 + 3) % 15) + 1], frame = 30, r = 42.0 }
    FRAMES[(math.floor(30 / 3) % 24) + 1].delay = fd(32)
    FRAMES[(math.floor(30 / 3) % 24) + 1].label = "SEER_06_" .. tostring(3)
    DOOR_STATE.frame = fd(30)
    MAP_CFG[6 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_主船体·碟形主舱04", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-28.1, 18, -10.4)) * CFrame.Angles(0, -3.496, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Bounce, fd(33))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-28.1, 18, -10.4)) * CFrame.Angles(0, -3.496, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(34))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-28.1, 18, -10.4) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(35))
    local cfg4 = { room = ROOMS[((6 + 4) % 15) + 1], frame = 33, r = 30.0 }
    FRAMES[(math.floor(33 / 3) % 24) + 1].delay = fd(35)
    FRAMES[(math.floor(33 / 3) % 24) + 1].label = "SEER_06_" .. tostring(4)
    DOOR_STATE.frame = fd(33)
    MAP_CFG[6 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_主船体·碟形主舱05", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(-15.0, 6, -32.7)) * CFrame.Angles(0, -4.282, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Back, fd(36))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(-15.0, 6, -32.7)) * CFrame.Angles(0, -4.282, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(37))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(-15.0, 6, -32.7) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(38))
    local cfg5 = { room = ROOMS[((6 + 5) % 15) + 1], frame = 36, r = 36.0 }
    FRAMES[(math.floor(36 / 3) % 24) + 1].delay = fd(38)
    FRAMES[(math.floor(36 / 3) % 24) + 1].label = "SEER_06_" .. tostring(5)
    DOOR_STATE.frame = fd(36)
    MAP_CFG[6 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_主船体·碟形主舱06", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = STEEL2, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(14.6, 10, -39.4)) * CFrame.Angles(0, -5.067, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Sine, fd(39))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(14.6, 10, -39.4)) * CFrame.Angles(0, -5.067, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(40))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(14.6, 10, -39.4) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(41))
    local cfg6 = { room = ROOMS[((6 + 6) % 15) + 1], frame = 39, r = 42.0 }
    FRAMES[(math.floor(39 / 3) % 24) + 1].delay = fd(41)
    FRAMES[(math.floor(39 / 3) % 24) + 1].label = "SEER_06_" .. tostring(6)
    DOOR_STATE.frame = fd(39)
    MAP_CFG[6 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_主船体·碟形主舱07", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal, Color = STEEL2, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = STEEL2, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(27.3, 14, -12.5)) * CFrame.Angles(0, -5.852, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Quart, fd(42))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(27.3, 14, -12.5)) * CFrame.Angles(0, -5.852, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(43))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(27.3, 14, -12.5) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(44))
    local cfg7 = { room = ROOMS[((6 + 7) % 15) + 1], frame = 42, r = 30.0 }
    FRAMES[(math.floor(42 / 3) % 24) + 1].delay = fd(44)
    FRAMES[(math.floor(42 / 3) % 24) + 1].label = "SEER_06_" .. tostring(7)
    DOOR_STATE.frame = fd(42)
    MAP_CFG[6 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_主船体·碟形主舱08", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(33.8, 18, 12.5)) * CFrame.Angles(0, -6.638, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(45))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(33.8, 18, 12.5)) * CFrame.Angles(0, -6.638, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(46))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(33.8, 18, 12.5) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(47))
    local cfg8 = { room = ROOMS[((6 + 8) % 15) + 1], frame = 45, r = 36.0 }
    FRAMES[(math.floor(45 / 3) % 24) + 1].delay = fd(47)
    FRAMES[(math.floor(45 / 3) % 24) + 1].label = "SEER_06_" .. tostring(8)
    DOOR_STATE.frame = fd(45)
    MAP_CFG[6 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = HULL, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 52, 52) }, 0.9, Enum.EasingStyle.Bounce, fd(24))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = PLAT, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 26, 2, math.sin(a) * 26)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(24 + i))
        MAP_CFG[6 * 128 + i] = { r = 26, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 14, 0)), STEEL2, 48, 1.2, Vector3.new(3, 3, 3), fd(32))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = STEEL2, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 11, -26)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(36))
    MAP_CFG[6 * 256] = { room = ROOMS[((6 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(24 / 3) % 24) + 1].label = "MAP_06"
    DOOR_STATE.left = 26
    DOOR_STATE.right = 6
end
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 07 / 18 段
-- 装甲板·舷号·舷窗 / 飞船登记号 SE-A015 / 能源收集船 科考船
local function seer_07_armor(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗01", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(9.5, 14, 41.8)) * CFrame.Angles(0, -1.33, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Quart, fd(36))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(9.5, 14, 41.8)) * CFrame.Angles(0, -1.33, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(37))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(9.5, 14, 41.8) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(38))
    local cfg1 = { room = ROOMS[((7 + 1) % 15) + 1], frame = 36, r = 42.9 }
    FRAMES[(math.floor(36 / 3) % 24) + 1].delay = fd(38)
    FRAMES[(math.floor(36 / 3) % 24) + 1].label = "SEER_07_" .. tostring(1)
    DOOR_STATE.frame = fd(36)
    MAP_CFG[7 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗02", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-23.8, 18, 42.3)) * CFrame.Angles(0, -2.115, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(39))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-23.8, 18, 42.3)) * CFrame.Angles(0, -2.115, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(40))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-23.8, 18, 42.3) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(41))
    local cfg2 = { room = ROOMS[((7 + 2) % 15) + 1], frame = 39, r = 48.5 }
    FRAMES[(math.floor(39 / 3) % 24) + 1].delay = fd(41)
    FRAMES[(math.floor(39 / 3) % 24) + 1].label = "SEER_07_" .. tostring(2)
    DOOR_STATE.frame = fd(39)
    MAP_CFG[7 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗03", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass, Color = STEEL, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-50.5, 22, 15.4)) * CFrame.Angles(0, -2.901, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Bounce, fd(42))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-50.5, 22, 15.4)) * CFrame.Angles(0, -2.901, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(43))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-50.5, 22, 15.4) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(44))
    local cfg3 = { room = ROOMS[((7 + 3) % 15) + 1], frame = 42, r = 52.8 }
    FRAMES[(math.floor(42 / 3) % 24) + 1].delay = fd(44)
    FRAMES[(math.floor(42 / 3) % 24) + 1].label = "SEER_07_" .. tostring(3)
    DOOR_STATE.frame = fd(42)
    MAP_CFG[7 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗04", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-34.2, 26, -17.7)) * CFrame.Angles(0, -3.686, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Back, fd(45))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-34.2, 26, -17.7)) * CFrame.Angles(0, -3.686, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(46))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-34.2, 26, -17.7) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(47))
    local cfg4 = { room = ROOMS[((7 + 4) % 15) + 1], frame = 45, r = 38.5 }
    FRAMES[(math.floor(45 / 3) % 24) + 1].delay = fd(47)
    FRAMES[(math.floor(45 / 3) % 24) + 1].label = "SEER_07_" .. tostring(4)
    DOOR_STATE.frame = fd(45)
    MAP_CFG[7 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗05", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(-11.0, 14, -41.7)) * CFrame.Angles(0, -4.472, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Sine, fd(48))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(-11.0, 14, -41.7)) * CFrame.Angles(0, -4.472, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(49))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(-11.0, 14, -41.7) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(50))
    local cfg5 = { room = ROOMS[((7 + 5) % 15) + 1], frame = 48, r = 43.1 }
    FRAMES[(math.floor(48 / 3) % 24) + 1].delay = fd(50)
    FRAMES[(math.floor(48 / 3) % 24) + 1].label = "SEER_07_" .. tostring(5)
    DOOR_STATE.frame = fd(48)
    MAP_CFG[7 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗06", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(26.9, 18, -41.5)) * CFrame.Angles(0, -5.257, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Quart, fd(51))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(26.9, 18, -41.5)) * CFrame.Angles(0, -5.257, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(52))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(26.9, 18, -41.5) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(53))
    local cfg6 = { room = ROOMS[((7 + 6) % 15) + 1], frame = 51, r = 49.5 }
    FRAMES[(math.floor(51 / 3) % 24) + 1].delay = fd(53)
    FRAMES[(math.floor(51 / 3) % 24) + 1].label = "SEER_07_" .. tostring(6)
    DOOR_STATE.frame = fd(51)
    MAP_CFG[7 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗07", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass, Color = STEEL, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(38.8, 22, -6.5)) * CFrame.Angles(0, -6.042, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(54))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(38.8, 22, -6.5)) * CFrame.Angles(0, -6.042, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(55))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(38.8, 22, -6.5) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(56))
    local cfg7 = { room = ROOMS[((7 + 7) % 15) + 1], frame = 54, r = 39.3 }
    FRAMES[(math.floor(54 / 3) % 24) + 1].delay = fd(56)
    FRAMES[(math.floor(54 / 3) % 24) + 1].label = "SEER_07_" .. tostring(7)
    DOOR_STATE.frame = fd(54)
    MAP_CFG[7 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_装甲板·舷号·舷窗08", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(39.3, 26, 26.8)) * CFrame.Angles(0, -6.828, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Bounce, fd(57))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(39.3, 26, 26.8)) * CFrame.Angles(0, -6.828, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(58))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(39.3, 26, 26.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(59))
    local cfg8 = { room = ROOMS[((7 + 8) % 15) + 1], frame = 57, r = 47.6 }
    FRAMES[(math.floor(57 / 3) % 24) + 1].delay = fd(59)
    FRAMES[(math.floor(57 / 3) % 24) + 1].label = "SEER_07_" .. tostring(8)
    DOOR_STATE.frame = fd(57)
    MAP_CFG[7 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = PLAT, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 68, 68) }, 0.9, Enum.EasingStyle.Bounce, fd(36))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = GOLD, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 34, 2, math.sin(a) * 34)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(36 + i))
        MAP_CFG[7 * 128 + i] = { r = 34, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 22, 0)), STEEL, 48, 1.2, Vector3.new(3, 3, 3), fd(44))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 19, -34)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(48))
    MAP_CFG[7 * 256] = { room = ROOMS[((7 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(36 / 3) % 24) + 1].label = "MAP_07"
    DOOR_STATE.left = 34
    DOOR_STATE.right = 14
end
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 08 / 18 段
-- 推进器·天线·太阳能板 / 静态航速 8×10¹² km/h / 诺诺式雷达 / 对接臂
local function seer_08_thrust(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_推进器·天线·太阳能板01", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = ENGINE, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(2.0, 2, 45.9)) * CFrame.Angles(0, -1.52, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(48))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(2.0, 2, 45.9)) * CFrame.Angles(0, -1.52, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(49))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(2.0, 2, 45.9) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(50))
    local cfg1 = { room = ROOMS[((8 + 1) % 15) + 1], frame = 48, r = 45.9 }
    FRAMES[(math.floor(48 / 3) % 24) + 1].delay = fd(50)
    FRAMES[(math.floor(48 / 3) % 24) + 1].label = "SEER_08_" .. tostring(1)
    DOOR_STATE.frame = fd(48)
    MAP_CFG[8 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_推进器·天线·太阳能板02", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-30.8, 6, 40.1)) * CFrame.Angles(0, -2.305, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Bounce, fd(51))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-30.8, 6, 40.1)) * CFrame.Angles(0, -2.305, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(52))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-30.8, 6, 40.1) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(53))
    local cfg2 = { room = ROOMS[((8 + 2) % 15) + 1], frame = 51, r = 50.6 }
    FRAMES[(math.floor(51 / 3) % 24) + 1].delay = fd(53)
    FRAMES[(math.floor(51 / 3) % 24) + 1].label = "SEER_08_" .. tostring(2)
    DOOR_STATE.frame = fd(51)
    MAP_CFG[8 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_推进器·天线·太阳能板03", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-51.9, 10, 8.6)) * CFrame.Angles(0, -3.091, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Back, fd(54))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-51.9, 10, 8.6)) * CFrame.Angles(0, -3.091, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(55))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-51.9, 10, 8.6) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(56))
    local cfg3 = { room = ROOMS[((8 + 3) % 15) + 1], frame = 54, r = 52.6 }
    FRAMES[(math.floor(54 / 3) % 24) + 1].delay = fd(56)
    FRAMES[(math.floor(54 / 3) % 24) + 1].label = "SEER_08_" .. tostring(3)
    DOOR_STATE.frame = fd(54)
    MAP_CFG[8 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_推进器·天线·太阳能板04", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Marble, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-29.7, 14, -20.8)) * CFrame.Angles(0, -3.876, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Sine, fd(57))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-29.7, 14, -20.8)) * CFrame.Angles(0, -3.876, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(58))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-29.7, 14, -20.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(59))
    local cfg4 = { room = ROOMS[((8 + 4) % 15) + 1], frame = 57, r = 36.3 }
    FRAMES[(math.floor(57 / 3) % 24) + 1].delay = fd(59)
    FRAMES[(math.floor(57 / 3) % 24) + 1].label = "SEER_08_" .. tostring(4)
    DOOR_STATE.frame = fd(57)
    MAP_CFG[8 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_推进器·天线·太阳能板05", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Metal, Color = ENGINE, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(-2.3, 2, -39.9)) * CFrame.Angles(0, -4.662, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Quart, fd(60))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(-2.3, 2, -39.9)) * CFrame.Angles(0, -4.662, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(61))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(-2.3, 2, -39.9) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(62))
    local cfg5 = { room = ROOMS[((8 + 5) % 15) + 1], frame = 60, r = 40.0 }
    FRAMES[(math.floor(60 / 3) % 24) + 1].delay = fd(62)
    FRAMES[(math.floor(60 / 3) % 24) + 1].label = "SEER_08_" .. tostring(5)
    DOOR_STATE.frame = fd(60)
    MAP_CFG[8 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_推进器·天线·太阳能板06", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Glass, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(34.9, 6, -32.6)) * CFrame.Angles(0, -5.447, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Elastic, fd(63))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(34.9, 6, -32.6)) * CFrame.Angles(0, -5.447, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(64))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(34.9, 6, -32.6) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(65))
    local cfg6 = { room = ROOMS[((8 + 6) % 15) + 1], frame = 63, r = 47.8 }
    FRAMES[(math.floor(63 / 3) % 24) + 1].delay = fd(65)
    FRAMES[(math.floor(63 / 3) % 24) + 1].label = "SEER_08_" .. tostring(6)
    DOOR_STATE.frame = fd(63)
    MAP_CFG[8 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_推进器·天线·太阳能板07", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(39.9, 10, 4.0)) * CFrame.Angles(0, -6.232, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Bounce, fd(66))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(39.9, 10, 4.0)) * CFrame.Angles(0, -6.232, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(67))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(39.9, 10, 4.0) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(68))
    local cfg7 = { room = ROOMS[((8 + 7) % 15) + 1], frame = 66, r = 40.1 }
    FRAMES[(math.floor(66 / 3) % 24) + 1].delay = fd(68)
    FRAMES[(math.floor(66 / 3) % 24) + 1].label = "SEER_08_" .. tostring(7)
    DOOR_STATE.frame = fd(66)
    MAP_CFG[8 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_推进器·天线·太阳能板08", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Marble, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(34.1, 14, 36.8)) * CFrame.Angles(0, -7.018, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Back, fd(69))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(34.1, 14, 36.8)) * CFrame.Angles(0, -7.018, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(70))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(34.1, 14, 36.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(71))
    local cfg8 = { room = ROOMS[((8 + 8) % 15) + 1], frame = 69, r = 50.2 }
    FRAMES[(math.floor(69 / 3) % 24) + 1].delay = fd(71)
    FRAMES[(math.floor(69 / 3) % 24) + 1].label = "SEER_08_" .. tostring(8)
    DOOR_STATE.frame = fd(69)
    MAP_CFG[8 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = ENGINE, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 80, 80) }, 0.9, Enum.EasingStyle.Bounce, fd(48))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = GOLD2, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 40, 2, math.sin(a) * 40)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(48 + i))
        MAP_CFG[8 * 128 + i] = { r = 40, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 10, 0)), ICE, 48, 1.2, Vector3.new(3, 3, 3), fd(56))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = ICE, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 7, -40)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(60))
    MAP_CFG[8 * 256] = { room = ROOMS[((8 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(48 / 3) % 24) + 1].label = "MAP_08"
    DOOR_STATE.left = 40
    DOOR_STATE.right = 2
end
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 09 / 18 段
-- 船长室·瞭望舱 / 黑特·罗杰船长 / 超时空通道 星际精灵探测仪
local function seer_09_bridge(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_船长室·瞭望舱01", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-3.1, 20, 21.8)) * CFrame.Angles(0, -1.71, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Bounce, fd(60))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-3.1, 20, 21.8)) * CFrame.Angles(0, -1.71, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(61))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-3.1, 20, 21.8) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(62))
    local cfg1 = { room = ROOMS[((9 + 1) % 15) + 1], frame = 60, r = 22.0 }
    FRAMES[(math.floor(60 / 3) % 24) + 1].delay = fd(62)
    FRAMES[(math.floor(60 / 3) % 24) + 1].label = "SEER_09_" .. tostring(1)
    DOOR_STATE.frame = fd(60)
    MAP_CFG[9 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_船长室·瞭望舱02", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-22.4, 24, 16.9)) * CFrame.Angles(0, -2.495, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Back, fd(63))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-22.4, 24, 16.9)) * CFrame.Angles(0, -2.495, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(64))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-22.4, 24, 16.9) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(65))
    local cfg2 = { room = ROOMS[((9 + 2) % 15) + 1], frame = 63, r = 28.1 }
    FRAMES[(math.floor(63 / 3) % 24) + 1].delay = fd(65)
    FRAMES[(math.floor(63 / 3) % 24) + 1].label = "SEER_09_" .. tostring(2)
    DOOR_STATE.frame = fd(63)
    MAP_CFG[9 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_船长室·瞭望舱03", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-33.7, 28, -4.7)) * CFrame.Angles(0, -3.281, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Sine, fd(66))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-33.7, 28, -4.7)) * CFrame.Angles(0, -3.281, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(67))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-33.7, 28, -4.7) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(68))
    local cfg3 = { room = ROOMS[((9 + 3) % 15) + 1], frame = 66, r = 34.0 }
    FRAMES[(math.floor(66 / 3) % 24) + 1].delay = fd(68)
    FRAMES[(math.floor(66 / 3) % 24) + 1].label = "SEER_09_" .. tostring(3)
    DOOR_STATE.frame = fd(66)
    MAP_CFG[9 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_船长室·瞭望舱04", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-13.2, 32, -17.6)) * CFrame.Angles(0, -4.066, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Quart, fd(69))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-13.2, 32, -17.6)) * CFrame.Angles(0, -4.066, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(70))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-13.2, 32, -17.6) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(71))
    local cfg4 = { room = ROOMS[((9 + 4) % 15) + 1], frame = 69, r = 22.0 }
    FRAMES[(math.floor(69 / 3) % 24) + 1].delay = fd(71)
    FRAMES[(math.floor(69 / 3) % 24) + 1].label = "SEER_09_" .. tostring(4)
    DOOR_STATE.frame = fd(69)
    MAP_CFG[9 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_船长室·瞭望舱05", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(3.9, 20, -27.7)) * CFrame.Angles(0, -4.852, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(72))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(3.9, 20, -27.7)) * CFrame.Angles(0, -4.852, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(73))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(3.9, 20, -27.7) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(74))
    local cfg5 = { room = ROOMS[((9 + 5) % 15) + 1], frame = 72, r = 28.0 }
    FRAMES[(math.floor(72 / 3) % 24) + 1].delay = fd(74)
    FRAMES[(math.floor(72 / 3) % 24) + 1].label = "SEER_09_" .. tostring(5)
    DOOR_STATE.frame = fd(72)
    MAP_CFG[9 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_船长室·瞭望舱06", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(27.1, 24, -20.5)) * CFrame.Angles(0, -5.637, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Bounce, fd(75))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(27.1, 24, -20.5)) * CFrame.Angles(0, -5.637, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(76))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(27.1, 24, -20.5) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(77))
    local cfg6 = { room = ROOMS[((9 + 6) % 15) + 1], frame = 75, r = 34.0 }
    FRAMES[(math.floor(75 / 3) % 24) + 1].delay = fd(77)
    FRAMES[(math.floor(75 / 3) % 24) + 1].label = "SEER_09_" .. tostring(6)
    DOOR_STATE.frame = fd(75)
    MAP_CFG[9 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_船长室·瞭望舱07", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(21.8, 28, 3.1)) * CFrame.Angles(0, -6.422, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Back, fd(78))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(21.8, 28, 3.1)) * CFrame.Angles(0, -6.422, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(79))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(21.8, 28, 3.1) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(80))
    local cfg7 = { room = ROOMS[((9 + 7) % 15) + 1], frame = 78, r = 22.0 }
    FRAMES[(math.floor(78 / 3) % 24) + 1].delay = fd(80)
    FRAMES[(math.floor(78 / 3) % 24) + 1].label = "SEER_09_" .. tostring(7)
    DOOR_STATE.frame = fd(78)
    MAP_CFG[9 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_船长室·瞭望舱08", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Metal, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(16.9, 32, 22.4)) * CFrame.Angles(0, -7.208, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Sine, fd(81))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(16.9, 32, 22.4)) * CFrame.Angles(0, -7.208, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(82))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(16.9, 32, 22.4) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(83))
    local cfg8 = { room = ROOMS[((9 + 8) % 15) + 1], frame = 81, r = 28.1 }
    FRAMES[(math.floor(81 / 3) % 24) + 1].delay = fd(83)
    FRAMES[(math.floor(81 / 3) % 24) + 1].label = "SEER_09_" .. tostring(8)
    DOOR_STATE.frame = fd(81)
    MAP_CFG[9 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = GOLD, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 40, 40) }, 0.9, Enum.EasingStyle.Bounce, fd(60))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = HULL, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 20, 2, math.sin(a) * 20)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(60 + i))
        MAP_CFG[9 * 128 + i] = { r = 20, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 28, 0)), ICE, 48, 1.2, Vector3.new(3, 3, 3), fd(68))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = ICE, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 25, -20)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(72))
    MAP_CFG[9 * 256] = { room = ROOMS[((9 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(60 / 3) % 24) + 1].label = "MAP_09"
    DOOR_STATE.left = 20
    DOOR_STATE.right = 20
end
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 10 / 18 段
-- 动力室·传送舱 / 铀235 原子能反应堆 / 空间重叠折跃技术
local function seer_10_reactor(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_动力室·传送舱01", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-7.1, 10, 23.8)) * CFrame.Angles(0, -1.9, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Back, fd(72))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-7.1, 10, 23.8)) * CFrame.Angles(0, -1.9, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(73))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-7.1, 10, 23.8) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(74))
    local cfg1 = { room = ROOMS[((10 + 1) % 15) + 1], frame = 72, r = 24.8 }
    FRAMES[(math.floor(72 / 3) % 24) + 1].delay = fd(74)
    FRAMES[(math.floor(72 / 3) % 24) + 1].label = "SEER_10_" .. tostring(1)
    DOOR_STATE.frame = fd(72)
    MAP_CFG[10 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_动力室·传送舱02", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-25.1, 14, 15.3)) * CFrame.Angles(0, -2.685, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Sine, fd(75))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-25.1, 14, 15.3)) * CFrame.Angles(0, -2.685, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(76))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-25.1, 14, 15.3) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(77))
    local cfg2 = { room = ROOMS[((10 + 2) % 15) + 1], frame = 75, r = 29.4 }
    FRAMES[(math.floor(75 / 3) % 24) + 1].delay = fd(77)
    FRAMES[(math.floor(75 / 3) % 24) + 1].label = "SEER_10_" .. tostring(2)
    DOOR_STATE.frame = fd(75)
    MAP_CFG[10 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_动力室·传送舱03", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = DEEP, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-32.2, 18, -8.0)) * CFrame.Angles(0, -3.471, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Quart, fd(78))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-32.2, 18, -8.0)) * CFrame.Angles(0, -3.471, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(79))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-32.2, 18, -8.0) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(80))
    local cfg3 = { room = ROOMS[((10 + 3) % 15) + 1], frame = 78, r = 33.2 }
    FRAMES[(math.floor(78 / 3) % 24) + 1].delay = fd(80)
    FRAMES[(math.floor(78 / 3) % 24) + 1].label = "SEER_10_" .. tostring(3)
    DOOR_STATE.frame = fd(78)
    MAP_CFG[10 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_动力室·传送舱04", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass, Color = DEEP, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = DEEP, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-9.7, 22, -16.8)) * CFrame.Angles(0, -4.256, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(81))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-9.7, 22, -16.8)) * CFrame.Angles(0, -4.256, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(82))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-9.7, 22, -16.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(83))
    local cfg4 = { room = ROOMS[((10 + 4) % 15) + 1], frame = 81, r = 19.4 }
    FRAMES[(math.floor(81 / 3) % 24) + 1].delay = fd(83)
    FRAMES[(math.floor(81 / 3) % 24) + 1].label = "SEER_10_" .. tostring(4)
    DOOR_STATE.frame = fd(81)
    MAP_CFG[10 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_动力室·传送舱05", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(9.1, 10, -23.5)) * CFrame.Angles(0, -5.042, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Bounce, fd(84))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(9.1, 10, -23.5)) * CFrame.Angles(0, -5.042, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(85))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(9.1, 10, -23.5) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(86))
    local cfg5 = { room = ROOMS[((10 + 5) % 15) + 1], frame = 84, r = 25.2 }
    FRAMES[(math.floor(84 / 3) % 24) + 1].delay = fd(86)
    FRAMES[(math.floor(84 / 3) % 24) + 1].label = "SEER_10_" .. tostring(5)
    DOOR_STATE.frame = fd(84)
    MAP_CFG[10 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_动力室·传送舱06", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(30.5, 14, -12.0)) * CFrame.Angles(0, -5.827, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Back, fd(87))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(30.5, 14, -12.0)) * CFrame.Angles(0, -5.827, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(88))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(30.5, 14, -12.0) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(89))
    local cfg6 = { room = ROOMS[((10 + 6) % 15) + 1], frame = 87, r = 32.8 }
    FRAMES[(math.floor(87 / 3) % 24) + 1].delay = fd(89)
    FRAMES[(math.floor(87 / 3) % 24) + 1].label = "SEER_10_" .. tostring(6)
    DOOR_STATE.frame = fd(87)
    MAP_CFG[10 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_动力室·传送舱07", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = DEEP, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(20.8, 18, 10.1)) * CFrame.Angles(0, -6.612, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Sine, fd(90))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(20.8, 18, 10.1)) * CFrame.Angles(0, -6.612, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(91))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(20.8, 18, 10.1) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(92))
    local cfg7 = { room = ROOMS[((10 + 7) % 15) + 1], frame = 90, r = 23.1 }
    FRAMES[(math.floor(90 / 3) % 24) + 1].delay = fd(92)
    FRAMES[(math.floor(90 / 3) % 24) + 1].label = "SEER_10_" .. tostring(7)
    DOOR_STATE.frame = fd(90)
    MAP_CFG[10 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_动力室·传送舱08", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass, Color = DEEP, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ENGINE, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = DEEP, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(12.3, 22, 28.1)) * CFrame.Angles(0, -7.398, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Quart, fd(93))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(12.3, 22, 28.1)) * CFrame.Angles(0, -7.398, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(94))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(12.3, 22, 28.1) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(95))
    local cfg8 = { room = ROOMS[((10 + 8) % 15) + 1], frame = 93, r = 30.7 }
    FRAMES[(math.floor(93 / 3) % 24) + 1].delay = fd(95)
    FRAMES[(math.floor(93 / 3) % 24) + 1].label = "SEER_10_" .. tostring(8)
    DOOR_STATE.frame = fd(93)
    MAP_CFG[10 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = ENGINE, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 36, 36) }, 0.9, Enum.EasingStyle.Bounce, fd(72))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = GOLD2, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 18, 2, math.sin(a) * 18)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(72 + i))
        MAP_CFG[10 * 128 + i] = { r = 18, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 18, 0)), CYAN, 48, 1.2, Vector3.new(3, 3, 3), fd(80))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 15, -18)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(84))
    MAP_CFG[10 * 256] = { room = ROOMS[((10 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(72 / 3) % 24) + 1].label = "MAP_10"
    DOOR_STATE.left = 18
    DOOR_STATE.right = 10
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 11 / 18 段
-- 舱室群·七功能 / 精灵中心 机械室 资料室 荣誉大厅 教官室 发明室 走廊
local function seer_11_rooms(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_舱室群·七功能01", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-14.9, 18, 32.0)) * CFrame.Angles(0, -2.09, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Sine, fd(84))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-14.9, 18, 32.0)) * CFrame.Angles(0, -2.09, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(85))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-14.9, 18, 32.0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(86))
    local cfg1 = { room = ROOMS[((11 + 1) % 15) + 1], frame = 84, r = 35.3 }
    FRAMES[(math.floor(84 / 3) % 24) + 1].delay = fd(86)
    FRAMES[(math.floor(84 / 3) % 24) + 1].label = "SEER_11_" .. tostring(1)
    DOOR_STATE.frame = fd(84)
    MAP_CFG[11 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_舱室群·七功能02", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal, Color = STEEL, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-34.7, 22, 15.5)) * CFrame.Angles(0, -2.875, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Quart, fd(87))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-34.7, 22, 15.5)) * CFrame.Angles(0, -2.875, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(88))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-34.7, 22, 15.5) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(89))
    local cfg2 = { room = ROOMS[((11 + 2) % 15) + 1], frame = 87, r = 38.0 }
    FRAMES[(math.floor(87 / 3) % 24) + 1].delay = fd(89)
    FRAMES[(math.floor(87 / 3) % 24) + 1].label = "SEER_11_" .. tostring(2)
    DOOR_STATE.frame = fd(87)
    MAP_CFG[11 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_舱室群·七功能03", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-36.5, 26, -14.8)) * CFrame.Angles(0, -3.661, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Elastic, fd(90))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-36.5, 26, -14.8)) * CFrame.Angles(0, -3.661, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(91))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-36.5, 26, -14.8) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(92))
    local cfg3 = { room = ROOMS[((11 + 3) % 15) + 1], frame = 90, r = 39.4 }
    FRAMES[(math.floor(90 / 3) % 24) + 1].delay = fd(92)
    FRAMES[(math.floor(90 / 3) % 24) + 1].label = "SEER_11_" .. tostring(3)
    DOOR_STATE.frame = fd(90)
    MAP_CFG[11 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_舱室群·七功能04", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(-7.9, 30, -22.9)) * CFrame.Angles(0, -4.446, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Bounce, fd(93))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(-7.9, 30, -22.9)) * CFrame.Angles(0, -4.446, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(94))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(-7.9, 30, -22.9) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(95))
    local cfg4 = { room = ROOMS[((11 + 4) % 15) + 1], frame = 93, r = 24.2 }
    FRAMES[(math.floor(93 / 3) % 24) + 1].delay = fd(95)
    FRAMES[(math.floor(93 / 3) % 24) + 1].label = "SEER_11_" .. tostring(4)
    DOOR_STATE.frame = fd(93)
    MAP_CFG[11 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_舱室群·七功能05", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(17.9, 18, -25.3)) * CFrame.Angles(0, -5.232, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Back, fd(96))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(17.9, 18, -25.3)) * CFrame.Angles(0, -5.232, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(97))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(17.9, 18, -25.3) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(98))
    local cfg5 = { room = ROOMS[((11 + 5) % 15) + 1], frame = 96, r = 31.0 }
    FRAMES[(math.floor(96 / 3) % 24) + 1].delay = fd(98)
    FRAMES[(math.floor(96 / 3) % 24) + 1].label = "SEER_11_" .. tostring(5)
    DOOR_STATE.frame = fd(96)
    MAP_CFG[11 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_舱室群·七功能06", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal, Color = STEEL, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = STEEL, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(40.5, 22, -5.0)) * CFrame.Angles(0, -6.017, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Sine, fd(99))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(40.5, 22, -5.0)) * CFrame.Angles(0, -6.017, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(100))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(40.5, 22, -5.0) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(101))
    local cfg6 = { room = ROOMS[((11 + 6) % 15) + 1], frame = 99, r = 40.8 }
    FRAMES[(math.floor(99 / 3) % 24) + 1].delay = fd(101)
    FRAMES[(math.floor(99 / 3) % 24) + 1].label = "SEER_11_" .. tostring(6)
    DOOR_STATE.frame = fd(99)
    MAP_CFG[11 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_舱室群·七功能07", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(26.0, 26, 20.9)) * CFrame.Angles(0, -6.802, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Quart, fd(102))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(26.0, 26, 20.9)) * CFrame.Angles(0, -6.802, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(103))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(26.0, 26, 20.9) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(104))
    local cfg7 = { room = ROOMS[((11 + 7) % 15) + 1], frame = 102, r = 33.4 }
    FRAMES[(math.floor(102 / 3) % 24) + 1].delay = fd(104)
    FRAMES[(math.floor(102 / 3) % 24) + 1].label = "SEER_11_" .. tostring(7)
    DOOR_STATE.frame = fd(102)
    MAP_CFG[11 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_舱室群·七功能08", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(9.5, 30, 40.7)) * CFrame.Angles(0, -7.588, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(105))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(9.5, 30, 40.7)) * CFrame.Angles(0, -7.588, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(106))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(9.5, 30, 40.7) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(107))
    local cfg8 = { room = ROOMS[((11 + 8) % 15) + 1], frame = 105, r = 41.8 }
    FRAMES[(math.floor(105 / 3) % 24) + 1].delay = fd(107)
    FRAMES[(math.floor(105 / 3) % 24) + 1].label = "SEER_11_" .. tostring(8)
    DOOR_STATE.frame = fd(105)
    MAP_CFG[11 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = ICE, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 48, 48) }, 0.9, Enum.EasingStyle.Bounce, fd(84))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = STEEL, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 24, 2, math.sin(a) * 24)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(84 + i))
        MAP_CFG[11 * 128 + i] = { r = 24, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 26, 0)), PLAT, 48, 1.2, Vector3.new(3, 3, 3), fd(92))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 23, -24)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(96))
    MAP_CFG[11 * 256] = { room = ROOMS[((11 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(84 / 3) % 24) + 1].label = "MAP_11"
    DOOR_STATE.left = 24
    DOOR_STATE.right = 18
end
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 12 / 18 段
-- 感应门 1/2·门框 / 全自动舱门 / 身份验证 / 三条感应光带
local function seer_12_doorA(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_门框·左立柱", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(2, 20, 3) }, 0.85, Enum.EasingStyle.Back, fd(92))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(1.2, 0.6, 1.8) }, 0.8, Enum.EasingStyle.Sine, fd(93))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 0) + Vector3.new(0, 10.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(94))
    local cfg1 = { room = ROOMS[((12 + 1) % 15) + 1], frame = 92, r = 9.0 }
    FRAMES[(math.floor(92 / 3) % 24) + 1].delay = fd(94)
    FRAMES[(math.floor(92 / 3) % 24) + 1].label = "SEER_12_" .. tostring(1)
    DOOR_STATE.frame = fd(92)
    MAP_CFG[12 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_门框·右立柱", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(9, 8, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(2, 20, 3) }, 0.85, Enum.EasingStyle.Back, fd(94))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(9, 8, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(1.2, 0.6, 1.8) }, 0.8, Enum.EasingStyle.Sine, fd(95))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(9, 8, 0) + Vector3.new(0, 10.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(96))
    local cfg2 = { room = ROOMS[((12 + 2) % 15) + 1], frame = 94, r = 9.0 }
    FRAMES[(math.floor(94 / 3) % 24) + 1].delay = fd(96)
    FRAMES[(math.floor(94 / 3) % 24) + 1].label = "SEER_12_" .. tostring(2)
    DOOR_STATE.frame = fd(94)
    MAP_CFG[12 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_门框·顶横梁", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(0, 19, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(20, 2, 3) }, 0.85, Enum.EasingStyle.Quart, fd(96))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(0, 19, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(12.0, 0.6, 1.8) }, 0.8, Enum.EasingStyle.Sine, fd(97))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(0, 19, 0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(98))
    local cfg3 = { room = ROOMS[((12 + 3) % 15) + 1], frame = 96, r = 0.0 }
    FRAMES[(math.floor(96 / 3) % 24) + 1].delay = fd(98)
    FRAMES[(math.floor(96 / 3) % 24) + 1].label = "SEER_12_" .. tostring(3)
    DOOR_STATE.frame = fd(96)
    MAP_CFG[12 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_门框·门槛", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(0, -1, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(20, 1.2, 4) }, 0.85, Enum.EasingStyle.Quart, fd(98))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(0, -1, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(12.0, 0.6, 2.4) }, 0.8, Enum.EasingStyle.Sine, fd(99))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(0, -1, 0) + Vector3.new(0, 0.6, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(100))
    local cfg4 = { room = ROOMS[((12 + 4) % 15) + 1], frame = 98, r = 0.0 }
    FRAMES[(math.floor(98 / 3) % 24) + 1].delay = fd(100)
    FRAMES[(math.floor(98 / 3) % 24) + 1].label = "SEER_12_" .. tostring(4)
    DOOR_STATE.frame = fd(98)
    MAP_CFG[12 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_感应光带·左", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.6, 16, 0.6) }, 0.85, Enum.EasingStyle.Sine, fd(100))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.4, 0.6, 0.4) }, 0.8, Enum.EasingStyle.Sine, fd(101))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(-9, 8, 2) + Vector3.new(0, 8.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(102))
    local cfg5 = { room = ROOMS[((12 + 5) % 15) + 1], frame = 100, r = 9.2 }
    FRAMES[(math.floor(100 / 3) % 24) + 1].delay = fd(102)
    FRAMES[(math.floor(100 / 3) % 24) + 1].label = "SEER_12_" .. tostring(5)
    DOOR_STATE.frame = fd(100)
    MAP_CFG[12 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_感应光带·右", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(9, 8, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.6, 16, 0.6) }, 0.85, Enum.EasingStyle.Sine, fd(102))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(9, 8, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.4, 0.6, 0.4) }, 0.8, Enum.EasingStyle.Sine, fd(103))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(9, 8, 2) + Vector3.new(0, 8.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(104))
    local cfg6 = { room = ROOMS[((12 + 6) % 15) + 1], frame = 102, r = 9.2 }
    FRAMES[(math.floor(102 / 3) % 24) + 1].delay = fd(104)
    FRAMES[(math.floor(102 / 3) % 24) + 1].label = "SEER_12_" .. tostring(6)
    DOOR_STATE.frame = fd(102)
    MAP_CFG[12 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_感应光带·顶", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(0, 18, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(16, 0.6, 0.6) }, 0.85, Enum.EasingStyle.Sine, fd(104))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(0, 18, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(9.6, 0.6, 0.4) }, 0.8, Enum.EasingStyle.Sine, fd(105))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(0, 18, 2) + Vector3.new(0, 0.3, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(106))
    local cfg7 = { room = ROOMS[((12 + 7) % 15) + 1], frame = 104, r = 2.0 }
    FRAMES[(math.floor(104 / 3) % 24) + 1].delay = fd(106)
    FRAMES[(math.floor(104 / 3) % 24) + 1].label = "SEER_12_" .. tostring(7)
    DOOR_STATE.frame = fd(104)
    MAP_CFG[12 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_身份验证灯", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = OKGREEN, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = OKGREEN, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(2.4, 2.4, 2.4) }, 0.85, Enum.EasingStyle.Bounce, fd(106))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 2)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(1.4, 0.6, 1.4) }, 0.8, Enum.EasingStyle.Sine, fd(107))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 2) + Vector3.new(0, 1.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(108))
    local cfg8 = { room = ROOMS[((12 + 8) % 15) + 1], frame = 106, r = 2.0 }
    FRAMES[(math.floor(106 / 3) % 24) + 1].delay = fd(108)
    FRAMES[(math.floor(106 / 3) % 24) + 1].label = "SEER_12_" .. tostring(8)
    DOOR_STATE.frame = fd(106)
    MAP_CFG[12 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = DOOR, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 32, 32) }, 0.9, Enum.EasingStyle.Bounce, fd(92))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = ICE, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 16, 2, math.sin(a) * 16)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(92 + i))
        MAP_CFG[12 * 128 + i] = { r = 16, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 24, 0)), GOLD, 48, 1.2, Vector3.new(3, 3, 3), fd(100))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 21, -16)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(104))
    MAP_CFG[12 * 256] = { room = ROOMS[((12 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(92 / 3) % 24) + 1].label = "MAP_12"
    DOOR_STATE.left = 16
    DOOR_STATE.right = 16
end
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 13 / 18 段
-- 感应门 2/2·双扇对开 / 两扇滑门沿导轨逐帧向两侧滑开
local function seer_13_doorB(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_左扇门板·上半", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-8, 12, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(7, 9, 1.6) }, 0.85, Enum.EasingStyle.Sine, fd(102))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-8, 12, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(4.2, 0.6, 1.0) }, 0.8, Enum.EasingStyle.Sine, fd(103))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-8, 12, 0) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(104))
    local cfg1 = { room = ROOMS[((13 + 1) % 15) + 1], frame = 102, r = 8.0 }
    FRAMES[(math.floor(102 / 3) % 24) + 1].delay = fd(104)
    FRAMES[(math.floor(102 / 3) % 24) + 1].label = "SEER_13_" .. tostring(1)
    DOOR_STATE.frame = fd(102)
    MAP_CFG[13 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_左扇门板·下半", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Glass, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-8, 4, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(7, 9, 1.6) }, 0.85, Enum.EasingStyle.Sine, fd(104))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-8, 4, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(4.2, 0.6, 1.0) }, 0.8, Enum.EasingStyle.Sine, fd(105))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-8, 4, 0) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(106))
    local cfg2 = { room = ROOMS[((13 + 2) % 15) + 1], frame = 104, r = 8.0 }
    FRAMES[(math.floor(104 / 3) % 24) + 1].delay = fd(106)
    FRAMES[(math.floor(104 / 3) % 24) + 1].label = "SEER_13_" .. tostring(2)
    DOOR_STATE.frame = fd(104)
    MAP_CFG[13 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_右扇门板·上半", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(8, 12, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(7, 9, 1.6) }, 0.85, Enum.EasingStyle.Sine, fd(106))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(8, 12, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(4.2, 0.6, 1.0) }, 0.8, Enum.EasingStyle.Sine, fd(107))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(8, 12, 0) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(108))
    local cfg3 = { room = ROOMS[((13 + 3) % 15) + 1], frame = 106, r = 8.0 }
    FRAMES[(math.floor(106 / 3) % 24) + 1].delay = fd(108)
    FRAMES[(math.floor(106 / 3) % 24) + 1].label = "SEER_13_" .. tostring(3)
    DOOR_STATE.frame = fd(106)
    MAP_CFG[13 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_右扇门板·下半", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass, Color = DOOR, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = DOOR, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(8, 4, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(7, 9, 1.6) }, 0.85, Enum.EasingStyle.Sine, fd(108))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(8, 4, 0)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(4.2, 0.6, 1.0) }, 0.8, Enum.EasingStyle.Sine, fd(109))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(8, 4, 0) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(110))
    local cfg4 = { room = ROOMS[((13 + 4) % 15) + 1], frame = 108, r = 8.0 }
    FRAMES[(math.floor(108 / 3) % 24) + 1].delay = fd(110)
    FRAMES[(math.floor(108 / 3) % 24) + 1].label = "SEER_13_" .. tostring(4)
    DOOR_STATE.frame = fd(108)
    MAP_CFG[13 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_门缝密封光", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(0, 8, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.4, 16, 0.4) }, 0.85, Enum.EasingStyle.Sine, fd(110))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(0, 8, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(0.2, 0.6, 0.2) }, 0.8, Enum.EasingStyle.Sine, fd(111))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(0, 8, 1) + Vector3.new(0, 8.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(112))
    local cfg5 = { room = ROOMS[((13 + 5) % 15) + 1], frame = 110, r = 1.0 }
    FRAMES[(math.floor(110 / 3) % 24) + 1].delay = fd(112)
    FRAMES[(math.floor(110 / 3) % 24) + 1].label = "SEER_13_" .. tostring(5)
    DOOR_STATE.frame = fd(110)
    MAP_CFG[13 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_左导轨", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(-9, 18, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(16, 0.6, 0.8) }, 0.85, Enum.EasingStyle.Quart, fd(112))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(-9, 18, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(9.6, 0.6, 0.5) }, 0.8, Enum.EasingStyle.Sine, fd(113))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(-9, 18, 1) + Vector3.new(0, 0.3, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(114))
    local cfg6 = { room = ROOMS[((13 + 6) % 15) + 1], frame = 112, r = 9.1 }
    FRAMES[(math.floor(112 / 3) % 24) + 1].delay = fd(114)
    FRAMES[(math.floor(112 / 3) % 24) + 1].label = "SEER_13_" .. tostring(6)
    DOOR_STATE.frame = fd(112)
    MAP_CFG[13 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_右导轨", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal, Color = PLAT, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(9, 18, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(16, 0.6, 0.8) }, 0.85, Enum.EasingStyle.Quart, fd(114))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(9, 18, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(9.6, 0.6, 0.5) }, 0.8, Enum.EasingStyle.Sine, fd(115))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(9, 18, 1) + Vector3.new(0, 0.3, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(116))
    local cfg7 = { room = ROOMS[((13 + 7) % 15) + 1], frame = 114, r = 9.1 }
    FRAMES[(math.floor(114 / 3) % 24) + 1].delay = fd(116)
    FRAMES[(math.floor(114 / 3) % 24) + 1].label = "SEER_13_" .. tostring(7)
    DOOR_STATE.frame = fd(114)
    MAP_CFG[13 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_开门完成指示", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Neon, Color = OKGREEN, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = OKGREEN, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(2, 2, 2) }, 0.85, Enum.EasingStyle.Bounce, fd(116))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 1)) * CFrame.Angles(0, -0.0, 0), Size = Vector3.new(1.2, 0.6, 1.2) }, 0.8, Enum.EasingStyle.Sine, fd(117))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(0, 21, 1) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(118))
    local cfg8 = { room = ROOMS[((13 + 8) % 15) + 1], frame = 116, r = 1.0 }
    FRAMES[(math.floor(116 / 3) % 24) + 1].delay = fd(118)
    FRAMES[(math.floor(116 / 3) % 24) + 1].label = "SEER_13_" .. tostring(8)
    DOOR_STATE.frame = fd(116)
    MAP_CFG[13 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = DOOR, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 32, 32) }, 0.9, Enum.EasingStyle.Bounce, fd(102))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = CYAN, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 16, 2, math.sin(a) * 16)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(102 + i))
        MAP_CFG[13 * 128 + i] = { r = 16, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 24, 0)), ICE, 48, 1.2, Vector3.new(3, 3, 3), fd(110))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = ICE, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 21, -16)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(114))
    MAP_CFG[13 * 256] = { room = ROOMS[((13 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(102 / 3) % 24) + 1].label = "MAP_13"
    DOOR_STATE.left = 16
    DOOR_STATE.right = 16
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 14 / 18 段
-- 传送动画 1/4·起点甲板 / 登舰平台 + 折跃核心蓄力, 人站台顶
local function seer_14_warpA(F, base)
    local c = base
    local p1 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板01", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-17.7, 12, 15.3)) * CFrame.Angles(0, -2.66, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Bounce, fd(112))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-17.7, 12, 15.3)) * CFrame.Angles(0, -2.66, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(113))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-17.7, 12, 15.3) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(114))
    local cfg1 = { room = ROOMS[((14 + 1) % 15) + 1], frame = 112, r = 23.4 }
    FRAMES[(math.floor(112 / 3) % 24) + 1].delay = fd(114)
    FRAMES[(math.floor(112 / 3) % 24) + 1].label = "SEER_14_" .. tostring(1)
    DOOR_STATE.frame = fd(112)
    MAP_CFG[14 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板02", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-24.8, 16, -1.8)) * CFrame.Angles(0, -3.445, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Back, fd(115))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-24.8, 16, -1.8)) * CFrame.Angles(0, -3.445, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(116))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-24.8, 16, -1.8) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(117))
    local cfg2 = { room = ROOMS[((14 + 2) % 15) + 1], frame = 115, r = 24.9 }
    FRAMES[(math.floor(115 / 3) % 24) + 1].delay = fd(117)
    FRAMES[(math.floor(115 / 3) % 24) + 1].label = "SEER_14_" .. tostring(2)
    DOOR_STATE.frame = fd(115)
    MAP_CFG[14 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板03", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Metal, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-14.8, 20, -22.4)) * CFrame.Angles(0, -4.231, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Sine, fd(118))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-14.8, 20, -22.4)) * CFrame.Angles(0, -4.231, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(119))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-14.8, 20, -22.4) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(120))
    local cfg3 = { room = ROOMS[((14 + 3) % 15) + 1], frame = 118, r = 26.8 }
    FRAMES[(math.floor(118 / 3) % 24) + 1].delay = fd(120)
    FRAMES[(math.floor(118 / 3) % 24) + 1].label = "SEER_14_" .. tostring(3)
    DOOR_STATE.frame = fd(118)
    MAP_CFG[14 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板04", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Glass, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(6.0, 24, -13.1)) * CFrame.Angles(0, -5.016, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Quart, fd(121))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(6.0, 24, -13.1)) * CFrame.Angles(0, -5.016, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(122))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(6.0, 24, -13.1) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(123))
    local cfg4 = { room = ROOMS[((14 + 4) % 15) + 1], frame = 121, r = 14.4 }
    FRAMES[(math.floor(121 / 3) % 24) + 1].delay = fd(123)
    FRAMES[(math.floor(121 / 3) % 24) + 1].label = "SEER_14_" .. tostring(4)
    DOOR_STATE.frame = fd(121)
    MAP_CFG[14 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板05", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Neon, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(23.0, 12, -6.0)) * CFrame.Angles(0, -5.802, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(124))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(23.0, 12, -6.0)) * CFrame.Angles(0, -5.802, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(125))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(23.0, 12, -6.0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(126))
    local cfg5 = { room = ROOMS[((14 + 5) % 15) + 1], frame = 124, r = 23.8 }
    FRAMES[(math.floor(124 / 3) % 24) + 1].delay = fd(126)
    FRAMES[(math.floor(124 / 3) % 24) + 1].label = "SEER_14_" .. tostring(5)
    DOOR_STATE.frame = fd(124)
    MAP_CFG[14 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板06", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(30.5, 16, 15.6)) * CFrame.Angles(0, -6.587, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Bounce, fd(127))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(30.5, 16, 15.6)) * CFrame.Angles(0, -6.587, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(128))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(30.5, 16, 15.6) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(129))
    local cfg6 = { room = ROOMS[((14 + 6) % 15) + 1], frame = 127, r = 34.3 }
    FRAMES[(math.floor(127 / 3) % 24) + 1].delay = fd(129)
    FRAMES[(math.floor(127 / 3) % 24) + 1].label = "SEER_14_" .. tostring(6)
    DOOR_STATE.frame = fd(127)
    MAP_CFG[14 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板07", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Metal, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(9.3, 20, 23.7)) * CFrame.Angles(0, -7.372, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Back, fd(130))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(9.3, 20, 23.7)) * CFrame.Angles(0, -7.372, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(131))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(9.3, 20, 23.7) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(132))
    local cfg7 = { room = ROOMS[((14 + 7) % 15) + 1], frame = 130, r = 25.5 }
    FRAMES[(math.floor(130 / 3) % 24) + 1].delay = fd(132)
    FRAMES[(math.floor(130 / 3) % 24) + 1].label = "SEER_14_" .. tostring(7)
    DOOR_STATE.frame = fd(130)
    MAP_CFG[14 * 16 + 7] = cfg7

    local p8 = put(F, {
        Name = "Seer_传送动画 1/4·起点甲板08", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -37, 0)),
        Material = Enum.Material.Glass, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e8 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g8 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(-7.8, 24, 30.8)) * CFrame.Angles(0, -8.158, 0), Size = Vector3.new(5, 6.5, 9) }, 0.85, Enum.EasingStyle.Sine, fd(133))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(-7.8, 24, 30.8)) * CFrame.Angles(0, -8.158, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(134))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(-7.8, 24, 30.8) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(135))
    local cfg8 = { room = ROOMS[((14 + 8) % 15) + 1], frame = 133, r = 31.8 }
    FRAMES[(math.floor(133 / 3) % 24) + 1].delay = fd(135)
    FRAMES[(math.floor(133 / 3) % 24) + 1].label = "SEER_14_" .. tostring(8)
    DOOR_STATE.frame = fd(133)
    MAP_CFG[14 * 16 + 8] = cfg8

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = HULL, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 32, 32) }, 0.9, Enum.EasingStyle.Bounce, fd(112))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = GOLD, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 16, 2, math.sin(a) * 16)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(112 + i))
        MAP_CFG[14 * 128 + i] = { r = 16, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 20, 0)), CYAN, 48, 1.2, Vector3.new(3, 3, 3), fd(120))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 17, -16)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(124))
    MAP_CFG[14 * 256] = { room = ROOMS[((14 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(112 / 3) % 24) + 1].label = "MAP_14"
    DOOR_STATE.left = 16
    DOOR_STATE.right = 12
end
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 15 / 18 段
-- 传送动画 2/4·折跃推进 / 三层折跃波 + 圣光尘 + 人逐帧被送过去
local function seer_15_warpB(F, base, destPos, landPos)
    local c = base
    local p1 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进01", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-26.8, 12, 8.0)) * CFrame.Angles(0, -2.85, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Back, fd(122))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-26.8, 12, 8.0)) * CFrame.Angles(0, -2.85, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(123))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-26.8, 12, 8.0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(124))
    local cfg1 = { room = ROOMS[((15 + 1) % 15) + 1], frame = 122, r = 28.0 }
    FRAMES[(math.floor(122 / 3) % 24) + 1].delay = fd(124)
    FRAMES[(math.floor(122 / 3) % 24) + 1].label = "SEER_15_" .. tostring(1)
    DOOR_STATE.frame = fd(122)
    MAP_CFG[15 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进02", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Metal, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-29.9, 16, -16.1)) * CFrame.Angles(0, -3.635, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Sine, fd(125))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-29.9, 16, -16.1)) * CFrame.Angles(0, -3.635, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(126))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-29.9, 16, -16.1) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(127))
    local cfg2 = { room = ROOMS[((15 + 2) % 15) + 1], frame = 125, r = 34.0 }
    FRAMES[(math.floor(125 / 3) % 24) + 1].delay = fd(127)
    FRAMES[(math.floor(125 / 3) % 24) + 1].label = "SEER_15_" .. tostring(2)
    DOOR_STATE.frame = fd(125)
    MAP_CFG[15 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进03", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Glass, Color = GALAXY, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-11.5, 20, -38.3)) * CFrame.Angles(0, -4.421, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Quart, fd(128))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-11.5, 20, -38.3)) * CFrame.Angles(0, -4.421, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(129))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-11.5, 20, -38.3) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(130))
    local cfg3 = { room = ROOMS[((15 + 3) % 15) + 1], frame = 128, r = 40.0 }
    FRAMES[(math.floor(128 / 3) % 24) + 1].delay = fd(130)
    FRAMES[(math.floor(128 / 3) % 24) + 1].label = "SEER_15_" .. tostring(3)
    DOOR_STATE.frame = fd(128)
    MAP_CFG[15 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进04", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(13.3, 24, -24.7)) * CFrame.Angles(0, -5.206, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(131))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(13.3, 24, -24.7)) * CFrame.Angles(0, -5.206, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(132))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(13.3, 24, -24.7) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(133))
    local cfg4 = { room = ROOMS[((15 + 4) % 15) + 1], frame = 131, r = 28.1 }
    FRAMES[(math.floor(131 / 3) % 24) + 1].delay = fd(133)
    FRAMES[(math.floor(131 / 3) % 24) + 1].label = "SEER_15_" .. tostring(4)
    DOOR_STATE.frame = fd(131)
    MAP_CFG[15 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进05", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Marble, Color = CYAN, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(32.6, 12, -9.8)) * CFrame.Angles(0, -5.992, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Bounce, fd(134))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(32.6, 12, -9.8)) * CFrame.Angles(0, -5.992, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(135))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(32.6, 12, -9.8) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(136))
    local cfg5 = { room = ROOMS[((15 + 5) % 15) + 1], frame = 134, r = 34.0 }
    FRAMES[(math.floor(134 / 3) % 24) + 1].delay = fd(136)
    FRAMES[(math.floor(134 / 3) % 24) + 1].label = "SEER_15_" .. tostring(5)
    DOOR_STATE.frame = fd(134)
    MAP_CFG[15 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进06", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Metal, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(35.2, 16, 19.0)) * CFrame.Angles(0, -6.777, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Back, fd(137))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(35.2, 16, 19.0)) * CFrame.Angles(0, -6.777, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(138))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(35.2, 16, 19.0) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(139))
    local cfg6 = { room = ROOMS[((15 + 6) % 15) + 1], frame = 137, r = 40.0 }
    FRAMES[(math.floor(137 / 3) % 24) + 1].delay = fd(139)
    FRAMES[(math.floor(137 / 3) % 24) + 1].label = "SEER_15_" .. tostring(6)
    DOOR_STATE.frame = fd(137)
    MAP_CFG[15 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_传送动画 2/4·折跃推进07", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Glass, Color = GALAXY, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = NEBULA, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(8.0, 20, 26.8)) * CFrame.Angles(0, -7.562, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Sine, fd(140))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(8.0, 20, 26.8)) * CFrame.Angles(0, -7.562, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(141))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(8.0, 20, 26.8) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(142))
    local cfg7 = { room = ROOMS[((15 + 7) % 15) + 1], frame = 140, r = 28.0 }
    FRAMES[(math.floor(140 / 3) % 24) + 1].delay = fd(142)
    FRAMES[(math.floor(140 / 3) % 24) + 1].label = "SEER_15_" .. tostring(7)
    DOOR_STATE.frame = fd(140)
    MAP_CFG[15 * 16 + 7] = cfg7

    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = CYAN, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 44, 44) }, 0.9, Enum.EasingStyle.Bounce, fd(122))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = ICE, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 22, 2, math.sin(a) * 22)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(122 + i))
        MAP_CFG[15 * 128 + i] = { r = 22, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 20, 0)), GALAXY, 48, 1.2, Vector3.new(3, 3, 3), fd(130))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 17, -22)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(134))
    MAP_CFG[15 * 256] = { room = ROOMS[((15 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(122 / 3) % 24) + 1].label = "MAP_15"
    DOOR_STATE.left = 22
    DOOR_STATE.right = 12
    local hrp = getHRP()
    if hrp then
        tw(hrp, { CFrame = CFrame.new(landPos, landPos + Vector3.new(0, 0, -1)) }, 2.0, Enum.EasingStyle.Back, 1.45)
    end
    for k = 0, 2 do
        local w = put(F, { Name = "SeerWave", Shape = Enum.PartType.Wedge, Size = Vector3.new(20, 1.2, 2), CFrame = CFrame.new(base + Vector3.new(0, 10 + k * 3, 14)), Material = Enum.Material.Neon, Color = k == 0 and CYAN or GOLD2, Transparency = 0.45 })
        tw(w, { CFrame = CFrame.new(base + Vector3.new(0, 10 + k * 3, -100)) }, 1.35, Enum.EasingStyle.Sine, 2.0 + k * 0.22)
    end
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local d = put(F, { Name = "SeerDust", Size = Vector3.new(2, 2, 12), CFrame = CFrame.new(base + Vector3.new(math.cos(a) * 18, 6 + (i % 3) * 4, 30)), Material = Enum.Material.Glass, Color = STEEL2, Transparency = 0.5 })
        tw(d, { CFrame = CFrame.new(base + Vector3.new(math.cos(a) * 18, 6 + (i % 3) * 4, -80)) }, 1.3, Enum.EasingStyle.Linear, 2.25 + i * 0.05)
    end
    FRAMES[15].label = "WARP_MOVE"
    DOOR_STATE.frame = fd(122)
end
    MAP_CFG[15 * 512 + 0] = { frame = 15 * 12 + 0, sky = SKY }
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 16 / 18 段
-- 传送动画 3/4·终点承台 / CanCollide=true 实体圆台 + 护栏, 人固定不掉
local function seer_16_warpC(L, destPos)
    local c = destPos
    local p1 = put(L, {
        Name = "Seer_承台·实心圆台", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = true,
    })
    local e1 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-19.9, 14, 5.0)) * CFrame.Angles(0, -3.04, 0), Size = Vector3.new(5, 44, 44) }, 0.85, Enum.EasingStyle.Sine, fd(132))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-19.9, 14, 5.0)) * CFrame.Angles(0, -3.04, 0), Size = Vector3.new(3.0, 0.6, 26.4) }, 0.8, Enum.EasingStyle.Sine, fd(133))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-19.9, 14, 5.0) + Vector3.new(0, 22.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(134))
    local cfg1 = { room = ROOMS[((16 + 1) % 15) + 1], frame = 132, r = 20.5 }
    FRAMES[(math.floor(132 / 3) % 24) + 1].delay = fd(134)
    FRAMES[(math.floor(132 / 3) % 24) + 1].label = "SEER_16_" .. tostring(1)
    DOOR_STATE.frame = fd(132)
    MAP_CFG[16 * 16 + 1] = cfg1

    local p2 = put(L, {
        Name = "Seer_护栏·实体01", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = GOLD, Transparency = 0.24,
        CanCollide = true,
    })
    local e2 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g2 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-20.2, 18, -13.4)) * CFrame.Angles(0, -3.825, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Quart, fd(135))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-20.2, 18, -13.4)) * CFrame.Angles(0, -3.825, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(136))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-20.2, 18, -13.4) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(137))
    local cfg2 = { room = ROOMS[((16 + 2) % 15) + 1], frame = 135, r = 24.2 }
    FRAMES[(math.floor(135 / 3) % 24) + 1].delay = fd(137)
    FRAMES[(math.floor(135 / 3) % 24) + 1].label = "SEER_16_" .. tostring(2)
    DOOR_STATE.frame = fd(135)
    MAP_CFG[16 * 16 + 2] = cfg2

    local p3 = put(L, {
        Name = "Seer_护栏·实体02", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = true,
    })
    local e3 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g3 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(-3.2, 22, -28.8)) * CFrame.Angles(0, -4.611, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Elastic, fd(138))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(-3.2, 22, -28.8)) * CFrame.Angles(0, -4.611, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(139))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(-3.2, 22, -28.8) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(140))
    local cfg3 = { room = ROOMS[((16 + 3) % 15) + 1], frame = 138, r = 29.0 }
    FRAMES[(math.floor(138 / 3) % 24) + 1].delay = fd(140)
    FRAMES[(math.floor(138 / 3) % 24) + 1].label = "SEER_16_" .. tostring(3)
    DOOR_STATE.frame = fd(138)
    MAP_CFG[16 * 16 + 3] = cfg3

    local p4 = put(L, {
        Name = "Seer_护栏·实体03", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = true,
    })
    local e4 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g4 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(12.6, 26, -12.5)) * CFrame.Angles(0, -5.396, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Bounce, fd(141))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(12.6, 26, -12.5)) * CFrame.Angles(0, -5.396, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(142))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(12.6, 26, -12.5) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(143))
    local cfg4 = { room = ROOMS[((16 + 4) % 15) + 1], frame = 141, r = 17.7 }
    FRAMES[(math.floor(141 / 3) % 24) + 1].delay = fd(143)
    FRAMES[(math.floor(141 / 3) % 24) + 1].label = "SEER_16_" .. tostring(4)
    DOOR_STATE.frame = fd(141)
    MAP_CFG[16 * 16 + 4] = cfg4

    local p5 = put(L, {
        Name = "Seer_护栏·实体04", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Metal, Color = HULL, Transparency = 0.24,
        CanCollide = true,
    })
    local e5 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(25.9, 14, 0.4)) * CFrame.Angles(0, -6.182, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Back, fd(144))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(25.9, 14, 0.4)) * CFrame.Angles(0, -6.182, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(145))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(25.9, 14, 0.4) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(146))
    local cfg5 = { room = ROOMS[((16 + 5) % 15) + 1], frame = 144, r = 25.9 }
    FRAMES[(math.floor(144 / 3) % 24) + 1].delay = fd(146)
    FRAMES[(math.floor(144 / 3) % 24) + 1].label = "SEER_16_" .. tostring(5)
    DOOR_STATE.frame = fd(144)
    MAP_CFG[16 * 16 + 5] = cfg5

    local p6 = put(L, {
        Name = "Seer_护栏·实体05", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = GOLD, Transparency = 0.24,
        CanCollide = true,
    })
    local e6 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g6 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(24.8, 18, 23.2)) * CFrame.Angles(0, -6.967, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Sine, fd(147))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(24.8, 18, 23.2)) * CFrame.Angles(0, -6.967, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(148))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(24.8, 18, 23.2) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(149))
    local cfg6 = { room = ROOMS[((16 + 6) % 15) + 1], frame = 147, r = 34.0 }
    FRAMES[(math.floor(147 / 3) % 24) + 1].delay = fd(149)
    FRAMES[(math.floor(147 / 3) % 24) + 1].label = "SEER_16_" .. tostring(6)
    DOOR_STATE.frame = fd(147)
    MAP_CFG[16 * 16 + 6] = cfg6

    local p7 = put(L, {
        Name = "Seer_护栏·实体06", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = true,
    })
    local e7 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g7 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(2.0, 22, 22.9)) * CFrame.Angles(0, -7.752, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Quart, fd(150))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(2.0, 22, 22.9)) * CFrame.Angles(0, -7.752, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(151))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(2.0, 22, 22.9) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(152))
    local cfg7 = { room = ROOMS[((16 + 7) % 15) + 1], frame = 150, r = 23.0 }
    FRAMES[(math.floor(150 / 3) % 24) + 1].delay = fd(152)
    FRAMES[(math.floor(150 / 3) % 24) + 1].label = "SEER_16_" .. tostring(7)
    DOOR_STATE.frame = fd(150)
    MAP_CFG[16 * 16 + 7] = cfg7

    local p8 = put(L, {
        Name = "Seer_护栏·实体07", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Marble, Color = PLAT, Transparency = 0.24,
        CanCollide = true,
    })
    local e8 = put(L, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g8 = put(L, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p8.CFrame, Material = Enum.Material.Neon, Color = PLAT, Transparency = 0.42 })
    tw(p8, { CFrame = CFrame.new(c + Vector3.new(-16.4, 26, 23.2)) * CFrame.Angles(0, -8.538, 0), Size = Vector3.new(1.8, 9, 7) }, 0.85, Enum.EasingStyle.Elastic, fd(153))
    tw(e8, { CFrame = CFrame.new(c + Vector3.new(-16.4, 26, 23.2)) * CFrame.Angles(0, -8.538, 0), Size = Vector3.new(1.1, 0.6, 4.2) }, 0.8, Enum.EasingStyle.Sine, fd(154))
    tw(g8, { CFrame = CFrame.new(c + Vector3.new(-16.4, 26, 23.2) + Vector3.new(0, 4.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(155))
    local cfg8 = { room = ROOMS[((16 + 8) % 15) + 1], frame = 153, r = 28.4 }
    FRAMES[(math.floor(153 / 3) % 24) + 1].delay = fd(155)
    FRAMES[(math.floor(153 / 3) % 24) + 1].label = "SEER_16_" .. tostring(8)
    DOOR_STATE.frame = fd(153)
    MAP_CFG[16 * 16 + 8] = cfg8

    local deck = put(L, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = HULL, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 40, 40) }, 0.9, Enum.EasingStyle.Bounce, fd(132))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(L, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = GOLD, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 20, 2, math.sin(a) * 20)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(132 + i))
        MAP_CFG[16 * 128 + i] = { r = 20, a = a, deck = "solid" }
    end
    lamp(L, CFrame.new(c + Vector3.new(0, 22, 0)), ICE, 48, 1.2, Vector3.new(3, 3, 3), fd(140))
    local sign = put(L, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = ICE, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 19, -20)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(144))
    MAP_CFG[16 * 256] = { room = ROOMS[((16 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(132 / 3) % 24) + 1].label = "MAP_16"
    DOOR_STATE.left = 20
    DOOR_STATE.right = 14
end
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 17 / 18 段
-- 传送动画 4/4·落地余韵 / 双层涟漪 余烬 压边石 星屑 光棱 / 可消失回环
local function seer_17_warpD(F, base, destPos)
    local c = destPos
    local p1 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵01", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -30, 0)),
        Material = Enum.Material.Glass, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e1 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g1 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p1.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p1, { CFrame = CFrame.new(c + Vector3.new(-27.9, 4, 3.5)) * CFrame.Angles(0, -3.23, 0), Size = Vector3.new(3, 2.0, 6) }, 0.85, Enum.EasingStyle.Quart, fd(142))
    tw(e1, { CFrame = CFrame.new(c + Vector3.new(-27.9, 4, 3.5)) * CFrame.Angles(0, -3.23, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(143))
    tw(g1, { CFrame = CFrame.new(c + Vector3.new(-27.9, 4, 3.5) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(144))
    local cfg1 = { room = ROOMS[((17 + 1) % 15) + 1], frame = 142, r = 28.1 }
    FRAMES[(math.floor(142 / 3) % 24) + 1].delay = fd(144)
    FRAMES[(math.floor(142 / 3) % 24) + 1].label = "SEER_17_" .. tostring(1)
    DOOR_STATE.frame = fd(142)
    MAP_CFG[17 * 16 + 1] = cfg1

    local p2 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵02", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -31, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e2 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g2 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p2.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p2, { CFrame = CFrame.new(c + Vector3.new(-21.8, 8, -20.1)) * CFrame.Angles(0, -4.015, 0), Size = Vector3.new(5, 3.5, 9) }, 0.85, Enum.EasingStyle.Elastic, fd(145))
    tw(e2, { CFrame = CFrame.new(c + Vector3.new(-21.8, 8, -20.1)) * CFrame.Angles(0, -4.015, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(146))
    tw(g2, { CFrame = CFrame.new(c + Vector3.new(-21.8, 8, -20.1) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(147))
    local cfg2 = { room = ROOMS[((17 + 2) % 15) + 1], frame = 145, r = 29.7 }
    FRAMES[(math.floor(145 / 3) % 24) + 1].delay = fd(147)
    FRAMES[(math.floor(145 / 3) % 24) + 1].label = "SEER_17_" .. tostring(2)
    DOOR_STATE.frame = fd(145)
    MAP_CFG[17 * 16 + 2] = cfg2

    local p3 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵03", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -32, 0)),
        Material = Enum.Material.Marble, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e3 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g3 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p3.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p3, { CFrame = CFrame.new(c + Vector3.new(3.5, 12, -33.8)) * CFrame.Angles(0, -4.801, 0), Size = Vector3.new(7, 5.0, 12) }, 0.85, Enum.EasingStyle.Bounce, fd(148))
    tw(e3, { CFrame = CFrame.new(c + Vector3.new(3.5, 12, -33.8)) * CFrame.Angles(0, -4.801, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(149))
    tw(g3, { CFrame = CFrame.new(c + Vector3.new(3.5, 12, -33.8) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(150))
    local cfg3 = { room = ROOMS[((17 + 3) % 15) + 1], frame = 148, r = 34.0 }
    FRAMES[(math.floor(148 / 3) % 24) + 1].delay = fd(150)
    FRAMES[(math.floor(148 / 3) % 24) + 1].label = "SEER_17_" .. tostring(3)
    DOOR_STATE.frame = fd(148)
    MAP_CFG[17 * 16 + 3] = cfg3

    local p4 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵04", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -33, 0)),
        Material = Enum.Material.Metal, Color = GALAXY, Transparency = 0.24,
        CanCollide = false,
    })
    local e4 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.5 })
    local g4 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p4.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.42 })
    tw(p4, { CFrame = CFrame.new(c + Vector3.new(21.5, 16, -12.0)) * CFrame.Angles(0, -5.586, 0), Size = Vector3.new(3, 6.5, 6) }, 0.85, Enum.EasingStyle.Back, fd(151))
    tw(e4, { CFrame = CFrame.new(c + Vector3.new(21.5, 16, -12.0)) * CFrame.Angles(0, -5.586, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(152))
    tw(g4, { CFrame = CFrame.new(c + Vector3.new(21.5, 16, -12.0) + Vector3.new(0, 3.2, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(153))
    local cfg4 = { room = ROOMS[((17 + 4) % 15) + 1], frame = 151, r = 24.6 }
    FRAMES[(math.floor(151 / 3) % 24) + 1].delay = fd(153)
    FRAMES[(math.floor(151 / 3) % 24) + 1].label = "SEER_17_" .. tostring(4)
    DOOR_STATE.frame = fd(151)
    MAP_CFG[17 * 16 + 4] = cfg4

    local p5 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵05", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -34, 0)),
        Material = Enum.Material.Glass, Color = GOLD2, Transparency = 0.24,
        CanCollide = false,
    })
    local e5 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.5 })
    local g5 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p5.CFrame, Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.42 })
    tw(p5, { CFrame = CFrame.new(c + Vector3.new(33.9, 4, 9.0)) * CFrame.Angles(0, -6.372, 0), Size = Vector3.new(5, 2.0, 9) }, 0.85, Enum.EasingStyle.Sine, fd(154))
    tw(e5, { CFrame = CFrame.new(c + Vector3.new(33.9, 4, 9.0)) * CFrame.Angles(0, -6.372, 0), Size = Vector3.new(3.0, 0.6, 5.4) }, 0.8, Enum.EasingStyle.Sine, fd(155))
    tw(g5, { CFrame = CFrame.new(c + Vector3.new(33.9, 4, 9.0) + Vector3.new(0, 1.0, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(156))
    local cfg5 = { room = ROOMS[((17 + 5) % 15) + 1], frame = 154, r = 35.1 }
    FRAMES[(math.floor(154 / 3) % 24) + 1].delay = fd(156)
    FRAMES[(math.floor(154 / 3) % 24) + 1].label = "SEER_17_" .. tostring(5)
    DOOR_STATE.frame = fd(154)
    MAP_CFG[17 * 16 + 5] = cfg5

    local p6 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵06", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -35, 0)),
        Material = Enum.Material.Neon, Color = ICE, Transparency = 0.24,
        CanCollide = false,
    })
    local e6 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.5 })
    local g6 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p6.CFrame, Material = Enum.Material.Neon, Color = ICE, Transparency = 0.42 })
    tw(p6, { CFrame = CFrame.new(c + Vector3.new(25.7, 8, 36.7)) * CFrame.Angles(0, -7.157, 0), Size = Vector3.new(7, 3.5, 12) }, 0.85, Enum.EasingStyle.Quart, fd(157))
    tw(e6, { CFrame = CFrame.new(c + Vector3.new(25.7, 8, 36.7)) * CFrame.Angles(0, -7.157, 0), Size = Vector3.new(4.2, 0.6, 7.2) }, 0.8, Enum.EasingStyle.Sine, fd(158))
    tw(g6, { CFrame = CFrame.new(c + Vector3.new(25.7, 8, 36.7) + Vector3.new(0, 1.8, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(159))
    local cfg6 = { room = ROOMS[((17 + 6) % 15) + 1], frame = 157, r = 44.8 }
    FRAMES[(math.floor(157 / 3) % 24) + 1].delay = fd(159)
    FRAMES[(math.floor(157 / 3) % 24) + 1].label = "SEER_17_" .. tostring(6)
    DOOR_STATE.frame = fd(157)
    MAP_CFG[17 * 16 + 6] = cfg6

    local p7 = put(F, {
        Name = "Seer_传送动画 4/4·落地余韵07", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -36, 0)),
        Material = Enum.Material.Marble, Color = HULL, Transparency = 0.24,
        CanCollide = false,
    })
    local e7 = put(F, { Name = "SeerEdge", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = GALAXY, Transparency = 0.5 })
    local g7 = put(F, { Name = "SeerNode", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = p7.CFrame, Material = Enum.Material.Neon, Color = HULL, Transparency = 0.42 })
    tw(p7, { CFrame = CFrame.new(c + Vector3.new(-2.5, 12, 33.9)) * CFrame.Angles(0, -7.942, 0), Size = Vector3.new(3, 5.0, 6) }, 0.85, Enum.EasingStyle.Elastic, fd(160))
    tw(e7, { CFrame = CFrame.new(c + Vector3.new(-2.5, 12, 33.9)) * CFrame.Angles(0, -7.942, 0), Size = Vector3.new(1.8, 0.6, 3.6) }, 0.8, Enum.EasingStyle.Sine, fd(161))
    tw(g7, { CFrame = CFrame.new(c + Vector3.new(-2.5, 12, 33.9) + Vector3.new(0, 2.5, 0)), Size = Vector3.new(1.6, 1.6, 1.6) }, 0.8, Enum.EasingStyle.Elastic, fd(162))
    local cfg7 = { room = ROOMS[((17 + 7) % 15) + 1], frame = 160, r = 34.0 }
    FRAMES[(math.floor(160 / 3) % 24) + 1].delay = fd(162)
    FRAMES[(math.floor(160 / 3) % 24) + 1].label = "SEER_17_" .. tostring(7)
    DOOR_STATE.frame = fd(160)
    MAP_CFG[17 * 16 + 7] = cfg7
    local deck = put(F, { Name = "SeerMapDeck", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -26, 0)), Material = Enum.Material.Metal, Color = GOLD2, CanCollide = true, Transparency = 0.16 })
    tw(deck, { CFrame = CFrame.new(c + Vector3.new(0, -2, 0)), Size = Vector3.new(2, 52, 52) }, 0.9, Enum.EasingStyle.Bounce, fd(142))
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local rail = put(F, { Name = "SeerMapRail", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c), Material = Enum.Material.Metal, Color = ICE, CanCollide = true, Transparency = 0.3 })
        tw(rail, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 26, 2, math.sin(a) * 26)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(3, 1, 8) }, 0.8, Enum.EasingStyle.Sine, fd(142 + i))
        MAP_CFG[17 * 128 + i] = { r = 26, a = a, deck = "solid" }
    end
    lamp(F, CFrame.new(c + Vector3.new(0, 12, 0)), HULL, 48, 1.2, Vector3.new(3, 3, 3), fd(150))
    local sign = put(F, { Name = "SeerMapSign", Shape = Enum.PartType.Block, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(c + Vector3.new(0, -10, 0)), Material = Enum.Material.Neon, Color = HULL, Transparency = 0.38 })
    tw(sign, { CFrame = CFrame.new(c + Vector3.new(0, 9, -26)), Size = Vector3.new(9, 2, 0.8) }, 0.8, Enum.EasingStyle.Back, fd(154))
    MAP_CFG[17 * 256] = { room = ROOMS[((17 - 5) % 15) + 1], sky = SKY, solid = true }
    FRAMES[(math.floor(142 / 3) % 24) + 1].label = "MAP_17"
    DOOR_STATE.left = 26
    DOOR_STATE.right = 4
    for ring = 0, 1 do
        for i = 0, 7 do
            local a = (i / 8) * math.pi * 2 + ring * 0.39
            local p = put(F, { Name = "SeerEcho", Shape = Enum.PartType.Wedge, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(destPos + Vector3.new(0, -1, 0)), Material = Enum.Material.Metal, Color = ring == 0 and GOLD or GOLD2, Transparency = 0.55 })
            tw(p, { CFrame = CFrame.new(destPos + Vector3.new(math.cos(a) * (18 + ring * 10), -1, math.sin(a) * (18 + ring * 10))) * CFrame.Angles(0, -a, 0), Size = Vector3.new(4, 1.5, 6) }, 0.8, Enum.EasingStyle.Elastic, 3.25 + i * 0.03 + ring * 0.12)
        end
    end
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local p = put(F, { Name = "SeerEmber", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(destPos + Vector3.new(math.cos(a) * 20, 0, math.sin(a) * 20)), Material = Enum.Material.Neon, Color = GOLD2, Transparency = 0.45 })
        tw(p, { CFrame = CFrame.new(destPos + Vector3.new(math.cos(a) * 26, 24 + (i % 4) * 5, math.sin(a) * 26)) * CFrame.Angles(0, a, 0), Size = Vector3.new(2, 2, 2) }, 1.05, Enum.EasingStyle.Sine, 2.8 + i * 0.05)
    end
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local s = put(F, { Name = "SeerStar", Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(destPos + Vector3.new(0, 16, 0)), Material = Enum.Material.Neon, Color = i % 2 == 0 and ICE or HULL, Transparency = 0.35 })
        tw(s, { CFrame = CFrame.new(destPos + Vector3.new(math.cos(a) * 24, 30 + (i % 3) * 6, math.sin(a) * 24)), Size = Vector3.new(1.8, 1.8, 1.8) }, 0.8, Enum.EasingStyle.Elastic, 3.0 + i * 0.06)
    end
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- 代号: 赛尔号 SE-A015 | 第 18 / 18 段
-- 总调度与自动启动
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
    if not homeBase then homeBase = hrp.CFrame.Position end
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



        hrp.CFrame = CFrame.new(startPos, startPos + Vector3.new(0, 0, -1))
    end)
    seer_05_galaxy(fxFolder, base)
    seer_06_hull(fxFolder, base)
    seer_07_armor(fxFolder, base)
    seer_08_thrust(fxFolder, base)
    seer_09_bridge(fxFolder, base)
    seer_10_reactor(fxFolder, base)
    seer_11_rooms(fxFolder, base)
    seer_12_doorA(fxFolder, base)
    seer_13_doorB(fxFolder, base)




    seer_14_warpA(fxFolder, base)
    seer_15_warpB(fxFolder, base, destPos, landPos)
    seer_16_warpC(landFolder, destPos)
    seer_17_warpD(fxFolder, base, destPos)
    pcall(function()
        local anchor = Instance.new("Part")
        anchor.Name = "LandTimer"
        anchor.Anchored = true
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.Size = Vector3.new(0.2, 0.2, 0.2)




        anchor.Parent = fxFolder
        local done = TweenService:Create(anchor, TweenInfo.new(0.01, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 3.55), { Size = Vector3.new(0.4, 0.4, 0.4) })
        if done.Completed then
            pcall(function()
                done.Completed:Connect(function()
                    if state == "shown" then releasePlayer(getHRP(), getHum()) end
                end)
            end)
        end
        done:Play()
    end)
end



pcall(function()
    if playTransit then playTransit() end
end)












local CFG_18_0 = { seg = 18, idx = 0, sky = SKY, step = 0 * FRAME_STEP }
local CFG_18_1 = { seg = 18, idx = 1, sky = SKY, step = 1 * FRAME_STEP }
local CFG_18_2 = { seg = 18, idx = 2, sky = SKY, step = 2 * FRAME_STEP }
local CFG_18_3 = { seg = 18, idx = 3, sky = SKY, step = 3 * FRAME_STEP }
local CFG_18_4 = { seg = 18, idx = 4, sky = SKY, step = 4 * FRAME_STEP }
local CFG_18_5 = { seg = 18, idx = 5, sky = SKY, step = 5 * FRAME_STEP }
local CFG_18_6 = { seg = 18, idx = 6, sky = SKY, step = 6 * FRAME_STEP }
local CFG_18_7 = { seg = 18, idx = 7, sky = SKY, step = 7 * FRAME_STEP }
local CFG_18_8 = { seg = 18, idx = 8, sky = SKY, step = 8 * FRAME_STEP }
local CFG_18_9 = { seg = 18, idx = 9, sky = SKY, step = 9 * FRAME_STEP }
local CFG_18_10 = { seg = 18, idx = 10, sky = SKY, step = 10 * FRAME_STEP }
local CFG_18_11 = { seg = 18, idx = 11, sky = SKY, step = 11 * FRAME_STEP }
local CFG_18_12 = { seg = 18, idx = 12, sky = SKY, step = 12 * FRAME_STEP }
local CFG_18_13 = { seg = 18, idx = 13, sky = SKY, step = 13 * FRAME_STEP }
local CFG_18_14 = { seg = 18, idx = 14, sky = SKY, step = 14 * FRAME_STEP }
local CFG_18_15 = { seg = 18, idx = 15, sky = SKY, step = 15 * FRAME_STEP }
local CFG_18_16 = { seg = 18, idx = 16, sky = SKY, step = 16 * FRAME_STEP }
local CFG_18_17 = { seg = 18, idx = 17, sky = SKY, step = 17 * FRAME_STEP }
local CFG_18_18 = { seg = 18, idx = 18, sky = SKY, step = 18 * FRAME_STEP }
local CFG_18_19 = { seg = 18, idx = 19, sky = SKY, step = 19 * FRAME_STEP }
local CFG_18_20 = { seg = 18, idx = 20, sky = SKY, step = 20 * FRAME_STEP }
local CFG_18_21 = { seg = 18, idx = 21, sky = SKY, step = 21 * FRAME_STEP }
local CFG_18_22 = { seg = 18, idx = 22, sky = SKY, step = 22 * FRAME_STEP }
local CFG_18_23 = { seg = 18, idx = 23, sky = SKY, step = 23 * FRAME_STEP }
local CFG_18_24 = { seg = 18, idx = 24, sky = SKY, step = 24 * FRAME_STEP }
local CFG_18_25 = { seg = 18, idx = 25, sky = SKY, step = 25 * FRAME_STEP }
local CFG_18_26 = { seg = 18, idx = 26, sky = SKY, step = 26 * FRAME_STEP }
local CFG_18_27 = { seg = 18, idx = 27, sky = SKY, step = 27 * FRAME_STEP }
local CFG_18_28 = { seg = 18, idx = 28, sky = SKY, step = 28 * FRAME_STEP }
local CFG_18_29 = { seg = 18, idx = 29, sky = SKY, step = 29 * FRAME_STEP }
local CFG_18_30 = { seg = 18, idx = 30, sky = SKY, step = 30 * FRAME_STEP }
local CFG_18_31 = { seg = 18, idx = 31, sky = SKY, step = 31 * FRAME_STEP }
local CFG_18_32 = { seg = 18, idx = 32, sky = SKY, step = 32 * FRAME_STEP }
local CFG_18_33 = { seg = 18, idx = 33, sky = SKY, step = 33 * FRAME_STEP }
local CFG_18_34 = { seg = 18, idx = 34, sky = SKY, step = 34 * FRAME_STEP }
local CFG_18_35 = { seg = 18, idx = 35, sky = SKY, step = 35 * FRAME_STEP }
local CFG_18_36 = { seg = 18, idx = 36, sky = SKY, step = 36 * FRAME_STEP }
local CFG_18_37 = { seg = 18, idx = 37, sky = SKY, step = 37 * FRAME_STEP }
local CFG_18_38 = { seg = 18, idx = 38, sky = SKY, step = 38 * FRAME_STEP }
local CFG_18_39 = { seg = 18, idx = 39, sky = SKY, step = 39 * FRAME_STEP }
local CFG_18_40 = { seg = 18, idx = 40, sky = SKY, step = 40 * FRAME_STEP }
local CFG_18_41 = { seg = 18, idx = 41, sky = SKY, step = 41 * FRAME_STEP }
local CFG_18_42 = { seg = 18, idx = 42, sky = SKY, step = 42 * FRAME_STEP }
local CFG_18_43 = { seg = 18, idx = 43, sky = SKY, step = 43 * FRAME_STEP }
local CFG_18_44 = { seg = 18, idx = 44, sky = SKY, step = 44 * FRAME_STEP }
local CFG_18_45 = { seg = 18, idx = 45, sky = SKY, step = 45 * FRAME_STEP }
local CFG_18_46 = { seg = 18, idx = 46, sky = SKY, step = 46 * FRAME_STEP }
local CFG_18_47 = { seg = 18, idx = 47, sky = SKY, step = 47 * FRAME_STEP }
local CFG_18_48 = { seg = 18, idx = 48, sky = SKY, step = 48 * FRAME_STEP }
local CFG_18_49 = { seg = 18, idx = 49, sky = SKY, step = 49 * FRAME_STEP }
local CFG_18_50 = { seg = 18, idx = 50, sky = SKY, step = 50 * FRAME_STEP }
local CFG_18_51 = { seg = 18, idx = 51, sky = SKY, step = 51 * FRAME_STEP }
local CFG_18_52 = { seg = 18, idx = 52, sky = SKY, step = 52 * FRAME_STEP }
local CFG_18_53 = { seg = 18, idx = 53, sky = SKY, step = 53 * FRAME_STEP }
local CFG_18_54 = { seg = 18, idx = 54, sky = SKY, step = 54 * FRAME_STEP }
local CFG_18_55 = { seg = 18, idx = 55, sky = SKY, step = 55 * FRAME_STEP }
-- >>>>>>>>>> 第 18 段结束 / 全部完成 <<<<<<<<<<
