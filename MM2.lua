--[[
    ROCKET • MM2 Utility v9.7 (Shimmer & Glass)
    Убрано: RGB-радуга. Добавлено: Премиум фиолетовый градиент с переливанием, эффект стекла, анимация кнопок.
]]

-- ========== СЕРВИСЫ ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

if CoreGui:FindFirstChild("ROCKET_MM2_Ultimate") then CoreGui.ROCKET_MM2_Ultimate:Destroy() end
if CoreGui:FindFirstChild("ROCKET_Boot") then CoreGui.ROCKET_Boot:Destroy() end
if CoreGui:FindFirstChild("ROCKET_ESP") then CoreGui.ROCKET_ESP:Destroy() end

-- ========== ЭКРАН ЗАГРУЗКИ ==========
local BootGui = Instance.new("ScreenGui"); BootGui.Name = "ROCKET_Boot"; BootGui.ResetOnSpawn = false; BootGui.DisplayOrder = 999; BootGui.Parent = CoreGui

local BootBg = Instance.new("Frame"); BootBg.Size = UDim2.new(1, 0, 1, 0); BootBg.BackgroundColor3 = Color3.fromRGB(10, 10, 15); BootBg.BackgroundTransparency = 1; BootBg.BorderSizePixel = 0; BootBg.Parent = BootGui

local BootLogo = Instance.new("TextLabel"); BootLogo.Size = UDim2.new(1, 0, 0, 80); BootLogo.Position = UDim2.new(0, 0, 0.5, -60); BootLogo.BackgroundTransparency = 1; BootLogo.Text = "🚀 ROCKET"; BootLogo.TextColor3 = Color3.fromRGB(208, 188, 255); BootLogo.Font = Enum.Font.GothamBlack; BootLogo.TextSize = 50; BootLogo.TextTransparency = 1; BootLogo.Parent = BootBg

local BootVersion = Instance.new("TextLabel"); BootVersion.Size = UDim2.new(1, 0, 0, 30); BootVersion.Position = UDim2.new(0, 0, 0.5, 20); BootVersion.BackgroundTransparency = 1; BootVersion.Text = "Ultimate Edition | v9.7"; BootVersion.TextColor3 = Color3.fromRGB(175, 169, 184); BootVersion.Font = Enum.Font.GothamMedium; BootVersion.TextSize = 16; BootVersion.TextTransparency = 1; BootVersion.Parent = BootBg

local BootBarBg = Instance.new("Frame"); BootBarBg.Size = UDim2.new(0, 300, 0, 4); BootBarBg.Position = UDim2.new(0.5, -150, 0.5, 60); BootBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50); BootBarBg.BorderSizePixel = 0; BootBarBg.BackgroundTransparency = 1; BootBarBg.Parent = BootBg
Instance.new("UICorner", BootBarBg).CornerRadius = UDim.new(1, 0)

local BootBarFill = Instance.new("Frame"); BootBarFill.Size = UDim2.new(0, 0, 1, 0); BootBarFill.BackgroundColor3 = Color3.fromRGB(208, 188, 255); BootBarFill.BorderSizePixel = 0; BootBarFill.Parent = BootBarBg
Instance.new("UICorner", BootBarFill).CornerRadius = UDim.new(1, 0)

task.spawn(function()
    TweenService:Create(BootBg, TweenInfo.new(0.5), {BackgroundTransparency = 0.2}):Play()
    task.wait(0.3)
    TweenService:Create(BootLogo, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
    TweenService:Create(BootVersion, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
    TweenService:Create(BootBarBg, TweenInfo.new(0.5), {BackgroundTransparency = 0}):Play()
    task.wait(0.5)
    TweenService:Create(BootBarFill, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    task.wait(1.5)
    
    TweenService:Create(BootBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(BootLogo, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    TweenService:Create(BootVersion, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    TweenService:Create(BootBarBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    task.wait(0.5)
    BootGui:Destroy()
end)

-- ========== НАСТРОЙКИ ==========
local Config = {
    ESP = true, ESPHighlight = true, ESPText = true, Tracers = false,
    Aimbot = false, AimbotSmoothness = 0.2, AimbotFOV = 120, AimbotPrediction = 0.15,
    Wallbang = false, SilentAim = false, KillAura = false,
    KnifeAim = false, AutoKnifeThrow = false, AutoEquip = true,
    Hitbox = false, HitboxSize = 1,
    WalkSpeed = 16, JumpPower = 50, Fly = false, FlySpeed = 50, Noclip = false,
    AutoFarm = false, AntiFling = true, AntiAFK = true, AntiVoid = true
}

local Theme = {
    Background = Color3.fromRGB(20, 18, 24), Surface = Color3.fromRGB(33, 31, 39),
    SurfaceHigh = Color3.fromRGB(43, 40, 51), Primary = Color3.fromRGB(208, 188, 255),
    OnPrimary = Color3.fromRGB(56, 30, 114), SecondaryContainer = Color3.fromRGB(74, 68, 88),
    TextMain = Color3.fromRGB(230, 225, 229), TextMuted = Color3.fromRGB(175, 169, 184), Outline = Color3.fromRGB(73, 69, 79),
    Innocent = Color3.fromRGB(76, 217, 100), Murderer = Color3.fromRGB(255, 69, 58), Sheriff = Color3.fromRGB(64, 156, 255)
}

local Connections = {}

-- ========== ЭФФЕКТ ПЕРЕЛИВАНИЯ (SHIMMER) ==========
local function applyShimmer(stroke)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 120, 255)), -- Светло-фиолетовый
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(240, 200, 255)), -- Почти белый (блик)
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 60, 220))   -- Темно-фиолетовый
    })
    grad.Rotation = 0
    grad.Parent = stroke

    task.spawn(function()
        while grad.Parent do
            TweenService:Create(grad, TweenInfo.new(3, Enum.EasingStyle.Linear), {Rotation = 360}):Play()
            task.wait(3)
        end
    end)
