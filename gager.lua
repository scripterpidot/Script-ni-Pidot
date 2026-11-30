local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer
local mouse = lp:GetMouse()

local guiParent = (gethui and gethui()) or CoreGui

local function destroyOldGui(name)
	local a = guiParent:FindFirstChild(name)
	if a then a:Destroy() end
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if pg then
		local b = pg:FindFirstChild(name)
		if b then b:Destroy() end
	end
end

destroyOldGui("ScriptNiPidot_GagerV2")

local WeaponDecalRefs = {
	["Desert Eagle"] = "",
	["M4A1"] = "",
	["Barrett"] = "",
}

local AreaTeleports = {
	{
		area = "Bulacan",
		spots = {
			{ label = "Terminal (To Guiguinto)", pos = Vector3.new(-14.79, 12.83, -3018.69) },
			{ label = "Terminal (To Balagtas)", pos = Vector3.new(-632.37, 14.74, -3206.32) },
			{ label = "Terminal (To Malolos)", pos = Vector3.new(-1205.33, 13.08, -3020.24) },
			{ label = "Drop-off", pos = Vector3.new(-1477.34, 12.91, -3459.75) },
			{ label = "Gas Station", pos = Vector3.new(-593.26, 12.91, -2836.77) },
			{ label = "Sari-Sari Store", pos = Vector3.new(-1411.71, 13.86, -3026.21) },
		},
	},
	{
		area = "Balagtas",
		spots = {
			{ label = "Terminal (To Bulacan)", pos = Vector3.new(-3847.87, 12.71, 3142.61) },
			{ label = "Drop-off", pos = Vector3.new(-3893.62, 12.84, 3309.32) },
			{ label = "Gas Station", pos = Vector3.new(-3524.39, 13.81, 3146.65) },
			{ label = "Sari-Sari Store", pos = Vector3.new(-3744.12, 13.08, 3164.77) },
		},
	},
	{
		area = "Guiguinto",
		spots = {
			{ label = "Terminal (To Bulacan)", pos = Vector3.new(1009.46, 12.71, 3189.37) },
			{ label = "Drop-off", pos = Vector3.new(1079.90, 13.89, 3246.87) },
			{ label = "Gas Station", pos = Vector3.new(1078.64, 13.89, 3249.84) },
			{ label = "Sari-Sari Store", pos = Vector3.new(995.06, 12.97, 3195.20) },
		},
	},
	{
		area = "Malolos",
		spots = {
			{ label = "Terminal (To Bulacan)", pos = Vector3.new(17599.16, 12.91, -1204.12) },
			{ label = "Drop-off", pos = Vector3.new(17782.41, 12.91, -1074.10) },
			{ label = "Gas Station", pos = Vector3.new(9525.39, 13.44, -4991.11) },
			{ label = "Sari-Sari Store", pos = Vector3.new(17970.17, 12.93, -883.77) },
		},
	},
	{
		area = "Facilities",
		spots = {
			{ label = "Talyer", pos = Vector3.new(-415.86, 12.84, 651.76) },
			{ label = "LTO", pos = Vector3.new(1131.88, 12.76, 3110.63) },
			{ label = "LTFRB", pos = Vector3.new(1121.93, 12.59, 3094.63) },
		},
	},
}

local bgMain = Color3.fromRGB(10, 10, 12)
local bgCard = Color3.fromRGB(18, 18, 21)
local bgRow = Color3.fromRGB(25, 25, 29)
local fgWhite = Color3.fromRGB(245, 245, 248)
local fgMuted = Color3.fromRGB(165, 165, 174)
local accentRed = Color3.fromRGB(215, 38, 56)
local borderSubtle = Color3.fromRGB(55, 55, 62)
local bulletYellow = Color3.fromRGB(255, 232, 55)

local walkSpeedVal = 16
local jumpPowerVal = 50
local shiftOnlyWalkSpeed = true
local speedToggleEnabled = false
local jumpToggleEnabled = false
local noclipEnabled = false
local flyEnabled = false
local flySpeedVal = 75
local npcChamsEnabled = false
local autoFarmEnabled = false

local keybinds = {
	speed = nil,
	jump = nil,
	noclip = nil,
	fly = nil,
	npcchams = nil,
	autofarm = nil,
}

local waitingBindFor = nil
local bindButtons = {}
local toggleRefreshers = {}
local chamsMap = {}

