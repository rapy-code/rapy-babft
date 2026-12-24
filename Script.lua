-- ============================================================
-- RapyScript | BABFT FULL
-- Вкладки: Фарм | Магазин | Движение | Телепорты | Игроки | Визуал | Фейки | Голда | Постройки | Квесты | Настройки
-- ============================================================

local RapyScript = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local TREE_PRICE = 80
local G = "G"

local S = {
    Fly = false, FlySpeed = 50,
    Speed = false, WalkSpeed = 16,
    NoClip = false,
    GodMode = false,
    WaterGod = false,
    ESP = false, ESP_Box = true, ESP_Name = true, ESP_Line = true,
    ESP_HP = true, ESP_Dist = true,
    Fullbright = false, FOV = 70, FOVEnabled = false,
    AntiVoid = true,
    TreeQty = 1,
    Gold = 0,
    Farm = false,
    FarmRuns = 0,
    FarmStageDelay = 0.25,
    FarmChestDelay = 1.0,
    FarmAutoRespawn = true,
    FarmWaitAfterDeath = 2.0,
    InfJump = false,
}

local espObjects = {}
local shopGui, shopTextBox, shopBuyBtn = nil, nil, nil
local farmThread = nil
local farmReturnCF = nil
local farmWasRunning = false
local flyBV, flyConn = nil, nil
local infJumpConn = nil
local spectateConn = nil
local selectedPlayer = nil
local selectedQuest = nil
local questRunning = false

-- === ANTI-KICK (клиентский) ===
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

local function getHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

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

local function findShopGui()
    local containers = { LocalPlayer:FindFirstChild("PlayerGui") }
    pcall(function() table.insert(containers, game:GetService("CoreGui")) end)
    for _, container in ipairs(containers) do
        if container then
            for _, guiObj in ipairs(container:GetChildren()) do
                if guiObj:IsA("ScreenGui") and guiObj.Name ~= "Rayfield" then
                    local found = false
                    for _, desc in ipairs(guiObj:GetDescendants()) do
                        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                            local t = tostring(desc.Text)
                            if t:find("PineTree") or t:find("Buy Pine") then found = true break end
                        end
                    end
                    if found then return guiObj end
                end
            end
        end
    end
end

local Window = RapyScript:CreateWindow({
    Name = "RapyScript",
    LoadingTitle = "RapyScript",
    LoadingSubtitle = "BABFT FULL",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "RapyScript_BABFT",
        FileName = "BABFT_Config",
    },
    KeySystem = false,
})