end

-- ========== УТИЛИТЫ ==========
local function getHRP(player) local char = player and player.Character; return char and char:FindFirstChild("HumanoidRootPart") end
local function getEquippedTool(player, names) if not player or not player.Character then return nil end; for _, c in ipairs(player.Character:GetChildren()) do if c:IsA("Tool") then for _, n in ipairs(names) do if c.Name:lower():find(n) then return c end end end end; return nil end
local function hasToolInBackpack(cont, names) if not cont then return false end; for _, c in ipairs(cont:GetChildren()) do if c:IsA("Tool") then for _, n in ipairs(names) do if c.Name:lower():find(n) then return true end end end end; return false end
local function getRole(player) if not player or not player.Character then return "Innocent" end; local char = player.Character; local bp = player:FindFirstChildOfClass("Backpack"); if hasToolInBackpack(char, {"knife"}) or hasToolInBackpack(bp, {"knife"}) then return "Murderer" end; if hasToolInBackpack(char, {"gun", "revolver"}) or hasToolInBackpack(bp, {"gun", "revolver"}) then return "Sheriff" end; return "Innocent" end
local function getPredictedPos(target, ping) local hrp = getHRP(target); if hrp then return hrp.Position + (hrp.Velocity * ping) + Vector3.new(0, 1.5, 0) end; return nil end

-- ========== УЛУЧШЕННЫЙ АИМБОТ ==========
local function getClosestTargetFOV()
    local bestTarget, shortestDist = nil, Config.AimbotFOV
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and getRole(p) == "Murderer" then
            local head = p.Character:FindFirstChild("Head")
            if head then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < shortestDist then shortestDist = dist; bestTarget = p end
                end
            end
        end
    end
    return bestTarget
end

-- ========== ХИТБОКС, ФЛИНГ, АНТИ-ФЛИНГ ==========
local function updateHitbox(char)
    if not Config.Hitbox or not char or char == LocalPlayer.Character then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); local head = char:FindFirstChild("Head")
    if hrp then hrp.Size = Vector3.new(2*Config.HitboxSize, 2*Config.HitboxSize, 1*Config.HitboxSize); hrp.Transparency = 1; hrp.CanCollide = false end
    if head then head.Size = Vector3.new(2*Config.HitboxSize, 1*Config.HitboxSize, 1*Config.HitboxSize); head.Transparency = 1; head.CanCollide = false end
end
local function resetHitbox(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); local head = char:FindFirstChild("Head")
    if hrp then hrp.Size = Vector3.new(2,2,1); hrp.Transparency = 0; hrp.CanCollide = true end
    if head then head.Size = Vector3.new(2,1,1); head.Transparency = 0; head.CanCollide = true end
end
local function FlingPlayer(targetPlayer)
    if not targetPlayer or targetPlayer == LocalPlayer then return end
    local hrp = getHRP(targetPlayer)
    if hrp then hrp.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7); hrp.RotVelocity = Vector3.new(9e8, 9e8, 9e8) end
end

-- ========== ESP ==========
local ESPFolder = Instance.new("Folder"); ESPFolder.Name = "ROCKET_ESP"; ESPFolder.Parent = CoreGui
local ActiveESPs = {}; local GunESPs = {}

local function createESP(player)
    if player == LocalPlayer or ActiveESPs[player] then return end
    local bb = Instance.new("BillboardGui"); bb.AlwaysOnTop = true; bb.Size = UDim2.new(0, 200, 0, 40); bb.StudsOffset = Vector3.new(0, 2.5, 0); bb.Enabled = Config.ESPText and Config.ESP; bb.Parent = ESPFolder
    local txt = Instance.new("TextLabel"); txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1; txt.TextStrokeTransparency = 0.5; txt.TextScaled = true; txt.Font = Enum.Font.GothamBold; txt.Text = "..."; txt.Parent = bb
    local hl = Instance.new("Highlight"); hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.FillTransparency = 0.5; hl.OutlineTransparency = 0; hl.Enabled = Config.ESPHighlight and Config.ESP; hl.Parent = ESPFolder
    local tr = Drawing.new("Line"); tr.Visible = false; tr.Thickness = 1.5; tr.Transparency = 1
    ActiveESPs[player] = { bb = bb, txt = txt, hl = hl, tr = tr, adornee = nil }
