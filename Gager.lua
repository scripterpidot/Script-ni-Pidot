-- Script ni Pidot [Del] - Diesel n' Steel Utility (Full Single-File Build)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local pgui = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 15)

-- Optional uploaded flag decal ID (0 = uses built-in procedural PH flag matching ph.jpg)
local CustomFlagAssetId = 0

local SpeedPresets = { 16, 24, 32, 45, 60, 80 }
local JumpPresets = { 50, 65, 85, 110, 140 }
local DelayPresets = { 2.0, 2.8, 4.0 }

local RoutesList = {
    "Bulakan to Balagtas",
    "Bulakan to Guiguinto",
    "Bulakan to Malolos",
    "Balagtas to Bulakan",
    "Guiguinto to Bulakan",
    "Malolos to Bulakan"
}

local TerminalList = {
    "Bulacan Terminal",
    "Guiguinto Terminal",
    "Balagtas Terminal",
    "Malolos Terminal"
}

local DropOffList = {
    "Bulacan Drop Off",
    "Balagtas Drop Off",
    "Malolos Drop Off",
    "Guiguinto Drop Off"
}

local CommonGearList = {
    { Name = "Katana", Id = 11453385, Kind = "melee", Swing = "slice" },
    { Name = "Ronin Katana", Id = 12187348, Kind = "melee", Swing = "cleave" },
    { Name = "Claymore", Id = 11452821, Kind = "melee", Swing = "heavy_arc" },
    { Name = "Venomshank", Id = 68603324, Kind = "melee", Swing = "thrust" },
    { Name = "Survival Knife", Id = 121946387, Kind = "melee", Swing = "thrust" },
    { Name = "Danger Dagger", Id = 96669682, Kind = "melee", Swing = "slice" },
    { Name = "Ghostfire Dagger", Id = 62350856, Kind = "melee", Swing = "cleave" },
    { Name = "Tactical Pistol", Id = 74433039865554, Kind = "gun", Style = "tactical" },
    { Name = "Luger Pistol", Id = 95354288, Kind = "gun", Style = "luger" },
    { Name = "Red Hyperlaser", Id = 212296936, Kind = "gun", Style = "laser_red" },
    { Name = "Marshmallow Shooter", Id = 904534058, Kind = "gun", Style = "marshmallow" },
    { Name = "Pizza Launcher", Id = 2906732820, Kind = "gun", Style = "pizza" },
    { Name = "City Sniper", Id = 128551838390133, Kind = "sniper", Style = "sniper" },
    { Name = "Marksman Sniper", Id = 59109999, Kind = "sniper", Style = "sniper" },
    { Name = "Recon Sniper", Id = 155422771, Kind = "sniper", Style = "sniper" }
}

-- Fare Tables: { keys, reg, disc }
local FareTable = {
    ["Bulakan to Malolos"] = {
        { keys = { "maysantol", "san nicolas", "pitpitan" }, reg = 14, disc = 12 },
        { keys = { "mambog" }, reg = 16, disc = 14 },
        { keys = { "matimbo" }, reg = 18, disc = 16 },
        { keys = { "panasahan" }, reg = 20, disc = 18 },
        { keys = { "bagna" }, reg = 22, disc = 20 },
        { keys = { "atlag" }, reg = 24, disc = 22 },
        { keys = { "san juan", "sto. rosario", "sto rosario", "santo rosario" }, reg = 26, disc = 24 }
    },
    ["Malolos to Bulakan"] = {
        { keys = { "atlag", "bagna", "panasahan" }, reg = 14, disc = 12 },
        { keys = { "matimbo" }, reg = 16, disc = 14 },
        { keys = { "mambog" }, reg = 18, disc = 16 },
        { keys = { "pitpitan" }, reg = 20, disc = 18 },
        { keys = { "san nicolas" }, reg = 22, disc = 20 },
        { keys = { "maysantol" }, reg = 24, disc = 22 },
        { keys = { "bagumbayan", "san jose" }, reg = 26, disc = 24 }
    }
}

local State = {
    ActiveTab = 1,
    AutoFarm = false,
    FarmMode = "AllRoute", -- "AllRoute" or "DropOnly"
    AutoOffEmpty = true,
    EmptyGrace = 2,
    DelayIdx = 2,
    FarmDelay = 2.8,
    RouteName = "Bulakan to Malolos",
    AutoTake = false,
    SelectedGear = CommonGearList[14], -- Marksman Sniper

    -- Sukli Counter state
    Bayad = 0,
    Ilan = 1,
    Disc = 0, -- 0 = regular, 1 = discounted
    ManualFare = nil,
    DetectedDest = "",

    -- Pabarya / Pabuo state
    PabaryaAmount = 0,
    PabuoAmount = 0,

    -- Character & Jeep Flight state
    SpeedOn = false,
    SpeedIdx = 3,
    WalkSpeed = 32,
    JumpOn = false,
    JumpIdx = 2,
    JumpPower = 65,
    FlyOn = false,
    FlySpeed = 42,
    JeepFlyOn = false,
    JeepFlySpeed = 65,
    NoClipOn = false,

    -- Utility state
    FullBright = false,
    XRayOn = false,
    AntiAfkOn = true
}

local SavedLighting = {
    Captured = false,
    Brightness = 2,
    ClockTime = 14,
    Ambient = Color3.fromRGB(140, 140, 140),
    OutdoorAmbient = Color3.fromRGB(140, 140, 140),
    FogEnd = 100000,
    GlobalShadows = true
}

local function CaptureLighting()
    if SavedLighting.Captured then return end
    pcall(function()
        SavedLighting.Brightness = Lighting.Brightness
        SavedLighting.ClockTime = Lighting.ClockTime
        SavedLighting.Ambient = Lighting.Ambient
        SavedLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        SavedLighting.FogEnd = Lighting.FogEnd
        SavedLighting.GlobalShadows = Lighting.GlobalShadows
        SavedLighting.Captured = true
    end)
end

local function ApplyFullBright()
    CaptureLighting()
    pcall(function()
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    end)
end

local function RestoreLighting()
    if not SavedLighting.Captured then return end
    pcall(function()
        Lighting.Brightness = SavedLighting.Brightness
        Lighting.ClockTime = SavedLighting.ClockTime
        Lighting.Ambient = SavedLighting.Ambient
        Lighting.OutdoorAmbient = SavedLighting.OutdoorAmbient
        Lighting.FogEnd = SavedLighting.FogEnd
        Lighting.GlobalShadows = SavedLighting.GlobalShadows
    end)
end

local function GetSafeGuiParent()
    if pgui then return pgui end
    if gethui then
        local ok, g = pcall(gethui)
        if ok and g then return g end
    end
    local okC, c = pcall(function() return game:GetService("CoreGui") end)
    if okC and c then return c end
    return nil
end

local guiParent = GetSafeGuiParent()
if not guiParent then
    warn("[Pidot] Could not find a valid GUI parent.")
    return
end

pcall(function()
    for _, name in ipairs({ "ScriptNiPidot_UI", "DnS_4Panel_UI", "DnS_Mobile_V3", "PidotWeaponOverlay_UI" }) do
        local old = guiParent:FindFirstChild(name)
        if old then old:Destroy() end
    end
end)

local function GetMyJeep()
    local folder = workspace:FindFirstChild("Jeepnies")
    if not folder then return nil, nil end
    local myName = string.lower(lp.Name)
    for _, j in ipairs(folder:GetChildren()) do
        if string.find(string.lower(j.Name), myName, 1, true) then
            local seat = j:FindFirstChild("DriveSeat", true)
            if not seat then
                for _, d in ipairs(j:GetDescendants()) do
                    if d:IsA("VehicleSeat") or d:IsA("Seat") then
                        seat = d
                        break
                    end
                end
            end
            return j, seat
        end
    end
    return nil, nil
end

local function CountPassengers()
    local jeep, driveSeat = GetMyJeep()
    if not jeep then return 0 end
    local char = lp.Character
    local myHum = char and char:FindFirstChildOfClass("Humanoid")
    local n = 0
    for _, d in ipairs(jeep:GetDescendants()) do
        if (d:IsA("Seat") or d:IsA("VehicleSeat")) and d ~= driveSeat then
            if d.Occupant and d.Occupant ~= myHum then
                n += 1
            end
        end
    end
    return n
end

local function TPToCFrame(cf)
    if not cf then return end
    pcall(function()
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local jeep, driveSeat = GetMyJeep()

        local seat = (hum and hum.SeatPart and hum.SeatPart:IsA("BasePart")) and hum.SeatPart or driveSeat
        if jeep and seat and hum and (seat.Occupant == hum or hum.SeatPart == seat) then
            local pivot = jeep:GetPivot()
            local offset = pivot:ToObjectSpace(seat.CFrame)
            jeep:PivotTo(cf * offset:Inverse())
        else
            root.CFrame = cf
        end
    end)
end

local function TPJeepToMe()
    local jeep = GetMyJeep()
    if not jeep then return false end
    local ok = false
    pcall(function()
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local _, yRot, _ = root.CFrame:ToEulerAnglesYXZ()
        local targetCF = CFrame.new(root.Position + (root.CFrame.LookVector * 10) + Vector3.new(0, 2, 0)) * CFrame.Angles(0, yRot, 0)
        jeep:PivotTo(targetCF)
        ok = true
    end)
    return ok
end

local function UnstickMyJeep()
    local jeep = GetMyJeep()
    if not jeep then return false end
    pcall(function()
        local piv = jeep:GetPivot()
        local _, yRot, _ = piv:ToEulerAnglesYXZ()
        jeep:PivotTo(CFrame.new(piv.Position + Vector3.new(0, 5, 0)) * CFrame.Angles(0, yRot, 0))
    end)
    return true
end

local function GetMisc()
    local map = workspace:FindFirstChild("Map")
    return map and map:FindFirstChild("Misc")
end

