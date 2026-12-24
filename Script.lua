-- ============================================================
-- RapyScript | BABFT (Teleports + Spider + God Mode)
-- TG: @mctirs_fnaf
-- ============================================================

local RapyScript = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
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
}

local espObjects = {}
local shopGui, shopTextBox, shopBuyBtn = nil, nil, nil
local farmThread = nil
local farmReturnCF = nil
local farmWasRunning = false
local flyBV, flyConn = nil, nil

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
            if hrp then
                pcall(function() hrp.CFrame = target end)
                return
            end
            task.wait(0.1)
        end
    end)
end

local function isOurGui(name)
    if not name then return false end
    local n = tostring(name)
    return n == "Rayfield" or n == "RapyScript" or n:find("Rapy") ~= nil or n:find("Rayfield") ~= nil
end

local function findShopGui()
    local containers = { LocalPlayer:FindFirstChild("PlayerGui") }
    pcall(function() table.insert(containers, CoreGui) end)
    for _, container in ipairs(containers) do
        if container then
            for _, guiObj in ipairs(container:GetChildren()) do
                if guiObj:IsA("ScreenGui") and not isOurGui(guiObj.Name) then
                    for _, desc in ipairs(guiObj:GetDescendants()) do
                        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                            local t = tostring(desc.Text)
                            if t:find("PineTree") or t:find("Buy Pine") or t:find("Pine Tree") then
                                return guiObj
                            end
                        end
                    end
                end
            end
        end
    end
end

local Window = RapyScript:CreateWindow({
    Name = "RapyScript",
    LoadingTitle = "RapyScript",
    LoadingSubtitle = "BABFT | TG: @mctirs_fnaf",
    KeySystem = false,
})

-- === ЧИСТКА "button" ===
task.spawn(function()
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
                                pcall(function()
                                    obj.Visible = false
                                    obj.TextTransparency = 1
                                end)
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
        for _, n in ipairs(DATA_NAMES) do
            df = LocalPlayer:FindFirstChild(n)
            if df then break end
        end
        if df then
            for _, vn in ipairs(GOLD_NAMES) do
                local v = df:FindFirstChild(vn)
                if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then
                    found = math.floor(v.Value); return
                end
            end
            for _, d in ipairs(df:GetDescendants()) do
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local nl = d.Name:lower()
                    if nl:find("gold") or nl:find("wood") then
                        found = math.floor(d.Value); return
                    end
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
    if found then return found end
    pcall(function()
        local vp = workspace.CurrentCamera.ViewportSize
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            local best, bs = nil, -math.huge
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("TextLabel") and d.Visible then
                    local t = tostring(d.Text):gsub("[^%d]", "")
                    if #t > 0 and #t <= 9 then
                        local n = tonumber(t)
                        if n and n ~= 300 then
                            local p = d.AbsolutePosition
                            if p.Y > vp.Y * 0.78 and p.X > vp.X * 0.55 then
                                local sc = p.X + p.Y
                                if sc > bs then best = n; bs = sc end
                            end
                        end
                    end
                end
            end
            if best then found = best end
        end
    end)
    return found or S.Gold
end

local function refreshGold()
    local g = readGold()
    if g then S.Gold = g end
end

-- ============================================================
-- 1. ФАРМ
-- ============================================================
local FarmTab = Window:CreateTab("Фарм", 4483362458)

FarmTab:CreateSection("Автофарм")
local farmStatus = FarmTab:CreateLabel("Статус: выключен")
local farmStats  = FarmTab:CreateLabel("Забегов: 0")

FarmTab:CreateToggle({
    Name = "Автофарм",
    CurrentValue = false,
    Flag = "FarmToggle",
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
                            LocalPlayer.CharacterAdded:Wait()
                            task.wait(0.3)
                            char = LocalPlayer.Character
                        end
                        if not char then return end

                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        local humanoid = char:FindFirstChildOfClass("Humanoid")
                        if not hrp or not humanoid then task.wait(0.3) return end

                        if humanoid.Health <= 0 then
                            humanoid.Died:Wait()
                            task.wait(S.FarmWaitAfterDeath)
                            return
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
                                    local tween = TweenService:Create(
                                        hrp,
                                        TweenInfo.new(duration, Enum.EasingStyle.Linear),
                                        {CFrame = target}
                                    )
                                    tween:Play()
                                    tween.Completed:Wait()
                                    task.wait(S.FarmStageDelay)
                                    break
                                end
                            end
                        end

                        if chestTrigger and S.Farm and humanoid.Health > 0 then
                            hrp.CFrame = chestTrigger.CFrame
                            task.wait(S.FarmChestDelay)
                        end

                        if S.Farm and humanoid.Health > 0 then
                            local goldEvent = workspace:FindFirstChild("ClaimRiverResultsGold")
                            if goldEvent then
                                pcall(function()
                                    if goldEvent:IsA("RemoteFunction") then
                                        goldEvent:InvokeServer()
                                    else
                                        goldEvent:FireServer()
                                    end
                                end)
                            end
                            S.FarmRuns = S.FarmRuns + 1
                            farmStats:Set("Забегов: " .. S.FarmRuns)
                            task.wait(0.5)

                            if S.FarmAutoRespawn and humanoid.Health > 0 then
                                humanoid.Health = 0
                            end
                            LocalPlayer.CharacterAdded:Wait()
                            task.wait(0.5)
                        end
                    end)
                    task.wait(0.2)
                end
                farmStatus:Set("Статус: выключен")
            end)
        else
            if farmThread then task.cancel(farmThread); farmThread = nil end
            farmStatus:Set("Статус: выключен")
            if farmWasRunning then
                farmWasRunning = false
                returnBackOnce()
            end
        end
    end,
})