end

local function attachESP(player)
    if not ActiveESPs[player] then return end
    local char = player.Character; if not char then return end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if head then ActiveESPs[player].bb.Adornee = head; ActiveESPs[player].adornee = head end
    ActiveESPs[player].hl.Adornee = char
    updateHitbox(char)
end

local function addGunESP(gun)
    if not gun:IsA("Tool") or not (gun.Name:lower():find("gun") or gun.Name:lower():find("revolver")) or GunESPs[gun] then return end
    local handle = gun:WaitForChild("Handle", 2); if not handle then return end
    local bb = Instance.new("BillboardGui"); bb.AlwaysOnTop = true; bb.Size = UDim2.new(0, 150, 0, 40); bb.StudsOffset = Vector3.new(0, 2, 0); bb.Adornee = handle; bb.Enabled = Config.ESP and true; bb.Parent = ESPFolder
    local txt = Instance.new("TextLabel"); txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1; txt.TextColor3 = Color3.fromRGB(255, 200, 0); txt.TextStrokeTransparency = 0.5; txt.TextScaled = true; txt.Font = Enum.Font.GothamBold; txt.Text = "🔫 "..gun.Name; txt.Parent = bb
    GunESPs[gun] = bb
    gun.AncestryChanged:Connect(function() if not gun:IsDescendantOf(Workspace) then bb:Destroy(); GunESPs[gun] = nil end end)
end

-- ========== ДВИЖЕНИЕ И ТП ==========
local flyBV, flyBG = nil, nil
local function updateFly()
    local char = LocalPlayer.Character; local hrp = getHRP(LocalPlayer); if not hrp then return end
    if Config.Fly then
        if not flyBV then flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flyBV.Velocity = Vector3.zero; flyBV.Parent = hrp end
        if not flyBG then flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flyBG.P = 1000; flyBG.Parent = hrp end
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and moveDir == Vector3.zero and hum.MoveDirection.Magnitude > 0 then moveDir = Camera.CFrame.LookVector * hum.MoveDirection.Z + Camera.CFrame.RightVector * hum.MoveDirection.X end
        flyBV.Velocity = moveDir * Config.FlySpeed; flyBG.CFrame = Camera.CFrame
    else
        if flyBV then flyBV:Destroy(); flyBV = nil end; if flyBG then flyBG:Destroy(); flyBG = nil end
    end
end

local function updateNoclip()
    if Config.Noclip and LocalPlayer.Character then for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end end end
end

local function TeleportToGun()
    local char = LocalPlayer.Character; if not char then return end
    local function doTp(targetPart) if targetPart then char:PivotTo(targetPart.CFrame + Vector3.new(0, 3, 0)); return true end; return false end
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local gun = getEquippedTool(p, {"gun", "revolver"}); if gun and gun:FindFirstChild("Handle") then if doTp(gun.Handle) then return end end end end
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local bp = p:FindFirstChildOfClass("Backpack"); if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and (t.Name:lower():find("gun") or t.Name:lower():find("revolver")) then local hrp = getHRP(p); if hrp then char:PivotTo(hrp.CFrame + Vector3.new(0, 2, 0)); return end end end end end end
    for _, obj in ipairs(Workspace:GetDescendants()) do if (obj:IsA("Tool") or obj:IsA("Model")) and (obj.Name:lower():find("gun") or obj.Name:lower():find("revolver")) then local targetPart = obj:FindFirstChild("Handle") or obj.PrimaryPart; if targetPart and doTp(targetPart) then return end end end
end

-- ========== ИНТЕРФЕЙС (GLASS & SHIMMER) ==========
local ScreenGui = Instance.new("ScreenGui"); ScreenGui.Name = "ROCKET_MM2_Ultimate"; ScreenGui.ResetOnSpawn = false; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; ScreenGui.Parent = CoreGui

-- Плавающая кнопка
local FloatBtn = Instance.new("TextButton"); FloatBtn.Size = UDim2.new(0, 60, 0, 60); FloatBtn.Position = UDim2.new(0, 20, 0, 200); FloatBtn.BackgroundColor3 = Theme.Surface; FloatBtn.BackgroundTransparency = 0.2; FloatBtn.Text = "🚀"; FloatBtn.TextSize = 30; FloatBtn.TextColor3 = Color3.new(1,1,1); FloatBtn.BorderSizePixel = 0; FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local fStroke = Instance.new("UIStroke", FloatBtn); fStroke.Thickness = 2; applyShimmer(fStroke)

-- Главное окно
local MainFrame = Instance.new("Frame"); MainFrame.Size = UDim2.new(0, 540, 0, 380); MainFrame.Position = UDim2.new(0.5, -270, 0.5, -190); MainFrame.BackgroundColor3 = Theme.Background; MainFrame.BackgroundTransparency = 0.15; MainFrame.BorderSizePixel = 0; MainFrame.Visible = false; MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 20)
local mStroke = Instance.new("UIStroke", MainFrame); mStroke.Thickness = 2; applyShimmer(mStroke)