local function NormalizeRouteKey(raw)
    local s = string.lower(tostring(raw or "")):gsub("[%s_%-]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    local hasBul = string.find(s, "bulacan", 1, true) ~= nil or string.find(s, "bulakan", 1, true) ~= nil
    local hasBal = string.find(s, "balagtas", 1, true) ~= nil
    local hasMal = string.find(s, "malolos", 1, true) ~= nil
    local hasGui = string.find(s, "guiguinto", 1, true) ~= nil

    local pBul = string.find(s, "bulacan", 1, true) or string.find(s, "bulakan", 1, true)
    if hasBul and hasBal then
        local pBal = string.find(s, "balagtas", 1, true)
        return (pBul and pBal and pBul < pBal) and "Bulakan to Balagtas" or "Balagtas to Bulakan"
    end
    if hasBul and hasMal then
        local pMal = string.find(s, "malolos", 1, true)
        return (pBul and pMal and pBul < pMal) and "Bulakan to Malolos" or "Malolos to Bulakan"
    end
    if hasBul and hasGui then
        local pGui = string.find(s, "guiguinto", 1, true)
        return (pBul and pGui and pBul < pGui) and "Bulakan to Guiguinto" or "Guiguinto to Bulakan"
    end
    return raw
end

local function ResolveRouteFolders(routeLabel)
    local folders = {}
    local seenFolder = {}
    local cleanTarget = NormalizeRouteKey(routeLabel)

    local function tryAddFolder(f)
        if f and not seenFolder[f] then
            seenFolder[f] = true
            table.insert(folders, f)
        end
    end

    pcall(function()
        local misc = GetMisc()
        local ps = misc and misc:FindFirstChild("PassengerSpawnPoints")
        if not ps then return end
        for _, ch in ipairs(ps:GetChildren()) do
            if NormalizeRouteKey(ch.Name) == cleanTarget then
                tryAddFolder(ch)
            end
        end
        if #folders == 0 then
            local a, b = string.match(string.lower(cleanTarget), "^(.-)%s+to%s+(.+)$")
            if a and b then
                local aAlt = a == "bulakan" and "bulacan" or a
                local bAlt = b == "bulakan" and "bulacan" or b
                for _, ch in ipairs(ps:GetChildren()) do
                    local low = string.lower(ch.Name)
                    if (string.find(low, a, 1, true) or string.find(low, aAlt, 1, true))
                        and (string.find(low, b, 1, true) or string.find(low, bAlt, 1, true)) then
                        tryAddFolder(ch)
                    end
                end
            end
        end
    end)
    return folders
end

local function GetFarmPoints(routeLabel, mode)
    local pts, seen = {}, {}
    local normRoute = NormalizeRouteKey(routeLabel)
    local isMalToBul = (normRoute == "Malolos to Bulakan")
    local isBulToMal = (normRoute == "Bulakan to Malolos")

    local function addPoint(part, keyPrefix)
        if not (part and part:IsA("BasePart") and part.Parent) then return end
        local k = tostring(keyPrefix or "") .. "_"
            .. tostring(math.floor(part.Position.X / 12)) .. "_"
            .. tostring(math.floor(part.Position.Y / 12)) .. "_"
            .. tostring(math.floor(part.Position.Z / 12))
        if not seen[k] then
            seen[k] = true
            table.insert(pts, part)
        end
    end

    pcall(function()
        local misc = GetMisc()
        local ps = misc and misc:FindFirstChild("PassengerSpawnPoints")
        local matchedFolders = ResolveRouteFolders(routeLabel)
        local targetRoots = (#matchedFolders > 0) and matchedFolders or (ps and { ps } or {})

        if mode == "DropOnly" then
            for _, rf in ipairs(targetRoots) do
                for _, d in ipairs(rf:GetDescendants()) do
                    if d:IsA("BasePart") then
                        local lowName = string.lower(d.Name)
                        local lowFull = string.lower(d:GetFullName())
                        if string.find(lowName, "drop", 1, true)
                            or string.find(lowName, "baba", 1, true)
                            or string.find(lowFull, "dropoff", 1, true)
                            or string.find(lowFull, "drop_off", 1, true)
                            or string.find(lowFull, "drop off", 1, true)
                        then
                            addPoint(d, "drop")
                        end
                    end
                end
            end
        else
            for _, rf in ipairs(targetRoots) do
                local children = rf:GetChildren()
                if isMalToBul then
                    for i = #children, 1, -1 do
                        local ch = children[i]
                        if ch:IsA("BasePart") then
                            addPoint(ch, "ch")
                        else
                            local sub = {}
                            for _, d in ipairs(ch:GetDescendants()) do
                                if d:IsA("BasePart") then table.insert(sub, d) end
                            end
                            for j = #sub, 1, -1 do
                                addPoint(sub[j], ch.Name)
                            end
                        end
                    end
                else
                    for _, ch in ipairs(children) do
                        if ch:IsA("BasePart") then
                            addPoint(ch, "ch")
                        else
                            for _, d in ipairs(ch:GetDescendants()) do
                                if d:IsA("BasePart") then
                                    addPoint(d, ch.Name)
                                end
                            end
                        end
                    end
                end
            end

            local tp = misc and misc:FindFirstChild("TerminalParts")
            if tp then
                for _, tr in ipairs(tp:GetChildren()) do
                    if NormalizeRouteKey(tr.Name) == normRoute then
                        for _, d in ipairs(tr:GetDescendants()) do
                            if d:IsA("BasePart") then
                                addPoint(d, "term")
                            end
                        end
                    end
                end
            end
        end
    end)

    -- If Malolos <-> Bulakan points are ordered along one axis, keep consistent traversal direction
    if #pts > 1 and (isMalToBul or isBulToMal) then
        local firstPos = pts[1].Position
        local lastPos = pts[#pts].Position
        local dx = math.abs(lastPos.X - firstPos.X)
        local dz = math.abs(lastPos.Z - firstPos.Z)
        if dx >= dz then
            table.sort(pts, function(a, b)
                if isMalToBul then
                    return (lastPos.X >= firstPos.X) and (a.Position.X > b.Position.X) or (a.Position.X < b.Position.X)
                else
                    return (lastPos.X >= firstPos.X) and (a.Position.X < b.Position.X) or (a.Position.X > b.Position.X)
                end
            end)
        else
            table.sort(pts, function(a, b)
                if isMalToBul then
                    return (lastPos.Z >= firstPos.Z) and (a.Position.Z > b.Position.Z) or (a.Position.Z < b.Position.Z)
                else
                    return (lastPos.Z >= firstPos.Z) and (a.Position.Z < b.Position.Z) or (a.Position.Z > b.Position.Z)
                end
            end)
        end
    end

    return pts
end

-- Exact destination overrides requested:
-- Bulacan Drop Off -> Balagtas Drop Off
-- Malolos Drop Off -> Bulacan Drop Off
-- Terminals map directly to their own place (Bulacan -> Bulacan, Guiguinto -> Guiguinto, Balagtas -> Balagtas, Malolos -> Malolos)
local function ResolveDestinationQuery(exactLabel, isDropOff)
    local low = string.lower(tostring(exactLabel or ""))
    if isDropOff then
        if string.find(low, "bulacan", 1, true) or string.find(low, "bulakan", 1, true) then
            return "balagtas drop off", { "balagtas" }, true
        elseif string.find(low, "malolos", 1, true) then
            return "bulacan drop off", { "bulacan", "bulakan" }, true
        elseif string.find(low, "balagtas", 1, true) then
            return "balagtas drop off", { "balagtas" }, true
        elseif string.find(low, "guiguinto", 1, true) then
            return "guiguinto drop off", { "guiguinto" }, true
        end
    end

    if string.find(low, "bulacan", 1, true) or string.find(low, "bulakan", 1, true) then
        return "bulacan", { "bulacan", "bulakan" }, false
    elseif string.find(low, "guiguinto", 1, true) then
        return "guiguinto", { "guiguinto" }, false
    elseif string.find(low, "balagtas", 1, true) then
        return "balagtas", { "balagtas" }, false
    elseif string.find(low, "malolos", 1, true) then
        return "malolos", { "malolos" }, false
    end
    return low, { low }, false
end

local function FindNamedLocationCF(exactLabel, isDropOff)
    local result = nil
    local _, placeKeywords, forceDrop = ResolveDestinationQuery(exactLabel, isDropOff)
    local wantDrop = isDropOff or forceDrop

    local function matchesPlace(str)
        local s = string.lower(str)
        for _, kw in ipairs(placeKeywords) do
            if string.find(s, kw, 1, true) then
                return true
            end
        end
        return false
    end

    pcall(function()
        local misc = GetMisc()
        local jeepFolder = workspace:FindFirstChild("Jeepnies")
        if wantDrop then
            local searchRoots = {
                misc and misc:FindFirstChild("PassengerSpawnPoints"),
                misc,
                workspace:FindFirstChild("Map")
            }
            for _, root in ipairs(searchRoots) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("BasePart") and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                            local full = string.lower(d:GetFullName())
                            local hasDrop = string.find(full, "drop", 1, true) or string.find(full, "baba", 1, true)
                            if hasDrop and matchesPlace(full) then
                                result = d.CFrame + Vector3.new(0, 4, 0)
                                return
                            end
                        end
                    end
                end
            end
            for _, root in ipairs(searchRoots) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("BasePart") and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                            if matchesPlace(d:GetFullName()) then
                                result = d.CFrame + Vector3.new(0, 4, 0)
                                return
                            end
                        end
                    end
                end
            end
        else
            local searchRoots = {
                misc and misc:FindFirstChild("TerminalParts"),
                misc and misc:FindFirstChild("TerminalSpawnPoints"),
                misc,
                workspace:FindFirstChild("Map")
            }
            for _, root in ipairs(searchRoots) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("BasePart") and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                            local full = string.lower(d:GetFullName())
                            local hasTerm = string.find(full, "terminal", 1, true) or string.find(full, "spawn", 1, true)
                            if hasTerm and matchesPlace(full) then
                                result = d.CFrame + Vector3.new(0, 4, 0)
                                return
                            end
                        end
                    end
                end
            end
            for _, root in ipairs(searchRoots) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("BasePart") and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                            if matchesPlace(d:GetFullName()) then
                                result = d.CFrame + Vector3.new(0, 4, 0)
                                return
                            end
                        end
                    end
                end
            end
        end
    end)
    return result
end

local function FindHouseCF()
    local result = nil
    local lowUser = string.lower(lp.Name)
    pcall(function()
        local misc = GetMisc()
        local jeepFolder = workspace:FindFirstChild("Jeepnies")
        for _, root in ipairs({ misc, workspace:FindFirstChild("Map"), workspace }) do
            if root then
                for _, d in ipairs(root:GetDescendants()) do
                    if string.find(string.lower(d.Name), lowUser, 1, true) and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                        if d:IsA("BasePart") then
                            result = d.CFrame + Vector3.new(0, 4, 0)
                            return
                        elseif d:IsA("Model") then
                            local sp = d:FindFirstChild("CharacterSpawn", true) or d:FindFirstChild("JeepneySpawn", true)
                            result = sp and (sp.CFrame + Vector3.new(0, 4, 0)) or (d:GetPivot() * CFrame.new(0, 4, 0))
                            return
                        end
                    end
                end
            end
        end
        if misc then
            for _, fname in ipairs({ "Houses", "Bahay", "Garages" }) do
                local f = misc:FindFirstChild(fname)
                if f then
                    local sp = f:FindFirstChild("CharacterSpawn", true) or f:FindFirstChild("JeepneySpawn", true) or f:FindFirstChildWhichIsA("BasePart", true)
                    if sp and sp:IsA("BasePart") then
                        result = sp.CFrame + Vector3.new(0, 4, 0)
                        return
                    end
                end
            end
        end
    end)
    return result
end

local function FindKeywordAreaCF(keywords)
    local result = nil
    pcall(function()
        local jeepFolder = workspace:FindFirstChild("Jeepnies")
        for _, kw in ipairs(keywords) do
            for _, root in ipairs({ GetMisc(), workspace:FindFirstChild("Map"), workspace }) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                            local full = string.lower(d:GetFullName())
                            local txtMatch = false
                            if d:IsA("TextLabel") or d:IsA("TextButton") then
                                txtMatch = string.find(string.lower(tostring(d.Text or "")), kw, 1, true) ~= nil
                            elseif d:IsA("ProximityPrompt") then
                                txtMatch = string.find(string.lower(tostring(d.ObjectText or "") .. " " .. tostring(d.ActionText or "")), kw, 1, true) ~= nil
                            end
                            if string.find(full, kw, 1, true) or txtMatch then
                                local anchor = d:IsA("BasePart") and d
                                    or (d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)))
                                    or (d.Parent and d.Parent:IsA("BasePart") and d.Parent)
                                    or (d.Parent and d.Parent:IsA("Model") and (d.Parent.PrimaryPart or d.Parent:FindFirstChildWhichIsA("BasePart", true)))
                                if anchor then
                                    result = anchor.CFrame + Vector3.new(0, 4, 0)
                                    return
                                elseif d:IsA("Model") then
                                    result = d:GetPivot() * CFrame.new(0, 4, 0)
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
    return result
end

local function FindTalyerCF()
    return FindKeywordAreaCF({ "talyer", "customize", "customization", "mechanic", "repair", "workshop" })
end

local function FindLTOCF()
    return FindKeywordAreaCF({ "lto", "land transportation", "transportation office", "registration", "plate" })
end

local function FindGasStationCF()
    return FindKeywordAreaCF({ "gas", "petrol", "fuel", "station", "shell", "petron", "caltex", "seaoil", "phoenix" })
end

local function TPToMoneyNPC(mode)
    local keywords = (mode == "pabuo")
        and { "pabuo", "buo", "bundle" }
        or { "pabarya", "barya", "break", "sukli", "change" }
    local moved = false
    pcall(function()
        local jeepFolder = workspace:FindFirstChild("Jeepnies")
        for _, d in ipairs(workspace:GetDescendants()) do
            if not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                local isOwnChar = lp.Character and d:IsDescendantOf(lp.Character)
                if not isOwnChar then
                    local full = string.lower(d:GetFullName())
                    local promptText = ""
                    if d:IsA("ProximityPrompt") then
                        promptText = string.lower(tostring(d.ObjectText or "") .. " " .. tostring(d.ActionText or ""))
                    elseif d:IsA("BillboardGui") then
                        for _, lbl in ipairs(d:GetDescendants()) do
                            if lbl:IsA("TextLabel") or lbl:IsA("TextButton") then
                                promptText = promptText .. " " .. string.lower(tostring(lbl.Text or ""))
                            end
                        end
                    end

                    local matched = false
                    for _, kw in ipairs(keywords) do
                        if string.find(full, kw, 1, true) or string.find(promptText, kw, 1, true) then
                            matched = true
                            break
                        end
                    end

                    if matched then
                        local targetPart = d:IsA("BasePart") and d
                            or (d:IsA("Model") and (d:FindFirstChild("HumanoidRootPart", true) or d:FindFirstChildWhichIsA("BasePart", true)))
                            or (d.Parent and d.Parent:IsA("BasePart") and d.Parent)
                            or (d.Parent and d.Parent:IsA("Model") and (d.Parent:FindFirstChild("HumanoidRootPart", true) or d.Parent:FindFirstChildWhichIsA("BasePart", true)))
                        if targetPart then
                            TPToCFrame(targetPart.CFrame * CFrame.new(0, 0, 4) + Vector3.new(0, 2, 0))
                            if d:IsA("ProximityPrompt") and fireproximityprompt then
                                task.delay(0.2, function() pcall(fireproximityprompt, d) end)
                            elseif d:IsA("ClickDetector") and fireclickdetector then
                                task.delay(0.2, function() pcall(fireclickdetector, d) end)
                            end
                            moved = true
                            return
                        end
                    end
                end
            end
        end
    end)
    return moved
end

-- Rate-Limit Guard & Auto Take
local takeBtnRef = nil
local sukliResultRef = nil
local fareBoxRef = nil
local pabaryaStatusRef = nil
local pabuoStatusRef = nil
local gearStatusRef = nil

local lastFastAlertTime = 0
local seenFastSources = {}

local function HasFreshClickingTooFastMessage()
    if not pgui then return false end
    local foundFresh = false
    local now = os.clock()
    pcall(function()
        for _, obj in ipairs(pgui:GetDescendants()) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible then
                local lf = string.lower(obj:GetFullName())
                if string.find(lf, "scriptnipidot_ui", 1, true) then continue end

                local isToastOrPrompt = string.find(lf, "notif", 1, true)
                    or string.find(lf, "warn", 1, true)
                    or string.find(lf, "alert", 1, true)
                    or string.find(lf, "toast", 1, true)
                    or string.find(lf, "popup", 1, true)
                    or string.find(lf, "error", 1, true)
                    or string.find(lf, "message", 1, true)

                if isToastOrPrompt then
                    local normalized = string.lower((obj.Text:gsub("’", "'")))
                    if string.find(normalized, "clicking too fast", 1, true) then
                        local prev = seenFastSources[obj]
                        if not prev or (now - prev) > 2.5 then
                            seenFastSources[obj] = now
                            lastFastAlertTime = now
                            foundFresh = true
                        end
                    end
                end
            end
        end
    end)
    return foundFresh or ((now - lastFastAlertTime) > 0 and (now - lastFastAlertTime) < 0.8)
end

local function TripRateLimitGuard()
    if State.AutoTake then
        State.AutoTake = false
        if takeBtnRef then takeBtnRef.Text = "Auto Take: OFF (Rate)" end
    end
end

local function PressGuiBtn(btn)
    if not btn or not btn:IsA("GuiButton") or not btn.Visible then return end
    if getconnections then
        local conns = getconnections(btn.MouseButton1Click)
        if #conns > 0 then
            for _, c in ipairs(conns) do
                if c.Function then pcall(c.Function) end
            end
            return
        end
        local act = getconnections(btn.Activated)
        if #act > 0 then
            for _, c in ipairs(act) do
                if c.Function then pcall(c.Function) end
            end
            return
        end
    end
    if firesignal and btn.MouseButton1Click then
        pcall(firesignal, btn.MouseButton1Click)
    end
end

local function RunAutoTake()
    if not pgui then return end
    if HasFreshClickingTooFastMessage() then
        TripRateLimitGuard()
        return
    end
    pcall(function()
        for _, obj in ipairs(pgui:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local lf = string.lower(obj:GetFullName())
                if string.find(lf, "scriptnipidot_ui", 1, true) then continue end
                local txt = obj:IsA("TextButton") and string.lower(obj.Text) or ""
                local ln = string.lower(obj.Name)
                local isChange = string.find(lf, "change", 1, true) or string.find(lf, "sukli", 1, true)
                if not isChange and (
                    string.find(txt, "bayad", 1, true)
                    or string.find(txt, "take", 1, true)
                    or string.find(ln, "bayad", 1, true)
                    or string.find(ln, "takebayad", 1, true)
                ) then
                    PressGuiBtn(obj)
                end
            end
        end
    end)
end

-- Sukli Counter Fare Lookup & Auto-Detection
local function ParseNonNegNumber(raw, fallback)
    local cleaned = tostring(raw or ""):gsub(",", "")
    local m = string.match(cleaned, "(%d+%.?%d*)")
    local n = m and tonumber(m) or fallback
    if not n or n < 0 then n = fallback or 0 end
    return n
end

local function LookupFareByDestinationText(text, routeLabel, isDisc)
    local low = string.lower(tostring(text or ""))
    local routeKey = NormalizeRouteKey(routeLabel)
    local disc = (tonumber(isDisc) == 1)

    local rows = FareTable[routeKey]
    if rows then
        for _, row in ipairs(rows) do
            for _, kw in ipairs(row.keys) do
                if string.find(low, kw, 1, true) then
                    return disc and row.disc or row.reg, kw
                end
            end
        end
    end

    for _, tbl in pairs(FareTable) do
        for _, row in ipairs(tbl) do
            for _, kw in ipairs(row.keys) do
                if string.find(low, kw, 1, true) then
                    return disc and row.disc or row.reg, kw
                end
            end
        end
    end

    if string.find(low, "wawa", 1, true) then
        return disc and 14 or 16, "wawa"
    end
    return disc and 12 or 14, ""
end

local function AutoDetectUnitFare()
    local disc = (tonumber(State.Disc) == 1) and 1 or 0
    local foundFare, foundPlace = nil, ""
    if pgui then
        pcall(function()
            for _, obj in ipairs(pgui:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible then
                    local lf = string.lower(obj:GetFullName())
                    if string.find(lf, "scriptnipidot_ui", 1, true) then continue end
                    local txt = tostring(obj.Text or "")
                    if #txt > 0 and #txt < 120 then
                        local f, place = LookupFareByDestinationText(txt, State.RouteName, disc)
                        if place ~= "" then
                            foundFare = f
                            foundPlace = place
                            break
                        end
                    end
                end
            end
        end)
    end
    if foundFare then
        State.DetectedDest = foundPlace
        return foundFare
    end
    State.DetectedDest = ""
    return (disc == 1) and 12 or 14
end

local function ComputeSukli()
    local bayad = math.max(0, tonumber(State.Bayad) or 0)
    local ilan = math.max(1, math.floor(tonumber(State.Ilan) or 1))
    local unitFare = State.ManualFare or AutoDetectUnitFare()
    if fareBoxRef and not fareBoxRef:IsFocused() and State.ManualFare == nil then
        fareBoxRef.PlaceholderText = "Auto (" .. tostring(unitFare) .. ")"
    end
    local totalFare = unitFare * ilan
    local sukli = bayad - totalFare
    return sukli, totalFare, unitFare
end

local function RefreshSukliText()
    if not sukliResultRef then return end
    local sukli, totalFare, unitFare = ComputeSukli()
    local destTag = (State.DetectedDest ~= "" and State.ManualFare == nil) and (" [" .. State.DetectedDest .. "]") or ""
    if sukli < 0 then
        sukliResultRef.Text = string.format("Kulang: %d (Fare %d%s)", math.floor(math.abs(sukli) + 0.5), math.floor(totalFare + 0.5), destTag)
    else
        sukliResultRef.Text = string.format("Sukli: %d (Fare %d%s)", math.floor(sukli + 0.5), math.floor(unitFare + 0.5), destTag)
    end
end

local function ExecutePabaryaConfirm(amount)
    local amt = math.max(0, math.floor(tonumber(amount) or 0))
    if amt <= 0 then
        if pabaryaStatusRef then pabaryaStatusRef.Text = "enter amount first" end
        return
    end
    TPToMoneyNPC("pabarya")
    task.wait(0.25)
    if HasFreshClickingTooFastMessage() then
        if pabaryaStatusRef then pabaryaStatusRef.Text = "rate limited - wait" end
        return
    end
    local clicked = 0
    if pgui then
        pcall(function()
            for _, obj in ipairs(pgui:GetDescendants()) do
                if obj:IsA("GuiButton") and obj.Visible then
                    local lf = string.lower(obj:GetFullName())
                    if string.find(lf, "scriptnipidot_ui", 1, true) then continue end
                    local txt = obj:IsA("TextButton") and string.lower(obj.Text) or ""
                    local ln = string.lower(obj.Name)
                    if string.find(txt, "pabarya", 1, true)
                        or string.find(txt, "barya", 1, true)
                        or string.find(txt, "break", 1, true)
                        or string.find(ln, "pabarya", 1, true)
                        or string.find(ln, "barya", 1, true)
                    then
                        PressGuiBtn(obj)
                        clicked += 1
                    end
                end
            end
        end)
    end
    if pabaryaStatusRef then
        pabaryaStatusRef.Text = string.format("pabarya %d (%d triggered)", amt, clicked)
    end
end

local function ExecutePabuoConfirm(amount)
    local amt = math.max(0, math.floor(tonumber(amount) or 0))
    if amt <= 0 then
        if pabuoStatusRef then pabuoStatusRef.Text = "enter amount first" end
        return
    end
    TPToMoneyNPC("pabuo")
    task.wait(0.25)
    if HasFreshClickingTooFastMessage() then
        if pabuoStatusRef then pabuoStatusRef.Text = "rate limited - wait" end
        return
    end
    local clicked = 0
    if pgui then
        pcall(function()
            for _, obj in ipairs(pgui:GetDescendants()) do
                if obj:IsA("GuiButton") and obj.Visible then
                    local lf = string.lower(obj:GetFullName())
                    if string.find(lf, "scriptnipidot_ui", 1, true) then continue end
                    local txt = obj:IsA("TextButton") and string.lower(obj.Text) or ""
                    local ln = string.lower(obj.Name)
                    if string.find(txt, "pabuo", 1, true)
                        or string.find(txt, "buo", 1, true)
                        or string.find(txt, "bundle", 1, true)
                        or string.find(ln, "pabuo", 1, true)
                        or string.find(ln, "buo", 1, true)
                    then
                        PressGuiBtn(obj)
                        clicked += 1
                    end
                end
            end
        end)
    end
    if pabuoStatusRef then
        pabuoStatusRef.Text = string.format("pabuo %d (%d triggered)", amt, clicked)
    end
end

-- Crosshair, Wide Unmagnified Sniper Scope, Center Lock & Harmless Unique Actions
local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "PidotWeaponOverlay_UI"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlayGui.Parent = guiParent

local scopeContainer = Instance.new("Frame")
scopeContainer.Size = UDim2.new(1, 0, 1, 0)
scopeContainer.BackgroundTransparency = 1
scopeContainer.Visible = false
scopeContainer.ZIndex = 10
scopeContainer.Parent = overlayGui

local SCOPE_RADIUS = 270
local SCOPE_DIAMETER = SCOPE_RADIUS * 2

local function MakeFullBlackMask(size, pos)
    local f = Instance.new("Frame")
    f.Size = size
    f.Position = pos
    f.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    f.BackgroundTransparency = 0
    f.BorderSizePixel = 0
    f.ZIndex = 10
    f.Parent = scopeContainer
    return f
end

MakeFullBlackMask(UDim2.new(1, 0, 0.5, -SCOPE_RADIUS), UDim2.new(0, 0, 0, 0))
MakeFullBlackMask(UDim2.new(1, 0, 0.5, -SCOPE_RADIUS), UDim2.new(0, 0, 0.5, SCOPE_RADIUS))
MakeFullBlackMask(UDim2.new(0.5, -SCOPE_RADIUS, 0, SCOPE_DIAMETER), UDim2.new(0, 0, 0.5, -SCOPE_RADIUS))
MakeFullBlackMask(UDim2.new(0.5, -SCOPE_RADIUS, 0, SCOPE_DIAMETER), UDim2.new(0.5, SCOPE_RADIUS, 0.5, -SCOPE_RADIUS))

local scopeRing = Instance.new("Frame")
scopeRing.Size = UDim2.new(0, SCOPE_DIAMETER, 0, SCOPE_DIAMETER)
scopeRing.AnchorPoint = Vector2.new(0.5, 0.5)
scopeRing.Position = UDim2.new(0.5, 0, 0.5, 0)
scopeRing.BackgroundTransparency = 1
scopeRing.BorderSizePixel = 0
scopeRing.ZIndex = 11
scopeRing.Parent = scopeContainer
Instance.new("UICorner", scopeRing).CornerRadius = UDim.new(1, 0)

local ringStroke = Instance.new("UIStroke")
ringStroke.Color = Color3.fromRGB(10, 10, 12)
ringStroke.Thickness = 14
ringStroke.Parent = scopeRing

local mainH = Instance.new("Frame")
mainH.Size = UDim2.new(1, 0, 0, 2)
mainH.Position = UDim2.new(0, 0, 0.5, -1)
mainH.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
mainH.BorderSizePixel = 0
mainH.ZIndex = 12
mainH.Parent = scopeRing

local mainV = Instance.new("Frame")
mainV.Size = UDim2.new(0, 2, 1, 0)
mainV.Position = UDim2.new(0.5, -1, 0, 0)
mainV.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
mainV.BorderSizePixel = 0
mainV.ZIndex = 12
mainV.Parent = scopeRing

local leftPost = Instance.new("Frame")
leftPost.Size = UDim2.new(0, 125, 0, 5)
leftPost.Position = UDim2.new(0, 10, 0.5, -2.5)
leftPost.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
leftPost.BorderSizePixel = 0
leftPost.ZIndex = 12
leftPost.Parent = scopeRing

local rightPost = Instance.new("Frame")
rightPost.Size = UDim2.new(0, 125, 0, 5)
rightPost.Position = UDim2.new(1, -135, 0.5, -2.5)
rightPost.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
rightPost.BorderSizePixel = 0
rightPost.ZIndex = 12
rightPost.Parent = scopeRing

local topPost = Instance.new("Frame")
topPost.Size = UDim2.new(0, 5, 0, 115)
topPost.Position = UDim2.new(0.5, -2.5, 0, 10)
topPost.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
topPost.BorderSizePixel = 0
topPost.ZIndex = 12
topPost.Parent = scopeRing

local botPost = Instance.new("Frame")
botPost.Size = UDim2.new(0, 5, 0, 115)
botPost.Position = UDim2.new(0.5, -2.5, 1, -125)
botPost.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
botPost.BorderSizePixel = 0
botPost.ZIndex = 12
botPost.Parent = scopeRing

local xhairCenter = Instance.new("Frame")
xhairCenter.Size = UDim2.new(0, 18, 0, 18)
xhairCenter.AnchorPoint = Vector2.new(0.5, 0.5)
xhairCenter.Position = UDim2.new(0.5, 0, 0.5, 0)
xhairCenter.BackgroundTransparency = 1
xhairCenter.Visible = false
xhairCenter.ZIndex = 14
xhairCenter.Parent = overlayGui

local hBar = Instance.new("Frame")
hBar.Size = UDim2.new(1, 0, 0, 2)
hBar.Position = UDim2.new(0, 0, 0.5, -1)
hBar.BackgroundColor3 = Color3.fromRGB(252, 209, 22)
hBar.BorderSizePixel = 0
hBar.ZIndex = 14
hBar.Parent = xhairCenter

local vBar = Instance.new("Frame")
vBar.Size = UDim2.new(0, 2, 1, 0)
vBar.Position = UDim2.new(0.5, -1, 0, 0)
vBar.BackgroundColor3 = Color3.fromRGB(252, 209, 22)
vBar.BorderSizePixel = 0
vBar.ZIndex = 14
vBar.Parent = xhairCenter

local scoped = false
local activeTool = nil
local activeIsSniper = false
local centerLockWanted = false
local normalFOV = 70

local function SetToolViewHidden(tool, hidden)
    if not tool then return end
    pcall(function()
        for _, d in ipairs(tool:GetDescendants()) do
            if d:IsA("BasePart") then
                d.LocalTransparencyModifier = hidden and 1 or 0
            end
        end
    end)
end

local function SetCenterLock(enabled)
    centerLockWanted = enabled
    pcall(function()
        if enabled then
            UserInputService.MouseIconEnabled = false
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        else
            UserInputService.MouseIconEnabled = true
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
    end)
end

local function SetScopeState(on)
    scoped = on and activeIsSniper
    scopeContainer.Visible = scoped
    xhairCenter.Visible = activeTool ~= nil and (not scoped)
    if activeTool and activeIsSniper then
        SetToolViewHidden(activeTool, scoped)
    end
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = normalFOV
        end
    end)
end

local function SetEquippedState(isEquipped, isSniper, tool)
    if activeTool and (not isEquipped or activeTool ~= tool) then
        SetToolViewHidden(activeTool, false)
    end
    activeTool = isEquipped and tool or nil
    activeIsSniper = isEquipped and isSniper
    if not isEquipped then
        SetScopeState(false)
        xhairCenter.Visible = false
    else
        xhairCenter.Visible = not scoped
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.U then
        SetCenterLock(false)
        if gearStatusRef then gearStatusRef.Text = "Lock released [U]" end
        return
    end
    if input.KeyCode == Enum.KeyCode.V then
        SetCenterLock(not centerLockWanted)
        if gearStatusRef then
            gearStatusRef.Text = "Center Lock [V]: " .. (centerLockWanted and "ON" or "OFF")
        end
        return
    end
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and activeIsSniper then
        SetScopeState(not scoped)
    end
end)

-- Harmless unique gun projectiles (zero damage)
local function FireHarmlessGunProjectile(tool, style)
    pcall(function()
        local cam = workspace.CurrentCamera
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not cam or not root then return end

        local handle = tool:FindFirstChild("Handle", true) or tool:FindFirstChildWhichIsA("BasePart", true)
        local origin = handle and handle.Position or (root.Position + Vector3.new(0, 1.5, 0))
        local dir = cam.CFrame.LookVector.Unit

        local proj = Instance.new("Part")
        proj.Name = "PidotHarmlessAmmo_" .. tostring(style)
        proj.Anchored = true
        proj.CanCollide = false

        local speed = 9
        local steps = 24

        if style == "laser_red" then
            proj.Size = Vector3.new(0.24, 0.24, 4.2)
            proj.Material = Enum.Material.Neon
            proj.Color = Color3.fromRGB(235, 18, 38)
            speed = 15
            steps = 30
        elseif style == "luger" then
            proj.Size = Vector3.new(0.22, 0.22, 0.85)
            proj.Material = Enum.Material.Metal
            proj.Color = Color3.fromRGB(218, 178, 72)
            speed = 10
            steps = 22
        elseif style == "marshmallow" then
            proj.Shape = Enum.PartType.Ball
            proj.Size = Vector3.new(0.75, 0.75, 0.75)
            proj.Material = Enum.Material.SmoothPlastic
            proj.Color = Color3.fromRGB(255, 248, 252)
            speed = 6
            steps = 24
        elseif style == "pizza" then
            proj.Shape = Enum.PartType.Cylinder
            proj.Size = Vector3.new(0.2, 1.3, 1.3)
            proj.Material = Enum.Material.SmoothPlastic
            proj.Color = Color3.fromRGB(245, 185, 55)
            speed = 7
            steps = 24
        elseif style == "sniper" then
            proj.Size = Vector3.new(0.16, 0.16, 3.0)
            proj.Material = Enum.Material.Neon
            proj.Color = Color3.fromRGB(252, 209, 22)
            speed = 18
            steps = 36
        else
            proj.Size = Vector3.new(0.2, 0.2, 1.3)
            proj.Material = Enum.Material.Neon
            proj.Color = Color3.fromRGB(255, 200, 50)
            speed = 11
            steps = 25
        end

        local startPos = origin + dir * 2.2
        proj.CFrame = CFrame.lookAt(startPos, startPos + dir)
        proj.Parent = workspace

        task.spawn(function()
            for i = 1, steps do
                if not proj.Parent then break end
                local nextPos = proj.Position + (dir * speed)
                if style == "pizza" then
                    proj.CFrame = CFrame.lookAt(nextPos, nextPos + dir) * CFrame.Angles(0, 0, math.rad(i * 28))
                else
                    proj.CFrame = CFrame.lookAt(nextPos, nextPos + dir)
                end
                task.wait(0.015)
            end
            if proj.Parent then proj:Destroy() end
        end)
    end)
end

-- Harmless unique melee swings (zero damage)
local meleeCooldown = false
local function PerformHarmlessMeleeSwing(tool, swingType)
    if meleeCooldown then return end
    meleeCooldown = true

    pcall(function()
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local handle = tool:FindFirstChild("Handle", true) or tool:FindFirstChildWhichIsA("BasePart", true)
        local origGrip = tool.Grip
        local forward = root.CFrame.LookVector.Unit

        local arcSize = Vector3.new(1.6, 0.14, 1.8)
        local arcColor = Color3.fromRGB(235, 242, 250)
        local arcRot = CFrame.Angles(0, 0, math.rad(20))

        if swingType == "thrust" then
            tool.Grip = origGrip * CFrame.new(0, 0.12, -0.8) * CFrame.Angles(math.rad(-75), 0, 0)
            arcSize = Vector3.new(0.22, 0.22, 1.7)
            arcColor = Color3.fromRGB(220, 232, 245)
            arcRot = CFrame.Angles(0, 0, 0)
        elseif swingType == "cleave" then
            tool.Grip = origGrip * CFrame.new(0, 0.35, -0.5) * CFrame.Angles(math.rad(65), math.rad(25), 0)
            arcSize = Vector3.new(0.25, 2.1, 1.6)
            arcColor = Color3.fromRGB(252, 209, 22)
            arcRot = CFrame.Angles(0, math.rad(20), 0)
        elseif swingType == "heavy_arc" then
            tool.Grip = origGrip * CFrame.new(0.25, 0.2, -0.6) * CFrame.Angles(math.rad(-20), math.rad(-65), math.rad(20))
            arcSize = Vector3.new(2.4, 0.18, 2.1)
            arcColor = Color3.fromRGB(210, 224, 242)
            arcRot = CFrame.Angles(0, math.rad(-15), math.rad(-12))
        else
            tool.Grip = origGrip * CFrame.new(0.2, 0.22, -0.55) * CFrame.Angles(math.rad(-35), math.rad(55), math.rad(-25))
            arcSize = Vector3.new(1.7, 0.12, 1.2)
            arcColor = Color3.fromRGB(238, 244, 252)
            arcRot = CFrame.Angles(0, math.rad(15), math.rad(15))
        end

        local arc = Instance.new("Part")
        arc.Name = "PidotMeleeTrail_" .. tostring(swingType)
        arc.Size = arcSize
        arc.Material = Enum.Material.Neon
        arc.Color = arcColor
        arc.Transparency = 0.55
        arc.Anchored = true
        arc.CanCollide = false

        local pos = (handle and handle.Position or (root.Position + Vector3.new(0, 0.8, 0))) + (forward * 2.1)
        arc.CFrame = CFrame.lookAt(pos, pos + forward) * arcRot
        arc.Parent = workspace

        task.delay(0.16, function()
            pcall(function()
                if tool and tool.Parent then
                    tool.Grip = origGrip
                end
                if arc and arc.Parent then
                    arc:Destroy()
                end
            end)
        end)
    end)

    task.delay(0.32, function()
        meleeCooldown = false
    end)
end

local function WireGearTool(entry, tool)
    tool.Equipped:Connect(function()
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam and not scoped then
                normalFOV = cam.FieldOfView
            end
        end)
        SetEquippedState(true, entry.Kind == "sniper", tool)
    end)

    tool.Unequipped:Connect(function()
        SetEquippedState(false, false, tool)
    end)

    tool.Activated:Connect(function()
        if entry.Kind == "melee" then
            PerformHarmlessMeleeSwing(tool, entry.Swing)
        else
            FireHarmlessGunProjectile(tool, entry.Style)
        end
    end)
end

local function SpawnSelectedGear()
    local entry = State.SelectedGear
    if not entry then return end

    local backpack = lp:FindFirstChildOfClass("Backpack")
    if not backpack then
        if gearStatusRef then gearStatusRef.Text = "Backpack missing" end
        return
    end

    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(entry.Id))
    end)
    if not ok or not objs or #objs == 0 then
        if gearStatusRef then gearStatusRef.Text = entry.Name .. " failed/blocked" end
        return
    end

    local added = 0
    pcall(function()
        for _, obj in ipairs(objs) do
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("Script") or d:IsA("LocalScript") then
                    d:Destroy()
                elseif d:IsA("BasePart") then
                    d.Anchored = false
                    d.CanCollide = false
                end
            end
            if obj:IsA("Tool") then
                obj.Name = entry.Name
                WireGearTool(entry, obj)
                obj.Parent = backpack
                added += 1
            elseif obj:IsA("Model") or obj:IsA("BasePart") then
                local tool = Instance.new("Tool")
                tool.Name = entry.Name
                tool.RequiresHandle = false
                obj.Parent = tool
                WireGearTool(entry, tool)
                tool.Parent = backpack
                added += 1
            end
        end
    end)

    if gearStatusRef then
        gearStatusRef.Text = added > 0 and ("Loaded " .. entry.Name) or (entry.Name .. " empty")
    end
