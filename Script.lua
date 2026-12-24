-- ============================================================
-- RapyScript | BABFT FULL v6.4
-- TG: @mctirs_fnaf
-- ============================================================

local SCRIPT_VERSION = "6.4"
local RapyScript = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local TREE_PRICE = 80
local G = "G"

local S = {
    Speed = false, WalkSpeed = 16,
    NoClip = false, GodMode = false, WaterGod = false,
    ESP = false, ESP_Box = true, ESP_Name = true, ESP_Line = true, ESP_HP = true, ESP_Dist = true,
    ChestESP = false, BoatESP = false,
    XRay = false, Chams = false, FPSBoost = false,
    Fullbright = false, FOV = 70, FOVEnabled = false,
    TimeEnabled = false, TimeValue = 12,
    AntiVoid = true, AntiFling = true,
    AutoChest = false, AutoBuy = false, AutoBuyItem = "",
    TreeQty = 1, Gold = 0,
    Farm = false, FarmRuns = 0, FarmStageDelay = 0.25, FarmChestDelay = 1.0,
    FarmAutoRespawn = true, FarmWaitAfterDeath = 2.0,
    InfJump = false, AutoRun = true, AutoRejoin = false,
    WalkWater = false, BoatBoost = false, BoatSpeed = 150,
    GatherAll = false, FreezeAll = false, FreezeTarget = false,
    CandyFarm = false, CandyHideUI = false, AntiAFK = true,
}

local CONNECTIONS = {}
local UNLOADED = false
local function track(c) table.insert(CONNECTIONS, c); return c end

local espObjects, chestDrawings, boatDrawings = {}, {}, {}
local shopGui, shopTextBox, shopBuyBtn, buyDropdown
local shopButtons = {}
local farmThread, farmReturnCF, farmWasRunning
local spectateConn, selectedPlayer, selectedQuest, questRunning
local candyThread, candyConnection, CandyPool = nil, nil, {}
local candyCounts = { house = 0, blue = 0, yellow = 0, purple = 0 }
local lastGoodCF, chestCooldowns = nil, {}
local walkWaterPart, boatBV, boatRoot, chamHighlight
local fpsRestoreList = {}
local origGlobalShadows = Lighting.GlobalShadows
local UI = {}

pcall(function()
    if hookmetamethod and getnamecallmethod then
        local old
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if (m == "Kick" or m == "kick") and self == LocalPlayer then return nil end
            return old(self, ...)
        end))
    end
end)

if getgenv().RapyAutoRun == nil then getgenv().RapyAutoRun = true end
S.AutoRun = getgenv().RapyAutoRun
local AUTORUN_CODE = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/rapy-code/rapy-babft/main/Script.lua"))()]]

local function setAutoRun(v)
    getgenv().RapyAutoRun = v; S.AutoRun = v
    pcall(function()
        if v then
            if queue_on_teleport then queue_on_teleport(AUTORUN_CODE)
            elseif syn and syn.queue_on_teleport then syn.queue_on_teleport(AUTORUN_CODE) end
        else
            if queue_on_teleport then queue_on_teleport("")
            elseif syn and syn.queue_on_teleport then syn.queue_on_teleport("") end
        end
    end)
end
setAutoRun(S.AutoRun)

local function getHRP() local c = LocalPlayer.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getHumanoid() local c = LocalPlayer.Character; return c and c:FindFirstChildOfClass("Humanoid") end

local function returnBackOnce()
    if not farmReturnCF then return end
    local target = farmReturnCF
    task.spawn(function()
        for _ = 1, 100 do
            local hrp = getHRP()
            if hrp then pcall(function() hrp.CFrame = target end) return end
            task.wait(0.1)
        end
    end)
end

local function isOurGui(name)
    if not name then return false end
    local n = tostring(name)
    return n == "RapyScript" or n == "Rayfield" or n:find("Rapy") ~= nil or n:find("Rayfield") ~= nil
end

local function findShopGui()
    for _, container in ipairs({ LocalPlayer:FindFirstChild("PlayerGui"), CoreGui }) do
        if container then
            for _, guiObj in ipairs(container:GetChildren()) do
                if guiObj:IsA("ScreenGui") and not isOurGui(guiObj.Name) then
                    for _, desc in ipairs(guiObj:GetDescendants()) do
                        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                            local t = tostring(desc.Text)
                            if t:find("PineTree") or t:find("Buy Pine") then return guiObj end
                        end
                    end
                end
            end
        end
    end
end

local function scanShopButtons()
    shopButtons = {}; local seen = {}
    for _, container in ipairs({ LocalPlayer:FindFirstChild("PlayerGui"), CoreGui }) do
        if container then
            for _, d in ipairs(container:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = tostring(d.Text); local tl = t:lower()
                    if (tl:find("buy") or tl:find("купить")) and not seen[t] then
                        seen[t] = true; table.insert(shopButtons, t)
                    end
                end
            end
        end
    end
    return shopButtons
end

local function unloadScript()
    if UNLOADED then return end
    UNLOADED = true
    for _, c in ipairs(CONNECTIONS) do pcall(function() c:Disconnect() end) end
    CONNECTIONS = {}
    for _, list in pairs({espObjects, chestDrawings, boatDrawings}) do
        for _, d in pairs(list) do for _, o in pairs(d) do pcall(function() o:Remove() end) end end
    end
    espObjects, chestDrawings, boatDrawings = {}, {}, {}
    for _, obj in ipairs(CoreGui:GetChildren()) do
        if obj.Name ~= "Rayfield" and obj.Name ~= "RapyScript" and isOurGui(obj.Name) then pcall(function() obj:Destroy() end) end
    end
    if S.XRay then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and not (LocalPlayer.Character and d:IsDescendantOf(LocalPlayer.Character)) then
                pcall(function() d.LocalTransparencyModifier = 0 end)
            end
        end
    end
    if walkWaterPart then pcall(function() walkWaterPart:Destroy() end) end
    if boatBV then pcall(function() boatBV:Destroy() end) end
    if chamHighlight then pcall(function() chamHighlight:Destroy() end) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp then pcall(function() hrp.Anchored = false end) end
            if hum then pcall(function() hum.WalkSpeed = 16; hum.PlatformStand = false end) end
        end
    end
    for _, item in ipairs(fpsRestoreList) do pcall(function() item[1][item[2]] = item[3] end) end
    pcall(function() Lighting.GlobalShadows = origGlobalShadows end)
    pcall(function()
        if queue_on_teleport then queue_on_teleport("")
        elseif syn and syn.queue_on_teleport then syn.queue_on_teleport("") end
    end)
    pcall(function() RapyScript:Destroy() end)
    print("RapyScript v" .. SCRIPT_VERSION .. " unloaded. TG: @mctirs_fnaf")
end

local GOLD_NAMES = {"gold","Gold","GoldValue","goldvalue","Wood","wood"}
local DATA_NAMES = {"data","Data","stats","Stats","playerdata","PlayerData"}
local function readGold()
    local found = nil
    pcall(function()
        local df = nil
        for _, n in ipairs(DATA_NAMES) do df = LocalPlayer:FindFirstChild(n); if df then break end end
        if df then
            for _, vn in ipairs(GOLD_NAMES) do
                local v = df:FindFirstChild(vn)
                if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then found = math.floor(v.Value); return end
            end
            for _, d in ipairs(df:GetDescendants()) do
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local nl = d.Name:lower()
                    if nl:find("gold") or nl:find("wood") then found = math.floor(d.Value); return end
                end
            end
        end
    end)
    if found then return found end
    pcall(function()
        for _, a in ipairs({"gold","Gold","Wood","Coins","Money"}) do
            local v = LocalPlayer:GetAttribute(a)
            if type(v) == "number" then found = math.floor(v); return end
        end
    end)
    if found then return found end
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            for _, v in ipairs(ls:GetChildren()) do
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    local nl = v.Name:lower()
                    if nl:find("gold") or nl:find("wood") or nl:find("coin") or nl:find("money") then found = math.floor(v.Value); return end
                end
            end
        end
    end)
    return found or S.Gold
end
local function refreshGold() local g = readGold(); if g then S.Gold = g end end

