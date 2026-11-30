-- ============================================================================
-- SCRIPT NI PIDOT [DEL] — GAGER V2 (7-PART MODULAR ARCHITECTURE)
-- Tabs: [Farm] [TP] [Char] [Tools] [Extras]
-- ============================================================================

-- ============================================================================
-- [PART 1: CORE_CONFIG_AND_STATE]
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
local playerGui = lp:WaitForChild("PlayerGui")

local Core = {}

Core.Routes = {
	"Bulakan to Balagtas",
	"Balagtas to Bulakan",
	"Bulakan to Guiguinto",
	"Guiguinto to Bulakan",
	"Malolos to Bulakan",
	"Bulakan to Malolos",
}

Core.Terminals = {
	{ label = "Bulacan Terminal", keywords = { "bulacan terminal", "bulakan terminal", "terminal bulacan", "terminal bulakan" } },
	{ label = "Guiguinto Terminal", keywords = { "guiguinto terminal", "terminal guiguinto" } },
	{ label = "Balagtas Terminal", keywords = { "balagtas terminal", "terminal balagtas" } },
	{ label = "Malolos Terminal", keywords = { "malolos terminal", "terminal malolos" } },
}

Core.DropOffs = {
	{ label = "Bulacan Drop Off", keywords = { "bulacan drop", "bulakan drop", "bulacan baba", "bulakan baba", "bulacan para", "bulakan para" } },
	{ label = "Balagtas Drop Off", keywords = { "balagtas drop", "balagtas baba", "balagtas para" } },
	{ label = "Malolos Drop Off", keywords = { "malolos drop", "malolos baba", "malolos para" } },
	{ label = "Guiguinto Drop Off", keywords = { "guiguinto drop", "guiguinto baba", "guiguinto para" } },
}

Core.Areas = {
	{ label = "House/Spawn", keywords = { "house", "spawn", "bahay", "home" } },
	{ label = "Talyer", keywords = { "talyer", "repair", "mechanic", "garage" } },
	{ label = "LTO", keywords = { "lto" } },
	{ label = "Gas Station", keywords = { "gas", "fuel", "petrol", "station" } },
}

Core.FareTable = {
	["Bulakan to Balagtas"] = 25,
	["Balagtas to Bulakan"] = 25,
	["Bulakan to Guiguinto"] = 20,
	["Guiguinto to Bulakan"] = 20,
	["Malolos to Bulakan"] = 20,
	["Bulakan to Malolos"] = 20,
}

Core.SpeedPresets = { 16, 28, 42, 65 }
Core.JumpPresets = { 50, 75, 100, 140 }
Core.DelayPresets = { 2.0, 2.8, 4.0 }

Core.Weapons = {
	"Pistol",
	"Shotgun",
	"SMG",
	"Rifle",
	"Sniper",
	"Bat",
	"Knife",
	"Pipe",
}

Core.State = {
	-- Farm
	AutoFarm = false,
	FarmMode = "Full Route", -- "Full Route" | "Drop-Offs Only"
	AutoOffEmpty = true,
	DelayIndex = 2,
	RouteIndex = 1,
	FarmStopIndex = 1,
	AutoTake = false,
	TakeRateLimitedUntil = 0,
	LastPassengerCount = 0,

	-- Sukli calculator
	SukliBayad = 100,
	SukliIlan = 1,
	SukliDisc = 0,
	SukliFare = 25,

	-- TP
	SelectedPlayerName = nil,
	LastTPStatus = "Idle",

	-- Char
	SpeedOn = false,
	SpeedPresetIndex = 1,
	CustomSpeed = nil,

	JumpOn = false,
	JumpPresetIndex = 1,
	CustomJump = nil,

	FlyOn = false,
	FlySpeed = 52,

	JeepFlyOn = false,
	JeepFlySpeed = 75,

	NoClipOn = false,

	-- Tools
	FullBrightOn = false,
	XRayOn = false,
	AntiAFKOn = true,
	FPSBoostOn = false,

	-- Extras
	SelectedWeapon = Core.Weapons[1],
}

local savedCanCollide = {}
local savedLighting = nil
local savedXRayTrans = {}
local savedFPSApplied = false

function Core.GetCharacter()
	return lp.Character or lp.CharacterAdded:Wait()
end

function Core.GetHumanoid()
	local char = lp.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

function Core.GetRootPart()
	local char = lp.Character
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

function Core.GetCamera()
	return Workspace.CurrentCamera
end

function Core.IsJeepCandidate(inst)
	if not inst:IsA("Model") then
		return false
	end
	local nameLower = string.lower(inst.Name)
	if string.find(nameLower, "jeep", 1, true) or string.find(nameLower, "jeepney", 1, true) then
		return true
	end
	local hum = inst:FindFirstChildOfClass("Humanoid")
	local driveSeat = inst:FindFirstChildWhichIsA("VehicleSeat", true)
	if driveSeat and not hum then
		return true
	end
	return false
end

function Core.GetMyJeep()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	-- If currently seated in a VehicleSeat or Seat inside a vehicle model
	if hum and hum.SeatPart then
		local seatParent = hum.SeatPart:FindFirstAncestorOfClass("Model")
		if seatParent and seatParent ~= char then
			return seatParent
		end
	end

	-- Look for a jeep owned/tagged or in Workspace
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if Core.IsJeepCandidate(obj) then
			local ownerVal = obj:FindFirstChild("Owner") or obj:FindFirstChild("Driver") or obj:FindFirstChild("Player")
			if ownerVal and tostring(ownerVal.Value) == lp.Name then
				return obj
			end
			if string.find(string.lower(obj.Name), string.lower(lp.Name), 1, true) then
				return obj
			end
		end
	end

	-- Fallback: closest jeep model
	local root = Core.GetRootPart()
	local bestModel, bestDist = nil, math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if Core.IsJeepCandidate(obj) then
			local prim = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			if prim then
				local dist = root and (prim.Position - root.Position).Magnitude or 0
				if dist < bestDist then
					bestDist = dist
					bestModel = obj
				end
			end
		end
	end

	return bestModel
end

function Core.GetJeepPrimaryPart(jeep)
	if not jeep then
		return nil
	end
	if jeep.PrimaryPart then
		return jeep.PrimaryPart
	end
	local vs = jeep:FindFirstChildWhichIsA("VehicleSeat", true)
	if vs then
		return vs
	end
	return jeep:FindFirstChildWhichIsA("BasePart", true)
end

function Core.CountPassengers(jeep)
	jeep = jeep or Core.GetMyJeep()
	if not jeep then
		return 0
	end
	local count = 0
	for _, desc in ipairs(jeep:GetDescendants()) do
		if desc:IsA("Seat") or desc:IsA("VehicleSeat") then
			local occ = desc.Occupant
			if occ and occ.Parent and occ.Parent ~= lp.Character then
				count += 1
			end
		end
	end
	return count
end

