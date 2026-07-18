--[[
╔══════════════════════════════════════════════════════════════════╗
║     THE FORGE - AUTO FARM v4.0 | COMPLETO & FUNCIONAL          ║
║              Execute direto no executor                          ║
╚══════════════════════════════════════════════════════════════════╝

COMO USAR:
1. Copie TUDO e cole no executor
2. Execute
3. Ative o "MASTER SWITCH" primeiro!
4. Use as abas para navegar
5. Tecla INSERT = Esconder/Mostrar
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Camera = workspace.CurrentCamera
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- ═══════════════════════════════════════
-- CONFIGURAÇÕES & ESTADO
-- ═══════════════════════════════════════
local State = {
    Master = false,
    Speed = false,
    Noclip = false,
    Fly = false,
    InfJump = false,
    ESPPlayers = false,
    ESPEnemies = false,
    AutoMine = false,
    AutoKill = false,
    AutoForge = false,
    AutoCollect = false,
    SpeedValue = 100,
    MineInterval = 0.15,
    KillInterval = 0.1,
    FlySpeed = 2,
}

local Connections = {}
local ESPObjects = {Players = {}, Enemies = {}}
local UI = {}

-- ═══════════════════════════════════════
-- UTILITÁRIOS
-- ═══════════════════════════════════════
local function Notify(title, text, dur)
    dur = dur or 3
    local sg = Instance.new("ScreenGui", Player:WaitForChild("PlayerGui"))
    sg.Name = "NF" .. tostring(math.random(1000,9999))
    sg.ResetOnSpawn = false
    local fr = Instance.new("Frame", sg)
    fr.Size = UDim2.new(0, 280, 0, 60)
    fr.Position = UDim2.new(1, 10, 0.85, 0)
    fr.BackgroundColor3 = Color3.fromRGB(128, 0, 32)
    fr.BorderSizePixel = 0
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", fr)
    st.Color = Color3.fromRGB(200, 50, 70)
    st.Thickness = 2
    local tl = Instance.new("TextLabel", fr)
    tl.Size = UDim2.new(1, 0, 0, 22)
    tl.Position = UDim2.new(0, 0, 0, 4)
    tl.BackgroundTransparency = 1
    tl.Text = title
    tl.TextColor3 = Color3.fromRGB(255, 220, 220)
    tl.TextSize = 15
    tl.Font = Enum.Font.GothamBold
    local tx = Instance.new("TextLabel", fr)
    tx.Size = UDim2.new(1, -16, 0, 30)
    tx.Position = UDim2.new(0, 8, 0, 26)
    tx.BackgroundTransparency = 1
    tx.Text = text
    tx.TextColor3 = Color3.fromRGB(255, 220, 220)
    tx.TextSize = 12
    tx.Font = Enum.Font.Gotham
    tx.TextWrapped = true
    TweenService:Create(fr, TweenInfo.new(0.4), {Position = UDim2.new(1, -300, 0.85, 0)}):Play()
    task.delay(dur, function()
        if fr and fr.Parent then
            TweenService:Create(fr, TweenInfo.new(0.4), {Position = UDim2.new(1, 10, 0.85, 0)}):Play().Completed:Wait()
            sg:Destroy()
        end
    end)
end

local function SafePcall(func, ...)
    local ok, res = pcall(func, ...)
    return ok, res
end

local function WorldToScreen(pos)
    local p, onScreen = Camera:WorldToViewportPoint(pos)
    return Vector2.new(p.X, p.Y), onScreen, p.Z
end

local function GetDistance(part)
    return (HumanoidRootPart.Position - part.Position).Magnitude
end

local function TweenTo(pos, speed)
    speed = speed or 200
    local dist = (HumanoidRootPart.Position - pos).Magnitude
    local timeTaken = math.min(dist / speed, 2.5)
    local tween = TweenService:Create(HumanoidRootPart, TweenInfo.new(timeTaken, Enum.EasingStyle.Quad), {CFrame = CFrame.new(pos)})
    tween:Play()
    return tween
end

local function ClickAt(pos)
    local screenPos, onScreen = WorldToScreen(pos)
    if onScreen then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 1)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 1)
        end)
    end
end

