-- RapyScript v9.2 | BABFT FULL | TG: @mctirs_fnaf
local V = "9.2"

local RS = nil
do
    local urls = {
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
        "https://sirius.menu/rayfield",
        "https://raw.githubusercontent.com/rayscripts/Rayfield/main/source.lua",
    }
    for _, url in ipairs(urls) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(url))() end)
        if ok and res then RS = res; getgenv().RS = res; _G.RS = res; break end
    end
end
if not RS then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "RapyScript", Text = "Rayfield не загрузился (SslConnectFail). Включи VPN / WARP и перезапусти.", Duration = 10
        })
    end)
    return
end

local P, R, U = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService")
local L, T, TP = game:GetService("Lighting"), game:GetService("TweenService"), game:GetService("TeleportService")
local RE, HS, SG, CG = game:GetService("ReplicatedStorage"), game:GetService("HttpService"), game:GetService("StarterGui"), game:GetService("CoreGui")
local VIM = game:GetService("VirtualInputManager")
local LP = P.LocalPlayer
local PRICE, G = 80, "G"

local S = {
    Speed=false, WalkSpeed=16, NoClip=false, God=false, WaterGod=false,
    ESP=false, Box=true, Name=true, Line=true, HP=true, Dist=true,
    OffscreenArrow=false, ArrowMargin=40, ClickTP=false,
    ChestESP=false, BoatESP=false, XRay=false, Chams=false, FPS=false,
    Full=false, FOV=70, FOVOn=false, TimeOn=false, TimeVal=12,
    AntiVoid=true, AntiFling=true, AutoChest=false,
    AutoBuy=false, AutoBuyItem="", Qty=1, Gold=0,
    Farm=false, Runs=0, StageDelay=0.25, ChestDelay=1.0, AutoRespawn=true, WaitDeath=2.0,
    InfJump=false, AutoRun=true, AutoRejoin=false,
    WalkWater=false, BoatBoost=false, BoatSpeed=150,
    Gather=false, FreezeAll=false, FreezeTarget=false,
    Candy=false, HideUI=false, AntiAFK=true,
    HidePine=false,
    GoldNick=nil, GoldVal=100000,
    Skeleton=false, HUD=true
}

pcall(function()
    if readfile and isfile and isfile("rapy_pine.txt") then
        local v = readfile("rapy_pine.txt")
        if v == "1" then S.HidePine = true end
    end
    if getgenv().RapyHidePine then S.HidePine = true end
end)

local C, UNLOADED = {}, false
local function trk(x) table.insert(C, x); return x end
local espO, chD, btD, skelLines = {}, {}, {}, {}
local shopGui, shopBox, shopBtn, buyDD, shopBtns = nil, nil, nil, nil, {}
local specConn, selP, selQ, qRun = nil, nil, nil, false
local cTh, cConn, cPool, cCnt = nil, nil, {}, {h=0,b=0,y=0,p=0}
local goodCF, chCD = nil, {}
local wwPart, bBV, bRoot, cham = nil, nil, nil, nil
local fpsList, origShadows = {}, L.GlobalShadows
local UI = {}

-- ===== AFK FARM STATE =====
local afkRunning = false
local afkThread = nil
local afkGravityNormal = workspace.Gravity
local afkSpeed = 375
local afkTween = nil
local afkDestinations = {
    CFrame.new(-43.6134491, 62.1137619, 672.744934, -0.999842644, -0.00183729955, 0.017645346, 0, 0.994622767, 0.103564225, -0.0177407414, 0.103547923, -0.994466245),
    CFrame.new(-60.1504707, 97.4659729, 8767.91406, -0.99889338, 0.000705028593, 0.0470264405, 0, 0.999887645, -0.0149902813, -0.047031723, -0.0149736926, -0.998781145),
    CFrame.new(-54.331871, -345.398346, 9488.60645, -0.98221302, 0, 0.187770084, 0, 1, 0, -0.187770084, 0, -0.98221302),
}

-- ===== HUD ПО ЦЕНТРУ СВЕРХУ =====
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "RapyHUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.Parent = CG

local pill = Instance.new("Frame")
pill.Name = "TopPill"
pill.Size = UDim2.new(0, 0, 0, 34)
pill.AutomaticSize = Enum.AutomaticSize.X
pill.Position = UDim2.new(0.5, 0, 0, 12)
pill.AnchorPoint = Vector2.new(0.5, 0)
pill.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
pill.BackgroundTransparency = 0.25
pill.BorderSizePixel = 0
pill.ClipsDescendants = true
pill.Parent = hudGui
local pillCorner = Instance.new("UICorner")
pillCorner.CornerRadius = UDim.new(0, 17)
pillCorner.Parent = pill
local pillStroke = Instance.new("UIStroke")
pillStroke.Color = Color3.fromRGB(60, 60, 70)
pillStroke.Thickness = 1
pillStroke.Transparency = 0.4
pillStroke.Parent = pill
local pillLayout = Instance.new("UIListLayout")
pillLayout.FillDirection = Enum.FillDirection.Horizontal
pillLayout.Padding = UDim.new(0, 6)
pillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
pillLayout.SortOrder = Enum.SortOrder.LayoutOrder
pillLayout.Parent = pill
local pillPadding = Instance.new("UIPadding")
pillPadding.PaddingLeft = UDim.new(0, 10)
pillPadding.PaddingRight = UDim.new(0, 10)
pillPadding.Parent = pill

local function makeHudItem(order, iconColor, textColor, initText)
    local item = Instance.new("Frame")
    item.Name = "Item"..order
    item.Size = UDim2.new(0, 0, 0, 24)
    item.AutomaticSize = Enum.AutomaticSize.X
    item.BackgroundTransparency = 1
    item.LayoutOrder = order
    item.Parent = pill

    local itemLayout = Instance.new("UIListLayout")
    itemLayout.FillDirection = Enum.FillDirection.Horizontal
    itemLayout.Padding = UDim.new(0, 5)
    itemLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    itemLayout.SortOrder = Enum.SortOrder.LayoutOrder
    itemLayout.Parent = item

    local icon = Instance.new("Frame")
    icon.Size = UDim2.new(0, 16, 0, 16)
    icon.BackgroundColor3 = iconColor
    icon.BackgroundTransparency = 0.15
    icon.BorderSizePixel = 0
    icon.LayoutOrder = 0
    icon.Parent = item
    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(1, 0)
    iconCorner.Parent = icon

    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.new(1, 0, 1, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Text = ""
    iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    iconLabel.TextScaled = true
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.Parent = icon

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(0, 0, 0, 22)
    text.AutomaticSize = Enum.AutomaticSize.X
    text.BackgroundTransparency = 1
    text.Text = initText
    text.TextColor3 = textColor
    text.TextSize = 15
    text.Font = Enum.Font.GothamMedium
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.LayoutOrder = 1
    text.Parent = item

    return item, icon, iconLabel, text
end

local _, fpsIcon, fpsIconLbl, hudFPS = makeHudItem(1, Color3.fromRGB(120, 90, 255), Color3.fromRGB(235, 235, 245), "0 FPS")
fpsIconLbl.Text = "F"
local _, pingIcon, pingIconLbl, hudPing = makeHudItem(2, Color3.fromRGB(255, 90, 120), Color3.fromRGB(235, 235, 245), "0 ms")
pingIconLbl.Text = "P"
local _, timeIcon, timeIconLbl, hudClock = makeHudItem(3, Color3.fromRGB(255, 150, 80), Color3.fromRGB(235, 235, 245), "00:00")
timeIconLbl.Text = "T"

local tpsPill = Instance.new("Frame")
tpsPill.Name = "TpsPill"
tpsPill.Size = UDim2.new(0, 100, 0, 28)
tpsPill.Position = UDim2.new(0.5, 0, 0, 52)
tpsPill.AnchorPoint = Vector2.new(0.5, 0)
tpsPill.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
tpsPill.BackgroundTransparency = 0.25
tpsPill.BorderSizePixel = 0
tpsPill.Parent = hudGui
local tpsCorner = Instance.new("UICorner")
tpsCorner.CornerRadius = UDim.new(0, 14)
tpsCorner.Parent = tpsPill
local tpsStroke = Instance.new("UIStroke")
tpsStroke.Color = Color3.fromRGB(60, 60, 70)
tpsStroke.Thickness = 1
tpsStroke.Transparency = 0.4
tpsStroke.Parent = tpsPill

local tpsIcon = Instance.new("Frame")
tpsIcon.Size = UDim2.new(0, 16, 0, 16)
tpsIcon.Position = UDim2.new(0, 10, 0.5, -8)
tpsIcon.BackgroundColor3 = Color3.fromRGB(120, 90, 255)
tpsIcon.BackgroundTransparency = 0.15
tpsIcon.BorderSizePixel = 0
tpsIcon.Parent = tpsPill
local tpsIconCorner = Instance.new("UICorner")
tpsIconCorner.CornerRadius = UDim.new(1, 0)
tpsIconCorner.Parent = tpsIcon
local tpsIconLbl = Instance.new("TextLabel")
tpsIconLbl.Size = UDim2.new(1, 0, 1, 0)
tpsIconLbl.BackgroundTransparency = 1
tpsIconLbl.Text = "T"
tpsIconLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
tpsIconLbl.TextScaled = true
tpsIconLbl.Font = Enum.Font.GothamBold
tpsIconLbl.Parent = tpsIcon

local tpsText = Instance.new("TextLabel")
tpsText.Size = UDim2.new(1, -40, 1, 0)
tpsText.Position = UDim2.new(0, 32, 0, 0)
tpsText.BackgroundTransparency = 1
tpsText.Text = "20,0 TPS"
tpsText.TextColor3 = Color3.fromRGB(235, 235, 245)
tpsText.TextSize = 15
tpsText.Font = Enum.Font.GothamMedium
tpsText.TextXAlignment = Enum.TextXAlignment.Left
tpsText.Parent = tpsPill

-- ===== ПЕРЕМЕННЫЕ HUD =====
local hudFpsCount, hudFpsTimer = 0, tick()
local hudPingVal = 0

-- ===== SKELETON =====
local skelBones = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
}
local function mkSkel(p)
    if p == LP then return end
    local t = {}
    for i = 1, #skelBones do
        local l = Drawing.new("Line")
        l.Thickness = 1.5; l.Color = Color3.fromRGB(0, 255, 255); l.Visible = false
        t[i] = l
    end
    skelLines[p] = t
end
local function rmSkel(p)
    if skelLines[p] then
        for _, l in ipairs(skelLines[p]) do pcall(function() l:Remove() end) end
        skelLines[p] = nil
    end