-- === ЧИСТКА "button" ===
task.spawn(function()
    local CoreGui = game:GetService("CoreGui")
    for _ = 1, 30 do
        task.wait(0.5)
        pcall(function()
            local containers = { CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }
            for _, c in ipairs(containers) do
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

-- === ГОЛДА ===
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
                    if nl:find("gold") or nl:find("wood") or nl:find("coin") or nl:find("money") then
                        found = math.floor(v.Value); return
                    end
                end
            end
        end
    end)
    return found or S.Gold
end

local function refreshGold()
    local g = readGold()
    if g then S.Gold = g end
end

-- ============================================================
-- ВКЛАДКА 1: ФАРМ
-- ============================================================
local FarmTab = Window:CreateTab("Фарм", 4483362458)
FarmTab:CreateSection("Автофарм")
local farmStatus = FarmTab:CreateLabel("Статус: выключен")
local farmStats  = FarmTab:CreateLabel("Забегов: 0")

FarmTab:CreateToggle({
    Name = "Автофарм", CurrentValue = false, Flag = "FarmToggle",
    Callback = function(v)
        S.Farm = v
        if v then
            farmReturnCF = nil
            local h = getHRP()
            if h then farmReturnCF = h.CFrame end
            farmWasRunning = true
            S.FarmRuns = 0
            farmStats:Set("Забегов: 0")
            farmStatus:Set("Статус: работает...")
            if farmThread then task.cancel(farmThread) end
            farmThread = task.spawn(function()
                while S.Farm do
                    pcall(function()
                        local char = LocalPlayer.Character
                        if not char or not char:FindFirstChild("HumanoidRootPart") then
                            LocalPlayer.CharacterAdded:Wait(); task.wait(0.3)
                            char = LocalPlayer.Character
                        end
                        if not char then return end
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        local humanoid = char:FindFirstChildOfClass("Humanoid")
                        if not hrp or not humanoid then task.wait(0.3) return end
                        if humanoid.Health <= 0 then
                            humanoid.Died:Wait(); task.wait(S.FarmWaitAfterDeath); return
                        end
                        for _, p in ipairs(char:GetDescendants()) do
                            if p:IsA("BasePart") then p.CanCollide = false end
                        end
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
                                    tween:Play(); tween.Completed:Wait()
                                    task.wait(S.FarmStageDelay)
                                    break
                                end
                            end
                        end
                        if chestTrigger and S.Farm and humanoid.Health > 0 then
                            hrp.CFrame = chestTrigger.CFrame; task.wait(S.FarmChestDelay)
                        end
                        if S.Farm and humanoid.Health > 0 then
                            local goldEvent = workspace:FindFirstChild("ClaimRiverResultsGold")
                            if goldEvent then
                                pcall(function()
                                    if goldEvent:IsA("RemoteFunction") then goldEvent:InvokeServer()
                                    else goldEvent:FireServer() end
                                end)
                            end
                            S.FarmRuns = S.FarmRuns + 1
                            farmStats:Set("Забегов: " .. S.FarmRuns)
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

FarmTab:CreateSection("Настройки фарма")
FarmTab:CreateSlider({Name = "Задержка между стадиями", Range = {0.1, 1.0}, Increment = 0.05, Suffix = " сек", CurrentValue = 0.25, Flag = "FarmStageDelay", Callback = function(v) S.FarmStageDelay = v end})
FarmTab:CreateSlider({Name = "Задержка после сундука", Range = {0.5, 3.0}, Increment = 0.1, Suffix = " сек", CurrentValue = 1.0, Flag = "FarmChestDelay", Callback = function(v) S.FarmChestDelay = v end})
FarmTab:CreateSlider({Name = "Ожидание после смерти", Range = {1.0, 5.0}, Increment = 0.5, Suffix = " сек", CurrentValue = 2.0, Flag = "FarmWaitAfterDeath", Callback = function(v) S.FarmWaitAfterDeath = v end})
FarmTab:CreateToggle({Name = "Авто-респавн", CurrentValue = true, Flag = "FarmAutoRespawnToggle", Callback = function(v) S.FarmAutoRespawn = v end})
FarmTab:CreateButton({Name = "Сбросить статистику", Callback = function() S.FarmRuns = 0; farmStats:Set("Забегов: 0") end})

-- ============================================================
-- ВКЛАДКА 2: МАГАЗИН
-- ============================================================
local ShopTab = Window:CreateTab("Магазин", 4483362458)
ShopTab:CreateSection("Покупка ёлок")
local statusLabel  = ShopTab:CreateLabel("Статус: загрузка...")
local priceLabel   = ShopTab:CreateLabel("Цена за 1 шт: " .. TREE_PRICE .. " " .. G)
local costLabel    = ShopTab:CreateLabel("Покупка: 1 шт × " .. TREE_PRICE .. " = " .. TREE_PRICE .. " " .. G)
local goldLabel    = ShopTab:CreateLabel("Голда: определяется...")
local verdictLabel = ShopTab:CreateLabel("Вердикт: —")

ShopTab:CreateInput({
    Name = "Сколько ёлок купить", PlaceholderText = "Например: 25",
    RemoveTextAfterFocusLost = false, Flag = "TreeQtyInput",
    Callback = function(text) local n = tonumber(text); if n and n >= 1 then S.TreeQty = math.floor(n) end end,
})

local function syncQty()
    pcall(function()
        for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
            if d:IsA("TextBox") and d.PlaceholderText == "Например: 25" then
                local n = tonumber(d.Text)
                if n and n >= 1 then S.TreeQty = math.floor(n) end
                break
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

task.spawn(function() while true do task.wait(0.4); refreshGold(); updateShopUI() end end)

ShopTab:CreateButton({Name = "Купить ёлки", Callback = function()
    syncQty(); refreshGold(); updateShopUI()
    local need = S.TreeQty * TREE_PRICE
    if S.Gold < need then
        RapyScript:Notify({Title = "RapyScript", Content = string.format("НЕ хватает ❌ Голда: %d / Нужно: %d", S.Gold, need), Duration = 4}); return
    end
    if not shopBuyBtn or not shopTextBox then
        RapyScript:Notify({Title = "RapyScript", Content = "Магазин ещё не готов", Duration = 3}); return
    end
    pcall(function() shopTextBox.Text = tostring(S.TreeQty) end)
    task.wait(0.1)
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
        if firesignal then pcall(firesignal, shopBuyBtn.MouseButton1Click)
        else pcall(function() shopBuyBtn.MouseButton1Click:Fire() end) end
    end
    RapyScript:Notify({Title = "RapyScript", Content = string.format("Хватает ✅ Покупка: %d шт × %d = %d %s", S.TreeQty, TREE_PRICE, need, G), Duration = 3})
end})

-- ============================================================
-- ВКЛАДКА 3: ДВИЖЕНИЕ
-- ============================================================
local MoveTab = Window:CreateTab("Движение", 4483362458)

local function cleanupFly()
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    local hum = getHumanoid()
    if hum then hum.PlatformStand = false end
end

local function startFly()
    cleanupFly()
    local hum = getHumanoid()
    if hum then hum.PlatformStand = true end
    flyConn = RunService.Heartbeat:Connect(function()
        if not S.Fly then return end
        local hrp = getHRP(); if not hrp then return end
        if not flyBV or flyBV.Parent ~= hrp then
            if flyBV then pcall(function() flyBV:Destroy() end) end
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp
        end
        local cam = workspace.CurrentCamera
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0,1,0) end
        flyBV.Velocity = move.Magnitude > 0 and move.Unit * S.FlySpeed or Vector3.zero
    end)
end

MoveTab:CreateToggle({Name = "Fly (WASD + Space/Ctrl)", CurrentValue = false, Flag = "FlyToggle",
    Callback = function(v) S.Fly = v; if v then startFly() else cleanupFly() end end})
MoveTab:CreateSlider({Name = "Скорость полёта", Range = {10, 200}, Increment = 5, Suffix = " studs/s", CurrentValue = 50, Flag = "FlySpeed", Callback = function(v) S.FlySpeed = v end})
MoveTab:CreateToggle({Name = "Speed (быстрая ходьба)", CurrentValue = false, Flag = "SpeedToggle", Callback = function(v) S.Speed = v end})
MoveTab:CreateSlider({Name = "Скорость ходьбы", Range = {16, 200}, Increment = 4, Suffix = " studs/s", CurrentValue = 16, Flag = "WalkSpeed", Callback = function(v) S.WalkSpeed = v end})
MoveTab:CreateToggle({Name = "Noclip", CurrentValue = false, Flag = "NoclipToggle", Callback = function(v) S.NoClip = v end})

MoveTab:CreateSection("Прыжок")
local function setupInfJump()
    if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
    infJumpConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if S.InfJump and input.KeyCode == Enum.KeyCode.Space then
            local hum = getHumanoid()
            if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
        end
    end)
end

MoveTab:CreateToggle({Name = "Бесконечный прыжок", CurrentValue = false, Flag = "InfJumpToggle",
    Callback = function(v) S.InfJump = v; setupInfJump() end})

MoveTab:CreateSection("God Mode / Water")
MoveTab:CreateToggle({Name = "God Mode (бессмертие)", CurrentValue = false, Flag = "GodModeToggle",
    Callback = function(v)
        S.GodMode = v
        local hum = getHumanoid(); if not hum then return end
        if v then hum.MaxHealth = math.huge; hum.Health = math.huge; hum.BreakJointsOnDeath = false; RapyScript:Notify({Title = "RapyScript", Content = "God ON", Duration = 2})
        else hum.MaxHealth = 100; hum.Health = 100; hum.BreakJointsOnDeath = true; RapyScript:Notify({Title = "RapyScript", Content = "God OFF", Duration = 2}) end
    end})
MoveTab:CreateToggle({Name = "Water Godmode", CurrentValue = false, Flag = "WaterGodToggle",
    Callback = function(v)
        S.WaterGod = v
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name:lower():find("water") then
                    pcall(function() d.CanTouch = false; d.CanCollide = false end)
                end
            end
            RapyScript:Notify({Title = "RapyScript", Content = "Water God ON", Duration = 2})
        else RapyScript:Notify({Title = "RapyScript", Content = "Water God OFF (перезайди)", Duration = 3}) end
    end})

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.Fly then startFly() end
    if S.GodMode then local hum = getHumanoid(); if hum then hum.MaxHealth = math.huge; hum.Health = math.huge; hum.BreakJointsOnDeath = false end end
end)

-- ============================================================
-- ВКЛАДКА 4: ТЕЛЕПОРТЫ
-- ============================================================
local TpTab = Window:CreateTab("Телепорты", 4483362458)
TpTab:CreateSection("Базы")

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
    TpTab:CreateButton({Name = name .. " база", Callback = function()
        if tpToCFrameSafe(cf) then RapyScript:Notify({Title = "RapyScript", Content = "ТП: " .. name, Duration = 2}) end
    end})
end

TpTab:CreateSection("Подплейсы")
local function tpToPlace(name, placeId)
    task.spawn(function()
        local ok = pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        RapyScript:Notify({Title = "RapyScript", Content = ok and ("ТП: " .. name) or ("Не удалось: " .. name), Duration = 3})
    end)
end

TpTab:CreateButton({Name = "Spider (The Test Place)", Callback = function() tpToPlace("The Test Place", 1930665568) end})
TpTab:CreateButton({Name = "Winter (Winter Place)", Callback = function() tpToPlace("Winter Place", 1930866268) end})
TpTab:CreateButton({Name = "Inner Cloud", Callback = function() tpToPlace("Inner Cloud", 1930863474) end})

TpTab:CreateSection("Spider Farm")
TpTab:CreateButton({Name = "Spider: запустить фарм", Callback = function()
    task.spawn(function()
        if game.PlaceId ~= 1930665568 then TeleportService:Teleport(1930665568, LocalPlayer); return end
        local plr = LocalPlayer
        local char = plr.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            RapyScript:Notify({Title = "RapyScript", Content = "Нет персонажа", Duration = 2}); return
        end
        local hrp = char.HumanoidRootPart
        local tween1 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(631, 26, -46)})
        local tween2 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(484, 68, 270)})
        task.wait(2); tween1:Play(); tween1.Completed:Wait(); task.wait(3)
        pcall(function() plr.Character.SpiderBaby.Head.PickUpScript.ThrowRE:FireServer() end)
        task.wait(3); tween2:Play(); tween2.Completed:Wait()
        while true do
            hrp.CFrame = CFrame.new(484, 68, 270); task.wait(3)
            for _, v in pairs(workspace:GetChildren()) do
                if v.Name == "Rock" then pcall(function() firetouchinterest(hrp, v, 0); task.wait(); firetouchinterest(hrp, v, 1) end) end
            end
            if workspace:FindFirstChild("Hook") then pcall(function() workspace.NukeToTheFaceRE:FireServer() end) end
            if plr.PlayerGui:FindFirstChild("ItemGained") and plr.PlayerGui.ItemGained.Frame.Visible then
                task.wait(3); TeleportService:Teleport(1930665568, plr); break
            end
        end
    end)
end})