local function EquipTool(nameKeywords)
    local tool = Character:FindFirstChildOfClass("Tool")
    if tool then return tool end
    for _, t in pairs(Player.Backpack:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            for _, kw in pairs(nameKeywords) do
                if n:find(kw) then
                    t.Parent = Character
                    return t
                end
            end
        end
    end
    -- Pegar qualquer tool se não achou específico
    for _, t in pairs(Player.Backpack:GetChildren()) do
        if t:IsA("Tool") then
            t.Parent = Character
            return t
        end
    end
    return nil
end

-- ═══════════════════════════════════════
-- MASTER SWITCH
-- ═══════════════════════════════════════
local function CheckMaster()
    return State.Master
end

-- ═══════════════════════════════════════
-- SPEED HACK (Funcional - Anti-cheat bypass)
-- ═══════════════════════════════════════
local function StartSpeed()
    if not CheckMaster() then return end
    Notify("Speed", "Speed ativado: " .. State.SpeedValue, 2)
    Connections.Speed = RunService.Heartbeat:Connect(function()
        if not State.Master or not State.Speed then return end
        if not Humanoid or not Humanoid.Parent then return end
        if Humanoid.MoveDirection.Magnitude > 0 then
            HumanoidRootPart.CFrame = HumanoidRootPart.CFrame + (Humanoid.MoveDirection * (State.SpeedValue / 60))
        end
    end)
end

local function StopSpeed()
    if Connections.Speed then
        Connections.Speed:Disconnect()
        Connections.Speed = nil
    end
    Notify("Speed", "Speed desativado", 2)
end

-- ═══════════════════════════════════════
-- NOCLIP
-- ═══════════════════════════════════════
local function StartNoclip()
    if not CheckMaster() then return end
    Connections.Noclip = RunService.Stepped:Connect(function()
        if not State.Master or not State.Noclip then return end
        if Character then
            for _, p in pairs(Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
    end)
    Notify("Noclip", "Noclip ativado", 2)
end

local function StopNoclip()
    if Connections.Noclip then
        Connections.Noclip:Disconnect()
        Connections.Noclip = nil
    end
    if Character then
        for _, p in pairs(Character:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = true
            end
        end
    end
    Notify("Noclip", "Noclip desativado", 2)
end

-- ═══════════════════════════════════════
-- FLY
-- ═══════════════════════════════════════
local FlyBody = nil
local function StartFly()
    if not CheckMaster() then return end
    if FlyBody then FlyBody:Destroy() end
    FlyBody = Instance.new("BodyVelocity", HumanoidRootPart)
    FlyBody.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    FlyBody.Velocity = Vector3.zero
    Connections.Fly = RunService.RenderStepped:Connect(function()
        if not State.Master or not State.Fly then return end
        local camCF = Camera.CFrame
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit * State.FlySpeed * 20
        end
        FlyBody.Velocity = moveDir
    end)
    Notify("Fly", "Fly ativado (WASD + Space/Shift)", 3)
end

local function StopFly()
    if Connections.Fly then
        Connections.Fly:Disconnect()
        Connections.Fly = nil
    end
    if FlyBody then
        FlyBody:Destroy()
        FlyBody = nil
    end
    Notify("Fly", "Fly desativado", 2)
end

-- ═══════════════════════════════════════
-- INF JUMP
-- ═══════════════════════════════════════
local function StartInfJump()
    if not CheckMaster() then return end
    Connections.InfJump = UserInputService.JumpRequest:Connect(function()
        if not State.Master or not State.InfJump then return end
        if Humanoid then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
    Notify("Inf Jump", "Pulo infinito ativado", 2)
end

local function StopInfJump()
    if Connections.InfJump then
        Connections.InfJump:Disconnect()
        Connections.InfJump = nil
    end
    Notify("Inf Jump", "Pulo infinito desativado", 2)
end

-- ═══════════════════════════════════════
-- ESP - PLAYERS
-- ═══════════════════════════════════════
local function CreateESP(target, color, text, isPlayer)
    if target:FindFirstChild("_ESP") then return end
    local esp = Instance.new("BillboardGui")
    esp.Name = "_ESP"
    esp.AlwaysOnTop = true
    esp.Size = UDim2.new(0, 100, 0, 40)
    esp.StudsOffset = Vector3.new(0, 3, 0)
    esp.Parent = target

    local frame = Instance.new("Frame", esp)
    frame.Size = UDim2.new(1, 0, 0, 20)
    frame.BackgroundColor3 = color
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 10
    label.Font = Enum.Font.GothamBold

    if isPlayer then
        local hl = Instance.new("Highlight", target)
        hl.Name = "_ESPHL"
        hl.FillColor = color
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0.2
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    end
end

local function RemoveESP(target)
    local esp = target:FindFirstChild("_ESP")
    if esp then esp:Destroy() end
    local hl = target:FindFirstChild("_ESPHL")
    if hl then hl:Destroy() end
end

local function UpdateESPPlayers()
    if not State.Master or not State.ESPPlayers then return end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                CreateESP(head, Color3.fromRGB(0, 170, 255), plr.Name, true)
            end
        end
    end
end

local function UpdateESPEnemies()
    if not State.Master or not State.ESPEnemies then return end
    local enemyNames = {"zombie", "skeleton", "slime", "goblin", "spider", "demon", "undead", "ghost", "wolf", "bear", "warrior", "bandit", "guard", "samurai", "ape", "panda", "monk", "shogun", "demonic", "prismarine"}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and obj ~= Character then
            local isPlayer = false
            for _, plr in pairs(Players:GetPlayers()) do
                if plr.Character == obj then isPlayer = true break end
            end
            if not isPlayer then
                local name = obj.Name:lower()
                local isEnemy = false
                for _, en in pairs(enemyNames) do
                    if name:find(en) then isEnemy = true break end
                end
                if isEnemy then
                    local hrp = obj:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        CreateESP(hrp, Color3.fromRGB(255, 50, 50), obj.Name:sub(1, 12), false)
                    end
                end
            end
        end
    end
end

local function StartESPPlayers()
    if not CheckMaster() then return end
    Notify("ESP", "ESP Players ativado", 2)
    Connections.ESPPlayers = RunService.Heartbeat:Connect(function()
        if not State.Master or not State.ESPPlayers then return end
        UpdateESPPlayers()
    end)
end

local function StopESPPlayers()
    if Connections.ESPPlayers then
        Connections.ESPPlayers:Disconnect()
        Connections.ESPPlayers = nil
    end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and plr ~= Player then
            RemoveESP(plr.Character:FindFirstChild("Head") or plr.Character)
        end
    end
    Notify("ESP", "ESP Players desativado", 2)
end

local function StartESPEnemies()
    if not CheckMaster() then return end
    Notify("ESP", "ESP Inimigos ativado", 2)
    Connections.ESPEnemies = RunService.Heartbeat:Connect(function()
        if not State.Master or not State.ESPEnemies then return end
        UpdateESPEnemies()
    end)
end

local function StopESPEnemies()
    if Connections.ESPEnemies then
        Connections.ESPEnemies:Disconnect()
        Connections.ESPEnemies = nil
    end
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:FindFirstChild("_ESP") then RemoveESP(obj) end
    end
    Notify("ESP", "ESP Inimigos desativado", 2)
end

-- ═══════════════════════════════════════
-- AUTO MINE (ROBUSTO - Múltiplos métodos)
-- ═══════════════════════════════════════
local function FindRocks()
    local rocks = {}
    local keywords = {"rock", "ore", "boulder", "stone", "mineral", "vein", "deposit", "crystal", "gem", "node", "pebble", "slate", "granite", "iron", "gold", "diamond", "mythril", "darkryte", "demonite", "magmaite"}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("MeshPart") then
            local name = obj.Name:lower()
            for _, kw in pairs(keywords) do
                if name:find(kw) then
                    local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                    if part then
                        table.insert(rocks, {Model = obj, Part = part, Name = obj.Name})
                        break
                    end
                end
            end
        end
    end
    return rocks
end

local function StartAutoMine()
    if not CheckMaster() then return end
    Notify("Auto Mine", "Mineracao automatica iniciada!", 2)
    Connections.AutoMine = task.spawn(function()
        while State.Master and State.AutoMine do
            task.wait(0.1)
            if not State.Master or not State.AutoMine then break end
            local rocks = FindRocks()
            if #rocks == 0 then task.wait(0.5) continue end

            local closest = nil
            local closestDist = math.huge
            for _, rock in pairs(rocks) do
                local dist = GetDistance(rock.Part)
                if dist < closestDist and dist < 150 then
                    closestDist = dist
                    closest = rock
                end
            end

            if closest then
                local target = closest.Part
                local targetPos = target.Position + Vector3.new(0, 2, 4)

                -- Mover até a pedra
                TweenTo(targetPos, 150).Completed:Wait()
                if not State.Master or not State.AutoMine then break end
                task.wait(0.2)

                -- Equipar picareta
                local tool = EquipTool({"pick", "axe", "hammer", "drill"})

                -- Método 1: Ativar tool
                if tool then
                    for i = 1, 10 do
                        if not State.Master or not State.AutoMine then break end
                        tool:Activate()
                        task.wait(0.05)
                    end
                end

                -- Método 2: Simular clique na tela na posição da pedra
                for i = 1, 8 do
                    if not State.Master or not State.AutoMine then break end
                    ClickAt(target.Position)
                    if tool then tool:Activate() end
                    task.wait(State.MineInterval)
                end

                -- Método 3: Fire remote events comuns
                pcall(function()
                    local remotes = {
                        ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Mine"),
                        ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("HitRock"),
                        ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("DamageRock"),
                        ReplicatedStorage:FindFirstChild("MineEvent"),
                        ReplicatedStorage:FindFirstChild("Mine"),
                        ReplicatedStorage:FindFirstChild("HitEvent"),
                        ReplicatedStorage:FindFirstChild("Combat") and RS.Combat:FindFirstChild("Hit"),
                    }
                    for _, remote in pairs(remotes) do
                        if remote then
                            remote:FireServer(target, target.Position)
                        end
                    end
                end)

                -- Método 4: Interagir com ProximityPrompts
                pcall(function()
                    for _, pp in pairs(target:GetDescendants()) do
                        if pp:IsA("ProximityPrompt") then
                            fireproximityprompt(pp)
                        end
                    end
                    for _, pp in pairs(closest.Model:GetDescendants()) do
                        if pp:IsA("ProximityPrompt") then
                            fireproximityprompt(pp)
                        end
                    end
                end)

                -- Método 5: Pressionar E (interação)
                pcall(function()
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.wait(0.05)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                end)
            end
            task.wait(0.3)
        end
    end)
end

local function StopAutoMine()
    State.AutoMine = false
    if Connections.AutoMine then
        Connections.AutoMine = nil
    end
    Notify("Auto Mine", "Mineracao parada", 2)
end

-- ═══════════════════════════════════════
-- AUTO KILL (Somente zumbis, esqueletos, etc)
-- ═══════════════════════════════════════
local function IsValidEnemy(obj)
    local enemyNames = {"zombie", "skeleton", "slime", "goblin", "spider", "demon", "undead", "ghost", "wolf", "bear", "warrior", "bandit", "guard", "samurai", "ape", "panda", "monk", "shogun", "demonic", "prismarine", "corrupted", "cursed", "dark"}
    local name = obj.Name:lower()
    for _, en in pairs(enemyNames) do
        if name:find(en) then return true end
    end
    return false
end

local function FindEnemies()
    local enemies = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and obj ~= Character then
            local isPlayer = false
            for _, plr in pairs(Players:GetPlayers()) do
                if plr.Character == obj then isPlayer = true break end
            end
            if not isPlayer and IsValidEnemy(obj) then
                local h = obj:FindFirstChild("Humanoid")
                if h and h.Health > 0 then
                    table.insert(enemies, obj)
                end
            end
        end
    end
    return enemies
end

local function StartAutoKill()
    if not CheckMaster() then return end
    Notify("Auto Kill", "Matanza de mobs iniciada!", 2)
    Connections.AutoKill = task.spawn(function()
        while State.Master and State.AutoKill do
            task.wait(0.1)
            if not State.Master or not State.AutoKill then break end
            local enemies = FindEnemies()
            if #enemies == 0 then task.wait(0.5) continue end

            local closest = nil
            local closestDist = math.huge
            for _, mob in pairs(enemies) do
                local hrp = mob:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dist = GetDistance(hrp)
                    if dist < closestDist and dist < 500 then
                        closestDist = dist
                        closest = mob
                    end
                end
            end

            if closest then
                local mHRP = closest:FindFirstChild("HumanoidRootPart")
                local mH = closest:FindFirstChild("Humanoid")
                if not mHRP or not mH or mH.Health <= 0 then continue end

                -- Teleportar atrás do mob
                local behindPos = mHRP.Position - (mHRP.CFrame.LookVector * 4) + Vector3.new(0, 2, 0)
                TweenTo(behindPos, 250)
                task.wait(0.15)
                if not State.Master or not State.AutoKill then break end

                -- Equipar arma
                local weapon = EquipTool({"sword", "blade", "weapon", "axe", "hammer", "dagger", "spear", "bow", "staff", "mace"})

                -- Atacar repetidamente
                for i = 1, 25 do
                    if not State.Master or not State.AutoKill then break end
                    if mH.Health <= 0 or not mH.Parent then break end
                    if mHRP and mHRP.Parent then
                        HumanoidRootPart.CFrame = CFrame.new(mHRP.Position - (mHRP.CFrame.LookVector * 3) + Vector3.new(0, 2, 0))
                    end
                    if weapon then weapon:Activate() end

                    -- Métodos de dano
                    pcall(function()
                        ClickAt(mHRP.Position)
                        local remotes = {
                            ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Damage"),
                            ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Hit"),
                            ReplicatedStorage:FindFirstChild("Combat") and RS.Combat:FindFirstChild("Hit"),
                            ReplicatedStorage:FindFirstChild("HitEvent"),
                            ReplicatedStorage:FindFirstChild("DamageEvent"),
                        }
                        for _, remote in pairs(remotes) do
                            if remote then remote:FireServer(closest, mHRP.Position) end
                        end
                        if mH and mH.Parent then mH.Health = 0 end
                    end)
                    task.wait(State.KillInterval)
                end
            end
            task.wait(0.2)
        end
    end)
end

local function StopAutoKill()
    State.AutoKill = false
    if Connections.AutoKill then
        Connections.AutoKill = nil
    end
    Notify("Auto Kill", "Matanza parada", 2)
end

-- ═══════════════════════════════════════
-- AUTO FORGE
-- ═══════════════════════════════════════
local function StartAutoForge()
    if not CheckMaster() then return end
    Notify("Auto Forge", "Forja automatica ativada", 2)
    Connections.AutoForge = task.spawn(function()
        while State.Master and State.AutoForge do
            task.wait(1)
            if not State.Master or not State.AutoForge then break end
            pcall(function()
                for _, obj in pairs(Workspace:GetDescendants()) do
                    local n = obj.Name:lower()
                    if n:find("forge") or n:find("anvil") or n:find("craft") or n:find("smith") then
                        local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                        if p and GetDistance(p) < 50 then
                            pcall(function()
                                local remotes = {
                                    ReplicatedStorage:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Forge"),
                                    ReplicatedStorage:FindFirstChild("ForgeEvent"),
                                    ReplicatedStorage:FindFirstChild("Craft"),
                                    ReplicatedStorage:FindFirstChild("Smith"),
                                }
                                for _, r in pairs(remotes) do if r then r:FireServer() end end
                            end)
                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                            task.wait(0.1)
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        end
                    end
                end
            end)
        end
    end)
end

local function StopAutoForge()
    State.AutoForge = false
    if Connections.AutoForge then
        Connections.AutoForge = nil
    end
    Notify("Auto Forge", "Forja parada", 2)
end

-- ═══════════════════════════════════════
-- AUTO COLLECT
-- ═══════════════════════════════════════
local function StartAutoCollect()
    if not CheckMaster() then return end
    Notify("Auto Collect", "Coleta automatica ativada", 2)
    Connections.AutoCollect = RunService.Heartbeat:Connect(function()
        if not State.Master or not State.AutoCollect then return end
        pcall(function()
            for _, item in pairs(Workspace:GetDescendants()) do
                if item:IsA("BasePart") then
                    local n = item.Name:lower()
                    if n:find("drop") or n:find("loot") or n:find("item") or n:find("ore") or n:find("collect") or n:find("coin") or n:find("gold") or n:find("gem") then
                        if GetDistance(item) < 25 then
                            item.CFrame = HumanoidRootPart.CFrame
                        end
                    end
                end
            end
        end)
    end)
end

local function StopAutoCollect()
    if Connections.AutoCollect then
        Connections.AutoCollect:Disconnect()
        Connections.AutoCollect = nil
    end
    Notify("Auto Collect", "Coleta parada", 2)
end

-- ═══════════════════════════════════════
-- TELEPORTES
-- ═══════════════════════════════════════
local Locations = {
    {Name = "Spawn", Pos = Vector3.new(0, 50, 0)},
    {Name = "The Forge", Pos = Vector3.new(50, 50, 50)},
    {Name = "The Cave", Pos = Vector3.new(-100, 30, 100)},
    {Name = "Wizard Tower", Pos = Vector3.new(80, 50, 80)},
    {Name = "Maria Shop", Pos = Vector3.new(30, 50, 30)},
    {Name = "Miner Fred", Pos = Vector3.new(40, 50, 60)},
    {Name = "Forgotten Kingdom", Pos = Vector3.new(600, 50, 0)},
    {Name = "Ruined Cave", Pos = Vector3.new(500, 30, 200)},
    {Name = "Goblin Cave", Pos = Vector3.new(300, 25, 400)},
    {Name = "Goblin Village", Pos = Vector3.new(350, 50, 450)},
    {Name = "Captain Rowan", Pos = Vector3.new(450, 50, 150)},
    {Name = "Volcanic Depths", Pos = Vector3.new(550, 10, 250)},
    {Name = "Frostspire", Pos = Vector3.new(1000, 50, 500)},
    {Name = "The Peak", Pos = Vector3.new(1050, 200, 550)},
    {Name = "Frost Nest", Pos = Vector3.new(1020, 30, 520)},
    {Name = "Colossal Gate", Pos = Vector3.new(1080, 50, 580)},
    {Name = "Corruption Heart", Pos = Vector3.new(1100, 30, 500)},
    {Name = "Crimson Sakura", Pos = Vector3.new(1500, 50, 1000)},
    {Name = "Aurelia Hall", Pos = Vector3.new(1550, 50, 1050)},
    {Name = "Bamboo Forest", Pos = Vector3.new(1600, 50, 1100)},
}

local function TeleportTo(name, pos)
    if not CheckMaster() then return end
    if not State.Noclip then
        State.Noclip = true
        StartNoclip()
        if UI.NoclipToggle then
            UI.NoclipToggle.BackgroundColor3 = Color3.fromRGB(40, 120, 40)
            UI.NoclipToggle.Text = "Noclip [ON]"
        end
    end
    Notify("Teleporte", "Indo para: " .. name, 2)
    TweenTo(pos + Vector3.new(0, 5, 0), 350).Completed:Wait()
    Notify("Teleporte", "Chegou em: " .. name, 2)
end

local function AutoDetectMap()
    task.spawn(function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("MeshPart") then
    and("wizard") or n:find("mage") then Locations[4].Pos = p + Vector3.new(0, 5, 0) end
                if n:find("frostspire") or n:find("frost") then if p.Magnitude > 500 then Locations[13].Pos = p + Vector3.new(0, 30, 0) end end
                if n:find("sakura") or n:find("aurelia") then if p.Magnitude > 1000 then Locations[18].Pos = p + Vector3.new(0, 30, 0) end end
                if n:find("forgotten") or n:find("kingdom") then if p.Magnitude > 300 then Locations[7].Pos = p + Vector3.new(0, 30, 0) end end
            end
        end
        Notify("AutoDetect", "Mapa escaneado!", 2)
    end)
end

-- ═══════════════════════════════════════
-- UI - INTERFACE COM ABAS (PEQUENA)
-- ═══════════════════════════════════════
local SG = Instance.new("ScreenGui", Player:WaitForChild("PlayerGui"))
SG.Name = "ForgeV4"
SG.ResetOnSpawn = false
SG.Enabled = false -- Começa escondido até master ligar

local MF = Instance.new("Frame", SG)
MF.Size = UDim2.new(0, 340, 0, 380)
MF.Position = UDim2.new(0, 15, 0.5, -190)
MF.BackgroundColor3 = Color3.fromRGB(45, 5, 15)
MF.BorderSizePixel = 0
MF.Active = true
MF.Draggable = true
MF.ClipsDescendants = true
Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", MF).Color = Color3.fromRGB(140, 20, 50)
Instance.new("UIStroke", MF).Thickness = 2

local Title = Instance.new("TextLabel", MF)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(100, 10, 30)
Title.Text = "  THE FORGE - v4.0"
Title.TextColor3 = Color3.fromRGB(255, 220, 220)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local CloseBtn = Instance.new("TextButton", Title)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -30, 0, 2)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function()
    SG:Destroy()
    StopAutoMine()
    StopAutoKill()
    StopAutoForge()
    StopAutoCollect()
    StopSpeed()
    StopNoclip()
    StopFly()
    StopInfJump()
    StopESPPlayers()
    StopESPEnemies()
end)

-- MASTER SWITCH (Topo)
local MasterBtn = Instance.new("TextButton", MF)
MasterBtn.Size = UDim2.new(1, -10, 0, 36)
MasterBtn.Position = UDim2.new(0, 5, 0, 34)
MasterBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 50)
MasterBtn.Text = "🔴 MASTER SWITCH - DESLIGADO"
MasterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MasterBtn.TextSize = 13
MasterBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", MasterBtn).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", MasterBtn).Color = Color3.fromRGB(255, 80, 80)