function Core.TPToCFrame(targetCF)
	if typeof(targetCF) ~= "CFrame" then
		return false
	end
	local jeep = Core.GetMyJeep()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = Core.GetRootPart()

	-- If driving a jeep, move the jeep cleanly and keep driver seated
	if jeep and hum and hum.SeatPart and hum.SeatPart:IsDescendantOf(jeep) then
		local prim = Core.GetJeepPrimaryPart(jeep)
		if prim then
			for _, part in ipairs(jeep:GetDescendants()) do
				if part:IsA("BasePart") then
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
			jeep:PivotTo(targetCF + Vector3.new(0, 2.5, 0))
			return true
		end
	end

	if root then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
		char:PivotTo(targetCF + Vector3.new(0, 3, 0))
		return true
	end

	return false
end

function Core.FindMatchingPartOrModel(keywords)
	local bestCF = nil
	local bestScore = 0
	local root = Core.GetRootPart()
	local bestDist = math.huge

	for _, inst in ipairs(Workspace:GetDescendants()) do
		if inst:IsA("BasePart") or inst:IsA("Model") then
			local lowerName = string.lower(inst.Name)
			local score = 0
			for _, kw in ipairs(keywords) do
				if string.find(lowerName, string.lower(kw), 1, true) then
					score += 1
				end
			end
			if score > 0 then
				local cf = nil
				if inst:IsA("BasePart") then
					cf = inst.CFrame
				elseif inst:IsA("Model") then
					local ok, pivot = pcall(function()
						return inst:GetPivot()
					end)
					if ok then
						cf = pivot
					end
				end
				if cf then
					local dist = root and (cf.Position - root.Position).Magnitude or 0
					if score > bestScore or (score == bestScore and dist < bestDist) then
						bestScore = score
						bestDist = dist
						bestCF = cf
					end
				end
			end
		end
	end

	return bestCF
end

function Core.FireProximityOrClick(container, filterTerms)
	if not container then
		return false
	end
	local triggered = false

	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			local textBlob = string.lower((desc.ActionText or "") .. " " .. (desc.ObjectText or "") .. " " .. desc.Name)
			local matches = true
			if filterTerms and #filterTerms > 0 then
				matches = false
				for _, term in ipairs(filterTerms) do
					if string.find(textBlob, string.lower(term), 1, true) then
						matches = true
						break
					end
				end
			end
			if matches then
				pcall(function()
					fireproximityprompt(desc)
				end)
				triggered = true
			end
		elseif desc:IsA("ClickDetector") then
			pcall(function()
				fireclickdetector(desc)
			end)
			triggered = true
		end
	end

	return triggered
end

function Core.ClickMatchingGuiButtons(matchTerms, avoidTerms)
	local clicked = false
	for _, gui in ipairs(playerGui:GetDescendants()) do
		if (gui:IsA("TextButton") or gui:IsA("ImageButton")) and gui.Visible then
			local txt = ""
			if gui:IsA("TextButton") then
				txt = string.lower(gui.Text or "")
			end
			local nameLow = string.lower(gui.Name or "")
			local combined = txt .. " " .. nameLow

			local blocked = false
			if avoidTerms then
				for _, bad in ipairs(avoidTerms) do
					if string.find(combined, string.lower(bad), 1, true) then
						blocked = true
						break
					end
				end
			end

			if not blocked and matchTerms then
				for _, good in ipairs(matchTerms) do
					if string.find(combined, string.lower(good), 1, true) then
						pcall(function()
							if typeof(firesignal) == "function" then
								firesignal(gui.MouseButton1Click)
								firesignal(gui.Activated)
							end
						end)
						clicked = true
						break
					end
				end
			end
		end
	end
	return clicked
end

lp.CharacterAdded:Connect(function()
	table.clear(savedCanCollide)
	table.clear(savedXRayTrans)
	Core.State.LastPassengerCount = 0
end)

-- ============================================================================
-- [PART 2: THEME_AND_UI_FRAMEWORK]
-- ============================================================================
local UI = {}

UI.Theme = {
	BgMain = Color3.fromRGB(8, 10, 12),
	BgCard = Color3.fromRGB(13, 17, 15),
	BgInput = Color3.fromRGB(18, 24, 21),
	BgActive = Color3.fromRGB(0, 72, 34),
	NeonGreen = Color3.fromRGB(0, 255, 102),
	DimGreen = Color3.fromRGB(0, 175, 72),
	TextMain = Color3.fromRGB(220, 255, 232),
	TextMuted = Color3.fromRGB(120, 165, 138),
	BorderGreen = Color3.fromRGB(0, 225, 90),
	GlitchRed = Color3.fromRGB(255, 28, 48),
	GlitchDark = Color3.fromRGB(65, 8, 14),
}

local existingGui = playerGui:FindFirstChild("ScriptNiPidot_GagerV2")
if existingGui then
	existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ScriptNiPidot_GagerV2"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 326, 0, 470)
mainFrame.Position = UDim2.new(0.5, -163, 0.5, -235)
mainFrame.BackgroundColor3 = UI.Theme.BgMain
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = UI.Theme.BorderGreen
mainStroke.Thickness = 1.6
mainStroke.Parent = mainFrame

-- Header bar
local headerBar = Instance.new("Frame")
headerBar.Name = "HeaderBar"
headerBar.Size = UDim2.new(1, 0, 0, 38)
headerBar.BackgroundColor3 = UI.Theme.BgCard
headerBar.BorderSizePixel = 0
headerBar.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = headerBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, -76, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.Code
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextColor3 = UI.Theme.NeonGreen
titleLabel.Text = "SCRIPT NI PIDOT [DEL] // V2"
titleLabel.Parent = headerBar

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinBtn"
minBtn.Size = UDim2.new(0, 28, 0, 24)
minBtn.Position = UDim2.new(1, -66, 0.5, -12)
minBtn.BackgroundColor3 = UI.Theme.BgInput
minBtn.Font = Enum.Font.Code
minBtn.TextSize = 13
minBtn.TextColor3 = UI.Theme.NeonGreen
minBtn.Text = "_"
minBtn.Parent = headerBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -34, 0.5, -12)
closeBtn.BackgroundColor3 = UI.Theme.BgInput
closeBtn.Font = Enum.Font.Code
closeBtn.TextSize = 13
closeBtn.TextColor3 = UI.Theme.GlitchRed
closeBtn.Text = "X"
closeBtn.Parent = headerBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

-- Tab bar (5 tabs: Farm, TP, Char, Tools, Extras)
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -16, 0, 32)
tabBar.Position = UDim2.new(0, 8, 0, 44)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabBar

local tabNames = { "Farm", "TP", "Char", "Tools", "Extras" }
local tabButtons = {}
local tabPages = {}

local contentHost = Instance.new("Frame")
contentHost.Name = "ContentHost"
contentHost.Size = UDim2.new(1, -16, 1, -86)
contentHost.Position = UDim2.new(0, 8, 0, 80)
contentHost.BackgroundTransparency = 1
contentHost.Parent = mainFrame

local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	tabBar.Visible = not isMinimized
	contentHost.Visible = not isMinimized
	mainFrame.Size = isMinimized and UDim2.new(0, 326, 0, 42) or UDim2.new(0, 326, 0, 470)
	minBtn.Text = isMinimized and "+" or "_"
end)

closeBtn.MouseButton1Click:Connect(function()
	screenGui.Enabled = false
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Delete then
		screenGui.Enabled = not screenGui.Enabled
	end
end)

