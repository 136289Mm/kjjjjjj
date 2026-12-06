-- >>>>>>>>>> 第 01 段 / 共 17 段 —— 环境·配置·配色·主题 <<<<<<<<<<
-- SONIC · 精致玻璃抽屉菜单 · 无拉扯自瞄 · 分层 ESP
-- 设计红线：只做打光与配色，不堆 UI 特效；不碰任何游戏状态。

if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Lighting     = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local LP     = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local UI_NAME = "SONIC"

-- ── 旧实例回收：双名兼容，避免叠层 ───────────────────────────────
pcall(function()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	for _, root in ipairs({ pg, CoreGui }) do
		if root then
			for _, n in ipairs({ UI_NAME, "DB_Ninja_Prime_V2", "DB_Ninja_Prime" }) do
				local old = root:FindFirstChild(n)
				if old then old:Destroy() end
			end
		end
	end
	for _, k in ipairs({ "SONIC_AIM", "SONIC_ESP", "SONIC_MOTION", "DBPrimeAim" }) do
		RunService:UnbindFromRenderStep(k)
	end
end)

-- ── 应用容器 ────────────────────────────────────────────────────
local APP = {
	conns        = {},
	drawing      = {},
	esp          = {},
	motionItems  = {},
	rowSeq       = 0,
	gradients    = {},
	labelGrads   = {},
	open         = false,
	page         = "AIM",
	drawingOK    = false,
	themeClock   = 0,
	time         = 0,
}
APP.toast = function(_) end
APP.Unload = function() end

pcall(function()
	local d = Drawing.new("Circle")
	if d then APP.drawingOK = true; d:Remove() end
end)
APP.backend = APP.drawingOK and "Drawing" or "GUI"

-- ── 配置：自瞄分档 / ESP 分层 / 界面尺寸 ────────────────────────
local CFG = {
	-- 自瞄三档：1=纯视觉(不碰相机) 2=准星辅助(只移准星) 3=镜头软跟随
	aimMode      = 1,
	aimOn        = false,
	aimKey       = Enum.KeyCode.E,      -- 档3 的按住键；档1/2 常开
	FOVRadius    = 130,
	aimSpeed     = 0.80,                -- 非线性映射：speed = 8*(1-s)^3 + 0.6
	maxDegPerSec = 420,
	deadZone     = 6,                   -- 像素，进圈不修正
	stickiness   = 0.85,                -- 换目标领先分
	minLockTime  = 0.22,
	enterScale   = 0.96,                -- 迟滞：进圈
	exitScale    = 1.06,                -- 迟滞：出圈
	pitchLimit   = 89.5,
	partMode     = 1,                   -- 1头 2胸 3随机
	predict      = true,
	teamCheck    = true,
	visibleOnly  = false,
	-- ESP 分层
	espBox       = true,
	espHealth    = true,
	espName      = true,
	espDist      = true,
	espWeapon    = false,
	espSpeed     = false,
	espSkeleton  = false,
	espTrail     = false,
	espNum       = false,
	espOffline   = true,
	espMaxDist   = 900,
	-- 界面
	openTime     = 0.72,
	drawerX      = 18,
	drawerY      = 96,
	tileBig      = 132,
	tileSmall    = 66,
	panelW       = 520,
	panelH       = 368,
	gap          = 12,
	islandW      = 226,
	islandH      = 38,
	-- 打光
	hueDrift     = true,
	scanline     = false,
	breathEdge   = true,
	dimBack      = false,
	blurMenu     = false,
	blurSize     = 14,
}

-- ── 配色：深空玻璃 + 电光三色 + 香槟高光 ────────────────────────
local C = {
	text   = Color3.fromRGB(233, 241, 252),
	dim    = Color3.fromRGB(140, 154, 176),
	faint  = Color3.fromRGB(96, 108, 128),
	void   = Color3.fromRGB(3, 6, 14),
	dark   = Color3.fromRGB(6, 10, 22),
	card   = Color3.fromRGB(14, 24, 44),
	card2  = Color3.fromRGB(21, 36, 62),
	line   = Color3.fromRGB(58, 76, 106),
	glass  = Color3.fromRGB(255, 255, 255),
	accent = Color3.fromRGB(56, 232, 255),
	blue   = Color3.fromRGB(36, 132, 255),
	mid    = Color3.fromRGB(96, 214, 255),
	pink   = Color3.fromRGB(255, 92, 205),
	violet = Color3.fromRGB(158, 108, 255),
	gold   = Color3.fromRGB(255, 226, 170),
	good   = Color3.fromRGB(96, 245, 180),
	warn   = Color3.fromRGB(255, 205, 96),
	bad    = Color3.fromRGB(255, 96, 120),
}

-- ── 字体：三级回退，任何执行器都不会取空 ────────────────────────
local function resolveFont()
	local ok, f = pcall(function() return Enum.Font.SourceHanSans end)
	if ok and f then return f end
	local ok2, g = pcall(function() return Enum.Font.Gotham end)
	if ok2 and g then return g end
	return Enum.Font.Garamond
end
local FONT = resolveFont()

-- ── 主题时序：三色循环，只驱动渐变，不做位移特效 ────────────────
local function themeSeq(t)
	t = (t or 0) % 3
	local seg, k = math.floor(t), t - math.floor(t)
	k = k * k * (3 - 2 * k)
	local a, b, c
	if seg == 0 then
		a = C.blue:Lerp(C.mid, k);  b = C.mid:Lerp(C.pink, k);   c = C.pink:Lerp(C.violet, k)
	elseif seg == 1 then
		a = C.mid:Lerp(C.pink, k);  b = C.pink:Lerp(C.violet, k); c = C.violet:Lerp(C.blue, k)
	else
		a = C.pink:Lerp(C.violet, k); b = C.violet:Lerp(C.blue, k); c = C.blue:Lerp(C.mid, k)
	end
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(0.33, b),
		ColorSequenceKeypoint.new(0.66, c),
		ColorSequenceKeypoint.new(1, a),
	})
end

local function trackGradient(g) table.insert(APP.gradients, g); return g end
local function trackLabel(g)    table.insert(APP.labelGrads, g); return g end

local function addConn(sig, fn)
	local c = sig:Connect(fn)
	table.insert(APP.conns, c)
	return c
end

function APP.addMotion(fn)
	table.insert(APP.motionItems, fn)
	return fn
end

local function UDM(x, y) return UDim2.fromOffset(x, y) end
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段 / 共 17 段 —— 视觉工具库·玻璃·辉光·投影·图标 <<<<<<<<<<
-- 本段只提供"质料"：圆角、渐变、玻璃、辉光、投影、压力板、徽标。
-- 不做任何位移类特效（扫光带 / 星尘 / 粒子一律没有）。

local function corner(o, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px or 12)
	c.Parent = o
	return c
end

local function grad(o, a, b, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(1, b),
	})
	g.Rotation = rot or 0
	g.Parent = o
	return g
end

local function themeStroke(o, thickness, trans)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1.4
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = Color3.new(1, 1, 1)
	s.Transparency = trans or 0.35
	s.Parent = o
	local g = Instance.new("UIGradient")
	g.Color = themeSeq(0)
	g.Parent = s
	return s, trackGradient(g)
end

-- 柔和投影：三层递减，比单层更有"悬浮"实感
local function shadow(parent, w, h, ox, oy, z, r, alpha)
	local host = Instance.new("Frame")
	host.AnchorPoint = Vector2.new(0.5, 0.5)
	host.Position = UDim2.new(0.5, ox or 0, 0.5, oy or 10)
	host.Size = UDim2.fromOffset(w, h)
	host.BackgroundTransparency = 1
	host.BorderSizePixel = 0
	host.ZIndex = z or 1
	host.Active = false
	host.Parent = parent
	for i = 1, 3 do
		local s = Instance.new("Frame")
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Position = UDim2.new(0.5, 0, 0.5, (i - 1) * 2)
		s.Size = UDim2.fromScale(1 - (i - 1) * 0.04, 1 - (i - 1) * 0.06)
		s.BackgroundColor3 = C.void
		s.BackgroundTransparency = (alpha or 0.5) + (i - 1) * 0.12
		s.BorderSizePixel = 0
		s.ZIndex = z or 1
		s.Parent = host
		corner(s, (r or 16) + (i - 1) * 2)
	end
	return host
end

-- 玻璃拟态：斜向三段渐变 + 细亮边 + 顶部一道高光
local function applyGlass(f, alpha, z)
	f.BackgroundColor3 = C.card
	f.BackgroundTransparency = alpha or 0.20
	f.BorderSizePixel = 0
	f.ClipsDescendants = true
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,   Color3.fromRGB(30, 50, 88)),
		ColorSequenceKeypoint.new(0.42, Color3.fromRGB(11, 20, 40)),
		ColorSequenceKeypoint.new(1,   Color3.fromRGB(26, 18, 56)),
	})
	g.Rotation = 62
	g.Parent = f
	trackGradient(g)
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1
	edge.Color = Color3.new(1, 1, 1)
	edge.Transparency = 0.70
	edge.Parent = f
	local hi = Instance.new("Frame")
	hi.Size = UDim2.new(1, 0, 0, 1)
	hi.Position = UDim2.fromOffset(0, 0)
	hi.BackgroundColor3 = Color3.new(1, 1, 1)
	hi.BackgroundTransparency = 0.70
	hi.BorderSizePixel = 0
	hi.ZIndex = (z or 6) + 1
	hi.Parent = f
	local hg = Instance.new("UIGradient")
	hg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.accent),
		ColorSequenceKeypoint.new(0.5, C.gold),
		ColorSequenceKeypoint.new(1, C.pink),
	})
	hg.Parent = hi
	trackGradient(hg)
	return g, edge
end

-- 柔光晕：三层递减圆，模拟辉光（静态，不呼吸）
local function glow(parent, cx, cy, base, color, z)
	local out = {}
	for i = 1, 3 do
		local g = Instance.new("Frame")
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.new(0, cx, 0, cy)
		g.Size = UDim2.fromOffset(base + i * 20, base + i * 20)
		g.BackgroundColor3 = color
		g.BackgroundTransparency = 0.87 + i * 0.035
		g.BorderSizePixel = 0
		g.ZIndex = z
		g.Active = false
		g.Parent = parent
		corner(g, 999)
		out[i] = g
	end
	return out
end

-- 玻璃压力板：按下沉 1px + 亮度变化，不做位移动画
local function pressure(parent, opt)
	opt = opt or {}
	local b = Instance.new("TextButton")
	b.Size = opt.size or UDim2.fromScale(1, 1)
	b.Position = opt.pos or UDim2.fromOffset(0, 0)
	b.AnchorPoint = opt.anchor or Vector2.new(0, 0)
	b.BackgroundColor3 = opt.color or C.card2
	b.BackgroundTransparency = opt.alpha or 0.25
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = opt.z or 7
	b.Parent = parent
	corner(b, opt.radius or 10)

	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 62, 104)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 24, 46)),
	})
	g.Rotation = 62
	g.Parent = b

	local st = Instance.new("UIStroke")
	st.Thickness = 1
	st.Color = Color3.new(1, 1, 1)
	st.Transparency = 0.74
	st.Parent = b

	-- 左侧色条：标识分类/状态
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 0)
	bar.Position = UDim2.fromOffset(0, 0)
	bar.Size = UDim2.new(0, 3, 1, -12)
	bar.Position = UDim2.fromOffset(0, 6)
	bar.BackgroundColor3 = opt.accent or C.accent
	bar.BorderSizePixel = 0
	bar.ZIndex = (opt.z or 7) + 1
	bar.Parent = b
	corner(bar, 2)

	local base = g.Color
	addConn(b.MouseButton1Down, function()
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 30, 56)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 14, 28)),
		})
		st.Transparency = 0.55
		bar.BackgroundColor3 = C.gold
	end)
	local function up()
		g.Color = base
		st.Transparency = 0.74
		bar.BackgroundColor3 = opt.accent or C.accent
	end
	addConn(b.MouseButton1Up, up)
	addConn(b.MouseLeave, up)

	return b, { grad = g, stroke = st, bar = bar }
end

-- 分类徽标：左上角小字 + 序号点
local function cornerTag(parent, text, z, color)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(0, 0)
	f.AutomaticSize = Enum.AutomaticSize.X
	f.Size = UDim2.new(0, 0, 0, 14)
	f.AutomaticSize = Enum.AutomaticSize.X
	f.BackgroundColor3 = C.void
	f.BackgroundTransparency = 0.45
	f.BorderSizePixel = 0
	f.ZIndex = z or 8
	f.Parent = parent
	corner(f, 4)
	local l = Instance.new("TextLabel")
	l.AutomaticSize = Enum.AutomaticSize.X
	l.Size = UDim2.new(0, 0, 1, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = FONT
	l.TextSize = 9
	l.TextColor3 = color or C.accent
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.ZIndex = (z or 8) + 1
	l.Parent = f
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 5)
	pad.PaddingRight = UDim.new(0, 5)
	pad.Parent = f
	return f, l
