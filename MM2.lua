-- ============================================================================
-- СКРИПТ: AETHERIUM (Murder Mystery 2) — ЗАВЕРШЁННЫЙ КОД
-- 4 вкладки, защита от дублей UI, Heartbeat + task.wait(0.1) ESP
-- ============================================================================

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local SCRIPT_GUI_NAME = "AetheriumMM2_UI"

pcall(function()
	local existing = CoreGui:FindFirstChild(SCRIPT_GUI_NAME)
	if existing then
		existing:Destroy()
	end
	local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui and playerGui:FindFirstChild(SCRIPT_GUI_NAME) then
		playerGui[SCRIPT_GUI_NAME]:Destroy()
	end
end)

if getgenv and getgenv().AetheriumMM2Loaded then
	pcall(function()
		if getgenv().AetheriumMM2Cleanup then
			getgenv().AetheriumMM2Cleanup()
		end
	end)
end
if getgenv then
	getgenv().AetheriumMM2Loaded = true
end

-- ============================================================================
-- БЛОК 1: КОНФИГУРАЦИЯ И СОСТОЯНИЕ
-- ============================================================================

local Config = {
	ESP_Highlight = true,
	ESP_Tracers = false,
	ESP_Gun = true,

	Gun_Aimbot = false,
	Aimbot_SilentNoLook = false,
	Aimbot_Wallbang = false,
	Aimbot_FOV = 180,
	Aimbot_Smooth = 0.15,
	Aimbot_Prediction = 0.12,
	Knife_Aim = false,
	Knife_AutoThrow = false,
	Auto_Equip = false,

	WalkSpeed_Enabled = false,
	WalkSpeed_Value = 22,
	JumpPower_Enabled = false,
	JumpPower_Value = 55,
	Fly_Enabled = false,
	Fly_Speed = 45,
	Noclip_Enabled = false,

	Anti_Void = true,
	Anti_AFK = true,
	Auto_Farm = false,
}