TpTab:CreateSection("Секретки")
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
TpTab:CreateButton({Name = "Golden Chest (End)", Callback = function()
    local normal = workspace.BoatStages and workspace.BoatStages:FindFirstChild("NormalStages")
    local endStage = normal and normal:FindFirstChild("TheEnd")
    local chest = endStage and endStage:FindFirstChild("GoldenChest")
    local trigger = chest and chest:FindFirstChild("Trigger")
    if trigger then tpToCFrameSafe(trigger.CFrame); RapyScript:Notify({Title = "RapyScript", Content = "ТП к сундуку", Duration = 2}) end
end})
TpTab:CreateButton({Name = "Waterfall (секретка)", Callback = function() tpByName("Waterfall", {"waterfall", "secret", "hidden"}) end})
TpTab:CreateButton({Name = "Crystal Cave (секретка)", Callback = function() tpByName("Crystal Cave", {"crystal", "cave", "portal"}) end})

-- ============================================================
-- ВКЛАДКА 5: ИГРОКИ
-- ============================================================
local PlayersTab = Window:CreateTab("Игроки", 4483362458)
PlayersTab:CreateSection("Телепорт и наблюдение")

local function refreshPlayerList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(list, p.Name) end end
    return list
end

local playerDropdown
playerDropdown = PlayersTab:CreateDropdown({
    Name = "Выбрать игрока", Options = refreshPlayerList(), CurrentOption = {}, Flag = "SelectedPlayer",
    Callback = function(opt) selectedPlayer = Players:FindFirstChild(type(opt) == "table" and opt[1] or opt) end,
})