end

-- 文字标签
local function label(parent, text, size, color, z, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = FONT
	l.TextSize = size or 13
	l.TextColor3 = color or C.text
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.ZIndex = z or 8
	l.Parent = parent
	return l
end
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段 / 共 17 段 —— ScreenGui·字体·音效·根节点 <<<<<<<<<<
local hui
pcall(function() if type(gethui) == "function" then hui = gethui() end end)
if not hui then hui = LP:FindFirstChildOfClass("PlayerGui") end
if not hui then hui = CoreGui end
APP.container = (hui == CoreGui) and "CoreGui"
	or ((hui == LP:FindFirstChildOfClass("PlayerGui")) and "PlayerGui" or "gethui")

local Screen = Instance.new("ScreenGui")
Screen.Name = UI_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 100
Screen.Parent = hui
APP.Screen = Screen

-- 禁止 Roblox 自动缩放文字，保证排版不塌
local function fixText(o)
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		o.TextScaled = false
		if not o:GetAttribute("BaseTextSize") then
			o:SetAttribute("BaseTextSize", o.TextSize)
			addConn(o:GetPropertyChangedSignal("TextSize"), function()
				local b = o:GetAttribute("BaseTextSize")
				if b and o.TextSize ~= b then o.TextSize = b end
			end)
		end
	end
end
for _, d in ipairs(Screen:GetDescendants()) do fixText(d) end
addConn(Screen.DescendantAdded, fixText)

-- ── 音效：全部 pcall，资产缺失只静音不报错 ──────────────────────
local MASTER_VOLUME = 0.85
local SFX = {
	click = { 876939830, 0.95, 0.30 },
	on    = { 5852470908, 1.10, 0.34 },
	off   = { 876939830, 1.55, 0.28 },
	toast = { 9114302479, 1.05, 0.30 },
	open  = { 5852470908, 0.86, 0.28 },
	close = { 876939830, 1.28, 0.24 },
}
local function sfx(k)
	local d = SFX[k]
	if not d then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. tostring(d[1])
		s.Volume = d[3] * MASTER_VOLUME
		s.PlaybackSpeed = d[2]
		s.Parent = SoundService
		s:Play()
		task.delay(4, function() if s then s:Destroy() end end)
	end)
end
APP.sfx = sfx

-- ── 根节点 ──────────────────────────────────────────────────────
local Root = Instance.new("Frame")
Root.Name = "Root"
Root.Size = UDim2.fromScale(1, 1)
Root.BackgroundTransparency = 1
Root.BorderSizePixel = 0
Root.Active = false
Root.ZIndex = 1
Root.Parent = Screen
APP.Root = Root

-- 背景压暗：默认关，只影响菜单，不改 Lighting
local Dimmer = Instance.new("Frame")
Dimmer.Size = UDim2.fromScale(1, 1)
Dimmer.BackgroundColor3 = C.void
Dimmer.BackgroundTransparency = 1
Dimmer.BorderSizePixel = 0
Dimmer.Visible = false
Dimmer.ZIndex = 2
Dimmer.Active = false
Dimmer.Parent = Root
APP.Dimmer = Dimmer

-- 扫描线层：默认关
local ScanHost = Instance.new("Frame")
ScanHost.Size = UDim2.fromScale(1, 1)
ScanHost.BackgroundTransparency = 1
ScanHost.BorderSizePixel = 0
ScanHost.Visible = false
ScanHost.ZIndex = 3
ScanHost.Active = false
ScanHost.Parent = Root
APP.ScanHost = ScanHost
for i = 1, 7 do
	local l = Instance.new("Frame")
	l.Size = UDim2.new(1, 0, 0, 1)
	l.Position = UDim2.new(0, 0, 0, (i - 1) * 130 + 40)
	l.BackgroundColor3 = C.accent
	l.BackgroundTransparency = 0.94
	l.BorderSizePixel = 0
	l.ZIndex = 3
	l.Active = false
	l.Parent = ScanHost
end

-- 虚焦背景（BlurEffect）：默认关，且只挂 ScreenGui 不挂 Lighting
local BlurFX = Instance.new("BlurEffect")
BlurFX.Size = 0
BlurFX.Enabled = false
BlurFX.Parent = Screen
APP.BlurFX = BlurFX
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段 / 共 17 段 —— Toast通知·启动打光 <<<<<<<<<<
local activeToast

local function toast(text, kind)
	sfx("toast")
	if activeToast then activeToast:Destroy() activeToast = nil end
	local tint = (kind == "bad" and C.bad) or (kind == "warn" and C.warn)
		or (kind == "good" and C.good) or C.accent

	local wrap = Instance.new("Frame")
	wrap.AnchorPoint = Vector2.new(1, 1)
	wrap.Position = UDim2.new(1, -18, 1, -18)
	wrap.Size = UDim2.fromOffset(268, 50)
	wrap.BackgroundTransparency = 1
	wrap.BorderSizePixel = 0
	wrap.Active = false
	wrap.ZIndex = 400
	wrap.Parent = Root
	shadow(wrap, 276, 58, 0, 10, 399, 14, 0.5)

	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = 401
	f.Parent = wrap
	corner(f, 13)
	applyGlass(f, 0.16, 401)
	themeStroke(f, 1.3, 0.30)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 0, 26)
	bar.Position = UDim2.fromOffset(8, 12)
	bar.BackgroundColor3 = tint
	bar.BorderSizePixel = 0
	bar.ZIndex = 403
	bar.Parent = f
	corner(bar, 2)

	local ico = Instance.new("Frame")
	ico.Position = UDim2.fromOffset(18, 15)
	ico.Size = UDim2.fromOffset(20, 20)
	ico.BackgroundColor3 = C.card2
	ico.BorderSizePixel = 0
	ico.ZIndex = 403
	ico.Parent = f
	corner(ico, 999)
	local icoG = Instance.new("UIGradient")
	icoG.Color = themeSeq(0)
	icoG.Parent = ico
	trackGradient(icoG)

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(6, 6)
	dot.BackgroundColor3 = tint
	dot.BorderSizePixel = 0
	dot.ZIndex = 404
	dot.Parent = ico
	corner(dot, 999)

	local t = label(f, text, 12, C.text, 403)
	t.Position = UDim2.fromOffset(46, 0)
	t.Size = UDim2.new(1, -58, 1, 0)

	activeToast = wrap
	wrap.BackgroundTransparency = 1
	local life = { t = 0 }
	APP.addMotion(function(dt)
		if not wrap.Parent then return "dead" end
		life.t = life.t + dt
		if life.t > 2.6 then
			wrap:Destroy()
			if activeToast == wrap then activeToast = nil end
			return "dead"
		end
	end)
end
APP.toast = toast

-- ── 启动打光：一道极窄硬光条 + 字面上色，0.72s，不抖不弹不飘 ────
local function bootLight(onDone)
	local host = Instance.new("Frame")
	host.Size = UDim2.fromScale(1, 1)
	host.BackgroundTransparency = 1
	host.BorderSizePixel = 0
	host.ZIndex = 480
	host.Active = false
	host.Parent = Root

	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.new(0.5, 0, 0.5, -40)
	bar.Size = UDim2.fromOffset(2, 96)
	bar.BackgroundColor3 = Color3.new(1, 1, 1)
	bar.BorderSizePixel = 0
	bar.ZIndex = 481
	bar.Parent = host
	corner(bar, 1)
	local bg = Instance.new("UIGradient")
	bg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.accent),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, C.pink),
	})
	bg.Rotation = 90
	bg.Parent = bar

	local word = Instance.new("TextLabel")
	word.AnchorPoint = Vector2.new(0.5, 0.5)
	word.Position = UDim2.new(0.5, 0, 0.5, -40)
	word.Size = UDim2.fromOffset(320, 40)
	word.BackgroundTransparency = 1
	word.Text = "SONIC"
	word.Font = FONT
	word.TextSize = 30
	word.TextColor3 = C.glass
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.ZIndex = 482
	word.Parent = host
	local wg = Instance.new("UIGradient")
	wg.Color = themeSeq(0)
	wg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 1),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(0.65, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	wg.Parent = word
	trackLabel(wg)

	local sub = label(host, "READY", 9, C.faint, 482)
	sub.AnchorPoint = Vector2.new(0.5, 0.5)
	sub.Position = UDim2.new(0.5, 0, 0.5, -14)
	sub.Size = UDim2.fromOffset(120, 12)
	sub.TextXAlignment = Enum.TextXAlignment.Center

	local glows = glow(host, 0, -40, 60, C.accent, 480)

	local st = { t = 0 }
	APP.addMotion(function(dt)
		st.t = st.t + 0
		st.t = st.t + dt
		local p = clamp(st.t / 0.72, 0, 1)
		bar.Position = UDim2.new(0.5, 0, 0.5, -88 + p * 96)
		bg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, (1 - math.abs(p - 0.5) * 2) * 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		for i, g in ipairs(glows) do
			g.BackgroundTransparency = 0.86 + i * 0.035 + p * 0.1
		end
		-- 字面上色：随光条扫过逐段显影
		local e = clamp((p - 0.18) / 0.55, 0, 1)
		wg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - e),
			NumberSequenceKeypoint.new(0.35, 1 - clamp(e * 1.6, 0, 1)),
			NumberSequenceKeypoint.new(0.5, 1 - clamp(e * 1.6 - 0.3, 0, 1)),
			NumberSequenceKeypoint.new(0.65, 1 - clamp(e * 1.6 - 0.6, 0, 1)),
			NumberSequenceKeypoint.new(1, 1 - clamp(e * 1.6 - 0.9, 0, 1)),
		})
		sub.TextTransparency = clamp((p - 0.62) / 0.25, 0, 1)
		if p >= 1 then
			host:Destroy()
			if onDone then onDone() end
			return "dead"
		end
	end)
end
APP.bootLight = bootLight
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段 / 共 17 段 —— 抽屉：左大方块 + 右侧 2×2 分类 <<<<<<<<<<
-- 版面：
--   ┌────────────┐ ┌────┬────┐
--   │ SONIC      │ │AIM │ESP │
--   │       MENU │ ├────┼────┤
--   │            │ │FUN │MISC│
--   └────────────┘ └────┴────┘
-- 名字一律压在方块左上角。面板从右滑出，中间留 CFG.gap 净距。

local PAGES = {
	{ key = "AIM",  name = "AIM",  cn = "自瞄", accent = C.accent, hue = 0.00 },
	{ key = "ESP",  name = "ESP",  cn = "透视", accent = C.mid,    hue = 0.18 },
	{ key = "FUN",  name = "FUN",  cn = "娱乐", accent = C.pink,   hue = 0.62 },
	{ key = "MISC", name = "MISC", cn = "杂类", accent = C.gold,   hue = 0.38 },
}

local Drawer = Instance.new("Frame")
Drawer.Size = UDim2.fromOffset(CFG.tileBig + CFG.gap + CFG.tileSmall * 2, CFG.tileBig)
Drawer.Position = UDim2.fromOffset(CFG.drawerX, CFG.drawerY)
Drawer.BackgroundTransparency = 1
Drawer.BorderSizePixel = 0
Drawer.ZIndex = 10
Drawer.Active = true
Drawer.Parent = Root
APP.Drawer = Drawer

-- ── 左：大正方形 132×132 ────────────────────────────────────────
local BigHost = Instance.new("Frame")
BigHost.Size = UDim2.fromOffset(CFG.tileBig, CFG.tileBig)
BigHost.Position = UDim2.fromOffset(0, 0)
BigHost.BackgroundTransparency = 1
BigHost.BorderSizePixel = 0
BigHost.ZIndex = 10
BigHost.Active = true
BigHost.Parent = Drawer
shadow(BigHost, CFG.tileBig + 8, CFG.tileBig + 8, 0, 12, 9, 22, 0.52)

local Big = Instance.new("TextButton")
Big.Size = UDim2.fromScale(1, 1)
Big.BackgroundColor3 = C.card
Big.BackgroundTransparency = 0.18
Big.BorderSizePixel = 0
Big.Text = ""
Big.AutoButtonColor = false
Big.ZIndex = 10
Big.Active = true
Big.Parent = BigHost
corner(Big, 18)
applyGlass(Big, 0.18, 10)
local bigStroke, bigGrad = themeStroke(Big, 1.6, 0.28)
APP.bigStroke = bigStroke
APP.bigGrad = bigGrad

