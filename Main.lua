--[[
    MM2 Mobile Menu - ULTIMATE SILENT AIM & TROLL EDITION
    Features: Silent Aim + FOV customization, Smooth Fly, Noclip, Smart Return Fling, Troll Tab (FE/Visible).
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "MM2 Gemini Hub | Ultimate Edition",
   LoadingTitle = "Загрузка Gemini Hub...",
   LoadingSubtitle = "by Gemini",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "GeminiMM2_Ultimate",
      FileName = "MobileConfig"
   },
   KeySystem = false
})

-- // SERVICES \\ --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- // VARIABLES \\ --
_G.AutoPickUpGun = false
local ESPEnabled = false
local ChamsEnabled = false
local GunESPEnabled = false

-- Aimbot / Silent Aim
local SilentAimEnabled = false
local SilentAimTeamCheck = true
local SilentAimFOV = 150
local ShowFOV = false

-- Movement (Fly / Noclip)
local FlyEnabled = false
local FlySpeed = 50
local NoclipEnabled = false

local RoleColors = {
    Murderer = Color3.fromRGB(255, 0, 0),
    Sheriff = Color3.fromRGB(0, 0, 255),
    Innocent = Color3.fromRGB(0, 255, 0),
    Hero = Color3.fromRGB(255, 255, 0)
}

-- FOV Ring Setup
local FOVring = Drawing.new("Circle")
FOVring.Visible = false
FOVring.Thickness = 1.5
FOVring.Radius = SilentAimFOV
FOVring.Color = Color3.fromRGB(255, 255, 255)
FOVring.Filled = false
FOVring.NumSides = 64

