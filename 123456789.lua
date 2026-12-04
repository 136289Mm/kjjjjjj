-- 段01：基础 / 服务 / 全局 / 三套主题表（融合 Rayfield Theme + Fluent Themes + VS AddTheme）
Players = game:GetService("Players")
TS = game:GetService("TweenService")
UIS = game:GetService("UserInputService")
RS = game:GetService("RunService")
L = game:GetService("Lighting")
lp = Players.LocalPlayer
Tk = task
if type(Tk) ~= "table" then
    Tk = {
        spawn = function(f) coroutine.resume(coroutine.create(f)) end,
        wait = function(s) local a = tick() repeat wait() until tick() - a >= (s or 0) end,
        delay = function(s, f) spawn(function() wait(s or 0) f() end) end,
    }
end
function clamp(v, a, b)
    if v < a then return a end
    if v > b then return b end
    return v
end
function noise(i, k)
    local x = math.sin(i*12.9898 + k*78.233) * 43758.5453
    return x - math.floor(x)
end
function tw(o, prop, val, dur, style)
    pcall(function()
        local t = {} t[prop] = val
        TS:Create(o, TweenInfo.new(dur or 0.6, style or Enum.EasingStyle.Quart), t):Play()
    end)
end
function corner(o, r)
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0,r) c.Parent = o return c
end
function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke") s.Color = col s.Thickness = th or 1
    s.Transparency = tr or 0.4 s.Parent = o return s
end
function grad(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,c1),
        ColorSequenceKeypoint.new(1,c2)}) g.Rotation = rot or 90 g.Parent = o return g
end
-- 主题表：字段名沿用 Rayfield / VS 的公开叫法，值换成影刃三套
SH_THEMES = {
    carbon = {
        TextColor=Color3.fromRGB(238,244,252), Background=Color3.fromRGB(12,16,24),
        Topbar=Color3.fromRGB(18,24,34), Shadow=Color3.fromRGB(6,9,14),
        ElementBackground=Color3.fromRGB(22,29,40), SecondaryElementBackground=Color3.fromRGB(16,22,31),
        ElementStroke=Color3.fromRGB(58,74,92), AccentColor=Color3.fromRGB(92,214,232),
        SliderProgress=Color3.fromRGB(92,214,232), ToggleEnabled=Color3.fromRGB(92,214,232),
        SecondaryTextColor=Color3.fromRGB(138,158,178), Danger=Color3.fromRGB(255,92,110),
    },
    frost = {
        TextColor=Color3.fromRGB(232,246,255), Background=Color3.fromRGB(14,22,34),
        Topbar=Color3.fromRGB(20,32,48), Shadow=Color3.fromRGB(8,14,24),
        ElementBackground=Color3.fromRGB(26,40,58), SecondaryElementBackground=Color3.fromRGB(18,30,46),
        ElementStroke=Color3.fromRGB(72,110,140), AccentColor=Color3.fromRGB(150,226,255),
        SliderProgress=Color3.fromRGB(150,226,255), ToggleEnabled=Color3.fromRGB(150,226,255),
        SecondaryTextColor=Color3.fromRGB(150,180,206), Danger=Color3.fromRGB(255,120,140),
    },
    blood = {
        TextColor=Color3.fromRGB(255,238,238), Background=Color3.fromRGB(20,10,14),
        Topbar=Color3.fromRGB(34,14,20), Shadow=Color3.fromRGB(12,6,9),
        ElementBackground=Color3.fromRGB(40,18,26), SecondaryElementBackground=Color3.fromRGB(28,12,18),
        ElementStroke=Color3.fromRGB(112,48,60), AccentColor=Color3.fromRGB(255,96,110),
        SliderProgress=Color3.fromRGB(255,96,110), ToggleEnabled=Color3.fromRGB(255,96,110),
        SecondaryTextColor=Color3.fromRGB(190,140,150), Danger=Color3.fromRGB(255,72,84),
    },
}
SH = {
    conns={}, snap={}, mode="carbon", uiTheme="carbon", on=true,
    t=0, acc=0, rate=30, anchor=nil, introDone=false, introRig=nil,
    field=nil, sunBall=nil, moonBall=nil, spot=nil, surf=nil, ground=nil,
    pillars={}, fins={}, motes={}, prisms={},
    sky=nil, oldSky=nil, bloom=nil, cc=nil, rays=nil, dof=nil, atm=nil, blur=nil,
    mods={bloom=1,ray=1,dof=1,atm=1,blur=0,fog=1,bright=1,sat=1,con=1,expose=0.12},
    fxOn={bloom=true,cc=true,rays=true,dof=true,atm=true,blur=false,fog=true},
    weather="none", weatherRate=1, wind=0, autoTime=false, timeSpeed=1,
    clock=7.2, follow=true, dustOn=true, shadows=true, sunSpeed=1,
    cycle=false, cycleT=0, prismOn=true, custom={}, presets={}, presetOrder={},
    -- 实体跟随
    entOn=true, entRadius=48, entMax=64, entMode="all", entLit=8,
    entPool={}, entSlots={}, entScanT=0, entCount=0, entLightPool={},
}
SU = { pages={}, tabs={}, cur=nil, ready=false, scale=1, refreshers={}, themeObjs={} }
SH.reg = function(c) table.insert(SH.conns, c) return c end
METAL, NEON, SMOOTH = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic
function pickHost()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    ok, h = pcall(function() return game:GetService("CoreGui") end)
    if ok and h then return h end
    ok, h = pcall(function() return lp:WaitForChild("PlayerGui", 3) end)
    if ok and h then return h end
    return nil
end
host = pickHost()
for _, v in ipairs(host and host:GetChildren() or {}) do
    if v.Name == "YingRenUI" or v.Name == "YingRenIsland" or v.Name == "YingRenLoader" then
        pcall(function() v:Destroy() end)
    end
end
local LKEYS = {"Brightness","Ambient","OutdoorAmbient","ColorShift_Top",
    "ColorShift_Bottom","FogColor","FogStart","FogEnd","GlobalShadows",
    "ExposureCompensation","ClockTime","GeographicLatitude","Technology"}
for _, k in ipairs(LKEYS) do pcall(function() SH.snap[k] = L[k] end) end
function SH.restoreLighting()
    for k, v in pairs(SH.snap) do pcall(function() L[k] = v end) end
    pcall(function() if SH.sky then SH.sky:Destroy() SH.sky = nil end end)
    pcall(function() if SH.oldSky then SH.oldSky.Parent = L SH.oldSky = nil end end)
    for _, o in ipairs({SH.bloom,SH.cc,SH.rays,SH.dof,SH.atm,SH.blur}) do
        pcall(function() if o then o:Destroy() end end)
    end
    SH.bloom,SH.cc,SH.rays,SH.dof,SH.atm,SH.blur = nil,nil,nil,nil,nil,nil
end
function SH.T() return SH_THEMES[SH.uiTheme] or SH_THEMES.carbon end
print("[影刃] seg01 ok / 三套主题表 / 全局共享 / Lighting 快照")
-- 段02：16 套光影预设（冷刃向重调）
local function P(key, label, t)
    t.key = key t.label = label SH.presets[key] = t
    table.insert(SH.presetOrder, key)
end
P("carbon","碳刃",{bright=1.55,amb=Color3.fromRGB(52,64,80),out=Color3.fromRGB(68,84,102),
 top=Color3.fromRGB(120,190,214),bot=Color3.fromRGB(30,44,62),fog=Color3.fromRGB(60,84,104),
 fs=22,fe=380,clock=8.2,lat=32,bloom=1.10,bsize=58,thresh=0.72,sat=0.10,con=0.20,
 tint=Color3.fromRGB(210,238,248),ray=0.44,haze=0.9,density=0.30,
 atmCol=Color3.fromRGB(96,168,196),sun=Color3.fromRGB(150,226,240)})
P("dawn","晨光",{bright=2.25,amb=Color3.fromRGB(96,104,132),out=Color3.fromRGB(130,140,168),
 top=Color3.fromRGB(255,196,142),bot=Color3.fromRGB(92,120,158),fog=Color3.fromRGB(226,186,164),
 fs=26,fe=430,clock=7.1,lat=28,bloom=0.88,bsize=54,thresh=0.80,sat=0.12,con=0.10,
 tint=Color3.fromRGB(255,232,214),ray=0.64,haze=0.9,density=0.28,
 atmCol=Color3.fromRGB(255,198,158),sun=Color3.fromRGB(255,214,150)})
P("golden","黄金",{bright=2.6,amb=Color3.fromRGB(128,104,84),out=Color3.fromRGB(168,134,96),
 top=Color3.fromRGB(255,186,96),bot=Color3.fromRGB(120,92,72),fog=Color3.fromRGB(248,190,120),
 fs=20,fe=340,clock=17.4,lat=24,bloom=1.25,bsize=62,thresh=0.70,sat=0.28,con=0.20,
 tint=Color3.fromRGB(255,214,160),ray=0.92,haze=1.2,density=0.34,
 atmCol=Color3.fromRGB(255,176,104),sun=Color3.fromRGB(255,190,110)})
P("noon","正午",{bright=2.0,amb=Color3.fromRGB(120,132,150),out=Color3.fromRGB(168,182,200),
 top=Color3.fromRGB(220,236,255),bot=Color3.fromRGB(140,168,196),fog=Color3.fromRGB(206,224,240),
 fs=40,fe=560,clock=12.0,lat=20,bloom=0.42,bsize=40,thresh=0.92,sat=0.02,con=0.04,
 tint=Color3.fromRGB(240,248,255),ray=0.30,haze=0.5,density=0.18,
 atmCol=Color3.fromRGB(200,224,246),sun=Color3.fromRGB(255,248,226)})
P("dusk","昏影",{bright=1.82,amb=Color3.fromRGB(84,74,112),out=Color3.fromRGB(126,96,132),
 top=Color3.fromRGB(255,150,110),bot=Color3.fromRGB(72,64,116),fog=Color3.fromRGB(196,132,148),
 fs=22,fe=370,clock=18.1,lat=32,bloom=1.18,bsize=60,thresh=0.72,sat=0.22,con=0.18,
 tint=Color3.fromRGB(255,198,186),ray=0.80,haze=1.1,density=0.36,
 atmCol=Color3.fromRGB(228,140,140),sun=Color3.fromRGB(255,166,112)})
P("bluehour","蓝调",{bright=1.05,amb=Color3.fromRGB(48,66,112),out=Color3.fromRGB(62,84,138),
 top=Color3.fromRGB(112,150,224),bot=Color3.fromRGB(40,52,102),fog=Color3.fromRGB(86,110,168),
 fs=24,fe=330,clock=19.3,lat=38,bloom=1.05,bsize=58,thresh=0.68,sat=0.10,con=0.22,
 tint=Color3.fromRGB(190,214,255),ray=0.34,haze=0.9,density=0.32,
 atmCol=Color3.fromRGB(96,132,198),sun=Color3.fromRGB(150,190,255)})
P("night","夜靛",{bright=0.78,amb=Color3.fromRGB(38,52,84),out=Color3.fromRGB(46,62,96),
 top=Color3.fromRGB(92,128,196),bot=Color3.fromRGB(28,40,74),fog=Color3.fromRGB(40,58,96),
 fs=18,fe=310,clock=23.4,lat=40,bloom=1.38,bsize=66,thresh=0.60,sat=-0.04,con=0.24,
 tint=Color3.fromRGB(186,214,255),ray=0.10,haze=0.6,density=0.22,
 atmCol=Color3.fromRGB(86,124,190),sun=Color3.fromRGB(150,200,255)})
P("bloodmoon","血月",{bright=0.92,amb=Color3.fromRGB(72,30,38),out=Color3.fromRGB(98,38,46),
 top=Color3.fromRGB(192,58,62),bot=Color3.fromRGB(52,16,28),fog=Color3.fromRGB(122,36,44),
 fs=16,fe=280,clock=0.6,lat=44,bloom=1.55,bsize=70,thresh=0.56,sat=0.30,con=0.30,
 tint=Color3.fromRGB(255,170,164),ray=0.20,haze=1.0,density=0.38,
 atmCol=Color3.fromRGB(182,54,62),sun=Color3.fromRGB(255,96,84)})
P("aurora","极光",{bright=1.38,amb=Color3.fromRGB(46,86,96),out=Color3.fromRGB(58,104,112),
 top=Color3.fromRGB(140,255,214),bot=Color3.fromRGB(112,86,180),fog=Color3.fromRGB(72,140,150),
 fs=20,fe=390,clock=21.6,lat=62,bloom=1.62,bsize=74,thresh=0.54,sat=0.36,con=0.20,
 tint=Color3.fromRGB(190,255,236),ray=0.24,haze=0.8,density=0.30,
 atmCol=Color3.fromRGB(110,230,196),sun=Color3.fromRGB(160,255,220)})
P("storm","雷暴",{bright=0.95,amb=Color3.fromRGB(46,52,66),out=Color3.fromRGB(58,64,80),
 top=Color3.fromRGB(96,108,132),bot=Color3.fromRGB(32,38,52),fog=Color3.fromRGB(62,72,90),
 fs=12,fe=210,clock=15.0,lat=36,bloom=0.70,bsize=48,thresh=0.80,sat=-0.18,con=0.32,
 tint=Color3.fromRGB(190,204,224),ray=0.06,haze=1.4,density=0.52,
 atmCol=Color3.fromRGB(78,92,112),sun=Color3.fromRGB(178,196,220)})
P("fogcity","雾都",{bright=1.10,amb=Color3.fromRGB(96,96,104),out=Color3.fromRGB(116,116,126),
 top=Color3.fromRGB(186,186,196),bot=Color3.fromRGB(92,92,104),fog=Color3.fromRGB(168,168,178),
 fs=6,fe=150,clock=8.4,lat=48,bloom=0.55,bsize=44,thresh=0.86,sat=-0.22,con=0.14,
 tint=Color3.fromRGB(214,214,222),ray=0.10,haze=1.6,density=0.62,
 atmCol=Color3.fromRGB(150,152,164),sun=Color3.fromRGB(220,218,208)})
P("snow","雪原",{bright=1.85,amb=Color3.fromRGB(142,158,180),out=Color3.fromRGB(176,192,212),
 top=Color3.fromRGB(226,240,255),bot=Color3.fromRGB(158,180,206),fog=Color3.fromRGB(216,232,248),
 fs=14,fe=260,clock=10.2,lat=58,bloom=0.95,bsize=56,thresh=0.78,sat=-0.12,con=0.12,
 tint=Color3.fromRGB(232,244,255),ray=0.28,haze=1.1,density=0.40,
 atmCol=Color3.fromRGB(200,224,246),sun=Color3.fromRGB(236,246,255)})