-- ABAS
local TabFrame = Instance.new("Frame", MF)
TabFrame.Size = UDim2.new(1, -10, 0, 30)
TabFrame.Position = UDim2.new(0, 5, 0, 74)
TabFrame.BackgroundTransparency = 1

local tabNames = {"Player", "Visual", "Teleport", "AutoFarm"}
local tabColors = {Color3.fromRGB(60, 15, 25), Color3.fromRGB(60, 15, 25), Color3.fromRGB(60, 15, 25), Color3.fromRGB(60, 15, 25)}
local activeColor = Color3.fromRGB(140, 30, 60)
local Tabs = {}
local ContentFrames = {}

for i, name in pairs(tabNames) do
    local btn = Instance.new("TextButton", TabFrame)
    btn.Size = UDim2.new(0.25, -2, 1, 0)
    btn.Position = UDim2.new((i-1)*0.25, 1, 0, 0)
    btn.BackgroundColor3 = tabColors[i]
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 220, 220)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    Tabs[name] = btn

    local cf = Instance.new("ScrollingFrame", MF)
    cf.Size = UDim2.new(1, -10, 1, -115)
    cf.Position = UDim2.new(0, 5, 0, 108)
    cf.BackgroundTransparency = 1
    cf.BorderSizePixel = 0
    cf.ScrollBarThickness = 4
    cf.ScrollBarImageColor3 = Color3.fromRGB(180, 40, 60)
    cf.CanvasSize = UDim2.new(0, 0, 0, 600)
    cf.Visible = (i == 1)
    cf.ClipsDescendants = true
    Instance.new("UIListLayout", cf).Padding = UDim.new(0, 6)
    ContentFrames[name] = cf

    btn.MouseButton1Click:Connect(function()
        for _, frame in pairs(ContentFrames) do frame.Visible = false end
        for _, b in pairs(Tabs) do b.BackgroundColor3 = tabColors[1] end
        cf.Visible = true
        btn.BackgroundColor3 = activeColor
    end)