function UI.SelectTab(tabName)
	for name, page in pairs(tabPages) do
		page.Visible = (name == tabName)
	end
	for name, btn in pairs(tabButtons) do
		local active = (name == tabName)
		btn.BackgroundColor3 = active and UI.Theme.BgActive or UI.Theme.BgCard
		btn.TextColor3 = active and UI.Theme.NeonGreen or UI.Theme.TextMuted
		local st = btn:FindFirstChildOfClass("UIStroke")
		if st then
			st.Color = active and UI.Theme.NeonGreen or UI.Theme.DimGreen
		end
	end
end

for _, name in ipairs(tabNames) do
	local btn = Instance.new("TextButton")
	btn.Name = "Tab_" .. name
	btn.Size = UDim2.new(0, 57, 1, 0)
	btn.BackgroundColor3 = UI.Theme.BgCard
	btn.Font = Enum.Font.Code
	btn.TextSize = 12
	btn.TextColor3 = UI.Theme.TextMuted
	btn.Text = name
	btn.Parent = tabBar

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 5)
	c.Parent = btn

	local s = Instance.new("UIStroke")
	s.Color = UI.Theme.DimGreen
	s.Thickness = 1
	s.Parent = btn

	local page = Instance.new("ScrollingFrame")
	page.Name = "Page_" .. name
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = UI.Theme.NeonGreen
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = contentHost

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local pad = Instance.new("UIPadding")
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = page

	btn.MouseButton1Click:Connect(function()
		UI.SelectTab(name)
	end)

	tabButtons[name] = btn
	tabPages[name] = page
end

UI.SelectTab("Farm")

-- UI Helper Builders
function UI.MakeSectionLabel(parent, text, order)
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = order or 1
	lbl.Size = UDim2.new(1, -6, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = UI.Theme.DimGreen
	lbl.Text = "// " .. string.upper(text)
	lbl.Parent = parent
	return lbl
end

function UI.MakeInfoLabel(parent, text, order)
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = order or 1
	lbl.Size = UDim2.new(1, -6, 0, 24)
	lbl.BackgroundColor3 = UI.Theme.BgCard
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = UI.Theme.TextMain
	lbl.Text = "  " .. text
	lbl.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 5)
	c.Parent = lbl

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.Parent = lbl

	return lbl
end

function UI.MakeButton(parent, text, order, callback)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order or 1
	btn.Size = UDim2.new(1, -6, 0, 30)
	btn.BackgroundColor3 = UI.Theme.BgCard
	btn.Font = Enum.Font.Code
	btn.TextSize = 12
	btn.TextColor3 = UI.Theme.TextMain
	btn.Text = text
	btn.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 5)
	c.Parent = btn

	local s = Instance.new("UIStroke")
	s.Color = UI.Theme.DimGreen
	s.Thickness = 1
	s.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if callback then
			callback(btn)
		end
	end)

	return btn
end

function UI.SetToggleVisual(btn, state, labelPrefix)
	btn.BackgroundColor3 = state and UI.Theme.BgActive or UI.Theme.BgCard
	btn.TextColor3 = state and UI.Theme.NeonGreen or UI.Theme.TextMain
	btn.Text = labelPrefix .. ": " .. (state and "ON" or "OFF")
	local st = btn:FindFirstChildOfClass("UIStroke")
	if st then
		st.Color = state and UI.Theme.NeonGreen or UI.Theme.DimGreen
	end
end

function UI.MakeInputBox(parent, placeholder, defaultText, order, onChanged)
	local box = Instance.new("TextBox")
	box.LayoutOrder = order or 1
	box.Size = UDim2.new(1, -6, 0, 28)
	box.BackgroundColor3 = UI.Theme.BgInput
	box.Font = Enum.Font.Code
	box.TextSize = 12
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = UI.Theme.TextMuted
	box.TextColor3 = UI.Theme.NeonGreen
	box.Text = defaultText or ""
	box.ClearTextOnFocus = false
	box.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 5)
	c.Parent = box

	local s = Instance.new("UIStroke")
	s.Color = UI.Theme.DimGreen
	s.Thickness = 1
	s.Parent = box

	box.FocusLost:Connect(function()
		if onChanged then
			onChanged(box.Text)
		end
	end)

	return box
end

-- Inline Accordion Dropdown (expands cleanly inside the list instead of floating sub-panels)
function UI.MakeInlineDropdown(parent, titleText, getItemsFn, onSelect, order)
	local wrapper = Instance.new("Frame")
	wrapper.LayoutOrder = order or 1
	wrapper.Size = UDim2.new(1, -6, 0, 30)
	wrapper.BackgroundTransparency = 1
	wrapper.ClipsDescendants = true
	wrapper.Parent = parent

	local vLayout = Instance.new("UIListLayout")
	vLayout.Padding = UDim.new(0, 4)
	vLayout.SortOrder = Enum.SortOrder.LayoutOrder
	vLayout.Parent = wrapper

	local headerBtn = Instance.new("TextButton")
	headerBtn.LayoutOrder = 1
	headerBtn.Size = UDim2.new(1, 0, 0, 30)
	headerBtn.BackgroundColor3 = UI.Theme.BgCard
	headerBtn.Font = Enum.Font.Code
	headerBtn.TextSize = 12
	headerBtn.TextColor3 = UI.Theme.NeonGreen
	headerBtn.Text = titleText .. " [v]"
	headerBtn.Parent = wrapper

	local hCorner = Instance.new("UICorner")
	hCorner.CornerRadius = UDim.new(0, 5)
	hCorner.Parent = headerBtn

	local hStroke = Instance.new("UIStroke")
	hStroke.Color = UI.Theme.DimGreen
	hStroke.Thickness = 1
	hStroke.Parent = headerBtn

	local listHolder = Instance.new("Frame")
	listHolder.LayoutOrder = 2
	listHolder.Size = UDim2.new(1, 0, 0, 0)
	listHolder.BackgroundColor3 = UI.Theme.BgInput
	listHolder.Visible = false
	listHolder.Parent = wrapper

	local lCorner = Instance.new("UICorner")
	lCorner.CornerRadius = UDim.new(0, 5)
	lCorner.Parent = listHolder

	local lStroke = Instance.new("UIStroke")
	lStroke.Color = UI.Theme.NeonGreen
	lStroke.Thickness = 1
	lStroke.Parent = listHolder

	local lLayout = Instance.new("UIListLayout")
	lLayout.Padding = UDim.new(0, 3)
	lLayout.Parent = listHolder

	local lPad = Instance.new("UIPadding")
	lPad.PaddingTop = UDim.new(0, 4)
	lPad.PaddingBottom = UDim.new(0, 4)
	lPad.PaddingLeft = UDim.new(0, 4)
	lPad.PaddingRight = UDim.new(0, 4)
	lPad.Parent = listHolder

	local isOpen = false

	local function rebuildOptions()
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end

		local items = getItemsFn and getItemsFn() or {}
		local count = 0
		for _, item in ipairs(items) do
			count += 1
			local label = type(item) == "table" and (item.label or item.name or tostring(item)) or tostring(item)
			local optBtn = Instance.new("TextButton")
			optBtn.Size = UDim2.new(1, 0, 0, 26)
			optBtn.BackgroundColor3 = UI.Theme.BgCard
			optBtn.Font = Enum.Font.Code
			optBtn.TextSize = 11
			optBtn.TextColor3 = UI.Theme.TextMain
			optBtn.Text = label
			optBtn.Parent = listHolder

			local oc = Instance.new("UICorner")
			oc.CornerRadius = UDim.new(0, 4)
			oc.Parent = optBtn

			optBtn.MouseButton1Click:Connect(function()
				if onSelect then
					onSelect(item, label)
				end
				isOpen = false
				listHolder.Visible = false
				listHolder.Size = UDim2.new(1, 0, 0, 0)
				wrapper.Size = UDim2.new(1, -6, 0, 30)
				headerBtn.Text = titleText .. " [v]"
			end)
		end

		local totalListH = math.max(32, count * 29 + 10)
		listHolder.Size = UDim2.new(1, 0, 0, totalListH)
		wrapper.Size = UDim2.new(1, -6, 0, 34 + totalListH)
	end

	headerBtn.MouseButton1Click:Connect(function()
		isOpen = not isOpen
		if isOpen then
			rebuildOptions()
			listHolder.Visible = true
			headerBtn.Text = titleText .. " [^]"
		else
			listHolder.Visible = false
			listHolder.Size = UDim2.new(1, 0, 0, 0)
			wrapper.Size = UDim2.new(1, -6, 0, 30)
			headerBtn.Text = titleText .. " [v]"
		end
	end)

	return {
		Wrapper = wrapper,
		HeaderButton = headerBtn,
		SetHeaderText = function(newText)
			titleText = newText
			headerBtn.Text = titleText .. (isOpen and " [^]" or " [v]")
		end,
	}
