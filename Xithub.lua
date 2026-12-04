-- Xit Hub - v1.5
-- Silent Aim + Trackers + ESP + Macro + SG Glitch

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local cam = workspace.CurrentCamera
local lp = Players.LocalPlayer

-- ============ Estado ============
local silentOn = false
local silentPart = "Head"
local silentFOV = 150
local silentTarget = nil
local silentCircle = nil
local hookConn = nil

local trackerEnabled = false
local trackerColor = Color3.fromRGB(255, 0, 0)
local trackerStyle = "Línea + Cuadro"
local trackerLines = {}

local espEnabled = false
local espColor = Color3.fromRGB(255, 255, 255)
local espData = {}
local espConns = {}

local macroSlots = {}
local isRunningMacro = false
local floatingButton = nil

for i = 1, 10 do
    macroSlots[i] = { WeaponType = "Ninguno", Skill = "Z" }
end

local glitchButton = nil

-- ============ Helpers ============
local function killConn(c)
    if c and typeof(c) == "RBXScriptConnection" then
        pcall(function() c:Disconnect() end)
    end
end

-- ============ Silent Aim ============
local function updateCircle()
    if not silentCircle then
        silentCircle = Drawing.new("Circle")
        silentCircle.Thickness = 1
        silentCircle.Color = Color3.fromRGB(255, 60, 60)
        silentCircle.Filled = false
        silentCircle.Transparency = 0.8
    end
    silentCircle.Visible = silentOn
    if silentOn then
        silentCircle.Radius = math.min(silentFOV, cam.ViewportSize.X / 2)
        silentCircle.Position = cam.ViewportSize / 2
    end
end

local function getTarget()
    local best, bestDist = nil, silentFOV
    local center = cam.ViewportSize / 2
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        local char = p.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local part = char:FindFirstChild(silentPart) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        if not part then continue end
        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
        if onScreen then
            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
            if d < bestDist then
                bestDist = d
                best = { part = part, player = p }
            end
        end
    end
    return best
end

local function setupHook()
    if hookConn then return end
    local meta = getrawmetatable(game)
    setreadonly(meta, false)
    hookConn = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = { ... }
        if not checkcaller() and silentOn and silentTarget and silentTarget.part and silentTarget.part.Parent then
            if method == "Raycast" and self == workspace then
                local origin = args[1]
                if typeof(origin) == "Vector3" then
                    args[2] = (silentTarget.part.Position - origin).Unit * 1000
                    return hookConn(self, unpack(args))
                end
            end
            if method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" then
                local ray = args[1]
                if typeof(ray) == "Ray" then
                    args[1] = Ray.new(ray.Origin, (silentTarget.part.Position - ray.Origin).Unit * 1000)
                    return hookConn(self, unpack(args))
                end
            end
        end
        return hookConn(self, ...)
    end)
    setreadonly(meta, true)
end

local function removeHook()
    if hookConn then
        local meta = getrawmetatable(game)
        setreadonly(meta, false)
        hookConn = nil
        setreadonly(meta, true)
    end
end

local function setSilentAim(on)
    silentOn = on
    if on then setupHook() else silentTarget = nil end
    updateCircle()
end

-- ============ Trackers ============
local function createTracker()
    local line = Drawing.new("Line")
    line.Thickness = 2
    line.Color = trackerColor
    line.Transparency = 1
    line.Visible = false
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Color = trackerColor
    box.Filled = false
    box.Transparency = 1
    box.Visible = false
    return { line = line, box = box }
end