local Connections = {}
local function trackConnection(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

-- ============================================================================
-- БЛОК 2: РОЛИ, КЭШИ И ПОИСК ЦЕЛЕЙ
-- ============================================================================

local ROLE_COLORS = {
	Innocent = Color3.fromRGB(45, 225, 95),
	Murderer = Color3.fromRGB(235, 50, 60),
	Sheriff = Color3.fromRGB(55, 130, 255),
	Hero = Color3.fromRGB(250, 210, 45),
}

local function hasWeapon(player, weaponNameLower)
	if not player then return false end
	local backpack = player:FindFirstChildOfClass("Backpack")
	local char = player.Character

	local function checkContainer(container)
		if not container then return false end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				local n = string.lower(item.Name)
				if string.find(n, weaponNameLower, 1, true) then
					return true
				end
			end
		end
		return false
	end

	return checkContainer(char) or checkContainer(backpack)
end

local function isDroppedGunPart(obj)
	if not obj or not obj:IsA("BasePart") or not obj.Parent or not obj:IsDescendantOf(Workspace) then
		return false
	end
	if obj:FindFirstAncestorOfClass("Tool") then
		return false
	end
	local ancestorModel = obj:FindFirstAncestorOfClass("Model")
	if ancestorModel and ancestorModel:FindFirstChildOfClass("Humanoid") then
		return false
	end
	local n = string.lower(obj.Name)
	if n == "gunrop" or n == "gunhandle" or n == "revolver" or string.find(n, "gun", 1, true) then
		return true
	end
	return false
end

local function scanDroppedGunParts()
	local guns = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if isDroppedGunPart(obj) then
			table.insert(guns, obj)
		end
	end
	return guns
end

local cachedDroppedGuns = {}
local lastGunScanTime = 0

local function getCachedDroppedGuns(forceRefresh)
	local now = os.clock()
	if not forceRefresh and (now - lastGunScanTime) < 0.5 then
		local valid = {}
		for _, part in ipairs(cachedDroppedGuns) do
			if isDroppedGunPart(part) then
				table.insert(valid, part)
			end
		end
		cachedDroppedGuns = valid
		return cachedDroppedGuns
	end

	lastGunScanTime = now
	cachedDroppedGuns = scanDroppedGunParts()
	return cachedDroppedGuns
end

local function isSheriffDroppedGunPresent()
	return #getCachedDroppedGuns(false) > 0
end

local cachedCoins = {}
local lastCoinScanTime = 0

local function isCoinPart(obj)
	if not obj or not obj:IsA("BasePart") or not obj.Parent or not obj:IsDescendantOf(Workspace) then
		return false
	end
	return obj.Name == "Coin_Server" or string.find(string.lower(obj.Name), "coin", 1, true) ~= nil
end

local function getCachedCoins()
	local now = os.clock()
	if (now - lastCoinScanTime) < 1.5 then
		local valid = {}
		for _, c in ipairs(cachedCoins) do
			if isCoinPart(c) then
				table.insert(valid, c)
			end
		end
		cachedCoins = valid
		return cachedCoins
	end

	lastCoinScanTime = now
	local found = {}
	local coinContainer = Workspace:FindFirstChild("CoinContainer")
	local searchRoot = coinContainer or Workspace

	for _, obj in ipairs(searchRoot:GetDescendants()) do
		if isCoinPart(obj) then
			table.insert(found, obj)
		end
	end
	cachedCoins = found
	return cachedCoins
end

local function getPlayerRole(player)
	local murderer = nil
	local gunHolder = nil

	for _, plr in ipairs(Players:GetPlayers()) do
		if hasWeapon(plr, "knife") then
			murderer = plr
		end
		if hasWeapon(plr, "gun") or hasWeapon(plr, "revolver") then
			gunHolder = plr
		end
	end

	if player == murderer then
		return "Murderer"
	end
	if player == gunHolder then
		if isSheriffDroppedGunPresent() then
			return "Hero"
		end
		return "Sheriff"
	end
	return "Innocent"
end

local function getCharacterRoot(player)
	local char = player and player.Character
	if not char then return nil, nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return nil, nil
	end
	return hrp, head or hrp
end

local function findMurdererTarget()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and getPlayerRole(plr) == "Murderer" then
			local hrp, head = getCharacterRoot(plr)
			if hrp then
				local aimPart = head or hrp
				local predictedPos = aimPart.Position + (hrp.AssemblyLinearVelocity * Config.Aimbot_Prediction)
				return plr, hrp, predictedPos
			end
		end
	end
	return nil, nil, nil
end

local function findNearestTarget(maxFov)
	if not Camera then
		Camera = Workspace.CurrentCamera
	end
	if not Camera then return nil, nil, nil end

	local bestPlr, bestHrp, bestPos = nil, nil, nil
	local bestMetric = math.huge
	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local hrp, head = getCharacterRoot(plr)
			if hrp then
				local part = head or hrp
				local predPos = part.Position + (hrp.AssemblyLinearVelocity * Config.Aimbot_Prediction)
				local screenPos, onScreen = Camera:WorldToViewportPoint(predPos)
				if onScreen and screenPos.Z > 0 then
					local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if dist2D <= maxFov and dist2D < bestMetric then
						bestMetric = dist2D
						bestPlr = plr
						bestHrp = hrp
						bestPos = predPos
					end
				end
			end
		end
	end

	return bestPlr, bestHrp, bestPos
end

-- ============================================================================
-- БЛОК 3: ВИЗУАЛ (ESP)
-- ============================================================================

local Highlights = {}
local TracerLines = {}
local GunBillboards = {}

local function clearESP()
	for plr, hl in pairs(Highlights) do
		pcall(function() hl:Destroy() end)
		Highlights[plr] = nil
	end
	for plr, line in pairs(TracerLines) do
		pcall(function() line:Remove() end)
		TracerLines[plr] = nil
	end
	for obj, bb in pairs(GunBillboards) do
		pcall(function() bb:Destroy() end)
		GunBillboards[obj] = nil
	end
end

local function updateESP()
	if not Camera then
		Camera = Workspace.CurrentCamera
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local role = getPlayerRole(plr)
			local color = ROLE_COLORS[role] or ROLE_COLORS.Innocent

			if Config.ESP_Highlight and char and hrp and hum and hum.Health > 0 then
				local hl = Highlights[plr]
				if not hl or not hl.Parent then
					hl = Instance.new("Highlight")
					hl.Name = "Aetherium_HL"
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency = 0.45
					hl.OutlineTransparency = 0
					hl.Parent = char
					Highlights[plr] = hl
				end
				hl.Adornee = char
				hl.FillColor = color
				hl.OutlineColor = color
			elseif Highlights[plr] then
				pcall(function() Highlights[plr]:Destroy() end)
				Highlights[plr] = nil
			end

			if Config.ESP_Tracers and Drawing and Camera and hrp and hum and hum.Health > 0 then
				local line = TracerLines[plr]
				if not line then
					line = Drawing.new("Line")
					line.Thickness = 1.6
					line.Transparency = 0.85
					TracerLines[plr] = line
				end
				local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
				line.Color = color
				if onScreen and pos.Z > 0 then
					line.From = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
					line.To = Vector2.new(pos.X, pos.Y)
					line.Visible = true
				else
					line.Visible = false
				end
			elseif TracerLines[plr] then
				pcall(function() TracerLines[plr]:Remove() end)
				TracerLines[plr] = nil
			end
		end
	end

	for plr, hl in pairs(Highlights) do
		if not plr.Parent then
			pcall(function() hl:Destroy() end)
			Highlights[plr] = nil
		end
	end
	for plr, line in pairs(TracerLines) do
		if not plr.Parent then
			pcall(function() line:Remove() end)
			TracerLines[plr] = nil
		end
	end

	local activeGuns = {}
	if Config.ESP_Gun then
		for _, obj in ipairs(getCachedDroppedGuns(false)) do
			activeGuns[obj] = true
			if not GunBillboards[obj] then
				local bb = Instance.new("BillboardGui")
				bb.Name = "Aetherium_GunESP"
				bb.Adornee = obj
				bb.Size = UDim2.new(0, 90, 0, 26)
				bb.StudsOffset = Vector3.new(0, 1.5, 0)
				bb.AlwaysOnTop = true
				bb.Parent = CoreGui

				local tag = Instance.new("TextLabel")
				tag.Size = UDim2.new(1, 0, 1, 0)
				tag.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
				tag.BackgroundTransparency = 0.25
				tag.TextColor3 = Color3.fromRGB(255, 225, 70)
				tag.Font = Enum.Font.GothamBold
				tag.TextSize = 12
				tag.Text = "GUN"
				tag.Parent = bb

				Instance.new("UICorner", tag).CornerRadius = UDim.new(0, 6)
				GunBillboards[obj] = bb
			end
		end
	end

	for obj, bb in pairs(GunBillboards) do
		if not activeGuns[obj] or not isDroppedGunPart(obj) then
			pcall(function() bb:Destroy() end)
			GunBillboards[obj] = nil
		end
	end
end

task.spawn(function()
	while getgenv and getgenv().AetheriumMM2Loaded do
		pcall(updateESP)
		task.wait(0.1)
	end
end)

-- ============================================================================
-- БЛОК 4: БОЙ
-- ============================================================================

local function getEquippedTool(keyword)
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") and string.find(string.lower(item.Name), keyword, 1, true) then
			return item
		end
	end
	return nil
end

local function equipToolByKeyword(keyword)
	local char = LocalPlayer and LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local backpack = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack")
	if not char or not hum or not backpack then return nil end

	local equipped = getEquippedTool(keyword)
	if equipped then return equipped end

	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and string.find(string.lower(item.Name), keyword, 1, true) then
			pcall(function()
				hum:EquipTool(item)
			end)
			return item
		end
	end
	return nil
end

local function applySilentNoLookHit(targetPos)
	if not Config.Aimbot_SilentNoLook or not targetPos then return end
	local char = LocalPlayer and LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local gun = getEquippedTool("gun") or getEquippedTool("revolver")
	if not gun then return end

	for _, desc in ipairs(gun:GetDescendants()) do
		if desc:IsA("RemoteEvent") then
			pcall(function()
				desc:FireServer(targetPos, CFrame.lookAt(hrp.Position, targetPos))
			end)
		end
	end
end

local mtHookApplied = false
pcall(function()
	if hookmetamethod and not mtHookApplied then
		mtHookApplied = true
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod and getnamecallmethod()
			if not (checkcaller and checkcaller()) and (Config.Aimbot_SilentNoLook or Config.Aimbot_Wallbang) then
				local _, _, murdPos = findMurdererTarget()
				local targetPos = murdPos

				if method == "Raycast" and self == Workspace and targetPos then
					local args = { ... }
					local origin = args[1]
					if typeof(origin) == "Vector3" then
						local dir = (targetPos - origin)
						if Config.Aimbot_SilentNoLook and dir.Magnitude > 0 then
							args[2] = dir.Unit * math.max(dir.Magnitude + 10, 50)
							return oldNamecall(self, table.unpack(args))
						end
					end
				elseif method == "FindPartOnRayWithIgnoreList" and self == Workspace and targetPos then
					local args = { ... }
					if Config.Aimbot_Wallbang and typeof(args[3]) == "table" then
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr.Character then
								table.insert(args[3], plr.Character)
							end
						end
						return oldNamecall(self, table.unpack(args))
					end
				end
			end
			return oldNamecall(self, ...)
		end)
	end
end)

