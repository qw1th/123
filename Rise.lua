local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local flying, phasing = false, false
local speed, phaseMode = 70, "Part"
local active, menuVisible = true, true
local bv, bg
local playerCollisionMap = {} 
local worldCollisionMap = {}  

-- Управление высотой
local upBind = {key = Enum.KeyCode.Space}
local downBind = {key = Enum.KeyCode.LeftShift}
local heightModes = {"Space/LShift", "Q/E", "Custom"}
local currentHM = 1

local flyKeyBind, phaseKeyBind = nil, nil

-- --- GUI --- --
local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "Rise_6.1_Final_Fixed"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 1000
screenGui.IgnoreGuiInset = true

-- Модальный фрейм для освобождения мыши (невидимый)
local modalFrame = Instance.new("Frame", screenGui)
modalFrame.Size = UDim2.new(1, 0, 1, 0)
modalFrame.BackgroundTransparency = 1
modalFrame.Visible = menuVisible

local modalButton = Instance.new("TextButton", modalFrame)
modalButton.Size = UDim2.new(1, 0, 1, 0)
modalButton.BackgroundTransparency = 1
modalButton.Text = ""
modalButton.Modal = true 

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 600, 0, 500)
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mainFrame.Visible = menuVisible
mainFrame.Active = true
mainFrame.ZIndex = 10
Instance.new("UICorner", mainFrame)

-- Drag-and-Drop
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = input.Position; startPos = mainFrame.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
runService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local sideBar = Instance.new("Frame", mainFrame)
sideBar.Size = UDim2.new(0, 160, 1, 0)
sideBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
sideBar.ZIndex = 11
Instance.new("UICorner", sideBar)

local title = Instance.new("TextLabel", sideBar)
title.Text = "RISE 6.1"
title.Size = UDim2.new(1, 0, 0, 100); title.TextColor3 = Color3.fromRGB(80, 140, 255)
title.Font = Enum.Font.GothamBold; title.TextSize = 36; title.BackgroundTransparency = 1; title.ZIndex = 12

local container = Instance.new("ScrollingFrame", mainFrame)
container.Position = UDim2.new(0, 170, 0, 10); container.Size = UDim2.new(1, -180, 1, -20)
container.BackgroundTransparency = 1; container.ScrollBarThickness = 0; container.ZIndex = 11
local listLayout = Instance.new("UIListLayout", container)
listLayout.Padding = UDim.new(0, 12); listLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function listenForBind(btn, callback)
    btn.Text = "Listening..."
    local con; con = uis.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local k = input.KeyCode
            if k == Enum.KeyCode.Escape or k == Enum.KeyCode.Delete or k == Enum.KeyCode.Backspace then
                btn.Text = "Bind: None"; callback(nil)
            else
                btn.Text = "Bind: " .. k.Name; callback(k)
            end
            con:Disconnect()
        end
    end)
end

local function createModule(name)
    local base = Instance.new("Frame", container); base.Size = UDim2.new(1, 0, 0, 60); base.BackgroundTransparency = 1; base.AutomaticSize = "Y"; base.ZIndex = 11
    local btn = Instance.new("TextButton", base); btn.Size = UDim2.new(1, 0, 0, 60); btn.BackgroundColor3 = Color3.fromRGB(45, 45, 50); btn.ZIndex = 12
    btn.Text = "      " .. name; btn.TextColor3 = Color3.new(1, 1, 1); btn.TextXAlignment = "Left"; btn.Font = Enum.Font.GothamBold; btn.TextSize = 28
    Instance.new("UICorner", btn)
    local set = Instance.new("Frame", base); set.Position = UDim2.new(0, 0, 0, 65); set.Size = UDim2.new(1, 0, 0, 0); set.BackgroundColor3 = Color3.fromRGB(35, 35, 40); set.Visible = false; set.AutomaticSize = "Y"; set.ZIndex = 11
    Instance.new("UICorner", set)
    local sl = Instance.new("UIListLayout", set); sl.Padding = UDim.new(0, 8); sl.HorizontalAlignment = "Center"; sl.SortOrder = Enum.SortOrder.LayoutOrder
    btn.MouseButton2Click:Connect(function() set.Visible = not set.Visible end)
    return btn, set
end

local fBtn, fSet = createModule("Fly")
local pBtn, pSet = createModule("Phase")