Players:PlayerAdded:Connect(function() task.wait(0.5) pcall(function() playerDropdown:Refresh(refreshPlayerList(), true) end) end)
Players:PlayerRemoving:Connect(function() task.wait(0.5) pcall(function() playerDropdown:Refresh(refreshPlayerList(), true) end) end)

PlayersTab:CreateButton({Name = "Телепорт к игроку", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then RapyScript:Notify({Title = "RapyScript", Content = "Игрок не выбран", Duration = 2}); return end
    local hrp = getHRP()
    local targetHRP = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and targetHRP then
        pcall(function() hrp.CFrame = targetHRP.CFrame + Vector3.new(0, 5, 0) end)
        RapyScript:Notify({Title = "RapyScript", Content = "ТП к " .. selectedPlayer.Name, Duration = 2})
    end
end})

PlayersTab:CreateToggle({Name = "Наблюдать (камера)", CurrentValue = false, Flag = "SpectateToggle",
    Callback = function(v)
        if spectateConn then spectateConn:Disconnect(); spectateConn = nil end
        if v and selectedPlayer then
            spectateConn = RunService.RenderStepped:Connect(function()
                local char = selectedPlayer and selectedPlayer.Character
                local head = char and char:FindFirstChild("Head")
                if head then workspace.CurrentCamera.CFrame = CFrame.new(head.Position - head.CFrame.LookVector * 8 + Vector3.new(0, 3, 0), head.Position) end
            end)
        end
    end})