FarmTab:CreateSection("Настройки фарма")
FarmTab:CreateSlider({Name = "Задержка между стадиями", Range = {0.1, 1.0}, Increment = 0.05, Suffix = " сек",
    CurrentValue = 0.25, Flag = "FarmStageDelay", Callback = function(v) S.FarmStageDelay = v end})
FarmTab:CreateSlider({Name = "Задержка после сундука", Range = {0.5, 3.0}, Increment = 0.1, Suffix = " сек",
    CurrentValue = 1.0, Flag = "FarmChestDelay", Callback = function(v) S.FarmChestDelay = v end})
FarmTab:CreateSlider({Name = "Ожидание после смерти", Range = {1.0, 5.0}, Increment = 0.5, Suffix = " сек",
    CurrentValue = 2.0, Flag = "FarmWaitAfterDeath", Callback = function(v) S.FarmWaitAfterDeath = v end})
FarmTab:CreateToggle({Name = "Авто-респавн", CurrentValue = true, Flag = "FarmAutoRespawnToggle",
    Callback = function(v) S.FarmAutoRespawn = v end})
FarmTab:CreateButton({Name = "Сбросить статистику", Callback = function()
    S.FarmRuns = 0
    farmStats:Set("Забегов: 0")
end})

-- ============================================================
-- 2. МАГАЗИН (ИСПРАВЛЕНО)
-- ============================================================
local ShopTab = Window:CreateTab("Магазин", 4483362458)

ShopTab:CreateSection("Покупка ёлок")
local statusLabel  = ShopTab:CreateLabel("Статус: загрузка...")
local priceLabel   = ShopTab:CreateLabel("Цена за 1 шт: " .. TREE_PRICE .. " " .. G)
local costLabel    = ShopTab:CreateLabel("Покупка: 1 шт × " .. TREE_PRICE .. " = " .. TREE_PRICE .. " " .. G)
local goldLabel    = ShopTab:CreateLabel("Голда: определяется...")
local verdictLabel = ShopTab:CreateLabel("Вердикт: —")

local qtyInput
qtyInput = ShopTab:CreateInput({
    Name = "Сколько ёлок купить",
    PlaceholderText = "Например: 25",
    RemoveTextAfterFocusLost = false,
    Flag = "TreeQtyInput",
    Callback = function(text)
        local n = tonumber(text)
        if n and n >= 1 then S.TreeQty = math.floor(n) end
    end,
})

local function updateShopUI()
    local need = S.TreeQty * TREE_PRICE
    pcall(function()
        priceLabel:Set("Цена за 1 шт: " .. TREE_PRICE .. " " .. G)
        costLabel:Set(string.format("Покупка: %d шт × %d = %d %s", S.TreeQty, TREE_PRICE, need, G))
        goldLabel:Set("Голда: " .. S.Gold .. " " .. G)
        if S.Gold >= need then
            verdictLabel:Set("Вердикт: Хватает ✅")
        else
            verdictLabel:Set(string.format("Вердикт: НЕ хватает ❌ (недостаёт %d %s)", need - S.Gold, G))
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(0.4)
        refreshGold()
        updateShopUI()
    end
end)