local function getCharParts()
	local char = lp.Character
	if not char then return nil, nil, nil end
	local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	local hum = char:FindFirstChildOfClass("Humanoid")
	return char, hrp, hum
end

local sg = Instance.new("ScreenGui")
sg.Name = "ScriptNiPidot_GagerV2"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(430, 575)
main.Position = UDim2.new(0.5, -215, 0.5, -287)
main.BackgroundColor3 = bgMain
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = accentRed
mainStroke.Thickness = 1.5

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = bgCard
topBar.BorderSizePixel = 0
topBar.Parent = main
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)
local topStroke = Instance.new("UIStroke", topBar)
topStroke.Color = borderSubtle
topStroke.Thickness = 1

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -50, 1, 0)
titleLbl.Position = UDim2.fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "SCRIPT NI PIDOT V2  [DEL]"
titleLbl.TextColor3 = fgWhite
titleLbl.Font = Enum.Font.Code
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -34, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(38, 14, 18)
closeBtn.Text = "X"
closeBtn.TextColor3 = accentRed
closeBtn.Font = Enum.Font.Code
closeBtn.TextSize = 14
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
local closeStroke = Instance.new("UIStroke", closeBtn)
closeStroke.Color = accentRed
closeStroke.Thickness = 1

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 26)
statusLbl.Position = UDim2.fromOffset(10, 44)
statusLbl.BackgroundColor3 = bgCard
statusLbl.Text = "Ready  |  Press [Delete] to hide/show"
statusLbl.TextColor3 = fgMuted
statusLbl.Font = Enum.Font.Code
statusLbl.TextSize = 11
statusLbl.TextWrapped = true
statusLbl.Parent = main
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 5)
local statusStroke = Instance.new("UIStroke", statusLbl)
statusStroke.Color = borderSubtle
statusStroke.Thickness = 1

local tabNames = { "Farming", "Teleport", "Character", "Utilities", "Extras" }
local tabHolder = Instance.new("Frame")
tabHolder.Size = UDim2.new(1, -20, 0, 30)
tabHolder.Position = UDim2.fromOffset(10, 76)
tabHolder.BackgroundTransparency = 1
tabHolder.Parent = main

local tabButtons = {}
local tabPages = {}

local function selectTab(name)
	for tName, page in pairs(tabPages) do
		local active = (tName == name)
		page.Visible = active
		local btn = tabButtons[tName]
		if btn then
			btn.BackgroundColor3 = active and accentRed or bgCard
			btn.TextColor3 = active and fgWhite or fgMuted
		end
	end
end

for idx, tName in ipairs(tabNames) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #tabNames, -3, 1, 0)
	btn.Position = UDim2.new((idx - 1) / #tabNames, idx == 1 and 0 or 2, 0, 0)
	btn.BackgroundColor3 = bgCard
	btn.Text = tName
	btn.TextColor3 = fgMuted
	btn.Font = Enum.Font.Code
	btn.TextSize = 11
	btn.Parent = tabHolder
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	local bs = Instance.new("UIStroke", btn)
	bs.Color = borderSubtle
	bs.Thickness = 1
	tabButtons[tName] = btn

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -20, 1, -118)
	page.Position = UDim2.fromOffset(10, 112)
	page.BackgroundTransparency = 1
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = accentRed
	page.Visible = false
	page.Parent = main

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	tabPages[tName] = page

	btn.MouseButton1Click:Connect(function()
		selectTab(tName)
	end)
end

local bv, bg
local renderConn
local stepConn
local inputConn
local chamsScanConn

local function isPassengerModel(model)
	local n = string.lower(model.Name)
	if n:find("passenger") or n:find("commuter") then
		return true
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("TextLabel") then
			local txt = string.lower(d.Text or "")
			if txt:find("passenger") or txt:find("commuter") then
				return true
			end
		elseif d:IsA("ProximityPrompt") then
			local ptxt = string.lower((d.ObjectText or "") .. " " .. (d.ActionText or ""))
			if ptxt:find("passenger") or ptxt:find("commuter") then
				return true
			end
		end
	end
	return false
end

local function clearNpcChams()
	for model, hl in pairs(chamsMap) do
		if hl then hl:Destroy() end
		chamsMap[model] = nil
	end
end

