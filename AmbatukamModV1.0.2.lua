-- =====================================================================
--  FULL SCRIPT — MENU DỌC + ESP COUNT TOGGLE
-- =====================================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Camera           = workspace.CurrentCamera
local LocalPlayer      = Players.LocalPlayer

local Config = {
    BOX_COLOR    = Color3.fromRGB(255, 255, 255),
    LINE_COLOR   = Color3.fromRGB(255, 255, 255),
    HP_BG_COLOR  = Color3.fromRGB(40,  40,  40),
    HP_COLOR_HI  = Color3.fromRGB(0,   220, 80),
    HP_COLOR_MID = Color3.fromRGB(255, 200, 0),
    HP_COLOR_LOW = Color3.fromRGB(220, 40,  40),
    FOV_RADIUS   = 100,
    SPIN_SPEED   = 20,
}

_G.ESPBox    = false
_G.ESPLine   = false
_G.ESPHealth = false
_G.ESPCount  = false
_G.Aimbot    = false
_G.SpinBot   = false
_G.FovCircle = false
local panelVisible = false
local spinAngle    = 0

-- ====== HELPER ======
local function addCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
end
local function addStroke(p, col, th)
    local s = Instance.new("UIStroke")
    s.Color     = col or Color3.fromRGB(255, 140, 0)
    s.Thickness = th  or 1.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
end
local function setToggleStyle(btn, on)
    btn.BackgroundColor3 = on and Color3.fromRGB(20,80,20) or Color3.fromRGB(22,22,22)
    local s = btn:FindFirstChildOfClass("UIStroke")
    if s then s.Color = on and Color3.fromRGB(0,255,80) or Color3.fromRGB(255,140,0) end
end

-- ====== FOV CIRCLE ======
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5
fovCircle.Radius    = Config.FOV_RADIUS
fovCircle.Color     = Color3.fromRGB(255, 255, 255)
fovCircle.Filled    = false
fovCircle.Visible   = false
fovCircle.ZIndex    = 999

local function refreshCircle()
    fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
end
refreshCircle()
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshCircle)

-- ====== GUI ======
local gui = Instance.new("ScreenGui")
gui.Name         = "AMBTK_Panel"
gui.ResetOnSpawn = false
gui.Parent       = game.CoreGui

local panel = Instance.new("Frame")
panel.Parent                 = gui
panel.Size                   = UDim2.new(0, 210, 0, 450)
panel.Position               = UDim2.new(0.5, -105, 0.5, -225)
panel.BackgroundColor3       = Color3.fromRGB(12, 12, 12)
panel.BackgroundTransparency = 0.06
panel.BorderSizePixel        = 0
panel.Active                 = true
panel.Draggable              = true
panel.Visible                = false
addCorner(panel, 12)
addStroke(panel, Color3.fromRGB(255, 140, 0), 2)
_G.AMBTK_Panel = panel

-- Header
local header = Instance.new("Frame")
header.Parent           = panel
header.Size             = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(200, 110, 0)
header.BorderSizePixel  = 0
addCorner(header, 12)

local hPatch = Instance.new("Frame")
hPatch.Parent           = panel
hPatch.Size             = UDim2.new(1, 0, 0, 8)
hPatch.Position         = UDim2.new(0, 0, 0, 26)
hPatch.BackgroundColor3 = Color3.fromRGB(200, 110, 0)
hPatch.BorderSizePixel  = 0

