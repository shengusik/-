local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local aimbot = false
local fpsBoost = false
local gathering = false
local killAura = false
local flying = false

local flySpeed = 65
local bodyVelocity
local bodyGyro

-- GUI
local gui = Instance.new("ScreenGui")
gui.Parent = game.CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0,260,0,340)
main.Position = UDim2.new(0.05,0,0.2,0)
main.BackgroundColor3 = Color3.fromRGB(18,18,18)
main.Parent = gui
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0,16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,45)
title.BackgroundTransparency = 1
title.Text = "Knight Hub"
title.Font = Enum.Font.GothamBold
title.TextSize = 24
title.TextColor3 = Color3.fromRGB(120,120,255)
title.Parent = main

local function createButton(text,y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85,0,0,38)
    btn.Position = UDim2.new(0.075,0,y,0)
    btn.BackgroundColor3 = Color3.fromRGB(28,28,28)
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 17
    btn.Parent = main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,12)
    return btn
end

local aimbotBtn = createButton("🎯 Aimbot OFF",0.18)
local fpsBtn = createButton("⚡ FPS Boost OFF",0.33)
local gatherBtn = createButton("🧲 Gather OFF",0.48)
local auraBtn = createButton("💀 Kill Aura OFF",0.63)
local flyBtn = createButton("🕊 Fly OFF",0.78)

-- Aimbot
local function getClosestZombie()
    local closest
    local shortest = math.huge

    for _,v in pairs(workspace:GetDescendants()) do
        if v:FindFirstChild("Humanoid")
        and v:FindFirstChild("HumanoidRootPart")
        and v ~= LocalPlayer.Character
        and v.Humanoid.Health > 0 then

            local dist = (v.HumanoidRootPart.Position - Camera.CFrame.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closest = v.HumanoidRootPart
            end
        end
    end

    return closest
end

RunService.RenderStepped:Connect(function()
    if aimbot then
        local target = getClosestZombie()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- FIXED GATHER
local function gatherZombies()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local myPos = char.HumanoidRootPart.Position

    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model")
        and v:FindFirstChild("Humanoid")
        and v:FindFirstChild("HumanoidRootPart")
        and v ~= char
        and v.Humanoid.Health > 0 then

            v.HumanoidRootPart.CFrame = CFrame.new(myPos + Vector3.new(math.random(-3,3),0,math.random(-3,3)))
        end
    end
end

-- Kill Aura
local function auraLoop()
    while killAura do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _,v in pairs(workspace:GetDescendants()) do
                if v:FindFirstChild("Humanoid")
                and v:FindFirstChild("HumanoidRootPart")
                and v ~= char
                and v.Humanoid.Health > 0 then

                    local dist = (v.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                    if dist <= 18 then
                        v.Humanoid.Health = 0
                    end
                end
            end
        end
        task.wait(0.1)
    end
end

-- BUTTONS
aimbotBtn.MouseButton1Click:Connect(function()
    aimbot = not aimbot
    aimbotBtn.Text = aimbot and "🎯 Aimbot ON" or "🎯 Aimbot OFF"
end)

fpsBtn.MouseButton1Click:Connect(function()
    fpsBoost = not fpsBoost

    if fpsBoost then
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end

    fpsBtn.Text = fpsBoost and "⚡ FPS Boost ON" or "⚡ FPS Boost OFF"
end)

gatherBtn.MouseButton1Click:Connect(function()
    gathering = not gathering
    gatherBtn.Text = gathering and "🧲 Gather ON" or "🧲 Gather OFF"

    if gathering then
        task.spawn(function()
            while gathering do
                gatherZombies()
                task.wait(0.1)
            end
        end)
    end
end)

auraBtn.MouseButton1Click:Connect(function()
    killAura = not killAura
    auraBtn.Text = killAura and "💀 Kill Aura ON" or "💀 Kill Aura OFF"

    if killAura then
        task.spawn(auraLoop)
    end
end)

-- MOBILE FLY
flyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    flyBtn.Text = flying and "🕊 Fly ON" or "🕊 Fly OFF"

    local char = LocalPlayer.Character
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")

    if flying then
        hum.PlatformStand = true

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Parent = hrp

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bodyGyro.Parent = hrp

        task.spawn(function()
            while flying do
                local moveDir = Camera.CFrame.LookVector * flySpeed

                if hum.MoveDirection.Magnitude == 0 then
                    moveDir = Vector3.zero
                end

                if hum.Jump then
                    moveDir += Vector3.new(0, flySpeed, 0)
                end

                bodyVelocity.Velocity = moveDir
                bodyGyro.CFrame = Camera.CFrame

                task.wait()
            end
        end)

    else
        hum.PlatformStand = false

        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end)