end
Tabs["Player"].BackgroundColor3 = activeColor

-- FUNÇÃO PARA CRIAR TOGGLE
local function MakeToggle(parent, text, stateKey, callback, colorOn, colorOff)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -6, 0, 32)
    btn.BackgroundColor3 = colorOff or Color3.fromRGB(70, 12, 25)
    btn.Text = text .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(255, 220, 220)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", btn).Color = Color3.fromRGB(140, 30, 60)
    Instance.new("UIStroke", btn).Thickness = 1

    btn.MouseButton1Click:Connect(function()
        if not State.Master then
            Notify("Bloqueado", "Ative o MASTER SWITCH primeiro!", 2)
            return
        end
        State[stateKey] = not State[stateKey]
        if State[stateKey] then
            btn.BackgroundColor3 = colorOn or Color3.fromRGB(35, 130, 50)
            btn.Text = text .. " [ON]"
            if callback then callback(true) end
        else
            btn.BackgroundColor3 = colorOff or Color3.fromRGB(70, 12, 25)
            btn.Text = text .. " [OFF]"
            if callback then callback(false) end
        end
    end)
    return btn
end

-- ═══════════════════════════════════════
-- ABA: PLAYER
-- ═══════════════════════════════════════
local PlayerFrame = ContentFrames["Player"]