end

-- Occasional 1-second red glitch loop
task.spawn(function()
	while screenGui.Parent do
		task.wait(math.random(12, 22))
		if not screenGui.Parent or not screenGui.Enabled then
			continue
		end

		local origPos = mainFrame.Position
		mainStroke.Color = UI.Theme.GlitchRed
		titleLabel.TextColor3 = UI.Theme.GlitchRed
		headerBar.BackgroundColor3 = UI.Theme.GlitchDark

		local t0 = os.clock()
		while os.clock() - t0 < 1.0 and screenGui.Parent do
			local jx = math.random(-2, 2)
			local jy = math.random(-1, 1)
			mainFrame.Position = UDim2.new(origPos.X.Scale, origPos.X.Offset + jx, origPos.Y.Scale, origPos.Y.Offset + jy)
			task.wait(0.06)
		end

		mainFrame.Position = origPos
		mainStroke.Color = UI.Theme.BorderGreen
		titleLabel.TextColor3 = UI.Theme.NeonGreen
		headerBar.BackgroundColor3 = UI.Theme.BgCard
	end
end)

-- ============================================================================
-- [PART 3: FARM_MODULE]
-- ============================================================================
local Farm = {}
local farmPage = tabPages["Farm"]

local passengerLbl = UI.MakeInfoLabel(farmPage, "Passengers: 0 | Stop: 1", 1)

local autoFarmBtn
autoFarmBtn = UI.MakeButton(farmPage, "Auto Farm: OFF", 2, function()
	Core.State.AutoFarm = not Core.State.AutoFarm
	if Core.State.AutoFarm then
		Core.State.FarmStopIndex = 1
		Core.State.LastPassengerCount = Core.CountPassengers(Core.GetMyJeep())
	end
	UI.SetToggleVisual(autoFarmBtn, Core.State.AutoFarm, "Auto Farm")
end)

local modeBtn
modeBtn = UI.MakeButton(farmPage, "Mode: Full Route", 3, function()
	if Core.State.FarmMode == "Full Route" then
		Core.State.FarmMode = "Drop-Offs Only"
	else
		Core.State.FarmMode = "Full Route"
	end
	modeBtn.Text = "Mode: " .. Core.State.FarmMode
end)

local autoOffEmptyBtn
autoOffEmptyBtn = UI.MakeButton(farmPage, "Auto-Off Empty: ON", 4, function()
	Core.State.AutoOffEmpty = not Core.State.AutoOffEmpty
	UI.SetToggleVisual(autoOffEmptyBtn, Core.State.AutoOffEmpty, "Auto-Off Empty")
end)
UI.SetToggleVisual(autoOffEmptyBtn, Core.State.AutoOffEmpty, "Auto-Off Empty")

local delayBtn
delayBtn = UI.MakeButton(farmPage, "Delay: " .. string.format("%.1fs", Core.DelayPresets[Core.State.DelayIndex]), 5, function()
	Core.State.DelayIndex = (Core.State.DelayIndex % #Core.DelayPresets) + 1
	delayBtn.Text = "Delay: " .. string.format("%.1fs", Core.DelayPresets[Core.State.DelayIndex])
end)

local routeDropdown
routeDropdown = UI.MakeInlineDropdown(
	farmPage,
	"Route: " .. Core.Routes[Core.State.RouteIndex],
	function()
		return Core.Routes
	end,
	function(item, label)
		for i, r in ipairs(Core.Routes) do
			if r == label then
				Core.State.RouteIndex = i
				break
			end
		end
		-- Reset stop index to 1 when switching routes
		Core.State.FarmStopIndex = 1
		routeDropdown.SetHeaderText("Route: " .. label)
	end,
	6
)

local autoTakeBtn
autoTakeBtn = UI.MakeButton(farmPage, "Auto Take: OFF", 7, function()
	Core.State.AutoTake = not Core.State.AutoTake
	UI.SetToggleVisual(autoTakeBtn, Core.State.AutoTake, "Auto Take")
end)

-- Inline Sukli Dropdown (no cramped floating side panel)
local sukliResultLbl
local sukliWrapper = Instance.new("Frame")
sukliWrapper.LayoutOrder = 8
sukliWrapper.Size = UDim2.new(1, -6, 0, 30)
sukliWrapper.BackgroundTransparency = 1
sukliWrapper.ClipsDescendants = true
sukliWrapper.Parent = farmPage

local sukliVLayout = Instance.new("UIListLayout")
sukliVLayout.Padding = UDim.new(0, 4)
sukliVLayout.SortOrder = Enum.SortOrder.LayoutOrder
sukliVLayout.Parent = sukliWrapper

local sukliToggleBtn = Instance.new("TextButton")
sukliToggleBtn.LayoutOrder = 1
sukliToggleBtn.Size = UDim2.new(1, 0, 0, 30)
sukliToggleBtn.BackgroundColor3 = UI.Theme.BgCard
sukliToggleBtn.Font = Enum.Font.Code
sukliToggleBtn.TextSize = 12
sukliToggleBtn.TextColor3 = UI.Theme.NeonGreen
sukliToggleBtn.Text = "Sukli [v]"
sukliToggleBtn.Parent = sukliWrapper

local stCorner = Instance.new("UICorner")
stCorner.CornerRadius = UDim.new(0, 5)
stCorner.Parent = sukliToggleBtn

local stStroke = Instance.new("UIStroke")
stStroke.Color = UI.Theme.DimGreen
stStroke.Thickness = 1
stStroke.Parent = sukliToggleBtn

local sukliBody = Instance.new("Frame")
sukliBody.LayoutOrder = 2
sukliBody.Size = UDim2.new(1, 0, 0, 156)
sukliBody.BackgroundColor3 = UI.Theme.BgInput
sukliBody.Visible = false
sukliBody.Parent = sukliWrapper

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0, 5)
sbCorner.Parent = sukliBody

