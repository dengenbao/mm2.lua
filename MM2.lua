--[[
    ROCKET • MM2 Utility v8.2
    Функции: ESP, Highlight, Tracers, Sheriff Aimbot, Knife Aimbot, Hitbox Expander (Slider).
    Фикс: Телепорт к оружию на земле и в руках.
]]

-- ========== СЕРВИСЫ ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ========== НАСТРОЙКИ ==========
local Config = {
    -- Визуал
    ESP = true,
    ESPHighlight = true,
    ESPText = true,
    Tracers = false,
    ESPMaxDistance = 1000,
    GunDropESP = true,
    
    -- Бой
    Aimbot = false,         
    AimbotSmoothness = 0.2,
    KnifeAim = false,       
    AutoKnifeThrow = false, 
    AutoEquip = true,       
    
    -- Хитбокс (Новое)
    Hitbox = false,
    HitboxSize = 1,
    
    -- Движение
    WalkSpeed = 16,
    JumpPower = 50,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    
    -- Прочее
    AntiAFK = true,
    AntiVoid = true
}

local Theme = {
    Innocent = Color3.fromRGB(50, 255, 100),
    Murderer = Color3.fromRGB(255, 60, 60),
    Sheriff = Color3.fromRGB(50, 150, 255),
    Gun = Color3.fromRGB(255, 200, 0)
}

if CoreGui:FindFirstChild("ROCKET_UI") then CoreGui.ROCKET_UI:Destroy() end
if CoreGui:FindFirstChild("ROCKET_ESP") then CoreGui.ROCKET_ESP:Destroy() end

-- ========== УТИЛИТЫ ==========
local function getHRP(player)
    local char = player and player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getEquippedTool(player, toolNames)
    if not player or not player.Character then return nil end
    for _, child in ipairs(player.Character:GetChildren()) do
        if child:IsA("Tool") then
            local nameLower = child.Name:lower()
            for _, toolName in ipairs(toolNames) do
                if nameLower:find(toolName, 1, true) then return child end
            end
        end
    end
    return nil
end

local function hasToolInBackpack(container, toolNames)
    if not container then return false end
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("Tool") then
            local nameLower = child.Name:lower()
            for _, toolName in ipairs(toolNames) do
                if nameLower:find(toolName, 1, true) then return true end
            end
        end
    end
    return false
end

local function getRole(player)
    if not player or not player.Character then return "Innocent" end
    local char = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")
    
    if hasToolInBackpack(char, {"knife"}) or hasToolInBackpack(backpack, {"knife"}) then 
        return "Murderer" 
    end
    if hasToolInBackpack(char, {"gun", "revolver", "sheriff"}) or hasToolInBackpack(backpack, {"gun", "revolver", "sheriff"}) then 
        return "Sheriff" 
    end
    return "Innocent"
end

local function getPredictedPos(target)
    local hrp = getHRP(target)
    if hrp then 
        return hrp.Position + (hrp.Velocity * 0.15) + Vector3.new(0, 1.5, 0) 
    end
    return nil
end

-- ========== ХИТБОКС (НОВОЕ) ==========
local function updateHitbox(char)
    if not Config.Hitbox or char == LocalPlayer.Character then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    
    if hrp then
        hrp.Size = Vector3.new(2 * Config.HitboxSize, 2 * Config.HitboxSize, 1 * Config.HitboxSize)
        hrp.Transparency = 1
        hrp.CanCollide = false
    end
    if head then
        head.Size = Vector3.new(2 * Config.HitboxSize, 1 * Config.HitboxSize, 1 * Config.HitboxSize)
        head.Transparency = 1
        head.CanCollide = false
    end
end