end

-- NoClip, Character Fly & Jeep Fly
local savedCanCollide = {}
local function ApplyNoClip(enabled)
    pcall(function()
        local char = lp.Character
        if not char then return end
        if enabled then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then
                    if savedCanCollide[d] == nil then
                        savedCanCollide[d] = d.CanCollide
                    end
                    d.CanCollide = false
                end
            end
        else
            for part, orig in pairs(savedCanCollide) do
                if part and part.Parent then
                    part.CanCollide = orig
                end
            end
            table.clear(savedCanCollide)
        end
    end)
end

local flyBv, flyBg = nil, nil
local function StopFly()
    pcall(function()
        if flyBv then flyBv:Destroy() flyBv = nil end
        if flyBg then flyBg:Destroy() flyBg = nil end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end)
end

local function StepFly()
    if not State.FlyOn then
        StopFly()
        return
    end
    pcall(function()
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not root or not hum or not cam then return end

        if hum.SeatPart then
            StopFly()
            return
        end

        hum.PlatformStand = true
        if not flyBv or not flyBv.Parent then
            flyBv = Instance.new("BodyVelocity")
            flyBv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBv.Velocity = Vector3.zero
            flyBv.Parent = root
        end
        if not flyBg or not flyBg.Parent then
            flyBg = Instance.new("BodyGyro")
            flyBg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyBg.P = 3000
            flyBg.Parent = root
        end

        local moveDir = hum.MoveDirection
        local vert = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert += 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vert -= 1 end

        local vel = Vector3.zero
        if moveDir.Magnitude > 0.05 then
            vel += (cam.CFrame.LookVector * moveDir.Z + cam.CFrame.RightVector * moveDir.X).Unit * State.FlySpeed
            if vert == 0 then
                vel = Vector3.new(vel.X, cam.CFrame.LookVector.Y * moveDir.Magnitude * State.FlySpeed * 0.45, vel.Z)
            end
        end
        if vert ~= 0 then
            vel = Vector3.new(vel.X, vert * State.FlySpeed * 0.75, vel.Z)
        end

        flyBv.Velocity = vel
        flyBg.CFrame = cam.CFrame
    end)