local sbStroke = Instance.new("UIStroke")
sbStroke.Color = UI.Theme.NeonGreen
sbStroke.Thickness = 1
sbStroke.Parent = sukliBody

local sbLayout = Instance.new("UIListLayout")
sbLayout.Padding = UDim.new(0, 4)
sbLayout.Parent = sukliBody

local sbPad = Instance.new("UIPadding")
sbPad.PaddingTop = UDim.new(0, 5)
sbPad.PaddingBottom = UDim.new(0, 5)
sbPad.PaddingLeft = UDim.new(0, 5)
sbPad.PaddingRight = UDim.new(0, 5)
sbPad.Parent = sukliBody

local function recalcSukli()
	local activeRoute = Core.Routes[Core.State.RouteIndex]
	local defaultFare = Core.FareTable[activeRoute] or Core.State.SukliFare
	local fare = tonumber(Core.State.SukliFare) or defaultFare
	local ilan = math.max(1, tonumber(Core.State.SukliIlan) or 1)
	local disc = math.max(0, tonumber(Core.State.SukliDisc) or 0)
	local bayad = tonumber(Core.State.SukliBayad) or 0

	local totalDue = math.max(0, (fare * ilan) - disc)
	local sukli = bayad - totalDue
	if sukliResultLbl then
		sukliResultLbl.Text = string.format("Due: %d | Sukli: %d", totalDue, sukli)
	end
end

UI.MakeInputBox(sukliBody, "Bayad (e.g. 100)", tostring(Core.State.SukliBayad), 1, function(txt)
	Core.State.SukliBayad = tonumber(txt) or 0
	recalcSukli()
end).Size = UDim2.new(1, 0, 0, 26)

UI.MakeInputBox(sukliBody, "Ilan / Passengers (e.g. 1)", tostring(Core.State.SukliIlan), 2, function(txt)
	Core.State.SukliIlan = tonumber(txt) or 1
	recalcSukli()
end).Size = UDim2.new(1, 0, 0, 26)

UI.MakeInputBox(sukliBody, "Discount (e.g. 0)", tostring(Core.State.SukliDisc), 3, function(txt)
	Core.State.SukliDisc = tonumber(txt) or 0
	recalcSukli()
end).Size = UDim2.new(1, 0, 0, 26)

UI.MakeInputBox(sukliBody, "Fare per passenger", tostring(Core.State.SukliFare), 4, function(txt)
	Core.State.SukliFare = tonumber(txt) or 20
	recalcSukli()
end).Size = UDim2.new(1, 0, 0, 26)

sukliResultLbl = Instance.new("TextLabel")
sukliResultLbl.LayoutOrder = 5
sukliResultLbl.Size = UDim2.new(1, 0, 0, 24)
sukliResultLbl.BackgroundColor3 = UI.Theme.BgCard
sukliResultLbl.Font = Enum.Font.Code
sukliResultLbl.TextSize = 12
sukliResultLbl.TextColor3 = UI.Theme.NeonGreen
sukliResultLbl.Text = "Due: 25 | Sukli: 75"
sukliResultLbl.Parent = sukliBody
recalcSukli()

local sukliOpen = false
sukliToggleBtn.MouseButton1Click:Connect(function()
	sukliOpen = not sukliOpen
	sukliBody.Visible = sukliOpen
	sukliToggleBtn.Text = sukliOpen and "Sukli [^]" or "Sukli [v]"
	sukliWrapper.Size = UDim2.new(1, -6, 0, sukliOpen and 192 or 30)
end)

-- NPC conversion & food/water helpers
function Farm.FindNearestNPCByTerms(terms)
	local root = Core.GetRootPart()
	local bestCF, bestContainer, bestDist = nil, nil, math.huge

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Model") or desc:IsA("BasePart") or desc:IsA("ProximityPrompt") then
			local low = string.lower(desc.Name)
			if desc:IsA("ProximityPrompt") then
				low = low .. " " .. string.lower((desc.ActionText or "") .. " " .. (desc.ObjectText or ""))
			end

			local hit = false
			for _, t in ipairs(terms) do
				if string.find(low, string.lower(t), 1, true) then
					hit = true
					break
				end
			end

			if hit then
				local targetObj = desc:IsA("ProximityPrompt") and (desc:FindFirstAncestorOfClass("Model") or desc.Parent) or desc
				local cf = nil
				if targetObj and targetObj:IsA("BasePart") then
					cf = targetObj.CFrame
				elseif targetObj and targetObj:IsA("Model") then
					local ok, piv = pcall(function()
						return targetObj:GetPivot()
					end)
					if ok then
						cf = piv
					end
				end

				if cf then
					local dist = root and (cf.Position - root.Position).Magnitude or 0
					if dist < bestDist then
						bestDist = dist
						bestCF = cf
						bestContainer = targetObj
					end
				end
			end
		end
	end

	return bestCF, bestContainer
end

function Farm.InteractAndChooseNPC(npcTerms, choiceTerms)
	local cf, container = Farm.FindNearestNPCByTerms(npcTerms)
	if cf then
		Core.TPToCFrame(cf * CFrame.new(0, 0, 4))
		task.wait(0.25)
	end
	Core.FireProximityOrClick(container or Workspace, nil)
	task.wait(0.3)
	if choiceTerms then
		Core.ClickMatchingGuiButtons(choiceTerms, nil)
	end
end

UI.MakeSectionLabel(farmPage, "NPC Convert & Needs", 9)

UI.MakeButton(farmPage, "Pabarya", 10, function()
	Farm.InteractAndChooseNPC({ "pabarya", "barya", "convert", "palit", "npc" }, { "pabarya", "barya" })
end)

UI.MakeButton(farmPage, "Pabuo", 11, function()
	Farm.InteractAndChooseNPC({ "pabuo", "buo", "convert", "palit", "npc" }, { "pabuo", "buo" })
end)

UI.MakeButton(farmPage, "Food", 12, function()
	Farm.InteractAndChooseNPC({ "food", "pagkain", "kain", "tindahan", "carinderia", "vendor" }, { "food", "pagkain", "buy", "bili", "confirm" })
end)

UI.MakeButton(farmPage, "Water", 13, function()
	Farm.InteractAndChooseNPC({ "water", "tubig", "drink", "inum", "water station", "vendor" }, { "water", "tubig", "buy", "bili", "confirm" })
end)