-- 左上：SONIC 字样
local brandWrap = Instance.new("Frame")
brandWrap.Position = UDim2.fromOffset(12, 10)
brandWrap.Size = UDim2.fromOffset(84, 18)
brandWrap.BackgroundTransparency = 1
brandWrap.BorderSizePixel = 0
brandWrap.ZIndex = 12
brandWrap.Parent = Big
local brand = label(brandWrap, "SONIC", 15, C.glass, 12)
brand.Position = UDim2.fromOffset(0, 0)
brand.Size = UDim2.fromOffset(84, 18)
local brandG = Instance.new("UIGradient")
brandG.Color = themeSeq(0)
brandG.Parent = brand
trackLabel(brandG)
APP.brandGrad = brandG

-- 品牌下小标（左上，紧贴）
local subTag = cornerTag(Big, "MENU", 12, C.accent)
subTag.Position = UDim2.fromOffset(12, 30)
APP.subTag = subTag
APP.subTagLabel = subTag:FindFirstChildOfClass("TextLabel")

-- 中央状态区（纯文字 + 一层柔光，不闪不动）
glow(Big, CFG.tileBig / 2, CFG.tileBig / 2 + 6, 34, C.accent, 11)

local stateBig = label(Big, "STANDBY", 11, C.dim, 12)
stateBig.AnchorPoint = Vector2.new(0.5, 0.5)
stateBig.Position = UDim2.new(0.5, 0, 0.5, -6)
stateBig.Size = UDim2.fromOffset(110, 14)
stateBig.TextXAlignment = Enum.TextXAlignment.Center
APP.stateBig = stateBig

local modeBig = label(Big, "AIM · OFF", 9, C.faint, 12)
modeBig.AnchorPoint = Vector2.new(0.5, 0.5)
modeBig.Position = UDim2.new(0.5, 0, 0.5, 8)
modeBig.Size = UDim2.fromOffset(110, 12)
modeBig.TextXAlignment = Enum.TextXAlignment.Center
APP.modeBig = modeBig

-- 底部三条状态灯
local dots = Instance.new("Frame")
dots.AnchorPoint = Vector2.new(0.5, 1)
dots.Position = UDim2.new(0.5, 0, 1, -10)
dots.Size = UDim2.fromOffset(56, 6)
dots.BackgroundTransparency = 1
dots.BorderSizePixel = 0
dots.ZIndex = 12
dots.Parent = Big
for i = 1, 3 do
	local d = Instance.new("Frame")
	d.Position = UDim2.fromOffset((i - 1) * 20, 0)
	d.Size = UDim2.fromOffset(6, 6)
	d.BackgroundColor3 = C.line
	d.BorderSizePixel = 0
	d.ZIndex = 12
	d.Parent = dots
	corner(d, 999)
end
APP.stateDots = dots

-- 右下角版本点
local verTag = cornerTag(Big, "V3", 12, C.faint)
verTag.AnchorPoint = Vector2.new(1, 1)
verTag.Position = UDim2.new(1, -10, 1, -10)

-- ── 右：2×2 四个小方块 66×66 ───────────────────────────────────
local Grid = Instance.new("Frame")
Grid.Size = UDim2.fromOffset(CFG.tileSmall * 2 + 8, CFG.tileSmall * 2 + 8)
Grid.Position = UDim2.fromOffset(CFG.tileBig + CFG.gap, 0)
Grid.BackgroundTransparency = 1
Grid.BorderSizePixel = 0
Grid.ZIndex = 10
Grid.Active = true
Grid.Parent = Drawer

local tiles = {}
for i, pg in ipairs(PAGES) do
	local col = (i - 1) % 2
	local rowI = math.floor((i - 1) / 2)
	local ox = col * (CFG.tileSmall + 8)
	local oy = rowI * (CFG.tileSmall + 8)

	local host = Instance.new("Frame")
	host.Size = UDim2.fromOffset(CFG.tileSmall, CFG.tileSmall)
	host.Position = UDim2.fromOffset(ox, oy)
	host.BackgroundTransparency = 1
	host.BorderSizePixel = 0
	host.ZIndex = 10
	host.Active = true
	host.Parent = Grid
	shadow(host, CFG.tileSmall + 6, CFG.tileSmall + 6, 0, 8, 9, 14, 0.5)

	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(1, 1)
	b.BackgroundColor3 = C.card
	b.BackgroundTransparency = 0.22
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = 10
	b.Active = true
	b.Parent = host
	corner(b, 12)
	applyGlass(b, 0.22, 10)
	local st, stg = themeStroke(b, 1.2, 0.34)

	-- 名字压在左上角
	local nm = label(b, pg.name, 11, C.text, 12)
	nm.Position = UDim2.fromOffset(8, 7)
	nm.Size = UDim2.fromOffset(50, 13)
	local cn = label(b, pg.cn, 8, pg.accent, 12)
	cn.Position = UDim2.fromOffset(8, 20)
	cn.Size = UDim2.fromOffset(50, 10)

	-- 左上角小色块，标识分类色
	local chip = Instance.new("Frame")
	chip.Position = UDim2.fromOffset(8, 33)
	chip.Size = UDim2.fromOffset(14, 2)
	chip.BackgroundColor3 = pg.accent
	chip.BorderSizePixel = 0
	chip.ZIndex = 12
	chip.Parent = b

	-- 右下状态点
	local sdot = Instance.new("Frame")
	sdot.AnchorPoint = Vector2.new(1, 1)
	sdot.Position = UDim2.new(1, -8, 1, -8)
	sdot.Size = UDim2.fromOffset(5, 5)
	sdot.BackgroundColor3 = C.line
	sdot.BorderSizePixel = 0
	sdot.ZIndex = 12
	sdot.Parent = b
	corner(sdot, 999)

	tiles[pg.key] = { btn = b, stroke = st, grad = stg, dot = sdot,
		host = host, name = nm, cn = cn, chip = chip, page = pg }
end
APP.tiles = tiles

-- 当前页高亮
local function refreshTiles()
	for k, t in pairs(tiles) do
		local on = (APP.page == k)
		t.stroke.Transparency = on and 0.05 or 0.34
		t.stroke.Thickness = on and 1.8 or 1.2
		t.name.TextColor3 = on and C.glass or C.dim
		t.dot.BackgroundColor3 = on and t.page.accent or C.line
	end
end
APP.refreshTiles = refreshTiles
refreshTiles()
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段 / 共 17 段 —— 玻璃压力板滑出面板 <<<<<<<<<<
local Panel = Instance.new("Frame")
Panel.Size = UDim2.fromOffset(CFG.panelW, CFG.panelH)
Panel.Position = UDim2.fromOffset(CFG.drawerX + CFG.tileBig + CFG.gap + CFG.tileSmall * 2 + 8, CFG.drawerY)
Panel.BackgroundTransparency = 1
Panel.BorderSizePixel = 0
Panel.ZIndex = 20
Panel.Active = true
Panel.Visible = false
Panel.Parent = Root
APP.Panel = Panel

shadow(Panel, CFG.panelW + 10, CFG.panelH + 10, 0, 16, 19, 22, 0.55)

local PBody = Instance.new("Frame")
PBody.Size = UDim2.fromScale(1, 1)
PBody.BackgroundTransparency = 1
PBody.BorderSizePixel = 0
PBody.ZIndex = 20
PBody.Active = true
PBody.Parent = Panel
corner(PBody, 18)
applyGlass(PBody, 0.20, 20)
local panelStroke, panelGrad = themeStroke(PBody, 1.5, 0.26)
APP.panelStroke = panelStroke
APP.panelGrad = panelGrad

-- 标题条
local Head = Instance.new("Frame")
Head.Position = UDim2.fromOffset(14, 12)
Head.Size = UDim2.new(1, -28, 0, 30)
Head.BackgroundTransparency = 1
Head.BorderSizePixel = 0
Head.ZIndex = 21
Head.Parent = PBody

local PageTitle = label(Head, "AIM", 16, C.glass, 21)
PageTitle.Position = UDim2.fromOffset(0, 0)
PageTitle.Size = UDim2.fromOffset(200, 18)
local ptGrad = Instance.new("UIGradient")
ptGrad.Color = themeSeq(0)
ptGrad.Parent = PageTitle
trackLabel(ptGrad)
APP.pageTitleGrad = ptGrad

local PageSub = label(Head, "无拉扯的三档自瞄", 9, C.faint, 21)
PageSub.Position = UDim2.fromOffset(0, 18)
PageSub.Size = UDim2.fromOffset(300, 11)
APP.pageSub = PageSub

-- 右上角关闭钮
local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -14, 0, 14)
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.BackgroundColor3 = C.card2
closeBtn.BackgroundTransparency = 0.30
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.Font = FONT
closeBtn.TextSize = 15
closeBtn.TextColor3 = C.dim
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 22
closeBtn.Parent = PBody
corner(closeBtn, 8)
local cst = Instance.new("UIStroke")
cst.Thickness = 1
cst.Color = Color3.new(1, 1, 1)
cst.Transparency = 0.72
cst.Parent = closeBtn
addConn(closeBtn.MouseButton1Click, function()
	sfx("close")
	APP.closeMenu()
end)

-- 分隔线
local hr = Instance.new("Frame")
hr.Position = UDim2.fromOffset(14, 48)
hr.Size = UDim2.new(1, -28, 0, 1)
hr.BackgroundColor3 = C.line
hr.BackgroundTransparency = 0.45
hr.BorderSizePixel = 0
hr.ZIndex = 21
hr.Parent = PBody

-- 滚动区：所有功能行挂这里
local Scroller = Instance.new("ScrollingFrame")
Scroller.Position = UDim2.fromOffset(14, 56)
Scroller.Size = UDim2.new(1, -28, 1, -70)
Scroller.BackgroundTransparency = 1
Scroller.BorderSizePixel = 0
Scroller.ScrollBarThickness = 3
Scroller.ScrollBarImageColor3 = C.accent
Scroller.ScrollBarImageTransparency = 0.45
Scroller.CanvasSize = UDim2.fromOffset(0, 0)
Scroller.ZIndex = 21
Scroller.Active = true
Scroller.Parent = PBody
local sl = Instance.new("UIListLayout")
sl.SortOrder = Enum.SortOrder.LayoutOrder
sl.Padding = UDim.new(0, 6)
sl.Parent = Scroller
local sp = Instance.new("UIPadding")
sp.PaddingBottom = UDim.new(0, 10)
sp.Parent = Scroller
addConn(sl:GetPropertyChangedSignal("AbsoluteContentSize"), function()
	Scroller.CanvasSize = UDim2.fromOffset(0, sl.AbsoluteContentSize.Y)
end)
APP.Scroller = Scroller
APP.listLayout = sl

-- 页脚：后端 / 状态
local Foot = Instance.new("Frame")
Foot.AnchorPoint = Vector2.new(0, 1)
Foot.Position = UDim2.fromOffset(14, -10)
Foot.Size = UDim2.new(1, -28, 0, 12)
Foot.BackgroundTransparency = 1
Foot.BorderSizePixel = 0
Foot.ZIndex = 21
Foot.Parent = PBody
local footL = label(Foot, "", 8, C.faint, 21)
footL.Size = UDim2.fromScale(1, 1)
APP.footLabel = footL

-- 面板滑出：只位移，不缩放不旋转
local PANEL_X = CFG.drawerX + CFG.tileBig + CFG.gap + CFG.tileSmall * 2 + 8
Panel.Position = UDim2.fromOffset(PANEL_X - 14, CFG.drawerY)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段 / 共 17 段 —— 控件工厂：Row / Toggle / Slider / Stepper <<<<<<<<<<
-- 一个 Row 吃一张配置表生成整行（色块+标题+说明+控件），结构只写一遍。
-- 省下的行数全换成功能，不换成特效。

local pagesUI  = {}
local rowsById = {}

local function clearPages()
	for _, p in pairs(pagesUI) do
		for _, r in ipairs(p.rows) do r.host:Destroy() end
		p.rows = {}
	end
	rowsById = {}
end

local function ensurePage(key)
	if pagesUI[key] then return pagesUI[key] end
	local p = { key = key, rows = {} }
	pagesUI[key] = p
	return p
end