end

local jeepFlyBv, jeepFlyBg = nil, nil
local function StopJeepFly()
    pcall(function()
        if jeepFlyBv then jeepFlyBv:Destroy() jeepFlyBv = nil end
        if jeepFlyBg then jeepFlyBg:Destroy() jeepFlyBg = nil end
    end)
end

local function StepJeepFly()
    if not State.JeepFlyOn then
        StopJeepFly()
        return
    end
    pcall(function()
        local jeep, driveSeat = GetMyJeep()
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not jeep or not hum or not cam then
            StopJeepFly()
            return
        end

        local anchor = (driveSeat and driveSeat:IsA("BasePart") and driveSeat)
            or jeep.PrimaryPart
            or jeep:FindFirstChildWhichIsA("BasePart", true)
        if not anchor then return end

        if not jeepFlyBv or not jeepFlyBv.Parent then
            jeepFlyBv = Instance.new("BodyVelocity")
            jeepFlyBv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            jeepFlyBv.Velocity = Vector3.zero
            jeepFlyBv.Parent = anchor
        end
        if not jeepFlyBg or not jeepFlyBg.Parent then
            jeepFlyBg = Instance.new("BodyGyro")
            jeepFlyBg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
            jeepFlyBg.P = 4000
            jeepFlyBg.Parent = anchor
        end

        local moveDir = hum.MoveDirection
        local vert = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert += 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vert -= 1 end

        local vel = Vector3.zero
        if moveDir.Magnitude > 0.05 then
            vel += (cam.CFrame.LookVector * moveDir.Z + cam.CFrame.RightVector * moveDir.X).Unit * State.JeepFlySpeed
            if vert == 0 then
                vel = Vector3.new(vel.X, cam.CFrame.LookVector.Y * moveDir.Magnitude * State.JeepFlySpeed * 0.4, vel.Z)
            end
        end
        if vert ~= 0 then
            vel = Vector3.new(vel.X, vert * State.JeepFlySpeed * 0.75, vel.Z)
        end

        jeepFlyBv.Velocity = vel
        local lookFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if lookFlat.Magnitude > 0.01 then
            jeepFlyBg.CFrame = CFrame.lookAt(anchor.Position, anchor.Position + lookFlat.Unit)
        else
            jeepFlyBg.CFrame = anchor.CFrame
        end
    end)
