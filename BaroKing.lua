-- BARO KING - Fruit ESP
-- For Roblox Studio experiences you own or are authorized to edit.
-- Install this code as a ModuleScript named "BaroKing" in ReplicatedStorage.
-- Start it from a LocalScript in StarterPlayerScripts with:
-- require(game:GetService("ReplicatedStorage"):WaitForChild("BaroKing")).Start()

local BaroKing = {}

function BaroKing.Start()
    local Players = game:GetService("Players")
    local CollectionService = game:GetService("CollectionService")
    local RunService = game:GetService("RunService")

    local player = Players.LocalPlayer
    if not player then
        warn("Baro King must be started on the client.")
        return
    end

    local playerGui = player:WaitForChild("PlayerGui")
    local oldGui = playerGui:FindFirstChild("BaroKing")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BaroKing"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.fromOffset(250, 180)
    main.Position = UDim2.new(0.5, -125, 0.5, -90)
    main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    main.BorderSizePixel = 0
    main.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 12)
    mainCorner.Parent = main

    local logo = Instance.new("TextLabel")
    logo.Name = "Logo"
    logo.Size = UDim2.fromOffset(46, 46)
    logo.Position = UDim2.fromOffset(12, 10)
    logo.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    logo.Text = "BA"
    logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    logo.Font = Enum.Font.GothamBold
    logo.TextSize = 22
    logo.Parent = main

    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(0, 9)
    logoCorner.Parent = logo

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -82, 0, 46)
    title.Position = UDim2.fromOffset(68, 10)
    title.BackgroundTransparency = 1
    title.Text = "BARO KING"
    title.TextColor3 = Color3.fromRGB(245, 245, 235)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 19
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = main

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -24, 0, 1)
    divider.Position = UDim2.fromOffset(12, 64)
    divider.BackgroundColor3 = Color3.fromRGB(90, 90, 85)
    divider.BorderSizePixel = 0
    divider.Parent = main

    local espButton = Instance.new("TextButton")
    espButton.Name = "FruitESPButton"
    espButton.Size = UDim2.new(1, -24, 0, 42)
    espButton.Position = UDim2.fromOffset(12, 78)
    espButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    espButton.Text = "FRUIT ESP: OFF"
    espButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    espButton.Font = Enum.Font.GothamBold
    espButton.TextSize = 14
    espButton.Parent = main

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 8)
    buttonCorner.Parent = espButton

    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.Size = UDim2.new(1, -24, 0, 24)
    status.Position = UDim2.fromOffset(12, 128)
    status.BackgroundTransparency = 1
    status.Text = "Status: Disabled"
    status.TextColor3 = Color3.fromRGB(220, 220, 210)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.Parent = main

    local closeButton = Instance.new("TextButton")
    closeButton.Name = "Close"
    closeButton.Size = UDim2.fromOffset(25, 25)
    closeButton.Position = UDim2.new(1, -34, 0, 17)
    closeButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 13
    closeButton.Parent = main

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeButton

    local enabled = false
    local marked = {}
    local connections = {}
    local scanTimer = 0

    local function getAdornee(object)
        if object:IsA("BasePart") then
            return object
        elseif object:IsA("Model") then
            return object.PrimaryPart or object:FindFirstChildWhichIsA("BasePart", true)
        end
        return nil
    end

    local function isFruit(object)
        if CollectionService:HasTag(object, "Fruit") then
            return true
        end
        local lowerName = string.lower(object.Name)
        return string.find(lowerName, "fruit", 1, true) ~= nil
    end

    local function removeMark(object)
        local data = marked[object]
        if not data then return end
        if data.highlight then data.highlight:Destroy() end
        if data.billboard then data.billboard:Destroy() end
        marked[object] = nil
    end

    local function addMark(object)
        if marked[object] or not isFruit(object) then return end
        if not (object:IsA("BasePart") or object:IsA("Model")) then return end

        local adornee = getAdornee(object)
        if not adornee then return end

        local highlight = Instance.new("Highlight")
        highlight.Name = "BaroKingFruitHighlight"
        highlight.Adornee = object
        highlight.FillColor = Color3.fromRGB(245, 245, 235)
        highlight.OutlineColor = Color3.fromRGB(15, 15, 15)
        highlight.FillTransparency = 0.65
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = object

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "BaroKingFruitLabel"
        billboard.Adornee = adornee
        billboard.Size = UDim2.fromOffset(170, 38)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = screenGui

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.GothamBold
        label.TextSize = 13
        label.Parent = billboard

        marked[object] = {
            highlight = highlight,
            billboard = billboard,
            label = label,
            adornee = adornee
        }
    end

    local function clearMarks()
        for object in pairs(marked) do
            removeMark(object)
        end
    end

    local function scan()
        for _, object in ipairs(workspace:GetDescendants()) do
            if isFruit(object) then
                addMark(object)
            end
        end
    end

    espButton.MouseButton1Click:Connect(function()
        enabled = not enabled
        espButton.Text = enabled and "FRUIT ESP: ON" or "FRUIT ESP: OFF"
        status.Text = enabled and "Status: Enabled" or "Status: Disabled"

        if enabled then
            scan()
        else
            clearMarks()
        end
    end)

    connections.heartbeat = RunService.Heartbeat:Connect(function(deltaTime)
        if not enabled then return end
        scanTimer += deltaTime

        if scanTimer >= 1 then
            scanTimer = 0
            scan()
        end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        for object, data in pairs(marked) do
            if not object.Parent or not data.adornee or not data.adornee.Parent then
                removeMark(object)
            elseif root then
                local distance = (root.Position - data.adornee.Position).Magnitude
                data.label.Text = string.format("%s  [%dm]", object.Name, math.floor(distance + 0.5))
            else
                data.label.Text = object.Name
            end
        end
    end)

    closeButton.MouseButton1Click:Connect(function()
        enabled = false
        clearMarks()
        for _, connection in pairs(connections) do
            connection:Disconnect()
        end
        screenGui:Destroy()
    end)

    return {
        SetESP = function(value)
            enabled = value == true
            espButton.Text = enabled and "FRUIT ESP: ON" or "FRUIT ESP: OFF"
            status.Text = enabled and "Status: Enabled" or "Status: Disabled"
            if enabled then scan() else clearMarks() end
        end,
        Destroy = function()
            enabled = false
            clearMarks()
            for _, connection in pairs(connections) do
                connection:Disconnect()
            end
            screenGui:Destroy()
        end
    }
end

return BaroKing
