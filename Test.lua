local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = {
    MenuEnabled = true,
    ThirdPerson = true,
    ThirdPersonDistance = 5,
    VisualsEnabled = true,
    AutoShoot = true,
    FOVCircle = true,
    Wallhack = true,
    SkeletonESP = true,
    NameESP = true,
    HealthESP = true,
    BunnyHop = true,
    SpeedHack = false,
    NoRecoil = true,
    SmoothAim = true,
    MaxDistance = 200,
    AimFOV = 100
}

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local menuMinimized = false
local isDragging = false
local dragStart = Vector2.new(0, 0)
local dragOffset = Vector2.new(0, 0)

local CustomModelsList = {
    "Minecraft",
    "Zelensky",
    "Putin",
    "Hitler",
    "Default"
}

local SelectedModel = "Minecraft"

local function CreateParticleEffect(parent)
    local particleAttachment = Instance.new("Attachment")
    particleAttachment.Parent = parent

    local particle = Instance.new("ParticleEmitter")
    particle.Parent = particleAttachment
    particle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particle.Rate = 50
    particle.Lifetime = NumberRange.new(2)
    particle.Speed = NumberRange.new(5, 15)
    particle.RotSpeed = NumberRange.new(0, 360)
    particle.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 1)
    })
    particle.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 100, 200))
    })
end