end

local savedXRay = {}
local function ApplyXRay(enabled)
    pcall(function()
        if enabled then
            local jeepFolder = workspace:FindFirstChild("Jeepnies")
            local char = lp.Character
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and not d:IsDescendantOf(char) and not (jeepFolder and d:IsDescendantOf(jeepFolder)) then
                    if d.Transparency < 0.75 then
                        if savedXRay[d] == nil then
                            savedXRay[d] = d.Transparency
                        end
                        d.Transparency = math.max(d.Transparency, 0.72)
                    end
                end
            end
        else
            for part, orig in pairs(savedXRay) do
                if part and part.Parent then
                    part.Transparency = orig
                end
            end
            table.clear(savedXRay)
        end
    end)
end

-- Palette & Styling matching ph.jpg (Philippine Flag & Gold Trim)
local Theme = {
    BgMain = Color3.fromRGB(16, 25, 48),
    BgHeader = Color3.fromRGB(0, 56, 168),
    BgCrimson = Color3.fromRGB(190, 22, 34),
    BgPopup = Color3.fromRGB(18, 27, 50),
    BtnOff = Color3.fromRGB(22, 24, 46),
    BtnOn = Color3.fromRGB(168, 20, 30),
    TabActive = Color3.fromRGB(178, 22, 32),
    TabInactive = Color3.fromRGB(14, 48, 128),
    SunGold = Color3.fromRGB(238, 198, 48),
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(215, 224, 242)
}

local function StyleCorner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = inst
end

local function StyleStroke(inst, color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.SunGold
    s.Thickness = thick or 1.3
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
end

local function AddJeepneyTrim(parentFrame, yPos, height)
    local strip = Instance.new("Frame")
    strip.Size = UDim2.new(1, -10, 0, height or 4)
    strip.Position = UDim2.new(0, 5, 0, yPos)
    strip.BackgroundTransparency = 1
    strip.BorderSizePixel = 0
    strip.ZIndex = 3
    strip.Parent = parentFrame

    local segColors = {
        Color3.fromRGB(0, 56, 168),
        Color3.fromRGB(252, 209, 22),
        Color3.fromRGB(206, 17, 38),
        Color3.fromRGB(248, 250, 252),
        Color3.fromRGB(252, 209, 22),
        Color3.fromRGB(206, 17, 38),
        Color3.fromRGB(0, 56, 168)
    }
    local count = #segColors
    for idx, col in ipairs(segColors) do
        local seg = Instance.new("Frame")
        seg.Size = UDim2.new(1 / count, 0, 1, 0)
        seg.Position = UDim2.new((idx - 1) / count, 0, 0, 0)
        seg.BackgroundColor3 = col
        seg.BorderSizePixel = 0
        seg.ZIndex = 3
        seg.Parent = strip
    end
    return strip
end

local function BuildPHFlagArt(container)
    local artHolder = Instance.new("Frame")
    artHolder.Name = "PHFlagArt"
    artHolder.Size = UDim2.new(1, 0, 1, 0)
    artHolder.BackgroundTransparency = 1
    artHolder.BorderSizePixel = 0
    artHolder.ClipsDescendants = true
    artHolder.ZIndex = 1
    artHolder.Parent = container
    StyleCorner(artHolder, 10)

    if CustomFlagAssetId and CustomFlagAssetId > 0 then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.Image = "rbxassetid://" .. tostring(CustomFlagAssetId)
        img.ScaleType = Enum.ScaleType.Stretch
        img.ZIndex = 1
        img.Parent = artHolder
        StyleCorner(img, 10)
        return
    end

    local blueField = Instance.new("Frame")
    blueField.Size = UDim2.new(1, 0, 0.52, 0)
    blueField.Position = UDim2.new(0, 0, 0, 0)
    blueField.BackgroundColor3 = Color3.fromRGB(0, 62, 168)
    blueField.BorderSizePixel = 0
    blueField.ZIndex = 1
    blueField.Parent = artHolder

    local redField = Instance.new("Frame")
    redField.Size = UDim2.new(1, 0, 0.48, 0)
    redField.Position = UDim2.new(0, 0, 0.52, 0)
    redField.BackgroundColor3 = Color3.fromRGB(196, 22, 34)
    redField.BorderSizePixel = 0
    redField.ZIndex = 1
    redField.Parent = artHolder

    local sunGlow = Instance.new("Frame")
    sunGlow.Size = UDim2.new(0, 74, 0, 74)
    sunGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    sunGlow.Position = UDim2.new(0.53, 0, 0.04, 0)
    sunGlow.BackgroundColor3 = Color3.fromRGB(246, 206, 56)
    sunGlow.BackgroundTransparency = 0.25
    sunGlow.BorderSizePixel = 0
    sunGlow.ZIndex = 2
    sunGlow.Parent = artHolder
    StyleCorner(sunGlow, 999)

    for r = 0, 315, 45 do
        local ray = Instance.new("Frame")
        ray.Size = UDim2.new(0, 4, 0, 42)
        ray.AnchorPoint = Vector2.new(0.5, 0.5)
        ray.Position = UDim2.new(0.53, 0, 0.04, 0)
        ray.Rotation = r
        ray.BackgroundColor3 = Color3.fromRGB(246, 206, 56)
        ray.BackgroundTransparency = 0.35
        ray.BorderSizePixel = 0
        ray.ZIndex = 2
        ray.Parent = artHolder
    end

    local steps = 28
    for i = 1, steps do
        local t = (i - 1) / (steps - 1)
        local distFromMid = math.abs(t - 0.5) * 2
        local widthScale = math.clamp(0.52 - (distFromMid * 0.48), 0.04, 0.52)
        local seg = Instance.new("Frame")
        seg.Size = UDim2.new(widthScale, 0, (1 / steps) + 0.015, 0)
        seg.Position = UDim2.new(0, 0, t, 0)
        seg.BackgroundColor3 = Color3.fromRGB(244, 246, 248)
        seg.BorderSizePixel = 0
        seg.ZIndex = 2
        seg.Parent = artHolder
    end

    local stars = {
        { x = 0.08, y = 0.05 },
        { x = 0.08, y = 0.94 },
        { x = 0.88, y = 0.94 }
    }
    for _, st in ipairs(stars) do
        local star = Instance.new("TextLabel")
        star.Size = UDim2.new(0, 26, 0, 26)
        star.AnchorPoint = Vector2.new(0.5, 0.5)
        star.Position = UDim2.new(st.x, 0, st.y, 0)
        star.BackgroundTransparency = 1
        star.TextColor3 = Color3.fromRGB(218, 174, 34)
        star.TextStrokeColor3 = Color3.fromRGB(90, 68, 10)
        star.TextStrokeTransparency = 0.4
        star.Font = Enum.Font.GothamBold
        star.TextSize = 22
        star.Text = "★"
        star.ZIndex = 3
        star.Parent = artHolder
    end
end

local sg = Instance.new("ScreenGui")
sg.Name = "ScriptNiPidot_UI"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = guiParent

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 272, 0, 412)
panel.Position = UDim2.new(0.03, 0, 0.05, 0)
panel.BackgroundColor3 = Theme.BgMain
panel.BorderSizePixel = 0
panel.ZIndex = 2
panel.Parent = sg
StyleCorner(panel, 10)
StyleStroke(panel, Theme.SunGold, 2)