ShopTab:CreateButton({
    Name = "Купить ёлки",
    Callback = function()
        if qtyInput and qtyInput.Text then
            local n = tonumber(qtyInput.Text)
            if n and n >= 1 then S.TreeQty = math.floor(n) end
        end

        refreshGold()
        updateShopUI()
        local need = S.TreeQty * TREE_PRICE

        -- блокируем только если голда точно прочиталась и её не хватает
        if S.Gold > 0 and S.Gold < need then
            RapyScript:Notify({
                Title = "RapyScript",
                Content = string.format("НЕ хватает ❌ Голда: %d / Нужно: %d", S.Gold, need),
                Duration = 4
            })
            return
        end

        if not shopBuyBtn or not shopTextBox then
            shopGui = findShopGui()
            if shopGui then
                for _, d in ipairs(shopGui:GetDescendants()) do
                    if d:IsA("TextBox") then shopTextBox = d
                    elseif d:IsA("TextButton") then
                        local txt = tostring(d.Text):lower()
                        if txt:find("buy") or txt:find("pine") then shopBuyBtn = d end
                    end
                end
            end
        end

        if not shopBuyBtn or not shopTextBox then
            RapyScript:Notify({Title = "RapyScript", Content = "Магазин ещё не готов", Duration = 3})
            return
        end

        -- 1. выставляем количество и триггерим FocusLost
        pcall(function() shopTextBox.Text = tostring(S.TreeQty) end)
        if firesignal then
            pcall(function() firesignal(shopTextBox.FocusLost, true) end)
        end
        task.wait(0.1)

        -- 2. триггерим клик по кнопке
        local triggered = false
        if getconnections then
            local okc, conns = pcall(getconnections, shopBuyBtn.MouseButton1Click)
            if okc and conns and #conns > 0 then
                for _, c in pairs(conns) do
                    if type(c) == "table" then
                        if c.Function then
                            task.spawn(c.Function); triggered = true
                        elseif c.callback then
                            task.spawn(c.callback); triggered = true
                        end
                    elseif type(c) == "function" then
                        task.spawn(c); triggered = true
                    end
                end
            end
        end

        if not triggered then
            if firesignal then
                pcall(firesignal, shopBuyBtn.MouseButton1Click)
            else
                pcall(function() shopBuyBtn.MouseButton1Click:Fire() end)
            end
        end

        RapyScript:Notify({
            Title = "RapyScript",
            Content = string.format("Покупка: %d шт × %d = %d %s", S.TreeQty, TREE_PRICE, need, G),
            Duration = 3
        })
    end,
})

-- ============================================================
-- 3. ДВИЖЕНИЕ
-- ============================================================
local MoveTab = Window:CreateTab("Движение", 4483362458)

local function cleanupFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    local hum = getHumanoid()
    if hum then hum.PlatformStand = false end
end

local function startFly()
    cleanupFly()
    local hum = getHumanoid()
    if hum then hum.PlatformStand = true end

    flyConn = RunService.Heartbeat:Connect(function()
        if not S.Fly then return end
        local hrp = getHRP()
        if not hrp then return end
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
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            move = move - Vector3.new(0,1,0)
        end

        flyBV.Velocity = move.Magnitude > 0 and move.Unit * S.FlySpeed or Vector3.zero
    end)
end

MoveTab:CreateToggle({
    Name = "Fly (WASD + Space/Ctrl)",
    CurrentValue = false, Flag = "FlyToggle",
    Callback = function(v)
        S.Fly = v
        if v then startFly() else cleanupFly() end
    end,
})

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.Fly then startFly() end
    if S.GodMode then
        local hum = getHumanoid()
        if hum then
            hum.MaxHealth = math.huge
            hum.Health = math.huge
            hum.BreakJointsOnDeath = false
        end
    end
end)

MoveTab:CreateSlider({Name = "Скорость полёта", Range = {10, 200}, Increment = 5, Suffix = " studs/s",
    CurrentValue = 50, Flag = "FlySpeed", Callback = function(v) S.FlySpeed = v end})