local function resetHitbox(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if hrp then hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 0; hrp.CanCollide = true end
    if head then head.Size = Vector3.new(2, 1, 1); head.Transparency = 0; head.CanCollide = true end
end

-- ========== ESP СИСТЕМА ==========
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ROCKET_ESP"
ESPFolder.Parent = CoreGui
local ActiveESPs = {}
local GunESPs = {}

local function createESP(player)
    if player == LocalPlayer or ActiveESPs[player] then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.Enabled = Config.ESPText and Config.ESP
    billboard.Parent = ESPFolder
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0.5
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Text = "..."
    label.Parent = billboard
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "HL_" .. player.Name
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Enabled = Config.ESPHighlight and Config.ESP
    highlight.Parent = ESPFolder
    
    local tracer = Drawing.new("Line")
    tracer.Visible = false
    tracer.Thickness = 1.5
    tracer.Transparency = 1
    
    ActiveESPs[player] = { billboard = billboard, label = label, highlight = highlight, tracer = tracer, adornee = nil }
end

local function attachESP(player)
    if not ActiveESPs[player] then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if head then
        ActiveESPs[player].billboard.Adornee = head
        ActiveESPs[player].adornee = head
    end
    ActiveESPs[player].highlight.Adornee = char
    updateHitbox(char)
end

local function addGunESP(gun)
    if not gun:IsA("Tool") or not (gun.Name:lower():find("gun") or gun.Name:lower():find("revolver")) or GunESPs[gun] then 
        return 
    end
    local handle = gun:WaitForChild("Handle", 2)
    if not handle then return end

    local billboard = Instance.new("BillboardGui")
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.new(0, 150, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.Adornee = handle
    billboard.Enabled = Config.GunDropESP
    billboard.Parent = ESPFolder
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Theme.Gun
    label.TextStrokeTransparency = 0.5
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Text = "🔫 " .. gun.Name
    label.Parent = billboard

    GunESPs[gun] = billboard
    
    gun.AncestryChanged:Connect(function()
        if not gun:IsDescendantOf(Workspace) then 
            billboard:Destroy()
            GunESPs[gun] = nil 
        end
    end)
end

-- ========== ФУНКЦИИ ДВИЖЕНИЯ ==========
local flyBV = nil
local flyBG = nil

local function updateFly()
    local char = LocalPlayer.Character
    local hrp = getHRP(LocalPlayer)
    if not hrp then return end

    if Config.Fly then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp
        end
        if not flyBG then
            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            flyBG.P = 1000
            flyBG.Parent = hrp
        end
        
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
        
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and moveDir == Vector3.zero and hum.MoveDirection.Magnitude > 0 then
            moveDir = Camera.CFrame.LookVector * hum.MoveDirection.Z + Camera.CFrame.RightVector * hum.MoveDirection.X
        end
        
        flyBV.Velocity = moveDir * Config.FlySpeed
        flyBG.CFrame = Camera.CFrame
    else
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
    end
end

local function updateNoclip()
    if Config.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end

-- ========== ПОЛЬЗОВАТЕЛЬСКИЙ ИНТЕРФЕЙС ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ROCKET_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.new(0, 60, 0, 60)
FloatBtn.Position = UDim2.new(0, 20, 0, 200)
FloatBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
FloatBtn.Text = "🚀"
FloatBtn.TextSize = 30
FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.BorderSizePixel = 0
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local floatStroke = Instance.new("UIStroke", FloatBtn)
floatStroke.Color = Color3.fromRGB(100, 100, 255)
floatStroke.Thickness = 2

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 480)
MainFrame.Position = UDim2.new(0, 90, 0, 150)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(70, 70, 90)
mainStroke.Thickness = 1.5

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundTransparency = 1
Title.Text = "🚀 ROCKET • MM2 [v8.2]"
Title.TextColor3 = Color3.fromRGB(230, 230, 250)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 18
Title.Parent = MainFrame

local InfoPanel = Instance.new("TextLabel")
InfoPanel.Size = UDim2.new(1, -20, 0, 30)
InfoPanel.Position = UDim2.new(0, 10, 0, 40)
InfoPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
InfoPanel.Text = "Поиск ролей..."
InfoPanel.TextColor3 = Color3.fromRGB(200, 200, 220)
InfoPanel.Font = Enum.Font.GothamMedium
InfoPanel.TextSize = 12
InfoPanel.Parent = MainFrame
Instance.new("UICorner", InfoPanel).CornerRadius = UDim.new(0, 8)

local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, -20, 0, 35)
TabContainer.Position = UDim2.new(0, 10, 0, 75)
TabContainer.BackgroundTransparency = 1
TabContainer.Parent = MainFrame
local TabLayout = Instance.new("UIListLayout", TabContainer)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)

