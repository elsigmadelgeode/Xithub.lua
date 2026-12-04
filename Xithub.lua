-- ==================== KEY SYSTEM (SIN BLOQUEOS) ====================
local CORRECT_KEY = "triplx"

local sg = Instance.new("ScreenGui")
sg.Name = "XitHubKey"
sg.ResetOnSpawn = false
sg.Parent = game:GetService("CoreGui")

local fr = Instance.new("Frame", sg)
fr.Size = UDim2.new(0, 300, 0, 160)
fr.Position = UDim2.new(0.5, -150, 0.5, -80)
fr.BackgroundColor3 = Color3.fromRGB(20,20,25)
Instance.new("UICorner", fr).CornerRadius = UDim.new(0,10)

local tl = Instance.new("TextLabel", fr)
tl.Size = UDim2.new(1,0,0,40); tl.BackgroundTransparency = 1; tl.Text = "🔑 Xit Hub - Key"
tl.TextColor3 = Color3.new(1,1,1); tl.Font = Enum.Font.GothamBold; tl.TextSize = 16

local bx = Instance.new("TextBox", fr)
bx.Size = UDim2.new(0,240,0,36); bx.Position = UDim2.new(0,30,0,55)
bx.BackgroundColor3 = Color3.fromRGB(35,35,40); bx.TextColor3 = Color3.new(1,1,1)
bx.PlaceholderText = "Key..."; bx.Font = Enum.Font.Gotham; bx.ClearTextOnFocus = false
Instance.new("UICorner", bx).CornerRadius = UDim.new(0,6)

local bt = Instance.new("TextButton", fr)
bt.Size = UDim2.new(0,240,0,36); bt.Position = UDim2.new(0,30,0,105)
bt.BackgroundColor3 = Color3.fromRGB(120,60,200); bt.Text = "Verificar"
bt.TextColor3 = Color3.new(1,1,1); bt.Font = Enum.Font.GothamBold
Instance.new("UICorner", bt).CornerRadius = UDim.new(0,6)