end
local function renderSkeleton()
    if not S.Skeleton then
        for p, lines in pairs(skelLines) do for _, l in ipairs(lines) do l.Visible = false end end
        return
    end
    local cam = workspace.CurrentCamera
    for p, lines in pairs(skelLines) do
        local ch = p.Character
        if ch then
            local parts = {}
            for _, b in ipairs(skelBones) do
                local a = ch:FindFirstChild(b[1]); local c = ch:FindFirstChild(b[2])
                if a and c and a:IsA("BasePart") and c:IsA("BasePart") then parts[b] = {a.Position, c.Position} end
            end
            for i, b in ipairs(skelBones) do
                local l = lines[i]; local seg = parts[b]
                if seg then
                    local ap, aOn = cam:WorldToViewportPoint(seg[1])
                    local cp, cOn = cam:WorldToViewportPoint(seg[2])
                    if aOn and cOn then l.From = Vector2.new(ap.X, ap.Y); l.To = Vector2.new(cp.X, cp.Y); l.Visible = true else l.Visible = false end
                else l.Visible = false end
            end
        else for _, l in ipairs(lines) do l.Visible = false end end
    end
end

-- ===== UTILS =====
local function realClick(btn)
    if not btn or not btn.Parent then return false end
    local pos = btn.AbsolutePosition; local size = btn.AbsoluteSize
    local x = pos.X + size.X / 2; local y = pos.Y + size.Y / 2
    return pcall(function()
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
end

local function setTextBox(box, text)
    if not box then return false end
    local ok = pcall(function() box.Text = tostring(text) end)
    realClick(box); task.wait(0.1)
    if firesignal then pcall(function() firesignal(box.FocusLost, true) end) end
    task.wait(0.1)
    return ok
end

local function clickButton(btn)
    if not btn then return false end
    if realClick(btn) then return true end
    if getconnections then
        for _, sigName in ipairs({"MouseButton1Click", "Activated", "MouseButton1Down"}) do
            local sig = btn[sigName]
            if sig then
                local okc, conns = pcall(getconnections, sig)
                if okc and conns and #conns > 0 then
                    local triggered = false
                    for _, c in pairs(conns) do
                        if type(c) == "table" then
                            if c.Function then pcall(function() task.spawn(c.Function) end); triggered = true
                            elseif c.callback then pcall(function() task.spawn(c.callback) end); triggered = true end
                        elseif type(c) == "function" then pcall(function() task.spawn(c) end); triggered = true end
                    end
                    if triggered then return true end
                end
            end
        end
    end
    if firesignal then
        for _, sigName in ipairs({"MouseButton1Click", "Activated", "MouseButton1Down"}) do
            local sig = btn[sigName]
            if sig then pcall(function() firesignal(sig) end); return true end
        end
    end
    return pcall(function() btn.MouseButton1Click:Fire() end)
end

-- ===== PINE =====
local pineGui = nil
local function findPineGui()
    if pineGui and pineGui.Parent then return pineGui end
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then
            for _, g in ipairs(c:GetChildren()) do
                if g:IsA("ScreenGui") then
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("TextButton") or d:IsA("TextLabel") then
                            local ok, txt = pcall(function() return d.Text end)
                            if ok and type(txt)=="string" and txt:lower():find("buy pine trees") then pineGui = g; return g end
                        end
                    end
                    local n = g.Name:lower()
                    if n == "pine tree" or n:find("pine") or n:find("tree") or n:find("guard") then pineGui = g; return g end
                end
            end
        end
    end
end
local function hidePineWindowOnly(gui)
    if not gui then return end
    local closeBtn = nil
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextButton") then
            local ok, txt = pcall(function() return d.Text end)
            if ok and type(txt)=="string" and (txt:upper() == "X" or txt:find("✕") or txt:find("×")) then closeBtn = d; break end
        end
    end
    for _, d in ipairs(gui:GetDescendants()) do
        if d ~= closeBtn and (d:IsA("Frame") or d:IsA("ScrollingFrame") or d:IsA("CanvasGroup") or d:IsA("TextLabel") or d:IsA("ImageLabel") or d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("TextBox")) then
            local isParent = false
            if closeBtn then
                local p = closeBtn.Parent
                while p and p ~= gui do if p == d then isParent = true; break end; p = p.Parent end
            end
            if not isParent then pcall(function() d.Visible = false end) end
        end
    end
end
local function showPineWindow(gui)
    if not gui then return end
    gui.Enabled = true
    for _, d in ipairs(gui:GetDescendants()) do pcall(function() d.Visible = true end) end
end
local function makePineDraggable(gui)
    if not gui then return end
    local btn = nil
    for _, d in ipairs(gui:GetDescendants()) do if d:IsA("ImageButton") or d:IsA("TextButton") then btn = d; break end end
    if not btn then return end
    btn.Active = true
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = btn.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    btn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    U.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

pcall(function()
    if hookmetamethod and getnamecallmethod then
        local o
        o = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if (m == "Kick" or m == "kick") and self == LP then return nil end
            return o(self, ...)
        end))
    end
end)

if getgenv().RapyAutoRun == nil then getgenv().RapyAutoRun = true end
S.AutoRun = getgenv().RapyAutoRun
local AUTO_CODE = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/rapy-code/rapy-babft/main/Script.lua"))()]]

local function setAuto(v)
    getgenv().RapyAutoRun = v; S.AutoRun = v
    pcall(function()
        if v then
            if queue_on_teleport then queue_on_teleport(AUTO_CODE)
            elseif syn and syn.queue_on_teleport then syn.queue_on_teleport(AUTO_CODE) end
        else
            if queue_on_teleport then queue_on_teleport("")
            elseif syn and syn.queue_on_teleport then syn.queue_on_teleport("") end
        end
    end)
end
setAuto(S.AutoRun)

local function HRP() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function HUM() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function isOurs(n) return n and (n=="RapyScript" or n=="Rayfield" or n:find("Rapy")~=nil or n:find("Rayfield")~=nil) end

local function findShop()
    for _, c in ipairs({LP:FindFirstChild("PlayerGui"), CG}) do
        if c then
            for _, g in ipairs(c:GetChildren()) do
                if g:IsA("ScreenGui") and not isOurs(g.Name) then
                    local gn = g.Name:lower()
                    if gn:find("shop") or gn:find("store") or gn:find("магаз") then return g end
                    local hasShopText, hasTextBox = false, false
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("TextBox") then hasTextBox = true end
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            local t = tostring(d.Text):lower()
                            if t:find("pinetree") or t:find("pine tree") or t:find("buy pine") or t:find("ёлки") or t:find("елки") or t:find("shop") or t:find("магазин") or t:find("купить") then hasShopText = true end
                        end
                    end
                    if hasShopText and hasTextBox then return g end
                end
            end
        end
    end
end

local function scanBuy()
    shopBtns = {}; local seen = {}
    for _, c in ipairs({LP:FindFirstChild("PlayerGui"), CG}) do
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = tostring(d.Text); local tl = t:lower()
                    if (tl:find("buy") or tl:find("купить")) and not seen[t] then seen[t] = true; table.insert(shopBtns, t) end
                end
            end
        end
    end
    return shopBtns
end

local function unload()
    if UNLOADED then return end
    UNLOADED = true
    afkRunning = false
    if afkThread then pcall(function() task.cancel(afkThread) end); afkThread = nil end
    pcall(function() workspace.Gravity = afkGravityNormal end)
    if afkTween then pcall(function() afkTween:Cancel() end); afkTween = nil end
    for _, x in ipairs(C) do pcall(function() x:Disconnect() end) end
    C = {}
    for _, list in pairs({espO, chD, btD}) do for _, d in pairs(list) do for _, o in pairs(d) do pcall(function() o:Remove() end) end end end
    espO, chD, btD = {}, {}, {}
    for p, lines in pairs(skelLines) do for _, l in ipairs(lines) do pcall(function() l:Remove() end) end end
    skelLines = {}
    pcall(function() if hudGui then hudGui:Destroy() end end)
    if rBtnGui then pcall(function() rBtnGui:Destroy() end) end
    for _, o in ipairs(CG:GetChildren()) do
        if o.Name~="Rayfield" and o.Name~="RapyScript" and isOurs(o.Name) then pcall(function() o:Destroy() end) end
    end
    if S.XRay then for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") and not (LP.Character and d:IsDescendantOf(LP.Character)) then pcall(function() d.LocalTransparencyModifier=0 end) end end end
    if wwPart then pcall(function() wwPart:Destroy() end) end
    if bBV then pcall(function() bBV:Destroy() end) end
    if cham then pcall(function() cham:Destroy() end) end
    for _, p in ipairs(P:GetPlayers()) do
        if p~=LP and p.Character then
            local h, hm = p.Character:FindFirstChild("HumanoidRootPart"), p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.Anchored=false end) end
            if hm then pcall(function() hm.WalkSpeed=16; hm.PlatformStand=false end) end
        end
    end
    for _, x in ipairs(fpsList) do pcall(function() x[1][x[2]]=x[3] end) end
    pcall(function() L.GlobalShadows=origShadows end)
    pcall(function() if queue_on_teleport then queue_on_teleport("") elseif syn and syn.queue_on_teleport then syn.queue_on_teleport("") end end)
    pcall(function() RS:Destroy() end)
end

local function readGold()
    local f = nil
    pcall(function()
        local df = nil
        for _, n in ipairs({"data","Data","stats","Stats","playerdata","PlayerData"}) do df = LP:FindFirstChild(n); if df then break end end
        if df then
            for _, vn in ipairs({"gold","Gold","GoldValue","Wood","wood"}) do
                local v = df:FindFirstChild(vn)
                if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then f = math.floor(v.Value); return end
            end
            for _, d in ipairs(df:GetDescendants()) do
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local nl = d.Name:lower()
                    if nl:find("gold") or nl:find("wood") then f = math.floor(d.Value); return end
                end
            end
        end
    end)
    if f then return f end
    pcall(function()
        local ls = LP:FindFirstChild("leaderstats")
        if ls then
            for _, v in ipairs(ls:GetChildren()) do
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    local nl = v.Name:lower()
                    if nl:find("gold") or nl:find("coin") or nl:find("money") or nl:find("wood") then f=math.floor(v.Value); return end
                end
            end
        end
    end)
    return f or S.Gold
end
local function refGold() local g = readGold(); if g then S.Gold = g end end

local W = RS:CreateWindow({ Name = "RapyScript", LoadingTitle = "RapyScript", LoadingSubtitle = "v"..V.." | TG: @mctirs_fnaf", KeySystem = false })

-- ===== СКРЫВАЕМ СТАРУЮ КНОПКУ "Show Rayfield" =====
local function hideOldRapyBtn()
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then
            for _, o in ipairs(c:GetDescendants()) do
                if o:IsA("TextButton") or o:IsA("ImageButton") or o:IsA("TextLabel") then
                    local ok, t = pcall(function() return o.Text end)
                    if ok and type(t) == "string" then
                        local tl = t:lower()
                        if tl:find("show rayfield") or tl:find("hide rayfield")
                        or tl:find("открыть rapyscript") or tl:find("скрыть rapyscript")
                        or tl:find("показать rapyscript") or tl:find("rapyscript keybind") then
                            o.Visible = false
                            o.TextTransparency = 1
                            o.BackgroundTransparency = 1
                            pcall(function()
                                if o.Parent and o.Parent:IsA("GuiObject") then
                                    o.Parent.Visible = false
                                end
                            end)
                        end
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while not UNLOADED do
        task.wait(0.3)
        pcall(hideOldRapyBtn)
    end
end)