local function createTabButton(text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -3, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = TabContainer
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    return btn
end

local BtnVis = createTabButton("Визуал")
local BtnCbt = createTabButton("Бой")
local BtnMov = createTabButton("Движение")
local BtnMisc = createTabButton("Прочее")

local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -20, 1, -170)
PageContainer.Position = UDim2.new(0, 10, 0, 120)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

local function createPage()
    local p = Instance.new("ScrollingFrame")
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.ScrollBarThickness = 3
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false
    p.Parent = PageContainer
    Instance.new("UIListLayout", p).Padding = UDim.new(0, 6)
    return p
end

local PageVis = createPage(); PageVis.Visible = true
local PageCbt = createPage()
local PageMov = createPage()
local PageMisc = createPage()

local function switchTab(page, btn)
    PageVis.Visible = false; PageCbt.Visible = false; PageMov.Visible = false; PageMisc.Visible = false
    BtnVis.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    BtnCbt.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    BtnMov.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    BtnMisc.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    page.Visible = true
    btn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
end
BtnVis.MouseButton1Click:Connect(function() switchTab(PageVis, BtnVis) end)
BtnCbt.MouseButton1Click:Connect(function() switchTab(PageCbt, BtnCbt) end)
BtnMov.MouseButton1Click:Connect(function() switchTab(PageMov, BtnMov) end)
BtnMisc.MouseButton1Click:Connect(function() switchTab(PageMisc, BtnMisc) end)

local function createToggle(parent, name, key, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 44)
    row.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(200, 200, 220)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 26)
    btn.Position = UDim2.new(1, -62, 0.5, -13)
    btn.BackgroundColor3 = Config[key] and Color3.fromRGB(100, 100, 255) or Color3.fromRGB(50, 50, 65)
    btn.Text = Config[key] and "ВКЛ" or "ВЫКЛ"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        btn.Text = Config[key] and "ВКЛ" or "ВЫКЛ"
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Config[key] and Color3.fromRGB(100, 100, 255) or Color3.fromRGB(50, 50, 65)}):Play()
        
        if key == "ESP" then
            for _, esp in pairs(ActiveESPs) do 
                esp.billboard.Enabled = Config.ESP and Config.ESPText
                esp.highlight.Enabled = Config.ESP and Config.ESPHighlight
                if not Config.ESP then esp.tracer.Visible = false end
            end
        elseif key == "ESPHighlight" then
            for _, esp in pairs(ActiveESPs) do esp.highlight.Enabled = Config.ESPHighlight end
        elseif key == "ESPText" then
            for _, esp in pairs(ActiveESPs) do esp.billboard.Enabled = Config.ESPText end
        elseif key == "GunDropESP" then
            for _, billboard in pairs(GunESPs) do billboard.Enabled = Config.GunDropESP end
        elseif key == "Hitbox" then
            if not Config.Hitbox then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character then resetHitbox(p.Character) end
                end
            end
        end
        
        if callback then callback(Config[key]) end
    end)
end

local function createSlider(parent, name, key, min, max, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 60)
    row.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. Config[key]
    label.TextColor3 = Color3.fromRGB(200, 200, 220)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row
    
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 40)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    bar.BorderSizePixel = 0
    bar.Parent = row
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 3)
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((Config[key] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    
    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel)
            Config[key] = val
            fill.Size = UDim2.new(rel, 0, 1, 0)
            label.Text = name .. ": " .. val
            if callback then callback(val) end
        end
    end)
end

createToggle(PageVis, "ESP Игроков (Highlight)", "ESP")
createToggle(PageVis, "Подсветка тела", "ESPHighlight")
createToggle(PageVis, "Текст и дистанция", "ESPText")
createToggle(PageVis, "Трассеры (Линии)", "Tracers")
createToggle(PageVis, "ESP Оружия", "GunDropESP")

createToggle(PageCbt, "Аимбот Пистолета (Sheriff)", "Aimbot")
createToggle(PageCbt, "Наводка Ножа при клике", "KnifeAim")
createToggle(PageCbt, "АВТО-БРОСОК Ножа", "AutoKnifeThrow")
createToggle(PageCbt, "Авто-экипировка (Auto-Equip)", "AutoEquip")