P("neon","霓虹",{bright=1.20,amb=Color3.fromRGB(54,28,86),out=Color3.fromRGB(72,36,110),
 top=Color3.fromRGB(186,72,220),bot=Color3.fromRGB(30,18,72),fog=Color3.fromRGB(72,30,110),
 fs=14,fe=290,clock=22.2,lat=34,bloom=1.95,bsize=82,thresh=0.42,sat=0.48,con=0.28,
 tint=Color3.fromRGB(226,170,255),ray=0.30,haze=1.0,density=0.34,
 atmCol=Color3.fromRGB(140,60,190),sun=Color3.fromRGB(255,104,210)})
P("volcano","火山",{bright=1.30,amb=Color3.fromRGB(78,40,28),out=Color3.fromRGB(104,52,34),
 top=Color3.fromRGB(220,96,42),bot=Color3.fromRGB(56,22,18),fog=Color3.fromRGB(140,54,30),
 fs=10,fe=200,clock=16.8,lat=26,bloom=1.45,bsize=68,thresh=0.58,sat=0.34,con=0.34,
 tint=Color3.fromRGB(255,186,140),ray=0.36,haze=1.5,density=0.56,
 atmCol=Color3.fromRGB(212,84,40),sun=Color3.fromRGB(255,132,64)})
P("abyss","深海",{bright=0.85,amb=Color3.fromRGB(16,52,70),out=Color3.fromRGB(20,64,84),
 top=Color3.fromRGB(36,120,148),bot=Color3.fromRGB(8,32,54),fog=Color3.fromRGB(14,64,88),
 fs=8,fe=170,clock=13.5,lat=12,bloom=1.10,bsize=60,thresh=0.66,sat=0.16,con=0.26,
 tint=Color3.fromRGB(140,220,240),ray=0.14,haze=0.8,density=0.58,
 atmCol=Color3.fromRGB(24,104,136),sun=Color3.fromRGB(96,200,224)})
P("sakura","樱花",{bright=1.95,amb=Color3.fromRGB(140,112,130),out=Color3.fromRGB(176,140,158),
 top=Color3.fromRGB(255,206,220),bot=Color3.fromRGB(150,120,148),fog=Color3.fromRGB(240,196,212),
 fs=22,fe=360,clock=9.6,lat=36,bloom=1.05,bsize=58,thresh=0.74,sat=0.24,con=0.10,
 tint=Color3.fromRGB(255,226,236),ray=0.52,haze=0.9,density=0.28,
 atmCol=Color3.fromRGB(248,186,206),sun=Color3.fromRGB(255,224,214)})
print("[影刃] seg02 ok / 16 套预设 / 冷刃碳刃打底")
-- 段03：后处理栈 / 自有天空 / 逐项开关 / 主题应用到 UI
local function makeFX(cls)
    local o = nil
    pcall(function() o = Instance.new(cls) o.Parent = L end)
    return o
end
function SH.installFX()
    for _, o in ipairs({SH.bloom,SH.cc,SH.rays,SH.dof,SH.atm,SH.blur}) do
        pcall(function() if o then o:Destroy() end end)
    end
    SH.bloom,SH.cc,SH.rays,SH.dof,SH.atm,SH.blur = nil,nil,nil,nil,nil,nil
    pcall(function() if SH.sky then SH.sky:Destroy() SH.sky = nil end end)
    pcall(function() L.GlobalShadows = SH.shadows end)
    pcall(function() L.Technology = Enum.Technology.ShadowMap end)
    if not SH.oldSky then
        pcall(function()
            for _, c in ipairs(L:GetChildren()) do
                if c:IsA("Sky") then SH.oldSky = c c.Parent = nil break end
            end
        end)
    end
    pcall(function()
        SH.sky = Instance.new("Sky") SH.sky.Parent = L
        SH.sky.CelestialBodiesShown = true
        SH.sky.SunAngularSize = 13 SH.sky.MoonAngularSize = 10
        SH.sky.StarCount = 4200
    end)
    SH.bloom = makeFX("BloomEffect")
    SH.cc    = makeFX("ColorCorrectionEffect")
    SH.rays  = makeFX("SunRaysEffect")
    SH.dof   = makeFX("DepthOfFieldEffect")
    SH.atm   = makeFX("Atmosphere")
    SH.blur  = makeFX("BlurEffect")
    pcall(function() if SH.rays then SH.rays.Spread = 0.42 end end)
    pcall(function() if SH.dof then SH.dof.NearIntensity = 0 end end)
    pcall(function() if SH.blur then SH.blur.Size = 0 end end)
end
function SH.syncFXSwitches()
    pcall(function() if SH.bloom then SH.bloom.Enabled = SH.fxOn.bloom end end)
    pcall(function() if SH.cc then SH.cc.Enabled = SH.fxOn.cc end end)
    pcall(function() if SH.rays then SH.rays.Enabled = SH.fxOn.rays end end)
    pcall(function() if SH.dof then SH.dof.Enabled = SH.fxOn.dof end end)
    pcall(function() if SH.atm then SH.atm.Enabled = SH.fxOn.atm end end)
    pcall(function() if SH.blur then SH.blur.Enabled = SH.fxOn.blur end end)
    pcall(function() L.GlobalShadows = SH.shadows end)
end
function SU.applyTheme(name)
    if not SH_THEMES[name] then return end
    SH.uiTheme = name
    local T = SH.T()
    pcall(function()
        for _, e in ipairs(SU.themeObjs) do
            local o, field = e.o, e.k
            if o and o.Parent then pcall(function() o[field] = T[e.field] end) end
        end
    end)
    pcall(SU.refreshAll)
end
function SU.bind(o, prop, field)
    table.insert(SU.themeObjs, { o=o, k=prop, field=field })
    pcall(function() o[prop] = SH.T()[field] end)
end
function _G.YingRenTheme(name) pcall(SU.applyTheme, name) end
print("[影刃] seg03 ok / Bloom·调色·日晕·景深·大气·模糊 / 三套 UI 主题热切")
-- 段04：apply 平滑过渡 / 倍率 / 自定义槽 / 轮播
function SH.apply(name, dur)
    local p = SH.presets[name] or SH.custom[name]
    if not p then print("[影刃] 未知预设：" .. tostring(name)) return end
    SH.mode = name
    local d, m, fx = dur or 0.9, SH.mods, SH.fxOn
    tw(L,"Brightness",p.bright*m.bright,d)      tw(L,"Ambient",p.amb,d)
    tw(L,"OutdoorAmbient",p.out,d)              tw(L,"ColorShift_Top",p.top,d)
    tw(L,"ColorShift_Bottom",p.bot,d)
    if fx.fog then
        tw(L,"FogColor",p.fog,d) tw(L,"FogStart",p.fs,d) tw(L,"FogEnd",p.fe*m.fog,d)
    end
    tw(L,"ClockTime",p.clock,d) SH.clock = p.clock
    tw(L,"GeographicLatitude",p.lat,d)
    tw(L,"ExposureCompensation",m.expose,d)
    if SH.bloom then
        tw(SH.bloom,"Intensity",p.bloom*m.bloom,d) tw(SH.bloom,"Size",p.bsize,d)
        tw(SH.bloom,"Threshold",p.thresh,d)
    end
    if SH.cc then
        tw(SH.cc,"Saturation",p.sat*m.sat,d) tw(SH.cc,"Contrast",p.con*m.con,d)
        tw(SH.cc,"TintColor",p.tint,d)
    end
    if SH.rays then tw(SH.rays,"Intensity",p.ray*m.ray,d) end
    if SH.dof then tw(SH.dof,"FarIntensity",0.14*m.dof,d) end
    if SH.atm then
        tw(SH.atm,"Haze",p.haze,d) tw(SH.atm,"Density",p.density*m.atm,d)
        tw(SH.atm,"Color",p.atmCol,d)
    end
    if SH.blur then tw(SH.blur,"Size",m.blur*24,d) end
    pcall(function() if SH.sunBall then SH.sunBall.Color = p.sun end end)
    pcall(SH.syncFXSwitches)
    pcall(SU.refreshAll)
end
function SH.setMod(k, v)
    if SH.mods[k] == nil then return end
    SH.mods[k] = clamp(tonumber(v) or 1, 0, 3)
    pcall(function() SH.apply(SH.mode, 0.3) end)
end
function SH.toggleFX(k)
    if SH.fxOn[k] == nil then return end
    SH.fxOn[k] = not SH.fxOn[k]
    pcall(function() SH.apply(SH.mode, 0.3) end)
end
function SH.saveCustom(slot)
    local p = SH.presets[SH.mode] or SH.custom[SH.mode]
    if not p then return end
    local copy = {}
    for k, v in pairs(p) do copy[k] = v end
    copy.bright = p.bright*SH.mods.bright
    copy.label = "自定义 " .. tostring(slot)
    SH.custom[tostring(slot)] = copy
    print("[影刃] 已存自定义槽 " .. tostring(slot))