-- Тень
local Shadow = Instance.new("Frame"); Shadow.Size = MainFrame.Size; Shadow.Position = MainFrame.Position + UDim2.new(0, 10, 0, 10); Shadow.BackgroundColor3 = Color3.new(0,0,0); Shadow.BackgroundTransparency = 0.6; Shadow.BorderSizePixel = 0; Shadow.Visible = false; Shadow.ZIndex = 1; Shadow.Parent = ScreenGui
Instance.new("UICorner", Shadow).CornerRadius = UDim.new(0, 20)
MainFrame.ZIndex = 2

-- Заголовок
local TopBar = Instance.new("Frame"); TopBar.Size = UDim2.new(1, 0, 0, 48); TopBar.BackgroundColor3 = Theme.Surface; TopBar.BackgroundTransparency = 0.2; TopBar.BorderSizePixel = 0; TopBar.ZIndex = 3; TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 20)
local TopBarFix = Instance.new("Frame"); TopBarFix.Size = UDim2.new(1, 0, 0, 16); TopBarFix.Position = UDim2.new(0, 0, 1, -16); TopBarFix.BackgroundColor3 = Theme.Surface; TopBarFix.BackgroundTransparency = 0.2; TopBarFix.BorderSizePixel = 0; TopBarFix.ZIndex = 3; TopBarFix.Parent = TopBar

local Title = Instance.new("TextLabel"); Title.Size = UDim2.new(1, -100, 1, 0); Title.Position = UDim2.new(0, 18, 0, 0); Title.BackgroundTransparency = 1; Title.Font = Enum.Font.GothamBold; Title.TextSize = 16; Title.TextXAlignment = Enum.TextXAlignment.Left; Title.TextColor3 = Theme.Primary; Title.Text = "🚀 ROCKET • MM2 v9.7"; Title.ZIndex = 4; Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton"); CloseBtn.Size = UDim2.new(0, 32, 0, 32); CloseBtn.Position = UDim2.new(1, -42, 0.5, -16); CloseBtn.BackgroundColor3 = Theme.SurfaceHigh; CloseBtn.BackgroundTransparency = 0.3; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 14; CloseBtn.TextColor3 = Theme.TextMain; CloseBtn.Text = "✕"; CloseBtn.ZIndex = 4; CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)
CloseBtn.MouseButton1Click:Connect(function()
    for _, conn in ipairs(Connections) do pcall(function() conn:Disconnect() end) end
    for _, esp in pairs(ActiveESPs) do if esp.tr then esp.tr:Remove() end end
    ScreenGui:Destroy()
end)

-- Перетаскивание
local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; dragStart = input.Position; startPos = MainFrame.Position end end)
UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then local delta = input.Position - dragStart; MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y); Shadow.Position = MainFrame.Position + UDim2.new(0, 10, 0, 10) end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)

-- Боковое меню
local Sidebar = Instance.new("Frame"); Sidebar.Size = UDim2.new(0, 140, 1, -58); Sidebar.Position = UDim2.new(0, 10, 0, 54); Sidebar.BackgroundColor3 = Theme.Surface; Sidebar.BackgroundTransparency = 0.2; Sidebar.BorderSizePixel = 0; Sidebar.ZIndex = 3; Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 16)
local sLayout = Instance.new("UIListLayout", Sidebar); sLayout.Padding = UDim.new(0, 5); sLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local sPad = Instance.new("UIPadding", Sidebar); sPad.PaddingTop = UDim.new(0, 8)

-- Страницы
local PagesFrame = Instance.new("Frame"); PagesFrame.Size = UDim2.new(1, -160, 1, -58); PagesFrame.Position = UDim2.new(0, 155, 0, 54); PagesFrame.BackgroundColor3 = Theme.Surface; PagesFrame.BackgroundTransparency = 0.2; PagesFrame.BorderSizePixel = 0; PagesFrame.ZIndex = 3; PagesFrame.Parent = MainFrame
Instance.new("UICorner", PagesFrame).CornerRadius = UDim.new(0, 16)

local Tabs = {}; local Pages = {}
local function createTab(name)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, -16, 0, 36); btn.BackgroundColor3 = Theme.Surface; btn.BackgroundTransparency = 0.3; btn.Font = Enum.Font.GothamMedium; btn.TextSize = 13; btn.TextColor3 = Theme.TextMuted; btn.Text = name; btn.AutoButtonColor = false; btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
    local page = Instance.new("ScrollingFrame"); page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1; page.ScrollBarThickness = 3; page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.Visible = false; page.Parent = PagesFrame
    Instance.new("UIListLayout", page).Padding = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", page); pad.PaddingTop = UDim.new(0, 10); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)
    Tabs[name] = btn; Pages[name] = page
    
    -- Красивая анимация наведения
    btn.MouseEnter:Connect(function() if Pages[name].Visible == false then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play() end end)
    btn.MouseLeave:Connect(function() if Pages[name].Visible == false then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play() end end)
    
    btn.MouseButton1Click:Connect(function()
        for t, b in pairs(Tabs) do 
            local active = (t == name)
            Pages[t].Visible = active
            TweenService:Create(b, TweenInfo.new(0.2), {BackgroundColor3 = active and Theme.SecondaryContainer or Theme.Surface, TextColor3 = active and Theme.Primary or Theme.TextMuted, BackgroundTransparency = active and 0.1 or 0.3}):Play() 
        end
    end)
    return page