MoveTab:CreateToggle({Name = "Speed (быстрая ходьба)", CurrentValue = false, Flag = "SpeedToggle",
    Callback = function(v) S.Speed = v end})
MoveTab:CreateSlider({Name = "Скорость ходьбы", Range = {16, 200}, Increment = 4, Suffix = " studs/s",
    CurrentValue = 16, Flag = "WalkSpeed", Callback = function(v) S.WalkSpeed = v end})
MoveTab:CreateToggle({Name = "Noclip", CurrentValue = false, Flag = "NoclipToggle",
    Callback = function(v) S.NoClip = v end})

MoveTab:CreateSection("God Mode / Water")

MoveTab:CreateToggle({
    Name = "God Mode (бессмертие)",
    CurrentValue = false, Flag = "GodModeToggle",
    Callback = function(v)
        S.GodMode = v
        local hum = getHumanoid()
        if not hum then return end
        if v then
            hum.MaxHealth = math.huge
            hum.Health = math.huge
            hum.BreakJointsOnDeath = false
            RapyScript:Notify({Title = "RapyScript", Content = "God Mode ON", Duration = 2})
        else
            hum.MaxHealth = 100
            hum.Health = 100
            hum.BreakJointsOnDeath = true
            RapyScript:Notify({Title = "RapyScript", Content = "God Mode OFF", Duration = 2})
        end
    end,
})

MoveTab:CreateToggle({
    Name = "Water Godmode (без урона от воды)",
    CurrentValue = false, Flag = "WaterGodToggle",
    Callback = function(v)
        S.WaterGod = v
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name:lower():find("water") then
                    pcall(function()
                        d.CanTouch = false
                        d.CanCollide = false
                    end)
                end
            end
            RapyScript:Notify({Title = "RapyScript", Content = "Water Godmode ON", Duration = 2})
        else
            RapyScript:Notify({Title = "RapyScript", Content = "Water Godmode OFF (перезайди для сброса)", Duration = 3})
        end
    end,
})

-- ============================================================
-- 4. ТЕЛЕПОРТЫ
-- ============================================================
local TpTab = Window:CreateTab("Телепорты", 4483362458)

TpTab:CreateSection("Базы (телепорт над базой)")

local function tpToCFrameSafe(cf)
    local hrp = getHRP()
    if not hrp then return false end
    local safeCF = cf + Vector3.new(0, 25, 0)
    pcall(function() hrp.CFrame = safeCF end)
    task.spawn(function()
        local char = LocalPlayer.Character
        if not char then return end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        task.wait(2)
        if char and char.Parent then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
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
    TpTab:CreateButton({
        Name = name .. " база",
        Callback = function()
            if tpToCFrameSafe(cf) then
                RapyScript:Notify({Title = "RapyScript", Content = "Телепорт: " .. name, Duration = 2})
            end
        end,
    })
end

TpTab:CreateSection("Подплейсы (TeleportService)")

local function tpToPlace(name, placeId)
    task.spawn(function()
        local ok = pcall(function()
            TeleportService:Teleport(placeId, LocalPlayer)
        end)
        RapyScript:Notify({Title = "RapyScript",
            Content = ok and ("Телепорт: " .. name) or ("Не удалось: " .. name),
            Duration = 3})
    end)
end

TpTab:CreateButton({Name = "Spider (The Test Place)", Callback = function()
    tpToPlace("The Test Place", 1930665568)
end})

TpTab:CreateButton({Name = "Winter (Winter Place)", Callback = function()
    tpToPlace("Winter Place", 1930866268)
end})

TpTab:CreateButton({Name = "Inner Cloud (подплейс)", Callback = function()
    tpToPlace("Inner Cloud", 1930863474)
end})

TpTab:CreateSection("Spider Farm")

TpTab:CreateButton({
    Name = "Spider: запустить фарм",
    Callback = function()
        task.spawn(function()
            if game.PlaceId ~= 1930665568 then
                TeleportService:Teleport(1930665568, LocalPlayer)
                return
            end
            local plr = LocalPlayer
            local char = plr.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                RapyScript:Notify({Title = "RapyScript", Content = "Нет персонажа", Duration = 2})
                return
            end
            local hrp = char.HumanoidRootPart
            local tween1 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(631, 26, -46)})
            local tween2 = TweenService:Create(hrp, TweenInfo.new(5), {CFrame = CFrame.new(484, 68, 270)})
            task.wait(2)
            tween1:Play(); tween1.Completed:Wait()
            task.wait(3)
            pcall(function()
                plr.Character.SpiderBaby.Head.PickUpScript.ThrowRE:FireServer()
            end)
            task.wait(3)
            tween2:Play(); tween2.Completed:Wait()
            while true do
                hrp.CFrame = CFrame.new(484, 68, 270)
                task.wait(3)
                for _, v in pairs(workspace:GetChildren()) do
                    if v.Name == "Rock" then
                        pcall(function()
                            firetouchinterest(hrp, v, 0)
                            task.wait()
                            firetouchinterest(hrp, v, 1)
                        end)
                    end
                end
                if workspace:FindFirstChild("Hook") then
                    pcall(function() workspace.NukeToTheFaceRE:FireServer() end)
                end
                if plr.PlayerGui:FindFirstChild("ItemGained") and plr.PlayerGui.ItemGained.Frame.Visible then
                    task.wait(3)
                    TeleportService:Teleport(1930665568, plr)
                    break
                end
            end
        end)
    end,
})