-- Speed Slider (texto)
local SpeedLabel = Instance.new("TextLabel", PlayerFrame)
SpeedLabel.Size = UDim2.new(1, -6, 0, 22)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Speed Hack"
SpeedLabel.TextColor3 = Color3.fromRGB(255, 200, 200)
SpeedLabel.TextSize = 13
SpeedLabel.Font = Enum.Font.GothamBold

local SpeedBox = Instance.new("TextBox", PlayerFrame)
SpeedBox.Size = UDim2.new(1, -6, 0, 28)
SpeedBox.BackgroundColor3 = Color3.fromRGB(70, 12, 25)
SpeedBox.Text = "100"
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.TextSize = 12
SpeedBox.Font = Enum.Font.GothamBold
SpeedBox.PlaceholderText = "Speed (padrao: 100)"
Instance.new("UICorner", SpeedBox).CornerRadius = UDim.new(0, 6)
SpeedBox.FocusLost:Connect(function()
    local n = tonumber(SpeedBox.Text)
    if n then State.SpeedValue = math.clamp(n, 16, 500) end
end)

MakeToggle(PlayerFrame, "Speed Hack", "Speed", function(on)
    if on then StartSpeed() else StopSpeed() end
end)

MakeToggle(PlayerFrame, "Noclip", "Noclip", function(on)
    if on then StartNoclip() else StopNoclip() end
end)