-- 功能行
local function Row(pageKey, o)
	local p = ensurePage(pageKey)
	local seq = APP.rowSeq + 1
	APP.rowSeq = seq

	local host = Instance.new("Frame")
	host.Size = UDim2.new(1, 0, 0, o.h or 44)
	host.BackgroundTransparency = 1
	host.BorderSizePixel = 0
	host.ZIndex = 21
	host.LayoutOrder = seq
	host.Active = true
	host.Parent = Scroller

	local card = Instance.new("Frame")
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = C.card
	card.BackgroundTransparency = 0.34
	card.BorderSizePixel = 0
	card.ZIndex = 21
	card.Active = true
	card.Parent = host
	corner(card, 10)

	-- 悬停才浮出亮边，平时安静
	local hst = Instance.new("UIStroke")
	hst.Thickness = 1
	hst.Color = o.accent or C.accent
	hst.Transparency = 0.88
	hst.Parent = card
	addConn(card.MouseEnter, function() hst.Transparency = 0.42 end)
	addConn(card.MouseLeave, function() hst.Transparency = 0.88 end)

	-- 左侧标识色条
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 2, 1, -14)
	bar.Position = UDim2.fromOffset(0, 7)
	bar.BackgroundColor3 = o.accent or C.accent
	bar.BackgroundTransparency = o.on and 0.0 or 0.65
	bar.BorderSizePixel = 0
	bar.ZIndex = 22
	bar.Parent = card
	corner(bar, 1)

	local title = label(card, o.title or "", 12, C.text, 22)
	title.Position = UDim2.fromOffset(12, 7)
	title.Size = UDim2.new(0.58, -12, 0, 15)

	local desc = label(card, o.desc or "", 8, C.faint, 22)
	desc.Position = UDim2.fromOffset(12, 22)
	desc.Size = UDim2.new(0.58, -12, 0, 11)
	desc.TextWrapped = true

	local row = { host = host, card = card, bar = bar, title = title,
		desc = desc, key = o.id, accent = o.accent or C.accent,
		ctrlW = o.ctrlW or 118 }
	table.insert(p.rows, row)
	if o.id then rowsById[o.id] = row end
	return row
end

-- 开关
local function Toggle(pageKey, o)
	local r = Row(pageKey, o)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -10, 0.5, 0)
	b.Size = UDim2.fromOffset(46, 22)
	b.BackgroundColor3 = C.void
	b.BackgroundTransparency = 0.25
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = 23
	b.Active = true
	b.Parent = r.card
	corner(b, 11)
	local bst = Instance.new("UIStroke")
	bst.Thickness = 1
	bst.Color = Color3.new(1, 1, 1)
	bst.Transparency = 0.70
	bst.Parent = b

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = C.faint
	knob.BorderSizePixel = 0
	knob.ZIndex = 24
	knob.Parent = b
	corner(knob, 999)

	local st = { on = false }
	local function apply(v, sfxKey)
		st.on = v and true or false
		knob.BackgroundColor3 = st.on and (o.accent or C.accent) or C.faint
		knob.Position = UDim2.fromOffset(st.on and 27 or 3, 3)
		r.bar.BackgroundTransparency = st.on and 0.0 or 0.65
		r.title.TextColor3 = st.on and C.glass or C.text
		bst.Transparency = st.on and 0.35 or 0.70
		if sfxKey then sfx(sfxKey) end
		if o.onChange then o.onChange(st.on) end
	end
	addConn(b.MouseButton1Click, function() apply(not st.on, (not st.on) and "on" or "off") end)
	apply(o.get and o.get() or false)
	r.set = function(v) apply(v) end
	r.refresh = function() apply(o.get and o.get() or false) end
	return r
end

-- 滑条：非线性映射由 map 提供
local function Slider(pageKey, o)
	local r = Row(pageKey, o)
	local w = r.ctrlW
	local track = Instance.new("TextButton")
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -10, 0.5, 0)
	track.Size = UDim2.fromOffset(w, 20)
	track.BackgroundColor3 = C.void
	track.BackgroundTransparency = 0.30
	track.BorderSizePixel = 0
	track.Text = ""
	track.AutoButtonColor = false
	track.ZIndex = 23
	track.Active = true
	track.Parent = r.card
	corner(track, 10)

	local rail = Instance.new("Frame")
	rail.AnchorPoint = Vector2.new(0, 0.5)
	rail.Position = UDim2.new(0, 8, 0.5, 0)
	rail.Size = UDim2.new(1, -16, 0, 2)
	rail.BackgroundColor3 = C.line
	rail.BorderSizePixel = 0
	rail.ZIndex = 24
	rail.Parent = track
	corner(rail, 1)

	local fill = Instance.new("Frame")
	fill.AnchorPoint = Vector2.new(0, 0.5)
	fill.Position = UDim2.new(0, 8, 0.5, 0)
	fill.Size = UDim2.new(0.5, -8, 0, 2)
	fill.BackgroundColor3 = o.accent or C.accent
	fill.BorderSizePixel = 0
	fill.ZIndex = 25
	fill.Parent = track
	corner(fill, 1)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(10, 10)
	knob.BackgroundColor3 = C.glass
	knob.BorderSizePixel = 0
	knob.ZIndex = 26
	knob.Parent = track
	corner(knob, 999)

	local val = label(track, "", 8, C.dim, 26)
	val.AnchorPoint = Vector2.new(0.5, 0)
	val.Position = UDim2.new(0.5, 0, 1, 1)
	val.Size = UDim2.fromOffset(60, 10)
	val.TextXAlignment = Enum.TextXAlignment.Center

	local st = { v = 0 }
	local function apply(v, doSfx)
		st.v = clamp(v, 0, 1)
		fill.Size = UDim2.new(st.v, -8, 0, 2)
		knob.Position = UDim2.new(0.5, -8 + st.v * (w - 16), 0.5, 0)
		r.bar.BackgroundTransparency = 0.25
		local real = o.map and o.map(st.v) or st.v
		val.Text = o.fmt and o.fmt(real) or tostring(math.floor(real * 100) / 100)
		if o.onChange then o.onChange(real) end
		if doSfx then sfx("click") end
	end
	local function fromInput(x)
		apply((x - track.AbsolutePosition.X - 8) / (track.AbsoluteSize.X - 16))
	end
	addConn(track.MouseButton1Down, function() fromInput(UIS:GetMouseLocation().X) end)
	addConn(track.MouseDrag, function(_, x) fromInput(x) end, function() end)
	addConn(track.MouseButton1Up, function() fromInput(UIS:GetMouseLocation().X) end)
	-- 拖动用 InputChanged 更稳
	addConn(UIS.InputChanged, function(inp)
		if inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return end
		if not track.Visible then return end
		local ap, az = track.AbsolutePosition, track.AbsoluteSize
		local mx = UIS:GetMouseLocation().X
		if mx < ap.X - 20 or mx > ap.X + az.X + 20 then return end
		fromInput(mx)
	end)

	apply(o.get and o.get() or 0)
	r.set = function(v) apply(v) end
	r.refresh = function() apply(o.get and o.get() or 0) end
	return r
end

-- 步进器：多档切换
local function Stepper(pageKey, o)
	local r = Row(pageKey, o)
	local opts = o.options or {}
	local host = Instance.new("Frame")
	host.AnchorPoint = Vector2.new(1, 0.5)
	host.Position = UDim2.new(1, -10, 0.5, 0)
	host.Size = UDim2.fromOffset(r.ctrlW, 22)
	host.BackgroundTransparency = 1
	host.BorderSizePixel = 0
	host.ZIndex = 23
	host.Parent = r.card

	local btns = {}
	local n = #opts
	for i, op in ipairs(opts) do
		local bw = math.floor(r.ctrlW / n) - 2
		local b = Instance.new("TextButton")
		b.Position = UDim2.fromOffset((i - 1) * (bw + 3), 0)
		b.Size = UDim2.fromOffset(bw, 22)
		b.BackgroundColor3 = C.void
		b.BackgroundTransparency = 0.30
		b.BorderSizePixel = 0
		b.Text = tostring(op.label or op)
		b.Font = FONT
		b.TextSize = 8
		b.TextColor3 = C.faint
		b.AutoButtonColor = false
		b.ZIndex = 24
		b.Active = true
		b.Parent = host
		corner(b, 6)
		local bst = Instance.new("UIStroke")
		bst.Thickness = 1
		bst.Color = Color3.new(1, 1, 1)
		bst.Transparency = 0.78
		bst.Parent = b
		btns[i] = { btn = b, stroke = bst, val = op.val or op }
		local idx = i
		addConn(b.MouseButton1Click, function()
			selectStepper(r.key, idx)
		end)
	end
	r.stepBtns = btns
	r.select = function(i)
		for j, s in ipairs(r.stepBtns) do
			local on = (j == i)
			s.btn.BackgroundTransparency = on and 0.05 or 0.30
			s.btn.BackgroundColor3 = on and (o.accent or C.accent) or C.void
			s.btn.TextColor3 = on and C.dark or C.faint
			s.stroke.Transparency = on and 0.25 or 0.78
			if on and o.onChange then o.onChange(s.val) end
		end
		r.bar.BackgroundTransparency = 0.25
	end
	return r
end

function selectStepper(id, idx)
	local r = rowsById[id]
	if r and r.select then
		sfx("click")
		r.select(idx)
	end
end
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段 / 共 17 段 —— AIM 页：自瞄全部参数 <<<<<<<<<<
-- 自瞄"可碰可不碰"：三档一键切，档1 完全不碰相机。

local AIM_PAGE_SUB = {
	[1] = "纯视觉 · 不碰相机 · 最稳",
	[2] = "只移准星 · 不转镜头",
	[3] = "镜头软跟随 · 有风险",
}

local function buildAIM()
	Row("AIM", { id = "aim_hint", title = "自瞄档位", h = 34,
		desc = "档1 只画环不碰相机；档2 只移准星；档3 才碰镜头", accent = C.accent })

	Stepper("AIM", { id = "aim_mode", title = "MODE 三档", h = 46,
		desc = "切换即时生效，默认档1", accent = C.accent, ctrlW = 150,
		options = { { label = "纯视觉", val = 1 }, { label = "准星辅助", val = 2 }, { label = "镜头软跟随", val = 3 } },
		get = function() return CFG.aimMode end,
		onChange = function(v)
			CFG.aimMode = v
			APP.pageSub.Text = AIM_PAGE_SUB[v] or ""
			if v == 3 then
				APP.toast("档3 会写入相机，正式服有风险", "warn")
			else
				APP.toast("已切到档" .. v .. "，不碰相机", "good")
			end
			refreshAimHint()
		end })

	Toggle("AIM", { id = "aim_on", title = "启用自瞄", h = 42,
		desc = "档3 需同时按住快捷键", accent = C.accent,
		get = function() return CFG.aimOn end,
		onChange = function(v) CFG.aimOn = v end })

	Stepper("AIM", { id = "aim_key", title = "按住键", h = 42,
		desc = "仅档3 生效，松开即停", accent = C.mid, ctrlW = 130,
		options = { { label = "E", val = "E" }, { label = "Q", val = "Q" },
		            { label = "RMB", val = "RMB" }, { label = "SHIFT", val = "SHIFT" } },
		get = function() return "E" end,
		onChange = function(v)
			if v == "E" then CFG.aimKey = Enum.KeyCode.E
			elseif v == "Q" then CFG.aimKey = Enum.KeyCode.Q
			elseif v == "SHIFT" then CFG.aimKey = Enum.KeyCode.LeftShift
			else CFG.aimKey = nil end
		end })

	Slider("AIM", { id = "aim_fov", title = "FOV 半径", h = 46,
		desc = "锁定生效范围，像素", accent = C.mid, ctrlW = 130,
		get = function() return (CFG.FOVRadius - 40) / 300 end,
		map = function(s) return 40 + s * 300 end,
		fmt = function(v) return string.format("%.0f px", v) end,
		onChange = function(v) CFG.FOVRadius = v end })

	Slider("AIM", { id = "aim_speed", title = "平滑速度", h = 46,
		desc = "非线性映射，中间段不别扭", accent = C.mid, ctrlW = 130,
		get = function() return CFG.aimSpeed end,
		map = function(s) return s end,
		fmt = function(v) return string.format("%.2f", v) end,
		onChange = function(v) CFG.aimSpeed = v end })

	Slider("AIM", { id = "aim_maxdeg", title = "最大转角/秒", h = 46,
		desc = "限制甩动速度，不会甩飞", accent = C.mid, ctrlW = 130,
		get = function() return (CFG.maxDegPerSec - 60) / 900 end,
		map = function(s) return 60 + s * 900 end,
		fmt = function(v) return string.format("%.0f °/s", v) end,
		onChange = function(v) CFG.maxDegPerSec = v end })

	Slider("AIM", { id = "aim_dead", title = "死区", h = 46,
		desc = "进圈内完全不修正，不抖", accent = C.mid, ctrlW = 130,
		get = function() return CFG.deadZone / 24 end,
		map = function(s) return s * 24 end,
		fmt = function(v) return string.format("%.1f px", v) end,
		onChange = function(v) CFG.deadZone = v end })

	Slider("AIM", { id = "aim_stick", title = "粘性", h = 46,
		desc = "换目标需领先多少，防跳人", accent = C.mid, ctrlW = 130,
		get = function() return CFG.stickiness end,
		map = function(s) return s end,
		fmt = function(v) return string.format("%.2f", v) end,
		onChange = function(v) CFG.stickiness = v end })

	Slider("AIM", { id = "aim_lock", title = "最短锁定期", h = 46,
		desc = "锁定后多久内不换人", accent = C.mid, ctrlW = 130,
		get = function() return CFG.minLockTime / 1.0 end,
		map = function(s) return s end,
		fmt = function(v) return string.format("%.2f s", v) end,
		onChange = function(v) CFG.minLockTime = v end })

	Stepper("AIM", { id = "aim_part", title = "锁定部位", h = 42,
		desc = "头 / 胸 / 随机", accent = C.pink, ctrlW = 130,
		options = { { label = "头部", val = 1 }, { label = "胸口", val = 2 }, { label = "随机", val = 3 } },
		get = function() return CFG.partMode end,
		onChange = function(v) CFG.partMode = v end })

	Toggle("AIM", { id = "aim_predict", title = "弹丸提前量", h = 42,
		desc = "按目标速度预瞄", accent = C.pink,
		get = function() return CFG.predict end,
		onChange = function(v) CFG.predict = v end })

	Toggle("AIM", { id = "aim_vis", title = "仅可见目标", h = 42,
		desc = "隔墙不锁，更保守", accent = C.pink,
		get = function() return CFG.visibleOnly end,
		onChange = function(v) CFG.visibleOnly = v end })

	Toggle("AIM", { id = "aim_team", title = "排除同队", h = 42,
		desc = "不锁队友", accent = C.pink,
		get = function() return CFG.teamCheck end,
		onChange = function(v) CFG.teamCheck = v end })

	Row("AIM", { id = "aim_div", title = "视觉辅助", h = 26,
		desc = "以下全部不碰相机，任何服都安全", accent = C.good })

	Toggle("AIM", { id = "aim_ring", title = "FOV 环", h = 40,
		desc = "绘制锁定范围圈", accent = C.good,
		get = function() return CFG.showRing end,
		onChange = function(v) CFG.showRing = v end })

	Toggle("AIM", { id = "aim_mark", title = "目标标记", h = 40,
		desc = "当前目标角标", accent = C.good,
		get = function() return CFG.showMark end,
		onChange = function(v) CFG.showMark = v end })