local function attachNpcChams(model)
	if chamsMap[model] or not model or not model.Parent then return end
	if Players:GetPlayerFromCharacter(model) ~= nil then return end
	if isPassengerModel(model) then return end
	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model:FindFirstChildWhichIsA("BasePart")
	if not hum or not root then return end

	local hl = Instance.new("Highlight")
	hl.Name = "PidotNpcChams"
	hl.Adornee = model
	hl.FillColor = accentRed
	hl.FillTransparency = 0.55
	hl.OutlineColor = fgWhite
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = sg

	chamsMap[model] = hl
end

local function scanNpcChams()
	if not npcChamsEnabled then return end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
			attachNpcChams(obj.Parent)
		end
	end
end

local function setNoclipParts(state)
	local char = lp.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if state then
				part.CanCollide = false
			elseif part.Name ~= "HumanoidRootPart" then
				part.CanCollide = true
			end
		end
	end
end

local function stopFlight()
	flyEnabled = false
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local _, _, hum = getCharParts()
	if hum then
		hum.PlatformStand = false
	end
end

local function startFlight()
	stopFlight()
	local _, hrp, hum = getCharParts()
	if not hrp or not hum then
		statusLbl.Text = "Character not ready for fly"
		return
	end
	flyEnabled = true
	hum.PlatformStand = true

	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	bv.Velocity = Vector3.zero
	bv.Parent = hrp

	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	bg.P = 9000
	bg.D = 500
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp
end

local function teleportToPos(targetVec, labelText)
	local char, hrp, hum = getCharParts()
	if not char or not hrp or not hum then
		statusLbl.Text = "Character not spawned"
		return
	end
	if hum.SeatPart then
		hum.Sit = false
		task.wait(0.05)
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	char:PivotTo(CFrame.new(targetVec))
	statusLbl.Text = "TP -> " .. tostring(labelText or "Coord")
end

local function spawnYellowTracer(originPos, targetPos)
	local dist = (targetPos - originPos).Magnitude
	if dist < 0.2 then return end
	local tracer = Instance.new("Part")
	tracer.Name = "PidotYellowTracer"
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = bulletYellow
	tracer.Size = Vector3.new(0.12, 0.12, math.min(dist, 250))
	tracer.CFrame = CFrame.lookAt(originPos, targetPos) * CFrame.new(0, 0, -tracer.Size.Z * 0.5)
	tracer.Parent = workspace
	Debris:AddItem(tracer, 0.08)
end

local function buildWeaponTool(weaponName, config)
	local existing = lp.Backpack:FindFirstChild(weaponName)
	if existing then existing:Destroy() end
	local char = lp.Character
	local equipped = char and char:FindFirstChild(weaponName)
	if equipped then equipped:Destroy() end

	local tool = Instance.new("Tool")
	tool.Name = weaponName
	tool.RequiresHandle = true
	tool.CanBeDropped = false

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = config.handleSize
	handle.Material = Enum.Material.Metal
	handle.Color = Color3.fromRGB(22, 22, 26)
	handle.Parent = tool

	local barrel = Instance.new("Part")
	barrel.Name = "Barrel"
	barrel.Size = config.barrelSize
	barrel.Material = Enum.Material.Metal
	barrel.Color = Color3.fromRGB(42, 42, 48)
	barrel.Parent = tool

	local bWeld = Instance.new("WeldConstraint")
	bWeld.Part0 = handle
	bWeld.Part1 = barrel
	bWeld.Parent = barrel
	barrel.CFrame = handle.CFrame * config.barrelOffset

	local trim = Instance.new("Part")
	trim.Name = "AccentTrim"
	trim.Size = config.trimSize
	trim.Material = Enum.Material.Neon
	trim.Color = accentRed
	trim.Parent = tool

	local tWeld = Instance.new("WeldConstraint")
	tWeld.Part0 = handle
	tWeld.Part1 = trim
	tWeld.Parent = trim
	trim.CFrame = handle.CFrame * config.trimOffset

	local decalId = WeaponDecalRefs[weaponName]
	if decalId and decalId ~= "" then
		local formattedId = decalId:match("^rbxassetid://") and decalId or ("rbxassetid://" .. decalId)
		local dec = Instance.new("Decal")
		dec.Texture = formattedId
		dec.Face = Enum.NormalId.Right
		dec.Parent = handle
	end

	local ammo = config.magSize
	local cooldown = false

	tool.Activated:Connect(function()
		if cooldown or ammo <= 0 then
			if ammo <= 0 then
				statusLbl.Text = weaponName .. " empty (reload or re-equip)"
			end
			return
		end
		cooldown = true
		ammo = ammo - 1

		local muzzlePos = barrel.Position + (barrel.CFrame.LookVector * (barrel.Size.Z * 0.5 + 0.2))
		local aimPos = (mouse and mouse.Hit and mouse.Hit.Position) or (muzzlePos + barrel.CFrame.LookVector * 120)
		local dir = (aimPos - muzzlePos)
		if dir.Magnitude < 0.01 then
			dir = barrel.CFrame.LookVector * 120
		else
			dir = dir.Unit * math.min(dir.Magnitude, config.range)
		end

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = { lp.Character, tool }

		local hitRes = workspace:Raycast(muzzlePos, dir, rayParams)
		local endPos = hitRes and hitRes.Position or (muzzlePos + dir)
		spawnYellowTracer(muzzlePos, endPos)

		if hitRes and hitRes.Instance and hitRes.Instance.Parent then
			local targetHum = hitRes.Instance.Parent:FindFirstChildOfClass("Humanoid")
				or (hitRes.Instance.Parent.Parent and hitRes.Instance.Parent.Parent:FindFirstChildOfClass("Humanoid"))
			if targetHum and targetHum.Parent ~= lp.Character then
				targetHum:TakeDamage(config.damage)
			end
		end

		statusLbl.Text = string.format("%s  |  Ammo: %d/%d", weaponName, ammo, config.magSize)
		task.wait(config.fireDelay)
		cooldown = false
	end)

	tool.Parent = lp.Backpack
	statusLbl.Text = "Equipped " .. weaponName .. " (Yellow Tracers)"