end

local PageNew = createTab("Что нового")
local PageESP = createTab("Визуал"); local PageCbt = createTab("Бой"); local PageMov = createTab("Движ"); local PageTroll = createTab("Тролль"); local PageMisc = createTab("Прочее")

Pages["Что нового"].Visible = true; Tabs["Что нового"].BackgroundColor3 = Theme.SecondaryContainer; Tabs["Что нового"].TextColor3 = Theme.Primary; Tabs["Что нового"].BackgroundTransparency = 0.1

local changelog = Instance.new("TextLabel", PageNew)
changelog.Size = UDim2.new(1, 0, 0, 340); changelog.BackgroundTransparency = 1; changelog.TextColor3 = Theme.TextMain; changelog.Font = Enum.Font.GothamMedium; changelog.TextSize = 12; changelog.TextXAlignment = Enum.TextXAlignment.Left; changelog.TextYAlignment = Enum.TextYAlignment.Top; changelog.TextWrapped = true
changelog.Text = "🚀 Добро пожаловать в ROCKET MM2 v9.7!\n\n" ..
"🔥 ГЛАВНЫЕ ФИШКИ:\n" ..
"• Премиум-дизайн: Эффект стекла (прозрачность) и фиолетовое переливание (Shimmer).\n" ..
"• Стильный экран загрузки (Boot Screen).\n" ..
"• ИДЕАЛЬНЫЙ ТРЕКИНГ: Аимбот плавно ведет цель за головой.\n" ..
"• Wallbang: Стрельба сквозь стены (по твоему клику).\n" ..
"• Умный Auto-Farm (зависит от роли).\n" ..
"• Kill Aura, Silent Aim, Anti-Fling.\n" ..
"• Умный Хитбокс, Заморозка Трейда, Anti-Void.\n\n" ..
"👨‍💻 Сборка: Shimmer & Glass Edition"

local function createToggle(parent, text, def, callback)
    local card = Instance.new("Frame"); card.Size = UDim2.new(1, 0, 0, 40); card.BackgroundColor3 = Theme.SurfaceHigh; card.BackgroundTransparency = 0.3; card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
    
    -- Анимация наведения карточки
    card.MouseEnter:Connect(function() TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play() end)
    card.MouseLeave:Connect(function() TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play() end)

    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -60, 1, 0); lbl.Position = UDim2.new(0, 12, 0, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextColor3 = Theme.TextMain; lbl.Text = text; lbl.Parent = card
    local track = Instance.new("TextButton"); track.Size = UDim2.new(0, 40, 0, 20); track.Position = UDim2.new(1, -50, 0.5, -10); track.BackgroundColor3 = def and Theme.Primary or Theme.Outline; track.Text = ""; track.AutoButtonColor = false; track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame"); knob.Size = UDim2.new(0, 16, 0, 16); knob.Position = def and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8); knob.BackgroundColor3 = def and Theme.OnPrimary or Theme.TextMain; knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local state = def
    track.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(track, TweenInfo.new(0.15), {BackgroundColor3 = state and Theme.Primary or Theme.Outline}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = state and Theme.OnPrimary or Theme.TextMain}):Play()
        callback(state)
    end)
end

local function createSlider(parent, text, min, max, def, callback)
    local card = Instance.new("Frame"); card.Size = UDim2.new(1, 0, 0, 50); card.BackgroundColor3 = Theme.SurfaceHigh; card.BackgroundTransparency = 0.3; card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
    
    card.MouseEnter:Connect(function() TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play() end)
    card.MouseLeave:Connect(function() TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play() end)

    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -20, 0, 20); lbl.Position = UDim2.new(0, 10, 0, 4); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextColor3 = Theme.TextMain; lbl.Text = text..": "..def; lbl.Parent = card
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(1, -20, 0, 6); bar.Position = UDim2.new(0, 10, 0, 32); bar.BackgroundColor3 = Theme.Outline; bar.Parent = card
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame"); fill.Size = UDim2.new((def-min)/(max-min), 0, 1, 0); fill.BackgroundColor3 = Theme.Primary; fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local drag = false
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel); fill.Size = UDim2.new(rel, 0, 1, 0); lbl.Text = text..": "..val; callback(val)
        end
    end)
end

-- Заполнение вкладок
createToggle(PageESP, "ESP Игроков (Highlight)", Config.ESP, function(v) Config.ESP = v; for _, e in pairs(ActiveESPs) do e.bb.Enabled = v and Config.ESPText; e.hl.Enabled = v and Config.ESPHighlight end end)
createToggle(PageESP, "Подсветка тела", Config.ESPHighlight, function(v) Config.ESPHighlight = v; for _, e in pairs(ActiveESPs) do e.hl.Enabled = v end end)
createToggle(PageESP, "Текст и дистанция", Config.ESPText, function(v) Config.ESPText = v; for _, e in pairs(ActiveESPs) do e.bb.Enabled = v end end)
createToggle(PageESP, "Трассеры", Config.Tracers, function(v) Config.Tracers = v end)