-- ==================== FUNCIÓN QUE CARGA EL MENÚ ====================
local function startUI()
    local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
    
    -- Intentar descargar la librería de UI
    local success, err = pcall(function()
        _G.Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
        _G.ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
    end)
    
    if not success then
        print("❌ ERROR: No se pudo descargar Obsidian.")
        return
    end

    local Library = _G.Library
    local ThemeManager = _G.ThemeManager
    
    ThemeManager:SetLibrary(Library)
    ThemeManager:LoadTheme("Light")

    local Window = Library:CreateWindow({ Title = "Xit Hub", Footer = "v5.5 | Triplx", ShowCustomCursor = true, NotifySide = "Right", Size = UDim2.new(0, 600, 0, 460) })
    local Tabs = {
        SA = Window:AddTab("Silent Aim", "crosshair"), Vis = Window:AddTab("Visual", "eye"),
        Mov = Window:AddTab("Movement", "move"), Bst = Window:AddTab("Boosts", "zap"),
        Mac = Window:AddTab("Macro", "keyboard"), Gli = Window:AddTab("Glitches", "zap"),
        Msc = Window:AddTab("Misc", "box"), M1 = Window:AddTab("M1 Extender", "sword"),
    }

    local Players, RunService, UIS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService")
    local cam, lp = workspace.CurrentCamera, Players.LocalPlayer
    local silentOn, silentPart, silentFOV, silentTarget = false, "Head", 150, nil
    local sCircle, hookConn, oldNamecall = nil, nil, nil
    local macroSlots, isRunningMacro, floatBtn = {}, false, nil
    local waterWalk, waterPart = false, nil
    local flyActive, flySpeed, speedActive, speedValue = false, 50, false, 50
    local superJump, superJumpPower, antiLava = false, 150, false

    for i = 1, 5 do macroSlots[i] = { WeaponType = "Ninguno", Skill = "Z", Jumps = 0 } end

    local function LoadAHKCombo()
        pcall(function()
            local code = game:HttpGet("https://raw.githubusercontent.com/sykq0/Namelesssoru/refs/heads/main/fetched-1.lua")
            code = code:gsub("namelessWare AHK Combo", "Triplx AHK (Test)"):gsub("namelessWare", "Triplx")
            loadstring(code)()
            Library:Notify({Title="AHK", Description="Triplx AHK Cargado", Time=3})
        end)
    end

    local function StartFly()
        flyActive = true
        flyActive = RunService.Stepped:Connect(function()
            local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not flyActive or not hrp or not hum then return end
            local dir = Vector3.zero; local moveDir = hum.MoveDirection; local camCF = cam.CFrame
            if moveDir.Magnitude > 0 then local rel = camCF:VectorToObjectSpace(moveDir); dir = ((camCF.RightVector * rel.X) + (camCF.LookVector * -rel.Z)).Unit end
            hum.PlatformStand = true; hrp.CFrame = hrp.CFrame + (dir * (flySpeed / 10)); hrp.Velocity = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.Space) then hrp.CFrame = hrp.CFrame + Vector3.new(0, flySpeed / 15, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then hrp.CFrame = hrp.CFrame - Vector3.new(0, flySpeed / 15, 0) end
        end)
    end
    local function StopFly() flyActive = false; if flyActive then flyActive:Disconnect() end; if lp.Character then lp.Character.Humanoid.PlatformStand = false end end
    local function StartSpeed() speedActive = true; speedActive = RunService.Heartbeat:Connect(function() local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"); if speedActive and hum then hum.WalkSpeed = speedValue end end) end
    local function StopSpeed() speedActive = false; if speedActive then speedActive:Disconnect() end; if lp.Character then lp.Character.Humanoid.WalkSpeed = 16 end end

    RunService.Heartbeat:Connect(function() if superJump and lp.Character then local hum = lp.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.JumpPower = superJumpPower end end end)
    
    task.spawn(function() 
        while true do 
            task.wait(0.1) 
            if waterWalk then 
                local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if not waterPart then waterPart = Instance.new("Part", workspace); waterPart.Size = Vector3.new(200,1,200); waterPart.Transparency = 1; waterPart.Anchored = true; waterPart.CanCollide = false end
                if hrp and hrp.Position.Y < 10 then waterPart.Position = Vector3.new(hrp.Position.X, math.max(hrp.Position.Y - 3.5, 2), hrp.Position.Z); waterPart.CanCollide = true else if waterPart then waterPart.CanCollide = false end end
            elseif waterPart then waterPart.CanCollide = false end 
        end 
    end)

    local function getTarget()
        local best, bestDist = nil, silentFOV; local center = cam.ViewportSize / 2
        for _, p in ipairs(Players:GetPlayers()) do if p ~= lp and p.Character and p.Team ~= lp.Team then local hum = p.Character:FindFirstChildOfClass("Humanoid"); if hum and hum.Health > 0 then local part = p.Character:FindFirstChild(silentPart) or p.Character:FindFirstChild("Head"); if part then local sp, scr = cam:WorldToViewportPoint(part.Position); if scr then local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude; if d < bestDist then bestDist = d; best = { part = part } end end end end end end
        return best
    end
    local function setupHook()
        if hookConn then return end
        local meta = getrawmetatable(game); local ro = getreadonly(meta); setreadonly(meta, false); oldNamecall = meta.__namecall
        meta.__namecall = newcclosure(function(self, ...)
            if not checkcaller() and silentOn and silentTarget and silentTarget.part and silentTarget.part.Parent then
                local method = getnamecallmethod()
                if method == "Raycast" and self == workspace then
                    local origin, dir, params = ...
                    if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" then
                        if dir.Unit.Y < -0.3 then return oldNamecall(self, ...) end
                        local isWep = false; if params and params.FilterDescendantsInstances then for _, inst in ipairs(params.FilterDescendantsInstances) do if inst == lp.Character then isWep = true; break end end end
                        if isWep then return oldNamecall(self, origin, (silentTarget.part.Position - origin).Unit * 1000, select(3, ...)) end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(meta, ro); hookConn = true
    end
    local function updateCircle() if not sCircle then sCircle = Drawing.new("Circle"); sCircle.Thickness = 1; sCircle.Color = Color3.fromRGB(255,60,60); sCircle.Filled = false; sCircle.Transparency = 0.8 end; sCircle.Visible = silentOn; if silentOn then sCircle.Radius = math.min(silentFOV, cam.ViewportSize.X / 2); sCircle.Position = cam.ViewportSize / 2 end end
    RunService.RenderStepped:Connect(function() if silentOn then silentTarget = getTarget(); updateCircle() end end)

    local function sendKey(k) local kc = Enum.KeyCode[k]; if kc then pcall(function() keypress(kc.Value); task.wait(0.08); keyrelease(kc.Value) end) end end
    local function runMacro()
        if isRunningMacro then return end; isRunningMacro = true
        task.spawn(function()
            for i = 1, 5 do local slot = macroSlots[i]; if slot and slot.WeaponType ~= "Ninguno" then local char = lp.Character; local hum = char and char:FindFirstChildOfClass("Humanoid"); if hum then local equipped = false; for _, t in ipairs(lp.Backpack:GetChildren()) do if t:IsA("Tool") and t.ToolTip == slot.WeaponType then hum:EquipTool(t); equipped = true; break end end; if equipped then task.wait(0.25); sendKey(slot.Skill); task.wait(0.2) end end end end
            isRunningMacro = false
        end)
    end

    pcall(function()
        local B = Tabs.SA:AddLeftGroupbox("Silent Aim")
        B:AddToggle("SAT", { Text="Enable Silent Aim", Default=false, Callback=function(v) silentOn = v; if v then setupHook() else silentTarget = nil end; updateCircle() end })
        B:AddSlider("SAF", { Text="FOV", Default=150, Min=50, Max=8000, Rounding=0, Callback=function(v) silentFOV = v end })
        B:AddDropdown("SAP", { Text="Part", Values={"Head","HumanoidRootPart"}, Default="Head", Callback=function(v) silentPart = v end })
    end)
    pcall(function()
        local B = Tabs.Mov:AddLeftGroupbox("Movement")
        B:AddToggle("Fly", { Text="Fly", Default=false, Callback=function(v) if v then StartFly() else StopFly() end end })
        B:AddSlider("FlyS", { Text="Fly Speed", Default=50, Min=10, Max=300, Rounding=0, Callback=function(v) flySpeed = v end })
        B:AddToggle("Spd", { Text="Speed", Default=false, Callback=function(v) if v then StartSpeed() else StopSpeed() end end })
        B:AddToggle("SJump", { Text="Super Jump", Default=false, Callback=function(v) superJump = v end })
        B:AddToggle("WWalk", { Text="Walk on Water", Default=false, Callback=function(v) waterWalk = v end })
    end)
    pcall(function()
        local B = Tabs.Bst:AddLeftGroupbox("AHK Integration")
        B:AddButton({ Text="Cargar Triplx AHK (Test)", Func=function() LoadAHKCombo() end })
        B:AddButton({ Text="Cerrar AHK", Func=function() for _, p in ipairs({lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}) do if p then for _, c in pairs(p:GetChildren()) do if c.Name:find("AHK_Combo") then c:Destroy() end end end end end })
    end)
    pcall(function()
        local B = Tabs.Mac:AddLeftGroupbox("Macro Slots")
        for i = 1, 5 do
            B:AddDropdown("W"..i, { Text="Slot "..i.." Weapon", Values={"Ninguno","Melee","Sword","Gun","Blox Fruit"}, Default="Ninguno", Callback=function(v) macroSlots[i].WeaponType = v end })
            B:AddDropdown("S"..i, { Text="Slot "..i.." Skill", Values={"Z","X","C","V","F"}, Default="Z", Callback=function(v) macroSlots[i].Skill = v end })
        end
        B:AddButton({ Text="Crear Botón", Func=function() if floatBtn then floatBtn:Destroy() end; floatBtn = Instance.new("ScreenGui", lp.PlayerGui); local b = Instance.new("TextButton", floatBtn); b.Size = UDim2.fromOffset(60,60); b.Position = UDim2.new(0.8,0,0.5,0); b.BackgroundColor3 = Color3.fromRGB(200,70,30); b.Text = "MACRO"; b.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", b).CornerRadius = UDim.new(1,0); b.MouseButton1Click:Connect(runMacro) end })
    end)
    pcall(function()
        local B = Tabs.Gli:AddLeftGroupbox("Dash Glitch")
        B:AddToggle("Dash", { Text="Enable Dash", Default=false, Callback=function(v) if v then task.spawn(function() while v do local t = lp.Character and lp.Character:FindFirstChildOfClass("Tool"); if t and t.Name == "Skull Guitar" then local rem = t:FindFirstChild("RemoteEvent"); if rem then local h = lp.Character:FindFirstChildOfClass("Humanoid"); h.PlatformStand = true; rem:FireServer("TAP", Vector3.new(-1221.48, 69.36, -566.50)); lp.Character:SetAttribute("DashLength", 190); lp.Character.HumanoidRootPart.AssemblyLinearVelocity = lp.Character.HumanoidRootPart.CFrame.LookVector * 350; task.wait(0.2); lp.Character:SetAttribute("DashLength", 1); h.PlatformStand = false end end; task.wait(1.5) end end) end end })
    end)
    pcall(function()
        local B = Tabs.Msc:AddLeftGroupbox("Misc")
        B:AddToggle("Lava", { Text="Anti Lava", Default=false, Callback=function(v) antiLava = v; if v then task.spawn(function() while antiLava do local c = lp.Character; if c then for _, p in pairs(c:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.CanTouch = false end end end; task.wait(0.2) end end) end end })
    end)
    pcall(function()
        local B = Tabs.M1:AddLeftGroupbox("M1 Extender")
        B:AddToggle("M1T", { Text="Enable M1 Extender", Default=false })
    end)

    task.spawn(function()
        while true do
            task.wait(1.5)
            for _, parent in ipairs({game:GetService("CoreGui"), lp:FindFirstChild("PlayerGui")}) do
                if parent then
                    for _, obj in ipairs(parent:GetDescendants()) do
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            if obj.TextColor3.R > 0.8 and obj.TextColor3.G > 0.8 and obj.TextColor3.B > 0.8 then obj.TextColor3 = Color3.fromRGB(0, 0, 0) end
                        end
                        if obj:IsA("TextLabel") and obj.Text:upper():find("NAMELESS") then
                            obj.Text = obj.Text:gsub("(?i)NAMELESS%s*WARE", "TRIPLX"):gsub("(?i)NAMELESS", "TRIPLX")
                            obj.TextColor3 = Color3.fromRGB(255, 0, 0)
                        end
                        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                            local objName = obj.Name:lower(); local parentName = obj.Parent and obj.Parent.Name:lower() or ""
                            if objName:find("nameless") or objName:find("logo") or parentName:find("nameless") or parentName:find("logo") then
                                obj.Image = "rbxassetid://13274600411"; obj.ImageColor3 = Color3.fromRGB(255, 255, 255)
                            end
                        end
                    end
                end
            end
        end
    end)

    game:BindToClose(function() pcall(function() if sCircle then sCircle:Remove() end end) end)
    print("[Xit Hub] v5.5 | Cargado correctamente ✅")
end

-- ==================== VERIFICACIÓN ====================
local function checkKey()
    -- Quita espacios y hace la key en minúsculas
    local input = string.lower(string.gsub(bx.Text, "%s+", ""))
    
    if input == CORRECT_KEY then
        sg:Destroy() -- Destruye la ventana
        task.spawn(startUI) -- Carga la UI en un hilo paralelo para que no haya bloqueos
    else
        bx.Text = ""
        bx.PlaceholderText = "❌ Incorrecta"
    end
end

bt.MouseButton1Click:Connect(checkKey)
bx.FocusLost:Connect(function(enterPressed) 
    if enterPressed then checkKey() end 
end)