-- // DRAGGABLE BUTTON UTILITY \\ --
local function MakeDraggable(gui)
    local dragging = false
    local dragInput, mousePos, startPos

    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            mousePos = input.Position
            startPos = gui.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    RunService.Heartbeat:Connect(function()
        if dragging and dragInput then
            local delta = dragInput.Position - mousePos
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local CurrentMobileButtons = {}

local function CreateMobileActionButton(name, text, color, sizeMultiplier, callback)
    if CurrentMobileButtons[name] then
        CurrentMobileButtons[name]:Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    local Button = Instance.new("TextButton")
    local UICorner = Instance.new("UICorner")

    ScreenGui.Name = "Gemini_" .. name
    ScreenGui.Parent = game.CoreGui 
    ScreenGui.ResetOnSpawn = false
    CurrentMobileButtons[name] = ScreenGui

    local baseSize = 65
    local finalSize = baseSize * sizeMultiplier

    Button.Name = "Action"
    Button.Parent = ScreenGui
    Button.BackgroundColor3 = color
    Button.Position = UDim2.new(0.5, (name == "Shot" and - finalSize/2 or 0), 0.7, 0) 
    Button.Size = UDim2.new(0, finalSize, 0, finalSize)
    Button.Font = Enum.Font.GothamBold
    Button.Text = text
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 12 * sizeMultiplier
    Button.Active = true
    Button.Draggable = true 
    Button.BorderSizePixel = 0

    UICorner.CornerRadius = UDim.new(0.5, 0) 
    UICorner.Parent = Button

    Button.MouseButton1Click:Connect(callback)
    MakeDraggable(Button)

    return ScreenGui
end

-- // GAME LOGIC HELPERS \\ --
local function GetPlayerRole(player)
    if not player.Backpack then return "Innocent" end
    if player.Backpack:FindFirstChild("Knife") or (player.Character and player.Character:FindFirstChild("Knife")) then
        return "Murderer"
    elseif player.Backpack:FindFirstChild("Gun") or (player.Character and player.Character:FindFirstChild("Gun")) then
        return "Sheriff"
    elseif player.Backpack:FindFirstChild("HeroKnife") or (player.Character and player.Character:FindFirstChild("HeroKnife")) then
        return "Hero"
    else
        return "Innocent"
    end
end

local function GetMurderer()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            if GetPlayerRole(p) == "Murderer" then
                return p
            end
        end
    end
    return nil
end

local function GetSheriff()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            if GetPlayerRole(p) == "Sheriff" then
                return p
            end
        end
    end
    return nil
end

-- // SILENT AIM \\ --
local function GetClosestTargetInFOV()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            if SilentAimTeamCheck and GetPlayerRole(player) == "Innocent" then continue end
            
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                if distance < shortestDistance and distance < SilentAimFOV then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

local function SilentAimShoot()
    if not LP.Character then return end
    
    local knife = LP.Character:FindFirstChild("Knife") or LP.Backpack:FindFirstChild("Knife")
    local gun = LP.Character:FindFirstChild("Gun") or LP.Backpack:FindFirstChild("Gun")
    
    if knife then
        if knife.Parent ~= LP.Character then knife.Parent = LP.Character end
        task.wait(0.02)
        knife:Activate()
    elseif gun then
        local target = GetClosestTargetInFOV()
        if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then
            Rayfield:Notify({Title = "Silent Aim", Content = "В круге прицела нет подходящей цели!", Duration = 2})
            return
        end
        
        if gun.Parent ~= LP.Character then gun.Parent = LP.Character end
        task.wait(0.05)
        
        local targetHRP = target.Character.HumanoidRootPart
        local shootRemote = gun:FindFirstChild("Normal") or gun:FindFirstChild("Shoot")
        if shootRemote and shootRemote:IsA("RemoteEvent") then
            shootRemote:FireServer(targetHRP.Position)
        else
            gun:Activate()
        end
    else
        Rayfield:Notify({Title = "Ошибка", Content = "Возьмите оружие в руки!", Duration = 2})
    end
end

-- // SMART RETURN FLING (За карту и обратно) \\ --
local function SmartReturnFling(targetPlayer)
    if not targetPlayer or not targetPlayer.Character or not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetHRP then return end
    
    local myHRP = LP.Character.HumanoidRootPart
    local oldCFrame = myHRP.CFrame -- Запоминаем точку старта
    
    Rayfield:Notify({Title = "Похищение!", Content = "Уносим игрока " .. targetPlayer.Name .. " за карту!", Duration = 3})
    
    local startTime = tick()
    local connection
    
    connection = RunService.Heartbeat:Connect(function()
        local elapsed = tick() - startTime
        
        if elapsed > 2.5 or not targetHRP.Parent or not targetPlayer.Parent then
            connection:Disconnect()
            -- Сбрасываем скорость и возвращаемся
            myHRP.Velocity = Vector3.new(0,0,0)
            myHRP.RotVelocity = Vector3.new(0,0,0)
            myHRP.CFrame = oldCFrame
            Rayfield:Notify({Title = "Успех", Content = "Вы успешно вернулись назад!", Duration = 2})
            return
        end
        
        -- Постепенно перемещаем себя и цель далеко вверх за карту (высота 3000 studs)
        local highPos = targetHRP.CFrame * CFrame.new(0, 0, 1)
        if elapsed > 0.5 then
            highPos = CFrame.new(targetHRP.Position.X, 3000, targetHRP.Position.Z)
        end
        
        myHRP.CFrame = highPos
        myHRP.Velocity = Vector3.new(99999, 99999, 99999)
        myHRP.RotVelocity = Vector3.new(99999, 99999, 99999)
    end)
end


-- // ====================================== \\ --
-- //              СОЗДАНИЕ ТАБОВ            \\ --
-- // ====================================== \\ --

local MainTab = Window:CreateTab("Main", 4483362458)
local MovementTab = Window:CreateTab("Movement", 4483362458)
local TrollTab = Window:CreateTab("Troll", 4483362458)
local ESPTab = Window:CreateTab("Visuals (ESP)", 4483362458)

-- // --------------- MAIN TAB --------------- \\ --

MainTab:CreateSection("Мобильные Кнопки")

MainTab:CreateToggle({
   Name = "Кнопка Сайлент-Аима (Silent Shot)",
   CurrentValue = false,
   Flag = "shot_button_toggle",
   Callback = function(Value)
      if Value then
          CreateMobileActionButton("Shot", "SILENT AIM", Color3.fromRGB(140, 20, 20), 1.1, function()
              SilentAimShoot()
          end)
      else
          if CurrentMobileButtons["Shot"] then CurrentMobileButtons["Shot"]:Destroy() end
      end
   end,
})

MainTab:CreateToggle({
   Name = "Флинг Убийцы (С возвратом)",
   CurrentValue = false,
   Flag = "fling_murderer_toggle",
   Callback = function(Value)
      if Value then
          CreateMobileActionButton("FlingM", "FLING M", Color3.fromRGB(200, 0, 0), 0.75, function()
              local murderer = GetMurderer()
              if murderer then SmartReturnFling(murderer) else Rayfield:Notify({Title = "Ошибка", Content = "Убийца не найден!", Duration = 2}) end
          end)
      else
          if CurrentMobileButtons["FlingM"] then CurrentMobileButtons["FlingM"]:Destroy() end
      end
   end,
})

MainTab:CreateToggle({
   Name = "Флинг Шерифа (С возвратом)",
   CurrentValue = false,
   Flag = "fling_sheriff_toggle",
   Callback = function(Value)
      if Value then
          CreateMobileActionButton("FlingS", "FLING S", Color3.fromRGB(0, 0, 200), 0.75, function()
              local sheriff = GetSheriff()
              if sheriff then SmartReturnFling(sheriff) else Rayfield:Notify({Title = "Ошибка", Content = "Шериф не найден!", Duration = 2}) end
          end)
      else
          if CurrentMobileButtons["FlingS"] then CurrentMobileButtons["FlingS"]:Destroy() end
      end
   end,
})

MainTab:CreateSection("Настройка Сайлент-Аима")

MainTab:CreateToggle({
   Name = "Включить Silent Aim",
   CurrentValue = false,
   Flag = "silent_aim_toggle",
   Callback = function(Value)
      SilentAimEnabled = Value
   end,
})

MainTab:CreateToggle({
   Name = "Игнорировать Мирных",
   CurrentValue = true,
   Flag = "silent_aim_team",
   Callback = function(Value)
      SilentAimTeamCheck = Value
   end,
})

MainTab:CreateToggle({
   Name = "Показывать Круг Прицела (Show FOV)",
   CurrentValue = false,
   Flag = "silent_aim_show_fov",
   Callback = function(Value)
      ShowFOV = Value
      FOVring.Visible = Value
   end,
})

MainTab:CreateSlider({
   Name = "Размер Круга FOV",
   Range = {50, 600},
   Increment = 10,
   Suffix = " px",
   CurrentValue = 150,
   Flag = "silent_aim_fov_size",
   Callback = function(Value)
      SilentAimFOV = Value
      FOVring.Radius = Value
   end,
})

MainTab:CreateSection("Авто-Сбор")

MainTab:CreateToggle({
   Name = "Авто-подбор упавшего пистолета",
   CurrentValue = false,
   Flag = "auto_pickup_toggle",
   Callback = function(Value)
      _G.AutoPickUpGun = Value
   end,
})

-- // --------------- MOVEMENT TAB --------------- \\ --

MovementTab:CreateSection("Режимы передвижения")

MovementTab:CreateToggle({
   Name = "Полет (Fly)",
   CurrentValue = false,
   Flag = "fly_toggle",
   Callback = function(Value)
      FlyEnabled = Value
   end,
})

MovementTab:CreateSlider({
   Name = "Скорость Полета (Fly Speed)",
   Range = {10, 150},
   Increment = 5,
   Suffix = " Studs",
   CurrentValue = 50,
   Flag = "fly_speed_slider",
   Callback = function(Value)
      FlySpeed = Value
   end,
})

MovementTab:CreateToggle({
   Name = "Прохождение сквозь стены (Noclip)",
   CurrentValue = false,
   Flag = "noclip_toggle",
   Callback = function(Value)
      NoclipEnabled = Value
   end,
})

-- // --------------- TROLL TAB (FE - Видят все!) --------------- \\ --

TrollTab:CreateSection("Троллинг (Виден всем игрокам)")

TrollTab:CreateButton({
   Name = "Раскрыть роли в Чат (Spam Roles)",
   Callback = function()
       local murd = GetMurderer()
       local sher = GetSheriff()
       
       local text = "🔊 [INFO]: "
       if murd then text = text .. "Murderer: " .. murd.Name .. " | " else text = text .. "Murderer: M.I.A. | " end
       if sher then text = text .. "Sheriff: " .. sher.Name else text = text .. "Sheriff: Dead/None" end
       
       -- Отправляем в публичный чат Roblox (зависит от версии системы чата)
       local ChatService = game:GetService("TextChatService")
       if ChatService.ChatVersion == Enum.ChatVersion.TextChatService then
           local channel = ChatService.TextChannels.RBXGeneral
           if channel then channel:SendAsync(text) end
       else
           game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(text, "All")
       end
   end,
})

local GlitchingAnimation = false
TrollTab:CreateToggle({
   Name = "Сломать анимацию тела (Glitch Walk)",
   CurrentValue = false,
   Flag = "glitch_walk",
   Callback = function(Value)
      GlitchingAnimation = Value
   end,
})

TrollTab:CreateButton({
   Name = "Фейк Звук падения пушки",
   Callback = function()
       -- Ищет звук Drop в ReplicatedStorage или создает/воспроизводит локально по всей карте
       local sound = Instance.new("Sound")
       sound.SoundId = "rbxassetid://142381242" -- Оригинальный ID звука дропа в MM2
       sound.Volume = 3
       sound.Parent = LP.Character:FindFirstChild("Head") or Workspace.CurrentCamera
       sound:Play()
       task.spawn(function()
           task.wait(3)
           sound:Destroy()
       end)
       Rayfield:Notify({Title = "Тролль", Content = "Звук воспроизведен!", Duration = 2})
   end,
})

-- // --------------- ESP TAB --------------- \\ --

ESPTab:CreateSection("Подсветка")

ESPTab:CreateToggle({
   Name = "ESP Ролей",
   CurrentValue = false,
   Flag = "role_esp_toggle",
   Callback = function(Value)
      ESPEnabled = Value
      if not ESPEnabled then
          for _, p in pairs(Players:GetPlayers()) do
              if p.Character and p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("RoleTag") then
                  p.Character.Head.RoleTag:Destroy()
              end
          end
      end
   end,
})

ESPTab:CreateToggle({
   Name = "Чамсы (Сквозь стены)",
   CurrentValue = false,
   Flag = "chams_toggle",
   Callback = function(Value)
      ChamsEnabled = Value
      if not ChamsEnabled then
          for _, p in pairs(Players:GetPlayers()) do
              if p.Character and p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("Cham") then
                  p.Character.Head.Cham:Destroy()
              end
          end
      end
   end
})

ESPTab:CreateToggle({
   Name = "ESP Упавшего Пистолета",
   CurrentValue = false,
   Flag = "gun_esp_toggle",
   Callback = function(Value)
      GunESPEnabled = Value
   end,
})


-- // ====================================== \\ --
-- //               РАБОЧИЕ ЦИКЛЫ            \\ --
-- // ====================================== \\ --

-- 1. Движение: Fly, Noclip и Автоподбор пистолета
RunService.Stepped:Connect(function()
    -- Noclip
    if NoclipEnabled and LP.Character then
        for _, part in pairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    -- Авто-подбор оружия
    if _G.AutoPickUpGun and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local gunDrop = Workspace:FindFirstChild("GunDrop")
        if gunDrop and gunDrop:IsA("Part") then
            LP.Character.HumanoidRootPart.CFrame = gunDrop.CFrame
        end
    end
end)

-- Плавный Полет (Fly)
local MoveKeys = {W = false, S = false, A = false, D = false, Space = false, LeftShift = false}
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.W then MoveKeys.W = true end
    if input.KeyCode == Enum.KeyCode.S then MoveKeys.S = true end
    if input.KeyCode == Enum.KeyCode.A then MoveKeys.A = true end
    if input.KeyCode == Enum.KeyCode.D then MoveKeys.D = true end
    if input.KeyCode == Enum.KeyCode.Space then MoveKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then MoveKeys.LeftShift = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then MoveKeys.W = false end
    if input.KeyCode == Enum.KeyCode.S then MoveKeys.S = false end
    if input.KeyCode == Enum.KeyCode.A then MoveKeys.A = false end
    if input.KeyCode == Enum.KeyCode.D then MoveKeys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then MoveKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then MoveKeys.LeftShift = false end
end)