local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "CheatMenu"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = player:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 380, 0, 600)
    mainFrame.Position = UDim2.new(0, 50, 0, 50)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
    mainFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
    mainFrame.BorderSizePixel = 2
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = mainFrame

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 50)
    titleBar.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 20)
    titleCorner.Parent = titleBar

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Text = "ONE TAP"
    titleLabel.Size = UDim2.new(0.7, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 22
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = titleBar

    local minimizeButton = Instance.new("TextButton")
    minimizeButton.Name = "MinimizeButton"
    minimizeButton.Text = "−"
    minimizeButton.Size = UDim2.new(0, 40, 0, 40)
    minimizeButton.Position = UDim2.new(1, -90, 0, 5)
    minimizeButton.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeButton.TextSize = 24
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.BorderSizePixel = 0
    minimizeButton.Parent = titleBar

    local minimizeCorner = Instance.new("UICorner")
    minimizeCorner.CornerRadius = UDim.new(0, 10)
    minimizeCorner.Parent = minimizeButton

    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Text = "×"
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -40, 0, 5)
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextSize = 28
    closeButton.Font = Enum.Font.GothamBold
    closeButton.BorderSizePixel = 0
    closeButton.Parent = titleBar

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 10)
    closeCorner.Parent = closeButton

    local contentFrame = Instance.new("Frame")
    contentFrame.Name = "Content"
    contentFrame.Size = UDim2.new(1, 0, 1, -50)
    contentFrame.Position = UDim2.new(0, 0, 0, 50)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainFrame

    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Name = "ScrollingFrame"
    scrollingFrame.Size = UDim2.new(1, -10, 1, -10)
    scrollingFrame.Position = UDim2.new(0, 5, 0, 5)
    scrollingFrame.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
    scrollingFrame.BorderSizePixel = 0
    scrollingFrame.ScrollBarThickness = 8
    scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 150, 255)
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 800)
    scrollingFrame.Parent = contentFrame

    local scrollCorner = Instance.new("UICorner")
    scrollCorner.CornerRadius = UDim.new(0, 15)
    scrollCorner.Parent = scrollingFrame

    CreateParticleEffect(mainFrame)

    local yOffset = 10

    local FunctionsList = {
        {name = "Third Person", key = "ThirdPerson", icon = "🎥"},
        {name = "Visuals ESP", key = "VisualsEnabled", icon = "👁"},
        {name = "Skeleton ESP", key = "SkeletonESP", icon = "💀"},
        {name = "Name ESP", key = "NameESP", icon = "📝"},
        {name = "Health ESP", key = "HealthESP", icon = "❤"},
        {name = "Wallhack", key = "Wallhack", icon = "🚫"},
        {name = "Auto Shoot", key = "AutoShoot", icon = "🔫"},
        {name = "No Recoil", key = "NoRecoil", icon = "⚡"},
        {name = "Smooth Aim", key = "SmoothAim", icon = "🎯"},
        {name = "FOV Circle", key = "FOVCircle", icon = "⭕"},
        {name = "Bunny Hop", key = "BunnyHop", icon = "🐰"},
        {name = "Speed Hack", key = "SpeedHack", icon = "🏃"},
    }

    local function CreateToggleButton(label, configKey, icon)
        local toggleButton = Instance.new("TextButton")
        toggleButton.Name = label
        toggleButton.Text = ""
        toggleButton.Size = UDim2.new(1, -10, 0, 50)
        toggleButton.Position = UDim2.new(0, 5, 0, yOffset)
        toggleButton.BackgroundColor3 = Config[configKey] and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(60, 60, 80)
        toggleButton.BorderSizePixel = 0
        toggleButton.Parent = scrollingFrame

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 12)
        buttonCorner.Parent = toggleButton

        local iconLabel = Instance.new("TextLabel")
        iconLabel.Text = icon
        iconLabel.Size = UDim2.new(0, 50, 1, 0)
        iconLabel.Position = UDim2.new(0, 8, 0, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        iconLabel.TextSize = 24
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.Parent = toggleButton

        local textLabel = Instance.new("TextLabel")
        textLabel.Text = label .. ": " .. tostring(Config[configKey])
        textLabel.Size = UDim2.new(0.6, 0, 1, 0)
        textLabel.Position = UDim2.new(0, 60, 0, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextSize = 13
        textLabel.Font = Enum.Font.Gotham
        textLabel.TextXAlignment = Enum.TextXAlignment.Left
        textLabel.Parent = toggleButton

        toggleButton.MouseButton1Click:Connect(function()
            Config[configKey] = not Config[configKey]
            textLabel.Text = label .. ": " .. tostring(Config[configKey])
            toggleButton.BackgroundColor3 = Config[configKey] and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(60, 60, 80)
        end)

        yOffset = yOffset + 60
    end

    for _, func in ipairs(FunctionsList) do
        CreateToggleButton(func.name, func.key, func.icon)
    end

    local minimizeTab = Instance.new("Frame")
    minimizeTab.Name = "MinimizeTab"
    minimizeTab.Size = UDim2.new(0, 60, 0, 60)
    minimizeTab.Position = UDim2.new(0, 50, 0, 50)
    minimizeTab.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
    minimizeTab.BorderSizePixel = 0
    minimizeTab.Visible = false
    minimizeTab.Parent = screenGui

    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 15)
    tabCorner.Parent = minimizeTab

    local tabLabel = Instance.new("TextLabel")
    tabLabel.Text = "ONE\nTAP"
    tabLabel.Size = UDim2.new(1, 0, 1, 0)
    tabLabel.BackgroundTransparency = 1
    tabLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabLabel.TextSize = 10
    tabLabel.Font = Enum.Font.GothamBold
    tabLabel.Parent = minimizeTab

    minimizeButton.MouseButton1Click:Connect(function()
        menuMinimized = not menuMinimized
        mainFrame.Visible = not menuMinimized
        minimizeTab.Visible = menuMinimized
    end)

    closeButton.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        minimizeTab.Visible = true
    end)

    minimizeTab.MouseButton1Click:Connect(function()
        mainFrame.Visible = true
        minimizeTab.Visible = false
        menuMinimized = false
    end)

    titleBar.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
            dragStart = mouse.Position
            dragOffset = mainFrame.Position
        end
    end)

    titleBar.InputEnded:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input, gameProcessed)
        if isDragging and input.UserInputType == Enum.UserInputType.Mouse then
            local delta = mouse.Position - dragStart
            mainFrame.Position = dragOffset + UDim2.new(0, delta.X, 0, delta.Y)
        end
    end)

    local fogFrame = Instance.new("Frame")
    fogFrame.Name = "FogEffect"
    fogFrame.Size = UDim2.new(1, 0, 0.2, 0)
    fogFrame.Position = UDim2.new(0, 0, 1, -80)
    fogFrame.BackgroundColor3 = Color3.fromRGB(40, 60, 100)
    fogFrame.BorderSizePixel = 0
    fogFrame.Transparency = 0.3
    fogFrame.Parent = mainFrame

    local fogGradient = Instance.new("UIGradient")
    fogGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 1)
    })
    fogGradient.Rotation = 90
    fogGradient.Parent = fogFrame
end

local function IsEnemyBehindWall(enemyPosition, playerPosition)
    local rayOrigin = playerPosition
    local rayDirection = (enemyPosition - playerPosition).Unit

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
    
    local parts = Workspace:FindPartBoundsInRadius(playerPosition, 300)
    local filterList = {}
    
    for _, part in ipairs(parts) do
        if part.CanCollide and not part:IsDescendantOf(player.Character) then
            table.insert(filterList, part)
        end
    end
    
    raycastParams:AddFilter(player.Character)
    raycastParams.FilterList = filterList

    local rayResult = Workspace:Raycast(rayOrigin, rayDirection * 300, raycastParams)
    
    if rayResult then
        local hitDistance = (rayResult.Position - rayOrigin).Magnitude
        local enemyDistance = (enemyPosition - rayOrigin).Magnitude
        
        return hitDistance < enemyDistance
    end
    
    return false
