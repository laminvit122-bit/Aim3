-- script by DevScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DevScriptsAimGui"
screenGui.Parent = CoreGui

-- ЗАГРУЗКА
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(1, 0, 1, 0)
loadFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loadFrame.BackgroundTransparency = 0.5
loadFrame.Parent = screenGui

local loadText = Instance.new("TextLabel")
loadText.Size = UDim2.new(0, 200, 0, 50)
loadText.Position = UDim2.new(0.5, -100, 0.5, -25)
loadText.BackgroundTransparency = 1
loadText.Text = "LOADING..."
loadText.TextColor3 = Color3.fromRGB(255, 255, 255)
loadText.TextSize = 24
loadText.Font = Enum.Font.SourceSansBold
loadText.Parent = loadFrame

task.wait(3)
loadFrame:Destroy()

game.StarterGui:SetCore("SendNotification", {
    Title = "DevScripts",
    Text = "script by DevScripts",
    Duration = 3
})

-- КНОПКА
local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 100, 0, 50)
button.Position = UDim2.new(0.1, 0, 0.1, 0)
button.BackgroundColor3 = Color3.fromRGB(0, 0, 255)
button.Text = "AIM"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 18
button.Font = Enum.Font.SourceSansBold
button.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = button

local aimEnabled = false
local dragging = false
local dragInput, dragStart, startPos

button.MouseButton1Click:Connect(function()
    aimEnabled = not aimEnabled
    if aimEnabled then
        button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        button.Text = "ON"
        game.StarterGui:SetCore("SendNotification", {
            Title = "Aim Assist",
            Text = "ON ✅",
            Duration = 1
        })
    else
        button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        button.Text = "OFF"
        game.StarterGui:SetCore("SendNotification", {
            Title = "Aim Assist",
            Text = "OFF ❌",
            Duration = 1
        })
    end
end)

-- ПЕРЕТАСКИВАНИЕ
button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = button.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        button.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ПОИСК БЛИЖАЙШЕГО ИГРОКА (упрощённый, без mouse)
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = 100
    
    if not localPlayer.Character or not localPlayer.Character:FindFirstChild("Head") then
        return nil
    end
    
    local myPos = localPlayer.Character.Head.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local rootPart = player.Character.HumanoidRootPart
            local dist = (rootPart.Position - myPos).Magnitude
            
            if dist < shortestDistance then
                shortestDistance = dist
                closestPlayer = player
            end
        end
    end

    return closestPlayer
end

-- ОСНОВНОЙ ЦИКЛ
RunService.RenderStepped:Connect(function()
    if aimEnabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetPos = target.Character.Head.Position
            -- Плавное наведение
            camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, targetPos), 0.25)
        end
    end
end)