end
function SH.cycleStep()
    local o = SH.presetOrder
    if not o or #o == 0 then return end
    local i = 1
    for j, k in ipairs(o) do if k == SH.mode then i = j end end
    pcall(function() SH.apply(o[(i % #o) + 1], 1.2) end)
end
function _G.YingRenSet(name) pcall(function() SH.apply(name) end) end
function _G.YingRenSave(s) pcall(function() SH.saveCustom(s or "1") end) end
function _G.YingRenLoad(s) pcall(function() SH.apply(tostring(s or "1")) end) end
print("[影刃] seg04 ok / apply 逐项倍率 / 自定义槽 / 16 套轮播")
-- 段05：组合式加载 HUD —— CoreShun cinematic 留空 + Celestial ShowSteps + 旋转提示 + Vignette
LoadGui = nil
local LBg, LSteps, LLog, LBar, LTips, LToast, LVignette, LScan
local TIPS = {
    "刃 随 实 体 · 附 近 物 件 自 动 挂 光",
    "三 类 真 光 源 · Point / Spot / Surface",
    "十 六 套 预 设 · 逐 项 倍 率 可 调",
    "单 Heartbeat 驱 动 · 池 化 无 每 帧 造 件",
    "三 套 主 题 · carbon / frost / blood",
}
function SU.stage(txt, p)
    pcall(function()
        if LLog then
            table.insert(SU.logs, "> " .. tostring(txt))
            if #SU.logs > 5 then table.remove(SU.logs,1) end
            LLog.Text = table.concat(SU.logs,"\n")
        end
        if LTips then LTips.Text = TIPS[(math.floor((p or 0)*#TIPS)%#TIPS)+1] end
        if LBar then tw(LBar,"Size",UDim2.fromScale(clamp(p or 0,0,1),1),0.32) end
        if LSteps then
            local n = clamp(math.ceil((p or 0)*5),1,5)
            for i, s in ipairs(LSteps) do
                s.BackgroundColor3 = (i <= n) and SH.T().AccentColor or SH.T().ElementBackground
                s.BackgroundTransparency = (i <= n) and 0.05 or 0.62
            end
        end
    end)
end
function SU.toast(title, msg)
    pcall(function()
        if not LToast then return end
        local t = Instance.new("Frame", LToast)
        t.Size = UDim2.fromOffset(246,46) t.BackgroundColor3 = SH.T().Topbar
        t.BackgroundTransparency = 0.10 t.BorderSizePixel = 0 corner(t,10)
        stroke(t,SH.T().AccentColor,1,0.5)
        local a = Instance.new("TextLabel", t)
        a.Size = UDim2.new(1,-14,0,18) a.Position = UDim2.fromOffset(8,5)
        a.BackgroundTransparency = 1 a.Text = tostring(title)
        a.TextColor3 = SH.T().AccentColor a.Font = Enum.Font.GothamBold
        a.TextSize = 11 a.TextXAlignment = Enum.TextXAlignment.Left
        local b = Instance.new("TextLabel", t)
        b.Size = UDim2.new(1,-14,0,18) b.Position = UDim2.fromOffset(8,23)
        b.BackgroundTransparency = 1 b.Text = tostring(msg)
        b.TextColor3 = SH.T().SecondaryTextColor b.Font = Enum.Font.Gotham
        b.TextSize = 10 b.TextXAlignment = Enum.TextXAlignment.Left
        t.Position = UDim2.fromOffset(0,60)
        tw(t,"Position",UDim2.fromOffset(0,0),0.34,Enum.EasingStyle.Back)
        Tk.delay(3.2, function()
            pcall(function() tw(t,"BackgroundTransparency",1,0.3)
                Tk.delay(0.32, function() pcall(function() t:Destroy() end) end) end)
        end)
    end)
end
function SU.resetLoader()
    pcall(function() if LoadGui then LoadGui:Destroy() end end)
    SU.logs = {}
    if not host then return end
    LoadGui = Instance.new("ScreenGui")
    LoadGui.Name = "YingRenLoader" LoadGui.IgnoreGuiInset = true
    LoadGui.DisplayOrder = 9999 LoadGui.ResetOnSpawn = false
    if not pcall(function() LoadGui.Parent = host end) then LoadGui = nil return end
    LBg = Instance.new("Frame", LoadGui)
    LBg.Size = UDim2.fromScale(1,1) LBg.BackgroundColor3 = SH.T().Background
    LBg.BackgroundTransparency = 0.34 LBg.BorderSizePixel = 0
    grad(LBg, SH.T().Background, SH.T().Shadow, 90)
    LVignette = Instance.new("Frame", LBg)
    LVignette.Size = UDim2.fromScale(1,1) LVignette.BackgroundColor3 = SH.T().Shadow
    LVignette.BackgroundTransparency = 0.72 LVignette.BorderSizePixel = 0
    LScan = Instance.new("Frame", LBg)
    LScan.Size = UDim2.new(1,0,0,2) LScan.Position = UDim2.new(0,0,-0.04,0)
    LScan.BackgroundColor3 = SH.T().AccentColor LScan.BorderSizePixel = 0
    LScan.BackgroundTransparency = 0.20
    TS:Create(LScan, TweenInfo.new(1.9, Enum.EasingStyle.Linear,
        Enum.EasingDirection.InOut, -1), {Position = UDim2.new(0,0,1,0)}):Play()
    local Brand = Instance.new("TextLabel", LBg)
    Brand.Size = UDim2.new(1,0,0,58) Brand.Position = UDim2.new(0,0,0.06,0)
    Brand.BackgroundTransparency = 1 Brand.Text = "影  刃"
    Brand.TextColor3 = SH.T().TextColor Brand.Font = Enum.Font.GothamBold
    Brand.TextSize = 42 Brand.TextStrokeTransparency = 0.6
    Brand.TextStrokeColor3 = SH.T().AccentColor
    local Sub = Instance.new("TextLabel", LBg)
    Sub.Size = UDim2.new(1,0,0,20) Sub.Position = UDim2.new(0,0,0.06,56)
    Sub.BackgroundTransparency = 1 Sub.Text = "Y I N G R E N   ·   S H A D O W   B L A D E"
    Sub.TextColor3 = SH.T().AccentColor Sub.Font = Enum.Font.Gotham Sub.TextSize = 11
    local Term = Instance.new("Frame", LBg)
    Term.Size = UDim2.fromOffset(330,96) Term.Position = UDim2.new(0,18,1,-140)
    Term.BackgroundColor3 = SH.T().Shadow Term.BackgroundTransparency = 0.42
    Term.BorderSizePixel = 0 corner(Term,10)
    LLog = Instance.new("TextLabel", Term)
    LLog.Size = UDim2.new(1,-18,1,-12) LLog.Position = UDim2.fromOffset(9,6)
    LLog.BackgroundTransparency = 1 LLog.Text = ""
    LLog.TextColor3 = SH.T().AccentColor LLog.Font = Enum.Font.Code
    LLog.TextSize = 10 LLog.TextXAlignment = Enum.TextXAlignment.Left
    LLog.TextYAlignment = Enum.TextYAlignment.Top
    LTips = Instance.new("TextLabel", LBg)
    LTips.Size = UDim2.new(1,-36,0,20) LTips.Position = UDim2.new(0,18,1,-38)
    LTips.BackgroundTransparency = 1 LTips.Text = TIPS[1]
    LTips.TextColor3 = SH.T().SecondaryTextColor LTips.Font = Enum.Font.Gotham
    LTips.TextSize = 10 LTips.TextXAlignment = Enum.TextXAlignment.Left
    local BarBg = Instance.new("Frame", LBg)
    BarBg.Size = UDim2.new(1,-36,0,5) BarBg.Position = UDim2.new(0,18,1,-16)
    BarBg.BackgroundColor3 = SH.T().Shadow BarBg.BorderSizePixel = 0 corner(BarBg,3)
    LBar = Instance.new("Frame", BarBg)
    LBar.Size = UDim2.fromScale(0,1) LBar.BorderSizePixel = 0 corner(LBar,3)
    grad(LBar, SH.T().AccentColor, SH.T().Danger, 0)
    LSteps = {}
    for i = 1, 5 do
        local s = Instance.new("Frame", LBg)
        s.Size = UDim2.fromOffset(48,4) s.Position = UDim2.new(0.5,-130+(i-1)*54,1,-30)
        s.BackgroundColor3 = SH.T().ElementBackground s.BackgroundTransparency = 0.62
        s.BorderSizePixel = 0 corner(s,2) table.insert(LSteps, s)
    end
    LToast = Instance.new("Frame", LBg)
    LToast.Size = UDim2.fromOffset(250,220) LToast.Position = UDim2.new(1,-268,0,18)
    LToast.BackgroundTransparency = 1
    local lay = Instance.new("UIListLayout", LToast)
    lay.SortOrder = Enum.SortOrder.LayoutOrder lay.Padding = UDim.new(0,8)
    pcall(SU.stage, "初 始 化 光 影 栈", 0.02)
end
function SU.readyUp()
    if SU.ready then return end
    SU.ready = true
    pcall(function()
        local Flash = Instance.new("Frame", LBg)
        Flash.Size = UDim2.fromScale(1,1) Flash.BackgroundColor3 = SH.T().TextColor
        Flash.BackgroundTransparency = 0.88 Flash.BorderSizePixel = 0
        tw(Flash,"BackgroundTransparency",1,0.42)
        tw(LBg,"BackgroundTransparency",1,0.55)
        Tk.delay(0.58, function() pcall(function()
            if LoadGui then LoadGui:Destroy() end end) end)
    end)
    pcall(SU.showMain)
    pcall(SU.toast, "影刃就绪", "16 预设 · 实体跟随已开")
end
print("[影刃] seg05 ok / 组合式加载 HUD / 中央留空给 3D 演出")
-- 段06：组合式启动演出 A —— 碎刃建件（32 刃 / 24 环段 / 24 光球 / 棱核 / 冲击盘）
function SH.finishIntro()
    if SH.introDone then return end
    SH.introDone = true
    pcall(function() if SH.introRig then SH.introRig:Destroy() SH.introRig = nil end end)
end
function SH.buildIntro()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local f = hrp.CFrame.LookVector
    local flat = Vector3.new(f.X, 0, f.Z)
    if flat.Magnitude < 0.01 then flat = Vector3.new(0,0,-1) end
    local base = hrp.Position + flat.Unit*10 + Vector3.new(0,0.6,0)
    local rig = Instance.new("Model")
    rig.Name = "YingRenIntroRig" rig.Parent = workspace
    SH.introRig = rig
    local D = { base=base, blades={}, rings={}, motes={}, prisms={} }
    local T = SH.T()
    local function piece(cf, size, col, cls, shape, light, alpha)
        local p = Instance.new(cls)
        p.Size = size p.Color = col p.Material = NEON
        p.Anchored = true p.CanCollide = false p.Massless = true
        p.CFrame = cf p.Transparency = alpha or 1 p.Parent = rig
        if shape and cls == "Part" then p.Shape = shape end
        if light then
            pcall(function()
                local pl = Instance.new("PointLight")
                pl.Brightness = light pl.Range = 16 pl.Color = col pl.Shadows = true
                pl.Parent = p
            end)
        end
        return p
    end
    D.disc = piece(CFrame.new(base + Vector3.new(0,-1.5,0)), Vector3.new(2,0.04,2),
        T.AccentColor, "Part", Enum.PartType.Cylinder, 0, 0.55)
    for i = 1, 32 do
        local a = math.rad(i*(360/32))
        local r0 = 7 + noise(i,1)*7
        local from = base + Vector3.new(math.cos(a)*r0, 9+noise(i,2)*8, math.sin(a)*r0)
        local p = piece(CFrame.new(from) * CFrame.Angles(noise(i,3)*2,a,noise(i,4)*2),
            Vector3.new(0.20+noise(i,5)*0.24, 1.5+noise(i,6)*1.6, 0.10),
            i%4==0 and T.Danger or (i%3==0 and T.AccentColor or T.TextColor),
            "WedgePart", nil, (i%8==0) and 1.4 or 0, 1)
        local land = CFrame.new(base + Vector3.new(math.cos(a)*4.4, -0.7, math.sin(a)*4.4))
            * CFrame.Angles(0,-a,math.rad(-16))
        table.insert(D.blades, { p=p, land=land, a=a, batch=(i%4)+1 })
    end
    for layer = 1, 2 do
        for k = 1, 12 do
            local a = math.rad(k*30 + layer*15)
            local r0 = 13 + layer*4
            local p = piece(CFrame.new(base + Vector3.new(math.cos(a)*r0,1.0+layer*1.6,
                math.sin(a)*r0)) * CFrame.Angles(0,-a,0), Vector3.new(1.2,0.16,2.4),
                layer==2 and T.Danger or T.AccentColor, "WedgePart", nil, 0, 1)
            local r1 = 2.8 + layer*0.8
            local goal = CFrame.new(base + Vector3.new(math.cos(a)*r1,1.3+layer*0.9,
                math.sin(a)*r1)) * CFrame.Angles(0,-a+1.2,0)
            table.insert(D.rings, { p=p, goal=goal, layer=layer })
        end
    end
    for i = 1, 24 do
        local a = math.rad(i*15)
        local from = base + Vector3.new(math.cos(a)*(3+noise(i,7)*7), 7+noise(i,8)*7,
            math.sin(a)*(3+noise(i,9)*7))
        local p = piece(CFrame.new(from), Vector3.new(0.24,0.24,0.24),
            i%3==0 and T.Danger or T.AccentColor, "Part", Enum.PartType.Ball,
            (i%4==0) and 1.8 or 0, 1)
        local mid = CFrame.new(base + Vector3.new(math.cos(a)*5.0,-0.9,math.sin(a)*5.0))
        local goal = CFrame.new(base + Vector3.new(math.cos(a)*2.2,1.5+noise(i,10)*2.4,
            math.sin(a)*2.2))
        table.insert(D.motes, { p=p, mid=mid, goal=goal, a=a, batch=(i%3)+1 })
    end
    D.core = piece(CFrame.new(base + Vector3.new(0,-2.8,0)), Vector3.new(1.7,1.7,1.7),
        T.AccentColor, "Part", Enum.PartType.Ball, 3.4, 1)
    for i = 1, 8 do
        local a = math.rad(i*45)
        local p = piece(CFrame.new(base + Vector3.new(0,-2.8,0)), Vector3.new(0.36,1.0,0.12),
            i%2==0 and T.Danger or T.AccentColor, "WedgePart", nil, 0, 1)
        local goal = CFrame.new(base + Vector3.new(math.cos(a)*2.4,1.0,math.sin(a)*2.4))
            * CFrame.Angles(0,-a,math.rad(24))
        table.insert(D.prisms, { p=p, goal=goal, a=a })
    end
    return D
end
print("[影刃] seg06 ok / 32 碎刃·24 环段·24 光球·棱核八棱 / 全在 workspace")
-- 段07：组合式启动演出 B —— 五幕（压暗 / 碎刃插地 / 环绕收环 / 开刃爆亮 / 飞散入 UI）
function SH.playIntro3D(done)
    local D = SH.buildIntro()
    if not D then SH.finishIntro() pcall(done) return end
    local base, T = D.base, SH.T()
    local ok = pcall(function()
        -- 幕 I：IntroBlur 压暗（Orion / VS / Aries 的 IntroBlur 概念，交给真 Bloom/Blur）
        SU.stage("幕 I · 压 暗 环 境 / IntroBlur", 0.05)
        tw(L,"Brightness",0.10,0.32) tw(L,"FogEnd",64,0.32)
        TS:Create(D.disc, TweenInfo.new(0.72, Enum.EasingStyle.Quart), {
            Size = Vector3.new(34,0.04,34), Transparency = 0.70
        }):Play()
        -- 幕 II：四批碎刃 Bounce 下坠插地 + 回弹
        for batch = 1, 4 do
            local off = (batch-1)*0.26
            Tk.delay(0.10+off, function()
                pcall(function()
                    SU.stage("幕 II · 碎 刃 插 地  第 " .. batch .. "/4 批", 0.10+batch*0.08)
                    for _, e in ipairs(D.blades) do
                        if e.batch == batch then
                            TS:Create(e.p, TweenInfo.new(0.60, Enum.EasingStyle.Bounce), {
                                CFrame = e.land, Transparency = 0
                            }):Play()
                        end
                    end
                end)
            end)
            Tk.delay(0.72+off, function()
                pcall(function()
                    for _, e in ipairs(D.blades) do
                        if e.batch == batch then
                            local up = CFrame.new(e.land.Position + Vector3.new(0,0.62,0))
                            TS:Create(e.p, TweenInfo.new(0.18, Enum.EasingStyle.Back),
                                {CFrame = up}):Play()
                        end
                    end
                end)
            end)
        end
        -- 幕 III：环绕收环 + 光球吸附 + 棱核裂变（Celestial ShowSteps 分步镜像）
        Tk.delay(1.12, function()
            pcall(function()
                SU.stage("幕 III · 环 收 / 光 球 吸 附 / 棱 核 裂 变", 0.50)
                for _, e in ipairs(D.rings) do
                    TS:Create(e.p, TweenInfo.new(0.54, Enum.EasingStyle.Quart), {
                        CFrame = e.goal, Transparency = 0.16
                    }):Play()
                end
                for _, e in ipairs(D.motes) do
                    TS:Create(e.p, TweenInfo.new(0.62, Enum.EasingStyle.Bounce), {
                        CFrame = e.mid, Transparency = 0
                    }):Play()
                end
                for _, e in ipairs(D.prisms) do
                    TS:Create(e.p, TweenInfo.new(0.52, Enum.EasingStyle.Back), {
                        CFrame = e.goal, Transparency = 0
                    }):Play()
                end
                TS:Create(D.core, TweenInfo.new(0.50, Enum.EasingStyle.Bounce), {
                    CFrame = CFrame.new(base + Vector3.new(0,1.0,0)), Transparency = 0
                }):Play()
                pcall(function()
                    local pl = D.core:FindFirstChildOfClass("PointLight")
                    if pl then TS:Create(pl, TweenInfo.new(0.50),
                        {Brightness = 14, Range = 56}):Play() end
                end)
            end)
        end)
        Tk.delay(1.72, function()
            pcall(function()
                for _, e in ipairs(D.motes) do
                    TS:Create(e.p, TweenInfo.new(0.40, Enum.EasingStyle.Back),
                        {CFrame = e.goal}):Play()
                end
            end)
        end)
        -- 幕 IV：真光源爆亮 + 光影接管 + 冲击波（CoreShun 真实阶段完成感）
        Tk.delay(2.16, function()
            pcall(function()
                SU.stage("幕 IV · 光 源 爆 亮 / 接 管 全 局 光 影", 0.80)
                SH.installFX() SH.apply("carbon", 0.7) SH.buildField()
                SU.toast("光 影 接 管", "Point / Spot / Surface 已上线")
                for i, e in ipairs(D.blades) do
                    local a = e.a
                    TS:Create(e.p, TweenInfo.new(0.52, Enum.EasingStyle.Quart), {
                        CFrame = e.land + Vector3.new(math.cos(a)*10,5.2,math.sin(a)*10),
                        Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                    }):Play()
                end
                for _, e in ipairs(D.motes) do
                    TS:Create(e.p, TweenInfo.new(0.50, Enum.EasingStyle.Quart), {
                        CFrame = e.goal + Vector3.new(0,4.0,0),
                        Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                    }):Play()
                end
                for _, e in ipairs(D.rings) do
                    TS:Create(e.p, TweenInfo.new(0.46), {Transparency = 1}):Play()
                end
                for _, e in ipairs(D.prisms) do
                    TS:Create(e.p, TweenInfo.new(0.46), {Transparency = 1}):Play()
                end
                TS:Create(D.core, TweenInfo.new(0.48), {
                    Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                }):Play()
                TS:Create(D.disc, TweenInfo.new(0.55), {
                    Size = Vector3.new(46,0.04,46), Transparency = 1
                }):Play()
            end)
        end)
        -- 幕 V：真零件飞散 + Acrylic 主窗淡入
        Tk.delay(2.86, function()
            SH.finishIntro() SH.on = true
            SU.stage("幕 V · 影 刃 就 绪 / 进 入 控 制 台", 1)
            pcall(SU.readyUp)
            pcall(done)
        end)
    end)
    if not ok then SH.finishIntro() pcall(done) end
end
function _G.YingRenBoot()
    SH.introDone = false
    pcall(function() SU.ready = false end)
    pcall(SU.resetLoader)
    Tk.spawn(function() pcall(function()
        SH.playIntro3D(function() end) end) end)
    Tk.delay(4.2, function() pcall(SH.finishIntro) end)
end
print("[影刃] seg07 ok / 五幕组合演出 / 加载层只做状态镜像")
-- 段08：常驻光场 + 三类真光源 + 天气
function SH.buildField()
    pcall(function() if SH.field then SH.field:Destroy() end end)
    SH.field = Instance.new("Model")
    SH.field.Name = "YingRenField" SH.field.Parent = workspace
    SH.pillars, SH.fins, SH.motes, SH.prisms = {}, {}, {}, {}
    local T = SH.T()
    local function fp(cf, size, col, cls, shape, alpha, solid)
        local p = Instance.new(cls)
        p.Size = size p.Color = col p.Material = NEON
        p.Anchored = true p.CanCollide = solid and true or false p.Massless = true
        p.CFrame = cf p.Transparency = alpha p.Parent = SH.field
        if shape and cls == "Part" then p.Shape = shape end
        return p
    end
    for i = 1, 6 do
        local p = fp(CFrame.new(), Vector3.new(2.4+noise(i,1)*2.2,28,2.4+noise(i,1)*2.2),
            i%2==0 and T.AccentColor or T.TextColor, "Part", Enum.PartType.Cylinder, 0.78)
        table.insert(SH.pillars, { p=p, a=math.rad(i*60), r=7+noise(i,2)*9, ph=i*0.7 })
    end
    SH.sunBall = fp(CFrame.new(), Vector3.new(9,9,9), T.AccentColor,
        "Part", Enum.PartType.Ball, 0.16)
    pcall(function()
        local pl = Instance.new("PointLight")
        pl.Brightness = 2.4 pl.Range = 170 pl.Color = T.AccentColor pl.Shadows = true
        pl.Parent = SH.sunBall
    end)
    SH.moonBall = fp(CFrame.new(), Vector3.new(6.5,6.5,6.5), T.SecondaryTextColor,
        "Part", Enum.PartType.Ball, 0.24)
    pcall(function()
        local pl = Instance.new("PointLight")
        pl.Brightness = 0.9 pl.Range = 90 pl.Color = T.SecondaryTextColor pl.Shadows = true
        pl.Parent = SH.moonBall
    end)
    for i = 1, 4 do
        local p = Instance.new("WedgePart")
        p.Size = Vector3.new(1.0,9.5,5.2) p.Color = T.ElementBackground p.Material = SMOOTH
        p.Anchored = true p.CanCollide = true p.Transparency = 0.10 p.Parent = SH.field
        table.insert(SH.fins, { p=p, a=math.rad(i*90+20), r=18 })
    end
    for i = 1, 7 do
        local p = fp(CFrame.new(), Vector3.new(0.12,3.2,1.6),
            i%2==0 and T.Danger or T.AccentColor, "WedgePart", nil, 0.42)
        table.insert(SH.prisms, { p=p, a=math.rad(i*(360/7)), r=24 })
    end
    for i = 1, 12 do
        local p = fp(CFrame.new(), Vector3.new(0.22,0.22,0.22),
            i%3==0 and T.Danger or T.AccentColor, "Part", Enum.PartType.Ball, 0.26)
        table.insert(SH.motes, { p=p, ph=i*0.63, r=4+noise(i,3)*11 })
    end
    SH.ground = fp(CFrame.new(), Vector3.new(34,0.03,34), T.AccentColor,
        "Part", Enum.PartType.Cylinder, 0.88)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    SH.anchor = hrp and hrp.Position or Vector3.new(0,3,0)
    pcall(SH.buildLights) pcall(SH.buildWeather) pcall(SH.buildEntPool) pcall(SU.flare)
end
function SH.buildLights()
    if not SH.field then return end
    pcall(function()
        local a = Instance.new("Part")
        a.Name = "LightRig" a.Size = Vector3.new(0.2,0.2,0.2)
        a.Anchored = true a.CanCollide = false a.Transparency = 1 a.Parent = SH.field
        SH.lightRig = a
        local sp = Instance.new("SpotLight")
        sp.Name = "VolumeSpot" sp.Brightness = 3.2 sp.Range = 90
        sp.Angle = math.rad(42) sp.Face = Enum.NormalId.Bottom
        sp.Color = SH.T().AccentColor sp.Shadows = true sp.Parent = a
        SH.spot = sp
        local su = Instance.new("SurfaceLight")
        su.Name = "BounceSurface" su.Brightness = 1.1 su.Range = 34
        su.Face = Enum.NormalId.Top su.Color = SH.T().AccentColor su.Shadows = false
        su.Parent = SH.ground
        SH.surf = su
    end)
end
SH.WEATHER = {
    rain={rate=260,acc=-24,spread=6,col=Color3.fromRGB(170,210,255)},
    snow={rate=140,acc=-3,spread=24,col=Color3.fromRGB(240,248,255)},
    firefly={rate=45,acc=0.4,spread=60,col=Color3.fromRGB(190,255,150)},
    ash={rate=110,acc=0.8,spread=40,col=Color3.fromRGB(220,110,70)},
    petal={rate=90,acc=-1.2,spread=36,col=Color3.fromRGB(255,186,214)},
}
function SH.buildWeather()
    pcall(function()
        if not SH.field or SH.field:FindFirstChild("WeatherRig") then return end
        local rig = Instance.new("Part")
        rig.Name = "WeatherRig" rig.Size = Vector3.new(36,1,36)
        rig.Anchored = true rig.CanCollide = false rig.Transparency = 1 rig.Parent = SH.field
        SH.weatherRig = rig SH.emitters = {}
        for name, w in pairs(SH.WEATHER) do
            pcall(function()
                local pe = Instance.new("ParticleEmitter")
                pe.Name = name pe.Parent = rig pe.Rate = 0
                pe.Color = ColorSequence.new(w.col)
                pe.Acceleration = Vector3.new(SH.wind, w.acc, 0)
                pe.SpreadAngle = Vector2.new(w.spread, w.spread)
                pe.LightEmission = (name == "firefly") and 0.8 or 0
                pcall(function() pe.Speed = NumberRange.new(2,8) end)
                pcall(function() pe.Lifetime = NumberRange.new(2,5) end)
                pcall(function() pe.Size = NumberSequence.new(0.10,0.26) end)
                pe.Enabled = false
                SH.emitters[name] = pe
            end)
        end
    end)
end
function SH.setWeather(name)
    SH.weather = name or "none"
    pcall(function()
        for k, pe in pairs(SH.emitters) do
            local on = (k == SH.weather)
            pe.Enabled = on
            pe.Rate = on and math.floor((SH.WEATHER[k].rate or 60)*SH.weatherRate) or 0
        end
    end)
end
function SH.setWeatherRate(v)
    SH.weatherRate = clamp(tonumber(v) or 1, 0.1, 3)
    pcall(function() SH.setWeather(SH.weather) end)
end
function SH.setWind(v)
    SH.wind = clamp(tonumber(v) or 0, -20, 20)
    pcall(function()
        for k, pe in pairs(SH.emitters) do
            pe.Acceleration = Vector3.new(SH.wind, SH.WEATHER[k].acc, 0)
        end
    end)
end
print("[影刃] seg08 ok / 光场·双天体·投影鳍·折射片 / Point+Spot+Surface / 5 套粒子天气")
-- 段09：附近实体跟随 A —— 真扫描器（GetPartBoundsInRadius + 过滤 + 距离排序）
function SH.scanEntities(c, radius)
    local out, seen = {}, {}
    local function push(p)
        if not p or not p:IsA("BasePart") then return end
        if p:IsA("Terrain") then return end
        if p.Name == "YingRenField" or p.Name == "YingRenIntroRig" then return end
        local par = p.Parent
        if par then
            local mdl = par:FindFirstAncestorOfClass("Model")
            if mdl and (mdl.Name == "YingRenField" or mdl.Name == "YingRenIntroRig") then return end
            if lp.Character and (p:IsDescendantOf(lp.Character)) then return end
        end
        if p.Transparency >= 0.98 then return end
        local key = tostring(p:GetFullName())
        if seen[key] then return end
        seen[key] = true
        local pos = p.Position
        local d = (pos - c).Magnitude
        if d > radius then return end
        local sz = p.Size
        local vol = sz.X*sz.Y*sz.Z
        if vol < 0.02 or vol > 900000 then return end
        table.insert(out, { part=p, pos=pos, size=sz, d=d, key=key })
    end
    -- 首选 WorldRoot 区域查询；执行器不支持时降级为限流遍历
    local ok = pcall(function()
        local op = OverlapParams.new()
        op.MaxParts = 500
        op.FilterType = Enum.RaycastFilterType.Exclude
        local excl = {}
        pcall(function() if lp.Character then table.insert(excl, lp.Character) end end)
        pcall(function() if SH.field then table.insert(excl, SH.field) end end)
        pcall(function() if SH.introRig then table.insert(excl, SH.introRig) end end)
        op.FilterDescendantsInstances = excl
        for _, p in ipairs(workspace:GetPartBoundsInRadius(c, radius, op)) do push(p) end
    end)
    if not ok or #out == 0 then
        pcall(function()
            local n = 0
            for _, p in ipairs(workspace:GetDescendants()) do
                if p:IsA("BasePart") then
                    push(p) n = n + 1
                    if n > 1400 then break end
                end
            end
        end)
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end
function SH.setEntOn(v)
    SH.entOn = v == true or v == 1
    pcall(function()
        for _, s in ipairs(SH.entPool) do
            if not SH.entOn then
                for _, o in ipairs({s.ring, s.blade, s.wire, s.dot}) do
                    pcall(function() o.Visible = false end)
                end
            end
        end
    end)
end
function SH.setEntRadius(v) SH.entRadius = clamp(tonumber(v) or 48, 8, 140) end
function SH.setEntMax(v)
    SH.entMax = clamp(math.floor(tonumber(v) or 64), 8, 120)
    pcall(SH.buildEntPool)
end
function SH.setEntMode(v)
    if v == "ring" or v == "blade" or v == "wire" or v == "all" then SH.entMode = v end
end
function SH.setEntLit(v)
    SH.entLit = clamp(math.floor(tonumber(v) or 8), 0, 16)
    pcall(function()
        for i, pl in ipairs(SH.entLightPool) do pl.Enabled = (i <= SH.entLit) end
    end)
end
print("[影刃] seg09 ok / 真区域扫描 / 过滤角色与自身 / 距离排序 / 参数 API")
-- 段10：附近实体跟随 B —— 120 槽 × 4 件复用池，全预建不每帧造
function SH.buildEntPool()
    if not SH.field then return end
    pcall(function()
        for _, s in ipairs(SH.entPool) do
            for _, o in ipairs({s.ring, s.blade, s.wire, s.dot}) do
                pcall(function() if o then o:Destroy() end end)
            end
        end
        for _, pl in ipairs(SH.entLightPool) do
            pcall(function() pl:Destroy() end)
        end
    end)
    SH.entPool, SH.entSlots, SH.entLightPool = {}, {}, {}
    local T = SH.T()
    local function mk(cls, size, col, shape, alpha)
        local p = Instance.new(cls)
        p.Size = size p.Color = col p.Material = NEON
        p.Anchored = true p.CanCollide = false p.Massless = true
        p.Transparency = alpha p.Visible = false p.Parent = SH.field
        if shape and cls == "Part" then p.Shape = shape end
        return p
    end
    for i = 1, 120 do
        local s = {}
        s.ring = mk("Part", Vector3.new(2.0,0.05,2.0), T.AccentColor,
            Enum.PartType.Cylinder, 0.62)
        s.blade = mk("WedgePart", Vector3.new(0.16,1.1,0.5),
            (i%4==0) and T.Danger or T.AccentColor, nil, 0.30)
        s.wire = mk("Part", Vector3.new(0.05,0.05,2.0), T.SecondaryTextColor, nil, 0.48)
        s.dot = mk("Part", Vector3.new(0.20,0.20,0.20), T.TextColor,
            Enum.PartType.Ball, 0.24)
        s.cur = CFrame.new()
        s.spin = noise(i, 21)*math.pi*2
        s.active = false
        s.part = nil
        table.insert(SH.entPool, s)
        table.insert(SH.entSlots, s)
    end
    for i = 1, 16 do
        pcall(function()
            local hostpart = SH.entPool[i].dot
            local pl = Instance.new("PointLight")
            pl.Brightness = 1.5 pl.Range = 12 pl.Color = T.AccentColor
            pl.Shadows = false pl.Enabled = (i <= SH.entLit) pl.Parent = hostpart
            table.insert(SH.entLightPool, pl)
        end)
    end
    SH.entCount = 0
end
print("[影刃] seg10 ok / 120 槽 ×4 件 = 480 件跟随特效全预建 / 16 盏实体真光源")
-- 段11：附近实体跟随 C —— 绑定 / 回收 / 平滑 / 模式分派 / 配色随主题
function SH.bindEntities(list)
    local n = math.min(#list, SH.entMax)
    SH.entCount = n
    for i = 1, #SH.entSlots do
        local s = SH.entSlots[i]
        if i <= n then
            s.active = true
            s.part = list[i].part
            s.size = list[i].size
            s.pos = list[i].pos
            s.key = list[i].key
        else
            if s.active then
                s.active = false
                s.part = nil
                pcall(function()
                    for _, o in ipairs({s.ring, s.blade, s.wire, s.dot}) do
                        tw(o,"Transparency",1,0.28)
                        Tk.delay(0.30, function() pcall(function()
                            if not s.active then o.Visible = false end end) end)
                    end
                end)
            end
        end
    end
end
function SH.updateEntSlot(s, i, c, t)
    if not s.active or not s.part then return end
    local ok = pcall(function()
        if s.part.Parent == nil then s.active = false s.part = nil return end
        local p = s.part.Position
        local sz = s.size or Vector3.new(2,2,2)
        local r = clamp((sz.X+sz.Z)*0.28, 0.7, 5.0)
        local h = clamp(sz.Y*0.5, 0.3, 4.0)
        local T = SH.T()
        local pulse = 0.5 + 0.5*math.sin(t*1.6 + s.spin)
        local mode = SH.entMode
        -- 目标位：贴地环 / 悬浮刃 / 连接光丝 / 轮廓点
        local goalRing = CFrame.new(p.X, p.Y - h - 0.02, p.Z)
        local bladePos = p + Vector3.new(0, h + 1.1 + 0.35*pulse, 0)
        local goalBlade = CFrame.new(bladePos)
            * CFrame.Angles(0, t*0.8 + s.spin, math.rad(16)*math.sin(t*1.2+s.spin))
        local mid = (c + p)*0.5
        local goalWire = CFrame.new(mid, p) * CFrame.Angles(0,0,math.rad(90))
        local goalDot = CFrame.new(p + Vector3.new(0, h + 0.25, 0))
        s.cur = s.cur:Lerp(goalRing, 0.22)
        local showRing = (mode == "ring" or mode == "all")
        local showBlade = (mode == "blade" or mode == "all")
        local showWire = (mode == "wire" or mode == "all")
        local showDot = (mode == "all")
        pcall(function()
            s.ring.Visible = showRing and SH.entOn
            s.ring.CFrame = s.cur
            s.ring.Size = Vector3.new(r*2+0.3*pulse,0.05,r*2+0.3*pulse)
            s.ring.Transparency = 0.52 + 0.20*(1-pulse)
            s.ring.Color = T.AccentColor
            s.blade.Visible = showBlade and SH.entOn
            s.blade.CFrame = goalBlade
            s.blade.Size = Vector3.new(0.16, 0.9+0.5*pulse, 0.5)
            s.blade.Transparency = 0.22 + 0.22*(1-pulse)
            s.blade.Color = (i%4==0) and T.Danger or T.AccentColor
            s.wire.Visible = showWire and SH.entOn
            s.wire.CFrame = goalWire
            s.wire.Size = Vector3.new(0.05,0.05,(p-c).Magnitude*0.55)
            s.wire.Transparency = 0.40 + 0.28*(1-pulse)
            s.wire.Color = T.SecondaryTextColor
            s.dot.Visible = showDot and SH.entOn
            s.dot.CFrame = goalDot
            s.dot.Size = Vector3.new(0.18,0.18,0.18)*(1+0.4*pulse)
            s.dot.Transparency = 0.16 + 0.28*(1-pulse)
            s.dot.Color = T.TextColor
        end)
        pcall(function()
            local pl = SH.entLightPool[i]
            if pl then pl.Color = T.AccentColor pl.Brightness = 1.1 + 0.8*pulse end
        end)
    end)
    if not ok then s.active = false s.part = nil end
end
print("[影刃] seg11 ok / 四件套跟随 / Lerp 平滑 / 模式分派 / 主题配色")
-- 段12：单 Heartbeat 总驱动 —— 时间 / 双天体 / 光场 / 实体扫描 / 天气 / 轮播
function SH.setAutoTime(v) SH.autoTime = v == true or v == 1 end
function SH.setTimeSpeed(v) SH.timeSpeed = clamp(tonumber(v) or 1, 0.05, 6) end
function SH.setClock(v)
    SH.clock = clamp(tonumber(v) or 12, 0, 24)
    pcall(function() L.ClockTime = SH.clock end)
end
function SH.setShadows(v)
    SH.shadows = v == true or v == 1
    pcall(function() L.GlobalShadows = SH.shadows end)
    pcall(function()
        for _, b in ipairs({SH.sunBall, SH.moonBall}) do
            if b then local pl = b:FindFirstChildOfClass("PointLight")
                if pl then pl.Shadows = SH.shadows end end
        end
        if SH.spot then SH.spot.Shadows = SH.shadows end
    end)
end
function SH.setDust(v)
    SH.dustOn = v == true or v == 1
    pcall(function() for _, e in ipairs(SH.motes) do e.p.Visible = SH.dustOn end end)
end
function SH.setFollow(v) SH.follow = v == true or v == 1 end
function SH.setSunSpeed(v) SH.sunSpeed = clamp(tonumber(v) or 1, 0.1, 3) end
function SH.resetAnchor()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    SH.anchor = hrp and hrp.Position or Vector3.new(0,3,0)
end
SH.reg(RS.Heartbeat:Connect(function(dt)
    SH.acc = SH.acc + dt
    local step = 1 / SH.rate
    if SH.acc < step then return end
    local d = SH.acc
    SH.acc = 0
    SH.t = SH.t + d
    local t = SH.t
    if not SH.on or not SH.field then return end
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if SH.follow and hrp then
        SH.anchor = SH.anchor and SH.anchor:Lerp(hrp.Position, clamp(d*2.4,0,1)) or hrp.Position
    end
    local c = SH.anchor or Vector3.new(0,3,0)
    if SH.autoTime then
        SH.clock = (SH.clock + d*SH.timeSpeed*0.42) % 24
        pcall(function() L.ClockTime = SH.clock end)
    end
    pcall(function()
        local sa = (SH.clock/24)*math.pi*2*SH.sunSpeed + 0.6
        SH.sunBall.CFrame = CFrame.new(c + Vector3.new(
            math.cos(sa)*48, 20+math.sin(sa)*30, math.sin(sa)*48))
        local ma = sa + math.pi
        SH.moonBall.CFrame = CFrame.new(c + Vector3.new(
            math.cos(ma)*42, 20+math.sin(ma)*26, math.sin(ma)*42))
        local day = clamp(math.sin((SH.clock-6)/12*math.pi), 0, 1)
        local spl = SH.sunBall:FindFirstChildOfClass("PointLight")
        local mpl = SH.moonBall:FindFirstChildOfClass("PointLight")
        if spl then spl.Brightness = 0.7+2.0*day end
        if mpl then mpl.Brightness = 0.25+1.1*(1-day) end
        if SH.lightRig then SH.lightRig.CFrame = CFrame.new(c + Vector3.new(0,26,0)) end
        if SH.weatherRig then SH.weatherRig.CFrame = CFrame.new(c + Vector3.new(0,18,0)) end
    end)
    for _, e in ipairs(SH.pillars) do
        pcall(function()
            local sway = math.sin(t*0.5+e.ph)*1.5
            e.p.CFrame = CFrame.new(c.X+math.cos(e.a)*e.r+sway, c.Y+12,
                c.Z+math.sin(e.a)*e.r+sway*0.4)
                * CFrame.Angles(math.rad(9)*math.sin(t*0.3+e.ph), e.a,
                    math.rad(7)*math.cos(t*0.4+e.ph))
            e.p.Transparency = 0.72+0.11*math.sin(t*0.8+e.ph)
        end)
    end
    for _, e in ipairs(SH.fins) do
        pcall(function()
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(e.a)*e.r, c.Y+4.2,
                math.sin(e.a)*e.r)) * CFrame.Angles(0,-e.a,
                math.rad(10)*math.sin(t*0.35+e.a))
        end)
    end
    for _, e in ipairs(SH.prisms) do
        pcall(function()
            e.p.Visible = SH.prismOn
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(e.a+t*0.15)*e.r,
                c.Y+2.4+math.sin(t*0.6+e.a), math.sin(e.a+t*0.15)*e.r))
                * CFrame.Angles(0,-e.a+t*0.3, math.rad(14)*math.sin(t*0.5+e.a))
            e.p.Transparency = 0.36+0.16*math.sin(t*0.9+e.a)
        end)
    end
    for _, e in ipairs(SH.motes) do
        pcall(function()
            e.p.Visible = SH.dustOn
            local a = e.ph + t*0.34
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(a)*e.r,
                1.4+2.2*(0.5+0.5*math.sin(a*1.7)), math.sin(a*1.3)*e.r))
            e.p.Transparency = 0.18+0.24*(0.5+0.5*math.sin(t*1.1+e.ph))
        end)
    end
    pcall(function()
        SH.ground.CFrame = CFrame.new(c + Vector3.new(0,c.Y-1.35,0))
        SH.ground.Size = Vector3.new(34+2*math.sin(t*0.3),0.03,34+2*math.sin(t*0.3))
        SH.ground.Transparency = 0.86+0.06*math.sin(t*0.5)
    end)
    -- 实体跟随：扫描降频 0.25s，跟随每帧
    SH.entScanT = SH.entScanT + d
    if SH.entOn and SH.entScanT >= 0.25 then
        SH.entScanT = 0
        pcall(function() SH.bindEntities(SH.scanEntities(c, SH.entRadius)) end)
    end
    if SH.entOn then
        for i, s in ipairs(SH.entSlots) do
            if s.active and i <= SH.entMax then
                pcall(SH.updateEntSlot, s, i, c, t)
            end
        end
    end
    if SH.cycle then
        SH.cycleT = SH.cycleT + d
        if SH.cycleT >= 9 then SH.cycleT = 0 pcall(SH.cycleStep) end
    end
end))
print("[影刃] seg12 ok / 单连接 / 实体扫描 4Hz + 跟随 30Hz / 全场联动")
-- 段13：融合式主窗 A —— Fluent Acrylic 顶栏 + Nebula 图标导航 + TailUI 搜索 + Celestial 悬浮岛
MainGui, IslandGui, NavBar, ContentHolder = nil, nil, nil, nil
local Main, IslandBtn = nil, nil
local T = SH.T()
if host then
    IslandGui = Instance.new("ScreenGui")
    IslandGui.Name = "YingRenIsland" IslandGui.ResetOnSpawn = false
    IslandGui.IgnoreGuiInset = true
    pcall(function() IslandGui.Parent = host end)
    IslandBtn = Instance.new("TextButton", IslandGui)
    IslandBtn.Size = UDim2.fromOffset(54,54)
    IslandBtn.Position = UDim2.new(1,-74,0.5,0)
    IslandBtn.BackgroundColor3 = T.ElementBackground IslandBtn.BorderSizePixel = 0
    IslandBtn.Text = "刃" IslandBtn.TextColor3 = T.AccentColor
    IslandBtn.Font = Enum.Font.GothamBold IslandBtn.TextSize = 20
    IslandBtn.Visible = false corner(IslandBtn,27)
    grad(IslandBtn, T.ElementBackground, T.Topbar, 45)
    stroke(IslandBtn, T.AccentColor, 1.5, 0.4)
    SU.bind(IslandBtn,"BackgroundColor3","ElementBackground")
    SU.bind(IslandBtn,"TextColor3","AccentColor")
    local Halo = Instance.new("Frame", IslandGui)
    Halo.Size = UDim2.fromOffset(66,66) Halo.Position = UDim2.new(1,-80,0.5,-6)
    Halo.BackgroundColor3 = T.AccentColor Halo.BackgroundTransparency = 0.84
    Halo.BorderSizePixel = 0 Halo.Visible = false corner(Halo,33)
    TS:Create(Halo, TweenInfo.new(1.8, Enum.EasingStyle.Sine,
        Enum.EasingDirection.InOut, -1, true), {
        BackgroundTransparency = 0.52, Size = UDim2.fromOffset(74,74)
    }):Play()
    SU.Halo = Halo
    MainGui = Instance.new("ScreenGui")
    MainGui.Name = "YingRenUI" MainGui.ResetOnSpawn = false
    MainGui.IgnoreGuiInset = true
    pcall(function() MainGui.Parent = host end)
    Main = Instance.new("Frame", MainGui)
    Main.AnchorPoint = Vector2.new(0.5,0.5) Main.Position = UDim2.new(0.5,0,0.5,0)
    Main.Size = UDim2.fromOffset(620,430) Main.BackgroundColor3 = T.Background
    Main.BackgroundTransparency = 0.08 Main.BorderSizePixel = 0
    Main.ClipsDescendants = true Main.Visible = false
    corner(Main,14) stroke(Main, T.ElementStroke, 1.5, 0.3)
    grad(Main, T.Background, T.Shadow, 120)
    SU.bind(Main,"BackgroundColor3","Background")
    local Acrylic = Instance.new("Frame", Main)
    Acrylic.Size = UDim2.new(1,0,0,46) Acrylic.BackgroundColor3 = T.Topbar
    Acrylic.BackgroundTransparency = 0.18 Acrylic.BorderSizePixel = 0
    SU.bind(Acrylic,"BackgroundColor3","Topbar")
    local Glow = Instance.new("Frame", Main)
    Glow.Size = UDim2.new(1,0,0,2) Glow.BackgroundColor3 = T.AccentColor
    Glow.BorderSizePixel = 0 Glow.BackgroundTransparency = 0.22
    grad(Glow, T.AccentColor, T.Danger, 0)
    local TitleTxt = Instance.new("TextLabel", Acrylic)
    TitleTxt.Size = UDim2.fromOffset(140,46) TitleTxt.Position = UDim2.fromOffset(14,0)
    TitleTxt.BackgroundTransparency = 1 TitleTxt.Text = "影  刃"
    TitleTxt.TextColor3 = T.TextColor TitleTxt.Font = Enum.Font.GothamBold
    TitleTxt.TextSize = 17 TitleTxt.TextXAlignment = Enum.TextXAlignment.Left
    SU.bind(TitleTxt,"TextColor3","TextColor")
    SU.ModeTxt = Instance.new("TextLabel", Acrylic)
    SU.ModeTxt.Size = UDim2.fromOffset(180,46) SU.ModeTxt.Position = UDim2.fromOffset(150,0)
    SU.ModeTxt.BackgroundTransparency = 1 SU.ModeTxt.Text = "碳刃 · 影刃引擎"
    SU.ModeTxt.TextColor3 = T.AccentColor SU.ModeTxt.Font = Enum.Font.Gotham
    SU.ModeTxt.TextSize = 10 SU.ModeTxt.TextXAlignment = Enum.TextXAlignment.Left
    SU.bind(SU.ModeTxt,"TextColor3","AccentColor")
    local Search = Instance.new("TextBox", Acrylic)
    Search.Size = UDim2.fromOffset(150,26) Search.Position = UDim2.new(1,-166,0,10)
    Search.BackgroundColor3 = T.SecondaryElementBackground
    Search.BackgroundTransparency = 0.30 Search.BorderSizePixel = 0
    Search.PlaceholderText = "搜索页签 / 组件…" Search.PlaceholderColor3 = T.SecondaryTextColor
    Search.Text = "" Search.TextColor3 = T.TextColor
    Search.Font = Enum.Font.Gotham Search.TextSize = 10 corner(Search,7)
    SU.bind(Search,"BackgroundColor3","SecondaryElementBackground")
    SU.Search = Search
    local function topBtn(txt, x, col)
        local b = Instance.new("TextButton", Acrylic)
        b.Size = UDim2.fromOffset(24,24) b.Position = UDim2.new(1,-x,0,11)
        b.BackgroundColor3 = T.ElementBackground b.BackgroundTransparency = 0.35
        b.BorderSizePixel = 0 b.Text = txt b.TextColor3 = col
        b.Font = Enum.Font.GothamBold b.TextSize = 15 corner(b,7)
        return b
    end
    local CloseBtn, MinBtn, ZoomBtn = topBtn("×",30,T.Danger),
        topBtn("−",60,T.TextColor), topBtn("⤢",90,T.AccentColor)
    NavBar = Instance.new("Frame", Main)
    NavBar.Size = UDim2.fromOffset(120,368) NavBar.Position = UDim2.fromOffset(10,52)
    NavBar.BackgroundTransparency = 1
    ContentHolder = Instance.new("Frame", Main)
    ContentHolder.Size = UDim2.new(1,-140,1,-62)
    ContentHolder.Position = UDim2.fromOffset(130,52)
    ContentHolder.BackgroundTransparency = 1
    SU.Main, SU.Acrylic, SU.IslandBtn = Main, Acrylic, IslandBtn
    SU.zoom = function()
        SU.scale = (SU.scale == 1) and 1.16 or 1
        tw(Main,"Size",UDim2.fromOffset(620*SU.scale,430*SU.scale),0.32,
            Enum.EasingStyle.Back)
    end
    ZoomBtn.MouseButton1Click:Connect(function() pcall(SU.zoom) end)
    SU.toFloat = function()
        tw(Main,"Size",UDim2.fromOffset(40,40),0.30,Enum.EasingStyle.Back)
        Tk.delay(0.30, function() pcall(function()
            Main.Visible = false IslandBtn.Visible = true SU.Halo.Visible = true
            IslandBtn.Size = UDim2.fromOffset(0,0)
            tw(IslandBtn,"Size",UDim2.fromOffset(54,54),0.40,Enum.EasingStyle.Back)
        end) end)
    end
    CloseBtn.MouseButton1Click:Connect(function() pcall(SU.toFloat) end)
    MinBtn.MouseButton1Click:Connect(function() pcall(SU.toFloat) end)
    IslandBtn.MouseButton1Click:Connect(function() pcall(function()
        IslandBtn.Visible = false SU.Halo.Visible = false
        Main.Visible = true Main.Size = UDim2.fromOffset(0,0)
        Main.BackgroundTransparency = 0.08
        tw(Main,"Size",UDim2.fromOffset(620*SU.scale,430*SU.scale),0.46,
            Enum.EasingStyle.Back)
    end) end)
end
print("[影刃] seg13 ok / Acrylic 顶栏 / 搜索 / Dynamic Island 悬浮球 / 主题绑定")
-- 段14：融合式主窗 B —— 拖拽 / Toast / Permashow 键位列表 / Confirm 模态
local dragging, dragInput, dragStart, startPos
function SU.MakeDraggable(obj, target)
    if not obj or not target then return end
    pcall(function()
        obj.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false dragStart = i.Position startPos = target.Position
            end
        end)
        obj.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseMovement
                or i.UserInputType == Enum.UserInputType.Touch then dragInput = i end
        end)
        UIS.InputChanged:Connect(function(i)
            if i == dragInput and dragStart then
                local dl = i.Position - dragStart
                if math.abs(dl.X) > 3 or math.abs(dl.Y) > 3 then dragging = true end
                if dragging then
                    target.Position = UDim2.new(startPos.X.Scale,
                        startPos.X.Offset+dl.X, startPos.Y.Scale, startPos.Y.Offset+dl.Y)
                end
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                dragStart, dragInput = nil, nil
            end
        end)
    end)