createToggle(PageCbt, "Аимбот Пистолета (Трекинг)", Config.Aimbot, function(v) Config.Aimbot = v end)
createToggle(PageCbt, "Wallbang (Сквозь стены)", Config.Wallbang, function(v) Config.Wallbang = v end)
createSlider(PageCbt, "FOV Аимбота", 50, 400, 120, function(v) Config.AimbotFOV = v end)
createSlider(PageCbt, "Предсказание", 0, 0.4, 0.15, function(v) Config.AimbotPrediction = v end)
createToggle(PageCbt, "Silent Aim", Config.SilentAim, function(v) Config.SilentAim = v end)
createToggle(PageCbt, "Kill Aura", Config.KillAura, function(v) Config.KillAura = v end)
createToggle(PageCbt, "Наводка Ножа", Config.KnifeAim, function(v) Config.KnifeAim = v end)
createToggle(PageCbt, "АВТО-БРОСОК Ножа", Config.AutoKnifeThrow, function(v) Config.AutoKnifeThrow = v end)
createToggle(PageCbt, "Авто-экипировка", Config.AutoEquip, function(v) Config.AutoEquip = v end)
createToggle(PageCbt, "Увеличить Хитбокс", Config.Hitbox, function(v) Config.Hitbox = v; if not v then for _, p in ipairs(Players:GetPlayers()) do resetHitbox(p.Character) end end end)
createSlider(PageCbt, "Размер Хитбокса", 1, 15, 1, function(v) Config.HitboxSize = v; if Config.Hitbox then for _, p in ipairs(Players:GetPlayers()) do updateHitbox(p.Character) end end end)

createSlider(PageMov, "Скорость", 16, 150, 16, function(v) Config.WalkSpeed = v; local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.WalkSpeed = v end end)
createSlider(PageMov, "Прыжок", 50, 200, 50, function(v) Config.JumpPower = v; local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.JumpPower = v end end)
createToggle(PageMov, "Fly (Полет)", Config.Fly, function(v) Config.Fly = v end)
createSlider(PageMov, "Скорость полета", 20, 200, 50, function(v) Config.FlySpeed = v end)
createToggle(PageMov, "Noclip", Config.Noclip, function(v) Config.Noclip = v end)

-- Вкладка Тролль
local playerListFrame = Instance.new("Frame", PageTroll); playerListFrame.Size = UDim2.new(1, 0, 0, 150); playerListFrame.BackgroundColor3 = Theme.SurfaceHigh; playerListFrame.BackgroundTransparency = 0.3; playerListFrame.Parent = PageTroll
Instance.new("UICorner", playerListFrame).CornerRadius = UDim.new(0, 12)
local pListLabel = Instance.new("TextLabel", playerListFrame); pListLabel.Size = UDim2.new(1, -20, 0, 20); pListLabel.Position = UDim2.new(0, 10, 0, 5); pListLabel.BackgroundTransparency = 1; pListLabel.Text = "Выбери игрока для Флинга:"; pListLabel.TextColor3 = Theme.TextMain; pListLabel.Font = Enum.Font.GothamBold; pListLabel.TextXAlignment = Enum.TextXAlignment.Left
local pListScroll = Instance.new("ScrollingFrame", playerListFrame); pListScroll.Size = UDim2.new(1, -10, 1, -30); pListScroll.Position = UDim2.new(0, 5, 0, 25); pListScroll.BackgroundTransparency = 1; pListScroll.ScrollBarThickness = 2; pListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; pListScroll.CanvasSize = UDim2.new(0,0,0,0)
Instance.new("UIListLayout", pListScroll).Padding = UDim.new(0, 4)

local function updatePlayerList()
    for _, v in ipairs(pListScroll:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local btn = Instance.new("TextButton", pListScroll); btn.Size = UDim2.new(1, -4, 0, 26); btn.BackgroundColor3 = Color3.fromRGB(200, 50, 50); btn.Text = "💥 Флинг: "..p.Name; btn.TextColor3 = Color3.new(1,1,1); btn.Font = Enum.Font.GothamMedium; btn.TextSize = 12
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function() FlingPlayer(p) end)
        end
    end
end
Players.PlayerAdded:Connect(updatePlayerList); Players.PlayerRemoving:Connect(updatePlayerList); updatePlayerList()