-- ===== КНОПКА "R" В TOPBAR (ПЕРЕХВАТ ЧЕРЕЗ UIS + ЛОГ) =====
local rBtnGui = Instance.new("ScreenGui")
rBtnGui.Name = "RapyRButton"
rBtnGui.ResetOnSpawn = false
rBtnGui.IgnoreGuiInset = true
rBtnGui.DisplayOrder = 99999
rBtnGui.Parent = CG

local rBtn = Instance.new("TextButton")
rBtn.Name = "RapyRBtn"
rBtn.Size = UDim2.new(0, 34, 0, 34)
rBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
rBtn.BackgroundTransparency = 0.05
rBtn.BorderSizePixel = 0
rBtn.Text = "R"
rBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
rBtn.TextSize = 18
rBtn.Font = Enum.Font.GothamBold
rBtn.AutoButtonColor = true
rBtn.Active = true
rBtn.Position = UDim2.new(0, 166, 0, 10)
rBtn.Parent = rBtnGui

local rCorner = Instance.new("UICorner")
rCorner.CornerRadius = UDim.new(1, 0)
rCorner.Parent = rBtn

local rStroke = Instance.new("UIStroke")
rStroke.Color = Color3.fromRGB(255, 215, 0)
rStroke.Thickness = 1.5
rStroke.Transparency = 0.35
rStroke.Parent = rBtn

pcall(function()
    local p = rBtn.Parent
    while p and p:IsA("GuiObject") do p.Active = true; p = p.Parent end
end)

-- ===== ПОИСК ИМЕННО ОКНА RAYFIELD (ИСКЛЮЧАЯ НАШИ GUI) =====
local function getAllRayfieldGuis()
    local list = {}
    local exclude = {RapyHUD = true, RapyRButton = true, RapyErrorLog = true, RapyDiag = true}
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then
            for _, g in ipairs(c:GetChildren()) do
                if g:IsA("ScreenGui") and not exclude[g.Name] then
                    -- ищем внутри признаки окна Rayfield: текст "RapyScript" или вкладки "Фарм/Магазин"
                    local isRayfield = false
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            local ok, t = pcall(function() return d.Text end)
                            if ok and type(t) == "string" then
                                local tl = t:lower()
                                if tl:find("rapyscript") or tl:find("фарм") or tl:find("магазин") or tl:find("телепорты") or tl:find("визуал") then
                                    isRayfield = true
                                    break
                                end
                            end
                        end
                    end
                    if isRayfield then
                        table.insert(list, g)
                    end
                end
            end
        end
    end
    return list
end