PlayersTab:CreateButton({Name = "Остановить наблюдение", Callback = function() if spectateConn then spectateConn:Disconnect(); spectateConn = nil end RapyScript:Notify({Title = "RapyScript", Content = "Наблюдение стоп", Duration = 2}) end})

-- ============================================================
-- ВКЛАДКА 6: ВИЗУАЛ
-- ============================================================
local VisualTab = Window:CreateTab("Визуал", 4483362458)
VisualTab:CreateSection("ESP")
VisualTab:CreateToggle({Name = "ESP вкл", CurrentValue = false, Flag = "ESPEnable", Callback = function(v) S.ESP = v end})
VisualTab:CreateToggle({Name = "Рамка", CurrentValue = true, Flag = "ESPBox", Callback = function(v) S.ESP_Box = v end})
VisualTab:CreateToggle({Name = "Имя", CurrentValue = true, Flag = "ESPName", Callback = function(v) S.ESP_Name = v end})
VisualTab:CreateToggle({Name = "Линия", CurrentValue = true, Flag = "ESPLine", Callback = function(v) S.ESP_Line = v end})
VisualTab:CreateToggle({Name = "HP", CurrentValue = true, Flag = "ESPHealth", Callback = function(v) S.ESP_HP = v end})
VisualTab:CreateToggle({Name = "Дистанция", CurrentValue = true, Flag = "ESPDistance", Callback = function(v) S.ESP_Dist = v end})

VisualTab:CreateSection("Графика")
VisualTab:CreateToggle({Name = "Fullbright", CurrentValue = false, Flag = "Fullbright",
    Callback = function(v)
        S.Fullbright = v
        Lighting.Ambient = v and Color3.fromRGB(178,178,178) or Color3.fromRGB(0,0,0)
        Lighting.OutdoorAmbient = v and Color3.fromRGB(178,178,178) or Color3.fromRGB(128,128,128)
        Lighting.Brightness = v and 3 or 2
        Lighting.FogEnd = v and 1e6 or 1000
    end})
VisualTab:CreateToggle({Name = "FOV вкл", CurrentValue = false, Flag = "FOVToggle", Callback = function(v) S.FOVEnabled = v end})
VisualTab:CreateSlider({Name = "FOV", Range = {70, 120}, Increment = 5, CurrentValue = 70, Flag = "FOV", Callback = function(v) S.FOV = v end})

-- ============================================================
-- ВКЛАДКА 7: ФЕЙКИ
-- ============================================================
local FakeTab = Window:CreateTab("Фейки", 4483362458)
FakeTab:CreateSection("Визуальные эффекты (локально)")

local function showFakeKick(reason, duration)
    duration = duration or 5
    local gui = Instance.new("ScreenGui")
    gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false
    gui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(1,0,1,0); frame.BackgroundColor3 = Color3.new(0,0,0); frame.BackgroundTransparency = 0.15
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.7,0,0.3,0); label.Position = UDim2.new(0.15,0,0.35,0); label.BackgroundTransparency = 1
    label.Text = "Вы были исключены.\n" .. (reason or "Kicked by server.")
    label.TextColor3 = Color3.new(1,1,1); label.TextScaled = true; label.Font = Enum.Font.SourceSansBold
    task.delay(duration, function() pcall(function() gui:Destroy() end) end)