end

local function cleanupAll()
	autoFarmEnabled = false
	stopFlight()
	noclipEnabled = false
	npcChamsEnabled = false
	clearNpcChams()
	setNoclipParts(false)
	if renderConn then renderConn:Disconnect() renderConn = nil end
	if stepConn then stepConn:Disconnect() stepConn = nil end
	if inputConn then inputConn:Disconnect() inputConn = nil end
	if chamsScanConn then chamsScanConn:Disconnect() chamsScanConn = nil end
	destroyOldGui("ScriptNiPidot_GagerV2")
	if sg and sg.Parent then sg:Destroy() end
end

closeBtn.MouseButton1Click:Connect(cleanupAll)

local function refreshAllToggles()
	for _, fn in ipairs(toggleRefreshers) do
		fn()
	end
end

local function refreshBindButtons()
	for kName, btn in pairs(bindButtons) do
		if waitingBindFor == kName then
			btn.Text = "Key: [...]"
		elseif keybinds[kName] then
			btn.Text = "Key: [" .. keybinds[kName].Name .. "]"
		else
			btn.Text = "Key: [None]"
		end
	end
end

local function toggleFeature(kName)
	if kName == "speed" then
		speedToggleEnabled = not speedToggleEnabled
		statusLbl.Text = "WalkSpeed: " .. (speedToggleEnabled and "ON" or "OFF")
	elseif kName == "jump" then
		jumpToggleEnabled = not jumpToggleEnabled
		statusLbl.Text = "JumpPower: " .. (jumpToggleEnabled and "ON" or "OFF")
	elseif kName == "noclip" then
		noclipEnabled = not noclipEnabled
		if not noclipEnabled then setNoclipParts(false) end
		statusLbl.Text = "NoClip: " .. (noclipEnabled and "ON" or "OFF")
	elseif kName == "fly" then
		if not flyEnabled then
			startFlight()
			statusLbl.Text = "Fly: ON (" .. tostring(flySpeedVal) .. ")"
		else
			stopFlight()
			statusLbl.Text = "Fly: OFF"
		end
	elseif kName == "npcchams" then
		npcChamsEnabled = not npcChamsEnabled
		if npcChamsEnabled then scanNpcChams() else clearNpcChams() end
		statusLbl.Text = "NPC Chams: " .. (npcChamsEnabled and "ON" or "OFF")
	elseif kName == "autofarm" then
		autoFarmEnabled = not autoFarmEnabled
		statusLbl.Text = "Auto Farm: " .. (autoFarmEnabled and "ON" or "OFF")
	end
	refreshAllToggles()
end