local function stepCombat(dt)
	local char = LocalPlayer and LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hrp then return end

	if not Camera then
		Camera = Workspace.CurrentCamera
	end

	if Config.Auto_Equip then
		local myRole = getPlayerRole(LocalPlayer)
		if myRole == "Murderer" then
			equipToolByKeyword("knife")
		elseif myRole == "Sheriff" or myRole == "Hero" then
			if not equipToolByKeyword("gun") then
				equipToolByKeyword("revolver")
			end
		end
	end

	local gun = getEquippedTool("gun") or getEquippedTool("revolver")
	if gun and Camera then
		local _, _, murdPos = findMurdererTarget()
		local targetPos = murdPos

		if Config.Aimbot_SilentNoLook and targetPos then
			applySilentNoLookHit(targetPos)
		elseif Config.Gun_Aimbot then
			if not targetPos then
				local _, _, nearPos = findNearestTarget(Config.Aimbot_FOV)
				targetPos = nearPos
			end
			if targetPos then
				local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
				local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
				local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
				if onScreen and screenPos.Z > 0 and dist2D <= Config.Aimbot_FOV then
					local desiredCFrame = CFrame.lookAt(Camera.CFrame.Position, targetPos)
					local alpha = math.clamp(1 - Config.Aimbot_Smooth, 0.05, 1)
					Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, alpha)
				end
			end
		end
	end

	local knife = getEquippedTool("knife")
	if knife and (Config.Knife_Aim or Config.Knife_AutoThrow) then
		local _, targetHrp, targetPos = findNearestTarget(Config.Aimbot_FOV)
		if targetHrp and targetPos then
			if Config.Knife_Aim then
				local lookPos = Vector3.new(targetHrp.Position.X, hrp.Position.Y, targetHrp.Position.Z)
				hrp.CFrame = CFrame.lookAt(hrp.Position, lookPos)
			end
			if Config.Knife_AutoThrow then
				local dist = (targetHrp.Position - hrp.Position).Magnitude
				if dist <= 65 then
					pcall(function()
						knife:Activate()
					end)
				end
			end
		end
	end
