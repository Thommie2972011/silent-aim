--[[ 
    ADMGOD ADVANCED AIM-ASSIST + HEALTH ESP (RGB) - BLOX FRUITS (FULL SETTINGS)
    Platform: PC / MOBILE
    Sneltoetsen: Alt (Menu), X (Aim), T (Triggerbot), V (ESP)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local fov = 240
local hitboxSize = 5.0
local targetHitboxSize = 25.0 -- Nieuwe variabele voor de geselecteerde doelwit hitbox
local smooth = 0.35
local maxRange = 500
local hitRange = 250 -- Nieuwe variabele voor de Auto Click range
local aimEnabled = true
local fovMode = true
local espEnabled = true
local camLock = true
local triggerbot = false
local npcsEnabled = true
local autoClickEnabled = true

local keybinds = { Menu = Enum.KeyCode.LeftAlt, Aim = Enum.KeyCode.X, Trigger = Enum.KeyCode.T, ESP = Enum.KeyCode.V }
local listening = nil
local uiButtons = {}

-- FOV Cirkel
local fovCircle = Instance.new("ScreenGui", game.CoreGui)
local frame = Instance.new("Frame", fovCircle)
frame.Size = UDim2.new(0, fov * 2, 0, fov * 2)
frame.Position = UDim2.new(0.5, -fov, 0.5, -fov)
frame.BackgroundTransparency = 1
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 3
Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)

-- Menu UI
local menu = Instance.new("ScreenGui", game.CoreGui)
local mf = Instance.new("Frame", menu)
mf.Size = UDim2.new(0, 320, 0, 600) 
mf.Position = UDim2.new(0.1, 0, 0.15, 0)
mf.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mf.Visible = false
Instance.new("UICorner", mf).CornerRadius = UDim.new(0, 8)
local ms = Instance.new("UIStroke", mf)
ms.Color = Color3.fromRGB(255, 0, 0)
ms.Thickness = 2

local title = Instance.new("TextLabel", mf)
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "ADMGOD BLOX FRUITS"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14

local function updateUI()
    frame.Size = UDim2.new(0, fov * 2, 0, fov * 2)
    frame.Position = UDim2.new(0.5, -fov, 0.5, -fov)
    frame.Visible = aimEnabled and fovMode
end

local function addOption(name, disp, y, current, callback)
    local l = Instance.new("TextLabel", mf)
    l.Size = UDim2.new(0, 120, 0, 30)
    l.Position = UDim2.new(0, 10, 0, y)
    l.BackgroundTransparency = 1
    l.Text = disp
    l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.Gotham
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left

    local b = Instance.new("TextButton", mf)
    b.Size = UDim2.new(0, 80, 0, 30)
    b.Position = UDim2.new(1, -185, 0, y)
    b.BackgroundColor3 = current and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
    b.Text = current and "AAN" or "UIT"
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11

    local k = Instance.new("TextButton", mf)
    k.Size = UDim2.new(0, 75, 0, 30)
    k.Position = UDim2.new(1, -95, 0, y)
    k.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    k.Text = keybinds[name] and keybinds[name].Name or "N/A"
    k.TextColor3 = Color3.new(1, 1, 1)
    k.Font = Enum.Font.GothamBold
    k.TextSize = 11

    uiButtons[name] = b

    b.MouseButton1Click:Connect(function()
        local ns = callback()
        b.Text = ns and "AAN" or "UIT"
        b.BackgroundColor3 = ns and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
    end)
    k.MouseButton1Click:Connect(function()
        listening = name
        k.Text = "..."
    end)
    return k
end

-- Bovenste Toggle Opties
addOption("Aim", "Aim Assist", 40, aimEnabled, function() aimEnabled = not aimEnabled updateUI() return aimEnabled end)
addOption("Trigger", "Triggerbot", 75, triggerbot, function() triggerbot = not triggerbot return triggerbot end)
addOption("ESP", "ESP", 110, espEnabled, function() espEnabled = not espEnabled return espEnabled end)

-- Menu Toets Instelling
local ml = Instance.new("TextLabel", mf)
ml.Size = UDim2.new(0, 120, 0, 30)
ml.Position = UDim2.new(0, 10, 0, 145)
ml.BackgroundTransparency = 1
ml.Text = "Menu Toets:"
ml.TextColor3 = Color3.new(1, 1, 1)
ml.Font = Enum.Font.Gotham
ml.TextSize = 11
ml.TextXAlignment = Enum.TextXAlignment.Left

local mk = Instance.new("TextButton", mf)
mk.Size = UDim2.new(0, 165, 0, 30)
mk.Position = UDim2.new(1, -185, 0, 145)
mk.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mk.Text = keybinds.Menu.Name
mk.TextColor3 = Color3.new(1, 1, 1)
mk.Font = Enum.Font.GothamBold
mk.TextSize = 11
mk.MouseButton1Click:Connect(function() listening = "Menu" mk.Text = "..." end)

local function addSlider(text, y, val, min, max, step, callback)
    local l = Instance.new("TextLabel", mf)
    l.Size = UDim2.new(1, -20, 0, 30)
    l.Position = UDim2.new(0, 10, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text .. ": " .. tostring(val)
    l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.Gotham
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left

    local p = Instance.new("TextButton", mf)
    p.Size = UDim2.new(0, 35, 0, 30)
    p.Position = UDim2.new(1, -45, 0, y)
    p.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    p.Text = "+"
    p.TextColor3 = Color3.new(1, 1, 1)
    p.Font = Enum.Font.GothamBold

    local m = Instance.new("TextButton", mf)
    m.Size = UDim2.new(0, 35, 0, 30)
    m.Position = UDim2.new(1, -85, 0, y)
    m.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    m.Text = "-"
    m.TextColor3 = Color3.new(1, 1, 1)
    m.Font = Enum.Font.GothamBold

    p.MouseButton1Click:Connect(function()
        val = math.clamp(val + step, min, max)
        l.Text = text .. ": " .. tostring(val)
        callback(val)
    end)
    m.MouseButton1Click:Connect(function()
        val = math.clamp(val - step, min, max)
        l.Text = text .. ": " .. tostring(val)
        callback(val)
    end)
end

-- Sliders
addSlider("Aim Range", 180, maxRange, 50, 2000, 50, function(v) maxRange = v end)
addSlider("Hit Range", 215, hitRange, 10, 1000, 25, function(v) hitRange = v end)
addSlider("Hitbox", 250, hitboxSize, 1, 25, 0.5, function(v) hitboxSize = v end)
addSlider("Target Hitbox", 285, targetHitboxSize, 1, 50, 1, function(v) targetHitboxSize = v end)
addSlider("FOV", 320, fov, 20, 600, 20, function(v) fov = v updateUI() end)

-- Zichtmodus
local vl = Instance.new("TextLabel", mf)
vl.Size = UDim2.new(0, 120, 0, 30)
vl.Position = UDim2.new(0, 10, 0, 360)
vl.BackgroundTransparency = 1
vl.Text = "Zichtmodus:"
vl.TextColor3 = Color3.new(1, 1, 1)
vl.Font = Enum.Font.Gotham
vl.TextSize = 11

local vb = Instance.new("TextButton", mf)
vb.Size = UDim2.new(0, 165, 0, 30)
vb.Position = UDim2.new(1, -185, 0, 360)
vb.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
vb.Text = fovMode and "Alleen Cirkel" or "Overal"
vb.TextColor3 = Color3.new(1, 1, 1)
vb.Font = Enum.Font.GothamBold
vb.TextSize = 11
vb.MouseButton1Click:Connect(function() fovMode = not fovMode vb.Text = fovMode and "Alleen Cirkel" or "Overal" updateUI() end)

-- Draai Scherm
local cb = Instance.new("TextButton", mf)
cb.Size = UDim2.new(0, 165, 0, 30)
cb.Position = UDim2.new(1, -185, 0, 395)
cb.BackgroundColor3 = camLock and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
cb.Text = camLock and "Draai Scherm: AAN" or "Draai Scherm: UIT"
cb.TextColor3 = Color3.new(1, 1, 1)
cb.Font = Enum.Font.GothamBold
cb.TextSize = 11
cb.MouseButton1Click:Connect(function() camLock = not camLock cb.Text = camLock and "Draai Scherm: AAN" or "Draai Scherm: UIT" cb.BackgroundColor3 = camLock and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0) end)

-- NPC Target
local nb = Instance.new("TextButton", mf)
nb.Size = UDim2.new(0, 165, 0, 30)
nb.Position = UDim2.new(1, -185, 0, 430)
nb.BackgroundColor3 = npcsEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
nb.Text = npcsEnabled and "NPC Target: AAN" or "NPC Target: UIT"
nb.TextColor3 = Color3.new(1, 1, 1)
nb.Font = Enum.Font.GothamBold
nb.TextSize = 11
nb.MouseButton1Click:Connect(function() npcsEnabled = not npcsEnabled nb.Text = npcsEnabled and "NPC Target: AAN" or "NPC Target: UIT" nb.BackgroundColor3 = npcsEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0) end)