end

local function showFakeBan(reason, duration)
    duration = duration or 5
    local gui = Instance.new("ScreenGui")
    gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false
    gui.Parent = LocalPlayer:FindFirstChild("PlayerGui")
    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(1,0,1,0); frame.BackgroundColor3 = Color3.new(0,0,0); frame.BackgroundTransparency = 0.1
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.8,0,0.4,0); label.Position = UDim2.new(0.1,0,0.3,0); label.BackgroundTransparency = 1
    label.Text = "🚫 ВЫ ЗАБАНЕНЫ 🚫\n" .. (reason or "Permanent ban. Reason: Exploiting.")
    label.TextColor3 = Color3.fromRGB(255,40,40); label.TextScaled = true; label.Font = Enum.Font.SourceSansBold
    task.delay(duration, function() pcall(function() gui:Destroy() end) end)
end

FakeTab:CreateButton({Name = "Фейк-кик (5 сек)", Callback = function() showFakeKick("Kicked by server.", 5) end})
FakeTab:CreateButton({Name = "Фейк-бан (5 сек)", Callback = function() showFakeBan("Permanent ban. Reason: Exploiting.", 5) end})
FakeTab:CreateInput({Name = "Текст фейк-кика", PlaceholderText = "Причина...", RemoveTextAfterFocusLost = false, Callback = function(t) if t and #t > 0 then showFakeKick(t, 5) end end})

-- ============================================================
-- ВКЛАДКА 8: ГОЛДА (ЛОКАЛЬНО)
-- ============================================================
local GoldTab = Window:CreateTab("Голда", 4483362458)
GoldTab:CreateSection("Фейк-голда (локально)")

local function fakeSetGold(amount)
    local data = LocalPlayer:FindFirstChild("data")
    local goldVal = data and data:FindFirstChild("gold")
    if goldVal and (goldVal:IsA("IntValue") or goldVal:IsA("NumberValue")) then
        pcall(function() goldVal.Value = amount end)
        S.Gold = amount
        RapyScript:Notify({Title = "RapyScript", Content = "Локально: " .. amount .. " G", Duration = 3})
        return true
    end
    RapyScript:Notify({Title = "RapyScript", Content = "Путь data>gold не найден", Duration = 3})
    return false
end

GoldTab:CreateInput({Name = "Установить фейк-голду", PlaceholderText = "999999", RemoveTextAfterFocusLost = false, Callback = function(t) local n = tonumber(t); if n then fakeSetGold(math.floor(n)) end end})
GoldTab:CreateButton({Name = "Фейк +100000 G", Callback = function()
    local data = LocalPlayer:FindFirstChild("data")
    local goldVal = data and data:FindFirstChild("gold")
    fakeSetGold((goldVal and goldVal.Value or 0) + 100000)
end})
GoldTab:CreateLabel("⚠️ Только локальный визуал. Сервер не видит.")

-- ============================================================
-- ВКЛАДКА 9: ПОСТРОЙКИ
-- ============================================================
local BuildTab = Window:CreateTab("Постройки", 4483362458)
BuildTab:CreateSection("Сохранение построек")
BuildTab:CreateLabel("Привязки (рычаг → дверь) сохраняются через babft-loader.")
BuildTab:CreateButton({Name = "Загрузить babft-loader", Callback = function()
    task.spawn(function()
        local ok = pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/Kostyoo/babft-loader/main/loader.lua"))() end)
        RapyScript:Notify({Title = "RapyScript", Content = ok and "babft-loader загружен" or "Ошибка загрузки", Duration = 3})
    end)
end})
BuildTab:CreateInput({Name = "Ссылка на .Build", PlaceholderText = "https://.../build.txt", RemoveTextAfterFocusLost = false, Callback = function(url) if url and #url > 0 then _G.PENDING_BUILD_URL = url; RapyScript:Notify({Title = "RapyScript", Content = "URL сохранён", Duration = 2}) end end})

-- ============================================================
-- ВКЛАДКА 10: КВЕСТЫ
-- ============================================================
local QuestTab = Window:CreateTab("Квесты", 4483362458)
QuestTab:CreateSection("Авто-выполнение")

local QUEST_LIST = {"Cloud","Dragon","Find Me","Soccer","The Box","Thin Ice","Target","Ramp"}

local function fireQuestAction(action, questName)
    local qs = ReplicatedStorage:FindFirstChild("QuestStuff")
    if not qs then RapyScript:Notify({Title = "RapyScript", Content = "QuestStuff не найден", Duration = 3}); return false end
    pcall(function()
        if qs:IsA("RemoteEvent") then qs:FireServer(action, questName)
        elseif qs:IsA("RemoteFunction") then qs:InvokeServer(action, questName) end
    end)
    return true
end

local function startQuest(qn)
    local ok = fireQuestAction("Take", qn)
    if ok then RapyScript:Notify({Title = "RapyScript", Content = "Квест: " .. qn, Duration = 2}) end
    task.wait(0.5); return ok
end

local function finishQuest()
    fireQuestAction("Close", "")
    RapyScript:Notify({Title = "RapyScript", Content = "Квест сдан", Duration = 2})
end

local function executeQuest(qn)
    local h = getHRP(); if not h then return false end
    local function tpTo(p, o) if p and p:IsA("BasePart") then h.CFrame = p.CFrame + (o or Vector3.new(0,5,0)); return true end return false end
    local function fN(ns) for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then local nm = d.Name:lower(); for _, k in ipairs(ns) do if nm:find(k) then return d end end end end end
    if qn == "Cloud" or qn == "The Box" or qn == "Thin Ice" then
        local ep = workspace:FindFirstChild("End")
        if qn == "Cloud" or qn == "The Box" then
            local o = fN(qn == "Cloud" and {"cloud","quest"} or {"box","mystery"})
            if o and ep then o.CFrame = ep.CFrame + Vector3.new(0,5,0); return true end
        else if ep then return tpTo(ep) end end
    elseif qn == "Find Me" or qn == "Target" then return tpTo(fN(qn == "Find Me" and {"find","hidden"} or {"target","bullseye"}))
    elseif qn == "Soccer" then local b = fN({"soccer","ball"}); local g = workspace:FindFirstChild("Goal"); if b and g then b.CFrame = g.CFrame; return true end
    elseif qn == "Ramp" then local r = fN({"ramp"}); if r then h.CFrame = r.CFrame + Vector3.new(0,10,0); task.wait(0.5); return true end
    elseif qn == "Dragon" then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") and d.Name:lower():find("dragon") then
                local dr = d:FindFirstChild("HumanoidRootPart")
                if dr and dr:IsA("BasePart") then
                    h.CFrame = dr.CFrame + Vector3.new(0,5,0)
                    local tl = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tl then pcall(function() tl:Activate() end) end
                    return true
                end
            end
        end
    end
    return false
end

QuestTab:CreateDropdown({Name = "Выбрать квест", Options = QUEST_LIST, CurrentOption = {}, Flag = "SelectedQuest",
    Callback = function(o) selectedQuest = type(o) == "table" and o[1] or o end})

QuestTab:CreateButton({Name = "Запустить выбранный", Callback = function()
    if not selectedQuest then RapyScript:Notify({Title = "RapyScript", Content = "Выбери квест", Duration = 2}); return end
    if questRunning then RapyScript:Notify({Title = "RapyScript", Content = "Уже идёт", Duration = 2}); return end
    questRunning = true
    task.spawn(function()
        if startQuest(selectedQuest) then task.wait(1.5); if executeQuest(selectedQuest) then task.wait(1); finishQuest() end end
        questRunning = false
    end)
end})

QuestTab:CreateButton({Name = "Выполнить все", Callback = function()
    if questRunning then RapyScript:Notify({Title = "RapyScript", Content = "Уже идёт", Duration = 2}); return end
    questRunning = true
    task.spawn(function()
        for _, q in ipairs(QUEST_LIST) do
            RapyScript:Notify({Title = "RapyScript", Content = "Запуск: " .. q, Duration = 2})
            if startQuest(q) then task.wait(1.5); if executeQuest(q) then task.wait(1); finishQuest() end end
            task.wait(1)
        end
        questRunning = false
        RapyScript:Notify({Title = "RapyScript", Content = "Готово", Duration = 3})
    end)
end})
QuestTab:CreateButton({Name = "Сдать (Close)", Callback = function() finishQuest() end})

-- ============================================================
-- ВКЛАДКА 11: НАСТРОЙКИ
-- ============================================================
local SetTab = Window:CreateTab("Настройки", 4483362458)
SetTab:CreateToggle({Name = "Anti-Void", CurrentValue = true, Flag = "AntiVoid", Callback = function(v) S.AntiVoid = v end})
SetTab:CreateButton({Name = "Показать/Скрыть магазин", Callback = function() if shopGui then shopGui.Enabled = not shopGui.Enabled end end})
SetTab:CreateButton({Name = "Сохранить конфиг", Callback = function() pcall(function() RapyScript:SaveConfiguration() end); RapyScript:Notify({Title = "RapyScript", Content = "Сохранено", Duration = 2}) end})
SetTab:CreateButton({Name = "Загрузить конфиг", Callback = function() pcall(function() RapyScript:LoadConfiguration() end); RapyScript:Notify({Title = "RapyScript", Content = "Загружено", Duration = 2}) end})

-- === АВТОЗАГРУЗКА КОНФИГА (только BABFT) ===
local BABFT_PLACES = {537413528, 1930665568, 1930863474, 1930866268}
task.spawn(function()
    task.wait(2)
    if table.find(BABFT_PLACES, game.PlaceId) then
        pcall(function() RapyScript:LoadConfiguration() end)
        RapyScript:Notify({Title = "RapyScript", Content = "Конфиг автозагружен (BABFT)", Duration = 3})
    end
end)

-- === ESP ===
local function getTeamColor(p) return p.Team and p.Team.TeamColor and p.Team.TeamColor.Color or Color3.new(1,1,1) end
local function createESP(p)
    if p == LocalPlayer then return end
    local d = {
        Box = Drawing.new("Square"), BoxOutline = Drawing.new("Square"),
        HealthBg = Drawing.new("Square"), Health = Drawing.new("Square"),
        Line = Drawing.new("Line"), Name = Drawing.new("Text"), Distance = Drawing.new("Text"),
    }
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
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- === ОСНОВНОЙ ЦИКЛ ===
RunService.RenderStepped:Connect(function()
    if S.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    if S.Speed and LocalPlayer.Character then local hum = getHumanoid(); if hum then hum.WalkSpeed = S.WalkSpeed end end
    if S.AntiVoid and LocalPlayer.Character then local hrp = getHRP(); if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z) end end
    if S.FOVEnabled then workspace.CurrentCamera.FieldOfView = S.FOV end

    if S.ESP then
        for p, d in pairs(espObjects) do
            local char = p.Character
            local head = char and char:FindFirstChild("Head")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if head and hrp and hum and hum.Health > 0 then
                local headPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                local legsPos = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
                local bh = math.abs(headPos.Y - legsPos.Y); local bw = bh / 1.5; local color = getTeamColor(p)
                if onScreen then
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
                    if S.ESP_Dist then
                        local dist = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
                        d.Distance.Text = string.format("%d studs", dist); d.Distance.Position = Vector2.new(headPos.X, headPos.Y + bh/2 + 2); d.Distance.Color = Color3.fromRGB(200,200,200)
                    end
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
end)

-- === ФОНОВАЯ ЗАГРУЗКА МАГАЗИНА ===
task.spawn(function()
    task.wait(0.5)
    pcall(function() loadstring(game:HttpGet('https://guardscripts.com/loader/script?id=g_09dafbcd', true))() end)
    local waited = 0
    while waited < 20 and not shopGui do task.wait(0.5); waited = waited + 0.5; shopGui = findShopGui() end
    if not shopGui then pcall(function() statusLabel:Set("Статус: не загрузилось") end); return end
    shopGui.Enabled = false
    for _, d in ipairs(shopGui:GetDescendants()) do
        if d:IsA("TextBox") then shopTextBox = d
        elseif d:IsA("TextButton") then
            local txt = tostring(d.Text):lower()
            if txt:find("buy") or txt:find("pine") then shopBuyBtn = d; pcall(function() d.Visible = false; d.Transparency = 1; d.Active = false end) end
        end
    end
    pcall(function() statusLabel:Set("Статус: готово") end)
end)

RapyScript:Notify({
    Title = "RapyScript",
    Content = "11 вкладок: Фарм, Магазин, Движение, Телепорты, Игроки, Визуал, Фейки, Голда, Постройки, Квесты, Настройки.",
    Duration = 5,
})