BuildPHFlagArt(panel)

local titleBar = Instance.new("TextLabel")
titleBar.Size = UDim2.new(1, -46, 0, 32)
titleBar.Position = UDim2.new(0, 6, 0, 4)
titleBar.BackgroundTransparency = 1
titleBar.TextColor3 = Theme.SunGold
titleBar.TextStrokeColor3 = Color3.fromRGB(15, 22, 42)
titleBar.TextStrokeTransparency = 0.25
titleBar.Font = Enum.Font.GothamBold
titleBar.TextSize = 14
titleBar.Text = "Script ni Pidot [Del]"
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Active = true
titleBar.ZIndex = 4
titleBar.Parent = panel

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 34, 0, 26)
minBtn.Position = UDim2.new(1, -40, 0, 7)
minBtn.BackgroundColor3 = Theme.TabActive
minBtn.TextColor3 = Theme.TextWhite
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 15
minBtn.Text = "-"
minBtn.ZIndex = 5
minBtn.Parent = panel
StyleCorner(minBtn, 8)
StyleStroke(minBtn, Theme.SunGold, 1.3)

AddJeepneyTrim(panel, 37, 4)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 146, 0, 34)
openBtn.Position = UDim2.new(0.03, 0, 0.05, 0)
openBtn.BackgroundColor3 = Theme.BgHeader
openBtn.TextColor3 = Theme.SunGold
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 12
openBtn.Text = "Script ni Pidot [Del]"
openBtn.Visible = false
openBtn.ZIndex = 6
openBtn.Parent = sg
StyleCorner(openBtn, 10)
StyleStroke(openBtn, Theme.SunGold, 1.5)

local popup = Instance.new("ScrollingFrame")
popup.Size = UDim2.new(0, 222, 0, 230)
popup.Position = UDim2.new(1, 8, 0, 0)
popup.BackgroundColor3 = Theme.BgPopup
popup.BackgroundTransparency = 0.08
popup.BorderSizePixel = 0
popup.ScrollBarThickness = 5
popup.ScrollBarImageColor3 = Theme.SunGold
popup.Visible = false
popup.ZIndex = 7
popup.Parent = panel
StyleCorner(popup, 10)
StyleStroke(popup, Theme.SunGold, 1.4)

local popLayout = Instance.new("UIListLayout")
popLayout.Padding = UDim.new(0, 4)
popLayout.Parent = popup

-- Spawnable Sub-Panels (Sukli Counter, Pabarya, Pabuo)
local subContainer = Instance.new("Frame")
subContainer.Size = UDim2.new(0, 228, 0, 204)
subContainer.Position = UDim2.new(1, 8, 0, 0)
subContainer.BackgroundColor3 = Theme.BgPopup
subContainer.BackgroundTransparency = 0.08
subContainer.BorderSizePixel = 0
subContainer.Visible = false
subContainer.ZIndex = 7
subContainer.Parent = panel
StyleCorner(subContainer, 10)
StyleStroke(subContainer, Theme.SunGold, 1.5)

local subTitle = Instance.new("TextLabel")
subTitle.Size = UDim2.new(1, -32, 0, 28)
subTitle.BackgroundColor3 = Theme.BgHeader
subTitle.TextColor3 = Theme.SunGold
subTitle.Font = Enum.Font.GothamBold
subTitle.TextSize = 12
subTitle.Text = "Sub-Panel"
subTitle.ZIndex = 8
subTitle.Parent = subContainer
StyleCorner(subTitle, 10)

AddJeepneyTrim(subContainer, 28, 3)

local subCloseBtn = Instance.new("TextButton")
subCloseBtn.Size = UDim2.new(0, 26, 0, 24)
subCloseBtn.Position = UDim2.new(1, -28, 0, 2)
subCloseBtn.BackgroundColor3 = Theme.TabActive
subCloseBtn.TextColor3 = Theme.TextWhite
subCloseBtn.Font = Enum.Font.GothamBold
subCloseBtn.TextSize = 12
subCloseBtn.Text = "x"
subCloseBtn.ZIndex = 9
subCloseBtn.Parent = subContainer
StyleCorner(subCloseBtn, 8)
StyleStroke(subCloseBtn, Theme.SunGold, 1)

local sukliSub = Instance.new("Frame")
sukliSub.Size = UDim2.new(1, 0, 1, -34)
sukliSub.Position = UDim2.new(0, 0, 0, 34)
sukliSub.BackgroundTransparency = 1
sukliSub.Visible = false
sukliSub.ZIndex = 8
sukliSub.Parent = subContainer

local pabaryaSub = Instance.new("Frame")
pabaryaSub.Size = UDim2.new(1, 0, 1, -34)
pabaryaSub.Position = UDim2.new(0, 0, 0, 34)
pabaryaSub.BackgroundTransparency = 1
pabaryaSub.Visible = false
pabaryaSub.ZIndex = 8
pabaryaSub.Parent = subContainer

local pabuoSub = Instance.new("Frame")
pabuoSub.Size = UDim2.new(1, 0, 1, -34)
pabuoSub.Position = UDim2.new(0, 0, 0, 34)
pabuoSub.BackgroundTransparency = 1
pabuoSub.Visible = false
pabuoSub.ZIndex = 8
pabuoSub.Parent = subContainer

local function OpenSubPanel(modeName)
    popup.Visible = false
    sukliSub.Visible = (modeName == "sukli")
    pabaryaSub.Visible = (modeName == "pabarya")
    pabuoSub.Visible = (modeName == "pabuo")
    if modeName == "sukli" then
        subTitle.Text = "Sukli Counter"
        subContainer.Size = UDim2.new(0, 228, 0, 204)
        RefreshSukliText()
    elseif modeName == "pabarya" then
        subTitle.Text = "Pabarya"
        subContainer.Size = UDim2.new(0, 220, 0, 134)
    elseif modeName == "pabuo" then
        subTitle.Text = "Pabuo"
        subContainer.Size = UDim2.new(0, 220, 0, 134)
    end
    subContainer.Visible = true
end

subCloseBtn.MouseButton1Click:Connect(function()
    subContainer.Visible = false
end)

local guiHiddenByKey = false
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Delete then
        guiHiddenByKey = not guiHiddenByKey
        popup.Visible = false
        subContainer.Visible = false
        if guiHiddenByKey then
            panel.Visible = false
            openBtn.Visible = false
        else
            panel.Visible = true
            openBtn.Visible = false
        end
    end
end)

local function MakeDraggable(dragHandle, targetFrame)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    local function update(input)
        local delta = input.Position - dragStart
        targetFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            update(input)
        end
    end)
end

MakeDraggable(titleBar, panel)
MakeDraggable(openBtn, openBtn)

minBtn.MouseButton1Click:Connect(function()
    guiHiddenByKey = false
    panel.Visible = false
    popup.Visible = false
    subContainer.Visible = false
    openBtn.Visible = true
end)

openBtn.MouseButton1Click:Connect(function()
    guiHiddenByKey = false
    panel.Visible = true
    openBtn.Visible = false
end)

-- 4 Scrollable Tab Containers below tab bar
local tabBtns = {}
local panels = {}
for i = 1, 4 do
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, -8, 1, -80)
    sf.Position = UDim2.new(0, 4, 0, 76)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 4
    sf.ScrollBarImageColor3 = Theme.SunGold
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.Visible = (i == 1)
    sf.ZIndex = 4
    sf.Parent = panel
    panels[i] = sf
end

local tabNames = { "Farm", "TP", "Char", "Util" }
for i, tName in ipairs(tabNames) do
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(0.228, 0, 0, 28)
    tb.Position = UDim2.new(0.02 + (i - 1) * 0.244, 0, 0, 44)
    tb.BackgroundColor3 = (i == 1) and Theme.TabActive or Theme.TabInactive
    tb.BackgroundTransparency = (i == 1) and 0.08 or 0.15
    tb.TextColor3 = Theme.TextWhite
    tb.Font = Enum.Font.GothamBold
    tb.TextSize = 12
    tb.Text = tName
    tb.ZIndex = 5
    tb.Parent = panel
    StyleCorner(tb, 10)
    StyleStroke(tb, Theme.SunGold, 1.3)
    tabBtns[i] = tb
end

local function SelectTab(idx)
    State.ActiveTab = idx
    popup.Visible = false
    subContainer.Visible = false
    for i = 1, 4 do
        local isSel = (i == idx)
        panels[i].Visible = isSel
        panels[i].CanvasPosition = Vector2.zero
        tabBtns[i].BackgroundColor3 = isSel and Theme.TabActive or Theme.TabInactive
        tabBtns[i].BackgroundTransparency = isSel and 0.08 or 0.15
    end
end

for i, tb in ipairs(tabBtns) do
    tb.MouseButton1Click:Connect(function()
        SelectTab(i)
    end)
end

local function SetToggleVisual(btn, isOn)
    if not btn then return end
    btn.BackgroundColor3 = isOn and Theme.BtnOn or Theme.BtnOff
    btn.BackgroundTransparency = isOn and 0.12 or 0.22
    btn.TextColor3 = Theme.TextWhite
end

local function TogglePopup(items, onSelect)
    subContainer.Visible = false
    if popup.Visible then
        popup.Visible = false
        return
    end
    for _, ch in ipairs(popup:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    for i, entry in ipairs(items) do
        local lbl = type(entry) == "table" and entry.Name or tostring(entry)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -8, 0, 30)
        b.BackgroundColor3 = Theme.BtnOff
        b.BackgroundTransparency = 0.15
        b.TextColor3 = Theme.TextWhite
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextTruncate = Enum.TextTruncate.AtEnd
        b.Text = lbl
        b.ZIndex = 8
        b.Parent = popup
        StyleCorner(b, 10)
        StyleStroke(b, Theme.SunGold, 1.1)
        b.MouseButton1Click:Connect(function()
            popup.Visible = false
            onSelect(entry, i)
        end)
    end
    popup.CanvasSize = UDim2.new(0, 0, 0, #items * 34)
    popup.Visible = true
end

local function AddPanelBtn(parentPanel, text, y, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.94, 0, 0, 29)
    b.Position = UDim2.new(0.03, 0, 0, y)
    b.BackgroundColor3 = Theme.BtnOff
    b.BackgroundTransparency = 0.22
    b.TextColor3 = Theme.TextWhite
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.Text = text
    b.ZIndex = 5
    b.Parent = parentPanel
    StyleCorner(b, 11)
    StyleStroke(b, Theme.SunGold, 1.2)
    b.MouseButton1Click:Connect(function()
        pcall(fn, b)
    end)
    return b
end

local function AddSectionHeader(parentPanel, text, y)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.94, 0, 0, 20)
    lbl.Position = UDim2.new(0.03, 0, 0, y)
    lbl.BackgroundColor3 = Theme.BgHeader
    lbl.BackgroundTransparency = 0.2
    lbl.TextColor3 = Theme.SunGold
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.Text = text
    lbl.ZIndex = 5
    lbl.Parent = parentPanel
    StyleCorner(lbl, 8)
    StyleStroke(lbl, Theme.SunGold, 1)
    return lbl
end

local function AddInputBox(parentPanel, placeholder, defaultText, y, onCommit)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.94, 0, 0, 27)
    box.Position = UDim2.new(0.03, 0, 0, y)
    box.BackgroundColor3 = Theme.BtnOff
    box.BackgroundTransparency = 0.2
    box.TextColor3 = Theme.TextWhite
    box.PlaceholderColor3 = Theme.TextMuted
    box.PlaceholderText = placeholder
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.ClearTextOnFocus = false
    box.Text = defaultText or ""
    box.ZIndex = 5
    box.Parent = parentPanel
    StyleCorner(box, 10)
    StyleStroke(box, Theme.SunGold, 1.1)

    box.FocusLost:Connect(function()
        pcall(onCommit, box)
    end)
    return box
end

-- Populate Sukli Counter Sub-Panel
local function MakeSubRowBox(parent, lblText, defaultVal, placeholderText, y, onChange)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.36, 0, 0, 24)
    lbl.Position = UDim2.new(0.05, 0, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Theme.SunGold
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.Text = lblText
    lbl.ZIndex = 9
    lbl.Parent = parent

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.54, 0, 0, 24)
    box.Position = UDim2.new(0.41, 0, 0, y)
    box.BackgroundColor3 = Theme.BtnOff
    box.TextColor3 = Theme.TextWhite
    box.PlaceholderColor3 = Theme.TextMuted
    box.PlaceholderText = placeholderText or ""
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.ClearTextOnFocus = false
    box.Text = defaultVal ~= nil and tostring(defaultVal) or ""
    box.ZIndex = 9
    box.Parent = parent
    StyleCorner(box, 8)
    StyleStroke(box, Theme.SunGold, 1)

    box.FocusLost:Connect(function()
        onChange(box)
    end)
    return box