TpTab:CreateSection("Секретки / события")

local function findPartByNames(names)
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local nm = d.Name:lower()
            for _, key in ipairs(names) do
                if nm:find(key) then return d end
            end
        end
    end
    return nil
end

local function tpByName(label, names)
    local part = findPartByNames(names)
    if part then
        tpToCFrameSafe(part.CFrame)
        RapyScript:Notify({Title = "RapyScript", Content = "Телепорт: " .. label, Duration = 2})
    else
        RapyScript:Notify({Title = "RapyScript", Content = "Не найдено: " .. label, Duration = 2})
    end
end

TpTab:CreateButton({Name = "Golden Chest (End)", Callback = function()
    local normal = workspace.BoatStages and workspace.BoatStages:FindFirstChild("NormalStages")
    local endStage = normal and normal:FindFirstChild("TheEnd")
    local chest = endStage and endStage:FindFirstChild("GoldenChest")
    local trigger = chest and chest:FindFirstChild("Trigger")
    if trigger then
        tpToCFrameSafe(trigger.CFrame)
        RapyScript:Notify({Title = "RapyScript", Content = "Телепорт к Golden Chest", Duration = 2})
    end
end})

TpTab:CreateButton({Name = "Waterfall (секретка)", Callback = function()
    tpByName("Waterfall", {"waterfall", "secret", "hidden"})
end})

TpTab:CreateButton({Name = "Crystal Cave (секретка)", Callback = function()
    tpByName("Crystal Cave", {"crystal", "cave", "portal"})
end})

-- ============================================================
-- 5. ВИЗУАЛ
-- ============================================================
local VisualTab = Window:CreateTab("Визуал", 4483362458)

VisualTab:CreateSection("ESP")
VisualTab:CreateToggle({Name = "ESP вкл", CurrentValue = false, Flag = "ESPEnable",
    Callback = function(v) S.ESP = v end})
VisualTab:CreateToggle({Name = "Рамка", CurrentValue = true, Flag = "ESPBox",
    Callback = function(v) S.ESP_Box = v end})
VisualTab:CreateToggle({Name = "Имя", CurrentValue = true, Flag = "ESPName",
    Callback = function(v) S.ESP_Name = v end})
VisualTab:CreateToggle({Name = "Линия", CurrentValue = true, Flag = "ESPLine",
    Callback = function(v) S.ESP_Line = v end})
VisualTab:CreateToggle({Name = "HP", CurrentValue = true, Flag = "ESPHealth",
    Callback = function(v) S.ESP_HP = v end})
VisualTab:CreateToggle({Name = "Дистанция", CurrentValue = true, Flag = "ESPDistance",
    Callback = function(v) S.ESP_Dist = v end})

VisualTab:CreateSection("Графика")
VisualTab:CreateToggle({Name = "Fullbright", CurrentValue = false, Flag = "Fullbright",
    Callback = function(v)
        S.Fullbright = v
        Lighting.Ambient = v and Color3.fromRGB(178, 178, 178) or Color3.fromRGB(0, 0, 0)
        Lighting.OutdoorAmbient = v and Color3.fromRGB(178, 178, 178) or Color3.fromRGB(128, 128, 128)
        Lighting.Brightness = v and 3 or 2
        -- FogEnd убран, чтобы не появлялся туман
    end})