end

local function FindClosestEnemy()
    local closest = nil
    local closestDistance = Config.MaxDistance

    for _, enemy in pairs(Players:GetPlayers()) do
        if enemy ~= player and enemy.Character then
            local enemyHRP = enemy.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = enemy.Character:FindFirstChild("Humanoid")
            
            if enemyHRP and humanoid and humanoid.Health > 0 then
                local distance = (player.Character:FindFirstChild("HumanoidRootPart").Position - enemyHRP.Position).Magnitude
                
                if distance < closestDistance and not IsEnemyBehindWall(enemyHRP.Position, player.Character:FindFirstChild("HumanoidRootPart").Position) then
                    closest = enemy
                    closestDistance = distance
                end
            end
        end
    end

    return closest
end

local function EnableThirdPerson()
    local camera = workspace.CurrentCamera

    RunService.RenderStepped:Connect(function()
        if Config.ThirdPerson and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                camera.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 2, Config.ThirdPersonDistance)
                camera.Focus = humanoidRootPart.CFrame + humanoidRootPart.CFrame.LookVector * 10
            end
        end
    end)
end

local function EnableESP()
    RunService.RenderStepped:Connect(function()
        if Config.VisualsEnabled or Config.NameESP or Config.HealthESP or Config.SkeletonESP then
            for _, enemy in pairs(Players:GetPlayers()) do
                if enemy ~= player and enemy.Character then
                    local humanoidRootPart = enemy.Character:FindFirstChild("HumanoidRootPart")
                    local head = enemy.Character:FindFirstChild("Head")
                    local humanoid = enemy.Character:FindFirstChild("Humanoid")
                    
                    if humanoidRootPart and head and humanoid then
                        if Config.VisualsEnabled or Config.NameESP or Config.HealthESP then
                            local existingBillboard = head:FindFirstChild("EnemyBillboard")
                            
                            if not existingBillboard then
                                local billboard = Instance.new("BillboardGui")
                                billboard.Name = "EnemyBillboard"
                                billboard.Parent = head
                                billboard.Size = UDim2.new(4, 0, 2, 0)
                                billboard.MaxDistance = 300

                                local textLabel = Instance.new("TextLabel")
                                textLabel.Parent = billboard
                                textLabel.BackgroundTransparency = 1
                                textLabel.TextSize = 14
                                textLabel.Font = Enum.Font.GothamBold
                            end

                            local billboard = head:FindFirstChild("EnemyBillboard")
                            if billboard then
                                local textLabel = billboard:FindFirstChildOfClass("TextLabel")
                                if textLabel then
                                    local text = ""
                                    if Config.NameESP then text = text .. enemy.Name .. "\n" end
                                    if Config.HealthESP then text = text .. "HP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth) end
                                    
                                    textLabel.Text = text
                                    textLabel.TextColor3 = humanoid.Health > humanoid.MaxHealth * 0.5 and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                                end
                            end
                        end

                        if Config.SkeletonESP then
                            local torso = enemy.Character:FindFirstChild("UpperTorso") or enemy.Character:FindFirstChild("Torso")
                            if torso then
                                local boneConnections = {
                                    {torso, humanoidRootPart},
                                    {head, torso},
                                }
                                
                                for _, connection in ipairs(boneConnections) do
                                    local part1, part2 = connection[1], connection[2]
                                    if part1 and part2 then
                                        local line = Instance.new("Part")
                                        line.Shape = Enum.PartType.Cylinder
                                        line.Size = Vector3.new(0.1, (part1.Position - part2.Position).Magnitude, 0.1)
                                        line.CFrame = CFrame.lookAt((part1.Position + part2.Position) / 2, part2.Position)
                                        line.CanCollide = false
                                        line.Color = Color3.fromRGB(0, 255, 255)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

local function AutoShoot()
    RunService.RenderStepped:Connect(function()
        if Config.AutoShoot and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            
            if humanoidRootPart then
                local target = FindClosestEnemy()
                
                if target and target.Character then
                    local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
                    if targetHRP then
                        humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, targetHRP.Position + Vector3.new(0, 0.5, 0))
                        
                        local args = {
                            [1] = targetHRP,
                            [2] = true
                        }
                        
                        if game:GetService("ReplicatedStorage"):FindFirstChild("Shoot") then
                            game:GetService("ReplicatedStorage").Shoot:FireServer(unpack(args))
                        end
                    end
                end
            end
        end
    end)
end

CreateMenu()
EnableThirdPerson()
EnableESP()
AutoShoot()

print("✓ One Tap Cheat v2.0 loaded successfully!")