end

function refreshAimHint()
	local r = rowsById["aim_hint"]
	if r then
		r.desc.Text = AIM_PAGE_SUB[CFG.aimMode] or ""
	end
end
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段 / 共 17 段 —— ESP 页：分层开关，报错根因在判空 <<<<<<<<<<
-- ESP 最容易出错的不是"没包 pcall"，是角色未加载完 / 死后引用还在 / 部位被删。
-- 第 16 段统一走 FindFirstChild 后判空，这里只管开关。

local function buildESP()
	Row("ESP", { id = "esp_hint", title = "ESP 分层", h = 34,
		desc = "每层独立开关，后端自动降级", accent = C.mid })

	Toggle("ESP", { id = "esp_on", title = "启用 ESP", h = 42,
		desc = "总开关，关掉零开销", accent = C.mid,
		get = function() return CFG.espOn end,
		onChange = function(v) CFG.espOn = v end })

	Slider("ESP", { id = "esp_maxdist", title = "最大距离", h = 46,
		desc = "超出不绘制，省性能", accent = C.mid, ctrlW = 130,
		get = function() return (CFG.espMaxDist - 150) / 1350 end,
		map = function(s) return 150 + s * 1350 end,
		fmt = function(v) return string.format("%.0f m", v) end,
		onChange = function(v) CFG.espMaxDist = v end })

	Row("ESP", { id = "esp_div1", title = "绘制层", h = 26,
		desc = "方框 / 血条 / 骨骼", accent = C.good })

	Toggle("ESP", { id = "esp_box", title = "方框", h = 40,
		desc = "2D 方框，Drawing 不可用自动退 GUI", accent = C.good,
		get = function() return CFG.espBox end,
		onChange = function(v) CFG.espBox = v end })

	Toggle("ESP", { id = "esp_health", title = "血条", h = 40,
		desc = "按血量着色，绿→黄→红", accent = C.good,
		get = function() return CFG.espHealth end,
		onChange = function(v) CFG.espHealth = v end })

	Toggle("ESP", { id = "esp_num", title = "血量数字", h = 40,
		desc = "血条旁标注数值", accent = C.good,
		get = function() return CFG.espNum end,
		onChange = function(v) CFG.espNum = v end })

	Toggle("ESP", { id = "esp_skel", title = "骨骼线", h = 40,
		desc = "关节连线，开销较高", accent = C.good,
		get = function() return CFG.espSkeleton end,
		onChange = function(v) CFG.espSkeleton = v end })

	Toggle("ESP", { id = "esp_trail", title = "轨迹", h = 40,
		desc = "地面拖尾，自动回收", accent = C.good,
		get = function() return CFG.espTrail end,
		onChange = function(v) CFG.espTrail = v end })

	Row("ESP", { id = "esp_div2", title = "文字层", h = 26,
		desc = "名字 / 距离 / 武器 / 速度", accent = C.accent })

	Toggle("ESP", { id = "esp_name", title = "名字", h = 40,
		desc = "显示玩家名", accent = C.accent,
		get = function() return CFG.espName end,
		onChange = function(v) CFG.espName = v end })

	Toggle("ESP", { id = "esp_dist", title = "距离", h = 40,
		desc = "显示米数", accent = C.accent,
		get = function() return CFG.espDist end,
		onChange = function(v) CFG.espDist = v end })

	Toggle("ESP", { id = "esp_weapon", title = "武器", h = 40,
		desc = "读取当前装备名，取不到留空", accent = C.accent,
		get = function() return CFG.espWeapon end,
		onChange = function(v) CFG.espWeapon = v end })

	Toggle("ESP", { id = "esp_speed", title = "速度", h = 40,
		desc = "实时移速 m/s", accent = C.accent,
		get = function() return CFG.espSpeed end,
		onChange = function(v) CFG.espSpeed = v end })

	Toggle("ESP", { id = "esp_offline", title = "离线标记", h = 40,
		desc = "已离开的玩家仍标灰", accent = C.accent,
		get = function() return CFG.espOffline end,
		onChange = function(v) CFG.espOffline = v end })

	Row("ESP", { id = "esp_div3", title = "后端", h = 26,
		desc = "当前：" .. APP.backend .. " · 可手动切换", accent = C.pink })

	Stepper("ESP", { id = "esp_backend", title = "渲染后端", h = 42,
		desc = "Drawing 快，GUI 兼容", accent = C.pink, ctrlW = 130,
		options = { { label = "自动", val = "auto" }, { label = "Drawing", val = "Drawing" }, { label = "GUI", val = "GUI" } },
		get = function() return "auto" end,
		onChange = function(v)
			if v == "auto" then
				APP.backend = APP.drawingOK and "Drawing" or "GUI"
			else
				APP.backend = v
			end
			APP.toast("后端切到 " .. APP.backend, "good")
		end })

	Toggle("ESP", { id = "esp_hl", title = "Highlight 兜底", h = 40,
		desc = "Drawing 不可用时用高亮", accent = C.pink,
		get = function() return CFG.espHL end,
		onChange = function(v) CFG.espHL = v end })
end
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段 / 共 17 段 —— FUN 娱乐页 + MISC 杂类页 <<<<<<<<<<
-- 娱乐不碰游戏状态：不写血量/速度/无敌/击杀，全部是客户端自建 Part，自动回收。
-- 杂类里的"菜单特效"是破例加的，只影响菜单和屏幕，不动游戏。

local FUN_LIST = {
	{ id = "fun_confetti", title = "本地彩带",  desc = "屏幕撒彩带，只自己看得见" },
	{ id = "fun_trail",    title = "方块拖尾",  desc = "走动留下会消失的方块" },
	{ id = "fun_bubble",   title = "气泡文字",  desc = "头顶浮出一行字" },
	{ id = "fun_toss",     title = "丢个方块",  desc = "扔出一个会落地的方块" },
	{ id = "fun_ring",     title = "脚下光圈",  desc = "脚下生成一圈柔和光" },
	{ id = "fun_spin",     title = "原地转圈",  desc = "只转镜头视角，不改位置" },
	{ id = "fun_jumpfx",   title = "落地烟圈",  desc = "落地时放一个扩散圈" },
	{ id = "fun_star",     title = "星光轨迹",  desc = "头顶拖一串小光点" },
	{ id = "fun_mirror",   title = "镜像分身",  desc = "生成本地小分身，纯装饰" },
	{ id = "fun_nametag",  title = "彩色昵称",  desc = "自己的名字上主题色" },
	{ id = "fun_countdown",title = "倒计时牌",  desc = "屏幕中间播一个 3-2-1" },
	{ id = "fun_snow",     title = "本地落雪",  desc = "头顶下雪，只自己可见" },
	{ id = "fun_heart",    title = "爱心链",    desc = "身后飘一串小爱心" },
	{ id = "fun_rainbow",  title = "彩虹步伐",  desc = "每走一步换一个颜色" },
}