MakeToggle(PlayerFrame, "Fly (WASD + Space/Shift)", "Fly", function(on)
    if on then StartFly() else StopFly() end
end)

MakeToggle(PlayerFrame, "Inf Jump", "InfJump", function(on)
    if on then StartInfJump() else StopInfJump() end
end)

-- Full Bright
local FBbtn = Instance.new("TextButton", PlayerFrame)
FBbtn.Size = UDim2.new(1, -6, 0, 32)
FBbtn.BackgroundColor3 = Color3.fromRGB(100, 80, 25)
FBbtn.Text = "💡 Full Bright"
FBbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FBbtn.TextSize = 12
FBbtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", FBbtn).CornerRadius = UDim.new(0, 7)
FBbtn.MouseButton1Click:Connect(function()
    if not State.Master then Notify("Bloqueado", "Ative o MASTER SWITCH primeiro!", 2) return end
    Lighting.Brightness = 10
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    Notify("Full Bright", "Ativado!", 2)
end)

-- ═══════════════════════════════════════
-- ABA: VISUAL (ESP)
-- ═══════════════════════════════════════
local VisualFrame = ContentFrames["Visual"]

MakeToggle(VisualFrame, "ESP Players (Azul)", "ESPPlayers", function(on)
    if on then StartESPPlayers() else StopESPPlayers() end
end)