end

-- ============================================================================
-- БЛОК 5: ДВИЖЕНИЕ
-- ============================================================================

local flyBodyGyro, flyBodyVel
local appliedSpeed, appliedJump = false, false

local function stopFly()
	if flyBodyGyro then pcall(function() flyBodyGyro:Destroy() end) flyBodyGyro = nil end
	if flyBodyVel then pcall(function() flyBodyVel:Destroy() end) flyBodyVel = nil end
end

if LocalPlayer then
	trackConnection(LocalPlayer.CharacterAdded:Connect(function()
		appliedSpeed = false
		appliedJump = false
		stopFly()
	end))
end

local function getMoveDirection(hum)
	if hum and hum.MoveDirection.Magnitude > 0.05 then
		return hum.MoveDirection.Unit
	end
	if not Camera then return Vector3.zero end
	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
	if dir.Magnitude > 0 then
		return dir.Unit
	end
	return Vector3.zero
end

local function stepMovement()
	local char = LocalPlayer and LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not hrp then
		stopFly()
		return
	end

	if Config.WalkSpeed_Enabled then
		hum.WalkSpeed = Config.WalkSpeed_Value
		appliedSpeed = true
	elseif appliedSpeed then
		hum.WalkSpeed = 16
		appliedSpeed = false
	end

	if Config.JumpPower_Enabled then
		hum.UseJumpPower = true
		hum.JumpPower = Config.JumpPower_Value
		appliedJump = true
	elseif appliedJump then
		hum.UseJumpPower = true
		hum.JumpPower = 50
		appliedJump = false
	end

	if Config.Noclip_Enabled then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end

	if Config.Fly_Enabled and Camera then
		if not flyBodyGyro or not flyBodyGyro.Parent then
			flyBodyGyro = Instance.new("BodyGyro")
			flyBodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
			flyBodyGyro.P = 1e4
			flyBodyGyro.CFrame = Camera.CFrame
			flyBodyGyro.Parent = hrp
		end
		if not flyBodyVel or not flyBodyVel.Parent then
			flyBodyVel = Instance.new("BodyVelocity")
			flyBodyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
			flyBodyVel.Velocity = Vector3.zero
			flyBodyVel.Parent = hrp
		end

		local moveDir = getMoveDirection(hum)
		local vertical = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
			vertical += 0.45
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			vertical -= 0.45
		end

		local finalDir = (moveDir + Vector3.new(0, vertical, 0))
		if finalDir.Magnitude > 0 then
			finalDir = finalDir.Unit
		end

		flyBodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Camera.CFrame.LookVector)
		flyBodyVel.Velocity = finalDir * Config.Fly_Speed
	else
		stopFly()
	end