local function forceToggleRayfield()
    print("[RapyR] === Клик ===")
    print("[RapyR] RS=" .. tostring(RS) .. " type=" .. type(RS))

    -- 1) Пробуем API Rayfield (разные методы)
    if RS then
        for _, m in ipairs({"Toggle", "Open", "Show", "SetOpen", "Close"}) do
            if type(RS[m]) == "function" then
                print("[RapyR] Зову RS:" .. m .. "()")
                local ok, err = pcall(function() RS[m](RS) end)
                print("[RapyR] " .. m .. " ok=" .. tostring(ok) .. " err=" .. tostring(err))
                if ok then return end
            end
        end
        print("[RapyR] API методов нет, ищу окно вручную")
    else
        print("[RapyR] RS == nil!")
    end

    -- 2) Ищем окно Rayfield
    local guis = getAllRayfieldGuis()
    print("[RapyR] GUI Rayfield найдено: " .. tostring(#guis))
    if #guis > 0 then
        for _, g in ipairs(guis) do
            print("[RapyR] GUI: " .. g.Name .. " Enabled=" .. tostring(g.Enabled))

            -- Ищем главный Frame окна (самый большой)
            local mainFrame = nil
            local bestArea = 0
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("Frame") and d.Visible ~= nil then
                    local area = d.Size.X.Offset * d.Size.Y.Offset
                    if area > bestArea and area > 10000 then
                        bestArea = area
                        mainFrame = d
                    end
                end
            end

            if mainFrame then
                mainFrame.Visible = not mainFrame.Visible
                print("[RapyR] Переключён главный Frame: " .. tostring(mainFrame.Visible) .. " в " .. g.Name)
            else
                print("[RapyR] Главный Frame не найден в " .. g.Name .. " — пробую Enabled")
                g.Enabled = not g.Enabled
                print("[RapyR] Enabled=" .. tostring(g.Enabled) .. " в " .. g.Name)
            end
        end
        return
    end

    -- 3) Fallback: ищем кнопку Show Rayfield
    print("[RapyR] GUI нет, ищу кнопку Show Rayfield...")
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then
            for _, o in ipairs(c:GetDescendants()) do
                if o:IsA("TextButton") or o:IsA("ImageButton") then
                    local ok2, t = pcall(function() return o.Text end)
                    if ok2 and type(t) == "string" then
                        local tl = t:lower()
                        if tl:find("show rayfield") or tl:find("hide rayfield")
                        or tl:find("открыть rapyscript") or tl:find("скрыть rapyscript") then
                            print("[RapyR] Жму: " .. t)
                            o.Visible = true
                            if o.Parent and o.Parent:IsA("GuiObject") then o.Parent.Visible = true end
                            clickButton(o)
                            task.wait(0.1)
                            return
                        end
                    end
                end
            end
        end
    end

    print("[RapyR] Ничего не найдено!")
end

    local guis = getAllRayfieldGuis()
    print("[RapyR] GUI найдено: " .. tostring(#guis))
    if #guis > 0 then
        for _, g in ipairs(guis) do
            print("[RapyR] GUI: " .. g.Name .. " Enabled=" .. tostring(g.Enabled))
            local mainFrame = nil
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("Frame") and d.Size.X.Offset > 150 and d.Size.Y.Offset > 150 then
                    mainFrame = d; break
                end
            end
            if mainFrame then
                mainFrame.Visible = not mainFrame.Visible
                print("[RapyR] Frame=" .. tostring(mainFrame.Visible) .. " в " .. g.Name)
            else
                g.Enabled = not g.Enabled
                print("[RapyR] Enabled=" .. tostring(g.Enabled) .. " в " .. g.Name)
            end
        end
        return
    end

    print("[RapyR] GUI нет, ищу Show Rayfield...")
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then
            for _, o in ipairs(c:GetDescendants()) do
                if o:IsA("TextButton") or o:IsA("ImageButton") then
                    local ok2, t = pcall(function() return o.Text end)
                    if ok2 and type(t) == "string" then
                        local tl = t:lower()
                        if tl:find("show rayfield") or tl:find("hide rayfield")
                        or tl:find("открыть rapyscript") or tl:find("скрыть rapyscript") then
                            print("[RapyR] Жму: " .. t)
                            o.Visible = true
                            if o.Parent and o.Parent:IsA("GuiObject") then o.Parent.Visible = true end
                            clickButton(o)
                            task.wait(0.1)
                            return
                        end
                    end
                end
            end
        end
    end

    print("[RapyR] Ничего не найдено!")
end

local function isPointInBtn(pos)
    local ap = rBtn.AbsolutePosition
    local as = rBtn.AbsoluteSize
    return pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
end

local lastClick = 0
U.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if isPointInBtn(input.Position) then
            if tick() - lastClick > 0.3 then
                lastClick = tick()
                forceToggleRayfield()
            end
        end
    end
end)

-- 1. FARM
local FT = W:CreateTab("Фарм", 4483362458)
local fSt, fCnt = FT:CreateLabel("Статус: выкл"), FT:CreateLabel("Забегов: 0")

local function afkMoveTo(targetCFrame, setGravity)
    local char = LP.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local distance = (root.Position - targetCFrame.Position).Magnitude
    local duration = distance / afkSpeed
    if afkTween then afkTween:Cancel() end
    afkTween = T:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    afkTween:Play()
    local reached = false
    afkTween.Completed:Connect(function() reached = true end)
    if setGravity then workspace.Gravity = afkGravityNormal else workspace.Gravity = 0 end
    while not reached and afkRunning and not UNLOADED do R.Heartbeat:Wait() end
end

local function afkLoop()
    while afkRunning and not UNLOADED do
        local char = LP.Character or LP.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if not root then break end
        for i, cf in ipairs(afkDestinations) do
            if not afkRunning or UNLOADED then return end
            afkMoveTo(cf, i == #afkDestinations)
        end
        if afkRunning and not UNLOADED then LP.CharacterAdded:Wait(); task.wait(1) end
    end
end

local function afkSetState(v)
    S.Farm = v; afkRunning = v
    if v then
        if afkThread then task.cancel(afkThread) end
        fSt:Set("AFK фарм работает...")
        afkThread = task.spawn(afkLoop)
    else
        if afkThread then task.cancel(afkThread); afkThread = nil end
        workspace.Gravity = afkGravityNormal
        if afkTween then pcall(function() afkTween:Cancel() end); afkTween = nil end
        fSt:Set("Выкл")
    end
end

UI.Farm = FT:CreateToggle({Name="Автофарм (AFK)", CurrentValue=false, Callback=function(v) afkSetState(v) end})
FT:CreateSlider({Name="Задержка стадий", Range={0.1,1}, Increment=0.05, Suffix="с", CurrentValue=0.25, Callback=function(v) S.StageDelay=v end})
FT:CreateSlider({Name="Задержка сундука", Range={0.5,3}, Increment=0.1, Suffix="с", CurrentValue=1, Callback=function(v) S.ChestDelay=v end})
FT:CreateSlider({Name="Ожидание смерти", Range={1,5}, Increment=0.5, Suffix="с", CurrentValue=2, Callback=function(v) S.WaitDeath=v end})
FT:CreateToggle({Name="Авто-респавн", CurrentValue=true, Callback=function(v) S.AutoRespawn=v end})
FT:CreateButton({Name="Сбросить статистику", Callback=function() S.Runs=0; fCnt:Set("Забегов: 0") end})
FT:CreateDivider(); FT:CreateSection("Авто-сундуки")
UI.AutoChest = FT:CreateToggle({Name="Авто-сундуки", CurrentValue=false, Callback=function(v) S.AutoChest=v end})
FT:CreateButton({Name="Собрать сундуки", Callback=function()
    local hr = HRP(); if not hr then return end
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local pn = (d.Parent and d.Parent.Name or ""):lower()
            if pn:find("chest") or pn:find("reward") or pn:find("crate") then pcall(function() fireproximityprompt(d); n=n+1 end) end
        elseif d:IsA("BasePart") and d.Name=="Trigger" then
            local pn = (d.Parent and d.Parent.Name or ""):lower()
            if pn:find("chest") or pn:find("reward") then pcall(function() firetouchinterest(hr,d,0); task.wait(0.05); firetouchinterest(hr,d,1); n=n+1 end) end
        end
    end
    RS:Notify({Title="RapyScript", Content="Сундуков: "..n, Duration=2})
end})
FT:CreateDivider(); FT:CreateSection("Фарм конфет")
local cSt, cH, cC = FT:CreateLabel("Выкл"), FT:CreateLabel("Домов: 0"), FT:CreateLabel("Конфет: 0")
local function cForce(p)
    if cPool[p] then return end
    cPool[p] = R.Heartbeat:Connect(function()
        if not S.Candy or not p or not p.Parent then if cPool[p] then cPool[p]:Disconnect(); cPool[p]=nil end; return end
        local h = HRP()
        if h then p.CFrame=h.CFrame; p.Size=Vector3.new(10,10,10); p.CanCollide=false; p.Transparency=1 end
    end)
end
local function cFarm()
    local hs = workspace:FindFirstChild("Houses"); if not hs then return end
    for _, d in ipairs(hs:GetDescendants()) do
        if d.Name=="DoorInnerTouch" and d:IsA("BasePart") and not d:GetAttribute("Forced") then cCnt.h=cCnt.h+1; cForce(d); d:SetAttribute("Forced", true) end
        if d.Name=="GiantHand" then pcall(function() d:Destroy() end) end
    end
    cH:Set("Домов: "..cCnt.h)
end
FT:CreateToggle({Name="Фарм конфет", CurrentValue=false, Callback=function(v)
    S.Candy = v
    if v then
        if cTh then task.cancel(cTh) end
        if cConn then cConn:Disconnect() end
        local hs = workspace:FindFirstChild("Houses")
        if not hs then RS:Notify({Title="RapyScript", Content="Нет Houses", Duration=3}); S.Candy=false; return end
        cConn = trk(hs.ChildAdded:Connect(function() if S.Candy then task.wait(0.3); cFarm() end end))
        cTh = task.spawn(function()
            while S.Candy and not UNLOADED do
                pcall(function()
                    cFarm()
                    local dt = LP:FindFirstChild("Data")
                    if dt then
                        local b,o,p = dt:FindFirstChild("CandyBlue"), dt:FindFirstChild("CandyOrange"), dt:FindFirstChild("CandyPurple")
                        if b then cCnt.b=b.Value end; if o then cCnt.y=o.Value end; if p then cCnt.p=p.Value end
                        cC:Set(string.format("Конфет: %d (%d/%d/%d)", cCnt.b+cCnt.y+cCnt.p, cCnt.b,cCnt.y,cCnt.p))
                    end
                end)
                task.wait(1)
            end
        end)
        cSt:Set("Работает...")
    else
        if cTh then task.cancel(cTh); cTh=nil end
        if cConn then cConn:Disconnect(); cConn=nil end
        for _, cn in pairs(cPool) do pcall(function() cn:Disconnect() end) end
        cPool={}; cSt:Set("Выкл")
    end
end})
FT:CreateToggle({Name="Скрывать Backpack", CurrentValue=false, Callback=function(v) S.HideUI=v; pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not v) end) end})
FT:CreateToggle({Name="Anti-AFK", CurrentValue=true, Callback=function(v) S.AntiAFK=v end})

task.spawn(function()
    while not UNLOADED do
        task.wait(10)
        if afkRunning and not UNLOADED then
            pcall(function()
                VIM:SendKeyEvent(true, Enum.KeyCode.K, false, game)
                VIM:SendKeyEvent(false, Enum.KeyCode.K, false, game)
            end)
        end
    end
end)

trk(LP.CharacterAdded:Connect(function()
    if afkRunning and not UNLOADED then
        task.wait(1)
        if afkRunning and afkThread then
            pcall(function() task.cancel(afkThread) end)
            afkThread = task.spawn(afkLoop)
        end
    end
end))

-- 2. SHOP
local ST = W:CreateTab("Магазин", 4483362458)
local stL, pL, cL, gL, vL = ST:CreateLabel("Статус: загрузка..."), ST:CreateLabel("Цена: "..PRICE..G), ST:CreateLabel("Покупка: 1 × "..PRICE.." = "..PRICE.."G"), ST:CreateLabel("Голда: ..."), ST:CreateLabel("Вердикт: —")
local qtyIn = ST:CreateInput({Name="Сколько ёлок купить", PlaceholderText="Например: 25", RemoveTextAfterFocusLost=false, Callback=function(t) local n=tonumber(t); if n and n>=1 then S.Qty=math.floor(n) end end})
local function updShop()
    local need = S.Qty * PRICE
    pcall(function()
        pL:Set("Цена: "..PRICE..G)
        cL:Set(string.format("Покупка: %d × %d = %d %s", S.Qty, PRICE, need, G))
        gL:Set("Голда: "..S.Gold..G)
        if S.Gold>=need then vL:Set("Хватает ✅") else vL:Set(string.format("НЕ хватает ❌ (-%d %s)", need-S.Gold, G)) end
    end)
end
task.spawn(function() while not UNLOADED do task.wait(0.4); refGold(); updShop() end end)

local function refreshShopRefs()
    shopGui = findShop()
    if not shopGui then return false end
    shopBox, shopBtn = nil, nil
    for _, d in ipairs(shopGui:GetDescendants()) do
        if d:IsA("TextBox") and not shopBox then shopBox = d
        elseif d:IsA("TextButton") then
            local tl = tostring(d.Text):lower()
            if tl:find("buy") or tl:find("pine") or tl:find("купить") or tl:find("ёлк") or tl:find("елк") then shopBtn = d end
        end
    end
    return shopBox ~= nil and shopBtn ~= nil
end

local function buyViaRemote(qty)
    local ev = workspace:FindFirstChild("ItemBoughtFromShop")
    if not ev then return false end
    pcall(function()
        if ev:IsA("RemoteEvent") then ev:FireServer("PineTree", qty)
        elseif ev:IsA("RemoteFunction") then ev:InvokeServer("PineTree", qty) end
    end)
    return true
end

ST:CreateButton({Name="Купить ёлки", Callback=function()
    if qtyIn and qtyIn.Text then local n=tonumber(qtyIn.Text); if n and n>=1 then S.Qty=math.floor(n) end end
    refGold(); updShop()
    local need = S.Qty * PRICE
    if S.Gold>0 and S.Gold<need then RS:Notify({Title="RapyScript", Content=string.format("НЕ хватает ❌ (%d/%d)", S.Gold, need), Duration=4}); return end
    if not refreshShopRefs() then
        if buyViaRemote(S.Qty) then
            RS:Notify({Title="RapyScript", Content=string.format("Куплено через Remote: %d × %d = %d %s", S.Qty, PRICE, need, G), Duration=3}); return
        end
        RS:Notify({Title="RapyScript", Content="Магазин не готов (ни GUI, ни Remote)", Duration=3}); return
    end
    setTextBox(shopBox, S.Qty); task.wait(0.15); clickButton(shopBtn); task.wait(0.2)
    RS:Notify({Title="RapyScript", Content=string.format("Куплено %d × %d = %d %s", S.Qty, PRICE, need, G), Duration=3})
end})
ST:CreateButton({Name="Тест: инфо о магазине", Callback=function()
    if not shopBtn then RS:Notify({Title="RapyScript", Content="shopBtn=nil (магазин не найден)", Duration=3}); return end
    local n = 0
    if getconnections then local ok, cs = pcall(getconnections, shopBtn.MouseButton1Click); if ok and cs then n = #cs end end
    local rem = workspace:FindFirstChild("ItemBoughtFromShop")
    RS:Notify({Title="RapyScript", Content="Кнопка: "..tostring(shopBtn.Text).." | Click-conns: "..n.." | Remote: "..tostring(rem~=nil), Duration=4})
end})
ST:CreateButton({Name="Купить через Remote (ItemBoughtFromShop)", Callback=function()
    if qtyIn and qtyIn.Text then local n=tonumber(qtyIn.Text); if n and n>=1 then S.Qty=math.floor(n) end end
    if buyViaRemote(S.Qty) then RS:Notify({Title="RapyScript", Content="Remote вызван: PineTree × "..S.Qty, Duration=3})
    else RS:Notify({Title="RapyScript", Content="Remote ItemBoughtFromShop не найден", Duration=3}) end
end})
ST:CreateDivider(); ST:CreateSection("Авто-покупка предметов")
ST:CreateToggle({Name="Авто-покупка вкл", CurrentValue=false, Callback=function(v) S.AutoBuy=v end})
buyDD = ST:CreateDropdown({Name="Предмет", Options={}, CurrentOption={}, Callback=function(o) S.AutoBuyItem=type(o)=="table" and o[1] or o end})
ST:CreateButton({Name="Обновить список", Callback=function() local l=scanBuy(); if #l==0 then RS:Notify({Title="RapyScript", Content="Не найдено", Duration=2}) else buyDD:Refresh(l,true) end end})
ST:CreateButton({Name="Сбросить (Все Buy)", Callback=function() S.AutoBuyItem=""; buyDD:Refresh(scanBuy(),true) end})

-- 3. MOVEMENT
local MT = W:CreateTab("Движение", 4483362458)
MT:CreateButton({Name="Запустить окно Fly V4", Callback=function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fly-V4-modern-244457"))() end})
UI.Speed = MT:CreateToggle({Name="Speed", CurrentValue=false, Callback=function(v) S.Speed=v; if not v then local h=HUM(); if h then h.WalkSpeed=16 end end end})
MT:CreateSlider({Name="Скорость ходьбы", Range={16,300}, Increment=4, CurrentValue=16, Callback=function(v) S.WalkSpeed=v end})
MT:CreateToggle({Name="Noclip", CurrentValue=false, Callback=function(v) S.NoClip=v end})
MT:CreateToggle({Name="Бесконечный прыжок (дабл-джамп)", CurrentValue=false, Callback=function(v) S.InfJump=v end})
MT:CreateToggle({Name="Anti-Fling / Anti-Ragdoll", CurrentValue=true, Callback=function(v) S.AntiFling=v end})
MT:CreateToggle({Name="Walk on Water", CurrentValue=false, Callback=function(v) S.WalkWater=v end})
MT:CreateDivider(); MT:CreateSection("Лодка")
UI.BoatBoost = MT:CreateToggle({Name="Boat Speed Boost", CurrentValue=false, Callback=function(v) S.BoatBoost=v; if not v and bBV then bBV:Destroy(); bBV=nil; bRoot=nil end end})
MT:CreateSlider({Name="Скорость лодки", Range={50,500}, Increment=10, CurrentValue=150, Callback=function(v) S.BoatSpeed=v end})
MT:CreateToggle({Name="God Mode", CurrentValue=false, Callback=function(v)
    S.God=v; local h=HUM(); if not h then return end
    if v then h.MaxHealth=math.huge; h.Health=math.huge; h.BreakJointsOnDeath=false else h.MaxHealth=100; h.Health=100; h.BreakJointsOnDeath=true end
end})
MT:CreateToggle({Name="Water Godmode", CurrentValue=false, Callback=function(v)
    S.WaterGod=v
    if v then for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") and d.Name:lower():find("water") then pcall(function() d.CanTouch=false; d.CanCollide=false end) end end end
end})
trk(LP.CharacterAdded:Connect(function() task.wait(0.5); if S.God then local h=HUM(); if h then h.MaxHealth=math.huge; h.Health=math.huge; h.BreakJointsOnDeath=false end end; if S.Speed then local h=HUM(); if h then h.WalkSpeed=S.WalkSpeed end end; local r=HRP(); if r then goodCF=r.CFrame end end))
trk(U.JumpRequest:Connect(function() if S.InfJump then local h=HUM(); if h and h.Health>0 and h.FloorMaterial==Enum.Material.Air then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end end end))

-- 4. TELEPORTS
local TT = W:CreateTab("Телепорты", 4483362458)
local function tpCF(cf)
    local h=HRP(); if not h then return false end
    pcall(function() h.CFrame=cf+Vector3.new(0,25,0) end)
    task.spawn(function()
        local ch=LP.Character; if not ch then return end
        for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        task.wait(2)
        if ch and ch.Parent then for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end
    end)
    return true
end
local BASES = { White=CFrame.new(-50.73,-9.9,-398.61), Black=CFrame.new(-345.1,-9.9,-69.47), Red=CFrame.new(250.37,-9.9,-64.19), Green=CFrame.new(-367.9,-9.9,286.42), Blue=CFrame.new(247.7,-9.9,293.58), Yellow=CFrame.new(-343.86,-9.9,640.75), Pink=CFrame.new(232.29,-9.9,646.96) }
for n, cf in pairs(BASES) do TT:CreateButton({Name=n.." база", Callback=function() if tpCF(cf) then RS:Notify({Title="RapyScript", Content="ТП: "..n, Duration=2}) end end}) end
local function tpPlace(n, id) task.spawn(function() local ok=pcall(function() TP:Teleport(id, LP) end); RS:Notify({Title="RapyScript", Content=ok and ("ТП: "..n) or ("Ошибка: "..n), Duration=3}) end) end
TT:CreateButton({Name="Spider (Test Place)", Callback=function() tpPlace("Test", 1930665568) end})
TT:CreateButton({Name="Winter", Callback=function() tpPlace("Winter", 1930866268) end})
TT:CreateButton({Name="Inner Cloud", Callback=function() tpPlace("Cloud", 1930863474) end})
local function sHop()
    task.spawn(function()
        pcall(function()
            local url="https://games.roblox.com/v1/games/537413528/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true"
            local body = request and request({Url=url,Method="GET"}).Body or http_request({Url=url,Method="GET"}).Body or game:HttpGet(url)
            local data=HS:JSONDecode(body); local srvs={}
            if data and data.data then for _,s in ipairs(data.data) do if s.playing and s.maxPlayers and s.playing<s.maxPlayers and s.id~=game.JobId then table.insert(srvs, s.id) end end end
            if #srvs>0 then
                if getgenv().RapyAutoRun then if queue_on_teleport then queue_on_teleport(AUTO_CODE) end end
                TP:TeleportToPlaceInstance(537413528, srvs[math.random(1,#srvs)], LP)
            end
        end)
    end)
end
TT:CreateButton({Name="Server Hop (BABFT)", Callback=sHop})
TT:CreateButton({Name="Rejoin сейчас", Callback=function() pcall(function() TP:Teleport(537413528, LP) end) end})
TT:CreateButton({Name="Spider: запустить фарм", Callback=function()
    task.spawn(function()
        if game.PlaceId~=1930665568 then TP:Teleport(1930665568, LP); return end
        local ch=LP.Character; if not ch or not ch:FindFirstChild("HumanoidRootPart") then return end
        local h=ch.HumanoidRootPart
        local t1=T:Create(h, TweenInfo.new(5), {CFrame=CFrame.new(631,26,-46)})
        local t2=T:Create(h, TweenInfo.new(5), {CFrame=CFrame.new(484,68,270)})
        task.wait(2); t1:Play(); t1.Completed:Wait(); task.wait(3)
        pcall(function() LP.Character.SpiderBaby.Head.PickUpScript.ThrowRE:FireServer() end)
        task.wait(3); t2:Play(); t2.Completed:Wait()
        while not UNLOADED do
            h.CFrame=CFrame.new(484,68,270); task.wait(3)
            for _,v in pairs(workspace:GetChildren()) do if v.Name=="Rock" then pcall(function() firetouchinterest(h,v,0); task.wait(); firetouchinterest(h,v,1) end) end end
            if workspace:FindFirstChild("Hook") then pcall(function() workspace.NukeToTheFaceRE:FireServer() end) end
            if LP.PlayerGui:FindFirstChild("ItemGained") and LP.PlayerGui.ItemGained.Frame.Visible then task.wait(3); TP:Teleport(1930665568, LP); break end
        end
    end)
end})
TT:CreateButton({Name="Golden Chest", Callback=function()
    local nm=workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages")
    local es=nm and nm:FindFirstChild("TheEnd"); local gc=es and es:FindFirstChild("GoldenChest"); local tr=gc and gc:FindFirstChild("Trigger")
    if tr then tpCF(tr.CFrame) end
end})
local function tpName(l, ns) for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then local nm=d.Name:lower(); for _,k in ipairs(ns) do if nm:find(k) then tpCF(d.CFrame); RS:Notify({Title="RapyScript", Content="ТП: "..l, Duration=2}); return end end end end end
TT:CreateButton({Name="Waterfall", Callback=function() tpName("Waterfall",{"waterfall","secret","hidden"}) end})
TT:CreateButton({Name="Crystal Cave", Callback=function() tpName("Crystal Cave",{"crystal","cave","portal"}) end})

-- 4.5 BUILDING
local BDT = W:CreateTab("Стройка", 4483362458)
local SOPERA_URL = "https://raw.githubusercontent.com/Pedrinosop/Babft/refs/heads/main/AutoB"
local soperaLoaded = false
local function unloadSoPeRa()
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
        if c then local g = c:FindFirstChild("SPRB_Loader"); if g then pcall(function() g:Destroy() end) end end
    end
    soperaLoaded = false
end
local function loadSoPeRa()
    unloadSoPeRa()
    pcall(function() loadstring(game:HttpGet(SOPERA_URL))(); soperaLoaded = true end)
end
task.spawn(function() task.wait(1); unloadSoPeRa() end)
BDT:CreateLabel("SoPeRa AutoB — автобилд (V6.0 BETA / V5 STABLE)")
BDT:CreateButton({Name="Запустить SoPeRa", Callback=function() loadSoPeRa(); RS:Notify({Title="RapyScript", Content="SoPeRa AutoB запущен", Duration=2}) end})
BDT:CreateButton({Name="Остановить SoPeRa", Callback=function() unloadSoPeRa(); RS:Notify({Title="RapyScript", Content="SoPeRa AutoB остановлен", Duration=2}) end})
BDT:CreateButton({Name="Статус SoPeRa", Callback=function()
    local ok = false
    for _, c in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do if c and c:FindFirstChild("SPRB_Loader") then ok = true; break end end
    RS:Notify({Title="RapyScript", Content = ok and "SoPeRa: загружен ✅" or "SoPeRa: не загружен ❌", Duration=3})
end})

-- 5. PLAYERS
local PT = W:CreateTab("Игроки", 4483362458)
local function plist() local t={}; for _,p in ipairs(P:GetPlayers()) do if p~=LP then table.insert(t, p.Name) end end; return t end
local pDD = PT:CreateDropdown({Name="Выбрать игрока", Options=plist(), CurrentOption={}, Callback=function(o) selP=P:FindFirstChild(type(o)=="table" and o[1] or o) end})
trk(P.PlayerAdded:Connect(function() task.wait(0.5); pcall(function() pDD:Refresh(plist(), true) end) end))
trk(P.PlayerRemoving:Connect(function() task.wait(0.5); pcall(function() pDD:Refresh(plist(), true) end) end))
PT:CreateButton({Name="Телепорт к игроку", Callback=function()
    if not selP or not selP.Character then return end
    local h, th = HRP(), selP.Character:FindFirstChild("HumanoidRootPart")
    if h and th then h.CFrame=th.CFrame+Vector3.new(0,5,0) end
end})
PT:CreateButton({Name="Телепорт ко всем по очереди", Callback=function()
    task.spawn(function()
        for _,p in ipairs(P:GetPlayers()) do
            if p~=LP and p.Character then local h, th = HRP(), p.Character:FindFirstChild("HumanoidRootPart"); if h and th then h.CFrame=th.CFrame+Vector3.new(0,5,0); task.wait(0.4) end end
        end
    end)
end})
PT:CreateToggle({Name="Наблюдать", CurrentValue=false, Callback=function(v)
    if specConn then specConn:Disconnect(); specConn=nil end
    if v and selP then
        specConn = trk(R.RenderStepped:Connect(function()
            local ch=selP and selP.Character; local hd=ch and ch:FindFirstChild("Head")
            if hd then workspace.CurrentCamera.CFrame=CFrame.new(hd.Position-hd.CFrame.LookVector*8+Vector3.new(0,3,0), hd.Position) end
        end))
    end
end})
PT:CreateButton({Name="Остановить наблюдение", Callback=function() if specConn then specConn:Disconnect(); specConn=nil end end})
PT:CreateDivider(); PT:CreateSection("Тролль")
local function fling(t)
    if not t or not t.Character then return false end
    local h, hm = t.Character:FindFirstChild("HumanoidRootPart"), t.Character:FindFirstChildOfClass("Humanoid")
    if not h or not hm then return false end
    pcall(function() h.Velocity=Vector3.new(500,1000,500); hm.PlatformStand=true end); return true
end
local function freeze(t, st)
    if not t or not t.Character then return end
    local h, hm = t.Character:FindFirstChild("HumanoidRootPart"), t.Character:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() h.Anchored=st; h.Velocity=Vector3.zero end) end
    if hm then pcall(function() hm.WalkSpeed=st and 0 or 16; hm.PlatformStand=st end) end
end
PT:CreateButton({Name="Откинуть выбранного", Callback=function() if selP then fling(selP) end end})
PT:CreateButton({Name="Откинуть всех", Callback=function() for _,p in ipairs(P:GetPlayers()) do if p~=LP then fling(p) end end end})
UI.Gather = PT:CreateToggle({Name="Стянуть всех (Gather All)", CurrentValue=false, Callback=function(v) S.Gather=v end})
PT:CreateToggle({Name="Заморозить выбранного", CurrentValue=false, Callback=function(v) S.FreezeTarget=v; if selP then freeze(selP, v) end end})
UI.FreezeAll = PT:CreateToggle({Name="Заморозить всех", CurrentValue=false, Callback=function(v) S.FreezeAll=v; for _,p in ipairs(P:GetPlayers()) do if p~=LP then freeze(p, v) end end end})
PT:CreateButton({Name="Разморозить всех", Callback=function()
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then freeze(p, false) end end
    S.FreezeAll=false; S.FreezeTarget=false; if UI.FreezeAll then UI.FreezeAll:Set(false) end
end})

-- 7. VISUALS
local VT = W:CreateTab("Визуал", 4483362458)
VT:CreateToggle({Name="ESP вкл", CurrentValue=false, Callback=function(v) S.ESP=v end})
VT:CreateToggle({Name="Рамка", CurrentValue=true, Callback=function(v) S.Box=v end})
VT:CreateToggle({Name="Имя", CurrentValue=true, Callback=function(v) S.Name=v end})
VT:CreateToggle({Name="Линия", CurrentValue=true, Callback=function(v) S.Line=v end})
VT:CreateToggle({Name="HP", CurrentValue=true, Callback=function(v) S.HP=v end})
VT:CreateToggle({Name="Дистанция", CurrentValue=true, Callback=function(v) S.Dist=v end})
VT:CreateToggle({Name="Skeleton ESP", CurrentValue=false, Callback=function(v) S.Skeleton=v end})
VT:CreateToggle({Name="HUD (FPS/ping/время)", CurrentValue=true, Callback=function(v) S.HUD=v end})
VT:CreateDivider(); VT:CreateSection("ESP стрелка за экраном")
VT:CreateToggle({Name="Стрелка за экраном", CurrentValue=false, Callback=function(v) S.OffscreenArrow=v end})
VT:CreateSlider({Name="Дистанция стрелки от края", Range={20,120}, Increment=5, CurrentValue=40, Callback=function(v) S.ArrowMargin=v end})
VT:CreateToggle({Name="Клик по ESP = ТП", CurrentValue=false, Callback=function(v) S.ClickTP=v end})
VT:CreateDivider()
VT:CreateToggle({Name="Chest ESP", CurrentValue=false, Callback=function(v) S.ChestESP=v end})
VT:CreateToggle({Name="Boat ESP", CurrentValue=false, Callback=function(v) S.BoatESP=v end})
VT:CreateDivider()
VT:CreateToggle({Name="X-Ray", CurrentValue=false, Callback=function(v)
    S.XRay=v
    for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") and not (LP.Character and d:IsDescendantOf(LP.Character)) then pcall(function() d.LocalTransparencyModifier=v and 0.7 or 0 end) end end
end})
VT:CreateToggle({Name="Rainbow Chams", CurrentValue=false, Callback=function(v) S.Chams=v end})
VT:CreateToggle({Name="FPS Booster", CurrentValue=false, Callback=function(v)
    S.FPS=v
    if v then
        pcall(function()
            L.GlobalShadows=false
            for _,e in ipairs(L:GetChildren()) do if e:IsA("PostEffect") and e.Enabled then table.insert(fpsList,{e,"Enabled",true}); e.Enabled=false end end
            for _,d in ipairs(workspace:GetDescendants()) do if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")) and d.Enabled then table.insert(fpsList,{d,"Enabled",true}); d.Enabled=false end end
        end)
    else
        for _,x in ipairs(fpsList) do pcall(function() x[1][x[2]]=x[3] end) end
        fpsList={}; pcall(function() L.GlobalShadows=origShadows end)
    end
end})
VT:CreateDivider()
VT:CreateToggle({Name="Время суток вкл", CurrentValue=false, Callback=function(v) S.TimeOn=v; if v then L.ClockTime=S.TimeVal end end})
VT:CreateSlider({Name="Час (0-24)", Range={0,24}, Increment=0.5, Suffix=" ч", CurrentValue=12, Callback=function(v) S.TimeVal=v; if S.TimeOn then L.ClockTime=v end end})
VT:CreateToggle({Name="Fullbright", CurrentValue=false, Callback=function(v)
    S.Full=v
    L.Ambient=v and Color3.fromRGB(178,178,178) or Color3.fromRGB(0,0,0)
    L.OutdoorAmbient=v and Color3.fromRGB(178,178,178) or Color3.fromRGB(128,128,128)
    L.Brightness=v and 3 or 2
end})
VT:CreateToggle({Name="FOV вкл", CurrentValue=false, Callback=function(v) S.FOVOn=v end})
VT:CreateSlider({Name="FOV", Range={70,120}, Increment=5, CurrentValue=70, Callback=function(v) S.FOV=v end})

-- 8. FAKES
local FK = W:CreateTab("Фейки", 4483362458)
local function fScreen(txt, col, dur)
    dur=dur or 5
    local g=Instance.new("ScreenGui"); g.IgnoreGuiInset=true; g.ResetOnSpawn=false; g.Parent=LP:FindFirstChild("PlayerGui")
    local f=Instance.new("Frame",g); f.Size=UDim2.new(1,0,1,0); f.BackgroundColor3=Color3.new(0,0,0); f.BackgroundTransparency=0.15
    local l=Instance.new("TextLabel",f); l.Size=UDim2.new(0.8,0,0.4,0); l.Position=UDim2.new(0.1,0,0.3,0); l.BackgroundTransparency=1
    l.Text=txt; l.TextColor3=col or Color3.new(1,1,1); l.TextScaled=true; l.Font=Enum.Font.SourceSansBold
    task.delay(dur, function() pcall(function() g:Destroy() end) end)
end
FK:CreateButton({Name="Фейк-кик (5с)", Callback=function() fScreen("Вы были исключены.\nKicked by server.", Color3.new(1,1,1), 5) end})
FK:CreateButton({Name="Фейк-бан (5с)", Callback=function() fScreen("🚫 ВЫ ЗАБАНЕНЫ 🚫\nPermanent ban.", Color3.fromRGB(255,40,40), 5) end})

-- 9. GOLD
local GT = W:CreateTab("Голда", 4483362458)
local function fGold(a, nick)
    local target = nick and P:FindFirstChild(nick) or LP
    if not target then RS:Notify({Title="RapyScript", Content="Игрок не найден: "..tostring(nick), Duration=3}); return end
    local data = target:FindFirstChild("data") or target:FindFirstChild("Data") or target:FindFirstChild("stats") or target:FindFirstChild("Stats")
    if not data then RS:Notify({Title="RapyScript", Content="У "..target.Name.." нет data", Duration=3}); return end
    local gv = data:FindFirstChild("gold") or data:FindFirstChild("Gold")
    if not gv then RS:Notify({Title="RapyScript", Content="У "..target.Name.." нет gold", Duration=3}); return end
    pcall(function() gv.Value = a end)
    S.Gold = a
    RS:Notify({Title="RapyScript", Content=("Голда %s = %d"):format(target.Name, a), Duration=3})
end
GT:CreateInput({Name="Ник игрока (пусто = ты)", PlaceholderText="nick", RemoveTextAfterFocusLost=false, Callback=function(t) S.GoldNick = (t ~= "" and t or nil) end})
GT:CreateInput({Name="Сколько голды выдать", PlaceholderText="999999", RemoveTextAfterFocusLost=false, Callback=function(t) local n = tonumber(t); if n then S.GoldVal = math.floor(n) end end})
GT:CreateButton({Name="Выдать голду", Callback=function() fGold(S.GoldVal or 100000, S.GoldNick) end})
GT:CreateButton({Name="Фейк +100000 G (себе)", Callback=function()
    local data = LP:FindFirstChild("data") or LP:FindFirstChild("Data") or LP:FindFirstChild("stats") or LP:FindFirstChild("Stats")
    if not data then RS:Notify({Title="RapyScript", Content="data не найден", Duration=2}); return end
    local gv = data:FindFirstChild("gold") or data:FindFirstChild("Gold")
    if not gv then RS:Notify({Title="RapyScript", Content="gold не найден", Duration=2}); return end
    local cur = (gv:IsA("IntValue") or gv:IsA("NumberValue")) and gv.Value or 0
    fGold(cur + 100000, nil)
end})

-- 10. QUESTS
local QT = W:CreateTab("Квесты", 4483362458)
local QL = {"Cloud","Dragon","Find Me","Soccer","The Box","Thin Ice","Target","Ramp"}
local function qAct(a, qn)
    local qs=RE:FindFirstChild("QuestStuff"); if not qs then return false end
    pcall(function() if qs:IsA("RemoteEvent") then qs:FireServer(a,qn) elseif qs:IsA("RemoteFunction") then qs:InvokeServer(a,qn) end end); return true
end
local function qExec(qn)
    local h=HRP(); if not h then return false end
    local function tp(p) if p and p:IsA("BasePart") then h.CFrame=p.CFrame+Vector3.new(0,5,0); return true end return false end
    local function fN(ns) for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then local nm=d.Name:lower(); for _,k in ipairs(ns) do if nm:find(k) then return d end end end end end
    if qn=="Cloud" or qn=="The Box" then local ep=workspace:FindFirstChild("End"); local o=fN(qn=="Cloud" and {"cloud","quest"} or {"box","mystery"}); if o and ep then o.CFrame=ep.CFrame+Vector3.new(0,5,0); return true end
    elseif qn=="Thin Ice" then return tp(workspace:FindFirstChild("End"))
    elseif qn=="Find Me" or qn=="Target" then return tp(fN(qn=="Find Me" and {"find","hidden"} or {"target","bullseye"}))
    elseif qn=="Soccer" then local b=fN({"soccer","ball"}); local g=workspace:FindFirstChild("Goal"); if b and g then b.CFrame=g.CFrame; return true end
    elseif qn=="Ramp" then local r=fN({"ramp"}); if r then h.CFrame=r.CFrame+Vector3.new(0,10,0); task.wait(0.5); return true end
    elseif qn=="Dragon" then for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("Model") and d.Name:lower():find("dragon") then local dr=d:FindFirstChild("HumanoidRootPart"); if dr then h.CFrame=dr.CFrame+Vector3.new(0,5,0); return true end end end end
    return false
end
QT:CreateDropdown({Name="Выбрать квест", Options=QL, CurrentOption={}, Callback=function(o) selQ=type(o)=="table" and o[1] or o end})
QT:CreateButton({Name="Запустить выбранный", Callback=function()
    if not selQ or qRun then return end
    qRun=true
    task.spawn(function() if qAct("Take", selQ) then task.wait(1.5); if qExec(selQ) then task.wait(1); qAct("Close","") end end; qRun=false end)
end})
QT:CreateButton({Name="Выполнить все", Callback=function()
    if qRun then return end
    qRun=true
    task.spawn(function()
        for _,q in ipairs(QL) do if qAct("Take",q) then task.wait(1.5); if qExec(q) then task.wait(1); qAct("Close","") end end; task.wait(1) end
        qRun=false
    end)
end})
QT:CreateButton({Name="Сдать", Callback=function() qAct("Close","") end})

-- 11. SETTINGS
local SetT = W:CreateTab("Настройки", 4483362458)
SetT:CreateToggle({Name="Anti-Void", CurrentValue=true, Callback=function(v) S.AntiVoid=v end})
SetT:CreateToggle({Name="Автозапуск (после ТП)", CurrentValue=getgenv().RapyAutoRun, Callback=function(v) setAuto(v) end})
SetT:CreateToggle({Name="Auto-Rejoin (при дисконнекте)", CurrentValue=false, Callback=function(v) S.AutoRejoin=v end})
SetT:CreateButton({Name="Rejoin сейчас", Callback=function() pcall(function() TP:Teleport(537413528, LP) end) end})
SetT:CreateButton({Name="Скрыть Pine Tree", Callback=function()
    local g = findPineGui()
    if g then hidePineWindowOnly(g); S.HidePine = true; getgenv().RapyHidePine = true; RS:Notify({Title="RapyScript", Content="Pine Tree скрыт", Duration=2})
    else RS:Notify({Title="RapyScript", Content="Pine Tree не найден", Duration=3}) end
end})
SetT:CreateButton({Name="Показать Pine Tree", Callback=function()
    local g = findPineGui()
    if g then showPineWindow(g); S.HidePine = false; getgenv().RapyHidePine = false; RS:Notify({Title="RapyScript", Content="Pine Tree показан", Duration=2})
    else RS:Notify({Title="RapyScript", Content="Pine Tree не найден", Duration=3}) end
end})
SetT:CreateButton({Name="Сохранить настройку Pine Tree", Callback=function()
    local v = S.HidePine and "1" or "0"
    pcall(function() if writefile then writefile("rapy_pine.txt", v) end end)
    getgenv().RapyHidePine = S.HidePine
    RS:Notify({Title="RapyScript", Content="Сохранено: "..(S.HidePine and "скрыт" or "показан"), Duration=2})
end})
SetT:CreateButton({Name="Показать/Скрыть Pine Tree меню", Callback=function()
    if not pineGui or not pineGui.Parent then pineGui = findPineGui() end
    if pineGui then pineGui.Enabled = not pineGui.Enabled; RS:Notify({Title="RapyScript", Content = pineGui.Enabled and "Pine Tree меню показано" or "Pine Tree меню скрыто", Duration=2})
    else RS:Notify({Title="RapyScript", Content="Pine Tree GUI не найден", Duration=3}) end
end})
SetT:CreateDivider(); SetT:CreateSection("Unload")
SetT:CreateButton({Name="Выгрузить скрипт (Unload)", Callback=unload})

-- 12. KEYBINDS
local KT = W:CreateTab("Кейбинды", 4483362458)
KT:CreateKeybind({Name="Автофарм", CurrentKeybind="F", Callback=function(st) if st and not UNLOADED then UI.Farm:Set(not S.Farm) end end})
KT:CreateKeybind({Name="Fly V4 GUI", CurrentKeybind="G", Callback=function(st) if st and not UNLOADED then pcall(function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fly-V4-modern-244457"))() end) end end})
KT:CreateKeybind({Name="Server Hop", CurrentKeybind="H", Callback=function(st) if st and not UNLOADED then sHop() end end})
KT:CreateKeybind({Name="ESP", CurrentKeybind="E", Callback=function(st) if st and not UNLOADED then S.ESP=not S.ESP end end})
KT:CreateKeybind({Name="Gather All", CurrentKeybind="B", Callback=function(st) if st and not UNLOADED then UI.Gather:Set(not S.Gather) end end})
KT:CreateKeybind({Name="Freeze All", CurrentKeybind="Z", Callback=function(st) if st and not UNLOADED then UI.FreezeAll:Set(not S.FreezeAll) end end})
KT:CreateKeybind({Name="AutoChest", CurrentKeybind="X", Callback=function(st) if st and not UNLOADED then UI.AutoChest:Set(not S.AutoChest) end end})
KT:CreateKeybind({Name="Unload", CurrentKeybind="End", Callback=function(st) if st then unload() end end})

-- 13. CREDITS
local CT = W:CreateTab("Кредиты", 4483362458)
CT:CreateLabel("RapyScript v"..V)
CT:CreateLabel("Telegram канал: @mctirs_fnaf")
CT:CreateButton({Name="Скопировать ТГК (@mctirs_fnaf)", Callback=function()
    if setclipboard then pcall(function() setclipboard("https://t.me/mctirs_fnaf") end) end
    RS:Notify({Title="RapyScript", Content="Ссылка скопирована", Duration=2})
end})

-- ESP DRAWING
local function tCol(p) return p.Team and p.Team.TeamColor and p.Team.TeamColor.Color or Color3.new(1,1,1) end
local function mkESP(p)
    if p==LP then return end
    local d={Box=Drawing.new("Square"), BO=Drawing.new("Square"), HB=Drawing.new("Square"), H=Drawing.new("Square"), Line=Drawing.new("Line"), Name=Drawing.new("Text"), Dist=Drawing.new("Text"), Arrow=Drawing.new("Triangle")}
    d.Box.Thickness=1; d.Box.Filled=false; d.BO.Thickness=3; d.BO.Filled=false; d.BO.Color=Color3.new(0,0,0)
    d.HB.Filled=true; d.HB.Color=Color3.new(0,0,0); d.H.Filled=true; d.Line.Thickness=1.5
    d.Name.Size=16; d.Name.Center=true; d.Name.Outline=true; d.Name.OutlineColor=Color3.new(0,0,0)
    d.Dist.Size=14; d.Dist.Center=true; d.Dist.Outline=true; d.Dist.OutlineColor=Color3.new(0,0,0)
    d.Arrow.Thickness=2; d.Arrow.Filled=true
    espO[p]=d
end
local function rmESP(p) if espO[p] then for _,o in pairs(espO[p]) do o:Remove() end; espO[p]=nil end end
for _,p in ipairs(P:GetPlayers()) do mkESP(p) end
trk(P.PlayerAdded:Connect(mkESP)); trk(P.PlayerRemoving:Connect(rmESP))
for _,p in ipairs(P:GetPlayers()) do mkSkel(p) end
trk(P.PlayerAdded:Connect(mkSkel)); trk(P.PlayerRemoving:Connect(rmSkel))
local function mkCh(p)
    local d=chD[p]; if not d then d={Box=Drawing.new("Square"), Text=Drawing.new("Text")}; d.Box.Thickness=1; d.Box.Color=Color3.fromRGB(255,215,0); d.Text.Size=14; d.Text.Center=true; d.Text.Outline=true; d.Text.Color=Color3.fromRGB(255,230,100); chD[p]=d end; return d
end
local function mkBt(p)
    local d=btD[p]; if not d then d={Text=Drawing.new("Text")}; d.Text.Size=14; d.Text.Center=true; d.Text.Outline=true; d.Text.Color=Color3.fromRGB(80,200,255); btD[p]=d end; return d
end

-- MAIN LOOP
trk(R.RenderStepped:Connect(function()
    if UNLOADED then return end
    if S.ClickTP and U:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local mx, my = U:GetMouseLocation().X, U:GetMouseLocation().Y
        for p,d in pairs(espO) do
            if d.Box.Visible then
                local pos, sz = d.Box.Position, d.Box.Size
                if mx>=pos.X and mx<=pos.X+sz.X and my>=pos.Y and my<=pos.Y+sz.Y then
                    if p.Character then local h, th = HRP(), p.Character:FindFirstChild("HumanoidRootPart"); if h and th then h.CFrame=th.CFrame+Vector3.new(0,5,0) end end
                    break
                end
            end
        end
    end
    if S.Speed and LP.Character then local h=HUM(); if h and not h.PlatformStand then h.WalkSpeed=S.WalkSpeed end end
    if S.BoatBoost then
        local hm=HUM(); local st=hm and hm.SeatPart; local rt=st and (st.AssemblyRootPart or st)
        if rt and rt:IsA("BasePart") then
            if bRoot~=rt or not bBV or bBV.Parent~=rt then
                if bBV then bBV:Destroy() end; bRoot=rt; bBV=Instance.new("BodyVelocity"); bBV.MaxForce=Vector3.new(1e6,0,1e6); bBV.Parent=rt
            end
            local cm=workspace.CurrentCamera; local dir=Vector3.new(cm.CFrame.LookVector.X,0,cm.CFrame.LookVector.Z)
            if dir.Magnitude>0.01 then bBV.Velocity=Vector3.new(dir.Unit.X*S.BoatSpeed, 0, dir.Unit.Z*S.BoatSpeed) end
        elseif bBV then bBV:Destroy(); bBV=nil; bRoot=nil end
    elseif bBV then bBV:Destroy(); bBV=nil; bRoot=nil end
    if S.AntiFling and LP.Character then
        local hr, hm = HRP(), HUM()
        if hr and hm then
            local fly = hr:FindFirstChildOfClass("BodyVelocity") or hr:FindFirstChildOfClass("BodyGyro")
            if not fly then
                local st = hm:GetState()
                if hr.Velocity.Magnitude>250 or hm.PlatformStand or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.Physics then
                    if goodCF then pcall(function() hr.CFrame=goodCF end) end
                    hr.Velocity=Vector3.zero; hr.RotVelocity=Vector3.zero
                    pcall(function() hm.PlatformStand=false; hm:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                else
                    if not goodCF or (hr.Position-goodCF.Position).Magnitude>1 then goodCF=hr.CFrame end
                end
            end
        end
    end
    if S.NoClip and LP.Character then for _,p in ipairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end
    if S.AntiVoid and LP.Character then local h=HRP(); if h and h.Position.Y<-50 then h.CFrame=CFrame.new(h.Position.X,50,h.Position.Z) end end
    if S.FOVOn then workspace.CurrentCamera.FieldOfView=S.FOV end
    if S.TimeOn then L.ClockTime=S.TimeVal end
    if S.WalkWater then
        if not wwPart then wwPart=Instance.new("Part"); wwPart.Name="RapyWW"; wwPart.Size=Vector3.new(7,1,7); wwPart.Anchored=true; wwPart.CanCollide=true; wwPart.Transparency=1; wwPart.Parent=workspace end
        local h=HRP(); if h then wwPart.CFrame=CFrame.new(h.Position.X, h.Position.Y-3.1, h.Position.Z) end
    elseif wwPart then wwPart:Destroy(); wwPart=nil end
    if S.Chams and LP.Character then
        if not cham or cham.Parent~=LP.Character then
            if cham then cham:Destroy() end
            cham=Instance.new("Highlight"); cham.Adornee=LP.Character; cham.Parent=LP.Character
        end
        local hu=(tick()%5)/5
        cham.FillColor=Color3.fromHSV(hu,1,1); cham.OutlineColor=Color3.fromHSV((hu+0.5)%1,1,1)
    elseif cham then cham:Destroy(); cham=nil end
    if S.Gather then
        local h=HRP()
        if h then for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character then local ph=p.Character:FindFirstChild("HumanoidRootPart"); if ph then pcall(function() ph.CFrame=h.CFrame+Vector3.new(math.random(-3,3),3,math.random(-3,3)) end) end end end end
    end
    if S.FreezeTarget and selP then freeze(selP, true) end
    if S.ESP then
        for p,d in pairs(espO) do
            local ch=p.Character; local hd=ch and ch:FindFirstChild("Head"); local hr=ch and ch:FindFirstChild("HumanoidRootPart"); local hm=ch and ch:FindFirstChildOfClass("Humanoid")
            if hd and hr and hm and hm.Health>0 then
                local hp, on = workspace.CurrentCamera:WorldToViewportPoint(hd.Position+Vector3.new(0,0.5,0))
                local lp2 = workspace.CurrentCamera:WorldToViewportPoint(hr.Position-Vector3.new(0,3,0))
                local bh=math.abs(hp.Y-lp2.Y); local bw=bh/1.5; local cl=tCol(p); local ds=(workspace.CurrentCamera.CFrame.Position-hd.Position).Magnitude
                if on and ds<5000 then
                    d.Box.Visible=S.Box; d.BO.Visible=S.Box
                    if S.Box then d.Box.Size=Vector2.new(bw,bh); d.Box.Position=Vector2.new(hp.X-bw/2,hp.Y-bh/2); d.Box.Color=cl; d.BO.Size=Vector2.new(bw+2,bh+2); d.BO.Position=Vector2.new(hp.X-bw/2-1,hp.Y-bh/2-1) end
                    d.HB.Visible=S.HP; d.H.Visible=S.HP
                    if S.HP then local pct=hm.Health/hm.MaxHealth; local bx=hp.X-bw/2-7; local by=hp.Y-bh/2; d.HB.Size=Vector2.new(4,bh); d.HB.Position=Vector2.new(bx,by); d.H.Size=Vector2.new(4,bh*pct); d.H.Position=Vector2.new(bx,by+bh*(1-pct)); d.H.Color=Color3.new(math.min(1,2*(1-pct)),math.min(1,2*pct),0) end
                    d.Line.Visible=S.Line
                    if S.Line then d.Line.From=Vector2.new(workspace.CurrentCamera.ViewportSize.X/2, workspace.CurrentCamera.ViewportSize.Y); d.Line.To=Vector2.new(hp.X,hp.Y); d.Line.Color=cl end
                    d.Name.Visible=S.Name
                    if S.Name then d.Name.Text=p.DisplayName or p.Name; d.Name.Position=Vector2.new(hp.X,hp.Y-bh/2-20); d.Name.Color=cl end
                    d.Dist.Visible=S.Dist
                    if S.Dist then d.Dist.Text=string.format("%d studs", math.floor(ds)); d.Dist.Position=Vector2.new(hp.X,hp.Y+bh/2+2); d.Dist.Color=Color3.fromRGB(200,200,200) end
                    d.Arrow.Visible=false
                else
                    d.Box.Visible=false; d.BO.Visible=false; d.HB.Visible=false; d.H.Visible=false; d.Line.Visible=false; d.Name.Visible=false; d.Dist.Visible=false
                    if S.OffscreenArrow and hr then
                        local cam = workspace.CurrentCamera; local camPos = cam.CFrame.Position
                        local dir = (hr.Position - camPos); local right = cam.CFrame.RightVector; local up = cam.CFrame.UpVector
                        local dotR = dir:Dot(right); local dotU = dir:Dot(up)
                        local vpSize = cam.ViewportSize; local cx, cy = vpSize.X/2, vpSize.Y/2
                        local angle = math.atan2(dotU, dotR); local margin = S.ArrowMargin or 40
                        local radius = math.min(vpSize.X, vpSize.Y)/2 - margin
                        local ax = cx + math.cos(angle) * radius; local ay = cy - math.sin(angle) * radius
                        d.Arrow.Visible=true; d.Arrow.Position=Vector2.new(ax, ay); d.Arrow.Color=cl; d.Arrow.Size=Vector2.new(18, 18); d.Arrow.Rotation = math.deg(angle) + 90
                    else d.Arrow.Visible=false end
                end
            else
                d.Box.Visible=false; d.BO.Visible=false; d.HB.Visible=false; d.H.Visible=false; d.Line.Visible=false; d.Name.Visible=false; d.Dist.Visible=false; d.Arrow.Visible=false
            end
        end
    else
        for _,d in pairs(espO) do d.Box.Visible=false; d.BO.Visible=false; d.HB.Visible=false; d.H.Visible=false; d.Line.Visible=false; d.Name.Visible=false; d.Dist.Visible=false; d.Arrow.Visible=false end
    end
    if S.ChestESP then
        local cm=workspace.CurrentCamera; local seen={}
        for _,p in ipairs(workspace:GetDescendants()) do
            if p:IsA("BasePart") then
                local nm=p.Name:lower()
                if nm:find("chest") or nm:find("goldenchest") or nm=="trigger" or nm:find("reward") or nm:find("crate") or nm:find("treasure") then
                    if not (LP.Character and p:IsDescendantOf(LP.Character)) then
                        local pos,on=cm:WorldToViewportPoint(p.Position); local ds=(cm.CFrame.Position-p.Position).Magnitude
                        if on and ds<1500 then
                            seen[p]=true; local d=mkCh(p); local sz=p.Size
                            local top=cm:WorldToViewportPoint(p.Position+Vector3.new(0,sz.Y/2+1,0)); local bot=cm:WorldToViewportPoint(p.Position-Vector3.new(0,sz.Y/2,0))
                            local bh=math.abs(top.Y-bot.Y); local bw=math.max(bh/1.5,30)
                            d.Box.Visible=true; d.Box.Size=Vector2.new(bw,bh); d.Box.Position=Vector2.new(pos.X-bw/2,pos.Y-bh/2)
                            d.Text.Visible=true; d.Text.Text=p.Name..string.format(" [%dm]",math.floor(ds)); d.Text.Position=Vector2.new(pos.X,top.Y-16)
                        end
                    end
                end
            end
        end
        for p,d in pairs(chD) do if not seen[p] then d.Box.Visible=false; d.Text.Visible=false; if not p.Parent then for _,o in pairs(d) do o:Remove() end; chD[p]=nil end end end
    else for _,d in pairs(chD) do d.Box.Visible=false; d.Text.Visible=false end end
    if S.BoatESP then
        local cm=workspace.CurrentCamera; local seen={}
        for _,p in ipairs(P:GetPlayers()) do
            if p.Character then
                local hm=p.Character:FindFirstChildOfClass("Humanoid"); local st=hm and hm.SeatPart
                if st then
                    local rt=st.AssemblyRootPart or st
                    if rt and rt:IsA("BasePart") then
                        seen[rt]=true; local pos,on=cm:WorldToViewportPoint(rt.Position); local ds=(cm.CFrame.Position-rt.Position).Magnitude; local d=mkBt(rt)
                        if on and ds<2000 then d.Text.Visible=true; d.Text.Text=(p.DisplayName or p.Name).." [Boat "..math.floor(ds).."m]"; d.Text.Position=Vector2.new(pos.X,pos.Y-20) else d.Text.Visible=false end
                    end
                end
            end
        end
        for p,d in pairs(btD) do if not seen[p] then d.Text.Visible=false; if not p.Parent then d.Text:Remove(); btD[p]=nil end end end
    else for _,d in pairs(btD) do d.Text.Visible=false end end

    -- HUD UPDATE (БЕЗОПАСНЫЙ, ВРЕМЯ С УСТРОЙСТВА)
    if S.HUD then
        hudGui.Enabled = true
        hudFpsCount = (tonumber(hudFpsCount) or 0) + 1
        local now = tick()
        if now - (tonumber(hudFpsTimer) or now) >= 0.5 then
            local fps = 0
            if hudFpsTimer and hudFpsTimer > 0 then fps = hudFpsCount / (now - hudFpsTimer) end
            hudFpsCount = 0; hudFpsTimer = now
            hudFPS.Text = string.format("%d FPS", math.floor(tonumber(fps) or 0))

            local ping = 0
            pcall(function()
                local stats = game:GetService("Stats")
                local net = stats:FindFirstChild("Network")
                local p = net and net:FindFirstChild("Ping")
                if p and tonumber(p.Value) then ping = math.floor(p.Value) end
            end)
            hudPingVal = tonumber(ping) or 0
            hudPing.Text = string.format("%d ms", hudPingVal)

            local dt = os.date("*t")
            hudClock.Text = string.format("%02d:%02d", tonumber(dt.hour) or 0, tonumber(dt.minute) or 0)

            local tps = 20
            pcall(function()
                local s = game:GetService("Stats")
                local ws = s:FindFirstChild("Workspace")
                local hb = ws and ws:FindFirstChild("Heartbeat")
                local val = hb and hb:FindFirstChild("value")
                if val and tonumber(val.Value) and val.Value > 0 then tps = 1 / val.Value end
            end)
            tps = tonumber(tps) or 20
            tpsText.Text = string.format("%.1f TPS", math.min(60, tps)):gsub("%.", ",")
        end
    else
        hudGui.Enabled = false
    end
    renderSkeleton()
end))

-- BACKGROUND LOOPS
task.spawn(function()
    while not UNLOADED do
        task.wait(0.8)
        if S.AutoChest then
            local hr=HRP()
            if hr then
                pcall(function()
                    for _,d in ipairs(workspace:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and d.Enabled then
                            local pn=(d.Parent and d.Parent.Name or ""):lower()
                            if pn:find("chest") or pn:find("reward") or pn:find("crate") then if not chCD[d] or tick()-chCD[d]>2 then fireproximityprompt(d); chCD[d]=tick() end end
                        elseif d:IsA("BasePart") and d.Name=="Trigger" then
                            local pn=(d.Parent and d.Parent.Name or ""):lower()
                            if pn:find("chest") or pn:find("reward") then if not chCD[d] or tick()-chCD[d]>2 then pcall(function() firetouchinterest(hr,d,0); task.wait(0.05); firetouchinterest(hr,d,1) end); chCD[d]=tick() end end
                        end
                    end
                end)
            end
        end
        if S.AutoBuy then
            pcall(function()
                local flt = (S.AutoBuyItem or ""):lower()
                for _,c in ipairs({LP:FindFirstChild("PlayerGui"), CG}) do
                    if c then
                        for _,o in ipairs(c:GetDescendants()) do
                            if o:IsA("TextButton") and o.Visible and o.Active~=false then
                                local txt=tostring(o.Text):lower()
                                if (flt~="" and txt:find(flt)) or (flt=="" and (txt:find("buy") or txt:find("купить"))) then clickButton(o); task.wait(0.3) end
                            end
                        end
                    end
                end
            end)
        end
    end
end)

task.spawn(function()
    while not UNLOADED do
        task.wait(2)
        if S.AutoRejoin then pcall(function() if LP.Parent==nil or not game:IsLoaded() then task.wait(3); TP:Teleport(537413528, LP) end end) end
    end
end)

task.spawn(function()
    while not UNLOADED do
        task.wait(0.3)
        pcall(hideOldRapyBtn)
    end
end)

-- ============================================================
-- SHOP LOAD + PINE TREE
-- ============================================================
task.spawn(function()
    if UNLOADED then return end
    pcall(function() loadstring(game:HttpGet('https://guardscripts.com/loader/script?id=g_09dafbcd', true))() end)

    task.spawn(function()
        for _ = 1, 60 do
            task.wait(0.5)
            if UNLOADED then break end
            local g = findPineGui()
            if g then
                if S.HidePine then hidePineWindowOnly(g) else showPineWindow(g) end
                makePineDraggable(g)
                RS:Notify({Title="RapyScript", Content="Pine Tree: "..(S.HidePine and "окно скрыто" or "окно показано")..", иконка активна", Duration=2})
                break
            end
        end
    end)

    local startT = tick()
    while not shopGui and not UNLOADED and (tick() - startT) < 60 do
        refreshShopRefs()
        if not shopGui then task.wait(0.15) end
    end
    if not shopGui then pcall(function() stL:Set("Не загрузилось") end); return end
    if buyDD then local l = scanBuy(); if #l > 0 then pcall(function() buyDD:Refresh(l, true) end) end end
    pcall(function() stL:Set("Готово") end)
end)

task.spawn(function()
    while not UNLOADED do
        task.wait(2)
        if not shopGui or not shopGui.Parent then
            refreshShopRefs()
            if shopGui then
                if buyDD then local l = scanBuy(); if #l > 0 then pcall(function() buyDD:Refresh(l, true) end) end end
                pcall(function() stL:Set("Готово") end)
            end
        end
    end
end)

RS:Notify({Title="RapyScript", Content="Обновление "..V.." - загружен. TG: @mctirs_fnaf", Duration=5})