-- Route stop collection
function Farm.GetRouteStops(routeName, mode)
	local parts = string.split(string.lower(routeName), " to ")
	local origin = parts[1] or ""
	local dest = parts[2] or ""

	local stops = {}
	local seenPositions = {}

	local function addCandidate(inst)
		local nameLow = string.lower(inst.Name)
		local isStop = string.find(nameLow, "stop", 1, true)
			or string.find(nameLow, "drop", 1, true)
			or string.find(nameLow, "baba", 1, true)
			or string.find(nameLow, "para", 1, true)
			or string.find(nameLow, "sakay", 1, true)
			or string.find(nameLow, "terminal", 1, true)

		if not isStop then
			return
		end

		local matchesRoute = (origin ~= "" and string.find(nameLow, origin, 1, true))
			or (dest ~= "" and string.find(nameLow, dest, 1, true))

		if not matchesRoute then
			return
		end

		if mode == "Drop-Offs Only" then
			local isDrop = string.find(nameLow, "drop", 1, true)
				or string.find(nameLow, "baba", 1, true)
				or string.find(nameLow, "para", 1, true)
			if not isDrop then
				return
			end
		end

		local cf = nil
		if inst:IsA("BasePart") then
			cf = inst.CFrame
		elseif inst:IsA("Model") then
			local ok, piv = pcall(function()
				return inst:GetPivot()
			end)
			if ok then
				cf = piv
			end
		end

		if cf then
			for _, existing in ipairs(seenPositions) do
				if (existing - cf.Position).Magnitude < 6 then
					return
				end
			end
			table.insert(seenPositions, cf.Position)
			table.insert(stops, cf)
		end
	end

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BasePart") or desc:IsA("Model") then
			addCandidate(desc)
		end
	end

	-- Fallback to destination / terminal match if specific stop parts are named generically
	if #stops == 0 and dest ~= "" then
		local fallbackCF = Core.FindMatchingPartOrModel({ dest })
		if fallbackCF then
			table.insert(stops, fallbackCF)
		end
	end

	return stops
end

function Farm.HasRateLimitNotice()
	for _, gui in ipairs(playerGui:GetDescendants()) do
		if gui:IsA("TextLabel") and gui.Visible then
			local low = string.lower(gui.Text or "")
			if string.find(low, "clicking too fast", 1, true) or string.find(low, "too fast", 1, true) then
				return true
			end
		end
	end
	return false
end

function Farm.RunAutoTakeStep()
	if not Core.State.AutoTake then
		return
	end
	if os.clock() < Core.State.TakeRateLimitedUntil then
		return
	end
	if Farm.HasRateLimitNotice() then
		Core.State.TakeRateLimitedUntil = os.clock() + 3.0
		return
	end

	local jeep = Core.GetMyJeep()
	Core.ClickMatchingGuiButtons({ "bayad", "take", "accept", "collect", "claim", "kunin" }, { "sukli", "change", "suklian" })
	if jeep then
		Core.FireProximityOrClick(jeep, { "bayad", "take", "accept", "collect", "claim", "kunin" })
	end
end