end
if SU.Acrylic then
    pcall(SU.MakeDraggable, SU.Acrylic, SU.Main)
    pcall(SU.MakeDraggable, SU.IslandBtn, SU.IslandBtn)
end
function SU.showMain()
    pcall(function()
        if not SU.Main or SU.Main.Visible then return end
        SU.Main.Visible = true SU.Main.Size = UDim2.fromOffset(0,0)
        tw(SU.Main,"Size",UDim2.fromOffset(620,430),0.46,Enum.EasingStyle.Back)
        tw(SU.Main,"BackgroundTransparency",0.08,0.40)
    end)
end
-- Toast 通知（Celestial / Orion / Nebula 风格，挂在主窗内）
SU.ToastHost = nil
function SU.notify(title, msg)
    pcall(function()
        if not MainGui then return end
        if not SU.ToastHost then
            SU.ToastHost = Instance.new("Frame", MainGui)
            SU.ToastHost.Size = UDim2.fromOffset(240,240)
            SU.ToastHost.Position = UDim2.new(1,-256,1,-256)
            SU.ToastHost.BackgroundTransparency = 1
            local lay = Instance.new("UIListLayout", SU.ToastHost)
            lay.SortOrder = Enum.SortOrder.LayoutOrder lay.Padding = UDim.new(0,8)
        end
        local T2 = SH.T()
        local box = Instance.new("Frame", SU.ToastHost)
        box.Size = UDim2.fromOffset(240,48) box.BackgroundColor3 = T2.Topbar
        box.BackgroundTransparency = 0.08 box.BorderSizePixel = 0 corner(box,10)
        stroke(box, T2.AccentColor, 1, 0.5)
        local a = Instance.new("TextLabel", box)
        a.Size = UDim2.new(1,-14,0,18) a.Position = UDim2.fromOffset(8,5)
        a.BackgroundTransparency = 1 a.Text = tostring(title)
        a.TextColor3 = T2.AccentColor a.Font = Enum.Font.GothamBold
        a.TextSize = 11 a.TextXAlignment = Enum.TextXAlignment.Left
        local b = Instance.new("TextLabel", box)
        b.Size = UDim2.new(1,-14,0,18) b.Position = UDim2.fromOffset(8,24)
        b.BackgroundTransparency = 1 b.Text = tostring(msg)
        b.TextColor3 = T2.SecondaryTextColor b.Font = Enum.Font.Gotham
        b.TextSize = 10 b.TextXAlignment = Enum.TextXAlignment.Left
        tw(box,"BackgroundTransparency",0.08,0.3,Enum.EasingStyle.Back)
        Tk.delay(3.4, function()
            pcall(function() tw(box,"BackgroundTransparency",1,0.3)
                Tk.delay(0.32, function() pcall(function() box:Destroy() end) end) end)
        end)
    end)