end

-- ============================================================================
-- БЛОК 6: ПРОЧЕЕ
-- ============================================================================

local function smartTeleportToGun()
	local char = LocalPlayer and LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end

	local guns = getCachedDroppedGuns(true)
	if #guns > 0 then
		hrp.CFrame = guns[1].CFrame + Vector3.new(0, 2.5, 0)
		return true
	end
	return false
end

local lastFarmStep = 0
local function stepMisc()
	local char = LocalPlayer and LocalPlayer.Characterlocal lastFarmStep = 0
local function stepMisc()
	local char = LocalPlayer and LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hrp or not hum then return end

	if Config.Anti_Void and hrp.Position.Y < -45 then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(0, 25, 0)
	end

	if Config.Auto_Farm and (os.clock() - lastFarmStep) > 0.35 then
		lastFarmStep = os.clock()
		local role = getPlayerRole(LocalPlayer)

		if role == "Murderer" then
			local _, targetHrp = findNearestTarget(9999)
			if targetHrp then
				hum:MoveTo(targetHrp.Position)
			end
		else
			local nearestCoin = nil
			local bestDist = math.huge
			for _, coin in ipairs(getCachedCoins()) do
				local d = (coin.Position - hrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					nearestCoin = coin
				end
			end
			if nearestCoin then
				hum:MoveTo(nearestCoin.Position)
			end
		end
	end
end

if LocalPlayer then
	trackConnection(LocalPlayer.Idled:Connect(function()
		if Config.Anti_AFK then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))
end

-- ============================================================================
-- БЛОК 7: ЦИКЛ HEARTBEAT
-- ============================================================================

trackConnection(RunService.Heartbeat:Connect(function(dt)
	pcall(stepMovement)
	pcall(stepCombat, dt)
	pcall(stepMisc)
end))

-- ============================================================================
-- БЛОК 8: ИНТЕРФЕЙС (4 ВКЛАДКИ + СЛАЙДЕРЫ)
-- ============================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = SCRIPT_GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local uiParentSuccess = pcall(function()
	ScreenGui.Parent = CoreGui
end)
if not uiParentSuccess and LocalPlayer then
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Theme = {
	Bg = Color3.fromRGB(14, 16, 24),
	Panel = Color3.fromRGB(22, 26, 38),
	PanelHover = Color3.fromRGB(30, 35, 50),
	Accent = Color3.fromRGB(115, 92, 255),
	AccentSoft = Color3.fromRGB(58, 48, 128),
	Text = Color3.fromRGB(242, 245, 255),
	Muted = Color3.fromRGB(145, 155, 180),
	Border = Color3.fromRGB(42, 49, 70),
	On = Color3.fromRGB(55, 215, 130),
	Off = Color3.fromRGB(52, 58, 76),
}

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "OpenMenuButton"
ToggleBtn.Size = UDim2.new(0, 130, 0, 36)
ToggleBtn.Position = UDim2.new(0, 16, 0, 16)
ToggleBtn.BackgroundColor3 = Theme.Panel
ToggleBtn.TextColor3 = Theme.Text
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 13
ToggleBtn.Text = "AETHERIUM"
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 10)
local btnStroke = Instance.new("UIStroke", ToggleBtn)
btnStroke.Color = Theme.Accent
btnStroke.Thickness = 1.2

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainWindow"
MainFrame.Size = UDim2.new(0, 520, 0, 370)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -185)
MainFrame.BackgroundColor3 = Theme.Bg
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Theme.Border
mainStroke.Thickness = 1.2

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Theme.Panel
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -24, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextColor3 = Theme.Text
TitleLabel.Text = "AETHERIUM  •  MM2"
TitleLabel.Parent = TopBar