RunService.Heartbeat:Connect(function()
    if FlyEnabled and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LP.Character.HumanoidRootPart
        hrp.Velocity = Vector3.new(0,0.1,0) -- Удержание высоты
        
        local moveDir = Vector3.new(0, 0, 0)
        if MoveKeys.W then moveDir = moveDir + Camera.CFrame.LookVector end
        if MoveKeys.S then moveDir = moveDir - Camera.CFrame.LookVector end
        if MoveKeys.A then moveDir = moveDir - Camera.CFrame.RightVector end
        if MoveKeys.D then moveDir = moveDir + Camera.CFrame.RightVector end
        if MoveKeys.Space then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if MoveKeys.LeftShift then moveDir = moveDir - Vector3.new(0, 1, 0) end
        
        if moveDir.Magnitude > 0 then
            hrp.CFrame = hrp.CFrame + (moveDir.Unit * FlySpeed * 0.016)
        end
    end
    
    -- Тролль: Ломаная анимация (Заставляет дергаться со стороны)
    if GlitchingAnimation and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LP.Character.HumanoidRootPart
        hrp.CFrame = hrp.CFrame * CFrame.new(math.random(-100, 100)/500, 0, math.random(-100, 100)/500)
    end
end)

-- 2. Обновление круга FOV (Silent Aim)
RunService.RenderStepped:Connect(function()
    if ShowFOV then
        FOVring.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end
end)