local function updateTrackers()
    if not trackerEnabled then
        for _, t in pairs(trackerLines) do
            if t.line then t.line.Visible = false end
            if t.box then t.box.Visible = false end
        end
        return
    end
    for _, t in pairs(trackerLines) do
        if t.line then t.line.Visible = false end
        if t.box then t.box.Visible = false end
    end
    if silentTarget and silentTarget.part and silentTarget.part.Parent then
        local part = silentTarget.part
        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
        if onScreen then
            if not trackerLines[silentTarget.player] then
                trackerLines[silentTarget.player] = createTracker()
            end
            local t = trackerLines[silentTarget.player]
            if trackerStyle == "Línea + Cuadro" or trackerStyle == "Solo Línea" then
                t.line.From = cam.ViewportSize / 2
                t.line.To = Vector2.new(sp.X, sp.Y)
                t.line.Color = trackerColor
                t.line.Visible = true
            end
            if trackerStyle == "Línea + Cuadro" or trackerStyle == "Solo Cuadro" then
                local size = 40
                t.box.Size = Vector2.new(size, size)
                t.box.Position = Vector2.new(sp.X - size / 2, sp.Y - size / 2)
                t.box.Color = trackerColor
                t.box.Visible = true
            end
        end
    end
end

local function setTrackers(on)
    trackerEnabled = on
    if not on then
        for _, t in pairs(trackerLines) do
            if t.line then t.line.Visible = false end
            if t.box then t.box.Visible = false end
        end
    end
end

-- ============ ESP ============
local function addESP(player)
    if player == lp or espData[player] then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not head or not hum or hum.Health <= 0 then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "hub_esp_name"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 200, 0, 24)
    bb.StudsOffset = Vector3.new(0, 2.2, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.MaxDistance = 1000
    bb.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = espColor
    label.TextStrokeTransparency = 0.4
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.Parent = bb

    espData[player] = { bb = bb, label = label }
end

local function delESP(player)
    local d = espData[player]
    if not d then return end
    if d.bb then d.bb:Destroy() end
    espData[player] = nil
end

local function setESP(on)
    espEnabled = on
    if on then
        for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
        table.insert(espConns, Players.PlayerAdded:Connect(function(p)
            p.CharacterAdded:Connect(function()
                task.wait(1)
                if espEnabled then addESP(p) end
            end)
        end))
        table.insert(espConns, Players.PlayerRemoving:Connect(delESP))
    else
        for _, p in ipairs(Players:GetPlayers()) do delESP(p) end
        for _, c in ipairs(espConns) do killConn(c) end
        espConns = {}
    end
end

local function setESPColor(c)
    espColor = c
    for _, d in pairs(espData) do
        if d.label then d.label.TextColor3 = c end
    end
end

-- ============ Macro ============
local function equipWeaponByType(weaponType)
    if weaponType == "Ninguno" then return true end
    local char = lp.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    local sources = {lp.Backpack, char}
    for _, source in ipairs(sources) do
        if source then
            for _, tool in ipairs(source:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == weaponType then
                    if tool.Parent == char then return true end
                    hum:EquipTool(tool)
                    task.wait(0.08)
                    return true
                end
            end
        end
    end
    return false
end

local function pressSkillButton(skillKey)
    if not skillKey or skillKey == "" then return end
    local playerGui = lp:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local function findButton(parent)
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("TextButton") and obj.Name:upper() == skillKey:upper() then
                return obj
            end
        end
        return nil
    end
    local button = findButton(playerGui)
    if button then
        pcall(function() button:Activated() end)
        pcall(function() button.MouseButton1Click:Fire() end)
    else
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            local keyCode = Enum.KeyCode[skillKey]
            if keyCode then
                vim:SendKeyEvent(true, keyCode, false, lp.Character.HumanoidRootPart)
                task.wait(0.02)
                vim:SendKeyEvent(false, keyCode, false, lp.Character.HumanoidRootPart)
            end
        end)
    end
end

local function runMacro()
    if isRunningMacro then return end
    isRunningMacro = true
    for i = 1, 10 do
        local slot = macroSlots[i]
        if slot and slot.WeaponType ~= "Ninguno" then
            if equipWeaponByType(slot.WeaponType) then
                pressSkillButton(slot.Skill)
                task.wait(0.12)
            end
        end
    end
    isRunningMacro = false
end

local function createFloatingButton()
    if floatingButton then floatingButton:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "XitHub_MacroButton"
    gui.ResetOnSpawn = false
    gui.Parent = lp:WaitForChild("PlayerGui")

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(56, 56)
    btn.Position = UDim2.new(0.8, 0, 0.5, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    btn.Text = "+"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 28
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 60, 60)
    stroke.Thickness = 1.5
    stroke.Parent = btn

    local dragging, dragStart, startPos
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    btn.MouseButton1Click:Connect(function()
        if not isRunningMacro then runMacro() end
    end)

    floatingButton = gui
end

-- ============ Glitch ============
local function findHudButton(nameFragment)
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            if string.find(obj.Name:lower(), nameFragment:lower()) then
                return obj
            end
        end
    end
    return nil
end

local function tapHudButton(button)
    if not button then return false end
    local vim = game:GetService("VirtualInputManager")
    local pos = button.AbsolutePosition + (button.AbsoluteSize / 2)
    vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
    task.wait(0.02)
    vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
    return true
end

local function sgGlitchWithBoost()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if not equipWeaponByType("Gun") then
        Rayfield:Notify({Title = "Glitch", Content = "No se encontró Skull Guitar.", Duration = 2})
        return
    end
    task.wait(0.1)

    local dashBtn = findHudButton("Dash")
    local attackBtn = findHudButton("Attack") or findHudButton("M1") or findHudButton("Fire")

    tapHudButton(attackBtn)
    local vim = game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
    task.wait(0.02)
    vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)

    local originalSpeed = hum.WalkSpeed
    hum.WalkSpeed = 35
    tapHudButton(dashBtn)

    task.wait(0.6)
    if hum and hum.Parent then
        hum.WalkSpeed = originalSpeed
    end