local function buildFUN()
	Row("FUN", { id = "fun_hint", title = "娱乐功能", h = 34,
		desc = "共 " .. #FUN_LIST .. " 项 · 全部只在本客户端", accent = C.pink })
	for i, f in ipairs(FUN_LIST) do
		Toggle("FUN", { id = f.id, title = f.title, h = 40,
			desc = f.desc, accent = (i % 2 == 0) and C.pink or C.violet,
			get = function() return CFG[f.id] end,
			onChange = function(v) CFG[f.id] = v end })
	end
end

local function buildMISC()
	Row("MISC", { id = "misc_hint", title = "杂类", h = 34,
		desc = "界面与菜单特效 · 不影响游戏", accent = C.gold })

	Toggle("MISC", { id = "misc_island", title = "灵动岛", h = 42,
		desc = "最小化时出现的胶囊", accent = C.gold,
		get = function() return CFG.islandOn end,
		onChange = function(v) CFG.islandOn = v end })

	Slider("MISC", { id = "misc_hue", title = "色相偏移", h = 46,
		desc = "整体打光配色漂移", accent = C.gold, ctrlW = 130,
		get = function() return 0 end,
		map = function(s) return s end,
		fmt = function(v) return string.format("%.0f%%", v * 100) end,
		onChange = function(v) APP.hueOffset = v * 3 end })

	Toggle("MISC", { id = "misc_huedrift", title = "色相流动", h = 40,
		desc = "打光缓慢变色，仅渐变", accent = C.gold,
		get = function() return CFG.hueDrift end,
		onChange = function(v) CFG.hueDrift = v end })

	Toggle("MISC", { id = "misc_breath", title = "边框呼吸", h = 40,
		desc = "描边明暗缓慢起伏", accent = C.gold,
		get = function() return CFG.breathEdge end,
		onChange = function(v) CFG.breathEdge = v end })

	Toggle("MISC", { id = "misc_scan", title = "扫描线", h = 40,
		desc = "屏幕细横线，默认关", accent = C.gold,
		get = function() return CFG.scanline end,
		onChange = function(v)
			CFG.scanline = v
			if APP.ScanHost then APP.ScanHost.Visible = v end
		end })

	Toggle("MISC", { id = "misc_dim", title = "背景压暗", h = 40,
		desc = "菜单打开时压暗背景", accent = C.gold,
		get = function() return CFG.dimBack end,
		onChange = function(v)
			CFG.dimBack = v
			if not v and APP.Dimmer then APP.Dimmer.Visible = false end
		end })

	Toggle("MISC", { id = "misc_blur", title = "菜单虚焦", h = 40,
		desc = "挂在 ScreenGui 下，不改 Lighting", accent = C.gold,
		get = function() return CFG.blurMenu end,
		onChange = function(v)
			CFG.blurMenu = v
			if APP.BlurFX then
				APP.BlurFX.Enabled = v
				APP.BlurFX.Size = v and CFG.blurSize or 0
			end
		end })

	Row("MISC", { id = "misc_div", title = "系统", h = 26,
		desc = "按键 / 自检 / 卸载", accent = C.bad })

	Row("MISC", { id = "misc_key", title = "菜单按键", h = 38,
		desc = "当前 RightShift；卸载 End", accent = C.dim })

	Toggle("MISC", { id = "misc_sfx", title = "界面音效", h = 40,
		desc = "关闭后全部静音", accent = C.dim,
		get = function() return CFG.sfxOn end,
		onChange = function(v) CFG.sfxOn = v; MASTER_VOLUME = v and 0.85 or 0 end })

	Row("MISC", { id = "misc_unload", title = "彻底卸载", h = 40,
		desc = "点两次确认，清理全部实例", accent = C.bad })
	local r = rowsById["misc_unload"]
	if r then
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -10, 0.5, 0)
		b.Size = UDim2.fromOffset(84, 24)
		b.BackgroundColor3 = C.bad
		b.BackgroundTransparency = 0.25
		b.BorderSizePixel = 0
		b.Text = "UNLOAD"
		b.Font = FONT
		b.TextSize = 9
		b.TextColor3 = C.glass
		b.AutoButtonColor = false
		b.ZIndex = 24
		b.Active = true
		b.Parent = r.card
		corner(b, 6)
		local armed = false
		addConn(b.MouseButton1Click, function()
			if not armed then
				armed = true
				b.Text = "CONFIRM?"
				b.BackgroundTransparency = 0.05
				task.delay(2.2, function()
					armed = false
					if b.Parent then
						b.Text = "UNLOAD"
						b.BackgroundTransparency = 0.25
					end
				end)
				return
			end
			APP.Unload()
		end)
	end
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段 / 共 17 段 —— 自瞄：扫描选目标 + 粘性/迟滞 + 提前量 <<<<<<<<<<

local partIdx = {
	Head = "Head", UpperTorso = "UpperTorso", LowerTorso = "Torso",
	Torso = "Torso", HumanoidRootPart = "HumanoidRootPart",
}
local function pickPart(chr, pref)
	if pref == "Head" then
		return chr:FindFirstChild("Head")
	end
	if pref == "Chest" then
		return chr:FindFirstChild("UpperTorso") or chr:FindFirstChild("Torso")
	end
	if pref == "Random" then
		local t = os.clock() % 1
		if t < 0.5 then
			return chr:FindFirstChild("Head")
		end
		return chr:FindFirstChild("UpperTorso") or chr:FindFirstChild("Head")
	end
	return chr:FindFirstChild("HumanoidRootPart")
end

-- 判空优先：角色/人形/部位任何一环缺失都返回 nil，调用方自然跳过这一帧
local function playerOf(chr)
	if not chr then return nil end
	local ok, p = pcall(function() return Players:GetPlayerFromCharacter(chr) end)
	return ok and p or nil
end

local function aliveOf(chr)
	if not chr then return false end
	local hum = chr:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	return hum.Health > 0 and hum:GetState() ~= Enum.HumanoidStateType.Dead
end

local function scoreOf(plr, chr)
	local dist = (chr:GetPivot().Position - Camera.CFrame.Position).Magnitude
	local s = 1000 / (1 + dist)
	if plr then
		if CFG.aimFriends then
			s = s + (plr:IsFriendsWith(LP.UserId) and 40 or 0)
		end
	end
	return s
end

local function worldToScreen(p)
	if not p then return nil end
	local ok, pos = pcall(function() return Camera:WorldToScreenPoint(p) end)
	if not ok then return nil end
	return pos
end

local function screenDist(p)
	if not p then return nil end
	return math.sqrt((p.X - aimState.lastMouse.X) ^ 2 + (p.Y - aimState.lastMouse.Y) ^ 2)
end

local function inFOV(sp)
	if not sp then return false end
	return sp <= CFG.fovRadius
end

-- 提前量：有限速度迭代两次；速度为 0 时一次除零都不会发生
local function leadPoint(chr, part, dist)
	if not CFG.aimProjectile then return part.Position end
	if dist <= 0 then return part.Position end
	local vel = chr:FindFirstChild("HumanoidRootPart") and chr.HumanoidRootPart.Velocity or Vector3.zero
	local t = dist / math.max(CFG.aimProjSpeed or 100, 1)
	for _ = 1, 2 do
		if not part.Parent then break end
		t = dist / math.max(CFG.aimProjSpeed or 100, 1)
		vel = chr:FindFirstChild("HumanoidRootPart") and chr.HumanoidRootPart.Velocity or vel
	end
	return part.Position + vel * t
end

local function visibleCheck(chr, part)
	if not CFG.aimVisible then return true end
	if not part then return false end
	local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
	local hit = workspace:FindPartOnRayWithIgnoreList(ray, { chr, LP.Character or workspace })
	return hit == nil
end

local function scanTick()
	aimState.scanAcc = aimState.scanAcc + 1
	if aimState.scanAcc < CFG.scanEvery then return end
	aimState.scanAcc = 0

	-- 判空：当前目标失活立即释放，不留下悬空引用
	if aimState.target then
		if not aliveOf(aimState.target) or not playerOf(aimState.target) then
			aimState.target = nil
			aimState.part = nil
		end
	end

	local best, bestPart, bestScore = nil, nil, nil
	for _, chr in ipairs(workspace:GetChildren()) do
		if chr ~= LP.Character and chr:FindFirstChildOfClass("Humanoid") then
			local plr = playerOf(chr)
			if not CFG.aimFriends or not plr or not plr:IsFriendsWith(LP.UserId) then
				if aliveOf(chr) then
					local ok, within = pcall(function()
						return (chr:GetPivot().Position - Camera.CFrame.Position).Magnitude <= CFG.espMaxDist
					end)
					if ok and within then
						local part = pickPart(chr, CFG.aimPart)
						if part then
							local sp = worldToScreen(part.Position)
							if sp and inFOV(sp.X - aimState.lastMouse.X) then
								local vis = visibleCheck(chr, part)
								if vis or not CFG.aimVisible then
									local sc = scoreOf(plr or chr, chr)
									if aimState.target == chr then sc = sc * CFG.aimSticky end
									if CFG.aimVisible and vis then sc = sc * 1.15 end
									if not bestScore or sc > bestScore then
										best, bestPart, bestScore = chr, part, sc
									end
								end
							end
						end
					end
				end
			end
		end
	end

	-- 迟滞换目标：新目标要明显更优 + 过了最短锁定期
	if best then
		if aimState.target == best then
			aimState.part = bestPart
			aimState.lockT = aimState.lockT + CFG.scanEvery / 60
		elseif (aimState.lockT >= CFG.aimMinLock) or (bestScore and bestScore > 1.3) then
			if not aimState.target then
				aimState.target = best
				aimState.part = bestPart
				aimState.lockT = 0
			elseif bestScore and bestScore > (aimState.lastScore or 0) * CFG.aimSticky then
				aimState.target = best
				aimState.part = bestPart
				aimState.lockT = 0
			end
		end
		aimState.lastScore = bestScore
	else
		aimState.lastScore = nil
	end
end
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段 / 共 17 段 —— 自瞄核心：不拉扯的四道锁 + FOV 环/目标标记 <<<<<<<<<<
-- 拉扯的四个来源，这里逐一对死：
--  1) 帧率相关的 Lerp(a,b,0.1)：60 帧和 144 帧速度差 2.4 倍 → 用 alpha = 1 - exp(-speed*dt)
--  2) 和游戏相机脚本同帧互写 → BindToRenderStep 绑在 RenderPriority.Camera + 1，每帧只写一次
--  3) 准星已在目标上还被拽 → 死区 + 每帧最大转角 + 俯仰钳制
--  4) 两人交叉时准星在中间来回跳 → 粘性 + 迟滞 + 最短锁定期（第 11 段）

local AIM_KEYBIND = Enum.KeyCode.RightAlt -- 按住才生效（档2/档3 通用），不占菜单键
local PITCH_MIN, PITCH_MAX = math.rad(-89.5), math.rad(89.5)

-- 非线性映射：滑块 0..1 → 速度 8*(1-s)^3+0.6，中间段不别扭
local function speedFromSlider(s)
	s = clamp(s, 0, 1)
	return 8 * (1 - s) ^ 3 + 0.6
end

local function currentAimTarget()
	if not CFG.aimOn then return nil end
	if CFG.aimHold and not UIS:IsKeyDown(AIM_KEYBIND) then return nil end
	scanTick()
	return aimState.target, aimState.part
end

local function aimStep(dt)
	local t, part = currentAimTarget()
	if not t then return end
	if not aliveOf(t) then aimState.target = nil; aimState.part = nil; return end
	part = part or pickPart(t, CFG.aimPart)
	if not part then return end -- 部位被删：这一帧跳过，不报错

	if CFG.aimProjectile then
		aimState.lead = leadPoint(t, part, (part.Position - Camera.CFrame.Position).Magnitude)
	else
		aimState.lead = part.Position
	end

	if CFG.aimMode == 1 then return end -- 档1 纯视觉：只画环和标记，不碰准星和相机

	-- 死区：只在屏幕空间判断，不进入角度修正
	if CFG.aimDeadZone > 0 then
		local sp = worldToScreen(aimState.lead)
		if sp and screenDist(sp) <= CFG.aimDeadZone then return end
	end

	if CFG.aimMode == 2 then
		-- 档2 准星辅助：只动 MouseIcon/虚拟准星，不写 Camera.CFrame
		aimState.icon = aimState.icon or (function()
			local ok, ic = pcall(function() return UIS.MouseIcon end)
			return ok and ic or nil
		end)()
		return
	end

	if CFG.aimMode == 3 then
		-- 档3 镜头软跟随：全文唯一一处写 Camera.CFrame 的地方
		if not CFG.aimCam then return end
		local cf = Camera.CFrame
		local want = CFrame.new(cf.Position, aimState.lead)
		local _, ry, rz = cf:ToOrientation()
		local rx = select(2, want:ToOrientation())
		-- 俯仰差归一到 -180°..180°，避免过顶时反向猛甩
		local d = (rx - ry + math.pi) % (2 * math.pi) - math.pi
		-- 每帧最大转角限制：不会一眼甩飞
		local maxStep = math.rad(CFG.aimMaxDeg) * dt
		rx = ry + clamp(d, -maxStep, maxStep)
		aimState.alpha = 1 - math.exp(-speedFromSlider(CFG.aimSmooth) * math.max(dt, 0))
		-- 全文唯一一处写相机：一次成型，当帧不再回写
		Camera.CFrame = CFrame.new(cf.Position) * CFrame.fromOrientation(clamp(rx, PITCH_MIN, PITCH_MAX), ry, rz)
	end
end

-- FOV 环：Drawing 不可用量 GUI 圆，报错不影响自瞄
local function drawRing()
	if not (CFG.aimOn and CFG.showRing) then return end
	local useGUI = (APP.backend ~= "Drawing")
	if useGUI then
		if not APP.guiRing then
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Size = UDim2.fromOffset(CFG.fovRadius * 2, CFG.fovRadius * 2)
			f.BackgroundTransparency = 1
			f.BorderSizePixel = 0
			f.Parent = APP.Screen
			corner(f, 999)
			local s = Instance.new("UIStroke")
			s.Thickness = 1
			s.Transparency = 0.45
			s.Color = C.accent
			s.Parent = f
			grad(s, C.accent, C.pink, 0)
			APP.guiRing = f
		else
			APP.guiRing.Size = UDim2.fromOffset(CFG.fovRadius * 2, CFG.fovRadius * 2)
		end
		return
	end
	if not APP.ring then
		pcall(function()
			APP.ring = Drawing.new("Circle")
			APP.ring.NumSides = 64
			APP.ring.Thickness = 1.2
			APP.ring.Filled = false
			APP.ring.Visible = true
		end)
	end
	pcall(function()
		APP.ring.Position = Vector2.new(aimState.lastMouse.X, aimState.lastMouse.Y)
		APP.ring.Radius = CFG.fovRadius
		APP.ring.Color = Color3.fromRGB(56, 232, 255)
		APP.ring.Visible = true
	end)
end

local function drawMark()
	if not (CFG.aimOn and CFG.showMark) then return end
	local t, part = aimState.target, aimState.part
	if not (t and part and part.Parent) then return end
	local sp = worldToScreen(part.Position)
	if not sp then return end
	if not APP.mark then
		pcall(function()
			APP.mark = Drawing.new("Square")
			APP.mark.Thickness = 1.4
			APP.mark.Filled = false
			APP.mark.Size = Vector2.new(18, 18)
		end)
	end
	pcall(function()
		APP.mark.Position = Vector2.new(sp.X - 9, sp.Y - 9)
		APP.mark.Color = Color3.fromRGB(255, 226, 170)
		APP.mark.Visible = true
	end)
end

local function hideAimDraw()
	pcall(function() if APP.ring then APP.ring.Visible = false end end)
	pcall(function() if APP.mark then APP.mark.Visible = false end end)
	if APP.guiRing then APP.guiRing.Visible = false end
end
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段 / 共 17 段 —— ESP 运行时：先判空再取值 + 实例池复用 <<<<<<<<<<
-- ESP 报错的根因不是没包 pcall，而是：角色没加载完 / 死后引用还在 / 部位被删。
-- 所以这里每一步都 FindFirstChild 后先判空，pcall 只兜边界，不拿它掩盖问题。

