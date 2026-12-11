-- ABYSS // THRAGG FLY
-- LocalScript for YOUR OWN Roblox experience.
-- Place in StarterPlayer > StarterPlayerScripts.
-- Automatically detects R6 or R15 and applies a matching procedural flight pose.
-- This is not an executor script and is not intended to modify games you do not own.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local flying = false
local speed = 75
local vertical = 0
local held = {W=false, A=false, S=false, D=false}
local character, humanoid, root, attachment, velocity, orientation
local rigType = "Unknown"
local motors = {}
local renderConnection
local heartbeatConnection

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "AbyssThraggFly",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local toggle = make("TextButton", {
    Name = "OpenButton",
    Size = UDim2.fromOffset(46, 46),
    Position = UDim2.new(0, 18, 0.5, -23),
    BackgroundColor3 = Color3.fromRGB(18, 18, 20),
    Text = "A",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = true
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
make("UIStroke", {Color = Color3.fromRGB(190, 25, 35), Thickness = 2}, toggle)

local panel = make("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(245, 190),
    Position = UDim2.new(0, 74, 0.5, -95),
    BackgroundColor3 = Color3.fromRGB(13, 13, 15),
    Visible = false
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
make("UIStroke", {Color = Color3.fromRGB(190, 25, 35), Thickness = 1.5}, panel)

local title = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1,
    Text = "ABYSS  /  THRAGG FLY",
    TextColor3 = Color3.fromRGB(245, 245, 245),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 14
}, panel)

local rigLabel = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 42),
    BackgroundTransparency = 1,
    Text = "Rig: detecting...",
    TextColor3 = Color3.fromRGB(175, 175, 180),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 11
}, panel)

local flyButton = make("TextButton", {
    Size = UDim2.new(1, -24, 0, 36),
    Position = UDim2.fromOffset(12, 68),
    BackgroundColor3 = Color3.fromRGB(115, 20, 29),
    Text = "ENABLE FLIGHT",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, flyButton)

local speedLabel = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 22),
    Position = UDim2.fromOffset(12, 112),
    BackgroundTransparency = 1,
    Text = "Flight speed: 75",
    TextColor3 = Color3.fromRGB(225, 225, 225),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 12
}, panel)