end

MakeSubRowBox(sukliSub, "Bayad:", State.Bayad, "0", 4, function(box)
    State.Bayad = ParseNonNegNumber(box.Text, 0)
    box.Text = tostring(State.Bayad)
    RefreshSukliText()
end)

MakeSubRowBox(sukliSub, "Ilan:", State.Ilan, "1", 32, function(box)
    State.Ilan = math.max(1, math.floor(ParseNonNegNumber(box.Text, 1)))
    box.Text = tostring(State.Ilan)
    RefreshSukliText()
end)

MakeSubRowBox(sukliSub, "Disc:", State.Disc, "0=Reg 1=Disc", 60, function(box)
    local v = math.floor(ParseNonNegNumber(box.Text, 0))
    State.Disc = (v == 1) and 1 or 0
    box.Text = tostring(State.Disc)
    RefreshSukliText()
end)

fareBoxRef = MakeSubRowBox(sukliSub, "Fare:", nil, "Auto", 88, function(box)
    local trimmed = box.Text:gsub("%s+", "")
    if trimmed == "" then
        State.ManualFare = nil
    else
        State.ManualFare = ParseNonNegNumber(trimmed, 14)
        box.Text = tostring(State.ManualFare)
    end
    RefreshSukliText()
end)

sukliResultRef = Instance.new("TextLabel")
sukliResultRef.Size = UDim2.new(0.90, 0, 0, 28)
sukliResultRef.Position = UDim2.new(0.05, 0, 0, 120)
sukliResultRef.BackgroundColor3 = Theme.BtnOn
sukliResultRef.TextColor3 = Theme.SunGold
sukliResultRef.Font = Enum.Font.GothamBold
sukliResultRef.TextSize = 11
sukliResultRef.Text = "Sukli: 0"
sukliResultRef.ZIndex = 9
sukliResultRef.Parent = sukliSub
StyleCorner(sukliResultRef, 8)
StyleStroke(sukliResultRef, Theme.SunGold, 1.1)

-- Populate Pabarya Sub-Panel
local pabaryaBox = Instance.new("TextBox")
pabaryaBox.Size = UDim2.new(0.9, 0, 0, 25)
pabaryaBox.Position = UDim2.new(0.05, 0, 0, 4)
pabaryaBox.BackgroundColor3 = Theme.BtnOff
pabaryaBox.TextColor3 = Theme.TextWhite
pabaryaBox.PlaceholderColor3 = Theme.TextMuted
pabaryaBox.PlaceholderText = "how much"
pabaryaBox.Font = Enum.Font.GothamBold
pabaryaBox.TextSize = 11
pabaryaBox.ClearTextOnFocus = false
pabaryaBox.Text = ""
pabaryaBox.ZIndex = 9
pabaryaBox.Parent = pabaryaSub
StyleCorner(pabaryaBox, 8)
StyleStroke(pabaryaBox, Theme.SunGold, 1)

pabaryaBox.FocusLost:Connect(function()
    State.PabaryaAmount = ParseNonNegNumber(pabaryaBox.Text, 0)
end)

local pabaryaConfirmBtn = Instance.new("TextButton")
pabaryaConfirmBtn.Size = UDim2.new(0.9, 0, 0, 26)
pabaryaConfirmBtn.Position = UDim2.new(0.05, 0, 0, 34)
pabaryaConfirmBtn.BackgroundColor3 = Theme.BtnOn
pabaryaConfirmBtn.TextColor3 = Theme.SunGold
pabaryaConfirmBtn.Font = Enum.Font.GothamBold
pabaryaConfirmBtn.TextSize = 11
pabaryaConfirmBtn.Text = "Confirm"
pabaryaConfirmBtn.ZIndex = 9
pabaryaConfirmBtn.Parent = pabaryaSub
StyleCorner(pabaryaConfirmBtn, 8)
StyleStroke(pabaryaConfirmBtn, Theme.SunGold, 1)

pabaryaStatusRef = Instance.new("TextLabel")
pabaryaStatusRef.Size = UDim2.new(0.9, 0, 0, 20)
pabaryaStatusRef.Position = UDim2.new(0.05, 0, 0, 64)
pabaryaStatusRef.BackgroundTransparency = 1
pabaryaStatusRef.TextColor3 = Theme.TextWhite
pabaryaStatusRef.Font = Enum.Font.GothamBold
pabaryaStatusRef.TextSize = 10
pabaryaStatusRef.Text = "ready"
pabaryaStatusRef.ZIndex = 9
pabaryaStatusRef.Parent = pabaryaSub

pabaryaConfirmBtn.MouseButton1Click:Connect(function()
    State.PabaryaAmount = ParseNonNegNumber(pabaryaBox.Text, 0)
    ExecutePabaryaConfirm(State.PabaryaAmount)
end)

-- Populate Pabuo Sub-Panel
local pabuoBox = Instance.new("TextBox")
pabuoBox.Size = UDim2.new(0.9, 0, 0, 25)
pabuoBox.Position = UDim2.new(0.05, 0, 0, 4)
pabuoBox.BackgroundColor3 = Theme.BtnOff
pabuoBox.TextColor3 = Theme.TextWhite
pabuoBox.PlaceholderColor3 = Theme.TextMuted
pabuoBox.PlaceholderText = "how much"
pabuoBox.Font = Enum.Font.GothamBold
pabuoBox.TextSize = 11
pabuoBox.ClearTextOnFocus = false
pabuoBox.Text = ""
pabuoBox.ZIndex = 9
pabuoBox.Parent = pabuoSub
StyleCorner(pabuoBox, 8)
StyleStroke(pabuoBox, Theme.SunGold, 1)

pabuoBox.FocusLost:Connect(function()
    State.PabuoAmount = ParseNonNegNumber(pabuoBox.Text, 0)
end)

local pabuoConfirmBtn = Instance.new("TextButton")
pabuoConfirmBtn.Size = UDim2.new(0.9, 0, 0, 26)
pabuoConfirmBtn.Position = UDim2.new(0.05, 0, 0, 34)
pabuoConfirmBtn.BackgroundColor3 = Theme.BtnOn
pabuoConfirmBtn.TextColor3 = Theme.SunGold
pabuoConfirmBtn.Font = Enum.Font.GothamBold
pabuoConfirmBtn.TextSize = 11
pabuoConfirmBtn.Text = "Confirm"
pabuoConfirmBtn.ZIndex = 9
pabuoConfirmBtn.Parent = pabuoSub
StyleCorner(pabuoConfirmBtn, 8)
StyleStroke(pabuoConfirmBtn, Theme.SunGold, 1)

pabuoStatusRef = Instance.new("TextLabel")
pabuoStatusRef.Size = UDim2.new(0.9, 0, 0, 20)
pabuoStatusRef.Position = UDim2.new(0.05, 0, 0, 64)
pabuoStatusRef.BackgroundTransparency = 1
pabuoStatusRef.TextColor3 = Theme.TextWhite
pabuoStatusRef.Font = Enum.Font.GothamBold
pabuoStatusRef.TextSize = 10
pabuoStatusRef.Text = "ready"
pabuoStatusRef.ZIndex = 9
pabuoStatusRef.Parent = pabuoSub

pabuoConfirmBtn.MouseButton1Click:Connect(function()
    State.PabuoAmount = ParseNonNegNumber(pabuoBox.Text, 0)
    ExecutePabuoConfirm(State.PabuoAmount)
end)

-- PANEL 1: FARMING
local p1 = panels[1]

local paxLabel = Instance.new("TextLabel")
paxLabel.Size = UDim2.new(0.94, 0, 0, 20)
paxLabel.Position = UDim2.new(0.03, 0, 0, 0)
paxLabel.BackgroundTransparency = 1
paxLabel.TextColor3 = Theme.SunGold
paxLabel.TextStrokeColor3 = Color3.fromRGB(15, 22, 42)
paxLabel.TextStrokeTransparency = 0.25
paxLabel.Font = Enum.Font.GothamBold
paxLabel.TextSize = 12
paxLabel.Text = "Passengers: 0"
paxLabel.ZIndex = 5
paxLabel.Parent = p1

local farmBtn = AddPanelBtn(p1, "Auto Farm: OFF", 22, function(b)
    State.AutoFarm = not State.AutoFarm
    b.Text = "Auto Farm: " .. (State.AutoFarm and "ON" or "OFF")
    SetToggleVisual(b, State.AutoFarm)
end)

AddPanelBtn(p1, "Mode: All Route", 55, function(b)
    if State.FarmMode == "AllRoute" then
        State.FarmMode = "DropOnly"
        b.Text = "Mode: Straight Drop"
        SetToggleVisual(b, true)
    else
        State.FarmMode = "AllRoute"
        b.Text = "Mode: All Route"
        SetToggleVisual(b, false)
    end
end)

local emptyBtn = AddPanelBtn(p1, "Auto-Off Empty: ON", 88, function(b)
    State.AutoOffEmpty = not State.AutoOffEmpty
    b.Text = "Auto-Off Empty: " .. (State.AutoOffEmpty and "ON" or "OFF")
    SetToggleVisual(b, State.AutoOffEmpty)
end)
SetToggleVisual(emptyBtn, State.AutoOffEmpty)

AddPanelBtn(p1, "Delay: " .. tostring(State.FarmDelay) .. "s", 121, function(b)
    State.DelayIdx = (State.DelayIdx % #DelayPresets) + 1
    State.FarmDelay = DelayPresets[State.DelayIdx]
    b.Text = "Delay: " .. tostring(State.FarmDelay) .. "s"
end)

AddPanelBtn(p1, "Route: " .. State.RouteName, 154, function(b)
    TogglePopup(RoutesList, function(chosen)
        State.RouteName = tostring(chosen)
        b.Text = "Route: " .. tostring(chosen)
        RefreshSukliText()
    end)
end)

takeBtnRef = AddPanelBtn(p1, "Auto Take: OFF", 187, function(b)
    State.AutoTake = not State.AutoTake
    b.Text = "Auto Take: " .. (State.AutoTake and "ON" or "OFF")
    SetToggleVisual(b, State.AutoTake)
end)

AddPanelBtn(p1, "Sukli Counter >", 220, function()
    OpenSubPanel("sukli")
end)

AddPanelBtn(p1, "Pabarya >", 253, function()
    OpenSubPanel("pabarya")
end)

AddPanelBtn(p1, "Pabuo >", 286, function()
    OpenSubPanel("pabuo")
end)

-- PANEL 2: TELEPORTS
local p2 = panels[2]
local yTP = 2

AddSectionHeader(p2, "TERMINALS", yTP)
yTP += 23
for _, termName in ipairs(TerminalList) do
    AddPanelBtn(p2, termName, yTP, function(b)
        local cf = FindNamedLocationCF(termName, false)
        if cf then
            TPToCFrame(cf)
            b.Text = termName .. " (OK)"
        else
            b.Text = termName .. " (?)"
        end
        task.delay(1.2, function() if b and b.Parent then b.Text = termName end end)
    end)
    yTP += 33
end

yTP += 4
AddSectionHeader(p2, "DROP OFFS", yTP)
yTP += 23
for _, dropName in ipairs(DropOffList) do
    AddPanelBtn(p2, dropName, yTP, function(b)
        local cf = FindNamedLocationCF(dropName, true)
        if cf then
            TPToCFrame(cf)
            b.Text = dropName .. " (OK)"
        else
            b.Text = dropName .. " (?)"
        end
        task.delay(1.2, function() if b and b.Parent then b.Text = dropName end end)
    end)
    yTP += 33
end

yTP += 4
AddSectionHeader(p2, "AREAS", yTP)
yTP += 23

AddPanelBtn(p2, "House/Spawn", yTP, function(b)
    local cf = FindHouseCF()
    if cf then
        TPToCFrame(cf)
        b.Text = "House/Spawn (OK)"
    else
        b.Text = "House/Spawn (?)"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "House/Spawn" end end)
end)
yTP += 33

