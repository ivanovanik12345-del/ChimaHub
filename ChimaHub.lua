
-- CHIMAHUB | WINTER PREMIUM
-- LocalScript
-- StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local SPEED = 250
local FARM_ENABLED = false
local currentTarget = nil
local connection = nil
local visited = {}

local GOLD = Color3.fromRGB(255, 196, 80)
local DARK = Color3.fromRGB(15, 22, 42)
local PANEL = Color3.fromRGB(24, 34, 58)
local WHITE = Color3.fromRGB(255, 245, 225)
local RED = Color3.fromRGB(190, 48, 55)
local GREEN = Color3.fromRGB(55, 190, 125)

local Screen = Instance.new("ScreenGui")
Screen.Name = "ChimaHub"
Screen.ResetOnSpawn = false
Screen.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(360, 410)
Main.Position = UDim2.new(0.5, -180, 0.5, -205)
Main.BackgroundColor3 = DARK
Main.BorderSizePixel = 0
Main.Parent = Screen

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 20)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = GOLD
Stroke.Thickness = 2

local Gradient = Instance.new("UIGradient", Main)
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 43, 72)),
    ColorSequenceKeypoint.new(1, DARK)
})
Gradient.Rotation = 90

-- HEADER

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 90)
Header.BackgroundColor3 = RED
Header.BorderSizePixel = 0
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 18)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 0, 38)
Title.Position = UDim2.fromOffset(15, 10)
Title.BackgroundTransparency = 1
Title.Text = "❄ CHIMAHUB"
Title.TextColor3 = WHITE
Title.TextSize = 25
Title.Font = Enum.Font.GothamBlack
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, -20, 0, 25)
Subtitle.Position = UDim2.fromOffset(10, 49)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "PREMIUM COIN FARM"
Subtitle.TextColor3 = GOLD
Subtitle.TextSize = 12
Subtitle.Font = Enum.Font.GothamBold
Subtitle.Parent = Header

-- DRAG

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- BUTTONS

local function createButton(name, text, y, color)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -40, 0, 48)
    button.Position = UDim2.fromOffset(20, y)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = WHITE
    button.TextSize = 16
    button.Font = Enum.Font.GothamBold
    button.Parent = Main

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 12)

    local stroke = Instance.new("UIStroke", button)
    stroke.Color = GOLD
    stroke.Transparency = 0.45

    return button
end

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -40, 0, 30)
Status.Position = UDim2.fromOffset(20, 105)
Status.BackgroundTransparency = 1
Status.Text = "STATUS: OFFLINE"
Status.TextColor3 = RED
Status.TextSize = 15
Status.Font = Enum.Font.GothamBold
Status.Parent = Main

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, -40, 0, 30)
SpeedLabel.Position = UDim2.fromOffset(20, 150)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "⚡ SPEED: " .. SPEED
SpeedLabel.TextColor3 = GOLD
SpeedLabel.TextSize = 17
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.Parent = Main

local Minus = createButton("Minus", "− DECREASE SPEED", 185, PANEL)
local Plus = createButton("Plus", "+ INCREASE SPEED", 242, PANEL)
local FarmButton = createButton("Farm", "▶ START AUTO FARM", 299, GREEN)
local HomeButton = createButton("Home", "⌂ RETURN TO SPAWN", 356, RED)

-- CHARACTER

local function getRoot()
    local character = Player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

-- COIN SEARCH

local function findNearestCoin()
    local root = getRoot()
    if not root then return nil end

    local nearest
    local shortest = math.huge

    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("BasePart")
        and object.Name == "Coin_Server"
        and object:GetAttribute("Claimed") ~= true then

            if not visited[object]
            or os.clock() > visited[object] then

                local distance =
                    (object.Position - root.Position).Magnitude

                if distance < shortest then
                    shortest = distance
                    nearest = object
                end
            end
        end
    end

    return nearest
end

-- FARM CONTROL

local function stopFarm()
    FARM_ENABLED = false
    currentTarget = nil

    if connection then
        connection:Disconnect()
        connection = nil
    end

    Status.Text = "STATUS: OFFLINE"
    Status.TextColor3 = RED
    FarmButton.Text = "▶ START AUTO FARM"
    FarmButton.BackgroundColor3 = GREEN
end

local function startFarm()
    if FARM_ENABLED then return end

    FARM_ENABLED = true
    Status.Text = "STATUS: FARMING"
    Status.TextColor3 = GREEN
    FarmButton.Text = "■ STOP AUTO FARM"
    FarmButton.BackgroundColor3 = RED

    connection = RunService.Heartbeat:Connect(function(dt)
        local root = getRoot()
        if not root then return end

        if not currentTarget
        or not currentTarget.Parent
        or currentTarget:GetAttribute("Claimed") then
            currentTarget = findNearestCoin()
        end

        if not currentTarget then
            Status.Text = "STATUS: SEARCHING..."
            return
        end

        local destination =
            currentTarget.Position + Vector3.new(0, 3, 0)

        local offset = destination - root.Position
        local distance = offset.Magnitude

        if distance <= 4 then
            visited[currentTarget] = os.clock() + 3
            currentTarget = nil
            return
        end

        local step = math.min(SPEED * dt, distance)
        local position = root.Position + offset.Unit * step

        root.CFrame = CFrame.new(position) * root.CFrame.Rotation
        Status.Text = "STATUS: FLYING TO COIN"
    end)
end

FarmButton.MouseButton1Click:Connect(function()
    if FARM_ENABLED then
        stopFarm()
    else
        startFarm()
    end
end)

Plus.MouseButton1Click:Connect(function()
    SPEED = math.clamp(SPEED + 25, 50, 500)
    SpeedLabel.Text = "⚡ SPEED: " .. SPEED
end)

Minus.MouseButton1Click:Connect(function()
    SPEED = math.clamp(SPEED - 25, 50, 500)
    SpeedLabel.Text = "⚡ SPEED: " .. SPEED
end)

HomeButton.MouseButton1Click:Connect(function()
    local root = getRoot()
    local spawn = workspace:FindFirstChildWhichIsA(
        "SpawnLocation", true
    )

    if root and spawn then
        stopFarm()
        root.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
    end
end)

Player.CharacterAdded:Connect(function()
    currentTarget = nil
end)

-- MINIMIZE

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(30, 30)
Minimize.Position = UDim2.new(1, -38, 0, 8)
Minimize.BackgroundColor3 = GOLD
Minimize.Text = "−"
Minimize.TextColor3 = DARK
Minimize.Font = Enum.Font.GothamBlack
Minimize.TextSize = 20
Minimize.Parent = Header

local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(360, 90)
        or UDim2.fromOffset(360, 410)

    Minimize.Text = minimized and "+" or "−"
end)

print("❄ ChimaHub loaded successfully!")