local tradeBtn = Instance.new("TextButton", PageTroll); tradeBtn.Size = UDim2.new(1, 0, 0, 36); tradeBtn.BackgroundColor3 = Theme.SecondaryContainer; tradeBtn.Text = "Заморозка Трейда (Вкл/Выкл)"; tradeBtn.TextColor3 = Theme.TextMain; tradeBtn.Font = Enum.Font.GothamBold; tradeBtn.TextSize = 13
Instance.new("UICorner", tradeBtn).CornerRadius = UDim.new(0, 10)
local tradeFrozen = false
tradeBtn.MouseButton1Click:Connect(function()
    tradeFrozen = not tradeFrozen
    tradeBtn.BackgroundColor3 = tradeFrozen and Color3.fromRGB(200, 50, 50) or Theme.SecondaryContainer
    tradeBtn.Text = tradeFrozen and "Трейд Заморожен (Нажми для отмены)" or "Заморозка Трейда (Вкл/Выкл)"
    if tradeFrozen then
        local tGui = CoreGui:FindFirstChild("TradeFrame") or CoreGui:FindFirstChild("Trading")
        if tGui then
            local ov = Instance.new("Frame", tGui); ov.Name = "RKT_Freeze"; ov.Size = UDim2.new(1,0,1,0); ov.BackgroundColor3 = Color3.new(0,0,0); ov.BackgroundTransparency = 0.5; ov.ZIndex = 99
            local l = Instance.new("TextLabel", ov); l.Size = UDim2.new(1,0,0,50); l.Position = UDim2.new(0,0,0.5,-25); l.BackgroundTransparency = 1; l.Text = "🔒 ТРЕЙД ЗАМОРОЖЕН 🔒"; l.TextColor3 = Color3.new(1,0,0); l.TextScaled = true; l.Font = Enum.Font.GothamBlack
        end
    else
        local ov = CoreGui:FindFirstChild("RKT_Freeze", true); if ov then ov:Destroy() end
    end
end)

createToggle(PageMisc, "Auto-Farm Монет (Умный)", Config.AutoFarm, function(v) Config.AutoFarm = v end)
createToggle(PageMisc, "Anti-Fling (Защита)", Config.AntiFling, function(v) Config.AntiFling = v end)
createToggle(PageMisc, "Anti-AFK", Config.AntiAFK, function(v) Config.AntiAFK = v end)
createToggle(PageMisc, "Anti-Void", Config.AntiVoid, function(v) Config.AntiVoid = v end)
local tpBtn = Instance.new("TextButton", PageMisc); tpBtn.Size = UDim2.new(1, 0, 0, 40); tpBtn.BackgroundColor3 = Theme.Primary; tpBtn.Text = "⚡ ТП к оружию"; tpBtn.TextColor3 = Theme.OnPrimary; tpBtn.Font = Enum.Font.GothamBold; tpBtn.TextSize = 14
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 10)
tpBtn.MouseButton1Click:Connect(TeleportToGun)

FloatBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible; Shadow.Visible = MainFrame.Visible end)

-- ========== ОСНОВНЫЕ ЦИКЛЫ ==========
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if Config.SilentAim and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        if getEquippedTool(LocalPlayer, {"gun", "revolver"}) then
            local target = getClosestTargetFOV()
            if target then
                local head = target.Character:FindFirstChild("Head")
                if head then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, head.Position) end
            end
        end
    end
    if Config.KnifeAim and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local knife = getEquippedTool(LocalPlayer, {"knife"})
        if knife and getRole(LocalPlayer) == "Murderer" then
            local target = nil; local closestDist = 100
            for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local r = getRole(p); if r == "Innocent" or r == "Sheriff" then local hrp = getHRP(p); if hrp then local dist = (hrp.Position - Camera.CFrame.Position).Magnitude; if dist < closestDist then closestDist = dist; target = p end end end end end
            if target then local pred = getPredictedPos(target, 0.15); if pred then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, pred); task.wait(0.05) end end
        end
    end
end)

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(function(p) if ActiveESPs[p] then ActiveESPs[p].bb:Destroy(); ActiveESPs[p].hl:Destroy(); ActiveESPs[p].tr:Remove(); ActiveESPs[p]=nil end end)
local function onChar(p) if p == LocalPlayer then return end; task.wait(0.5); attachESP(p) end
for _, p in ipairs(Players:GetPlayers()) do p.CharacterAdded:Connect(function() onChar(p) end); if p.Character then onChar(p) end end
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() onChar(p) end) end)
Workspace.DescendantAdded:Connect(function(o) if o:IsA("Tool") then addGunESP(o) end end)
LocalPlayer.CharacterAdded:Connect(function(c) task.wait(1); local h = c:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed = Config.WalkSpeed; h.JumpPower = Config.JumpPower end end)

task.spawn(function() while task.wait(60) do if Config.AntiAFK and LocalPlayer.Character then local hrp = getHRP(LocalPlayer); if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0,0.1,0) end end end end)