AddPanelBtn(p2, "Talyer", yTP, function(b)
    local cf = FindTalyerCF()
    if cf then
        TPToCFrame(cf)
        b.Text = "Talyer (OK)"
    else
        b.Text = "Talyer (?)"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "Talyer" end end)
end)
yTP += 33

AddPanelBtn(p2, "LTO", yTP, function(b)
    local cf = FindLTOCF()
    if cf then
        TPToCFrame(cf)
        b.Text = "LTO (OK)"
    else
        b.Text = "LTO (?)"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "LTO" end end)
end)
yTP += 33

AddPanelBtn(p2, "Gas Station", yTP, function(b)
    local cf = FindGasStationCF()
    if cf then
        TPToCFrame(cf)
        b.Text = "Gas Station (OK)"
    else
        b.Text = "Gas Station (?)"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "Gas Station" end end)
end)
yTP += 33

AddPanelBtn(p2, "Jeep Seat", yTP, function(b)
    if TPJeepToMe() then
        b.Text = "Jeep TP'd to You"
    else
        b.Text = "Jeep Missing"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "Jeep Seat" end end)
end)
yTP += 37

AddSectionHeader(p2, "TP TO PLAYER", yTP)
yTP += 23

local playerBox = AddInputBox(p2, "Enter username...", "", yTP, function() end)
yTP += 32

local tpBtnY = yTP
local tpPlayerStatus = Instance.new("TextLabel")
tpPlayerStatus.Size = UDim2.new(0.94, 0, 0, 18)
tpPlayerStatus.Position = UDim2.new(0.03, 0, 0, tpBtnY + 32)
tpPlayerStatus.BackgroundTransparency = 1
tpPlayerStatus.TextColor3 = Theme.SunGold
tpPlayerStatus.Font = Enum.Font.GothamBold
tpPlayerStatus.TextSize = 10
tpPlayerStatus.Text = ""
tpPlayerStatus.ZIndex = 5
tpPlayerStatus.Parent = p2

local function FindPlayerByQuery(query)
    local q = string.lower((tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")))
    if q == "" then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp then
            if string.lower(plr.Name) == q or string.lower(plr.DisplayName) == q then
                return plr
            end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp then
            if string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true) then
                return plr
            end
        end
    end
    return nil
end

AddPanelBtn(p2, "TP to Player", tpBtnY, function()
    local target = FindPlayerByQuery(playerBox.Text)
    if not target then
        tpPlayerStatus.TextColor3 = Color3.fromRGB(255, 90, 90)
        tpPlayerStatus.Text = "Error: Player not in server"
        return
    end
    local tChar = target.Character
    local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
    if not tRoot then
        tpPlayerStatus.TextColor3 = Color3.fromRGB(255, 90, 90)
        tpPlayerStatus.Text = "Error: Player character missing"
        return
    end
    TPToCFrame(tRoot.CFrame + Vector3.new(0, 4, 0))
    tpPlayerStatus.TextColor3 = Theme.SunGold
    tpPlayerStatus.Text = "Teleported to " .. target.Name
end)

-- PANEL 3: CHARACTERS & JEEP FLY (Presets + Custom Number Boxes)
local p3 = panels[3]
local yC = 4

local speedBtn, speedPresetBtn, speedInputBox
local jumpBtn, jumpPresetBtn, jumpInputBox

local function SyncSpeedUI()
    if speedBtn then
        speedBtn.Text = "Speed (" .. tostring(State.WalkSpeed) .. "): " .. (State.SpeedOn and "ON" or "OFF")
    end
    if speedPresetBtn then
        speedPresetBtn.Text = "Speed Preset: " .. tostring(State.WalkSpeed)
    end
    if speedInputBox and not speedInputBox:IsFocused() then
        speedInputBox.Text = tostring(State.WalkSpeed)
    end
end

local function SyncJumpUI()
    if jumpBtn then
        jumpBtn.Text = "Jump (" .. tostring(State.JumpPower) .. "): " .. (State.JumpOn and "ON" or "OFF")
    end
    if jumpPresetBtn then
        jumpPresetBtn.Text = "Jump Preset: " .. tostring(State.JumpPower)
    end
    if jumpInputBox and not jumpInputBox:IsFocused() then
        jumpInputBox.Text = tostring(State.JumpPower)
    end
end

speedBtn = AddPanelBtn(p3, "Speed (" .. tostring(State.WalkSpeed) .. "): OFF", yC, function(b)
    State.SpeedOn = not State.SpeedOn
    SetToggleVisual(b, State.SpeedOn)
    SyncSpeedUI()
    if not State.SpeedOn then
        pcall(function()
            local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = 16 end
        end)
    end
end)
yC += 32

speedPresetBtn = AddPanelBtn(p3, "Speed Preset: " .. tostring(State.WalkSpeed), yC, function()
    State.SpeedIdx = (State.SpeedIdx % #SpeedPresets) + 1
    State.WalkSpeed = SpeedPresets[State.SpeedIdx]
    SyncSpeedUI()
end)
yC += 32

speedInputBox = AddInputBox(p3, "Type custom speed (e.g. 55)...", tostring(State.WalkSpeed), yC, function(box)
    local val = math.clamp(ParseNonNegNumber(box.Text, State.WalkSpeed), 0, 500)
    State.WalkSpeed = val
    State.SpeedOn = true
    SetToggleVisual(speedBtn, true)
    SyncSpeedUI()
end)
yC += 35

jumpBtn = AddPanelBtn(p3, "Jump (" .. tostring(State.JumpPower) .. "): OFF", yC, function(b)
    State.JumpOn = not State.JumpOn
    SetToggleVisual(b, State.JumpOn)
    SyncJumpUI()
    if not State.JumpOn then
        pcall(function()
            local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if h then
                h.UseJumpPower = true
                h.JumpPower = 50
            end
        end)
    end
end)
yC += 32

jumpPresetBtn = AddPanelBtn(p3, "Jump Preset: " .. tostring(State.JumpPower), yC, function()
    State.JumpIdx = (State.JumpIdx % #JumpPresets) + 1
    State.JumpPower = JumpPresets[State.JumpIdx]
    SyncJumpUI()
end)
yC += 32

jumpInputBox = AddInputBox(p3, "Type custom jump (e.g. 120)...", tostring(State.JumpPower), yC, function(box)
    local val = math.clamp(ParseNonNegNumber(box.Text, State.JumpPower), 0, 600)
    State.JumpPower = val
    State.JumpOn = true
    SetToggleVisual(jumpBtn, true)
    SyncJumpUI()
end)
yC += 35

AddPanelBtn(p3, "Fly: OFF", yC, function(b)
    State.FlyOn = not State.FlyOn
    b.Text = "Fly: " .. (State.FlyOn and "ON" or "OFF")
    SetToggleVisual(b, State.FlyOn)
    if not State.FlyOn then
        StopFly()
    end
end)
yC += 32

AddPanelBtn(p3, "Jeep Fly: OFF", yC, function(b)
    State.JeepFlyOn = not State.JeepFlyOn
    b.Text = "Jeep Fly: " .. (State.JeepFlyOn and "ON" or "OFF")
    SetToggleVisual(b, State.JeepFlyOn)
    if not State.JeepFlyOn then
        StopJeepFly()
    end
end)
yC += 32

AddPanelBtn(p3, "NoClip: OFF", yC, function(b)
    State.NoClipOn = not State.NoClipOn
    b.Text = "NoClip: " .. (State.NoClipOn and "ON" or "OFF")
    SetToggleVisual(b, State.NoClipOn)
    ApplyNoClip(State.NoClipOn)
end)

-- PANEL 4: UTILITIES & WEAPONS
local p4 = panels[4]

AddPanelBtn(p4, "Full Bright: OFF", 6, function(b)
    State.FullBright = not State.FullBright
    b.Text = "Full Bright: " .. (State.FullBright and "ON" or "OFF")
    SetToggleVisual(b, State.FullBright)
    if State.FullBright then
        ApplyFullBright()
    else
        RestoreLighting()
    end
end)

AddPanelBtn(p4, "X-Ray: OFF", 39, function(b)
    State.XRayOn = not State.XRayOn
    b.Text = "X-Ray: " .. (State.XRayOn and "ON" or "OFF")
    SetToggleVisual(b, State.XRayOn)
    ApplyXRay(State.XRayOn)
end)

AddPanelBtn(p4, "Jeep Unstick", 72, function(b)
    if UnstickMyJeep() then
        b.Text = "Jeep Unstick (OK)"
    else
        b.Text = "Jeep Missing"
    end
    task.delay(1.2, function() if b and b.Parent then b.Text = "Jeep Unstick" end end)
end)

local afkBtn = AddPanelBtn(p4, "Anti-AFK: ON", 105, function(b)
    State.AntiAfkOn = not State.AntiAfkOn
    b.Text = "Anti-AFK: " .. (State.AntiAfkOn and "ON" or "OFF")
    SetToggleVisual(b, State.AntiAfkOn)
end)
SetToggleVisual(afkBtn, State.AntiAfkOn)

AddSectionHeader(p4, "WEAPONS", 140)

AddPanelBtn(p4, "Weapon: " .. State.SelectedGear.Name, 164, function(b)
    TogglePopup(CommonGearList, function(chosenEntry)
        if type(chosenEntry) == "table" then
            State.SelectedGear = chosenEntry
            b.Text = "Weapon: " .. chosenEntry.Name
        end
    end)
end)

AddPanelBtn(p4, "Spawn Weapon", 197, function()
    SpawnSelectedGear()
end)

gearStatusRef = Instance.new("TextLabel")
gearStatusRef.Size = UDim2.new(0.94, 0, 0, 18)
gearStatusRef.Position = UDim2.new(0.03, 0, 0, 230)
gearStatusRef.BackgroundTransparency = 1
gearStatusRef.TextColor3 = Theme.SunGold
gearStatusRef.Font = Enum.Font.GothamBold
gearStatusRef.TextSize = 10
gearStatusRef.TextTruncate = Enum.TextTruncate.AtEnd
gearStatusRef.Text = "RMB=scope | V=lock | U=unlock"
gearStatusRef.ZIndex = 5
gearStatusRef.Parent = p4

pcall(function()
    lp.Idled:Connect(function()
        if State.AntiAfkOn then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.zero)
            end)
        end
    end)
end)

-- Background Loops
task.spawn(function()
    local idx = 1
    local emptyCount = 0
    while true do
        task.wait(State.FarmDelay)
        pcall(function()
            paxLabel.Text = "Passengers: " .. tostring(CountPassengers())
        end)
        if State.AutoFarm then
            if State.AutoOffEmpty and CountPassengers() == 0 then
                emptyCount += 1
                if emptyCount >= State.EmptyGrace then
                    State.AutoFarm = false
                    emptyCount = 0
                    farmBtn.Text = "Auto Farm: OFF (Empty)"
                    SetToggleVisual(farmBtn, false)
                    continue
                end
            else
                emptyCount = 0
            end
            local pts = GetFarmPoints(State.RouteName, State.FarmMode)
            if #pts > 0 then
                if idx > #pts then idx = 1 end
                local p = pts[idx]
                if p and p.Parent then
                    TPToCFrame(p.CFrame + Vector3.new(0, 4, 0))
                end
                idx += 1
            end
        else
            emptyCount = 0
            idx = 1
        end
    end
end)

task.spawn(function()
    while task.wait(0.75) do
        if State.AutoTake then
            RunAutoTake()
        end
        if sukliSub.Visible then
            RefreshSukliText()
        end
    end
end)

pcall(function()
    RunService.Heartbeat:Connect(function()
        if State.FullBright then
            ApplyFullBright()
        end
        if State.NoClipOn then
            ApplyNoClip(true)
        end
        if State.FlyOn then
            StepFly()
        end
        if State.JeepFlyOn then
            StepJeepFly()
        end
        if centerLockWanted then
            pcall(function()
                UserInputService.MouseIconEnabled = false
                UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
            end)
        end
        if scoped and activeTool and activeIsSniper then
            SetToolViewHidden(activeTool, true)
        end
        pcall(function()
            local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if h then
                if State.SpeedOn then
                    h.WalkSpeed = State.WalkSpeed
                end
                if State.JumpOn then
                    h.UseJumpPower = true
                    h.JumpPower = State.JumpPower
                end
            end
        end)
    end)
end)

warn("[Script ni Pidot] Loaded successfully.")