-- Main Auto Farm loop
task.spawn(function()
	while true do
		local delaySec = Core.DelayPresets[Core.State.DelayIndex] or 2.8
		local jeep = Core.GetMyJeep()
		local pax = Core.CountPassengers(jeep)

		if Core.State.AutoFarm then
			if Core.State.AutoOffEmpty and pax == 0 and Core.State.LastPassengerCount > 0 then
				Core.State.AutoFarm = false
				UI.SetToggleVisual(autoFarmBtn, false, "Auto Farm")
			else
				local routeName = Core.Routes[Core.State.RouteIndex]
				local stops = Farm.GetRouteStops(routeName, Core.State.FarmMode)
				if #stops > 0 then
					if Core.State.FarmStopIndex > #stops then
						Core.State.FarmStopIndex = 1
					end
					local targetCF = stops[Core.State.FarmStopIndex]
					Core.TPToCFrame(targetCF)

					-- Pause briefly if passengers are seated and one exits
					local beforePax = Core.CountPassengers(Core.GetMyJeep())
					local waitUntil = os.clock() + math.max(1.2, delaySec)
					while os.clock() < waitUntil and Core.State.AutoFarm do
						local nowPax = Core.CountPassengers(Core.GetMyJeep())
						if beforePax > 0 and nowPax < beforePax then
							task.wait(0.8)
							break
						end
						task.wait(0.25)
					end

					Core.State.FarmStopIndex = (Core.State.FarmStopIndex % #stops) + 1
				end
			end
		end

		Core.State.LastPassengerCount = pax
		passengerLbl.Text = string.format("  Passengers: %d | Stop: %d", pax, Core.State.FarmStopIndex)
		task.wait(math.max(0.4, delaySec))
	end
end)

task.spawn(function()
	while true do
		Farm.RunAutoTakeStep()
		task.wait(0.4)
	end
end)

-- ============================================================================
-- [PART 4: TELEPORT_MODULE]
-- ============================================================================
local TP = {}
local tpPage = tabPages["TP"]
local tpStatusLbl

local function setTPStatus(msg)
	Core.State.LastTPStatus = msg
	if tpStatusLbl then
		tpStatusLbl.Text = "  Status: " .. msg
	end
end

UI.MakeSectionLabel(tpPage, "Terminals", 1)
for idx, term in ipairs(Core.Terminals) do
	UI.MakeButton(tpPage, term.label, 1 + idx, function()
		local cf = Core.FindMatchingPartOrModel(term.keywords)
		if cf and Core.TPToCFrame(cf) then
			setTPStatus("TP -> " .. term.label)
		else
			setTPStatus("Not found: " .. term.label)
		end
	end)
end

UI.MakeSectionLabel(tpPage, "Drop Offs", 10)
for idx, drop in ipairs(Core.DropOffs) do
	UI.MakeButton(tpPage, drop.label, 10 + idx, function()
		local cf = Core.FindMatchingPartOrModel(drop.keywords)
		if cf and Core.TPToCFrame(cf) then
			setTPStatus("TP -> " .. drop.label)
		else
			setTPStatus("Not found: " .. drop.label)
		end
	end)
end

UI.MakeSectionLabel(tpPage, "Areas & Jeep", 20)
for idx, area in ipairs(Core.Areas) do
	UI.MakeButton(tpPage, area.label, 20 + idx, function()
		local cf = Core.FindMatchingPartOrModel(area.keywords)
		if cf and Core.TPToCFrame(cf) then
			setTPStatus("TP -> " .. area.label)
		else
			setTPStatus("Not found: " .. area.label)
		end
	end)
end

UI.MakeButton(tpPage, "TP to Jeep", 26, function()
	local jeep = Core.GetMyJeep()
	local prim = Core.GetJeepPrimaryPart(jeep)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if jeep and prim and char then
		char:PivotTo(prim.CFrame * CFrame.new(0, 3, -5))
		local seat = jeep:FindFirstChildWhichIsA("VehicleSeat", true) or jeep:FindFirstChildWhichIsA("Seat", true)
		if seat and hum and not seat.Occupant then
			pcall(function()
				seat:Sit(hum)
			end)
		end
		setTPStatus("TP -> Jeep")
	else
		setTPStatus("Jeep not found")
	end
end)

UI.MakeButton(tpPage, "TP the Jeep", 27, function()
	local jeep = Core.GetMyJeep()
	local root = Core.GetRootPart()
	if jeep and root then
		for _, part in ipairs(jeep:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
		jeep:PivotTo(root.CFrame * CFrame.new(0, 2, -9))
		setTPStatus("Brought Jeep to you")
	else
		setTPStatus("Jeep not found")
	end
end)

UI.MakeSectionLabel(tpPage, "TP to Player", 30)

local playerDropdown
playerDropdown = UI.MakeInlineDropdown(
	tpPage,
	"Target: None",
	function()
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= lp then
				table.insert(list, plr.Name)
			end
		end
		return list
	end,
	function(_, label)
		Core.State.SelectedPlayerName = label
		playerDropdown.SetHeaderText("Target: " .. label)
	end,
	31
)

UI.MakeButton(tpPage, "TP to Player", 32, function()
	local targetName = Core.State.SelectedPlayerName
	if not targetName then
		setTPStatus("Pick a player first")
		return
	end
	local targetPlr = Players:FindFirstChild(targetName)
	local tChar = targetPlr and targetPlr.Character
	local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart") or tChar:FindFirstChild("Torso") or tChar:FindFirstChild("UpperTorso"))
	local myChar = lp.Character
	if tRoot and myChar then
		myChar:PivotTo(tRoot.CFrame * CFrame.new(0, 0, -4))
		setTPStatus("TP -> " .. targetName)
	else
		setTPStatus("Player unavailable")
	end
end)

tpStatusLbl = UI.MakeInfoLabel(tpPage, "Status: " .. Core.State.LastTPStatus, 33)

-- ============================================================================
-- [PART 5: CHARACTER_MODULE]
-- ============================================================================
local Char = {}
local charPage = tabPages["Char"]

local function getActiveSpeed()
	if Core.State.CustomSpeed and Core.State.CustomSpeed > 0 then
		return Core.State.CustomSpeed
	end
	return Core.SpeedPresets[Core.State.SpeedPresetIndex] or 28
end

local function getActiveJump()
	if Core.State.CustomJump and Core.State.CustomJump > 0 then
		return Core.State.CustomJump
	end
	return Core.JumpPresets[Core.State.JumpPresetIndex] or 75
end

local speedToggleBtn
speedToggleBtn = UI.MakeButton(charPage, "Speed: OFF", 1, function()
	Core.State.SpeedOn = not Core.State.SpeedOn
	UI.SetToggleVisual(speedToggleBtn, Core.State.SpeedOn, "Speed (" .. tostring(getActiveSpeed()) .. ")")
end)

local speedPresetBtn
speedPresetBtn = UI.MakeButton(charPage, "Speed Preset: " .. tostring(Core.SpeedPresets[Core.State.SpeedPresetIndex]), 2, function()
	Core.State.SpeedPresetIndex = (Core.State.SpeedPresetIndex % #Core.SpeedPresets) + 1
	Core.State.CustomSpeed = nil
	speedPresetBtn.Text = "Speed Preset: " .. tostring(Core.SpeedPresets[Core.State.SpeedPresetIndex])
	if Core.State.SpeedOn then
		UI.SetToggleVisual(speedToggleBtn, true, "Speed (" .. tostring(getActiveSpeed()) .. ")")
	end
end)

UI.MakeInputBox(charPage, "Custom WalkSpeed (e.g. 50)", "", 3, function(txt)
	local n = tonumber(txt)
	if n and n > 0 then
		Core.State.CustomSpeed = n
		if Core.State.SpeedOn then
			UI.SetToggleVisual(speedToggleBtn, true, "Speed (" .. tostring(n) .. ")")
		end
	end
end)

local jumpToggleBtn
jumpToggleBtn = UI.MakeButton(charPage, "Jump: OFF", 4, function()
	Core.State.JumpOn = not Core.State.JumpOn
	UI.SetToggleVisual(jumpToggleBtn, Core.State.JumpOn, "Jump (" .. tostring(getActiveJump()) .. ")")
end)

local jumpPresetBtn
jumpPresetBtn = UI.MakeButton(charPage, "Jump Preset: " .. tostring(Core.JumpPresets[Core.State.JumpPresetIndex]), 5, function()
	Core.State.JumpPresetIndex = (Core.State.JumpPresetIndex % #Core.JumpPresets) + 1
	Core.State.CustomJump = nil
	jumpPresetBtn.Text = "Jump Preset: " .. tostring(Core.JumpPresets[Core.State.JumpPresetIndex])
	if Core.State.JumpOn then
		UI.SetToggleVisual(jumpToggleBtn, true, "Jump (" .. tostring(getActiveJump()) .. ")")
	end
end)

UI.MakeInputBox(charPage, "Custom JumpPower (e.g. 120)", "", 6, function(txt)
	local n = tonumber(txt)
	if n and n > 0 then
		Core.State.CustomJump = n
		if Core.State.JumpOn then
			UI.SetToggleVisual(jumpToggleBtn, true, "Jump (" .. tostring(n) .. ")")
		end
	end
end)

local flyBtn
flyBtn = UI.MakeButton(charPage, "Fly: OFF", 7, function()
	Core.State.FlyOn = not Core.State.FlyOn
	UI.SetToggleVisual(flyBtn, Core.State.FlyOn, "Fly")
end)

local jeepFlyBtn
jeepFlyBtn = UI.MakeButton(charPage, "Jeep Fly: OFF", 8, function()
	Core.State.JeepFlyOn = not Core.State.JeepFlyOn
	UI.SetToggleVisual(jeepFlyBtn, Core.State.JeepFlyOn, "Jeep Fly")
end)

local noclipBtn
noclipBtn = UI.MakeButton(charPage, "NoClip: OFF", 9, function()
	Core.State.NoClipOn = not Core.State.NoClipOn
	if not Core.State.NoClipOn then
		for part, origCollide in pairs(savedCanCollide) do
			if part and part.Parent then
				part.CanCollide = origCollide
			end
		end
		table.clear(savedCanCollide)
	end
	UI.SetToggleVisual(noclipBtn, Core.State.NoClipOn, "NoClip")
end)

-- Camera-POV flight velocity calculation (universal/JJSploit style)
function Char.ComputeCameraPOVVelocity(speed)
	local hum = Core.GetHumanoid()
	local cam = Core.GetCamera()
	if not hum or not cam then
		return Vector3.zero
	end

	local moveDir = hum.MoveDirection
	local look = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector

	-- Project MoveDirection onto camera's horizontal Right and forward Look vectors
	local forwardAmount = moveDir:Dot(Vector3.new(look.X, 0, look.Z).Unit == Vector3.new(look.X, 0, look.Z).Unit and Vector3.new(look.X, 0, look.Z) or Vector3.zero)
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude > 0.001 then
		flatLook = flatLook.Unit
	end
	local flatRight = Vector3.new(right.X, 0, right.Z)
	if flatRight.Magnitude > 0.001 then
		flatRight = flatRight.Unit
	end

	local fDot = moveDir:Dot(flatLook)
	local rDot = moveDir:Dot(flatRight)

	local vel = (cam.CFrame.LookVector * fDot + flatRight * rDot) * speed

	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		vel += Vector3.new(0, speed * 0.75, 0)
	elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		vel -= Vector3.new(0, speed * 0.75, 0)
	end

	return vel
end

function Char.StepCharacterPhysics()
	local char = lp.Character
	local hum = Core.GetHumanoid()
	local root = Core.GetRootPart()

	if hum then
		if Core.State.SpeedOn then
			hum.WalkSpeed = getActiveSpeed()
		end
		if Core.State.JumpOn then
			hum.UseJumpPower = true
			hum.JumpPower = getActiveJump()
		end
	end

	if Core.State.NoClipOn and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				if savedCanCollide[part] == nil then
					savedCanCollide[part] = part.CanCollide
				end
				part.CanCollide = false
			end
		end
	end

	if Core.State.FlyOn and root and hum then
		hum.PlatformStand = true
		root.AssemblyLinearVelocity = Char.ComputeCameraPOVVelocity(Core.State.FlySpeed)
	elseif hum and hum.PlatformStand and not Core.State.FlyOn then
		hum.PlatformStand = false
	end

	if Core.State.JeepFlyOn then
		local jeep = Core.GetMyJeep()
		local prim = Core.GetJeepPrimaryPart(jeep)
		if jeep and prim then
			local v = Char.ComputeCameraPOVVelocity(Core.State.JeepFlySpeed)
			for _, part in ipairs(jeep:GetDescendants()) do
				if part:IsA("BasePart") then
					part.AssemblyLinearVelocity = v
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end
end

-- ============================================================================
-- [PART 6: TOOLS_MODULE]
-- ============================================================================
local Tools = {}
local toolsPage = tabPages["Tools"]

local fullBrightBtn
fullBrightBtn = UI.MakeButton(toolsPage, "Full Bright: OFF", 1, function()
	Core.State.FullBrightOn = not Core.State.FullBrightOn
	if Core.State.FullBrightOn then
		savedLighting = {
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			Brightness = Lighting.Brightness,
			GlobalShadows = Lighting.GlobalShadows,
		}
		Lighting.Ambient = Color3.new(1, 1, 1)
		Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		Lighting.Brightness = 2
		Lighting.GlobalShadows = false
	else
		if savedLighting then
			Lighting.Ambient = savedLighting.Ambient
			Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
			Lighting.Brightness = savedLighting.Brightness
			Lighting.GlobalShadows = savedLighting.GlobalShadows
		end
	end
	UI.SetToggleVisual(fullBrightBtn, Core.State.FullBrightOn, "Full Bright")
end)

local xrayBtn
xrayBtn = UI.MakeButton(toolsPage, "X-Ray: OFF", 2, function()
	Core.State.XRayOn = not Core.State.XRayOn
	if Core.State.XRayOn then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") and not desc:IsDescendantOf(lp.Character or Workspace) then
				if savedXRayTrans[desc] == nil then
					savedXRayTrans[desc] = desc.LocalTransparencyModifier
				end
				desc.LocalTransparencyModifier = 0.65
			end
		end
	else
		for part, origVal in pairs(savedXRayTrans) do
			if part and part.Parent then
				part.LocalTransparencyModifier = origVal
			end
		end
		table.clear(savedXRayTrans)
	end
	UI.SetToggleVisual(xrayBtn, Core.State.XRayOn, "X-Ray")
end)

UI.MakeButton(toolsPage, "Jeep Unstick", 3, function()
	local jeep = Core.GetMyJeep()
	local prim = Core.GetJeepPrimaryPart(jeep)
	if jeep and prim then
		local pos = prim.Position + Vector3.new(0, 4, 0)
		local _, yaw, _ = prim.CFrame:ToOrientation()
		jeep:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0))
		for _, part in ipairs(jeep:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end
end)

local antiAfkBtn
antiAfkBtn = UI.MakeButton(toolsPage, "Anti-AFK: ON", 4, function()
	Core.State.AntiAFKOn = not Core.State.AntiAFKOn
	UI.SetToggleVisual(antiAfkBtn, Core.State.AntiAFKOn, "Anti-AFK")
end)
UI.SetToggleVisual(antiAfkBtn, Core.State.AntiAFKOn, "Anti-AFK")

lp.Idled:Connect(function()
	if Core.State.AntiAFKOn then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end)

-- ============================================================================
-- [PART 7: EXTRAS_AND_RUNTIME]
-- ============================================================================
local Extras = {}
local extrasPage = tabPages["Extras"]

local weaponDropdown
weaponDropdown = UI.MakeInlineDropdown(
	extrasPage,
	"Weapon: " .. Core.State.SelectedWeapon,
	function()
		return Core.Weapons
	end,
	function(_, label)
		Core.State.SelectedWeapon = label
		weaponDropdown.SetHeaderText("Weapon: " .. label)
	end,
	1
)

UI.MakeButton(extrasPage, "Spawn Weapon", 2, function()
	local chosen = string.lower(Core.State.SelectedWeapon or "")
	local backpack = lp:FindFirstChildOfClass("Backpack")
	local char = lp.Character

	-- Pull from ReplicatedStorage / Lighting if available, else create a clean local Tool
	local foundTemplate = nil
	for _, container in ipairs({ game:GetService("ReplicatedStorage"), Lighting }) do
		for _, item in ipairs(container:GetDescendants()) do
			if item:IsA("Tool") and string.find(string.lower(item.Name), chosen, 1, true) then
				foundTemplate = item
				break
			end
		end
		if foundTemplate then
			break
		end
	end

	if foundTemplate and backpack then
		local clone = foundTemplate:Clone()
		clone.Parent = backpack
		return
	end

	if backpack then
		local tool = Instance.new("Tool")
		tool.Name = Core.State.SelectedWeapon
		tool.RequiresHandle = true

		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.4, 0.4, 2.2)
		handle.Color = UI.Theme.NeonGreen
		handle.Material = Enum.Material.Neon
		handle.Parent = tool

		tool.Activated:Connect(function()
			local cam = Core.GetCamera()
			local root = Core.GetRootPart()
			if cam and root then
				-- Harmless visual pulse
				local bolt = Instance.new("Part")
				bolt.Size = Vector3.new(0.2, 0.2, 1.5)
				bolt.Anchored = true
				bolt.CanCollide = false
				bolt.Material = Enum.Material.Neon
				bolt.Color = UI.Theme.NeonGreen
				bolt.CFrame = CFrame.lookAt(handle.Position, cam.CFrame.Position + cam.CFrame.LookVector * 60)
				bolt.Parent = Workspace
				game:GetService("Debris"):AddItem(bolt, 0.12)
			end
		end)

		tool.Parent = backpack
		if char then
			tool.Parent = char
		end
	end
end)

UI.MakeInfoLabel(extrasPage, "RMB=scope | V=lock | U=unlock", 3)

-- Scope / Shift-Lock keybinds
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	local cam = Core.GetCamera()
	if input.KeyCode == Enum.KeyCode.V then
		pcall(function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end)
	elseif input.KeyCode == Enum.KeyCode.U then
		pcall(function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end)
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 and cam then
		local char = lp.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if tool and string.find(string.lower(tool.Name), "sniper", 1, true) then
			cam.FieldOfView = 30
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local cam = Core.GetCamera()
	if input.UserInputType == Enum.UserInputType.MouseButton2 and cam then
		cam.FieldOfView = 70
	end
end)

-- Master Heartbeat loop
RunService.Heartbeat:Connect(function()
	Char.StepCharacterPhysics()
end)