-- Настройки Fly
local sInp = Instance.new("TextBox", fSet); sInp.Size = UDim2.new(0.9, 0, 0, 40); sInp.Text = "Speed: "..speed; sInp.BackgroundColor3 = Color3.fromRGB(55,55,60); sInp.TextColor3 = Color3.new(0,1,0); sInp.Font = "GothamBold"; sInp.TextSize = 20; sInp.LayoutOrder = 1; sInp.ZIndex = 13; Instance.new("UICorner", sInp)
local fBindBtn = Instance.new("TextButton", fSet); fBindBtn.Size = UDim2.new(0.9, 0, 0, 40); fBindBtn.Text = "Bind: None"; fBindBtn.BackgroundColor3 = Color3.fromRGB(55,55,60); fBindBtn.TextColor3 = Color3.new(1,1,1); fBindBtn.Font = "GothamBold"; fBindBtn.TextSize = 18; fBindBtn.LayoutOrder = 2; fBindBtn.ZIndex = 13; Instance.new("UICorner", fBindBtn)
local hBtn = Instance.new("TextButton", fSet); hBtn.Size = UDim2.new(0.9, 0, 0, 40); hBtn.Text = "Height: Space/Shift"; hBtn.BackgroundColor3 = Color3.fromRGB(55,55,60); hBtn.TextColor3 = Color3.new(1,1,1); hBtn.Font = "GothamBold"; hBtn.TextSize = 18; hBtn.LayoutOrder = 3; hBtn.ZIndex = 13; Instance.new("UICorner", hBtn)

local custF = Instance.new("Frame", fSet); custF.Size = UDim2.new(0.9,0,0,40); custF.BackgroundTransparency = 1; custF.Visible = false; custF.LayoutOrder = 4; custF.ZIndex = 13
Instance.new("UIListLayout", custF).FillDirection = "Horizontal"; custF.UIListLayout.Padding = UDim.new(0, 5)
local uK = Instance.new("TextButton", custF); uK.Size = UDim2.new(0.48,0,0,40); uK.Text = "Up"; uK.BackgroundColor3 = Color3.fromRGB(60,60,65); uK.TextColor3 = Color3.new(1,1,1); uK.Font = "GothamBold"; uK.TextSize = 16; uK.ZIndex = 14; Instance.new("UICorner", uK)
local dK = Instance.new("TextButton", custF); dK.Size = UDim2.new(0.48,0,0,40); dK.Text = "Down"; dK.BackgroundColor3 = Color3.fromRGB(60,60,65); dK.TextColor3 = Color3.new(1,1,1); dK.Font = "GothamBold"; dK.TextSize = 16; dK.ZIndex = 14; Instance.new("UICorner", dK)

-- Настройки Phase
local pmBtn = Instance.new("TextButton", pSet); pmBtn.Size = UDim2.new(0.9, 0, 0, 40); pmBtn.Text = "Mode: Part"; pmBtn.BackgroundColor3 = Color3.fromRGB(55,55,60); pmBtn.TextColor3 = Color3.new(1,1,1); pmBtn.Font = "GothamBold"; pmBtn.TextSize = 20; pmBtn.LayoutOrder = 1; pmBtn.ZIndex = 13; Instance.new("UICorner", pmBtn)
local pBindBtn = Instance.new("TextButton", pSet); pBindBtn.Size = UDim2.new(0.9, 0, 0, 40); pBindBtn.Text = "Bind: None"; pBindBtn.BackgroundColor3 = Color3.fromRGB(55,55,60); pBindBtn.TextColor3 = Color3.new(1,1,1); pBindBtn.Font = "GothamBold"; pBindBtn.TextSize = 18; pBindBtn.LayoutOrder = 2; pBindBtn.ZIndex = 13; Instance.new("UICorner", pBindBtn)

local function togglePhase()
    phasing = not phasing
    pBtn.BackgroundColor3 = phasing and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(45, 45, 50)
    if phasing then
        if player.Character then
            for _, v in pairs(player.Character:GetDescendants()) do
                if v:IsA("BasePart") then playerCollisionMap[v] = v.CanCollide end
            end
        end
    else
        for part, state in pairs(playerCollisionMap) do if part and part.Parent then part.CanCollide = state end end
        for part, state in pairs(worldCollisionMap) do if part and part.Parent then part.CanCollide = state end end
        playerCollisionMap = {}; worldCollisionMap = {}
    end
end

fBindBtn.MouseButton1Click:Connect(function() listenForBind(fBindBtn, function(k) flyKeyBind = k end) end)
pBindBtn.MouseButton1Click:Connect(function() listenForBind(pBindBtn, function(k) phaseKeyBind = k end) end)
uK.MouseButton1Click:Connect(function() listenForBind(uK, function(k) upBind.key = k; uK.Text = "Up: "..(k and k.Name or "None") end) end)
dK.MouseButton1Click:Connect(function() listenForBind(dK, function(k) downBind.key = k; dK.Text = "Dn: "..(k and k.Name or "None") end) end)