-- Auto Click
local acButton = Instance.new("TextButton", mf)
acButton.Size = UDim2.new(0, 165, 0, 30)
acButton.Position = UDim2.new(1, -185, 0, 465)
acButton.BackgroundColor3 = autoClickEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
acButton.Text = autoClickEnabled and "Auto Click: AAN" or "Auto Click: UIT"
acButton.TextColor3 = Color3.new(1, 1, 1)
acButton.Font = Enum.Font.GothamBold
acButton.TextSize = 11
acButton.MouseButton1Click:Connect(function() autoClickEnabled = not autoClickEnabled acButton.Text = autoClickEnabled and "Auto Click: AAN" or "Auto Click: UIT" acButton.BackgroundColor3 = autoClickEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0) end)

local function syncButton(name, state)
    local btn = uiButtons[name]
    if btn then btn.Text = state and "AAN" or "UIT" btn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0) end
end

-- Draggable Menu
local d, di, ds, sp
mf.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = true ds = i.Position sp = mf.Position i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then d = false end end) end end)
mf.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement then di = i end end)
UserInputService.InputChanged:Connect(function(i) if i == di and d then local dt = i.Position - ds mf.Position = UDim2.new(sp.X.Scale, sp.X.Offset + dt.X, sp.Y.Scale, sp.Y.Offset + dt.Y) end end)