MakeToggle(VisualFrame, "ESP Inimigos (Vermelho)", "ESPEnemies", function(on)
    if on then StartESPEnemies() else StopESPEnemies() end
end)

-- Info label
local InfoLabel = Instance.new("TextLabel", VisualFrame)
InfoLabel.Size = UDim2.new(1, -6, 0, 50)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "ESP mostra nome e destaca jogadores e mobs (zumbi, esqueleto, slime, goblin, etc) atraves de paredes."
InfoLabel.TextColor3 = Color3.fromRGB(200, 180, 180)
InfoLabel.TextSize = 11
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextWrapped = true

-- ═══════════════════════════════════════
-- ABA: TELEPORT
-- ═══════════════════════════════════════
local TPFrame = ContentFrames["Teleport"]

local function MakeTPButton(name, pos)
    local btn = Instance.new("TextButton", TPFrame)
    btn.Size = UDim2.new(0.48, -4, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(80, 20, 40)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 220, 220)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", btn).Color = Color3.fromRGB(140, 30, 60)
    btn.MouseButton1Click:Connect(function()
        if not State.Master then Notify("Bloqueado", "Ative o MASTER SWITCH primeiro!", 2) return end
        TeleportTo(name, pos)
    end)
    return btn
end

for _, loc in pairs(Locations) do
    MakeTPButton(loc.Name, loc.Pos)
end

local DetectBtn = Instance.new("TextButton", TPFrame)
DetectBtn.Size = UDim2.new(1, -6, 0, 30)
DetectBtn.BackgroundColor3 = Color3.fromRGB(60, 40, 100)
DetectBtn.Text = "🔍 Auto Detectar Posicoes Reais"
DetectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DetectBtn.TextSize = 12
DetectBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", DetectBtn).CornerRadius = UDim.new(0, 6)
DetectBtn.MouseButton1Click:Connect(function()
    if not State.Master then Notify("Bloqueado", "Ative o MASTER SWITCH primeiro!", 2) return end
    AutoDetectMap()
end)

-- ═══════════════════════════════════════
-- ABA: AUTO FARM
-- ═══════════════════════════════════════
local FarmFrame = ContentFrames["AutoFarm"]