-- 3. Кастомизация мобильной кнопки
RunService.Heartbeat:Connect(function()
    local buttonGui = CurrentMobileButtons["Shot"]
    if buttonGui and buttonGui:FindFirstChild("Action") then
        local actionButton = buttonGui.Action
        if LP.Character and (LP.Character:FindFirstChild("Knife") or LP.Backpack:FindFirstChild("Knife")) then
            actionButton.Text = "SILENT SLASH ⚔️"
            actionButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
        elseif LP.Character and (LP.Character:FindFirstChild("Gun") or LP.Backpack:FindFirstChild("Gun")) then
            actionButton.Text = "SILENT SHOT 🔫"
            actionButton.BackgroundColor3 = Color3.fromRGB(0, 140, 60)
        else
            actionButton.Text = "NOT READY"
            actionButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        end
    end
end)

-- 4. Рендеринг ESP и Чамсов
RunService.Heartbeat:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LP or not player.Character or not player.Character:FindFirstChild("Head") then continue end
        local char = player.Character
        local role = GetPlayerRole(player)
        local color = RoleColors[role] or RoleColors.Innocent
        
        if ESPEnabled then
            local head = char.Head
            local tag = head:FindFirstChild("RoleTag")
            if not tag then
                tag = Instance.new("BillboardGui", head)
                tag.Name = "RoleTag"
                tag.Size = UDim2.new(0, 100, 0, 50)
                tag.StudsOffset = Vector3.new(0, 2, 0)
                tag.AlwaysOnTop = true
                local tl = Instance.new("TextLabel", tag)
                tl.BackgroundTransparency = 1
                tl.Size = UDim2.new(1, 0, 1, 0)
                tl.Font = Enum.Font.GothamBold
                tl.TextSize = 12
            end
            local tl = tag.TextLabel
            tl.TextColor3 = color
            tl.Text = string.format("[%s]\n%s", role:upper(), player.Name)
            tl.Visible = true
        else
            if char.Head:FindFirstChild("RoleTag") then char.Head.RoleTag.Visible = false end
        end
        
        if ChamsEnabled then
            local head = char.Head
            local cham = head:FindFirstChild("Cham")
            if not cham then
                cham = Instance.new("BoxHandleAdornment", head)
                cham.Name = "Cham"
                cham.AlwaysOnTop = true
                cham.ZIndex = 5
                cham.Adornee = char
                cham.Transparency = 0.5
            end
            cham.Size = char:GetExtentsSize() 
            cham.Color3 = color
            cham.Visible = true
        else
            if char.Head:FindFirstChild("Cham") then char.Head.Cham.Visible = false end
        end
    end
    
    if GunESPEnabled then
        local gunDrop = Workspace:FindFirstChild("GunDrop")
        if gunDrop and not gunDrop:FindFirstChild("GunESP_Tag") then
            local tag = Instance.new("BillboardGui", gunDrop)
            tag.Name = "GunESP_Tag"
            tag.Size = UDim2.new(0, 100, 0, 50)
            tag.StudsOffset = Vector3.new(0, 1, 0)
            tag.AlwaysOnTop = true
            local tl = Instance.new("TextLabel", tag)
            tl.BackgroundTransparency = 1
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.Font = Enum.Font.GothamBold
            tl.TextSize = 14
            tl.TextColor3 = RoleColors.Hero
            tl.Text = "★ GUN DROP ★"
        end
    end
end)

Rayfield:Notify({Title = "Gemini Hub Обновлен", Content = "Новые вкладки, полет и троллинг готовы!", Duration = 4})