UserInputService.InputBegan:Connect(function(i, p)
    if listening then
        if i.KeyCode ~= Enum.KeyCode.Unknown then
            keybinds[listening] = i.KeyCode
            if listening == "Menu" then mk.Text = i.KeyCode.Name elseif listening == "Aim" then ak.Text = i.KeyCode.Name elseif listening == "Trigger" then tk.Text = i.KeyCode.Name elseif listening == "ESP" then ek.Text = i.KeyCode.Name end
            listening = nil
        end
        return
    end
    if p then return end
    if i.KeyCode == keybinds.Menu then mf.Visible = not mf.Visible elseif i.KeyCode == keybinds.Aim then aimEnabled = not aimEnabled syncButton("Aim", aimEnabled) updateUI() elseif i.KeyCode == keybinds.Trigger then triggerbot = not triggerbot syncButton("Trigger", triggerbot) elseif i.KeyCode == keybinds.ESP then espEnabled = not espEnabled syncButton("ESP", espEnabled) end
end)

local function getTargets()
    local t = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then table.insert(t, p.Character) end
    end
    if npcsEnabled then
        local folder = workspace:FindFirstChild("Enemies") or workspace:FindFirstChild("NPCs")
        if folder then for _, n in pairs(folder:GetChildren()) do if n:IsA("Model") and n:FindFirstChild("Humanoid") then table.insert(t, n) end end end
    end
    return t
end

local function isVisible(head, char)
    local c = LocalPlayer.Character
    if not c or not char then return false end
    local rp = RaycastParams.new()
    rp.FilterDescendantsInstances = {c, char}
    rp.FilterType = Enum.RaycastFilterType.Exclude
    return workspace:Raycast(Camera.CFrame.Position, head.Position - Camera.CFrame.Position, rp) == nil
end

local function getBest()
    if not aimEnabled or not LocalPlayer.Character then return end
    local t, d = nil, fovMode and fov or math.huge
    local myPos = LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position

    for _, char in pairs(getTargets()) do
        local h = char:FindFirstChild("Head")
        local hu = char:FindFirstChild("Humanoid")
        if h and hu and hu.Health > 0 then
            if (myPos - h.Position).Magnitude <= maxRange and isVisible(h, char) then
                local sp, os = Camera:WorldToViewportPoint(h.Position)
                if os or not fovMode then
                    local m = (Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) - Vector2.new(sp.X, sp.Y)).Magnitude
                    if m < d then t = h d = m end
                end
            end
        end
    end
    return t
end

local function equipFightingStyle()
    local char = LocalPlayer.Character
    if not char or char:FindFirstChildOfClass("Tool") then return end
    for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
        if item:IsA("Tool") and (item.Name == "Combat" or item.Name:match("Step") or item.Name:match("Kung Fu") or item.Name:match("Karate") or item.Name:match("Dragon") or item.Name:match("Human")) then
            item.Parent = char
            break
        end
    end
end

RunService.RenderStepped:Connect(function()
    stroke.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
    local t = getBest()
    local myPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or Camera.CFrame.Position

    if t and aimEnabled then
        if camLock then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, t.Position), smooth)
        end
        
        -- Slaan op basis van Hit Range
        if (triggerbot or autoClickEnabled) and (myPos - t.Position).Magnitude <= hitRange then
            equipFightingStyle()
            VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, true, game, 1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2, 0, false, game, 1)
        end
    end
    
    for _, char in pairs(getTargets()) do
        local h = char:FindFirstChild("Head")
        if h then
            -- Als dit het doelwit is waar we momenteel op richten, maak hem extra groot
            if t and h == t then
                h.Size = Vector3.new(targetHitboxSize, targetHitboxSize, targetHitboxSize)
                h.Transparency = 0.6
            else
                h.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
                h.Transparency = 0.8
            end
            h.CanCollide = false
        end
    end
end)

print("ADMGOD BLOX FRUITS GELADEN!")