end
-- Permashow 键位列表（Nebula 风格，右下常驻小条）
function SU.buildPermashow()
    pcall(function()
        if not MainGui then return end
        local T2 = SH.T()
        local p = Instance.new("Frame", MainGui)
        p.Name = "Permashow" p.Size = UDim2.fromOffset(190,92)
        p.Position = UDim2.new(1,-204,0,16)
        p.BackgroundColor3 = T2.Background p.BackgroundTransparency = 0.32
        p.BorderSizePixel = 0 corner(p,10) stroke(p,T2.ElementStroke,1,0.5)
        local h = Instance.new("TextLabel", p)
        h.Size = UDim2.new(1,-10,0,20) h.Position = UDim2.fromOffset(8,4)
        h.BackgroundTransparency = 1 h.Text = "影刃 · 键位"
        h.TextColor3 = T2.AccentColor h.Font = Enum.Font.GothamBold
        h.TextSize = 10 h.TextXAlignment = Enum.TextXAlignment.Left
        local rows = {"J 轮播预设 / K 昏影", "L 夜靛 / N 极光",
            "M 重演 / H 开关", "B 时间推进 / Y 实体跟随"}
        for i, r in ipairs(rows) do
            local x = Instance.new("TextLabel", p)
            x.Size = UDim2.new(1,-10,0,15) x.Position = UDim2.fromOffset(8,22+(i-1)*16)
            x.BackgroundTransparency = 1 x.Text = r
            x.TextColor3 = T2.SecondaryTextColor x.Font = Enum.Font.Gotham
            x.TextSize = 9 x.TextXAlignment = Enum.TextXAlignment.Left
        end
        SU.Permashow = p
    end)