hBtn.MouseButton1Click:Connect(function()
    currentHM = (currentHM % #heightModes) + 1; hBtn.Text = "Height: "..heightModes[currentHM]
    custF.Visible = (heightModes[currentHM] == "Custom")
    if currentHM == 1 then upBind.key, downBind.key = Enum.KeyCode.Space, Enum.KeyCode.LeftShift
    elseif currentHM == 2 then upBind.key, downBind.key = Enum.KeyCode.Q, Enum.KeyCode.E end
end)

fBtn.MouseButton1Click:Connect(function() flying = not flying; fBtn.BackgroundColor3 = flying and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(45, 45, 50); if not flying and bv then bv:Destroy(); bg:Destroy(); bv, bg = nil, nil end end)
pBtn.MouseButton1Click:Connect(togglePhase)
pmBtn.MouseButton1Click:Connect(function() phaseMode = (phaseMode == "Part") and "All" or "Part"; pmBtn.Text = "Mode: "..phaseMode end)
sInp.FocusLost:Connect(function() speed = tonumber(sInp.Text:match("%d+")) or 70; sInp.Text = "Speed: "..speed end)

-- Phase Logic
runService.Stepped:Connect(function()
    if not active or not player.Character or not phasing then return end
    local root = player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, v in pairs(player.Character:GetDescendants()) do
        if v:IsA("BasePart") then
            if playerCollisionMap[v] == nil then playerCollisionMap[v] = v.CanCollide end
            v.CanCollide = false 
        end
    end
    if phaseMode == "All" then
        local parts = workspace:GetPartBoundsInBox(root.CFrame, Vector3.new(5, 8, 5), OverlapParams.new())
        for _, part in pairs(parts) do
            if part.Position.Y > (root.Position.Y - 2.8) and not part:IsDescendantOf(player.Character) then
                if worldCollisionMap[part] == nil then worldCollisionMap[part] = part.CanCollide end
                part.CanCollide = false
            end
        end
    end
end)

-- Fly Logic
runService.Heartbeat:Connect(function()
    if not active or not player.Character or not flying then return end
    local root = player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if not bv then
        bv = Instance.new("BodyVelocity", root); bv.MaxForce = Vector3.new(1e6, 1e6, 1e6); bg = Instance.new("BodyGyro", root); bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    end
    local cam = workspace.CurrentCamera.CFrame; local flatLook = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z).Unit
    local moveDir = Vector3.new(0,0,0)
    if uis:IsKeyDown("W") then moveDir += flatLook end
    if uis:IsKeyDown("S") then moveDir -= flatLook end
    if uis:IsKeyDown("A") then moveDir -= cam.RightVector end
    if uis:IsKeyDown("D") then moveDir += cam.RightVector end
    local vertical = 0
    if upBind.key and uis:IsKeyDown(upBind.key) then vertical = 1 end
    if downBind.key and uis:IsKeyDown(downBind.key) then vertical = -1 end
    bv.Velocity = (moveDir.Magnitude > 0 and moveDir.Unit * speed or Vector3.zero) + Vector3.new(0, vertical * speed, 0)
    bg.CFrame = CFrame.new(root.Position, root.Position + flatLook)
end)

-- Ввод
uis.InputBegan:Connect(function(i, g)
    if i.KeyCode == Enum.KeyCode.RightShift then 
        menuVisible = not menuVisible
        mainFrame.Visible = menuVisible
        modalFrame.Visible = menuVisible
        uis.MouseBehavior = Enum.MouseBehavior.Default
        return
    end
    if g then return end 
    if i.KeyCode == flyKeyBind then fBtn.MouseButton1Click:Fire() end
    if i.KeyCode == phaseKeyBind then pBtn.MouseButton1Click:Fire() end
end)

local panic = Instance.new("TextButton", sideBar)
panic.Size = UDim2.new(0.85, 0, 0, 50); panic.Position = UDim2.new(0.075, 0, 1, -70); panic.BackgroundColor3 = Color3.fromRGB(200, 50, 50); panic.Text = "PANIC"; panic.Font = "GothamBold"; panic.TextSize = 24; panic.TextColor3 = Color3.new(1,1,1); panic.ZIndex = 12; Instance.new("UICorner", panic)
panic.MouseButton1Click:Connect(function() active = false; phasing = false; togglePhase(); if bv then bv:Destroy() bg:Destroy() end; screenGui:Destroy() end)