do
	local draggingWin = false
	local dragStart, startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingWin = true
			dragStart = input.Position
			startPos = MainFrame.Position
		end
	end)

	trackConnection(UserInputService.InputChanged:Connect(function(input)
		if draggingWin and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	trackConnection(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingWin = false
		end
	end))
end

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(0, 138, 1, -56)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundColor3 = Theme.Panel
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 10)

local tabLayout = Instance.new("UIListLayout", TabBar)
tabLayout.Padding = UDim.new(0, 6)
local tabPad = Instance.new("UIPadding", TabBar)
tabPad.PaddingTop = UDim.new(0, 8)
tabPad.PaddingLeft = UDim.new(0, 8)
tabPad.PaddingRight = UDim.new(0, 8)

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -164, 1, -56)
ContentArea.Position = UDim2.new(0, 154, 0, 50)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local Pages = {}
local TabButtons = {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "_Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = Theme.Accent
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = ContentArea

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0, 8)
	local pad = Instance.new("UIPadding", page)
	pad.PaddingRight = UDim.new(0, 6)

	Pages[name] = page
	return page
end

local function selectTab(name)
	for pName, page in pairs(Pages) do
		page.Visible = (pName == name)
	end
	for tName, btn in pairs(TabButtons) do
		local active = (tName == name)
		TweenService:Create(btn, TweenInfo.new(0.16), {
			BackgroundColor3 = active and Theme.Accent or Theme.PanelHover,
			TextColor3 = active and Color3.new(1, 1, 1) or Theme.Muted,
		}):Play()
	end
end

local function createTabButton(name, displayText)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Theme.PanelHover
	btn.TextColor3 = Theme.Muted
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Text = displayText
	btn.Parent = TabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	TabButtons[name] = btn

	btn.MouseButton1Click:Connect(function()
		selectTab(name)
	end)
	createPage(name)
end

local function addToggle(pageName, labelText, initialState, onChanged)
	local page = Pages[pageName]
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = Theme.Panel
	row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 13
	lbl.TextColor3 = Theme.Text
	lbl.Text = labelText
	lbl.Parent = row

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.new(0, 44, 0, 24)
	sw.Position = UDim2.new(1, -54, 0.5, -12)
	sw.BackgroundColor3 = initialState and Theme.On or Theme.Off
	sw.Text = ""
	sw.Parent = row
	Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = initialState and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = sw
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = initialState
	sw.MouseButton1Click:Connect(function()
		state = not state
		TweenService:Create(sw, TweenInfo.new(0.15), {
			BackgroundColor3 = state and Theme.On or Theme.Off
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		}):Play()
		if onChanged then
			pcall(onChanged, state)
		end
	end)
end