-- Новые настройки Хитбокса
createToggle(PageCbt, "Увеличить Хитбокс (Hitbox)", "Hitbox")
createSlider(PageCbt, "Размер Хитбокса", "HitboxSize", 1, 15, function(v)
    if Config.Hitbox then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then updateHitbox(p.Character) end
        end
    end
end)

createSlider(PageMov, "Скорость (WalkSpeed)", "WalkSpeed", 16, 150, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
createSlider(PageMov, "Прыжок (JumpPower)", "JumpPower", 50, 200, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = v end
end)
createToggle(PageMov, "Fly (Полет)", "Fly")
createSlider(PageMov, "Скорость полета", "FlySpeed", 20, 200)
createToggle(PageMov, "Noclip (Сквозь стены)", "Noclip")

createToggle(PageMisc, "Anti-AFK", "AntiAFK")
createToggle(PageMisc, "Anti-Void (Спасатель)", "AntiVoid")

local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(1, -8, 0, 40)
tpBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
tpBtn.Text = "⚡ Телепорт к оружию"
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 14
tpBtn.BorderSizePixel = 0
tpBtn.Parent = PageMisc
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 10)

tpBtn.MouseButton1Click:Connect(function()
    local myHRP = getHRP(LocalPlayer)
    if not myHRP then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local gunInHand = getEquippedTool(p, {"gun", "revolver"})
            local bp = p:FindFirstChildOfClass("Backpack")
            local gunInBP = nil
            if bp then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") and (t.Name:lower():find("gun") or t.Name:lower():find("revolver")) then
                        gunInBP = t; break
                    end
                end
            end
            if gunInHand or gunInBP then
                local targetHRP = getHRP(p)
                if targetHRP then
                    myHRP.CFrame = targetHRP.CFrame + Vector3.new(0, 2, 0)
                    return
                end
            end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Tool") or obj:IsA("Model") then
            local nameLower = obj.Name:lower()
            if nameLower:find("gun") or nameLower:find("revolver") or nameLower:find("sheriff") then
                local targetPart = obj:FindFirstChild("Handle") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                if targetPart then
                    myHRP.CFrame = targetPart.CFrame + Vector3.new(0, 3, 0)
                    return
                end
            end
        end
    end
end)

local function makeDraggable(frame, dragPart)
    local dragging, dragStart, startPos
    dragPart.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    dragPart.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(MainFrame, Title)
makeDraggable(FloatBtn, FloatBtn)

FloatBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if Config.KnifeAim and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local knife = getEquippedTool(LocalPlayer, {"knife"})
        if knife and getRole(LocalPlayer) == "Murderer" then
            local target = nil
            local closestDist = 100
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local r = getRole(p)
                    if r == "Innocent" or r == "Sheriff" then
                        local hrp = getHRP(p)
                        if hrp then
                            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                            if dist < closestDist then closestDist = dist; target = p end
                        end
                    end
                end
            end
            if target then
                local predPos = getPredictedPos(target)
                if predPos then
                    Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, predPos)
                    task.wait(0.05) 
                end
            end
        end
    end
end)

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(function(p)
    if ActiveESPs[p] then 
        ActiveESPs[p].billboard:Destroy()
        ActiveESPs[p].highlight:Destroy()
        ActiveESPs[p].tracer:Remove()
        ActiveESPs[p] = nil 
    end
end)

local function onCharacterAdded(player)
    if player == LocalPlayer then return end
    task.wait(0.5)
    attachESP(player)
end

for _, p in ipairs(Players:GetPlayers()) do
    p.CharacterAdded:Connect(function() onCharacterAdded(p) end)
    if p.Character then onCharacterAdded(p) end
end
Players.PlayerAdded:Connect(function(p) 
    p.CharacterAdded:Connect(function() onCharacterAdded(p) end) 
end)

Workspace.DescendantAdded:Connect(function(obj) 
    if obj:IsA("Tool") then addGunESP(obj) end 
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then 
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower 
    end
end)

task.spawn(function()
    while task.wait(60) do
        if Config.AntiAFK and LocalPlayer.Character then
            local hrp = getHRP(LocalPlayer)
            if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0.1, 0) end
        end
    end
end)

local updateTimer = 0
local lastKnifeThrow = 0
local lastVoidCheck = 0