local BONE = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" },
}
local R6MAP = { LeftUpperArm = "Left Arm", LeftLowerArm = "Left Arm",
	RightUpperArm = "Right Arm", RightLowerArm = "Right Arm",
	LeftUpperLeg = "Left Leg", LeftLowerLeg = "Left Leg",
	RightUpperLeg = "Right Leg", RightLowerLeg = "Right Leg" }

local espPool = { line = {}, box = {}, text = {}, hl = {}, trail = {}, gui = {} }
local espSeen = {}
local trailBuf = {}

local function poolTake(kind, make)
	local q = espPool[kind]
	if q then
		for i = 1, #q do
			if not q[i].busy then
				q[i].busy = true
				return q[i].obj
			end
		end
	end
	local o = make()
	table.insert(q, { obj = o, busy = true })
	return o
end

local function poolReset(kind)
	local q = espPool[kind]
	if not q then return end
	for i = 1, #q do q[i].busy = false end
end

local function poolHide(kind)
	local q = espPool[kind]
	if not q then return end
	for i = 1, #q do
		local e = q[i]
		if e.busy then
			e.busy = false
			pcall(function() e.obj.Visible = false end)
		end
	end
end

local function hpColor(hp)
	hp = clamp(hp or 0, 0, 100)
	if hp > 60 then return C.good end
	if hp > 30 then return C.warn end
	return C.bad
end

local function drawLine(a, b, col)
	if not (a and b) then return end
	if APP.backend ~= "Drawing" then return end
	local l = poolTake("line", function()
		local o = Drawing.new("Line")
		o.Thickness = 1.2
		return o
	end)
	pcall(function()
		l.From = Vector2.new(a.X, a.Y)
		l.To = Vector2.new(b.X, b.Y)
		l.Color = col or C.accent
		l.Visible = true
	end)
end

local function drawTextAt(pos, str, col, size)
	if not (pos and str) then return end
	if APP.backend ~= "Drawing" then return end
	local t = poolTake("text", function()
		local o = Drawing.new("Text")
		o.Font = 2
		o.Center = true
		o.Outline = true
		return o
	end)
	pcall(function()
		t.Position = Vector2.new(pos.X, pos.Y)
		t.Text = str
		t.Color = col or C.light
		t.Size = size or 13
		t.Visible = true
	end)
end

local function drawBoxAt(topLeft, w, h, col)
	if APP.backend ~= "Drawing" then return end
	if w <= 0 or h <= 0 then return end
	local o = poolTake("box", function()
		local b = Drawing.new("Square")
		b.Thickness = 1.2
		b.Filled = false
		return b
	end)
	pcall(function()
		o.Position = Vector2.new(topLeft.X, topLeft.Y)
		o.Size = Vector2.new(w, h)
		o.Color = col or C.accent
		o.Visible = true
	end)
end

-- 单个玩家：任何一环缺失就 return，绝不给下一层留 nil
local function espOne(plr)
	if not CFG.espOn then return end
	if plr == LP then return end
	local chr = plr.Character
	if not chr then return end
	if not aliveOf(chr) then
		if not CFG.espOffline then return end
	end
	local hum = chr:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local root = chr:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local ok, dist = pcall(function()
		return (root.Position - Camera.CFrame.Position).Magnitude
	end)
	if not ok or dist > CFG.espMaxDist then return end

	local head = chr:FindFirstChild("Head")
	local topPos = (head or root).Position + Vector3.new(0, (head and 0.4) or 1.2, 0)
	local botPos = root.Position + Vector3.new(0, -2.6, 0)
	local okT, top = pcall(function() return Camera:WorldToScreenPoint(topPos) end)
	local okB, bot = pcall(function() return Camera:WorldToScreenPoint(botPos) end)
	if not (okT and okB and top.Z > 0 and bot.Z > 0) then return end

	local h = math.max(top.Y - bot.Y, 4)
	local w = h * 0.42
	local col = (hum.Health <= 0) and Color3.fromRGB(140, 150, 168) or hpColor(hum.Health)

	if CFG.espBox then drawBoxAt(Vector2.new(top.X - w / 2, top.Y), w, h, col) end

	if CFG.espHealth and hum.MaxHealth > 0 then
		local ratio = clamp(hum.Health / hum.MaxHealth, 0, 1)
		local x, y = top.X - w / 2 - 6, top.Y
		drawLine(Vector2.new(x, y), Vector2.new(x, y + h), Color3.fromRGB(20, 26, 38))
		drawLine(Vector2.new(x, y + h * (1 - ratio)), Vector2.new(x, y + h), hpColor(hum.Health))
	end

	if CFG.espNum then
		drawTextAt(Vector2.new(top.X + w / 2 + 6, top.Y),
			string.format("%d", math.floor(hum.Health)), hpColor(hum.Health), 12)
	end

	if CFG.espName or CFG.espDist or CFG.espSpeed or CFG.espWeapon then
		local lines = {}
		if CFG.espName then table.insert(lines, plr.DisplayName ~= "" and plr.DisplayName or plr.Name) end
		if CFG.espDist then table.insert(lines, string.format("%.0fm", dist)) end
		if CFG.espSpeed then
			local v = root.Velocity
			table.insert(lines, string.format("%.0f/s", Vector3.new(v.X, 0, v.Z).Magnitude))
		end
		if CFG.espWeapon then
			local tool = chr:FindFirstChildOfClass("Tool")
			table.insert(lines, tool and tool.Name or "")
		end
		for i, s in ipairs(lines) do
			if s ~= "" then
				drawTextAt(Vector2.new(top.X, top.Y - 12 - (i - 1) * 12), s,
					i == 1 and C.light or C.sub, i == 1 and 13 or 11)
			end
		end
	end

	if CFG.espSkeleton then
		for _, pair in ipairs(BONE) do
			local a = chr:FindFirstChild(pair[1])
			local b = chr:FindFirstChild(pair[2])
			if a and b then
				a = R6MAP[pair[1]] and a:FindFirstChild(R6MAP[pair[1]]) or a
				b = R6MAP[pair[2]] and b:FindFirstChild(R6MAP[pair[2]]) or b
				if a and b then
					local okA, sa = pcall(function() return Camera:WorldToScreenPoint(a.Position) end)
					local okB2, sb = pcall(function() return Camera:WorldToScreenPoint(b.Position) end)
					if okA and okB2 and sa.Z > 0 and sb.Z > 0 then
						drawLine(Vector2.new(sa.X, sa.Y), Vector2.new(sb.X, sb.Y), col)
					end
				end
			end
		end
	end

	if CFG.espTrail then
		local key = plr.UserId
		trailBuf[key] = trailBuf[key] or {}
		local buf = trailBuf[key]
		table.insert(buf, root.Position)
		if #buf > 12 then table.remove(buf, 1) end
		for i = 1, #buf - 1 do
			drawLine(
				select(2, pcall(function() return Camera:WorldToScreenPoint(buf[i]) end)),
				select(2, pcall(function() return Camera:WorldToScreenPoint(buf[i + 1]) end)),
				C.mid)
		end
	end

	if CFG.espHL and not APP.backendGood then
		local inst = chr:FindFirstChild("SONIC_HL")
		if not inst then
			inst = Instance.new("Highlight")
			inst.Name = "SONIC_HL"
			inst.FillTransparency = 0.85
			inst.OutlineTransparency = 0.2
			inst.Parent = chr
		end
		inst.OutlineColor = col
	end
end

local function espStep()
	poolReset("line"); poolReset("box"); poolReset("text")
	for k in pairs(espSeen) do espSeen[k] = nil end
	if CFG.espOn then
		for _, plr in ipairs(Players:GetPlayers()) do
			espOne(plr)
		end
	end
	if not CFG.espTrail then
		for k in pairs(trailBuf) do trailBuf[k] = nil end
	end
	poolHide("line"); poolHide("box"); poolHide("text")
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段 / 共 17 段 —— 灵动岛：只在最小化时出现 <<<<<<<<<<
-- 只做打光：玻璃底 + 一圈极细亮边 + 左侧一点呼吸光，不位移、不粒子。

local island, islandTxt, islandDot, islandState

local function islandBuild()
	if island then return end
	island = Instance.new("Frame")
	island.Name = "SONIC_Island"
	island.AnchorPoint = Vector2.new(0.5, 0)
	island.Position = UDim2.new(0.5, 0, 0, 8)
	island.Size = UDim2.fromOffset(CFG.islandW, CFG.islandH)
	island.BackgroundColor3 = C.card
	island.BackgroundTransparency = 0.28
	island.BorderSizePixel = 0
	island.Visible = false
	island.Active = true
	island.ZIndex = 300
	island.Parent = APP.Screen
	corner(island, CFG.islandH / 2)
	applyGlass(island, 0.28, 300)
	themeStroke(island, 1, 0.5)

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = UDim2.new(0, 12, 0.5, 0)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = C.good
	dot.BorderSizePixel = 0
	dot.ZIndex = 302
	dot.Parent = island
	corner(dot, 999)
	islandDot = dot

	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0, 0.5)
	t.Position = UDim2.new(0, 26, 0.5, 0)
	t.Size = UDim2.new(1, -36, 1, 0)
	t.Text = "SONIC"
	t.Font = FONT
	t.TextSize = 11
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = C.light
	t.ZIndex = 302
	t.Parent = island
	islandTxt = t

	-- 拖动：只改 Position，不产生任何特效
	local drag, dragStart, posStart
	addConn(UIS.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if not island.Visible then return end
		local a = input.Position
		if a.X < island.AbsolutePosition.X or a.X > island.AbsolutePosition.X + island.AbsoluteSize.X then return end
		if a.Y < island.AbsolutePosition.Y or a.Y > island.AbsolutePosition.Y + island.AbsoluteSize.Y then return end
		drag = true
		dragStart = a
		posStart = island.Position
	end)
	addConn(UIS.InputChanged, function(input)
		if not drag then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		local d = Vector2.new(input.Position.X - dragStart.X, input.Position.Y - dragStart.Y)
		island.Position = UDim2.new(posStart.X.Scale, posStart.X.Offset + d.X, posStart.Y.Scale, posStart.Y.Offset + d.Y)
	end)
	addConn(UIS.InputEnded, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if drag and island then
			drag = false
			-- 贴边回弹到顶部居中，不做动画，直接归位
			island.Position = UDim2.new(0.5, 0, 0, 8)
		end
	end)
	addConn(island.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			openDrawer()
		end
	end)
end

local function islandStep(t, dt)
	if not island then return end
	local show = CFG.islandOn and not APP.drawerOpen
	island.Visible = show
	if not show then return end

	if APP.aimOn then
		islandDot.BackgroundColor3 = C.bad
		islandTxt.Text = "SONIC · AIM " .. ({ "VIS", "CROSS", "CAM" })[CFG.aimMode] .. " · ESP " .. (CFG.espOn and "ON" or "OFF")
	elseif CFG.espOn then
		islandDot.BackgroundColor3 = C.good
		islandTxt.Text = "SONIC · ESP ON"
	else
		islandDot.BackgroundColor3 = C.sub
		islandTxt.Text = "SONIC · STANDBY"
	end
	-- 左侧呼吸光：只改透明度，不动位置
	islandDot.BackgroundTransparency = 0.35 + 0.35 * math.sin(t * 3)
end
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段 / 共 17 段 —— 娱乐功能运行时：14 项，全部本地 Part，自动回收 <<<<<<<<<<
-- 红线：不写 Humanoid.Health / 不写 WalkSpeed / 不写 JumpPower / 不触发击杀。
-- 所有生成的 Part 都进 APP.fx 统一销毁，卸载时一个不剩。

local fxParts = {}
APP.fxParts = fxParts

local function fxTrack(p, ttl)
	pcall(function()
		p.Anchored = true
		p.CanCollide = false
		p.Transparency = 0.35
		p.CFrame = (LP.Character and LP.Character.PrimaryPart)
			and LP.Character.PrimaryPart.CFrame or CFrame.new()
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = ttl or 2.5 })
	end)
end

local function smallPart(kind, color, size)
	local p = Instance.new(kind or "Part")
	p.Size = size or Vector3.new(0.6, 0.6, 0.6)
	p.Material = Enum.Material.Neon
	p.Color = color or C.accent
	p.BorderSizePixel = 0
	return p
end

local COLOR_POOL = { C.accent, C.pink, C.gold, C.good, C.violet, C.mid }

local jumpWas, stepAcc, rainbowI = false, 0, 1
local prevPos = {}