end

local function createGlitchButton()
    if glitchButton then glitchButton:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "XitHub_GlitchButton"
    gui.ResetOnSpawn = false
    gui.Parent = lp:WaitForChild("PlayerGui")

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(56, 56)
    btn.Position = UDim2.new(0.2, 0, 0.5, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    btn.Text = "⚡"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 28
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 200, 0)
    stroke.Thickness = 1.5
    stroke.Parent = btn

    local dragging, dragStart, startPos
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    btn.MouseButton1Click:Connect(function()
        sgGlitchWithBoost()
        Rayfield:Notify({Title = "Glitch", Content = "Ejecutando SG Glitch + Boost...", Duration = 2})
    end)

    glitchButton = gui
end

-- ============ Loops ============
RunService.RenderStepped:Connect(function()
    if silentOn then
        silentTarget = getTarget()
        if silentCircle then
            silentCircle.Position = cam.ViewportSize / 2
            silentCircle.Radius = math.min(silentFOV, cam.ViewportSize.X / 2)
        end
    end
    updateTrackers()
end)

-- ============ UI ============
local win = Rayfield:CreateWindow({
    Name = "Xit Hub",
    LoadingTitle = "Cargando Xit Hub...",
    LoadingSubtitle = "v1.5",
    Theme = "Default",
    ConfigurationSaving = { Enabled = true, FolderName = "XitHub", FileName = "Config" },
})

-- Pestaña 1: Silent Aim
local aimTab = win:CreateTab("Silent Aim", 4483362458)

aimTab:CreateToggle({ Name = "Silent Aim", CurrentValue = false, Flag = "SilentToggle", Callback = setSilentAim })
aimTab:CreateSlider({
    Name = "FOV Radius", Range = {50, 8000}, Increment = 50, Suffix = "px",
    CurrentValue = 150, Flag = "SilentFOV",
    Callback = function(v) silentFOV = v; if silentCircle then silentCircle.Radius = math.min(v, cam.ViewportSize.X / 2) end end,
})
aimTab:CreateDropdown({
    Name = "Parte objetivo", Options = {"Head", "HumanoidRootPart", "UpperTorso"},
    CurrentOption = "Head", Flag = "SilentPart",
    Callback = function(opt) silentPart = opt end,
})