VisualTab:CreateToggle({Name = "FOV вкл", CurrentValue = false, Flag = "FOVToggle",
    Callback = function(v) S.FOVEnabled = v end})
VisualTab:CreateSlider({Name = "FOV", Range = {70, 120}, Increment = 5, CurrentValue = 70,
    Flag = "FOV", Callback = function(v) S.FOV = v end})

-- ============================================================
-- 6. НАСТРОЙКИ
-- ============================================================
local SetTab = Window:CreateTab("Настройки", 4483362458)

SetTab:CreateToggle({Name = "Anti-Void", CurrentValue = true, Flag = "AntiVoid",
    Callback = function(v) S.AntiVoid = v end})

SetTab:CreateButton({
    Name = "Показать/Скрыть окно магазина",
    Callback = function()
        if shopGui then shopGui.Enabled = not shopGui.Enabled end
    end,
})

SetTab:CreateButton({
    Name = "Скопировать ТГК (@mctirs_fnaf)",
    Callback = function()
        if setclipboard then pcall(function() setclipboard("https://t.me/mctirs_fnaf") end) end
        RapyScript:Notify({Title = "RapyScript", Content = "Ссылка скопирована: https://t.me/mctirs_fnaf", Duration = 3})
    end,
})

-- === ПЕРЕИМЕНОВАНИЕ ПОДПИСЕЙ ===
task.spawn(function()
    task.wait(1)
    for _ = 1, 20 do
        pcall(function()
            local containers = { CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }
            for _, c in ipairs(containers) do
                if c then
                    for _, obj in ipairs(c:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                            local ok, t = pcall(function() return obj.Text end)
                            if ok and type(t) == "string" then
                                if t == "Rayfield Keybind" then pcall(function() obj.Text = "RapyScript Keybind" end)
                                elseif t == "Show Rayfield" then pcall(function() obj.Text = "Show RapyScript" end)
                                elseif t == "Hide Rayfield" then pcall(function() obj.Text = "Hide RapyScript" end)
                                end
                            end
                        end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- === ESP ===
local function getTeamColor(player)
    if player.Team and player.Team.TeamColor then return player.Team.TeamColor.Color end
    return Color3.fromRGB(255, 255, 255)
end

local function createESP(player)
    if player == LocalPlayer then return end
    local d = {
        Box = Drawing.new("Square"), BoxOutline = Drawing.new("Square"),
        HealthBg = Drawing.new("Square"), Health = Drawing.new("Square"),
        Line = Drawing.new("Line"), Name = Drawing.new("Text"), Distance = Drawing.new("Text"),
    }
    d.Box.Thickness = 1; d.Box.Filled = false
    d.BoxOutline.Thickness = 3; d.BoxOutline.Filled = false; d.BoxOutline.Color = Color3.fromRGB(0,0,0)
    d.HealthBg.Filled = true; d.HealthBg.Color = Color3.fromRGB(0,0,0)
    d.Health.Filled = true
    d.Line.Thickness = 1.5
    d.Name.Size = 16; d.Name.Center = true; d.Name.Outline = true; d.Name.OutlineColor = Color3.fromRGB(0,0,0)
    d.Distance.Size = 14; d.Distance.Center = true; d.Distance.Outline = true; d.Distance.OutlineColor = Color3.fromRGB(0,0,0)
    espObjects[player] = d
end

local function removeESP(player)
    if espObjects[player] then
        for _, obj in pairs(espObjects[player]) do obj:Remove() end
        espObjects[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- === ОСНОВНОЙ ЦИКЛ ===
RunService.RenderStepped:Connect(function()
    if S.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    if S.Speed and LocalPlayer.Character then
        local hum = getHumanoid()
        if hum then hum.WalkSpeed = S.WalkSpeed end
    end

    if S.AntiVoid and LocalPlayer.Character then
        local hrp = getHRP()
        if hrp and hrp.Position.Y < -50 then
            hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z)
        end
    end

    if S.FOVEnabled then
        workspace.CurrentCamera.FieldOfView = S.FOV
    end

    if S.ESP then
        for player, d in pairs(espObjects) do
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if head and hrp and hum and hum.Health > 0 then
                local headPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local legsPos = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                local bh = math.abs(headPos.Y - legsPos.Y)
                local bw = bh / 1.5
                local color = getTeamColor(player)

                if onScreen then
                    d.Box.Visible = S.ESP_Box
                    d.BoxOutline.Visible = S.ESP_Box
                    if S.ESP_Box then
                        d.Box.Size = Vector2.new(bw, bh)
                        d.Box.Position = Vector2.new(headPos.X - bw/2, headPos.Y - bh/2)
                        d.Box.Color = color
                        d.BoxOutline.Size = Vector2.new(bw + 2, bh + 2)
                        d.BoxOutline.Position = Vector2.new(headPos.X - bw/2 - 1, headPos.Y - bh/2 - 1)
                    end
                    d.HealthBg.Visible = S.ESP_HP
                    d.Health.Visible = S.ESP_HP
                    if S.ESP_HP then
                        local hp = hum.Health / hum.MaxHealth
                        local barW = 4
                        local barX = headPos.X - bw/2 - barW - 3
                        local barY = headPos.Y - bh/2
                        d.HealthBg.Size = Vector2.new(barW, bh)
                        d.HealthBg.Position = Vector2.new(barX, barY)
                        d.Health.Size = Vector2.new(barW, bh * hp)
                        d.Health.Position = Vector2.new(barX, barY + bh * (1 - hp))
                        d.Health.Color = Color3.new(math.min(1, 2*(1-hp)), math.min(1, 2*hp), 0)
                    end
                    d.Line.Visible = S.ESP_Line
                    if S.ESP_Line then
                        d.Line.From = Vector2.new(workspace.CurrentCamera.ViewportSize.X/2, workspace.CurrentCamera.ViewportSize.Y)
                        d.Line.To = Vector2.new(headPos.X, headPos.Y)
                        d.Line.Color = color
                    end
                    d.Name.Visible = S.ESP_Name
                    if S.ESP_Name then
                        d.Name.Text = player.DisplayName or player.Name
                        d.Name.Position = Vector2.new(headPos.X, headPos.Y - bh/2 - 20)
                        d.Name.Color = color
                    end
                    d.Distance.Visible = S.ESP_Dist
                    if S.ESP_Dist then
                        local dist = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
                        d.Distance.Text = string.format("%d studs", dist)
                        d.Distance.Position = Vector2.new(headPos.X, headPos.Y + bh/2 + 2)
                        d.Distance.Color = Color3.fromRGB(200, 200, 200)
                    end
                else
                    d.Box.Visible = false; d.BoxOutline.Visible = false
                    d.HealthBg.Visible = false; d.Health.Visible = false
                    d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false
                end
            else
                d.Box.Visible = false; d.BoxOutline.Visible = false
                d.HealthBg.Visible = false; d.Health.Visible = false
                d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false
            end
        end
    else
        for _, d in pairs(espObjects) do
            d.Box.Visible = false; d.BoxOutline.Visible = false
            d.HealthBg.Visible = false; d.Health.Visible = false
            d.Line.Visible = false; d.Name.Visible = false; d.Distance.Visible = false
        end
    end
end)

-- === ФОНОВАЯ ЗАГРУЗКА МАГАЗИНА (ИСПРАВЛЕНО) ===
task.spawn(function()
    task.wait(0.5)
    pcall(function()
        loadstring(game:HttpGet('https://guardscripts.com/loader/script?id=g_09dafbcd', true))()
    end)
    local waited = 0
    while waited < 20 and not shopGui do
        task.wait(0.5); waited = waited + 0.5
        shopGui = findShopGui()
    end
    if not shopGui then
        pcall(function() statusLabel:Set("Статус: не загрузилось") end)
        return
    end

    -- сначала сохраняем ссылки на поля/кнопки
    for _, d in ipairs(shopGui:GetDescendants()) do
        if d:IsA("TextBox") then
            shopTextBox = d
        elseif d:IsA("TextButton") then
            local txt = tostring(d.Text):lower()
            if txt:find("buy") or txt:find("pine") then
                shopBuyBtn = d
            end
        end
    end

    -- скрываем окно магазина целиком, но НЕ ломаем кнопку
    pcall(function() shopGui.Enabled = false end)

    pcall(function() statusLabel:Set("Статус: готово") end)
end)

RapyScript:Notify({
    Title = "RapyScript",
    Content = "Загружено | TG: @mctirs_fnaf",
    Duration = 5,
})