local slower = make("TextButton", {
    Size = UDim2.fromOffset(100, 30),
    Position = UDim2.fromOffset(12, 145),
    BackgroundColor3 = Color3.fromRGB(35, 35, 39),
    Text = "SLOWER",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, slower)

local faster = make("TextButton", {
    Size = UDim2.fromOffset(100, 30),
    Position = UDim2.fromOffset(133, 145),
    BackgroundColor3 = Color3.fromRGB(35, 35, 39),
    Text = "FASTER",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, faster)

toggle.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

slower.MouseButton1Click:Connect(function()
    speed = math.max(25, speed - 10)
    speedLabel.Text = "Flight speed: " .. speed
end)

faster.MouseButton1Click:Connect(function()
    speed = math.min(150, speed + 10)
    speedLabel.Text = "Flight speed: " .. speed
end)

local function collectMotors()
    motors = {}
    if not character then return end
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("Motor6D") then
            motors[obj.Name] = obj
        end
    end
end

local function setMotor(name, cf)
    local motor = motors[name]
    if motor then motor.Transform = cf end
end

local function applyThraggPose()
    -- Strong forward-flight pose. Joint names differ between R6 and R15;
    -- the same pose is adapted after detecting Humanoid.RigType.
    local t = os.clock()
    local bob = math.sin(t * 7) * math.rad(2)
    if rigType == "R6" then
        setMotor("Right Shoulder", CFrame.Angles(math.rad(-105) + bob, 0, math.rad(12)))
        setMotor("Left Shoulder", CFrame.Angles(math.rad(-105) - bob, 0, math.rad(-12)))
        setMotor("Right Hip", CFrame.Angles(math.rad(18), 0, math.rad(4)))
        setMotor("Left Hip", CFrame.Angles(math.rad(18), 0, math.rad(-4)))
        setMotor("Neck", CFrame.Angles(math.rad(-12), 0, 0))
    else
        setMotor("RightShoulder", CFrame.Angles(math.rad(-100) + bob, 0, math.rad(10)))
        setMotor("LeftShoulder", CFrame.Angles(math.rad(-100) - bob, 0, math.rad(-10)))
        setMotor("RightElbow", CFrame.Angles(math.rad(-18), 0, 0))
        setMotor("LeftElbow", CFrame.Angles(math.rad(-18), 0, 0))
        setMotor("RightHip", CFrame.Angles(math.rad(15), 0, math.rad(3)))
        setMotor("LeftHip", CFrame.Angles(math.rad(15), 0, math.rad(-3)))
        setMotor("Neck", CFrame.Angles(math.rad(-10), 0, 0))
    end
end

local function resetPose()
    for _, motor in pairs(motors) do
        if motor and motor.Parent then motor.Transform = CFrame.new() end
    end
end

local function stopFlight()
    flying = false
    flyButton.Text = "ENABLE FLIGHT"
    flyButton.BackgroundColor3 = Color3.fromRGB(115, 20, 29)
    if renderConnection then renderConnection:Disconnect(); renderConnection = nil end
    if heartbeatConnection then heartbeatConnection:Disconnect(); heartbeatConnection = nil end
    if velocity then velocity:Destroy(); velocity = nil end
    if orientation then orientation:Destroy(); orientation = nil end
    if attachment then attachment:Destroy(); attachment = nil end
    resetPose()
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function startFlight()
    if not character or not humanoid or not root or humanoid.Health <= 0 then return end
    stopFlight()
    flying = true
    flyButton.Text = "DISABLE FLIGHT"
    flyButton.BackgroundColor3 = Color3.fromRGB(35, 125, 65)
    humanoid.AutoRotate = false
    humanoid.PlatformStand = true

    attachment = Instance.new("Attachment")
    attachment.Name = "AbyssFlyAttachment"
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Name = "AbyssFlyVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.VectorVelocity = Vector3.zero
    velocity.MaxForce = math.huge
    velocity.Parent = root

    orientation = Instance.new("AlignOrientation")
    orientation.Name = "AbyssFlyOrientation"
    orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    orientation.Attachment0 = attachment
    orientation.Responsiveness = 18
    orientation.MaxTorque = math.huge
    orientation.Parent = root

    renderConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root or not root.Parent then return end
        applyThraggPose()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local direction = Vector3.zero
        if held.W then direction += camera.CFrame.LookVector end
        if held.S then direction -= camera.CFrame.LookVector end
        if held.D then direction += camera.CFrame.RightVector end
        if held.A then direction -= camera.CFrame.RightVector end
        if direction.Magnitude > 0 then direction = direction.Unit end
        local upDown = (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0)
            - (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
        velocity.VectorVelocity = direction * speed + Vector3.new(0, upDown * speed, 0)
        local look = camera.CFrame.LookVector
        local flatLook = Vector3.new(look.X, math.max(-0.25, look.Y), look.Z)
        if flatLook.Magnitude > 0.01 then
            orientation.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
        end
    end)
end

flyButton.MouseButton1Click:Connect(function()
    if flying then stopFlight() else startFlight() end
end)

local function bindCharacter(char)
    if flying then stopFlight() end
    character = char
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
    rigType = humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
    rigLabel.Text = "Rig detected: " .. rigType .. "  |  pose auto-matched"
    collectMotors()
    humanoid.Died:Connect(stopFlight)
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then bindCharacter(player.Character) end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.W then held.W = true end
    if input.KeyCode == Enum.KeyCode.A then held.A = true end
    if input.KeyCode == Enum.KeyCode.S then held.S = true end
    if input.KeyCode == Enum.KeyCode.D then held.D = true end
    if input.KeyCode == Enum.KeyCode.F then
        if flying then stopFlight() else startFlight() end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then held.W = false end
    if input.KeyCode == Enum.KeyCode.A then held.A = false end
    if input.KeyCode == Enum.KeyCode.S then held.S = false end
    if input.KeyCode == Enum.KeyCode.D then held.D = false end
end)

-- Hotkey: F toggles flight. Space rises; LeftCtrl descends.
