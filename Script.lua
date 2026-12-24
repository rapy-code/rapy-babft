-- RapyScript | BABFT BASE
local RapyScript = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

local S = {
    Fly = false, FlySpeed = 50,
    Speed = false, WalkSpeed = 16,
    NoClip = false,
    GodMode = false,
    WaterGod = false,
    AntiVoid = true,
    Farm = false,
    FarmRuns = 0,
    FarmStageDelay = 0.25,
    FarmChestDelay = 1.0,
    FarmAutoRespawn = true,
    FarmWaitAfterDeath = 2.0,
    InfJump = false,
}

local farmThread, farmReturnCF, farmWasRunning
local flyBV, flyConn, infJumpConn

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

local Window = RapyScript:CreateWindow({
    Name = "RapyScript",
    LoadingTitle = "RapyScript",
    LoadingSubtitle = "BABFT BASE",
    KeySystem = false,
})

-- ФАРМ
local FarmTab = Window:CreateTab("Фарм", 4483362458)
local farmStatus = FarmTab:CreateLabel("Статус: выключен")
local farmStats  = FarmTab:CreateLabel("Забегов: 0")

FarmTab:CreateToggle({Name = "Автофарм", CurrentValue = false, Flag = "FarmToggle",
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

FarmTab:CreateSlider({Name = "Задержка между стадиями", Range = {0.1, 1.0}, Increment = 0.05, Suffix = " сек", CurrentValue = 0.25, Flag = "FarmStageDelay", Callback = function(v) S.FarmStageDelay = v end})
FarmTab:CreateSlider({Name = "Задержка после сундука", Range = {0.5, 3.0}, Increment = 0.1, Suffix = " сек", CurrentValue = 1.0, Flag = "FarmChestDelay", Callback = function(v) S.FarmChestDelay = v end})
FarmTab:CreateSlider({Name = "Ожидание после смерти", Range = {1.0, 5.0}, Increment = 0.5, Suffix = " сек", CurrentValue = 2.0, Flag = "FarmWaitAfterDeath", Callback = function(v) S.FarmWaitAfterDeath = v end})
FarmTab:CreateToggle({Name = "Авто-респавн", CurrentValue = true, Flag = "FarmAutoRespawnToggle", Callback = function(v) S.FarmAutoRespawn = v end})
FarmTab:CreateButton({Name = "Сбросить статистику", Callback = function() S.FarmRuns = 0; farmStats:Set("Забегов: 0") end})

-- ДВИЖЕНИЕ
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
    TpTab:CreateButton({Name = name .. " база", Callback = function()
        if tpToCFrameSafe(cf) then RapyScript:Notify({Title = "RapyScript", Content = "ТП: " .. name, Duration = 2}) end
    end})
end

local function tpToPlace(name, placeId)
    task.spawn(function()
        local ok = pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        RapyScript:Notify({Title = "RapyScript", Content = ok and ("ТП: " .. name) or ("Не удалось: " .. name), Duration = 3})
    end)
end
TpTab:CreateButton({Name = "Spider (The Test Place)", Callback = function() tpToPlace("The Test Place", 1930665568) end})
TpTab:CreateButton({Name = "Winter (Winter Place)", Callback = function() tpToPlace("Winter Place", 1930866268) end})
TpTab:CreateButton({Name = "Inner Cloud", Callback = function() tpToPlace("Inner Cloud", 1930863474) end})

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

RunService.RenderStepped:Connect(function()
    if S.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    if S.Speed and LocalPlayer.Character then local hum = getHumanoid(); if hum then hum.WalkSpeed = S.WalkSpeed end end
    if S.AntiVoid and LocalPlayer.Character then local hrp = getHRP(); if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z) end end
end)

RapyScript:Notify({Title = "RapyScript", Content = "База загружена (без обновлений)", Duration = 5})-- RapyScript | BABFT BASE
local RapyScript = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

local S = {
    Fly = false, FlySpeed = 50,
    Speed = false, WalkSpeed = 16,
    NoClip = false,
    GodMode = false,
    WaterGod = false,
    AntiVoid = true,
    Farm = false,
    FarmRuns = 0,
    FarmStageDelay = 0.25,
    FarmChestDelay = 1.0,
    FarmAutoRespawn = true,
    FarmWaitAfterDeath = 2.0,
    InfJump = false,
}

local farmThread, farmReturnCF, farmWasRunning
local flyBV, flyConn, infJumpConn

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

local Window = RapyScript:CreateWindow({
    Name = "RapyScript",
    LoadingTitle = "RapyScript",
    LoadingSubtitle = "BABFT BASE",
    KeySystem = false,
})

-- ФАРМ
local FarmTab = Window:CreateTab("Фарм", 4483362458)
local farmStatus = FarmTab:CreateLabel("Статус: выключен")
local farmStats  = FarmTab:CreateLabel("Забегов: 0")

FarmTab:CreateToggle({Name = "Автофарм", CurrentValue = false, Flag = "FarmToggle",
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

FarmTab:CreateSlider({Name = "Задержка между стадиями", Range = {0.1, 1.0}, Increment = 0.05, Suffix = " сек", CurrentValue = 0.25, Flag = "FarmStageDelay", Callback = function(v) S.FarmStageDelay = v end})
FarmTab:CreateSlider({Name = "Задержка после сундука", Range = {0.5, 3.0}, Increment = 0.1, Suffix = " сек", CurrentValue = 1.0, Flag = "FarmChestDelay", Callback = function(v) S.FarmChestDelay = v end})
FarmTab:CreateSlider({Name = "Ожидание после смерти", Range = {1.0, 5.0}, Increment = 0.5, Suffix = " сек", CurrentValue = 2.0, Flag = "FarmWaitAfterDeath", Callback = function(v) S.FarmWaitAfterDeath = v end})
FarmTab:CreateToggle({Name = "Авто-респавн", CurrentValue = true, Flag = "FarmAutoRespawnToggle", Callback = function(v) S.FarmAutoRespawn = v end})
FarmTab:CreateButton({Name = "Сбросить статистику", Callback = function() S.FarmRuns = 0; farmStats:Set("Забегов: 0") end})

-- ДВИЖЕНИЕ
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
    TpTab:CreateButton({Name = name .. " база", Callback = function()
        if tpToCFrameSafe(cf) then RapyScript:Notify({Title = "RapyScript", Content = "ТП: " .. name, Duration = 2}) end
    end})
end

local function tpToPlace(name, placeId)
    task.spawn(function()
        local ok = pcall(function() TeleportService:Teleport(placeId, LocalPlayer) end)
        RapyScript:Notify({Title = "RapyScript", Content = ok and ("ТП: " .. name) or ("Не удалось: " .. name), Duration = 3})
    end)
end
TpTab:CreateButton({Name = "Spider (The Test Place)", Callback = function() tpToPlace("The Test Place", 1930665568) end})
TpTab:CreateButton({Name = "Winter (Winter Place)", Callback = function() tpToPlace("Winter Place", 1930866268) end})
TpTab:CreateButton({Name = "Inner Cloud", Callback = function() tpToPlace("Inner Cloud", 1930863474) end})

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

RunService.RenderStepped:Connect(function()
    if S.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    if S.Speed and LocalPlayer.Character then local hum = getHumanoid(); if hum then hum.WalkSpeed = S.WalkSpeed end end
    if S.AntiVoid and LocalPlayer.Character then local hrp = getHRP(); if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z) end end
end)

RapyScript:Notify({Title = "RapyScript", Content = "База загружена (без обновлений)", Duration = 5})