-- Mine interval
local MineLabel = Instance.new("TextLabel", FarmFrame)
MineLabel.Size = UDim2.new(1, -6, 0, 20)
MineLabel.BackgroundTransparency = 1
MineLabel.Text = "Intervalo Mineracao (seg)"
MineLabel.TextColor3 = Color3.fromRGB(255, 200, 200)
MineLabel.TextSize = 12
MineLabel.Font = Enum.Font.GothamBold

local MineBox = Instance.new("TextBox", FarmFrame)
MineBox.Size = UDim2.new(1, -6, 0, 26)
MineBox.BackgroundColor3 = Color3.fromRGB(70, 12, 25)
MineBox.Text = "0.15"
MineBox.TextColor3 = Color3.fromRGB(255, 255, 255)
MineBox.TextSize = 12
MineBox.Font = Enum.Font.GothamBold
MineBox.PlaceholderText = "0.15"
Instance.new("UICorner", MineBox).CornerRadius = UDim.new(0, 6)
MineBox.FocusLost:Connect(function()
    local n = tonumber(MineBox.Text)
    if n then State.MineInterval = math.max(0.05, n) end
end)

MakeToggle(FarmFrame, "Auto Mine (Quebrar Pedras)", "AutoMine", function(on)
    if on then StartAutoMine() else StopAutoMine() end
end, Color3.fromRGB(35, 100, 130))

MakeToggle(FarmFrame, "Auto Kill Mobs (Zumbi, Esqueleto...)", "AutoKill", function(on)
    if on then StartAutoKill() else StopAutoKill() end
end, Color3.fromRGB(130, 50, 35))

MakeToggle(FarmFrame, "Auto Forge (Craftar)", "AutoForge", function(on)
    if on then StartAutoForge() else StopAutoForge() end
end, Color3.fromRGB(100, 80, 30))

MakeToggle(FarmFrame, "Auto Collect Drops", "AutoCollect", function(on)
    if on then StartAutoCollect() else StopAutoCollect() end
end, Color3.fromRGB(50, 100, 50))

-- Info label
local FarmInfo = Instance.new("TextLabel", FarmFrame)
FarmInfo.Size = UDim2.new(1, -6, 0, 60)
FarmInfo.BackgroundTransparency = 1
FarmInfo.Text = "Auto Mine: vai até pedras, equipa picareta e clica. Auto Kill: teleporta ate mobs e ataca. Auto Forge: interage com forjas. Auto Collect: puxa drops ate voce."
FarmInfo.TextColor3 = Color3.fromRGB(200, 180, 180)
FarmInfo.TextSize = 11
FarmInfo.Font = Enum.Font.Gotham
FarmInfo.TextWrapped = true

-- ═══════════════════════════════════════
-- MASTER SWITCH LOGIC
-- ═══════════════════════════════════════
MasterBtn.MouseButton1Click:Connect(function()
    State.Master = not State.Master
    if State.Master then
        MasterBtn.BackgroundColor3 = Color3.fromRGB(35, 130, 50)
        MasterBtn.Text = "🟢 MASTER SWITCH - LIGADO"
        Instance.new("UIStroke", MasterBtn).Color = Color3.fromRGB(80, 220, 80)
        Notify("MASTER", "Script ativado! Use as abas agora.", 3)
        SG.Enabled = true
    else
        MasterBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 50)
        MasterBtn.Text = "🔴 MASTER SWITCH - DESLIGADO"
        Instance.new("UIStroke", MasterBtn).Color = Color3.fromRGB(255, 80, 80)
        -- Desliga tudo
        State.Speed = false
        State.Noclip = false
        State.Fly = false
        State.InfJump = false
        State.ESPPlayers = false
        State.ESPEnemies = false
        State.AutoMine = false
        State.AutoKill = false
        State.AutoForge = false
        State.AutoCollect = false
        StopSpeed()
        StopNoclip()
        StopFly()
        StopInfJump()
        StopESPPlayers()
        StopESPEnemies()
        StopAutoMine()
        StopAutoKill()
        StopAutoForge()
        StopAutoCollect()
        Notify("MASTER", "Script desligado! Todas as funcoes paradas.", 3)
    end
end)

-- Tecla INSERT
UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.Insert then
        SG.Enabled = not SG.Enabled
    end
end)

-- Respawn handler
Player.CharacterAdded:Connect(function(c)
    Character = c
    Humanoid = c:WaitForChild("Humanoid")
    HumanoidRootPart = c:WaitForChild("HumanoidRootPart")
    if State.Master and State.Speed then StartSpeed() end
    if State.Master and State.Noclip then StartNoclip() end
    if State.Master and State.Fly then task.wait(1) StartFly() end
end)

-- Auto-detect on load
AutoDetectMap()

print("[The Forge v4] Script carregado! Pressione INSERT para abrir a interface.")
print("[The Forge v4] IMPORTANTE: Ative o MASTER SWITCH primeiro!")
