--[[
    ABYSS // PERSONAL CONTROLS
    Roblox Studio LocalScript for YOUR OWN experience.
    Place in: StarterPlayer > StarterPlayerScripts
    This is a normal LocalScript; it does not use executors, HttpGet, or loadstring.

    Note: WalkSpeed and jump settings here are client-side convenience controls.
    For secure game-wide admin controls, validate requests on the server.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local MIN_SPEED, MAX_SPEED = 8, 40
local MIN_JUMP, MAX_JUMP = 25, 100

local oldGui = playerGui:FindFirstChild("AbyssPersonalControls")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AbyssPersonalControls"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local red = Color3.fromRGB(210, 35, 45)
local panel = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(300, 250),
    Position = UDim2.new(0.5, -150, 0.5, -125),
    BackgroundColor3 = Color3.fromRGB(15, 15, 18),
    BorderSizePixel = 0,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
make("UIStroke", {Color = red, Thickness = 1.5, Transparency = 0.15}, panel)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(25, 25, 29),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, top)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -10),
    Size = UDim2.new(1, 0, 0, 10),
    BackgroundColor3 = top.BackgroundColor3,
    BorderSizePixel = 0,
}, top)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -55, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "A B Y S S   //   CONTROLS",
    TextColor3 = Color3.fromRGB(245, 245, 245),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -36, 0, 7),
    BackgroundColor3 = Color3.fromRGB(65, 20, 25),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    BorderSizePixel = 0,
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, close)

local function getHumanoid()
    local character = player.Character or player.CharacterAdded:Wait()
    return character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid")
end

local function addControl(labelText, y, initialValue, minValue, maxValue, apply)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, y),
        Size = UDim2.new(1, -32, 0, 22),
        Font = Enum.Font.GothamSemibold,
        Text = labelText,
        TextColor3 = Color3.fromRGB(230, 230, 235),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, panel)

    local box = make("TextBox", {
        Position = UDim2.fromOffset(16, y + 27),
        Size = UDim2.new(1, -32, 0, 34),
        BackgroundColor3 = Color3.fromRGB(32, 32, 37),
        Text = tostring(initialValue),
        PlaceholderText = tostring(minValue) .. " - " .. tostring(maxValue),
        TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = Color3.fromRGB(130, 130, 140),
        Font = Enum.Font.Gotham,
        TextSize = 14,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, box)

    local function submit()
        local value = tonumber(box.Text)
        if not value then
            box.Text = tostring(initialValue)
            return
        end
        value = math.clamp(math.floor(value), minValue, maxValue)
        box.Text = tostring(value)
        apply(value)
    end

    box.FocusLost:Connect(submit)
    return box
end

local speedBox = addControl("WALK SPEED", 58, DEFAULT_SPEED, MIN_SPEED, MAX_SPEED, function(value)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.WalkSpeed = value end
end)

local jumpBox = addControl("JUMP POWER", 132, DEFAULT_JUMP, MIN_JUMP, MAX_JUMP, function(value)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = value
    end
end)

local reset = make("TextButton", {
    Position = UDim2.fromOffset(16, 204),
    Size = UDim2.new(1, -32, 0, 32),
    BackgroundColor3 = Color3.fromRGB(115, 25, 32),
    Text = "RESET DEFAULTS",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, reset)

local toggle = make("TextButton", {
    Name = "AbyssToggle",
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    Text = "A",
    TextColor3 = red,
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
make("UIStroke", {Color = red, Thickness = 2}, toggle)

local function setOpen(open)
    panel.Visible = open
end

toggle.Activated:Connect(function()
    setOpen(not panel.Visible)
end)
close.Activated:Connect(function()
    setOpen(false)
end)

reset.Activated:Connect(function()
    speedBox.Text = tostring(DEFAULT_SPEED)
    jumpBox.Text = tostring(DEFAULT_JUMP)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = DEFAULT_SPEED
        humanoid.UseJumpPower = true
        humanoid.JumpPower = DEFAULT_JUMP
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
        setOpen(not panel.Visible)
    end
end)

-- Make the window draggable.
local dragging = false
local dragStart, startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.WalkSpeed = tonumber(speedBox.Text) or DEFAULT_SPEED
        humanoid.JumpPower = tonumber(jumpBox.Text) or DEFAULT_JUMP
    end
end)