RunService.Heartbeat:Connect(function(dt)
    updateTimer = updateTimer + dt
    if updateTimer >= 0.1 then
        updateTimer = 0
        local myHRP = getHRP(LocalPlayer)
        
        -- ХИТБОКС ОБНОВЛЕНИЕ
        if Config.Hitbox then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    updateHitbox(p.Character)
                end
            end
        end

        local murdererName, sheriffName = "Нет", "Нет"
        for _, p in ipairs(Players:GetPlayers()) do
            local r = getRole(p)
            if r == "Murderer" then murdererName = p.Name end
            if r == "Sheriff" then sheriffName = p.Name end
        end
        InfoPanel.Text = string.format("Убийца: %s | Шериф: %s", murdererName, sheriffName)
        
        if Config.ESP then
            for player, esp in pairs(ActiveESPs) do
                if player.Character and esp.adornee and esp.adornee.Parent then
                    local role = getRole(player)
                    esp.label.TextColor3 = Theme[role]
                    esp.highlight.FillColor = Theme[role]
                    esp.highlight.OutlineColor = Theme[role]
                    esp.tracer.Color = Theme[role]
                    
                    if Config.ESPText and myHRP then
                        local dist = (esp.adornee.Position - myHRP.Position).Magnitude
                        if dist <= Config.ESPMaxDistance then
                            esp.label.Text = string.format("%s (%s) [%d]", player.Name, role, math.floor(dist))
                            esp.billboard.Enabled = true
                        else
                            esp.billboard.Enabled = false
                        end
                    else
                        esp.label.Text = string.format("%s (%s)", player.Name, role)
                        esp.billboard.Enabled = true
                    end
                    
                    if Config.Tracers and myHRP then
                        local screenPoint = Camera:WorldToScreenPoint(esp.adornee.Position)
                        if screenPoint.Z > 0 then
                            esp.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                            esp.tracer.To = Vector2.new(screenPoint.X, screenPoint.Y)
                            esp.tracer.Visible = true
                        else
                            esp.tracer.Visible = false
                        end
                    else
                        esp.tracer.Visible = false
                    end
                else
                    esp.billboard.Enabled = false
                    esp.tracer.Visible = false
                end
            end
        end
    end

    updateFly()
    updateNoclip()

    if Config.AntiVoid and tick() - lastVoidCheck > 1 then
        lastVoidCheck = tick()
        local hrp = getHRP(LocalPlayer)
        if hrp and hrp.Position.Y < -50 then
            hrp.CFrame = CFrame.new(0, 50, 0)
        end
    end

    if Config.AutoEquip and LocalPlayer.Character then
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local char = LocalPlayer.Character
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and (tool.Name:lower():find("gun") or tool.Name:lower():find("knife")) then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then hum:EquipTool(tool) end
                    break
                end
            end
        end
    end

    if Config.Aimbot and getRole(LocalPlayer) == "Sheriff" then
        local equippedGun = getEquippedTool(LocalPlayer, {"gun", "revolver"})
        if equippedGun then
            local target = nil
            local closestDist = math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and getRole(p) == "Murderer" then
                    local hrp = getHRP(p)
                    if hrp then
                        local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                        if dist < closestDist then closestDist = dist; target = p end
                    end
                end
            end
            if target then
                local tHead = target.Character:FindFirstChild("Head") or getHRP(target)
                if tHead then
                    local desiredCFrame = CFrame.lookAt(Camera.CFrame.Position, tHead.Position)
                    Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, Config.AimbotSmoothness)
                end
            end
        end
    end

    if Config.AutoKnifeThrow and getRole(LocalPlayer) == "Murderer" and tick() - lastKnifeThrow > 1.5 then
        local knife = getEquippedTool(LocalPlayer, {"knife"})
        if knife then
            local target = nil
            local closestDist = 100
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local r = getRole(p)
                    if r == "Innocent" or r == "Sheriff" then
                        local hrp = getHRP(p)
                        if hrp then
                            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                            if dist < closestDist then closestDist = dist; target = p end
                        end
                    end
                end
            end
            if target then
                local predPos = getPredictedPos(target)
                if predPos then
                    Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, predPos)
                    task.wait(0.1)
                    pcall(function() knife:Activate() end)
                    lastKnifeThrow = tick()
                end
            end
        end
    end
end)

print("[ROCKET] v8.2 Loaded. Hitbox Feature Added!")