local Window = RapyScript:CreateWindow({
    Name = "RapyScript",
    LoadingTitle = "RapyScript",
    LoadingSubtitle = "BABFT FULL v" .. SCRIPT_VERSION .. " | TG: @mctirs_fnaf",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

task.spawn(function()
    for _ = 1, 30 do
        task.wait(0.5)
        if UNLOADED then break end
        pcall(function()
            for _, c in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
                if c then
                    for _, obj in ipairs(c:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            local ok, t = pcall(function() return obj.Text end)
                            if ok and type(t) == "string" and t ~= "" then
                                if t == "Rayfield Keybind" then obj.Text = "RapyScript Keybind"
                                elseif t == "Show Rayfield" then obj.Text = "Show RapyScript"
                                elseif t == "Hide Rayfield" then obj.Text = "Hide RapyScript"
                                elseif t:find("Rayfield") then obj.Text = t:gsub("Rayfield", "RapyScript") end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

task.spawn(function()
    for _ = 1, 30 do
        task.wait(0.5)
        if UNLOADED then break end
        pcall(function()
            for _, c in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
                if c then
                    for _, obj in ipairs(c:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                            local ok, t = pcall(function() return obj.Text end)
                            if ok and type(t) == "string" and t:lower() == "button" then
                                pcall(function() obj.Visible = false; obj.TextTransparency = 1 end)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- ФАРМ
local FarmTab = Window:CreateTab("Фарм", 4483362458)
local farmStatus = FarmTab:CreateLabel("Статус: выключен")
local farmStats  = FarmTab:CreateLabel("Забегов: 0")

UI.Farm = FarmTab:CreateToggle({
    Name = "Автофарм", CurrentValue = false, Flag = "FarmToggle",
    Callback = function(v)
        S.Farm = v
        if v then
            farmReturnCF = nil
            local h = getHRP(); if h then farmReturnCF = h.CFrame end
            farmWasRunning = true; S.FarmRuns = 0
            farmStats:Set("Забегов: 0"); farmStatus:Set("Статус: работает...")
            if farmThread then task.cancel(farmThread) end
            farmThread = task.spawn(function()
                while S.Farm and not UNLOADED do
                    pcall(function()
                        local char = LocalPlayer.Character
                        if not char or not char:FindFirstChild("HumanoidRootPart") then
                            LocalPlayer.CharacterAdded:Wait(); task.wait(0.3); char = LocalPlayer.Character
                        end
                        if not char then return end
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        local humanoid = char:FindFirstChildOfClass("Humanoid")
                        if not hrp or not humanoid then task.wait(0.3) return end
                        if humanoid.Health <= 0 then humanoid.Died:Wait(); task.wait(S.FarmWaitAfterDeath); return end
                        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
                        local stages = workspace:FindFirstChild("BoatStages")
                        local normal = stages and stages:FindFirstChild("NormalStages")
                        if not normal then return end
                        local endStage = normal:FindFirstChild("TheEnd")
                        local goldenChest = endStage and endStage:FindFirstChild("GoldenChest")
                        local chestTrigger = goldenChest and goldenChest:FindFirstChild("Trigger")
                        for _, stage in ipairs(normal:GetChildren()) do
                            if not S.Farm then break end
                            if humanoid.Health <= 0 then return end
                            for _, part in ipairs(stage:GetDescendants()) do
                                if part:IsA("BasePart") then
                                    local target = part.CFrame + Vector3.new(0, 8, 0)
                                    local distance = (hrp.Position - target.Position).Magnitude
                                    local duration = math.clamp(distance / 240, 0.1, 1.5)
                                    local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = target})
                                    tween:Play(); tween.Completed:Wait(); task.wait(S.FarmStageDelay); break
                                end
                            end
                        end
                        if chestTrigger and S.Farm and humanoid.Health > 0 then hrp.CFrame = chestTrigger.CFrame; task.wait(S.FarmChestDelay) end
                        if S.Farm and humanoid.Health > 0 then
                            local goldEvent = workspace:FindFirstChild("ClaimRiverResultsGold")
                            if goldEvent then pcall(function() if goldEvent:IsA("RemoteFunction") then goldEvent:InvokeServer() else goldEvent:FireServer() end end) end
                            S.FarmRuns = S.FarmRuns + 1; farmStats:Set("Забегов: " .. S.FarmRuns)
                            task.wait(0.5)
                            if S.FarmAutoRespawn and humanoid.Health > 0 then humanoid.Health = 0 end
                            LocalPlayer.CharacterAdded:Wait(); task.wait(0.5)
                        end
                    end)
                    task.wait(0.2)
                end
                farmStatus:Set("Статус: выключен")
            end)
        else
            if farmThread then task.cancel(farmThread); farmThread = nil end
            farmStatus:Set("Статус: выключен")
            if farmWasRunning then farmWasRunning = false; returnBackOnce() end
        end
    end,
})

FarmTab:CreateSlider({Name = "Задержка между стадиями", Range = {0.1, 1.0}, Increment = 0.05, Suffix = " сек", CurrentValue = 0.25, Flag = "FarmStageDelay", Callback = function(v) S.FarmStageDelay = v end})
FarmTab:CreateSlider({Name = "Задержка после сундука", Range = {0.5, 3.0}, Increment = 0.1, Suffix = " сек", CurrentValue = 1.0, Flag = "FarmChestDelay", Callback = function(v) S.FarmChestDelay = v end})
FarmTab:CreateSlider({Name = "Ожидание после смерти", Range = {1.0, 5.0}, Increment = 0.5, Suffix = " сек", CurrentValue = 2.0, Flag = "FarmWaitAfterDeath", Callback = function(v) S.FarmWaitAfterDeath = v end})
FarmTab:CreateToggle({Name = "Авто-респавн", CurrentValue = true, Flag = "FarmAutoRespawnToggle", Callback = function(v) S.FarmAutoRespawn = v end})
FarmTab:CreateButton({Name = "Сбросить статистику", Callback = function() S.FarmRuns = 0; farmStats:Set("Забегов: 0") end})

FarmTab:CreateDivider()
FarmTab:CreateSection("Авто-открытие сундуков")
UI.AutoChest = FarmTab:CreateToggle({Name = "Авто-сундуки (Trigger/Prompt)", CurrentValue = false, Flag = "AutoChestToggle", Callback = function(v) S.AutoChest = v end})
FarmTab:CreateButton({Name = "Собрать сундуки сейчас", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local count = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local pn = (d.Parent and d.Parent.Name or ""):lower()
            if pn:find("chest") or pn:find("reward") or pn:find("crate") then pcall(function() fireproximityprompt(d) count = count + 1 end) end
        elseif d:IsA("BasePart") and d.Name == "Trigger" then
            local pn = (d.Parent and d.Parent.Name or ""):lower()
            if pn:find("chest") or pn:find("reward") then pcall(function() firetouchinterest(hrp, d, 0); task.wait(0.05); firetouchinterest(hrp, d, 1) count = count + 1 end) end
        end
    end
    RapyScript:Notify({Title = "RapyScript", Content = "Сундуков активировано: " .. count, Duration = 2})
end})

FarmTab:CreateDivider()
FarmTab:CreateSection("Фарм конфет (Halloween)")
local candyStatus = FarmTab:CreateLabel("Статус: выключен")
local candyStatsHouse = FarmTab:CreateLabel("Домов: 0")
local candyStatsCandy = FarmTab:CreateLabel("Конфет: 0")
local function candyForce(part)
    if CandyPool[part] then return end
    CandyPool[part] = RunService.Heartbeat:Connect(function()
        if not S.CandyFarm or not part or not part.Parent then
            if CandyPool[part] then CandyPool[part]:Disconnect(); CandyPool[part] = nil end
            return
        end
        local hrp = getHRP()
        if hrp then part.CFrame = hrp.CFrame; part.Size = Vector3.new(10,10,10); part.CanCollide = false; part.Transparency = 1 end
    end)
end
local function candyAutoFarm()
    local houses = workspace:FindFirstChild("Houses"); if not houses then return end
    for _, sdf in ipairs(houses:GetDescendants()) do
        if sdf.Name == "DoorInnerTouch" and sdf:IsA("BasePart") and not sdf:GetAttribute("Forced") then
            candyCounts.house = candyCounts.house + 1; candyForce(sdf); sdf:SetAttribute("Forced", true)
        end
        if sdf.Name == "GiantHand" then pcall(function() sdf:Destroy() end) end
    end
    candyStatsHouse:Set("Домов: " .. candyCounts.house)
end
local function startCandyFarm()
    if candyThread then task.cancel(candyThread) end
    if candyConnection then candyConnection:Disconnect() end
    local houses = workspace:FindFirstChild("Houses")
    if not houses then RapyScript:Notify({Title = "RapyScript", Content = "Нет Houses (ивент не активен)", Duration = 4}); return end
    candyConnection = houses.ChildAdded:Connect(function() if not S.CandyFarm then return end task.wait(0.3) candyAutoFarm() end)
    track(candyConnection)
    candyThread = task.spawn(function()
        while S.CandyFarm and not UNLOADED do
            pcall(function()
                candyAutoFarm()
                local data = LocalPlayer:FindFirstChild("Data")
                if data then
                    local cb, co, cp = data:FindFirstChild("CandyBlue"), data:FindFirstChild("CandyOrange"), data:FindFirstChild("CandyPurple")
                    if cb then candyCounts.blue = cb.Value end
                    if co then candyCounts.yellow = co.Value end
                    if cp then candyCounts.purple = cp.Value end
                    candyStatsCandy:Set(string.format("Конфет: %d (🔵%d 🟡%d 🟣%d)", candyCounts.blue + candyCounts.yellow + candyCounts.purple, candyCounts.blue, candyCounts.yellow, candyCounts.purple))
                end
            end)
            task.wait(1)
        end
    end)
    candyStatus:Set("Статус: работает...")
end
FarmTab:CreateToggle({Name = "Фарм конфет", CurrentValue = false, Flag = "CandyFarmToggle", Callback = function(v)
    S.CandyFarm = v
    if v then startCandyFarm() else
        if candyThread then task.cancel(candyThread); candyThread = nil end
        if candyConnection then candyConnection:Disconnect(); candyConnection = nil end
        for _, c in pairs(CandyPool) do pcall(function() c:Disconnect() end) end
        CandyPool = {}; candyStatus:Set("Статус: выключен")
    end
end})
FarmTab:CreateToggle({Name = "Скрывать UI (Backpack)", CurrentValue = false, Flag = "CandyHideUI", Callback = function(v) S.CandyHideUI = v; pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not v) end) end})
FarmTab:CreateToggle({Name = "Anti-AFK", CurrentValue = true, Flag = "AntiAFK", Callback = function(v) S.AntiAFK = v end})

-- МАГАЗИН
local ShopTab = Window:CreateTab("Магазин", 4483362458)
local statusLabel  = ShopTab:CreateLabel("Статус: загрузка...")
local priceLabel   = ShopTab:CreateLabel("Цена за 1 шт: " .. TREE_PRICE .. " " .. G)
local costLabel    = ShopTab:CreateLabel("Покупка: 1 шт × " .. TREE_PRICE .. " = " .. TREE_PRICE .. " " .. G)
local goldLabel    = ShopTab:CreateLabel("Голда: определяется...")
local verdictLabel = ShopTab:CreateLabel("Вердикт: —")
ShopTab:CreateInput({Name = "Сколько ёлок купить", PlaceholderText = "Например: 25", RemoveTextAfterFocusLost = false, Flag = "TreeQtyInput", Callback = function(text) local n = tonumber(text); if n and n >= 1 then S.TreeQty = math.floor(n) end end})
local function syncQty()
    pcall(function()
        for _, d in ipairs(CoreGui:GetDescendants()) do
            if d:IsA("TextBox") and d.PlaceholderText == "Например: 25" then
                local n = tonumber(d.Text); if n and n >= 1 then S.TreeQty = math.floor(n) end; break
            end
        end
    end)
end
local function updateShopUI()
    local need = S.TreeQty * TREE_PRICE
    pcall(function()
        priceLabel:Set("Цена за 1 шт: " .. TREE_PRICE .. " " .. G)
        costLabel:Set(string.format("Покупка: %d шт × %d = %d %s", S.TreeQty, TREE_PRICE, need, G))
        goldLabel:Set("Голда: " .. S.Gold .. " " .. G)
        if S.Gold >= need then verdictLabel:Set("Вердикт: Хватает ✅")
        else verdictLabel:Set(string.format("Вердикт: НЕ хватает ❌ (недостаёт %d %s)", need - S.Gold, G)) end
    end)
end
task.spawn(function() while not UNLOADED do task.wait(0.4); refreshGold(); updateShopUI() end end)
ShopTab:CreateButton({Name = "Купить ёлки", Callback = function()
    syncQty(); refreshGold(); updateShopUI()
    local need = S.TreeQty * TREE_PRICE
    if S.Gold < need then RapyScript:Notify({Title = "RapyScript", Content = string.format("НЕ хватает ❌ Голда: %d / Нужно: %d", S.Gold, need), Duration = 4}); return end
    if not shopBuyBtn or not shopTextBox then RapyScript:Notify({Title = "RapyScript", Content = "Магазин ещё не готов", Duration = 3}); return end
    pcall(function() shopTextBox.Text = tostring(S.TreeQty) end); task.wait(0.1)
    local triggered = false
    if getconnections then
        local okc, conns = pcall(getconnections, shopBuyBtn.MouseButton1Click)
        if okc and conns and #conns > 0 then
            for _, c in pairs(conns) do
                if c.Function then task.spawn(c.Function); triggered = true
                elseif c.callback then task.spawn(c.callback); triggered = true end
            end
        end
    end
    if not triggered then
        if firesignal then pcall(firesignal, shopBuyBtn.MouseButton1Click) else pcall(function() shopBuyBtn.MouseButton1Click:Fire() end) end
    end
    RapyScript:Notify({Title = "RapyScript", Content = string.format("Хватает ✅ Покупка: %d шт × %d = %d %s", S.TreeQty, TREE_PRICE, need, G), Duration = 3})
end})

ShopTab:CreateDivider()
ShopTab:CreateSection("Авто-покупка предметов")
ShopTab:CreateToggle({Name = "Авто-покупка вкл", CurrentValue = false, Flag = "AutoBuyToggle", Callback = function(v) S.AutoBuy = v end})
buyDropdown = ShopTab:CreateDropdown({Name = "Выбрать предмет для покупки", Options = {}, CurrentOption = {}, Flag = "AutoBuyItemDropdown", Callback = function(opt) S.AutoBuyItem = type(opt) == "table" and opt[1] or opt end})
ShopTab:CreateButton({Name = "Обновить список предметов", Callback = function()
    local list = scanShopButtons()
    if #list == 0 then RapyScript:Notify({Title = "RapyScript", Content = "Магазин закрыт или предметы не найдены", Duration = 3})
    else buyDropdown:Refresh(list, true); RapyScript:Notify({Title = "RapyScript", Content = "Найдено: " .. #list, Duration = 3}) end
end})
ShopTab:CreateButton({Name = "Сбросить выбор (Все Buy)", Callback = function() S.AutoBuyItem = ""; buyDropdown:Refresh(scanShopButtons(), true); RapyScript:Notify({Title = "RapyScript", Content = "Выбор сброшен", Duration = 2}) end})

-- ДВИЖЕНИЕ
local MoveTab = Window:CreateTab("Движение", 4483362458)
MoveTab:CreateButton({Name = "Запустить окно Fly V4", Callback = function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fly-V4-modern-244457"))() end})
UI.Speed = MoveTab:CreateToggle({Name = "Speed", CurrentValue = false, Flag = "SpeedToggle", Callback = function(v)
    S.Speed = v
    if not v then local h = getHumanoid(); if h then h.WalkSpeed = 16 end end
end})
MoveTab:CreateSlider({Name = "Скорость ходьбы", Range = {16, 300}, Increment = 4, Suffix = " studs/s", CurrentValue = 16, Flag = "WalkSpeed", Callback = function(v) S.WalkSpeed = v end})
MoveTab:CreateToggle({Name = "Noclip", CurrentValue = false, Flag = "NoclipToggle", Callback = function(v) S.NoClip = v end})
MoveTab:CreateToggle({Name = "Бесконечный прыжок (дабл-джамп)", CurrentValue = false, Flag = "InfJumpToggle", Callback = function(v) S.InfJump = v end})
MoveTab:CreateToggle({Name = "Anti-Fling / Anti-Ragdoll", CurrentValue = true, Flag = "AntiFlingToggle", Callback = function(v) S.AntiFling = v end})
MoveTab:CreateToggle({Name = "Walk on Water", CurrentValue = false, Flag = "WalkWaterToggle", Callback = function(v) S.WalkWater = v end})
MoveTab:CreateDivider()
MoveTab:CreateSection("Лодка")
UI.BoatBoost = MoveTab:CreateToggle({Name = "Boat Speed Boost", CurrentValue = false, Flag = "BoatBoostToggle", Callback = function(v)
    S.BoatBoost = v
    if not v and boatBV then boatBV:Destroy(); boatBV = nil; boatRoot = nil end
end})
MoveTab:CreateSlider({Name = "Скорость лодки", Range = {50, 500}, Increment = 10, Suffix = " studs/s", CurrentValue = 150, Flag = "BoatSpeed", Callback = function(v) S.BoatSpeed = v end})
MoveTab:CreateToggle({Name = "God Mode", CurrentValue = false, Flag = "GodModeToggle", Callback = function(v)
    S.GodMode = v; local hum = getHumanoid(); if not hum then return end
    if v then hum.MaxHealth = math.huge; hum.Health = math.huge; hum.BreakJointsOnDeath = false; RapyScript:Notify({Title = "RapyScript", Content = "God ON", Duration = 2})
    else hum.MaxHealth = 100; hum.Health = 100; hum.BreakJointsOnDeath = true; RapyScript:Notify({Title = "RapyScript", Content = "God OFF", Duration = 2}) end
end})
MoveTab:CreateToggle({Name = "Water Godmode", CurrentValue = false, Flag = "WaterGodToggle", Callback = function(v)
    S.WaterGod = v
    if v then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Name:lower():find("water") then pcall(function() d.CanTouch = false; d.CanCollide = false end) end
        end
        RapyScript:Notify({Title = "RapyScript", Content = "Water God ON", Duration = 2})
    else RapyScript:Notify({Title = "RapyScript", Content = "Water God OFF", Duration = 3}) end
end})
track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.GodMode then local hum = getHumanoid(); if hum then hum.MaxHealth = math.huge; hum.Health = math.huge; hum.BreakJointsOnDeath = false end end
    if S.Speed then local hum = getHumanoid(); if hum then hum.WalkSpeed = S.WalkSpeed end end
    local hrp = getHRP(); if hrp then lastGoodCF = hrp.CFrame end
end))
track(UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHumanoid()
        if hum and hum.Health > 0 and hum.FloorMaterial == Enum.Material.Air then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
end))

-- ТЕЛЕПОРТЫ
local TpTab = Window:CreateTab("Телепорты", 4483362458)
local function tpToCFrameSafe(cf)
    local hrp = getHRP(); if not hrp then return false end
    pcall(function() hrp.CFrame = cf + Vector3.new(0, 25, 0) end)
    task.spawn(function()
        local char = LocalPlayer.Character; if not char then return end
        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        task.wait(2)
        if char and char.Parent then for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end)
    return true
end
local BASE_COORDS = {
    White  = CFrame.new(-50.727516174316406, -9.90196704864502, -398.6136474609375),
    Black  = CFrame.new(-345.1031188964844, -9.901970863342285, -69.4694595336914),
    Red    = CFrame.new(250.36668395996094, -9.901970863342285, -64.18555450439453),
    Green  = CFrame.new(-367.8974914550781, -9.901970863342285, 286.42095947265625),
    Blue   = CFrame.new(247.70448303222656, -9.901970863342285, 293.5831604003906),
    Yellow = CFrame.new(-343.8639221191406, -9.901970863342285, 640.753662109375),
    Pink   = CFrame.new(232.2929229736328, -9.901970863342285, 646.9586791992188),
}
for name, cf in pairs(BASE_COORDS) do
    TpTab:CreateButton({Name = name .. " база", Callback = function() if tpToCFrameSafe(cf) then RapyScript:Notify({Title = "RapyScript", Content = "ТП: " .. name, Duration = 2}) end end})
end
local function tpToPlace(name, placeId)
    task.spawn(function()
        local ok = pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        RapyScript:Notify({Title = "RapyScript", Content = ok and ("ТП: " .. name) or ("Не удалось: " .. name), Duration = 3})
    end)
end
TpTab:CreateButton({Name = "Spider (Test Place)", Callback = function() tpToPlace("The Test Place", 1930665568) end})
TpTab:CreateButton({Name = "Winter", Callback = function() tpToPlace("Winter Place", 1930866268) end})
TpTab:CreateButton({Name = "Inner Cloud", Callback = function() tpToPlace("Inner Cloud", 1930863474) end})

local function serverHop()
    task.spawn(function()
        local ok = pcall(function()
            local url = "https://games.roblox.com/v1/games/537413528/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true"
            local body
            if request then body = request({Url = url, Method = "GET"}).Body
            elseif http_request then body = http_request({Url = url, Method = "GET"}).Body
            else body = game:HttpGet(url) end
            local data = HttpService:JSONDecode(body); local servers = {}
            if data and data.data then
                for _, s in ipairs(data.data) do
                    if s.playing and s.maxPlayers and s.playing < s.maxPlayers and s.id ~= game.JobId then table.insert(servers, s.id) end
                end
            end
            if #servers > 0 then
                if getgenv().RapyAutoRun then
                    if queue_on_teleport then queue_on_teleport(AUTORUN_CODE)
                    elseif syn and syn.queue_on_teleport then syn.queue_on_teleport(AUTORUN_CODE) end
                end
                TeleportService:TeleportToPlaceInstance(537413528, servers[math.random(1, #servers)], LocalPlayer)
            else RapyScript:Notify({Title = "RapyScript", Content = "Свободных серверов нет", Duration = 3}) end
        end)
        if not ok then RapyScript:Notify({Title = "RapyScript", Content = "Ошибка Server Hop", Duration = 3}) end
    end)
end
TpTab:CreateButton({Name = "Server Hop (BABFT)", Callback = serverHop})
TpTab:CreateButton({Name = "Rejoin сейчас", Callback = function() pcall(function() TeleportService:Teleport(537413528, LocalPlayer) end) end})

TpTab:CreateButton({Name = "Spider: запустить фарм", Callback = function()
    task.spawn(function()
        if game.PlaceId ~= 1930665568 then TeleportService:Teleport(1930665568, LocalPlayer); return end
        local plr = LocalPlayer; local char = plr.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then RapyScript:Notify({Title = "RapyScript", Content = "Нет персонажа", Duration = 2}); return end
        local hrp = char.HumanoidRootPart
        local tween1 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(631, 26, -46)})
        local tween2 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(484, 68, 270)})
        task.wait(2); tween1:Play(); tween1.Completed:Wait(); task.wait(3)
        pcall(function() plr.Character.SpiderBaby.Head.PickUpScript.ThrowRE:FireServer() end)
        task.wait(3); tween2:Play(); tween2.Completed:Wait()
        while not UNLOADED do
            hrp.CFrame = CFrame.new(484, 68, 270); task.wait(3)
            for _, v in pairs(workspace:GetChildren()) do
                if v.Name == "Rock" then pcall(function() firetouchinterest(hrp, v, 0); task.wait(); firetouchinterest(hrp, v, 1) end) end
            end
            if workspace:FindFirstChild("Hook") then pcall(function() workspace.NukeToTheFaceRE:FireServer() end) end
            if plr.PlayerGui:FindFirstChild("ItemGained") and plr.PlayerGui.ItemGained.Frame.Visible then task.wait(3); TeleportService:Teleport(1930665568, plr); break end
        end
    end)
end})

local function findPartByNames(names)
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local nm = d.Name:lower()
            for _, key in ipairs(names) do if nm:find(key) then return d end end
        end
    end
end
local function tpByName(label, names)
    local part = findPartByNames(names)
    if part then tpToCFrameSafe(part.CFrame); RapyScript:Notify({Title = "RapyScript", Content = "ТП: " .. label, Duration = 2})
    else RapyScript:Notify({Title = "RapyScript", Content = "Не найдено: " .. label, Duration = 2}) end
end
TpTab:CreateButton({Name = "Golden Chest", Callback = function()
    local normal = workspace.BoatStages and workspace.BoatStages:FindFirstChild("NormalStages")
    local endStage = normal and normal:FindFirstChild("TheEnd")
    local chest = endStage and endStage:FindFirstChild("GoldenChest")
    local trigger = chest and chest:FindFirstChild("Trigger")
    if trigger then tpToCFrameSafe(trigger.CFrame); RapyScript:Notify({Title = "RapyScript", Content = "ТП к сундуку", Duration = 2}) end
end})
TpTab:CreateButton({Name = "Waterfall", Callback = function() tpByName("Waterfall", {"waterfall", "secret", "hidden"}) end})
TpTab:CreateButton({Name = "Crystal Cave", Callback = function() tpByName("Crystal Cave", {"crystal", "cave", "portal"}) end})

-- ИГРОКИ
local PlayersTab = Window:CreateTab("Игроки", 4483362458)
local function refreshPlayerList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(list, p.Name) end end
    return list
end
local playerDropdown
playerDropdown = PlayersTab:CreateDropdown({Name = "Выбрать игрока", Options = refreshPlayerList(), CurrentOption = {}, Flag = "SelectedPlayer", Callback = function(opt) selectedPlayer = Players:FindFirstChild(type(opt) == "table" and opt[1] or opt) end})
track(Players.PlayerAdded:Connect(function() task.wait(0.5) pcall(function() playerDropdown:Refresh(refreshPlayerList(), true) end) end))
track(Players.PlayerRemoving:Connect(function() task.wait(0.5) pcall(function() playerDropdown:Refresh(refreshPlayerList(), true) end) end))
PlayersTab:CreateButton({Name = "Телепорт к игроку", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then RapyScript:Notify({Title = "RapyScript", Content = "Игрок не выбран", Duration = 2}); return end
    local hrp = getHRP(); local targetHRP = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and targetHRP then pcall(function() hrp.CFrame = targetHRP.CFrame + Vector3.new(0, 5, 0) end); RapyScript:Notify({Title = "RapyScript", Content = "ТП к " .. selectedPlayer.Name, Duration = 2}) end
end})
PlayersTab:CreateToggle({Name = "Наблюдать", CurrentValue = false, Flag = "SpectateToggle", Callback = function(v)
    if spectateConn then spectateConn:Disconnect(); spectateConn = nil end
    if v and selectedPlayer then
        spectateConn = RunService.RenderStepped:Connect(function()
            local char = selectedPlayer and selectedPlayer.Character; local head = char and char:FindFirstChild("Head")
            if head then workspace.CurrentCamera.CFrame = CFrame.new(head.Position - head.CFrame.LookVector * 8 + Vector3.new(0, 3, 0), head.Position) end
        end)
        track(spectateConn)
    end
end})
PlayersTab:CreateButton({Name = "Остановить наблюдение", Callback = function() if spectateConn then spectateConn:Disconnect(); spectateConn = nil end RapyScript:Notify({Title = "RapyScript", Content = "Стоп", Duration = 2}) end})

-- ТРОЛЛЬ
local TrollTab = Window:CreateTab("Тролль", 4483362458)
local function flingPlayer(target)
    if not target or not target.Character then return false end
    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
    local hum = target.Character:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end
    pcall(function() hrp.Velocity = Vector3.new(500, 1000, 500); hum.PlatformStand = true end); return true
end
local function setFreeze(target, state)
    if not target or not target.Character then return end
    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
    local hum = target.Character:FindFirstChildOfClass("Humanoid")
    if hrp then pcall(function() hrp.Anchored = state; hrp.Velocity = Vector3.zero end) end
    if hum then pcall(function() hum.WalkSpeed = state and 0 or 16; hum.PlatformStand = state end) end
end
TrollTab:CreateButton({Name = "Откинуть выбранного", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then RapyScript:Notify({Title = "RapyScript", Content = "Выбери игрока", Duration = 2}); return end
    if flingPlayer(selectedPlayer) then RapyScript:Notify({Title = "RapyScript", Content = "Откинут: " .. selectedPlayer.Name, Duration = 2}) end
end})
TrollTab:CreateButton({Name = "Откинуть всех", Callback = function()
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and flingPlayer(p) then count = count + 1 end end
    RapyScript:Notify({Title = "RapyScript", Content = "Откинуто: " .. count, Duration = 2})
end})
TrollTab:CreateDivider()
UI.Gather = TrollTab:CreateToggle({Name = "Стянуть всех (Gather All)", CurrentValue = false, Flag = "GatherAll", Callback = function(v) S.GatherAll = v end})
TrollTab:CreateToggle({Name = "Заморозить выбранного", CurrentValue = false, Flag = "FreezeTarget", Callback = function(v) S.FreezeTarget = v; if selectedPlayer then setFreeze(selectedPlayer, v) end end})
UI.FreezeAll = TrollTab:CreateToggle({Name = "Заморозить всех", CurrentValue = false, Flag = "FreezeAll", Callback = function(v)
    S.FreezeAll = v
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then setFreeze(p, v) end end
end})
TrollTab:CreateButton({Name = "Разморозить всех", Callback = function()
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then setFreeze(p, false) end end
    S.FreezeAll = false; S.FreezeTarget = false
    if UI.FreezeAll then UI.FreezeAll:Set(false) end
    RapyScript:Notify({Title = "RapyScript", Content = "Все разморожены", Duration = 2})
end})

-- ВИЗУАЛ
local VisualTab = Window:CreateTab("Визуал", 4483362458)
VisualTab:CreateToggle({Name = "ESP вкл", CurrentValue = false, Flag = "ESPEnable", Callback = function(v) S.ESP = v end})
VisualTab:CreateToggle({Name = "Рамка", CurrentValue = true, Flag = "ESPBox", Callback = function(v) S.ESP_Box = v end})
VisualTab:CreateToggle({Name = "Имя", CurrentValue = true, Flag = "ESPName", Callback = function(v) S.ESP_Name = v end})
VisualTab:CreateToggle({Name = "Линия", CurrentValue = true, Flag = "ESPLine", Callback = function(v) S.ESP_Line = v end})
VisualTab:CreateToggle({Name = "HP", CurrentValue = true, Flag = "ESPHealth", Callback = function(v) S.ESP_HP = v end})
VisualTab:CreateToggle({Name = "Дистанция", CurrentValue = true, Flag = "ESPDistance", Callback = function(v) S.ESP_Dist = v end})
VisualTab:CreateDivider()
VisualTab:CreateToggle({Name = "Chest ESP (сундуки)", CurrentValue = false, Flag = "ChestESP", Callback = function(v) S.ChestESP = v end})
VisualTab:CreateToggle({Name = "Boat ESP (лодки)", CurrentValue = false, Flag = "BoatESP", Callback = function(v) S.BoatESP = v end})
VisualTab:CreateDivider()
VisualTab:CreateToggle({Name = "X-Ray (прозрачные стены)", CurrentValue = false, Flag = "XRayToggle", Callback = function(v)
    S.XRay = v
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and not (LocalPlayer.Character and d:IsDescendantOf(LocalPlayer.Character)) then
            pcall(function() d.LocalTransparencyModifier = v and 0.7 or 0 end)
        end
    end
end})
VisualTab:CreateToggle({Name = "Rainbow Chams (подсветка себя)", CurrentValue = false, Flag = "ChamsToggle", Callback = function(v) S.Chams = v end})
VisualTab:CreateToggle({Name = "FPS Booster", CurrentValue = false, Flag = "FPSBoostToggle", Callback = function(v)
    S.FPSBoost = v
    if v then
        pcall(function()
            Lighting.GlobalShadows = false
            for _, eff in ipairs(Lighting:GetChildren()) do
                if eff:IsA("PostEffect") and eff.Enabled then table.insert(fpsRestoreList, {eff, "Enabled", true}); eff.Enabled = false end
            end
            for _, d in ipairs(workspace:GetDescendants()) do
                if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")) and d.Enabled then
                    table.insert(fpsRestoreList, {d, "Enabled", true}); d.Enabled = false
                end
            end
        end)
    else
        for _, item in ipairs(fpsRestoreList) do pcall(function() item[1][item[2]] = item[3] end) end
        fpsRestoreList = {}
        pcall(function() Lighting.GlobalShadows = origGlobalShadows end)
    end
end})
VisualTab:CreateDivider()
UI.Time = VisualTab:CreateToggle({Name = "Включить время суток", CurrentValue = false, Flag = "TimeToggle", Callback = function(v) S.TimeEnabled = v; if v then Lighting.ClockTime = S.TimeValue end end})
UI.TimeSlider = VisualTab:CreateSlider({Name = "Час (0-24)", Range = {0, 24}, Increment = 0.5, Suffix = " ч", CurrentValue = 12, Flag = "TimeValue", Callback = function(v) S.TimeValue = v; if S.TimeEnabled then Lighting.ClockTime = v end end})
VisualTab:CreateToggle({Name = "Fullbright", CurrentValue = false, Flag = "Fullbright", Callback = function(v)
    S.Fullbright = v
    Lighting.Ambient = v and Color3.fromRGB(178,178,178) or Color3.fromRGB(0,0,0)
    Lighting.OutdoorAmbient = v and Color3.fromRGB(178,178,178) or Color3.fromRGB(128,128,128)
    Lighting.Brightness = v and 3 or 2
end})
VisualTab:CreateToggle({Name = "FOV вкл", CurrentValue = false, Flag = "FOVToggle", Callback = function(v) S.FOVEnabled = v end})
VisualTab:CreateSlider({Name = "FOV", Range = {70, 120}, Increment = 5, CurrentValue = 70, Flag = "FOV", Callback = function(v) S.FOV = v end})

-- ФЕЙКИ
local FakeTab = Window:CreateTab("Фейки", 4483362458)
local function showFakeKick(reason, duration)
    duration = duration or 5
    local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    local frame = Instance.new("Frame", gui); frame.Size = UDim2.new(1,0,1,0); frame.BackgroundColor3 = Color3.new(0,0,0); frame.BackgroundTransparency = 0.15
    local label = Instance.new("TextLabel", frame); label.Size = UDim2.new(0.7,0,0.3,0); label.Position = UDim2.new(0.15,0,0.35,0); label.BackgroundTransparency = 1
    label.Text = "Вы были исключены.\n" .. (reason or "Kicked by server."); label.TextColor3 = Color3.new(1,1,1); label.TextScaled = true; label.Font = Enum.Font.SourceSansBold
    task.delay(duration, function() pcall(function() gui:Destroy() end) end)
end
local function showFakeBan(reason, duration)
    duration = duration or 5
    local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    local frame = Instance.new("Frame", gui); frame.Size = UDim2.new(1,0,1,0); frame.BackgroundColor3 = Color3.new(0,0,0); frame.BackgroundTransparency = 0.1
    local label = Instance.new("TextLabel", frame); label.Size = UDim2.new(0.8,0,0.4,0); label.Position = UDim2.new(0.1,0,0.3,0); label.BackgroundTransparency = 1
    label.Text = "🚫 ВЫ ЗАБАНЕНЫ 🚫\n" .. (reason or "Permanent ban."); label.TextColor3 = Color3.fromRGB(255,40,40); label.TextScaled = true; label.Font = Enum.Font.SourceSansBold
    task.delay(duration, function() pcall(function() gui:Destroy() end) end)
end
FakeTab:CreateButton({Name = "Фейк-кик (5 сек)", Callback = function() showFakeKick("Kicked by server.", 5) end})
FakeTab:CreateButton({Name = "Фейк-бан (5 сек)", Callback = function() showFakeBan("Permanent ban.", 5) end})

-- ГОЛДА
local GoldTab = Window:CreateTab("Голда", 4483362458)
local function fakeSetGold(amount)
    local data = LocalPlayer:FindFirstChild("data"); local goldVal = data and data:FindFirstChild("gold")
    if goldVal and (goldVal:IsA("IntValue") or goldVal:IsA("NumberValue")) then
        pcall(function() goldVal.Value = amount end); S.Gold = amount
        RapyScript:Notify({Title = "RapyScript", Content = "Локально: " .. amount .. " G", Duration = 3}); return true
    end
    RapyScript:Notify({Title = "RapyScript", Content = "Путь data>gold не найден", Duration = 3}); return false
end
GoldTab:CreateInput({Name = "Установить фейк-голду", PlaceholderText = "999999", RemoveTextAfterFocusLost = false, Callback = function(t) local n = tonumber(t); if n then fakeSetGold(math.floor(n)) end end})
GoldTab:CreateButton({Name = "Фейк +100000 G", Callback = function()
    local data = LocalPlayer:FindFirstChild("data"); local goldVal = data and data:FindFirstChild("gold")
    fakeSetGold((goldVal and goldVal.Value or 0) + 100000)
end})
GoldTab:CreateLabel("⚠️ Только локальный визуал.")

-- КВЕСТЫ
local QuestTab = Window:CreateTab("Квесты", 4483362458)
local QUEST_LIST = {"Cloud","Dragon","Find Me","Soccer","The Box","Thin Ice","Target","Ramp"}
local function fireQuestAction(action, questName)
    local qs = ReplicatedStorage:FindFirstChild("QuestStuff")
    if not qs then RapyScript:Notify({Title = "RapyScript", Content = "QuestStuff не найден", Duration = 3}); return false end
    pcall(function() if qs:IsA("RemoteEvent") then qs:FireServer(action, questName) elseif qs:IsA("RemoteFunction") then qs:InvokeServer(action, questName) end end)
    return true
end
local function startQuest(qn) local ok = fireQuestAction("Take", qn); if ok then RapyScript:Notify({Title = "RapyScript", Content = "Квест: " .. qn, Duration = 2}) end; task.wait(0.5); return ok end
local function finishQuest() fireQuestAction("Close", ""); RapyScript:Notify({Title = "RapyScript", Content = "Квест сдан", Duration = 2}) end
local function executeQuest(qn)
    local h = getHRP(); if not h then return false end
    local function tpTo(p, o) if p and p:IsA("BasePart") then h.CFrame = p.CFrame + (o or Vector3.new(0,5,0)); return true end return false end
    local function fN(ns) for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then local nm = d.Name:lower(); for _, k in ipairs(ns) do if nm:find(k) then return d end end end end end
    if qn == "Cloud" or qn == "The Box" or qn == "Thin Ice" then
        local ep = workspace:FindFirstChild("End")
        if qn == "Cloud" or qn == "The Box" then local o = fN(qn == "Cloud" and {"cloud","quest"} or {"box","mystery"}); if o and ep then o.CFrame = ep.CFrame + Vector3.new(0,5,0); return true end
        else if ep then return tpTo(ep) end end
    elseif qn == "Find Me" or qn == "Target" then return tpTo(fN(qn == "Find Me" and {"find","hidden"} or {"target","bullseye"}))
    elseif qn == "Soccer" then local b = fN({"soccer","ball"}); local g = workspace:FindFirstChild("Goal"); if b and g then b.CFrame = g.CFrame; return true end
    elseif qn == "Ramp" then local r = fN({"ramp"}); if r then h.CFrame = r.CFrame + Vector3.new(0,10,0); task.wait(0.5); return true end
    elseif qn == "Dragon" then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") and d.Name:lower():find("dragon") then
                local dr = d:FindFirstChild("HumanoidRootPart")
                if dr and dr:IsA("BasePart") then h.CFrame = dr.CFrame + Vector3.new(0,5,0); local tl = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool"); if tl then pcall(function() tl:Activate() end) end; return true end
            end
        end
    end
    return false
end
QuestTab:CreateDropdown({Name = "Выбрать квест", Options = QUEST_LIST, CurrentOption = {}, Flag = "SelectedQuest", Callback = function(o) selectedQuest = type(o) == "table" and o[1] or o end})
QuestTab:CreateButton({Name = "Запустить выбранный", Callback = function()
    if not selectedQuest then RapyScript:Notify({Title = "RapyScript", Content = "Выбери квест", Duration = 2}); return end
    if questRunning then RapyScript:Notify({Title = "RapyScript", Content = "Уже идёт", Duration = 2}); return end
    questRunning = true
    task.spawn(function() if startQuest(selectedQuest) then task.wait(1.5); if executeQuest(selectedQuest) then task.wait(1); finishQuest() end end; questRunning = false end)
end})
QuestTab:CreateButton({Name = "Выполнить все", Callback = function()
    if questRunning then RapyScript:Notify({Title = "RapyScript", Content = "Уже идёт", Duration = 2}); return end
    questRunning = true
    task.spawn(function()
        for _, q in ipairs(QUEST_LIST) do RapyScript:Notify({Title = "RapyScript", Content = "Запуск: " .. q, Duration = 2}); if startQuest(q) then task.wait(1.5); if executeQuest(q) then task.wait(1); finishQuest() end end; task.wait(1) end
        questRunning = false; RapyScript:Notify({Title = "RapyScript", Content = "Готово", Duration = 3})
    end)
end})
QuestTab:CreateButton({Name = "Сдать", Callback = function() finishQuest() end})

-- НАСТРОЙКИ + КОНФИГИ
local SetTab = Window:CreateTab("Настройки", 4483362458)
SetTab:CreateToggle({Name = "Anti-Void", CurrentValue = true, Flag = "AntiVoid", Callback = function(v) S.AntiVoid = v end})
SetTab:CreateToggle({Name = "Автозапуск (после телепорта)", CurrentValue = getgenv().RapyAutoRun, Flag = "AutoRun", Callback = function(v) setAutoRun(v) end})
SetTab:CreateToggle({Name = "Auto-Rejoin (при дисконнекте)", CurrentValue = false, Flag = "AutoRejoinToggle", Callback = function(v) S.AutoRejoin = v end})
SetTab:CreateButton({Name = "Rejoin сейчас", Callback = function() pcall(function() TeleportService:Teleport(537413528, LocalPlayer) end) end})
SetTab:CreateButton({Name = "Показать/Скрыть магазин", Callback = function() if shopGui then shopGui.Enabled = not shopGui.Enabled end end})

SetTab:CreateDivider()
SetTab:CreateSection("Конфиги")
local CONFIG_FOLDER = "RapyScript_BABFT"
local CONFIG_FILE = CONFIG_FOLDER .. "/configs.json"
local configInput, configList
local Configs = {}

local function loadConfigsFromFile()
    Configs = {}
    pcall(function()
        if isfile and isfile(CONFIG_FILE) then
            local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
            if type(data) == "table" then Configs = data end
        end
    end)
end
local function saveConfigsToFile()
    local ok = pcall(function()
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(CONFIG_FILE, HttpService:JSONEncode(Configs))
    end)
    if not ok then RapyScript:Notify({Title = "RapyScript", Content = "Ошибка записи (нет writefile/isfolder)", Duration = 3}) end
end
local function getConfigNames()
    local list = {}
    for k in pairs(Configs) do table.insert(list, k) end
    table.sort(list)
    return list
end
local function applyConfig(data)
    for k, v in pairs(data) do
        if S[k] ~= nil then
            S[k] = v
            if UI[k] and UI[k].Set then pcall(function() UI[k]:Set(v) end) end
        end
    end
    pcall(function()
        Lighting.Ambient = S.Fullbright and Color3.fromRGB(178,178,178) or Color3.fromRGB(0,0,0)
        Lighting.OutdoorAmbient = S.Fullbright and Color3.fromRGB(178,178,178) or Color3.fromRGB(128,128,128)
        Lighting.Brightness = S.Fullbright and 3 or 2
        if S.FOVEnabled then workspace.CurrentCamera.FieldOfView = S.FOV end
        if S.TimeEnabled then Lighting.ClockTime = S.TimeValue end
        local hum = getHumanoid()
        if hum then
            if S.GodMode then hum.MaxHealth = math.huge; hum.Health = math.huge; hum.BreakJointsOnDeath = false end
            hum.WalkSpeed = S.Speed and S.WalkSpeed or 16
        end
    end)
end
local function saveConfig(name)
    if not name or #name == 0 then return end
    Configs[name] = {}
    for k, v in pairs(S) do Configs[name][k] = v end
    saveConfigsToFile()
    pcall(function() configList:Refresh(getConfigNames(), true) end)
    RapyScript:Notify({Title = "RapyScript", Content = "Сохранено: " .. name, Duration = 2})
end
local function loadConfig(name)
    if not name or #name == 0 then return end
    local data = Configs[name]
    if not data then RapyScript:Notify({Title = "RapyScript", Content = "Не найден: " .. name, Duration = 2}); return end
    applyConfig(data)
    RapyScript:Notify({Title = "RapyScript", Content = "Загружен: " .. name, Duration = 2})
end

loadConfigsFromFile()
configInput = SetTab:CreateInput({Name = "Имя конфига", PlaceholderText = "myconfig", RemoveTextAfterFocusLost = false})
configList = SetTab:CreateDropdown({Name = "Список конфигов", Options = getConfigNames(), CurrentOption = {}, Flag = "ConfigList"})
SetTab:CreateButton({Name = "Создать/Сохранить", Callback = function() saveConfig(configInput and configInput.Text or "") end})
SetTab:CreateButton({Name = "Загрузить выбранный", Callback = function()
    local opt = configList and configList.CurrentOption
    loadConfig(type(opt) == "table" and opt[1] or opt)
end})
SetTab:CreateButton({Name = "Удалить выбранный", Callback = function()
    local opt = configList and configList.CurrentOption
    local name = type(opt) == "table" and opt[1] or opt
    if name and Configs[name] then
        Configs[name] = nil; saveConfigsToFile()
        pcall(function() configList:Refresh(getConfigNames(), true) end)
        RapyScript:Notify({Title = "RapyScript", Content = "Удалён: " .. name, Duration = 2})
    end
end})
SetTab:CreateButton({Name = "Обновить список", Callback = function() loadConfigsFromFile(); configList:Refresh(getConfigNames(), true) end})

SetTab:CreateDivider()
SetTab:CreateSection("Unload")
SetTab:CreateButton({Name = "Выгрузить скрипт (Unload)", Callback = unloadScript})

-- КЕЙБИНДЫ
local KeyTab = Window:CreateTab("Кейбинды", 4483362458)
KeyTab:CreateLabel("Нажми на кнопку бинда, чтобы изменить клавишу.")
KeyTab:CreateKeybind({Name = "Автофарм вкл/выкл", CurrentValue = "F", Callback = function(state) if state and not UNLOADED then if UI.Farm then UI.Farm:Set(not S.Farm) else S.Farm = not S.Farm end end end})
KeyTab:CreateKeybind({Name = "Fly V4 GUI", CurrentValue = "G", Callback = function(state) if state and not UNLOADED then pcall(function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fly-V4-modern-244457"))() end) end end})
KeyTab:CreateKeybind({Name = "Server Hop", CurrentValue = "H", Callback = function(state) if state and not UNLOADED then serverHop() end end})
KeyTab:CreateKeybind({Name = "ESP вкл/выкл", CurrentValue = "E", Callback = function(state) if state and not UNLOADED then S.ESP = not S.ESP end end})
KeyTab:CreateKeybind({Name = "Gather All", CurrentValue = "B", Callback = function(state) if state and not UNLOADED then if UI.Gather then UI.Gather:Set(not S.GatherAll) else S.GatherAll = not S.GatherAll end end end})
KeyTab:CreateKeybind({Name = "Freeze All", CurrentValue = "Z", Callback = function(state) if state and not UNLOADED then if UI.FreezeAll then UI.FreezeAll:Set(not S.FreezeAll) else S.FreezeAll = not S.FreezeAll end end end})
KeyTab:CreateKeybind({Name = "AutoChest вкл/выкл", CurrentValue = "X", Callback = function(state) if state and not UNLOADED then if UI.AutoChest then UI.AutoChest:Set(not S.AutoChest) else S.AutoChest = not S.AutoChest end end end})
KeyTab:CreateKeybind({Name = "Unload Script", CurrentValue = "End", Callback = function(state) if state and not UNLOADED then unloadScript() end end})

-- КРЕДИТЫ
local CreditTab = Window:CreateTab("Кредиты", 4483362458)
CreditTab:CreateLabel("RapyScript v" .. SCRIPT_VERSION)
CreditTab:CreateLabel("Telegram канал: @mctirs_fnaf")
CreditTab:CreateButton({Name = "Скопировать ссылку на ТГК", Callback = function()
    if setclipboard then pcall(function() setclipboard("https://t.me/mctirs_fnaf") end) end
    RapyScript:Notify({Title = "RapyScript", Content = "Ссылка: https://t.me/mctirs_fnaf", Duration = 3})
end})

-- ESP + DRAWING
local function getTeamColor(p) return p.Team and p.Team.TeamColor and p.Team.TeamColor.Color or Color3.new(1,1,1) end
local function createESP(p)
    if p == LocalPlayer then return end
    local d = { Box = Drawing.new("Square"), BoxOutline = Drawing.new("Square"), HealthBg = Drawing.new("Square"), Health = Drawing.new("Square"), Line = Drawing.new("Line"), Name = Drawing.new("Text"), Distance = Drawing.new("Text") }
    d.Box.Thickness = 1; d.Box.Filled = false
    d.BoxOutline.Thickness = 3; d.BoxOutline.Filled = false; d.BoxOutline.Color = Color3.new(0,0,0)
    d.HealthBg.Filled = true; d.HealthBg.Color = Color3.new(0,0,0)
    d.Health.Filled = true; d.Line.Thickness = 1.5
    d.Name.Size = 16; d.Name.Center = true; d.Name.Outline = true; d.Name.OutlineColor = Color3.new(0,0,0)
    d.Distance.Size = 14; d.Distance.Center = true; d.Distance.Outline = true; d.Distance.OutlineColor = Color3.new(0,0,0)
    espObjects[p] = d
end
local function removeESP(p) if espObjects[p] then for _, o in pairs(espObjects[p]) do o:Remove() end espObjects[p] = nil end end
for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
track(Players.PlayerAdded:Connect(createESP))
track(Players.PlayerRemoving:Connect(removeESP))
local function getChestDraw(part)
    local d = chestDrawings[part]
    if not d then
        d = { Box=Drawing.new("Square"), Text=Drawing.new("Text") }
        d.Box.Thickness=1; d.Box.Filled=false; d.Box.Color=Color3.fromRGB(255,215,0)
        d.Text.Size=14; d.Text.Center=true; d.Text.Outline=true; d.Text.Color=Color3.fromRGB(255,230,100)
        chestDrawings[part] = d
    end
    return d
end
local function getBoatDraw(part)
    local d = boatDrawings[part]
    if not d then
        d = { Text=Drawing.new("Text") }
        d.Text.Size=14; d.Text.Center=true; d.Text.Outline=true; d.Text.Color=Color3.fromRGB(80,200,255)
        boatDrawings[part] = d
    end
    return d
end

-- ОСНОВНОЙ ЦИКЛ (исправлены Speed и BoatBoost)
track(RunService.RenderStepped:Connect(function()
    if UNLOADED then return end

    -- WalkSpeed fix (каждый кадр)
    if S.Speed and LocalPlayer.Character then
        local hum = getHumanoid()
        if hum and not hum.PlatformStand then hum.WalkSpeed = S.WalkSpeed end
    end

    -- BoatBoost fix (каждый кадр, на AssemblyRootPart)
    if S.BoatBoost then
        local hum = getHumanoid()
        local seat = hum and hum.SeatPart
        local root = seat and (seat.AssemblyRootPart or seat)
        if root and root:IsA("BasePart") then
            if boatRoot ~= root or not boatBV or boatBV.Parent ~= root then
                if boatBV then boatBV:Destroy() end
                boatRoot = root
                boatBV = Instance.new("BodyVelocity")
                boatBV.Name = "RapyBoatBV"
                boatBV.MaxForce = Vector3.new(1e6, 0, 1e6)
                boatBV.Parent = root
            end
            local cam = workspace.CurrentCamera
            local dir = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if dir.Magnitude > 0.01 then
                boatBV.Velocity = Vector3.new(dir.Unit.X * S.BoatSpeed, 0, dir.Unit.Z * S.BoatSpeed)
            end
        elseif boatBV then
            boatBV:Destroy(); boatBV = nil; boatRoot = nil
        end
    elseif boatBV then
        boatBV:Destroy(); boatBV = nil; boatRoot = nil
    end

    if S.AntiFling and LocalPlayer.Character then
        local hrp = getHRP(); local hum = getHumanoid()
        if hrp and hum then
            local hasFly = hrp:FindFirstChildOfClass("BodyVelocity") or hrp:FindFirstChildOfClass("BodyGyro")
            if not hasFly then
                local st = hum:GetState()
                if hrp.Velocity.Magnitude > 250 or hum.PlatformStand or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
                    if lastGoodCF then pcall(function() hrp.CFrame = lastGoodCF end) end
                    hrp.Velocity = Vector3.zero; hrp.RotVelocity = Vector3.zero
                    pcall(function() hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                else
                    if not lastGoodCF or (hrp.Position - lastGoodCF.Position).Magnitude > 1 then lastGoodCF = hrp.CFrame end
                end
            end
        end
    end

    if S.NoClip and LocalPlayer.Character then for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
    if S.AntiVoid and LocalPlayer.Character then local hrp = getHRP(); if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z) end end
    if S.FOVEnabled then workspace.CurrentCamera.FieldOfView = S.FOV end
    if S.TimeEnabled then Lighting.ClockTime = S.TimeValue end

    if S.WalkWater then
        if not walkWaterPart then
            walkWaterPart = Instance.new("Part"); walkWaterPart.Name = "RapyWalkWater"
            walkWaterPart.Size = Vector3.new(7,1,7); walkWaterPart.Anchored = true; walkWaterPart.CanCollide = true; walkWaterPart.Transparency = 1; walkWaterPart.Parent = workspace
        end
        local hrp = getHRP()
        if hrp then walkWaterPart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.1, hrp.Position.Z) end
    elseif walkWaterPart then walkWaterPart:Destroy(); walkWaterPart = nil end

    if S.Chams and LocalPlayer.Character then
        if not chamHighlight or chamHighlight.Parent ~= LocalPlayer.Character then
            if chamHighlight then chamHighlight:Destroy() end
            chamHighlight = Instance.new("Highlight"); chamHighlight.Name = "RapyChams"; chamHighlight.Adornee = LocalPlayer.Character; chamHighlight.Parent = LocalPlayer.Character
        end
        local hue = (tick() % 5) / 5
        chamHighlight.FillColor = Color3.fromHSV(hue, 1, 1)
        chamHighlight.OutlineColor = Color3.fromHSV((hue + 0.5) % 1, 1, 1)
    elseif chamHighlight then chamHighlight:Destroy(); chamHighlight = nil end

    if S.GatherAll then
        local hrp = getHRP()
        if hrp then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local phrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if phrp then pcall(function() phrp.CFrame = hrp.CFrame + Vector3.new(math.random(-3,3), 3, math.random(-3,3)) end) end
                end
            end
        end
    end
    if S.FreezeTarget and selectedPlayer then setFreeze(selectedPlayer, true) end

    if S.ESP then
        for p, d in pairs(espObjects) do
            local char = p.Character
            local head = char and char:FindFirstChild("Head")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if head and hrp and hum and hum.Health > 0 then
                local headPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                local legsPos = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
                local bh = math.abs(headPos.Y - legsPos.Y); local bw = bh / 1.5
                local color = getTeamColor(p)
                local dist = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
                if onScreen and dist < 5000 then
                    d.Box.Visible = S.ESP_Box; d.BoxOutline.Visible = S.ESP_Box
                    if S.ESP_Box then
                        d.Box.Size = Vector2.new(bw, bh); d.Box.Position = Vector2.new(headPos.X - bw/2, headPos.Y - bh/2); d.Box.Color = color
                        d.BoxOutline.Size = Vector2.new(bw + 2, bh + 2); d.BoxOutline.Position = Vector2.new(headPos.X - bw/2 - 1, headPos.Y - bh/2 - 1)
                    end
                    d.HealthBg.Visible = S.ESP_HP; d.Health.Visible = S.ESP_HP
                    if S.ESP_HP then
                        local hp = hum.Health / hum.MaxHealth; local bx = headPos.X - bw/2 - 7; local by = headPos.Y - bh/2
                        d.HealthBg.Size = Vector2.new(4, bh); d.HealthBg.Position = Vector2.new(bx, by)
                        d.Health.Size = Vector2.new(4, bh * hp); d.Health.Position = Vector2.new(bx, by + bh * (1 - hp))
                        d.Health.Color = Color3.new(math.min(1, 2*(1-hp)), math.min(1, 2*hp), 0)
                    end
                    d.Line.Visible = S.ESP_Line
                    if S.ESP_Line then
                        d.Line.From = Vector2.new(workspace.CurrentCamera.ViewportSize.X/2, workspace.CurrentCamera.ViewportSize.Y)
                        d.Line.To = Vector2.new(headPos.X, headPos.Y); d.Line.Color = color
                    end
                    d.Name.Visible = S.ESP_Name
                    if S.ESP_Name then d.Name.Text = p.DisplayName or p.Name; d.Name.Position = Vector2.new(headPos.X, headPos.Y - bh/2 - 20); d.Name.Color = color end
                    d.Distance.Visible = S.ESP_Dist
                    if S.ESP_Dist then d.Distance.Text = string.format("%d studs", dist); d.Distance.Position = Vector2.new(headPos.X, headPos.Y + bh/2 + 2); d.Distance.Color = Color3.fromRGB(200,200,200) end
                else
                    d.Box.Visible = false; d.BoxOutline.Visible = false; d.HealthBg.Visible = false; d.Health.Visible = false; d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false
                end
            else
                d.Box.Visible = false; d.BoxOutline.Visible = false; d.HealthBg.Visible = false; d.Health.Visible = false; d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false
            end
        end
    else
        for _, d in pairs(espObjects) do d.Box.Visible = false; d.BoxOutline.Visible = false; d.HealthBg.Visible = false; d.Health.Visible = false; d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false end
    end

    if S.ChestESP then
        local cam = workspace.CurrentCamera; local seen = {}
        for _, part in ipairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") then
                local nm = part.Name:lower()
                if nm:find("chest") or nm:find("goldenchest") or nm == "trigger" or nm:find("reward") or nm:find("crate") or nm:find("treasure") then
                    if not (LocalPlayer.Character and part:IsDescendantOf(LocalPlayer.Character)) then
                        local pos, onScreen = cam:WorldToViewportPoint(part.Position)
                        local dist = (cam.CFrame.Position - part.Position).Magnitude
                        if onScreen and dist < 1500 then
                            seen[part] = true; local d = getChestDraw(part)
                            local size = part.Size
                            local top = cam:WorldToViewportPoint(part.Position + Vector3.new(0, size.Y/2 + 1, 0))
                            local bot = cam:WorldToViewportPoint(part.Position - Vector3.new(0, size.Y/2, 0))
                            local bh = math.abs(top.Y - bot.Y); local bw = math.max(bh / 1.5, 30)
                            d.Box.Visible = true; d.Box.Size = Vector2.new(bw, bh); d.Box.Position = Vector2.new(pos.X - bw/2, pos.Y - bh/2)
                            d.Text.Visible = true; d.Text.Text = part.Name .. string.format(" [%dm]", math.floor(dist)); d.Text.Position = Vector2.new(pos.X, top.Y - 16)
                        end
                    end
                end
            end
        end
        for part, d in pairs(chestDrawings) do
            if not seen[part] then
                d.Box.Visible = false; d.Text.Visible = false
                if not part.Parent then for _, o in pairs(d) do o:Remove() end; chestDrawings[part] = nil end
            end
        end
    else
        for _, d in pairs(chestDrawings) do d.Box.Visible = false; d.Text.Visible = false end
    end

    if S.BoatESP then
        local cam = workspace.CurrentCamera; local seen = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid"); local seat = hum and hum.SeatPart
                if seat then
                    local root = seat.AssemblyRootPart or seat
                    if root and root:IsA("BasePart") then
                        seen[root] = true
                        local pos, onScreen = cam:WorldToViewportPoint(root.Position)
                        local dist = (cam.CFrame.Position - root.Position).Magnitude
                        local d = getBoatDraw(root)
                        if onScreen and dist < 2000 then
                            d.Text.Visible = true; d.Text.Text = (p.DisplayName or p.Name) .. " [Boat " .. math.floor(dist) .. "m]"
                            d.Text.Position = Vector2.new(pos.X, pos.Y - 20)
                            d.Text.Color = p == LocalPlayer and Color3.fromRGB(100,255,100) or Color3.fromRGB(80,200,255)
                        else d.Text.Visible = false end
                    end
                end
            end
        end
        for part, d in pairs(boatDrawings) do
            if not seen[part] then
                d.Text.Visible = false
                if not part.Parent then d.Text:Remove(); boatDrawings[part] = nil end
            end
        end
    else
        for _, d in pairs(boatDrawings) do d.Text.Visible = false end
    end
end))

-- ФОНОВЫЕ ЦИКЛЫ
task.spawn(function()
    while not UNLOADED do
        task.wait(0.8)
        if S.AutoChest then
            local hrp = getHRP()
            if hrp then
                pcall(function()
                    for _, d in ipairs(workspace:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and d.Enabled then
                            local pn = (d.Parent and d.Parent.Name or ""):lower()
                            if pn:find("chest") or pn:find("reward") or pn:find("crate") then
                                if not chestCooldowns[d] or tick() - chestCooldowns[d] > 2 then fireproximityprompt(d); chestCooldowns[d] = tick() end
                            end
                        elseif d:IsA("BasePart") and d.Name == "Trigger" then
                            local pn = (d.Parent and d.Parent.Name or ""):lower()
                            if pn:find("chest") or pn:find("reward") then
                                if not chestCooldowns[d] or tick() - chestCooldowns[d] > 2 then
                                    pcall(function() firetouchinterest(hrp, d, 0); task.wait(0.05); firetouchinterest(hrp, d, 1) end)
                                    chestCooldowns[d] = tick()
                                end
                            end
                        end
                    end
                end)
            end
        end
        if S.AutoBuy then
            pcall(function()
                local filter = S.AutoBuyItem and S.AutoBuyItem:lower() or ""
                for _, c in ipairs({ LocalPlayer:FindFirstChild("PlayerGui"), CoreGui }) do
                    if c then
                        for _, obj in ipairs(c:GetDescendants()) do
                            if obj:IsA("TextButton") and obj.Visible and obj.Active ~= false then
                                local txt = tostring(obj.Text):lower()
                                local match = filter ~= "" and txt:find(filter) or (txt:find("buy") or txt:find("купить"))
                                if match then
                                    local triggered = false
                                    if getconnections then
                                        local okc, conns = pcall(getconnections, obj.MouseButton1Click)
                                        if okc and conns and #conns > 0 then
                                            for _, con in pairs(conns) do
                                                if con.Function then task.spawn(con.Function); triggered = true
                                                elseif con.callback then task.spawn(con.callback); triggered = true end
                                            end
                                        end
                                    end
                                    if not triggered then
                                        if firesignal then pcall(firesignal, obj.MouseButton1Click) else pcall(function() obj.MouseButton1Click:Fire() end) end
                                    end
                                    task.wait(0.3)
                                end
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
        if S.AutoRejoin then
            pcall(function()
                if LocalPlayer.Parent == nil or not game:IsLoaded() then task.wait(3); TeleportService:Teleport(537413528, LocalPlayer) end
            end)
        end
        if shopGui and shopGui.Enabled and buyDropdown and #scanShopButtons() > 0 then
            pcall(function() buyDropdown:Refresh(scanShopButtons(), true) end)
        end
    end
end)

-- ФОН ЗАГРУЗКА МАГАЗИНА
task.spawn(function()
    task.wait(0.5)
    if UNLOADED then return end
    pcall(function() loadstring(game:HttpGet('https://guardscripts.com/loader/script?id=g_09dafbcd', true))() end)
    local waited = 0
    while waited < 20 and not shopGui and not UNLOADED do task.wait(0.5); waited = waited + 0.5; shopGui = findShopGui() end
    if not shopGui then pcall(function() statusLabel:Set("Статус: не загрузилось") end); return end
    shopGui.Enabled = false
    for _, d in ipairs(shopGui:GetDescendants()) do
        if d:IsA("TextBox") then shopTextBox = d
        elseif d:IsA("TextButton") then
            local txt = tostring(d.Text):lower()
            if txt:find("buy") or txt:find("pine") then shopBuyBtn = d; pcall(function() d.Visible = false; d.Transparency = 1; d.Active = false end) end
        end
    end
    if buyDropdown then
        local list = scanShopButtons()
        if #list > 0 then pcall(function() buyDropdown:Refresh(list, true) end) end
    end
    pcall(function() statusLabel:Set("Статус: готово") end)
end)

RapyScript:Notify({
    Title = "RapyScript",
    Content = "Обновление " .. SCRIPT_VERSION .. " - загружен.",
    Duration = 5,
})