inputConn = UserInputService.InputBegan:Connect(function(inp, gpe)
	if inp.KeyCode == Enum.KeyCode.Delete then
		main.Visible = not main.Visible
		statusLbl.Text = main.Visible and "GUI Shown" or "GUI Hidden (Press Delete)"
		return
	end

	if waitingBindFor then
		if inp.UserInputType == Enum.UserInputType.Keyboard then
			if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Backspace then
				keybinds[waitingBindFor] = nil
				statusLbl.Text = "Cleared bind: " .. waitingBindFor
			else
				keybinds[waitingBindFor] = inp.KeyCode
				statusLbl.Text = "Bound [" .. inp.KeyCode.Name .. "] -> " .. waitingBindFor
			end
			waitingBindFor = nil
			refreshBindButtons()
		end
		return
	end

	if gpe then return end
	if inp.UserInputType == Enum.UserInputType.Keyboard then
		for kName, bound in pairs(keybinds) do
			if bound == inp.KeyCode then
				toggleFeature(kName)
			end
		end
	end
end)

chamsScanConn = workspace.DescendantAdded:Connect(function(obj)
	if npcChamsEnabled and obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
		task.wait(0.1)
		attachNpcChams(obj.Parent)
	end
end)

local function makeSection(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.Text = "— " .. string.upper(text) .. " —"
	lbl.TextColor3 = accentRed
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 12
	lbl.Parent = parent
end

local function makeBtn(parent, text, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 32)
	b.BackgroundColor3 = bgRow
	b.Text = text
	b.TextColor3 = fgWhite
	b.Font = Enum.Font.Code
	b.TextSize = 12
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	local s = Instance.new("UIStroke", b)
	s.Color = borderSubtle
	s.Thickness = 1
	b.MouseButton1Click:Connect(cb)
	return b
end

local function makeToggleRow(parent, kName, getTextFn, onToggleFn)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 32)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local tog = Instance.new("TextButton")
	tog.Size = UDim2.new(0.68, -4, 1, 0)
	tog.BackgroundColor3 = bgRow
	tog.Text = getTextFn()
	tog.TextColor3 = fgWhite
	tog.Font = Enum.Font.Code
	tog.TextSize = 12
	tog.Parent = row
	Instance.new("UICorner", tog).CornerRadius = UDim.new(0, 5)
	local ts = Instance.new("UIStroke", tog)
	ts.Color = borderSubtle
	ts.Thickness = 1

	local kBtn = Instance.new("TextButton")
	kBtn.Size = UDim2.new(0.32, 0, 1, 0)
	kBtn.Position = UDim2.new(0.68, 0, 0, 0)
	kBtn.BackgroundColor3 = bgCard
	kBtn.Text = "Key: [None]"
	kBtn.TextColor3 = accentRed
	kBtn.Font = Enum.Font.Code
	kBtn.TextSize = 11
	kBtn.Parent = row
	Instance.new("UICorner", kBtn).CornerRadius = UDim.new(0, 5)
	local ks = Instance.new("UIStroke", kBtn)
	ks.Color = borderSubtle
	ks.Thickness = 1

	bindButtons[kName] = kBtn

	local function refreshOne()
		tog.Text = getTextFn()
	end
	table.insert(toggleRefreshers, refreshOne)

	tog.MouseButton1Click:Connect(function()
		onToggleFn()
		refreshOne()
	end)

	kBtn.MouseButton1Click:Connect(function()
		if waitingBindFor == kName then
			waitingBindFor = nil
			refreshBindButtons()
		else
			waitingBindFor = kName
			refreshBindButtons()
			statusLbl.Text = "Press key for " .. kName .. " (Esc to clear)"
		end
	end)

	return tog, kBtn
end

local function makeInputRow(parent, placeholder, btnLabel, onApply)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 32)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.64, -4, 1, 0)
	box.BackgroundColor3 = bgCard
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = fgMuted
	box.Text = ""
	box.TextColor3 = fgWhite
	box.Font = Enum.Font.Code
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
	local bs = Instance.new("UIStroke", box)
	bs.Color = borderSubtle
	bs.Thickness = 1

	local applyBtn = Instance.new("TextButton")
	applyBtn.Size = UDim2.new(0.36, 0, 1, 0)
	applyBtn.Position = UDim2.new(0.64, 0, 0, 0)
	applyBtn.BackgroundColor3 = Color3.fromRGB(38, 14, 18)
	applyBtn.Text = btnLabel
	applyBtn.TextColor3 = fgWhite
	applyBtn.Font = Enum.Font.Code
	applyBtn.TextSize = 12
	applyBtn.Parent = row
	Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 5)
	local as = Instance.new("UIStroke", applyBtn)
	as.Color = accentRed
	as.Thickness = 1

	applyBtn.MouseButton1Click:Connect(function()
		onApply(box.Text, box)
	end)

	return box