end
function SU.confirm(title, content, onYes)
    pcall(function()
        if not MainGui then return end
        local T2 = SH.T()
        local ov = Instance.new("Frame", MainGui)
        ov.Size = UDim2.fromScale(1,1) ov.BackgroundColor3 = T2.Shadow
        ov.BackgroundTransparency = 0.45 ov.BorderSizePixel = 0 ov.ZIndex = 50
        local box = Instance.new("Frame", ov)
        box.Size = UDim2.fromOffset(280,140) box.AnchorPoint = Vector2.new(0.5,0.5)
        box.Position = UDim2.new(0.5,0,0.5,0)
        box.BackgroundColor3 = T2.Background box.BorderSizePixel = 0
        corner(box,12) stroke(box,T2.AccentColor,1.5,0.35)
        local a = Instance.new("TextLabel", box)
        a.Size = UDim2.new(1,-20,0,30) a.Position = UDim2.fromOffset(10,12)
        a.BackgroundTransparency = 1 a.Text = tostring(title)
        a.TextColor3 = T2.TextColor a.Font = Enum.Font.GothamBold a.TextSize = 14
        local b = Instance.new("TextLabel", box)
        b.Size = UDim2.new(1,-20,0,40) b.Position = UDim2.fromOffset(10,44)
        b.BackgroundTransparency = 1 b.Text = tostring(content)
        b.TextColor3 = T2.SecondaryTextColor b.Font = Enum.Font.Gotham
        b.TextSize = 11 b.TextWrapped = true
        local function mk(txt, x, col)
            local q = Instance.new("TextButton", box)
            q.Size = UDim2.fromOffset(120,30) q.Position = UDim2.fromOffset(x,96)
            q.BackgroundColor3 = col q.BorderSizePixel = 0 q.Text = txt
            q.TextColor3 = T2.TextColor q.Font = Enum.Font.GothamBold
            q.TextSize = 11 corner(q,8) return q
        end
        local yes = mk("确认", 16, T2.AccentColor)
        local no = mk("取消", 144, T2.ElementBackground)
        no.MouseButton1Click:Connect(function() pcall(function() ov:Destroy() end) end)
        yes.MouseButton1Click:Connect(function()
            pcall(function() ov:Destroy() end) pcall(onYes)
        end)
    end)
end
print("[影刃] seg14 ok / 拖拽 / Toast / Permashow / Confirm 模态")
-- 段15：模块工厂 A —— 左右分栏 Section / 卡片 / 数值行 / 按钮 / 开关
local function newPage(name)
    local p = Instance.new("ScrollingFrame", ContentHolder)
    p.Name = name p.Size = UDim2.fromScale(1,1)
    p.BackgroundTransparency = 1 p.BorderSizePixel = 0
    p.ScrollBarThickness = 2 p.ScrollBarImageColor3 = SH.T().AccentColor
    p.CanvasSize = UDim2.new(0,0,0,0) p.Visible = false
    local lay = Instance.new("UIListLayout", p)
    lay.SortOrder = Enum.SortOrder.LayoutOrder lay.Padding = UDim.new(0,6)
    local pad = Instance.new("UIPadding", p)
    pad.PaddingLeft = UDim.new(0,4) pad.PaddingRight = UDim.new(0,6)
    pad.PaddingTop = UDim.new(0,4)
    return { f=p, h=6 }
end
local function add(page, h)
    local T2 = SH.T()
    local f = Instance.new("Frame", page.f)
    f.Size = UDim2.new(1,0,0,h) f.BackgroundColor3 = T2.ElementBackground
    f.BackgroundTransparency = 0.30 f.BorderSizePixel = 0
    corner(f,9) stroke(f,T2.ElementStroke,1,0.6)
    SU.bind(f,"BackgroundColor3","ElementBackground")
    page.h = page.h + h + 6
    page.f.CanvasSize = UDim2.new(0,0,0,page.h+8)
    return f
end
local function label(parent, txt, x, w, h, size, col, bold, y)
    local t = Instance.new("TextLabel", parent)
    t.Size = UDim2.fromOffset(w,h) t.Position = UDim2.fromOffset(x,y or 0)
    t.BackgroundTransparency = 1 t.Text = txt
    t.TextColor3 = col or SH.T().TextColor
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextSize = size or 11 t.TextXAlignment = Enum.TextXAlignment.Left
    return t
end
local function head(page, txt)
    local f = add(page,22)
    f.BackgroundTransparency = 1
    pcall(function() local s = f:FindFirstChildOfClass("UIStroke")
        if s then s.Transparency = 1 end end)
    label(f,txt,6,380,22,11,SH.T().AccentColor,true)
end
local function stat(page, name, getv)
    local f = add(page,28)
    label(f,name,10,220,28,11,SH.T().SecondaryTextColor)
    local v = label(f,tostring(getv()),0,170,28,11,SH.T().TextColor,true)
    v.Position = UDim2.new(1,-182,0,0) v.TextXAlignment = Enum.TextXAlignment.Right
    local function rf() pcall(function() v.Text = tostring(getv()) end) end
    table.insert(SU.refreshers, rf)
end
local function btn(page, txt, cb, accent)
    local f = add(page,32)
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.new(1,-12,0,26) b.Position = UDim2.fromOffset(6,3)
    b.BackgroundColor3 = accent or SH.T().ElementBackground
    b.BackgroundTransparency = 0.25 b.BorderSizePixel = 0 b.Text = txt
    b.TextColor3 = SH.T().TextColor b.Font = Enum.Font.GothamBold
    b.TextSize = 11 b.AutoButtonColor = false corner(b,7)
    local sc = Instance.new("UIScale", b)
    b.MouseEnter:Connect(function() tw(b,"BackgroundTransparency",0.02,0.18) end)
    b.MouseLeave:Connect(function() tw(b,"BackgroundTransparency",0.25,0.18) end)
    b.MouseButton1Down:Connect(function() tw(sc,"Scale",0.94,0.10) end)
    b.MouseButton1Up:Connect(function()
        tw(sc,"Scale",1,0.22,Enum.EasingStyle.Back) pcall(cb)
    end)
end
local function toggle(page, name, getv, setv)
    local f = add(page,30)
    label(f,name,12,230,30,11,SH.T().TextColor)
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.fromOffset(64,22) b.Position = UDim2.new(1,-76,0,4)
    b.BackgroundColor3 = SH.T().ElementBackground b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
    corner(b,11)
    local function paint()
        local on = getv() == true or getv() == 1
        b.BackgroundColor3 = on and SH.T().AccentColor or SH.T().ElementBackground
        b.TextColor3 = on and SH.T().Background or SH.T().SecondaryTextColor
        b.Text = on and "● 开" or "○ 关"
    end
    paint()
    b.MouseButton1Click:Connect(function()
        pcall(function() setv(not (getv() == true or getv() == 1)) paint() end)
    end)
    table.insert(SU.refreshers, paint)