local titleLbl = Instance.new("TextLabel")
titleLbl.Parent                 = header
titleLbl.Size                   = UDim2.new(1, -32, 1, 0)
titleLbl.Position               = UDim2.new(0, 8, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text                   = "Ambatukam Mod V1.0.2"
titleLbl.Font                   = Enum.Font.GothamBold
titleLbl.TextScaled             = true
titleLbl.TextXAlignment         = Enum.TextXAlignment.Left

RunService.Heartbeat:Connect(function()
    local t = tick()
    titleLbl.TextColor3 = Color3.fromRGB(
        (math.sin(t*2)*0.5+0.5)*255,
        (math.sin(t*2+2.094)*0.5+0.5)*255,
        (math.sin(t*2+4.188)*0.5+0.5)*255
    )
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Parent           = header
closeBtn.Size             = UDim2.new(0, 22, 0, 22)
closeBtn.Position         = UDim2.new(1, -26, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 40, 0)
closeBtn.Text             = "✕"
closeBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled       = true
closeBtn.Font             = Enum.Font.GothamBold
closeBtn.BorderSizePixel  = 0
addCorner(closeBtn, 5)

-- ====== FPS COUNTER TRONG MENU ======
local fpsLabel = Instance.new("TextLabel")
fpsLabel.Parent                 = panel
fpsLabel.Size                   = UDim2.new(0.88, 0, 0, 18)
fpsLabel.Position               = UDim2.new(0.06, 0, 0, 38)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text                   = "FPS: 0"
fpsLabel.TextColor3             = Color3.fromRGB(0, 255, 0)
fpsLabel.Font                   = Enum.Font.GothamBold
fpsLabel.TextSize               = 13
fpsLabel.TextXAlignment         = Enum.TextXAlignment.Left

local fpsCounter = 0
local fpsTimer = tick()
RunService.RenderStepped:Connect(function()
    fpsCounter = fpsCounter + 1
    local now = tick()
    if now - fpsTimer >= 0.5 then
        local f = math.floor(fpsCounter / (now - fpsTimer))
        fpsLabel.Text = "FPS: " .. f
        fpsCounter = 0
        fpsTimer = now
    end
end)

-- ====== FACTORIES ======
local function makeSection(yOff, txt)
    local l = Instance.new("TextLabel")
    l.Parent               = panel
    l.Size                 = UDim2.new(0.88, 0, 0, 16)
    l.Position             = UDim2.new(0.06, 0, 0, yOff)
    l.BackgroundTransparency = 1
    l.Text                 = txt
    l.TextColor3           = Color3.fromRGB(255, 140, 0)
    l.Font                 = Enum.Font.GothamBold
    l.TextSize             = 11
    l.TextXAlignment       = Enum.TextXAlignment.Left
end

local function makeBtn(yOff, label)
    local btn = Instance.new("TextButton")
    btn.Parent           = panel
    btn.Size             = UDim2.new(0.84, 0, 0, 26)
    btn.Position         = UDim2.new(0.08, 0, 0, yOff)
    btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    btn.Text             = label
    btn.TextColor3       = Color3.fromRGB(230, 230, 230)
    btn.TextScaled       = true
    btn.Font             = Enum.Font.Gotham
    btn.BorderSizePixel  = 0
    addCorner(btn, 7)
    addStroke(btn, Color3.fromRGB(255, 140, 0), 1.5)
    return btn
end

local function makeDivider(yOff)
    local d = Instance.new("Frame")
    d.Parent                 = panel
    d.Size                   = UDim2.new(0.88, 0, 0, 1)
    d.Position               = UDim2.new(0.06, 0, 0, yOff)
    d.BackgroundColor3       = Color3.fromRGB(255, 140, 0)
    d.BackgroundTransparency = 0.6
    d.BorderSizePixel        = 0
end

local function makeSlider(yOff, prefix, initVal, maxVal, applyFn)
    local frame = Instance.new("Frame")
    frame.Parent                 = panel
    frame.Size                   = UDim2.new(0.88, 0, 0, 30)
    frame.Position               = UDim2.new(0.06, 0, 0, yOff)
    frame.BackgroundTransparency = 1

    local lbl = Instance.new("TextLabel")
    lbl.Parent               = frame
    lbl.Size                 = UDim2.new(0, 60, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.Text                 = prefix .. initVal
    lbl.TextColor3           = Color3.fromRGB(210, 210, 210)
    lbl.Font                 = Enum.Font.Gotham
    lbl.TextSize             = 11
    lbl.TextXAlignment       = Enum.TextXAlignment.Left

    local track = Instance.new("Frame")
    track.Parent           = frame
    track.Size             = UDim2.new(1, -66, 0, 5)
    track.Position         = UDim2.new(0, 64, 0, 4)
    track.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    track.BorderSizePixel  = 0
    addCorner(track, 3)

    local fillBar = Instance.new("Frame")
    fillBar.Parent           = track
    fillBar.Size             = UDim2.new(initVal/maxVal, 0, 1, 0)
    fillBar.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    fillBar.BorderSizePixel  = 0
    addCorner(fillBar, 3)

    local thumb = Instance.new("Frame")
    thumb.Parent           = track
    thumb.Size             = UDim2.new(0, 12, 0, 18)
    thumb.Position         = UDim2.new(initVal/maxVal, -6, 0.5, -9)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel  = 0
    thumb.ZIndex           = 3
    addCorner(thumb, 4)

    local dragging = false

    local function applyRatio(ratio)
        ratio = math.clamp(ratio, 0, 1)
        local val = math.max(1, math.floor(ratio * maxVal))
        lbl.Text       = prefix .. val
        fillBar.Size   = UDim2.new(ratio, 0, 1, 0)
        thumb.Position = UDim2.new(ratio, -6, 0.5, -9)
        applyFn(val)
    end

    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            panel.Draggable = false
            dragging = true
            local tw = track.AbsoluteSize.X
            if tw > 0 then
                applyRatio((i.Position.X - track.AbsolutePosition.X) / tw)
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                panel.Draggable = true
            end
        end
    end)

    RunService.RenderStepped:Connect(function()
        if not dragging then return end
        local mousePos = UserInputService:GetMouseLocation()
        local tw = track.AbsoluteSize.X
        if tw > 0 then
            applyRatio((mousePos.X - track.AbsolutePosition.X) / tw)
        end
    end)
end

-- ====== LAYOUT ======
makeSection(60,  "── ESP ──")
local btnBox    = makeBtn(78,  "ESP BOX: TẮT")
local btnLine   = makeBtn(108, "ESP LINE: TẮT")
local btnHealth = makeBtn(138, "ESP HEALTH: TẮT")
local btnCount  = makeBtn(168, "ESP COUNT: TẮT")

makeDivider(200)
makeSection(208, "── FEATURES ──")
local btnAimbot = makeBtn(226, "AIMBOT: TẮT")
local btnFov    = makeBtn(256, "FOV CIRCLE: TẮT")
local btnSpin   = makeBtn(286, "SPIN BOT: TẮT")

makeSlider(320, "FOV: ",  Config.FOV_RADIUS, 500, function(v)
    Config.FOV_RADIUS = v
    fovCircle.Radius  = v
end)
makeSlider(354, "SPIN: ", Config.SPIN_SPEED, 60, function(v)
    Config.SPIN_SPEED = v
end)

-- ====== F2 / CLOSE ======
UserInputService.InputBegan:Connect(function(inp, _)
    if inp.KeyCode == Enum.KeyCode.F2 then
        panelVisible = not panelVisible
        _G.AMBTK_Panel.Visible = panelVisible
    end
end)
closeBtn.MouseButton1Click:Connect(function()
    panelVisible = false
    _G.AMBTK_Panel.Visible = false
end)

-- ====== ESP DATA ======
local boxDB={} local lineDB={} local hpBgDB={} local hpFgDB={}

local CORNERS={
    {-1,-1,-1},{1,-1,-1},{-1,1,-1},{1,1,-1},
    {-1,-1,1}, {1,-1,1}, {-1,1,1}, {1,1,1},
}

local function mkBox()
    local b=Drawing.new("Square")
    b.Thickness=1.4;b.Color=Config.BOX_COLOR
    b.Filled=false;b.Visible=false;b.ZIndex=997;return b
end
local function mkLine()
    local l=Drawing.new("Line")
    l.Thickness=0.9;l.Color=Config.LINE_COLOR
    l.Visible=false;l.ZIndex=996;return l
end
local function mkHpBg()
    local b=Drawing.new("Square")
    b.Thickness=0;b.Color=Config.HP_BG_COLOR
    b.Filled=true;b.Visible=false;b.ZIndex=995;return b
end
local function mkHpFg()
    local f=Drawing.new("Square")
    f.Thickness=0;f.Filled=true
    f.Visible=false;f.ZIndex=996;return f
end

local function worldToScreen(pos)
    local v,on=Camera:WorldToViewportPoint(pos)
    if on and v.Z>0 then return Vector2.new(v.X,v.Y),true end
    return nil,false
end

local function getBounds(char)
    if not char or not char:IsDescendantOf(workspace) then return nil,nil end
    local x0,y0,z0=math.huge,math.huge,math.huge
    local x1,y1,z1=-math.huge,-math.huge,-math.huge
    local ok=false
    for _,p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            ok=true
            local pos,sz=p.Position,p.Size/2
            x0=math.min(x0,pos.X-sz.X);x1=math.max(x1,pos.X+sz.X)
            y0=math.min(y0,pos.Y-sz.Y);y1=math.max(y1,pos.Y+sz.Y)
            z0=math.min(z0,pos.Z-sz.Z);z1=math.max(z1,pos.Z+sz.Z)
        end
    end
    if not ok then return nil,nil end
    return Vector3.new(x0,y0,z0),Vector3.new(x1,y1,z1)
end

local function getHP(char)
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return 100,100 end
    return hum.Health,hum.MaxHealth
end

local function hpColor(r)
    if r>0.5 then return Config.HP_COLOR_HI
    elseif r>0.25 then return Config.HP_COLOR_MID
    else return Config.HP_COLOR_LOW end
end

Players.PlayerRemoving:Connect(function(p)
    for _,db in ipairs({boxDB,lineDB,hpBgDB,hpFgDB}) do
        if db[p] then db[p]:Remove();db[p]=nil end
    end
end)

-- ====== ENEMIES COUNTER (màu đỏ đậm) ======
local counterText=Drawing.new("Text")
counterText.Size=24
counterText.Color=Color3.fromRGB(180, 0, 0)
counterText.Center=true
counterText.Visible=false
counterText.ZIndex=1000

-- ====== MAIN LOOP ======
RunService.RenderStepped:Connect(function()
    -- ESP Count chỉ hiển thị khi bật
    if _G.ESPCount then
        local anyESP = _G.ESPBox or _G.ESPLine or _G.ESPHealth
        counterText.Visible = anyESP
    else
        counterText.Visible = false
    end

    if counterText.Visible then
        counterText.Position = Vector2.new(Camera.ViewportSize.X/2, 20)
    end

    local gather=Vector2.new(Camera.ViewportSize.X/2, 2)
    local count=0
    local BAR_W=4
    local BAR_GAP=2

    for _,player in ipairs(Players:GetPlayers()) do
        if not boxDB[player]  then boxDB[player]=mkBox()   end
        if not lineDB[player] then lineDB[player]=mkLine() end
        if not hpBgDB[player] then hpBgDB[player]=mkHpBg() end
        if not hpFgDB[player] then hpFgDB[player]=mkHpFg() end

        local box=boxDB[player];local ln=lineDB[player]
        local hpBg=hpBgDB[player];local hpFg=hpFgDB[player]

        if player==LocalPlayer then
            box.Visible=false;ln.Visible=false
            hpBg.Visible=false;hpFg.Visible=false
        else
            local char=player.Character
            if not char or not char:IsDescendantOf(workspace) then
                box.Visible=false;ln.Visible=false
                hpBg.Visible=false;hpFg.Visible=false
            else
                local mn,mx=getBounds(char)
                if mn and mx then
                    local half=(mx-mn)/2
                    local cx=(mn.X+mx.X)/2
                    local cy=(mn.Y+mx.Y)/2
                    local cz=(mn.Z+mx.Z)/2
                    local sX0,sX1=math.huge,-math.huge
                    local sY0,sY1=math.huge,-math.huge
                    local allOn=true

                    for _,c in ipairs(CORNERS) do
                        local wp=Vector3.new(
                            cx+c[1]*half.X,
                            cy+c[2]*half.Y,
                            cz+c[3]*half.Z
                        )
                        local sp,on=worldToScreen(wp)
                        if not on then allOn=false;break end
                        sX0=math.min(sX0,sp.X);sX1=math.max(sX1,sp.X)
                        sY0=math.min(sY0,sp.Y);sY1=math.max(sY1,sp.Y)
                    end

                    if allOn then
                        count+=1
                        local bw=sX1-sX0
                        local bh=sY1-sY0

                        if _G.ESPBox then
                            box.Position=Vector2.new(sX0,sY0)
                            box.Size=Vector2.new(bw,bh)
                            box.Visible=true
                        else box.Visible=false end

                        if _G.ESPLine then
                            ln.From=Vector2.new(sX0+bw/2,sY0-2)
                            ln.To=gather;ln.Visible=true
                        else ln.Visible=false end

                        if _G.ESPHealth then
                            local hp,maxHp=getHP(char)
                            local ratio=math.clamp(hp/math.max(maxHp,1),0,1)
                            local barX=sX1+BAR_GAP
                            local fillH=math.max(1,bh*ratio)
                            hpBg.Position=Vector2.new(barX,sY0)
                            hpBg.Size=Vector2.new(BAR_W,bh)
                            hpBg.Visible=true
                            hpFg.Position=Vector2.new(barX,sY0+bh-fillH)
                            hpFg.Size=Vector2.new(BAR_W,fillH)
                            hpFg.Color=hpColor(ratio)
                            hpFg.Visible=true
                        else
                            hpBg.Visible=false;hpFg.Visible=false
                        end
                    else
                        box.Visible=false;ln.Visible=false
                        hpBg.Visible=false;hpFg.Visible=false
                    end
                else
                    box.Visible=false;ln.Visible=false
                    hpBg.Visible=false;hpFg.Visible=false
                end
            end
        end
    end

    counterText.Text="Enemies: "..count

    -- AIMBOT
    if _G.Aimbot then
        local best,bestD=nil,math.huge
        local center=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=LocalPlayer and pl.Character then
                local head=pl.Character:FindFirstChild("Head")
                if head then
                    local sp,on=Camera:WorldToScreenPoint(head.Position)
                    if on then
                        local d=(Vector2.new(sp.X,sp.Y)-center).Magnitude
                        local inFov=(not _G.FovCircle) or (d<=Config.FOV_RADIUS)
                        if inFov and d<bestD then bestD=d;best=head end
                    end
                end
            end
        end
        if best then
            Camera.CFrame=CFrame.lookAt(Camera.CFrame.Position,best.Position)
        end
    end

    -- SPIN BOT
    if _G.SpinBot then
        local char=LocalPlayer.Character
        local hrp=char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            spinAngle=(spinAngle+Config.SPIN_SPEED)%360
            hrp.CFrame=CFrame.new(hrp.CFrame.Position)
                      *CFrame.Angles(0,math.rad(spinAngle),0)
        end
    end
end)

-- ====== TOGGLE ======
local function toggle(globalKey,btn,onText,offText,extra)
    btn.MouseButton1Click:Connect(function()
        _G[globalKey]=not _G[globalKey]
        local on=_G[globalKey]
        btn.Text=on and onText or offText
        setToggleStyle(btn,on)
        if extra then extra(on) end
    end)
end

toggle("ESPBox",    btnBox,    "ESP BOX: BẬT",    "ESP BOX: TẮT")
toggle("ESPLine",   btnLine,   "ESP LINE: BẬT",   "ESP LINE: TẮT")
toggle("ESPHealth", btnHealth, "ESP HEALTH: BẬT", "ESP HEALTH: TẮT")
toggle("ESPCount",  btnCount,  "ESP COUNT: BẬT",  "ESP COUNT: TẮT")
toggle("Aimbot",    btnAimbot, "AIMBOT: BẬT",     "AIMBOT: TẮT")
toggle("FovCircle", btnFov, "FOV CIRCLE: BẬT", "FOV CIRCLE: TẮT", function(on)
    fovCircle.Visible=on
end)
toggle("SpinBot", btnSpin, "SPIN BOT: BẬT", "SPIN BOT: TẮT", function(on)
    if not on then
        spinAngle=0
        local char=LocalPlayer.Character
        local hrp=char and char:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame=CFrame.new(hrp.CFrame.Position) end
    end
end)

print("[AmBaTuKam Modz] Loaded — F2 = menu")