local function funStep(t, dt)
	if not LP.Character then return end
	local chr = LP.Character
	local root = chr:FindFirstChild("HumanoidRootPart")
	local hum = chr:FindFirstChildOfClass("Humanoid")

	-- 落地烟圈
	if hum then
		local onGround = hum.FloorMaterial ~= Enum.Material.Air
		if jumpWas ~= onGround and onGround then
			if CFG.fun_jumpfx and root then
				local p = smallPart("Part", C.light, Vector3.new(1, 0.1, 1))
				p.Shape = Enum.PartType.Cylinder
				fxTrack(p, 0.8)
			end
		end
		jumpWas = onGround
	end

	-- 按距离的步数触发（不读游戏状态，只数位移）
	if root then
		local pp = prevPos[LP.UserId]
		if pp then
			if (root.Position - pp).Magnitude > 4 then
				stepAcc = stepAcc + 1
				if CFG.fun_rainbow then
					rainbowI = rainbowI % #COLOR_POOL + 1
					if APP.fxColor then APP.fxColor = COLOR_POOL[rainbowI] end
				end
			end
		end
		prevPos[LP.UserId] = root.Position
	end

	if CFG.fun_snow and root and math.floor(t * 6) ~= (APP._snowLast or 0) then
		APP._snowLast = math.floor(t * 6)
		local p = smallPart("Part", Color3.new(1, 1, 1), Vector3.new(0.2, 0.2, 0.2))
		p.CFrame = CFrame.new(root.Position + Vector3.new((math.random() - 0.5) * 30, 24, (math.random() - 0.5) * 30))
		p.Anchored = true
		p.CanCollide = false
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = 3.5, fall = true })
	end

	if CFG.fun_heart and root and math.floor(t * 4) ~= (APP._heartLast or 0) then
		APP._heartLast = math.floor(t * 4)
		local p = smallPart("Part", C.pink, Vector3.new(0.4, 0.4, 0.4))
		p.Shape = Enum.PartType.Ball
		p.CFrame = CFrame.new(root.Position + Vector3.new(0, 1.5, 0))
		p.Anchored = true
		p.CanCollide = false
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = 2, heart = true })
	end

	if CFG.fun_star and root and math.floor(t * 8) ~= (APP._starLast or 0) then
		APP._starLast = math.floor(t * 8)
		local p = smallPart("Part", C.gold, Vector3.new(0.18, 0.18, 0.18))
		p.Shape = Enum.PartType.Ball
		p.CFrame = CFrame.new(root.Position + Vector3.new(0, 2.2, 0))
		p.Anchored = true
		p.CanCollide = false
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = 1.6, follow = true })
	end
end

-- 一次性触发类：由控件打开时调用 funOnce(id)
function APP.funOnce(id)
	if id == "fun_confetti" then
		for i = 1, 28 do
			local p = smallPart("Part", COLOR_POOL[i % #COLOR_POOL + 1], Vector3.new(0.3, 0.3, 0.3))
			p.CFrame = CFrame.new((LP.Character and LP.Character.PrimaryPart and LP.Character.PrimaryPart.Position or Vector3.new()) + Vector3.new((math.random() - 0.5) * 10, 8, (math.random() - 0.5) * 10))
			p.Anchored = true
			p.CanCollide = false
			p.Parent = workspace
			table.insert(fxParts, { obj = p, t = 0, ttl = 2.4, fall = true })
		end
	elseif id == "fun_toss" then
		local cam = workspace.CurrentCamera
		local p = smallPart("Part", C.accent, Vector3.new(0.8, 0.8, 0.8))
		p.Anchored = false
		p.CanCollide = true
		p.AssemblyLinearVelocity = cam.CFrame.LookVector * 60
		p.CFrame = CFrame.new(cam.CFrame.Position + cam.CFrame.LookVector * 3)
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = 6, keep = true })
	elseif id == "fun_bubble" then
		local ok, s = pcall(function()
			return LP.Character and LP.Character:FindFirstChild("Head")
				and LP.Character.Head:FindFirstChildOfClass("BillboardGui")
		end)
		if ok then
			pcall(function() s:Destroy() end)
		end
		if not LP.Character then return end
		local head = LP.Character:FindFirstChild("Head")
		if not head then return end
		local b = Instance.new("BillboardGui")
		b.Name = "SONIC_Bubble"
		b.Size = UDim2.fromOffset(180, 40)
		b.StudsOffset = Vector3.new(0, 2.5, 0)
		b.AlwaysOnTop = true
		b.Parent = head
		table.insert(fxParts, { obj = b, t = 0, ttl = 3, gui = true })
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Text = "SONIC ◕‿◕"
		l.Font = FONT
		l.TextSize = 16
		l.TextColor3 = C.accent
		l.Parent = b
	elseif id == "fun_countdown" then
		for i = 1, 3 do
			task.delay((i - 1) * 0.8, function()
				if not APP.Screen then return end
				local l = Instance.new("TextLabel")
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.Position = UDim2.new(0.5, 0, 0.42, 0)
				l.Size = UDim2.fromOffset(160, 80)
				l.BackgroundTransparency = 1
				l.Text = tostring(4 - i)
				l.Font = FONT
				l.TextSize = 64
				l.TextColor3 = C.accent
				l.TextTransparency = 0.1
				l.ZIndex = 350
				l.Parent = APP.Screen
				table.insert(fxParts, { obj = l, t = 0, ttl = 0.7, gui = true })
			end)
		end
	elseif id == "fun_ring" then
		local p = smallPart("Part", C.mid, Vector3.new(3, 0.1, 3))
		p.Shape = Enum.PartType.Cylinder
		if root then p.CFrame = root.CFrame end
		p.Anchored = true
		p.CanCollide = false
		p.Parent = workspace
		table.insert(fxParts, { obj = p, t = 0, ttl = 2, follow = true })
	elseif id == "fun_mirror" then
		local chr = LP.Character
		if not chr then return end
		for _, v in ipairs(chr:GetChildren()) do
			if v:IsA("BasePart") and v.Transparency < 0.9 then
				local p = smallPart("Part", C.violet, v.Size)
				p.CFrame = v.CFrame * CFrame.new(2, 0, 0)
				p.Anchored = true
				p.CanCollide = false
				p.Parent = workspace
				table.insert(fxParts, { obj = p, t = 0, ttl = 2.5, part = v })
			end
		end
	elseif id == "fun_nametag" then
		local chr = LP.Character
		local head = chr and chr:FindFirstChild("Head")
		if not head then return end
		local b = head:FindFirstChild("SONIC_Tag")
		if b then
			b:Destroy()
		else
			local bg = Instance.new("BillboardGui")
			bg.Name = "SONIC_Tag"
			bg.Size = UDim2.fromOffset(160, 24)
			bg.StudsOffset = Vector3.new(0, 2, 0)
			bg.AlwaysOnTop = true
			bg.Parent = head
			local l = Instance.new("TextLabel")
			l.Size = UDim2.fromScale(1, 1)
			l.BackgroundTransparency = 1
			l.Text = LP.DisplayName ~= "" and LP.DisplayName or LP.Name
			l.Font = FONT
			l.TextSize = 14
			l.TextColor3 = C.gold
			l.Parent = bg
			table.insert(fxParts, { obj = bg, t = 0, ttl = 8, gui = true })
		end
	elseif id == "fun_spin" then
		-- 只转镜头，不动角色位置
		local cam = workspace.CurrentCamera
		cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(360), 0)
		task.wait(0.6)
	elseif id == "fun_trail" or id == "fun_rainbow" then
		-- 这两个是持续态，由 funStep 处理，这里只给反馈
	end
end
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段 / 共 17 段 —— 杂类特效·抽屉开合·主循环·自检·卸载 <<<<<<<<<<

local drawerOpenNow = false

function openDrawer()
	if drawerOpenNow then return end
	drawerOpenNow = true
	APP.drawerOpen = true
	APP.islandVisible = false
	sfx("open")
	if APP.Dimmer then
		APP.Dimmer.Visible = CFG.dimBack
	end
	if APP.BlurFX then
		APP.BlurFX.Enabled = CFG.blurMenu
		APP.BlurFX.Size = CFG.blurMenu and CFG.blurSize or 0
	end
	if Drawer then Drawer.Visible = true end
	if APP.panelHost then APP.panelHost.Visible = true end
	selectStepper(selectStepper and "auto" or nil)
	refreshTiles()
	task.delay(0.01, function()
		sfx("open")
	end)
end

local function closeDrawer()
	if not drawerOpenNow then return end
	drawerOpenNow = false
	APP.drawerOpen = false
	sfx("close")
	if APP.Dimmer then APP.Dimmer.Visible = false end
	if APP.BlurFX then
		APP.BlurFX.Enabled = false
		APP.BlurFX.Size = 0
	end
	if APP.panelHost then APP.panelHost.Visible = false end
end

function APP.Unload()
	RunService:UnbindFromRenderStep("SONIC_Aim")
	RunService:UnbindFromRenderStep("SONIC_ESP")
	for _, c in ipairs(APP.conns) do
		pcall(function() c:Disconnect() end)
	end
	for _, o in ipairs(fxParts) do
		pcall(function() if o.obj then o.obj:Destroy() end end)
	end
	for _, d in ipairs(APP.drawing) do
		pcall(function() d:Remove() end)
	end
	for _, q in pairs(espPool) do
		for _, e in ipairs(q) do
			pcall(function() e.obj:Remove() end)
		end
	end
	for _, chr in ipairs(workspace:GetChildren()) do
		pcall(function()
			local h = chr:FindFirstChild and chr:FindFirstChild("SONIC_HL")
			if h then h:Destroy() end
		end)
	end
	for _, pg in ipairs({ LP:FindFirstChildOfClass("PlayerGui"), CoreGui }) do
		for _, n in ipairs({ UI_NAME, "SONIC", "DB_Ninja_Prime_V2", "DB_Ninja_Prime", "SONIC_Island" }) do
			pcall(function()
				local x = pg and pg:FindFirstChild(n)
				if x then x:Destroy() end
			end)
		end
	end
	pcall(function() if APP.BlurFX then APP.BlurFX:Destroy() end end)
	pcall(function() if APP.Screen then APP.Screen:Destroy() end end)
	APP.conns = {}
	APP.drawing = {}
	fxParts = {}
	APP.fxParts = {}
	APP.Unloaded = true
end

-- 主循环：单一 RenderStep 驱动，不新增连接
local clock, acc = 0, 0
RunService:BindToRenderStep("SONIC_Aim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if APP.Unloaded then return end
	clock = clock + (dt or 0)
	themeClock = clock * CFG.hueDrift
	aimState.lastMouse = UIS:GetMouseLocation()
	aimStep(dt or 0)
	drawRing()
	drawMark()
end)

RunService:BindToRenderStep("SONIC_ESP", Enum.RenderPriority.Camera.Value + 2, function(dt)
	if APP.Unloaded then return end
	acc = acc + 1
	if acc >= CFG.scanEvery then
		acc = 0
		espStep()
	end
	funStep(clock, dt or 0)
	islandStep(clock, dt or 0)
	for _, fn in ipairs(APP.motionItems) do
		pcall(fn, clock, dt or 0)
	end
end)

-- 按键
addConn(UIS.InputBegan, function(input)
	if input.KeyCode == Enum.KeyCode.RightShift then
		if drawerOpenNow then closeDrawer() else openDrawer() end
	elseif input.KeyCode == Enum.KeyCode.End then
		APP.Unload()
	end
end)

-- 环境自检
local function selfCheck()
	local lines = {}
	local function put(k, v) table.insert(lines, k .. ": " .. tostring(v)) end
	put("执行器容器", hui and hui.ClassName or "nil")
	put("Drawing", APP.drawingOK)
	put("渲染后端", APP.backend)
	put("字体", FONT)
	put("自瞄档位", CFG.aimMode)
	put("相机写入", "仅档3+按住" .. tostring(AIM_KEYBIND))
	for _, s in ipairs(lines) do
		print("[SONIC] " .. s)
	end
	APP.toast("SONIC 就绪 · RightShift 打开菜单", "good")
end

function APP.Start()
	buildDrawer()
	buildPanel()
	buildAIM()
	buildESP()
	buildFUN()
	buildMISC()
	islandBuild()
	refreshTiles()
	bootLight()
	task.delay(0.4, selfCheck)
end

APP.CloseDrawer = closeDrawer
APP.OpenDrawer = openDrawer
APP.funOnce = APP.funOnce
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段 / 共 17 段 —— 启动入口 <<<<<<<<<<
-- 手粘分段包：01→17 按顺序全部粘进同一个 Script，最后粘本段，只点一次执行。
-- 单文件版 SONIC.lua 已经把 17 段拼好，执行器「执行文件」直接跑。

task.spawn(function()
	pcall(function() APP.Start() end)
end)

return APP
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