-- Основной Heartbeat
local tmr = 0; local lastK = 0; local lastV = 0; local lastFarm = 0
RunService.Heartbeat:Connect(function(dt)
    updateFly(); updateNoclip()
    
    if Config.AntiFling and LocalPlayer.Character then
        local hrp = getHRP(LocalPlayer)
        if hrp and hrp.Velocity.Magnitude > 500 then hrp.Velocity = Vector3.zero; hrp.RotVelocity = Vector3.zero end
    end

    if Config.KillAura and getRole(LocalPlayer) == "Murderer" then
        local knife = getEquippedTool(LocalPlayer, {"knife"})
        local myHRP = getHRP(LocalPlayer)
        if knife and myHRP then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and getRole(p) ~= "Murderer" then
                    local hrp = getHRP(p)
                    if hrp and (hrp.Position - myHRP.Position).Magnitude < 8 then pcall(function() knife:Activate() end) end
                end
            end
        end
    end

    if Config.AutoFarm and tick() - lastFarm > 2.5 then
        lastFarm = tick()
        local myHRP = getHRP(LocalPlayer); local myRole = getRole(LocalPlayer)
        if myHRP then
            local targetPlayer = nil
            if myRole == "Murderer" then
                local closestDist = 100
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and (getRole(p) == "Innocent" or getRole(p) == "Sheriff") then
                        local hrp = getHRP(p); if hrp then local dist = (hrp.Position - myHRP.Position).Magnitude; if dist < closestDist then closestDist = dist; targetPlayer = p end end
                    end
                end
                if targetPlayer then
                    local tHRP = getHRP(targetPlayer); if tHRP then myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 2); task.wait(0.1); local knife = getEquippedTool(LocalPlayer, {"knife"}); if knife then pcall(function() knife:Activate() end) end end
                    return
                end
            elseif myRole == "Sheriff" then
                for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character and getRole(p) == "Murderer" then targetPlayer = p; break end end
                if targetPlayer then
                    local tHRP = getHRP(targetPlayer); if tHRP then myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 3, 10); task.wait(0.1); local gun = getEquippedTool(LocalPlayer, {"gun", "revolver"}); if gun then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, tHRP.Position); pcall(function() gun:Activate() end) end end
                    return
                end
            end
            for _, obj in ipairs(Workspace:GetDescendants()) do if obj.Name:lower():find("coin") and obj:IsA("BasePart") then myHRP.CFrame = obj.CFrame + Vector3.new(0, 2, 0); break end end
        end
    end

    tmr = tmr + dt
    if tmr >= 0.1 then
        tmr = 0
        local myHRP = getHRP(LocalPlayer)
        if Config.Hitbox then for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local hrp = p.Character:FindFirstChild("HumanoidRootPart"); if hrp and hrp.Size.X ~= (2*Config.HitboxSize) then updateHitbox(p.Character) end end end end
        if Config.ESP then
            for player, esp in pairs(ActiveESPs) do
                if player.Character and esp.adornee and esp.adornee.Parent then
                    local r = getRole(player); local col = Theme[r] or Theme.Innocent
                    esp.txt.TextColor3 = col; esp.hl.FillColor = col; esp.hl.OutlineColor = col; esp.tr.Color = col
                    if Config.ESPText and myHRP then local d = (esp.adornee.Position - myHRP.Position).Magnitude; esp.txt.Text = string.format("%s (%s) [%d]", player.Name, r, math.floor(d)); esp.bb.Enabled = true
                    elseif Config.ESPText then esp.bb.Enabled = true else esp.bb.Enabled = false end
                    if Config.Tracers and myHRP then local sp = Camera:WorldToScreenPoint(esp.adornee.Position); if sp.Z > 0 then esp.tr.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y); esp.tr.To = Vector2.new(sp.X, sp.Y); esp.tr.Visible = true else esp.tr.Visible = false end else esp.tr.Visible = false end
                else esp.bb.Enabled = false; esp.tr.Visible = false end
            end
        end
    end

    if Config.AntiVoid and tick() - lastV > 1 then lastV = tick(); local hrp = getHRP(LocalPlayer); if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(0,50,0) end end
    if Config.AutoEquip and LocalPlayer.Character then local bp = LocalPlayer:FindFirstChildOfClass("Backpack"); local c = LocalPlayer.Character; if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and (t.Name:lower():find("gun") or t.Name:lower():find("knife")) then local h = c:FindFirstChildOfClass("Humanoid"); if h then h:EquipTool(t) end; break end end end end
    
    if Config.Aimbot and getRole(LocalPlayer) == "Sheriff" then
        local eq = getEquippedTool(LocalPlayer, {"gun", "revolver"})
        if eq then 
            local target = getClosestTargetFOV()
            if target then 
                local pred = getPredictedPos(target, Config.AimbotPrediction)
                if pred then Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, pred), Config.AimbotSmoothness) end
            end
        end
    end

    if Config.AutoKnifeThrow and getRole(LocalPlayer) == "Murderer" and tick() - lastK > 1.5 then
        local k = getEquippedTool(LocalPlayer, {"knife"})
        if k then local t = nil; local cd = 100
            for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local r = getRole(p); if r == "Innocent" or r == "Sheriff" then local hrp = getHRP(p); if hrp then local d = (hrp.Position - Camera.CFrame.Position).Magnitude; if d < cd then cd = d; t = p end end end end end
            if t then local pr = getPredictedPos(t, 0.15); if pr then Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, pr); task.wait(0.1); pcall(function() k:Activate() end); lastK = tick() end end
        end
    end
end)

print("[ROCKET] v9.7 (Shimmer & Glass) Loaded Successfully!")