aimTab:CreateSection("Trackers")
aimTab:CreateToggle({ Name = "Activar Trackers", CurrentValue = false, Flag = "TrackerToggle", Callback = setTrackers })
aimTab:CreateColorPicker({
    Name = "Color del Tracker", Color = trackerColor, Flag = "TrackerColor",
    Callback = function(c)
        trackerColor = c
        for _, t in pairs(trackerLines) do
            if t.line then t.line.Color = c end
            if t.box then t.box.Color = c end
        end
    end,
})
aimTab:CreateDropdown({
    Name = "Estilo del Tracker", Options = {"Línea + Cuadro", "Solo Línea", "Solo Cuadro"},
    CurrentOption = "Línea + Cuadro", Flag = "TrackerStyle",
    Callback = function(opt) trackerStyle = opt end,
})

-- Pestaña 2: Visual
local visTab = win:CreateTab("Visual", 4483362458)
visTab:CreateToggle({ Name = "ESP (solo nombre)", CurrentValue = false, Flag = "ESPToggle", Callback = setESP })
visTab:CreateColorPicker({ Name = "Color del nombre", Color = espColor, Flag = "ESPColor", Callback = setESPColor })

-- Pestaña 3: Macro
local macroTab = win:CreateTab("Macro", 4483362458)
macroTab:CreateSection("Configurar Slots")

for i = 1, 10 do
    macroTab:CreateDropdown({
        Name = "Slot " .. i .. " - Arma",
        Options = {"Ninguno", "Melee", "Sword", "Gun", "Blox Fruit"},
        CurrentOption = "Ninguno", Flag = "MacroWeapon_" .. i,
        Callback = function(opt) macroSlots[i].WeaponType = opt end,
    })
    macroTab:CreateDropdown({
        Name = "Slot " .. i .. " - Habilidad",
        Options = {"Z", "X", "C", "V", "F"},
        CurrentOption = "Z", Flag = "MacroSkill_" .. i,
        Callback = function(opt) macroSlots[i].Skill = opt end,
    })
end

macroTab:CreateSection("Acciones")
macroTab:CreateButton({
    Name = "Crear Macro (genera botón flotante)",
    Callback = function()
        createFloatingButton()
        Rayfield:Notify({ Title = "Macro Creada", Content = "Toca el botón + para ejecutar el combo.", Duration = 3 })
    end,
})
macroTab:CreateButton({
    Name = "Eliminar Botón Flotante",
    Callback = function()
        if floatingButton then floatingButton:Destroy(); floatingButton = nil end
    end,
})

-- Pestaña 4: Glitches
local glitchTab = win:CreateTab("Glitches", 4483362458)

glitchTab:CreateButton({
    Name = "Crear Botón de SG Glitch",
    Callback = function()
        createGlitchButton()
        Rayfield:Notify({Title = "Glitch", Content = "Botón ⚡ creado. Arrástralo y tócalo para el glitch.", Duration = 3})
    end,
})

glitchTab:CreateButton({
    Name = "Eliminar Botón de Glitch",
    Callback = function()
        if glitchButton then glitchButton:Destroy(); glitchButton = nil end
    end,
})

Rayfield:LoadConfiguration()

-- ============ Limpieza ============
local function cleanup()
    pcall(setSilentAim, false)
    pcall(setTrackers, false)
    pcall(setESP, false)
    pcall(removeHook)
    if silentCircle then pcall(function() silentCircle:Remove() end); silentCircle = nil end
    for _, t in pairs(trackerLines) do
        if t.line then pcall(function() t.line:Remove() end) end
        if t.box then pcall(function() t.box:Remove() end) end
    end
    trackerLines = {}
    if floatingButton then pcall(function() floatingButton:Destroy() end); floatingButton = nil end
    if glitchButton then pcall(function() glitchButton:Destroy() end); glitchButton = nil end
end

_G.XitHub_Cleanup = cleanup
lp.OnTeleport:Connect(cleanup)