end
SU.newPage, SU.add, SU.label = newPage, add, label
SU.head, SU.stat, SU.btn, SU.toggle = head, stat, btn, toggle
print("[影刃] seg15 ok / 工厂 A / 卡片·数值行·按钮·开关 / 全绑主题")
-- 段16：模块工厂 B —— 滑块 / 分段 / 网格 / 搜索过滤
local add2, label2 = SU.add, SU.label
local function slider(page, name, getv, setv)
    local f = add2(page,42)
    local t = label2(f,name,12,240,18,11,SH.T().SecondaryTextColor)
    local track = Instance.new("TextButton", f)
    track.Size = UDim2.new(1,-24,0,7) track.Position = UDim2.fromOffset(12,26)
    track.BackgroundColor3 = SH.T().Shadow track.BorderSizePixel = 0
    track.Text = "" corner(track,4)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.fromScale(0.5,1) fill.BackgroundColor3 = SH.T().AccentColor
    fill.BorderSizePixel = 0 corner(fill,4)
    grad(fill, SH.T().AccentColor, SH.T().Danger, 0)
    local dragging2 = false
    local function apply(x)
        local p = clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        fill.Size = UDim2.fromScale(p,1)
        pcall(function() setv(p) t.Text = name .. "  " .. math.floor(p*100) .. "%" end)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            dragging2 = true apply(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging2 and (i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch) then apply(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then dragging2 = false end
    end)
end
local function seg(page, name, opts, getv, setv)
    local f = add2(page,52)
    label2(f,name,12,240,18,11,SH.T().SecondaryTextColor)
    local group = {}
    for i, o in ipairs(opts) do
        local b = Instance.new("TextButton", f)
        b.Size = UDim2.new(1/#opts,-8,0,26)
        b.Position = UDim2.new((i-1)/#opts,4,0,22)
        b.BackgroundColor3 = SH.T().ElementBackground
        b.BackgroundTransparency = 0.25 b.BorderSizePixel = 0
        b.Text = o[1] b.TextColor3 = SH.T().SecondaryTextColor
        b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
        corner(b,7)
        local function paint()
            local on = getv() == o[2]
            b.BackgroundColor3 = on and SH.T().AccentColor or SH.T().ElementBackground
            b.TextColor3 = on and SH.T().Background or SH.T().SecondaryTextColor
            b.BackgroundTransparency = on and 0.05 or 0.25
        end
        paint()
        b.MouseButton1Click:Connect(function()
            pcall(function() setv(o[2]) end)
            for _, g in ipairs(group) do g() end pcall(SU.refreshAll)
        end)
        table.insert(group, paint) table.insert(SU.refreshers, paint)
    end
end
local function grid(page, opts, cols, getv, setv)
    local rows = math.ceil(#opts/cols)
    local f = add2(page, rows*26+8)
    local group = {}
    for i, o in ipairs(opts) do
        local b = Instance.new("TextButton", f)
        b.Size = UDim2.new(1/cols,-8,0,22)
        b.Position = UDim2.new(((i-1)%cols)/cols,4,0,4+math.floor((i-1)/cols)*26)
        b.BackgroundColor3 = SH.T().ElementBackground
        b.BackgroundTransparency = 0.30 b.BorderSizePixel = 0
        b.Text = o[1] b.TextColor3 = SH.T().SecondaryTextColor
        b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
        corner(b,6)
        local function paint()
            local on = getv() == o[2]
            b.BackgroundColor3 = on and SH.T().AccentColor or SH.T().ElementBackground
            b.TextColor3 = on and SH.T().Background or SH.T().SecondaryTextColor
            b.BackgroundTransparency = on and 0.05 or 0.30
        end
        paint()
        b.MouseButton1Click:Connect(function()
            pcall(function() setv(o[2]) end)
            for _, g in ipairs(group) do g() end pcall(SU.refreshAll)
        end)
        table.insert(group, paint) table.insert(SU.refreshers, paint)
    end
end
function SU.refreshAll()
    pcall(function() if SU.ModeTxt then
        local p = SH.presets[SH.mode] or SH.custom[SH.mode]
        SU.ModeTxt.Text = "影刃 · " .. (p and p.label or SH.mode)
            .. (SH.on and "" or " · 已关")
    end end)
    for _, f in ipairs(SU.refreshers) do pcall(f) end
end
function SU.doSearch(q)
    q = tostring(q or ""):lower()
    pcall(function()
        for _, e in ipairs(SU.tabs) do
            local hit = (q == "") or (string.find(e.name:lower(), q, 1, true) ~= nil)
            e.btn.Visible = hit
            if hit and q ~= "" then SU.cur = e.key
                e.page.f.Visible = true end
        end
    end)
end
if SU.Search then
    SU.Search:GetPropertyChangedSignal("Text"):Connect(function()
        pcall(SU.doSearch, SU.Search.Text)
    end)
end
SU.slider, SU.seg, SU.grid = slider, seg, grid
print("[影刃] seg16 ok / 工厂 B / 滑块·分段·网格·搜索过滤")
-- 段17：八页签 + 页① 光效 + 页② 演出
local TABS = { {"光 效","light"},{"演 出","intro"},{"实 体 跟 随","entity"},
    {"光 源","lamps"},{"天 气 / 时 间","weather"},{"后 处 理","post"},
    {"场 景","scene"},{"系 统","sys"} }
if ContentHolder then
    local navHead = Instance.new("TextLabel", NavBar)
    navHead.Size = UDim2.new(1,0,0,20) navHead.BackgroundTransparency = 1
    navHead.Text = "影 刃 控 制 台" navHead.TextColor3 = SH.T().SecondaryTextColor
    navHead.Font = Enum.Font.GothamBold navHead.TextSize = 9
    for i, t in ipairs(TABS) do
        local b = Instance.new("TextButton", NavBar)
        b.Size = UDim2.new(1,-4,0,36)
        b.Position = UDim2.fromOffset(2,22+(i-1)*41)
        b.BackgroundColor3 = SH.T().ElementBackground
        b.BackgroundTransparency = 0.42 b.BorderSizePixel = 0
        b.Text = "  " .. t[1] b.TextColor3 = SH.T().SecondaryTextColor
        b.Font = Enum.Font.Gotham b.TextSize = 10
        b.TextXAlignment = Enum.TextXAlignment.Left b.AutoButtonColor = false
        corner(b,8)
        local bar = Instance.new("Frame", b)
        bar.Size = UDim2.fromOffset(3,22) bar.Position = UDim2.fromOffset(3,7)
        bar.BackgroundColor3 = SH.T().AccentColor bar.BorderSizePixel = 0
        bar.Visible = false corner(bar,2)
        local page = SU.newPage(t[2])
        SU.pages[t[2]] = page
        SU.tabs[i] = { btn=b, bar=bar, page=page, key=t[2], name=t[1] }
        b.MouseEnter:Connect(function()
            if SU.cur ~= t[2] then tw(b,"BackgroundTransparency",0.14,0.18) end end)
        b.MouseLeave:Connect(function()
            if SU.cur ~= t[2] then tw(b,"BackgroundTransparency",0.42,0.18) end end)
        b.MouseButton1Click:Connect(function()
            SU.cur = t[2]
            for _, e in ipairs(SU.tabs) do
                local on = e.key == SU.cur
                e.page.f.Visible = on e.bar.Visible = on
                e.btn.BackgroundColor3 = on and SH.T().Topbar or SH.T().ElementBackground
                e.btn.TextColor3 = on and SH.T().TextColor or SH.T().SecondaryTextColor
                e.btn.Font = on and Enum.Font.GothamBold or Enum.Font.Gotham
                e.btn.BackgroundTransparency = on and 0.10 or 0.42
            end
            pcall(SU.refreshAll)
        end)
    end
    SU.cur = "light" SU.pages.light.f.Visible = true
    SU.tabs[1].bar.Visible = true
    SU.tabs[1].btn.BackgroundColor3 = SH.T().Topbar
    SU.tabs[1].btn.TextColor3 = SH.T().TextColor
    SU.tabs[1].btn.Font = Enum.Font.GothamBold
    SU.tabs[1].btn.BackgroundTransparency = 0.10
end
if SU.pages.light then
    local p = SU.pages.light
    SU.head(p,"十 六 套 光 影 预 设 · 点 即 切")
    local opts = {}
    for _, k in ipairs(SH.presetOrder) do
        table.insert(opts, { SH.presets[k].label, k })
    end
    SU.grid(p, opts, 3, function() return SH.mode end,
        function(v) pcall(_G.YingRenSet, v) pcall(SU.refreshAll) end)
    SU.head(p,"实 时 状 态")
    SU.stat(p,"当前预设", function()
        local x = SH.presets[SH.mode] or SH.custom[SH.mode]
        return x and x.label or SH.mode end)
    SU.stat(p,"光影开关", function() return SH.on and "运行中" or "已关闭" end)
    SU.stat(p,"附近实体", function()
        return SH.entCount .. " / " .. SH.entMax .. " 槽" end)
    SU.stat(p,"天气 / 时刻", function()
        return SH.weather .. " / " .. math.floor(SH.clock*10)/10 .. "h" end)
    SU.btn(p,"上 一 套  ·  下 一 套 轮 播", function() pcall(SH.cycleStep) end,
        SH.T().AccentColor)
    SU.toggle(p,"自 动 轮 播（每 9 秒）", function() return SH.cycle end,
        function(v) SH.cycle = v == true or v == 1 end)
    SU.btn(p,"开 / 关 光 影", function()
        if SH.on then pcall(_G.YingRenOff) else pcall(_G.YingRenOn) end
        pcall(SU.refreshAll)
    end)
    SU.btn(p,"重 演 五 幕 启 动 演 出", function() pcall(_G.YingRenBoot) end)
end
if SU.pages.intro then
    local p = SU.pages.intro
    SU.head(p,"组 合 式 五 幕 启 动 演 出")
    SU.stat(p,"主动画位置", function() return "workspace · 身前 10 格" end)
    SU.stat(p,"幕件", function() return "32 碎刃 / 24 环段 / 24 光球" end)
    SU.stat(p,"组合来源", function() return "IntroBlur + ShowSteps + Toast" end)
    SU.btn(p,"重 放 完 整 五 幕", function() pcall(_G.YingRenBoot) end,
        SH.T().AccentColor)
    SU.btn(p,"仅 重 装 光 影 栈", function()
        pcall(function() SH.installFX() SH.apply(SH.mode,0.5) SH.buildField() end)
    end)
    SU.head(p,"说 明")
    SU.btn(p,"加载层只是状态 HUD", function()
        print("[影刃] 主动画全在 workspace，加载层只镜像阶段/进度/提示") end)
    SU.btn(p,"存 当 前 为 自 定 义 槽 1", function() pcall(_G.YingRenSave,"1") end)
    SU.btn(p,"载 入 自 定 义 槽 1", function() pcall(_G.YingRenLoad,"1") end)
end
print("[影刃] seg17 ok / 8 页签 / 16 套预设 / 五幕演出页")
-- 段18：页③ 实体跟随（重点）+ 页④ 光源
if SU.pages.entity then
    local p = SU.pages.entity
    SU.head(p,"附 近 实 体 跟 随 · 池 化 光 效")
    SU.toggle(p,"实体跟随总开关", function() return SH.entOn end,
        function(v) pcall(SH.setEntOn,v) end)
    SU.seg(p,"跟 随 形 态", {{"全 套","all"},{"刃 环","ring"},
        {"悬 刃","blade"},{"光 丝","wire"}},
        function() return SH.entMode end,
        function(v) pcall(SH.setEntMode,v) end)
    SU.slider(p,"扫 描 半 径 8~140", function()
        return (SH.entRadius-8)/132 end,
        function(x) pcall(SH.setEntRadius, 8+x*132) end)
    SU.slider(p,"跟 随 槽 数 8~120", function()
        return (SH.entMax-8)/112 end,
        function(x) pcall(SH.setEntMax, 8+x*112) end)
    SU.slider(p,"实 体 真 光 源 0~16", function()
        return SH.entLit/16 end,
        function(x) pcall(SH.setEntLit, x*16) end)
    SU.head(p,"实 时 数 值")
    SU.stat(p,"当前绑定实体", function()
        return SH.entCount .. " 个 / 上限 " .. SH.entMax end)
    SU.stat(p,"池内特效件", function()
        return tostring(#SH.entPool) .. " 槽 × 4 = " .. tostring(#SH.entPool*4) .. " 件" end)
    SU.stat(p,"扫描半径 / 频率", function()
        return math.floor(SH.entRadius) .. " 格 / 4 Hz" end)
    SU.stat(p,"形态 / 真光源", function()
        return SH.entMode .. " / " .. SH.entLit .. " 盏" end)
    SU.btn(p,"立 即 重 扫 附 近 实 体", function()
        pcall(function()
            local c = SH.anchor or Vector3.new(0,3,0)
            SH.bindEntities(SH.scanEntities(c, SH.entRadius))
        end)
        pcall(SU.refreshAll)
    end, SH.T().AccentColor)
    SU.btn(p,"重 建 整 个 跟 随 池", function()
        pcall(SH.buildEntPool) pcall(SU.refreshAll) end)
    SU.btn(p,"一 键 拉 满（120 槽 / 140 格）", function()
        pcall(SH.setEntMax,120) pcall(SH.setEntRadius,140)
        pcall(SH.setEntMode,"all") pcall(SH.setEntOn,true)
        pcall(SU.refreshAll)
        pcall(SU.notify,"实体跟随", "已拉满 120 槽 / 480 件")
    end)
end
if SU.pages.lamps then
    local p = SU.pages.lamps
    SU.head(p,"三 类 真 光 源")
    SU.toggle(p,"PointLight 太阳", function() return SH.on end,
        function(v) if v then pcall(_G.YingRenOn) else pcall(_G.YingRenOff) end end)
    SU.toggle(p,"SpotLight 体积光锥", function() return SH.spotOn end,
        function(v) pcall(SH.setSpot,v) end)
    SU.toggle(p,"SurfaceLight 地面反照", function() return SH.surfOn end,
        function(v) pcall(SH.setSurf,v) end)
    SU.toggle(p,"月 亮 天 体", function() return SH.moonOn end,
        function(v) pcall(SH.setMoon,v) end)
    SU.toggle(p,"全 局 阴 影", function() return SH.shadows end,
        function(v) pcall(SH.setShadows,v) end)
    SU.head(p,"强 度")
    SU.slider(p,"光 锥 亮 度", function() return SH.spotPower/12 end,
        function(x) pcall(SH.setSpotPower, x*12) end)
    SU.slider(p,"反 照 亮 度", function() return SH.surfPower/6 end,
        function(x) pcall(SH.setSurfPower, x*6) end)
    SU.btn(p,"三 灯 全 开", function()
        pcall(SH.setSpot,true) pcall(SH.setSurf,true) pcall(SH.setMoon,true)
        pcall(SU.refreshAll)
    end, SH.T().AccentColor)
end
SH.spotOn, SH.surfOn, SH.moonOn = true, true, true
SH.spotPower, SH.surfPower = 3.2, 1.1
function SH.setSpot(v)
    SH.spotOn = v == true or v == 1
    pcall(function() if SH.spot then SH.spot.Enabled = SH.spotOn end end)
end
function SH.setSurf(v)
    SH.surfOn = v == true or v == 1
    pcall(function() if SH.surf then SH.surf.Enabled = SH.surfOn end end)
end
function SH.setMoon(v)
    SH.moonOn = v == true or v == 1
    pcall(function() if SH.moonBall then SH.moonBall.Visible = SH.moonOn end end)
end
function SH.setSpotPower(v)
    SH.spotPower = clamp(tonumber(v) or 3, 0, 12)
    pcall(function() if SH.spot then SH.spot.Brightness = SH.spotPower end end)
end
function SH.setSurfPower(v)
    SH.surfPower = clamp(tonumber(v) or 1, 0, 6)
    pcall(function() if SH.surf then SH.surf.Brightness = SH.surfPower end end)
end
print("[影刃] seg18 ok / 实体跟随专页 / 三灯独立可调")
-- 段19：页⑤ 天气时间 + 页⑥ 后处理
if SU.pages.weather then
    local p = SU.pages.weather
    SU.head(p,"真 ParticleEmitter 天 气")
    SU.grid(p, {{"无","none"},{"雨","rain"},{"雪","snow"},
        {"萤火","firefly"},{"灰烬","ash"},{"花瓣","petal"}}, 3,
        function() return SH.weather end,
        function(v) pcall(SH.setWeather,v) pcall(SU.refreshAll) end)
    SU.slider(p,"粒 子 密 度", function() return SH.weatherRate/3 end,
        function(x) pcall(SH.setWeatherRate, x*3) end)
    SU.slider(p,"风 向 / 风 力", function() return (SH.wind+20)/40 end,
        function(x) pcall(SH.setWind, x*40-20) end)
    SU.head(p,"时 间 推 进")
    SU.toggle(p,"ClockTime 自动推进", function() return SH.autoTime end,
        function(v) pcall(SH.setAutoTime,v) end)
    SU.slider(p,"推 进 速 度", function() return SH.timeSpeed/6 end,
        function(x) pcall(SH.setTimeSpeed, x*6) end)
    SU.seg(p,"直 选 时 刻", {{"晨 6","6"},{"午 12","12"},
        {"昏 18","18"},{"夜 23","23"}},
        function() return tostring(math.floor(SH.clock)) end,
        function(v) pcall(SH.setClock, tonumber(v)) end)
    SU.slider(p,"手 动 时 刻 0~24h", function() return SH.clock/24 end,
        function(x) pcall(SH.setClock, x*24) end)
    SU.slider(p,"太 阳 绕 行 速 度", function() return SH.sunSpeed/3 end,
        function(x) pcall(SH.setSunSpeed, x*3) end)
    SU.stat(p,"天气 / 时刻", function()
        return SH.weather .. " / " .. math.floor(SH.clock*10)/10 .. " h" end)
    SU.btn(p,"雷 暴 配 套（预设 + 雨）", function()
        pcall(_G.YingRenSet,"storm") pcall(SH.setWeather,"rain")
        pcall(SU.refreshAll)
    end, SH.T().AccentColor)
end
if SU.pages.post then
    local p = SU.pages.post
    SU.head(p,"后 处 理 逐 项 开 关")
    local switches = {
        {"Bloom 辉光","bloom"},{"ColorCorrection 调色","cc"},
        {"SunRays 日晕","rays"},{"DepthOfField 景深","dof"},
        {"Atmosphere 大气","atm"},{"BlurEffect 模糊","blur"},{"雾 Fog","fog"},
    }
    for _, s in ipairs(switches) do
        local k = s[2]
        SU.toggle(p, s[1], function() return SH.fxOn[k] end,
            function(v) pcall(function()
                SH.fxOn[k] = v == true or v == 1
                SH.apply(SH.mode,0.3)
            end) end)
    end
    SU.head(p,"逐 项 倍 率")
    SU.slider(p,"Bloom 强 度", function() return SH.mods.bloom/3 end,
        function(x) pcall(SH.setMod,"bloom",x*3) end)
    SU.slider(p,"日 晕 强 度", function() return SH.mods.ray/3 end,
        function(x) pcall(SH.setMod,"ray",x*3) end)
    SU.slider(p,"大 气 密 度", function() return SH.mods.atm/3 end,
        function(x) pcall(SH.setMod,"atm",x*3) end)
    SU.slider(p,"模 糊 量", function() return SH.mods.blur/3 end,
        function(x) pcall(SH.setMod,"blur",x*3) end)
    SU.slider(p,"雾 距", function() return SH.mods.fog/3 end,
        function(x) pcall(SH.setMod,"fog",x*3) end)
    SU.slider(p,"亮 度", function() return SH.mods.bright/3 end,
        function(x) pcall(SH.setMod,"bright",x*3) end)
    SU.slider(p,"饱 和 度", function() return SH.mods.sat/3 end,
        function(x) pcall(SH.setMod,"sat",x*3) end)
    SU.slider(p,"对 比 度", function() return SH.mods.con/3 end,
        function(x) pcall(SH.setMod,"con",x*3) end)
    SU.btn(p,"全 部 倍 率 归 中", function()
        for _, k in ipairs({"bloom","ray","dof","atm","fog","bright","sat","con"}) do
            SH.mods[k] = 1
        end
        SH.mods.blur = 0
        pcall(function() SH.apply(SH.mode,0.35) end)
    end, SH.T().AccentColor)
end
print("[影刃] seg19 ok / 6 天气 + 时间推进 / 后处理 7 开关 + 9 滑条")
-- 段20：页⑦ 场景 + 页⑧ 系统（主题管理 / 保存 / 键位 / 退场）
if SU.pages.scene then
    local p = SU.pages.scene
    SU.head(p,"场 景 与 跟 随")
    SU.toggle(p,"漂浮光尘", function() return SH.dustOn end,
        function(v) pcall(SH.setDust,v) end)
    SU.toggle(p,"走路平滑跟场", function() return SH.follow end,
        function(v) pcall(SH.setFollow,v) end)
    SU.toggle(p,"棱镜折射片", function() return SH.prismOn end,
        function(v) SH.prismOn = v == true or v == 1 end)
    SU.head(p,"实 时 数 值")
    SU.stat(p,"体积光柱", function() return #SH.pillars .. " 根" end)
    SU.stat(p,"光尘 / 投影鳍", function()
        return #SH.motes .. " / " .. #SH.fins end)
    SU.stat(p,"实体槽 / 池件", function()
        return #SH.entPool .. " / " .. tostring(#SH.entPool*4) end)
    SU.stat(p,"预设 / 天气", function()
        return #SH.presetOrder .. " / " .. SH.weather end)
    SU.btn(p,"重 设 光 场 锚 点", function() pcall(SH.resetAnchor) end)
    SU.btn(p,"重 建 整 个 光 场", function()
        pcall(SH.buildField) pcall(SU.refreshAll)
    end, SH.T().AccentColor)
end
if SU.pages.sys then
    local p = SU.pages.sys
    SU.head(p,"三 套 主 题（ThemeManager 概念）")
    SU.seg(p,"界 面 配 色", {{"碳 刃","carbon"},{"霜 刃","frost"},
        {"血 刃","blood"}},
        function() return SH.uiTheme end,
        function(v) pcall(SU.applyTheme,v)
            pcall(SU.notify,"主题切换", tostring(v)) end)
    SU.head(p,"运 行 信 息")
    SU.stat(p,"预设 / 主题", function()
        return tostring(SH.mode) .. " / " .. SH.uiTheme end)
    SU.stat(p,"强度倍率", function()
        return "x" .. tostring(math.floor(SH.mods.bloom*100)/100) end)
    SU.stat(p,"雾距倍率", function()
        return "x" .. tostring(math.floor(SH.mods.fog*100)/100) end)
    SU.stat(p,"实体 / 时刻", function()
        return SH.entCount .. " / " .. math.floor(SH.clock*10)/10 .. "h" end)
    SU.head(p,"操 作")
    SU.btn(p,"打 印 完 整 配 置", function() pcall(_G.YingRenCfg) end)
    SU.btn(p,"存 自 定 义 槽 1 / 2（SaveManager 概念）", function()
        pcall(_G.YingRenSave,"1") pcall(_G.YingRenSave,"2") end)
    SU.btn(p,"还 原 原 版 Lighting", function()
        pcall(_G.YingRenOff) pcall(SU.refreshAll) end)
    SU.btn(p,"全 部 退 场（带确认）", function()
        pcall(SU.confirm, "确认退场？", "将清空 UI、光场、实体跟随并还原 Lighting。",
            function() pcall(_G.YingRenUnload) end)
    end, SH.T().Danger)
end
print("[影刃] seg20 ok / 场景 / 系统 / 三套主题热切 / 确认模态")
-- 段21：全局 API / 键位 / 退场还原
function _G.YingRenOff()
    SH.on = false
    pcall(function() if SH.field then SH.field:Destroy() SH.field = nil end end)
    pcall(SH.restoreLighting)
    pcall(SU.refreshAll)
    print("[影刃] 已关灯 · Lighting 恢复原状")
end
function _G.YingRenOn()
    if SH.on and SH.field then return end
    SH.on = true
    pcall(SH.installFX)
    pcall(function() SH.apply(SH.mode,0.5) end)
    pcall(SH.buildField)
    pcall(SH.setWeather, SH.weather)
    pcall(SU.refreshAll)
end
function _G.YingRenCfg()
    print("[影刃] 预设=" .. SH.mode .. " 主题=" .. SH.uiTheme
        .. " 开=" .. tostring(SH.on) .. " 天气=" .. SH.weather
        .. " 时刻=" .. tostring(math.floor(SH.clock*10)/10)
        .. " 光柱=" .. #SH.pillars .. " 光尘=" .. #SH.motes
        .. " 实体=" .. SH.entCount .. "/" .. SH.entMax
        .. " 池件=" .. tostring(#SH.entPool*4)
        .. " 半径=" .. tostring(SH.entRadius)
        .. " 预设数=" .. #SH.presetOrder)
end
function _G.YingRenUI(on)
    pcall(function() if MainGui then MainGui.Enabled = on == true or on == 1 end end)
end
SH.reg(UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    local k = inp.KeyCode.Name
    if k == "J" then pcall(SH.cycleStep)
    elseif k == "K" then pcall(_G.YingRenSet, "dusk")
    elseif k == "L" then pcall(_G.YingRenSet, "night")
    elseif k == "N" then pcall(_G.YingRenSet, "aurora")
    elseif k == "M" then pcall(_G.YingRenBoot)
    elseif k == "H" then
        if SH.on then pcall(_G.YingRenOff) else pcall(_G.YingRenOn) end
    elseif k == "B" then pcall(SH.setAutoTime, not SH.autoTime)
    elseif k == "Y" then
        pcall(SH.setEntOn, not SH.entOn)
        pcall(SU.notify,"实体跟随", SH.entOn and "已开启" or "已关闭")
    end
    pcall(SU.refreshAll)
end))
function _G.YingRenUnload()
    pcall(_G.YingRenOff)
    pcall(SH.finishIntro)
    for _, c in ipairs(SH.conns) do pcall(function() c:Disconnect() end) end
    SH.conns = {}
    for _, g in ipairs({LoadGui, MainGui, IslandGui}) do
        pcall(function() if g then g:Destroy() end end)
    end
    print("[影刃] 已退场 / UI·光场·实体池全清 / Lighting 还原")
end
print("[影刃] seg21 ok / 全局 API / J 轮播 K 昏 L 夜 N 极光 M 重演 H 开关 B 时间 Y 实体")
-- 00_一键载入：改 BASE 为文件夹实际路径，整段注入即可按序跑 01~22
local BASE = "影刃"                 -- ← 改这里
local ORDER = {
 "01_基础与三套主题",
 "02_十六套光影预设",
 "03_后处理栈",
 "04_过渡与倍率",
 "05_组合式加载HUD",
 "06_碎刃演出建件",
 "07_五幕演出时序",
 "08_常驻光场与真光源",
 "09_实体跟随_扫描器",
 "10_实体跟随_复用池",
 "11_实体跟随_绑定回收",
 "12_单连接总驱动",
 "13_主窗A_亚克力顶栏",
 "14_主窗B_通知与模态",
 "15_模块工厂A",
 "16_模块工厂B",
 "17_页签与光效演出页",
 "18_实体跟随页与光源页",
 "19_天气时间与后处理页",
 "20_场景与系统页",
 "21_全局API与键位",
 "22_视觉润色与启动",
}
local function say(s) if warn then warn(s) else print(s) end end
local reader, compile = readfile, loadstring or load
if not reader or not compile then
    say("[影刃] 需要 readfile + loadstring；或手动按 01→22 顺序依次注入")
    return
end
for i, name in ipairs(ORDER) do
    local path = BASE .. "/" .. name .. ".lua"
    local ok, source = pcall(reader, path)
    if not ok or type(source) ~= "string" then
        say("[影刃] 读不到：" .. path .. " → 检查 BASE")
        return
    end
    local f, err = compile(source, name)
    if not f then say("[影刃] 编译失败 " .. name .. " : " .. tostring(err)) return end
    local pass, e = pcall(f)
    if not pass then say("[影刃] 运行失败 " .. name .. " : " .. tostring(e)) return end
    print("[影刃] 载入 " .. i .. "/22 · " .. name)
end
print("[影刃] 全部 22 段就绪 / 五幕演出自动开始")
-- 段22：视觉润色 + 自动启动收口
function SU.flare()
    pcall(function()
        if not (SH.field and SH.sunBall) then return end
        if SH.field:FindFirstChild("SunFlare") then return end
        local T2 = SH.T()
        local halo = Instance.new("Part")
        halo.Name = "SunFlare" halo.Size = Vector3.new(15,15,15)
        halo.Shape = Enum.PartType.Ball halo.Color = T2.AccentColor
        halo.Material = NEON halo.Transparency = 0.72
        halo.Anchored = true halo.CanCollide = false halo.Massless = true
        halo.CFrame = SH.sunBall.CFrame halo.Parent = SH.field
        local w = Instance.new("WeldConstraint")
        w.Part0 = SH.sunBall w.Part1 = halo w.Parent = SH.field
        TS:Create(halo, TweenInfo.new(2.4, Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, true), {
            Size = Vector3.new(19,19,19), Transparency = 0.50
        }):Play()
        for i, e in ipairs(SH.pillars) do
            local dot = Instance.new("Part")
            dot.Name = "PillarPool" dot.Size = Vector3.new(4.2,0.06,4.2)
            dot.Shape = Enum.PartType.Cylinder dot.Color = T2.AccentColor
            dot.Material = NEON dot.Transparency = 0.78
            dot.Anchored = true dot.CanCollide = false dot.Massless = true
            dot.CFrame = e.p.CFrame - Vector3.new(0,13.5,0) dot.Parent = SH.field
            local w2 = Instance.new("WeldConstraint")
            w2.Part0 = e.p w2.Part1 = dot w2.Parent = SH.field
            TS:Create(dot, TweenInfo.new(1.8+i*0.12, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true), {
                Size = Vector3.new(5.4,0.06,5.4), Transparency = 0.58
            }):Play()
        end
    end)
end
local function uiPolish()
    pcall(function()
        for _, e in ipairs(SU.tabs) do
            if e.bar then
                TS:Create(e.bar, TweenInfo.new(1.6, Enum.EasingStyle.Sine,
                    Enum.EasingDirection.InOut, -1, true), {
                    BackgroundTransparency = 0.35
                }):Play()
            end
        end
        if SU.ModeTxt then
            TS:Create(SU.ModeTxt, TweenInfo.new(3.0, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true),
                {TextColor3 = SH.T().Danger}):Play()
        end
        if SU.Halo then
            TS:Create(SU.Halo, TweenInfo.new(2.2, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true), {
                Size = UDim2.fromOffset(78,78), BackgroundTransparency = 0.48
            }):Play()
        end
    end)
end
local oldBoot = _G.YingRenBoot
function _G.YingRenBoot()
    pcall(oldBoot)
    Tk.delay(3.4, function() pcall(SU.flare) end)
end
Tk.spawn(function()
    Tk.wait(3.2)
    pcall(SU.flare) pcall(uiPolish) pcall(SU.buildPermashow)
end)
Tk.spawn(function() pcall(_G.YingRenBoot) end)
Tk.delay(4.6, function() pcall(SU.readyUp) end)
print("[影刃] seg22 ok / 22 段就绪 / 太阳耀斑·落地光斑·选中条呼吸 / 自动启动")