end

-- 1. FARMING TAB
local farmPage = tabPages["Farming"]
makeSection(farmPage, "Route & Loop")
makeToggleRow(farmPage, "autofarm", function()
	return "Route Loop: " .. (autoFarmEnabled and "ON" or "OFF")
end, function()
	autoFarmEnabled = not autoFarmEnabled
	statusLbl.Text = "Route Loop: " .. (autoFarmEnabled and "ON" or "OFF")
end)

local routeStops = {
	{ name = "Bulacan Terminal (To Malolos)", pos = Vector3.new(-1205.33, 13.08, -3020.24) },
	{ name = "Malolos Terminal (To Bulacan)", pos = Vector3.new(17599.16, 12.91, -1204.12) },
	{ name = "Malolos Drop-off", pos = Vector3.new(17782.41, 12.91, -1074.10) },
	{ name = "Malolos Sari-Sari Store", pos = Vector3.new(17970.17, 12.93, -883.77) },
	{ name = "Bulacan Drop-off", pos = Vector3.new(-1477.34, 12.91, -3459.75) },
	{ name = "Bulacan Sari-Sari Store", pos = Vector3.new(-1411.71, 13.86, -3026.21) },
}

task.spawn(function()
	local idx = 1
	while task.wait(2.2) do
		if autoFarmEnabled then
			local stop = routeStops[idx]
			teleportToPos(stop.pos, stop.name)
			idx = (idx % #routeStops) + 1
		end
	end
end)

makeSection(farmPage, "Quick Route Jump")
for _, stop in ipairs(routeStops) do
	makeBtn(farmPage, stop.name, function()
		teleportToPos(stop.pos, stop.name)
	end)
end

-- 2. TELEPORT TAB (SORTED BY AREA)
local tpPage = tabPages["Teleport"]
makeSection(tpPage, "By Area")

for _, group in ipairs(AreaTeleports) do
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, -6, 0, 32)
	header.BackgroundColor3 = bgCard
	header.Text = "▸ " .. group.area .. "  (" .. tostring(#group.spots) .. ")"
	header.TextColor3 = fgWhite
	header.Font = Enum.Font.Code
	header.TextSize = 12
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = tpPage
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 5)
	local hs = Instance.new("UIStroke", header)
	hs.Color = borderSubtle
	hs.Thickness = 1

	local listFrame = Instance.new("Frame")
	listFrame.Size = UDim2.new(1, -6, 0, #group.spots * 34)
	listFrame.BackgroundColor3 = bgMain
	listFrame.Visible = false
	listFrame.Parent = tpPage
	Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 5)
	local ls = Instance.new("UIStroke", listFrame)
	ls.Color = borderSubtle
	ls.Thickness = 1

	local subLayout = Instance.new("UIListLayout", listFrame)
	subLayout.Padding = UDim.new(0, 4)
	subLayout.SortOrder = Enum.SortOrder.LayoutOrder

	for _, spot in ipairs(group.spots) do
		local itemBtn = Instance.new("TextButton")
		itemBtn.Size = UDim2.new(1, -8, 0, 30)
		itemBtn.Position = UDim2.fromOffset(4, 0)
		itemBtn.BackgroundColor3 = bgRow
		itemBtn.Text = group.area .. " " .. spot.label
		itemBtn.TextColor3 = fgWhite
		itemBtn.Font = Enum.Font.Code
		itemBtn.TextSize = 11
		itemBtn.Parent = listFrame
		Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 4)
		local is = Instance.new("UIStroke", itemBtn)
		is.Color = borderSubtle
		is.Thickness = 1

		itemBtn.MouseButton1Click:Connect(function()
			teleportToPos(spot.pos, group.area .. " " .. spot.label)
		end)
	end

	header.MouseButton1Click:Connect(function()
		listFrame.Visible = not listFrame.Visible
		header.Text = (listFrame.Visible and "▾ " or "▸ ") .. group.area .. "  (" .. tostring(#group.spots) .. ")"
		header.TextColor3 = listFrame.Visible and accentRed or fgWhite
	end)
end

-- 3. CHARACTER TAB
local charPage = tabPages["Character"]
makeSection(charPage, "WalkSpeed")
makeToggleRow(charPage, "speed", function()
	return "Speed Mod: " .. (speedToggleEnabled and "ON" or "OFF")
end, function()
	speedToggleEnabled = not speedToggleEnabled
	statusLbl.Text = "Speed Mod: " .. (speedToggleEnabled and "ON" or "OFF")
end)

makeInputRow(charPage, "WalkSpeed (e.g. 70)", "Set Speed", function(valStr)
	local n = tonumber(valStr)
	if n then
		walkSpeedVal = n
		speedToggleEnabled = true
		refreshAllToggles()
		statusLbl.Text = "WalkSpeed: " .. tostring(n)
	else
		statusLbl.Text = "Invalid speed"
	end
end)

local shiftBtn
shiftBtn = makeBtn(charPage, "Shift-Only Speed: ON (LeftShift)", function()
	shiftOnlyWalkSpeed = not shiftOnlyWalkSpeed
	shiftBtn.Text = "Shift-Only Speed: " .. (shiftOnlyWalkSpeed and "ON (LeftShift)" or "OFF (Always)")
end)

makeSection(charPage, "JumpPower")
makeToggleRow(charPage, "jump", function()
	return "Jump Mod: " .. (jumpToggleEnabled and "ON" or "OFF")
end, function()
	jumpToggleEnabled = not jumpToggleEnabled
	statusLbl.Text = "Jump Mod: " .. (jumpToggleEnabled and "ON" or "OFF")
end)

makeInputRow(charPage, "JumpPower (e.g. 110)", "Set Jump", function(valStr)
	local n = tonumber(valStr)
	if n then
		jumpPowerVal = n
		jumpToggleEnabled = true
		refreshAllToggles()
		statusLbl.Text = "JumpPower: " .. tostring(n)
	else
		statusLbl.Text = "Invalid jump"
	end
end)

makeSection(charPage, "NoClip & Fly")
makeToggleRow(charPage, "noclip", function()
	return "NoClip: " .. (noclipEnabled and "ON" or "OFF")
end, function()
	noclipEnabled = not noclipEnabled
	if not noclipEnabled then setNoclipParts(false) end
	statusLbl.Text = "NoClip: " .. (noclipEnabled and "ON" or "OFF")
end)

makeToggleRow(charPage, "fly", function()
	return "Fly: " .. (flyEnabled and "ON" or "OFF")
end, function()
	if not flyEnabled then
		startFlight()
		statusLbl.Text = "Fly: ON (" .. tostring(flySpeedVal) .. ")"
	else
		stopFlight()
		statusLbl.Text = "Fly: OFF"
	end
end)

local flyCycleBtn
flyCycleBtn = makeBtn(charPage, "Fly Speed: " .. tostring(flySpeedVal) .. " (Cycle)", function()
	if flySpeedVal < 75 then
		flySpeedVal = 75
	elseif flySpeedVal < 130 then
		flySpeedVal = 130
	elseif flySpeedVal < 200 then
		flySpeedVal = 200
	else
		flySpeedVal = 35
	end
	flyCycleBtn.Text = "Fly Speed: " .. tostring(flySpeedVal) .. " (Cycle)"
	statusLbl.Text = "Fly Speed: " .. tostring(flySpeedVal)
end)

makeInputRow(charPage, "Fly Speed (e.g. 150)", "Set Fly", function(valStr)
	local n = tonumber(valStr)
	if n then
		flySpeedVal = n
		flyCycleBtn.Text = "Fly Speed: " .. tostring(flySpeedVal) .. " (Cycle)"
		statusLbl.Text = "Fly Speed: " .. tostring(n)
	else
		statusLbl.Text = "Invalid fly speed"
	end
end)

-- 4. UTILITIES TAB (WEAPONS & NPC CHAMS)
local utilPage = tabPages["Utilities"]
makeSection(utilPage, "Weapons (Yellow Bullets)")

makeBtn(utilPage, "Give Desert Eagle", function()
	buildWeaponTool("Desert Eagle", {
		handleSize = Vector3.new(0.32, 0.75, 0.25),
		barrelSize = Vector3.new(0.26, 0.26, 1.15),
		barrelOffset = CFrame.new(0, 0.22, -0.55),
		trimSize = Vector3.new(0.28, 0.08, 0.9),
		trimOffset = CFrame.new(0, 0.34, -0.45),
		magSize = 8,
		damage = 36,
		fireDelay = 0.22,
		range = 160,
	})
end)

makeBtn(utilPage, "Give M4A1", function()
	buildWeaponTool("M4A1", {
		handleSize = Vector3.new(0.35, 0.85, 0.3),
		barrelSize = Vector3.new(0.28, 0.28, 2.2),
		barrelOffset = CFrame.new(0, 0.24, -1.05),
		trimSize = Vector3.new(0.3, 0.08, 1.5),
		trimOffset = CFrame.new(0, 0.36, -0.8),
		magSize = 30,
		damage = 20,
		fireDelay = 0.1,
		range = 220,
	})
end)

makeBtn(utilPage, "Give Barrett", function()
	buildWeaponTool("Barrett", {
		handleSize = Vector3.new(0.38, 0.9, 0.32),
		barrelSize = Vector3.new(0.3, 0.3, 3.3),
		barrelOffset = CFrame.new(0, 0.26, -1.6),
		trimSize = Vector3.new(0.32, 0.09, 2.2),
		trimOffset = CFrame.new(0, 0.39, -1.25),
		magSize = 5,
		damage = 85,
		fireDelay = 0.65,
		range = 320,
	})
end)

makeInputRow(utilPage, "Weapon (Desert Eagle / M4A1 / Barrett)", "Set Decal", function(valStr)
	local cleanId = tostring(valStr or ""):match("%d+")
	if not cleanId then
		statusLbl.Text = "Enter a valid numeric Decal ID"
		return
	end
	for wName in pairs(WeaponDecalRefs) do
		WeaponDecalRefs[wName] = cleanId
	end
	statusLbl.Text = "Decal ID set to " .. cleanId .. " for all weapons"
end)

makeSection(utilPage, "NPC ESP (Chams Only)")
makeToggleRow(utilPage, "npcchams", function()
	return "NPC Chams: " .. (npcChamsEnabled and "ON" or "OFF")
end, function()
	npcChamsEnabled = not npcChamsEnabled
	if npcChamsEnabled then
		scanNpcChams()
		statusLbl.Text = "NPC Chams: ON (Passengers excluded)"
	else
		clearNpcChams()
		statusLbl.Text = "NPC Chams: OFF"
	end
end)

-- 5. EXTRAS TAB
local extraPage = tabPages["Extras"]
makeSection(extraPage, "Position & Overlay")
makeBtn(extraPage, "Copy Current Position", function()
	local _, hrp = getCharParts()
	if not hrp then
		statusLbl.Text = "No character"
		return
	end
	local p = hrp.Position
	local str = string.format("Vector3.new(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z)
	if setclipboard then
		setclipboard(str)
		statusLbl.Text = "Copied: " .. str
	else
		statusLbl.Text = str
	end
end)

makeBtn(extraPage, "Hide GUI (Press Delete)", function()
	main.Visible = false
	statusLbl.Text = "GUI Hidden (Press Delete)"
end)

makeBtn(extraPage, "Destroy Script (X)", cleanupAll)

selectTab("Farming")

stepConn = RunService.Stepped:Connect(function()
	if noclipEnabled then
		setNoclipParts(true)
	end
end)

renderConn = RunService.RenderStepped:Connect(function()
	local _, hrp, hum = getCharParts()

	if hum then
		if speedToggleEnabled then
			if shiftOnlyWalkSpeed then
				hum.WalkSpeed = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and walkSpeedVal or 16
			else
				hum.WalkSpeed = walkSpeedVal
			end
		end
		if jumpToggleEnabled then
			hum.UseJumpPower = true
			hum.JumpPower = jumpPowerVal
		end
	end

	if flyEnabled and hrp and hum then
		if not bv or not bv.Parent or not bg or not bg.Parent then
			startFlight()
		end
		local cam = workspace.CurrentCamera
		local moveDir = hum.MoveDirection
		local vel = Vector3.zero
		if cam then
			if moveDir.Magnitude > 0 then
				local f = moveDir:Dot(cam.CFrame.LookVector)
				local r = moveDir:Dot(cam.CFrame.RightVector)
				local dir = (cam.CFrame.LookVector * f + cam.CFrame.RightVector * r)
				if dir.Magnitude > 0.01 then
					vel = dir.Unit * flySpeedVal
				end
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				vel = vel + Vector3.new(0, flySpeedVal, 0)
			elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				vel = vel - Vector3.new(0, flySpeedVal, 0)
			end
			bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + cam.CFrame.LookVector)
		end
		if bv then
			bv.Velocity = vel
		end
	end
end)