local function addSlider(pageName, labelText, minVal, maxVal, defaultVal, decimals, onChanged)
	local page = Pages[pageName]
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 50)
	row.BackgroundColor3 = Theme.Panel
	row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local topLbl = Instance.new("TextLabel")
	topLbl.Size = UDim2.new(1, -24, 0, 20)
	topLbl.Position = UDim2.new(0, 12, 0, 4)
	topLbl.BackgroundTransparency = 1
	topLbl.TextXAlignment = Enum.TextXAlignment.Left
	topLbl.Font = Enum.Font.GothamMedium
	topLbl.TextSize = 12
	topLbl.TextColor3 = Theme.Text

	local function formatVal(v)
		if decimals and decimals > 0 then
			return string.format("%." .. tostring(decimals) .. "f", v)
		end
		return tostring(math.floor(v + 0.5))
	end

	topLbl.Text = labelText .. ": " .. formatVal(defaultVal)
	topLbl.Parent = row

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -24, 0, 8)
	bar.Position = UDim2.new(0, 12, 0, 30)
	bar.BackgroundColor3 = Theme.Off
	bar.Parent = row
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local ratio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = Theme.Accent
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local dragging = false
	local function updateFromInput(inputPosX)
		local rel = math.clamp((inputPosX - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local val = minVal + (maxVal - minVal) * rel
		if not decimals or decimals == 0 then
			val = math.floor(val + 0.5)
		end
		fill.Size = UDim2.new(rel, 0, 1, 0)
		topLbl.Text = labelText .. ": " .. formatVal(val)
		if onChanged then
			pcall(onChanged, val)
		end
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input.Position.X)
		end
	end)

	trackConnection(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position.X)
		end
	end))

	trackConnection(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

local function addButton(pageName, labelText, onClick)
	local page = Pages[pageName]
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Theme.AccentSoft
	btn.TextColor3 = Theme.Text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Text = labelText
	btn.Parent = page
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	btn.MouseButton1Click:Connect(function()
		if onClick then
			pcall(onClick)
		end
	end)
end

createTabButton("Visual", "1. Визуал")
createTabButton("Combat", "2. Бой")
createTabButton("Movement", "3. Движение")
createTabButton("Misc", "4. Прочее")

addToggle("Visual", "Highlight игроков (сквозь стены)", Config.ESP_Highlight, function(v)
	Config.ESP_Highlight = v
	if not v then clearESP() end
end)
addToggle("Visual", "Трассеры до игроков", Config.ESP_Tracers, function(v)
	Config.ESP_Tracers = v
	if not v then clearESP() end
end)
addToggle("Visual", "ESP выпавшего оружия (Gun/Revolver)", Config.ESP_Gun, function(v)
	Config.ESP_Gun = v
	if not v then clearESP() end
end)

addToggle("Combat", "Аимбот Пистолета", Config.Gun_Aimbot, function(v) Config.Gun_Aimbot = v end)
addToggle("Combat", "Попадание без наводки и спиной (360°)", Config.Aimbot_SilentNoLook, function(v) Config.Aimbot_SilentNoLook = v end)
addToggle("Combat", "Wallbang (сквозь стены)", Config.Aimbot_Wallbang, function(v) Config.Aimbot_Wallbang = v end)
addSlider("Combat", "FOV", 50, 400, Config.Aimbot_FOV, 0, function(v) Config.Aimbot_FOV = v end)
addSlider("Combat", "Smooth", 0.05, 0.5, Config.Aimbot_Smooth, 2, function(v) Config.Aimbot_Smooth = v end)
addSlider("Combat", "Prediction", 0, 0.4, Config.Aimbot_Prediction, 2, function(v) Config.Aimbot_Prediction = v end)
addToggle("Combat", "Наводка Ножа", Config.Knife_Aim, function(v) Config.Knife_Aim = v end)
addToggle("Combat", "Авто-бросок Ножа", Config.Knife_AutoThrow, function(v) Config.Knife_AutoThrow = v end)
addToggle("Combat", "Авто-экипировка", Config.Auto_Equip, function(v) Config.Auto_Equip = v end)

addToggle("Movement", "Скорость (WalkSpeed)", Config.WalkSpeed_Enabled, function(v) Config.WalkSpeed_Enabled = v end)
addSlider("Movement", "Значение скорости", 16, 60, Config.WalkSpeed_Value, 0, function(v) Config.WalkSpeed_Value = v end)
addToggle("Movement", "Прыжок (JumpPower)", Config.JumpPower_Enabled, function(v) Config.JumpPower_Enabled = v end)
addSlider("Movement", "Сила прыжка", 50, 120, Config.JumpPower_Value, 0, function(v) Config.JumpPower_Value = v end)
addToggle("Movement", "Fly (Полет + мобильный джойстик)", Config.Fly_Enabled, function(v)
	Config.Fly_Enabled = v
	if not v then stopFly() end
end)
addToggle("Movement", "Noclip", Config.Noclip_Enabled, function(v) Config.Noclip_Enabled = v end)

addButton("Misc", "Умный Телепорт к оружию", function()
	smartTeleportToGun()
end)
addToggle("Misc", "Anti-Void", Config.Anti_Void, function(v) Config.Anti_Void = v end)
addToggle("Misc", "Anti-AFK", Config.Anti_AFK, function(v) Config.Anti_AFK = v end)
addToggle("Misc", "Умный Auto-Farm (по роли)", Config.Auto_Farm, function(v) Config.Auto_Farm = v end)

selectTab("Visual")

ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

if getgenv then
	getgenv().AetheriumMM2Cleanup = function()
		getgenv().AetheriumMM2Loaded = false
		stopFly()
		clearESP()
		for _, c in ipairs(Connections) do
			pcall(function() c:Disconnect() end)
		end
		Connections = {}
		pcall(function() ScreenGui:Destroy() end)
		getgenv().AetheriumMM2Cleanup = nil
	end
end

print("[AETHERIUM] Успешно загружен!")
    
