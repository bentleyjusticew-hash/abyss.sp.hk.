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

local red = Color3.fromRGB(255, 132, 35) -- Abyss orange accent
local panel = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(900, 560),
    Position = UDim2.new(0.5, -450, 0.5, -280),
    BackgroundColor3 = Color3.fromRGB(13, 14, 17),
    BorderSizePixel = 0,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
make("UIStroke", {Color = red, Thickness = 1.6, Transparency = 0.08}, panel)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 26, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 14))
    }),
    Rotation = 90
}, panel)
make("Frame", {
    Name = "TopAccent",
    Size = UDim2.new(1, -24, 0, 3),
    Position = UDim2.fromOffset(12, 43),
    BackgroundColor3 = red,
    BorderSizePixel = 0,
}, panel)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(28, 25, 22),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, top)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 34, 25)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(23, 23, 26))
    }),
    Rotation = 0
}, top)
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
    Text = "A B Y S S   //   PERSONAL CLIENT",
    TextColor3 = Color3.fromRGB(245, 245, 245),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -36, 0, 7),
    BackgroundColor3 = Color3.fromRGB(75, 39, 19),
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
        Size = UDim2.fromOffset(350, 22),
        Font = Enum.Font.GothamSemibold,
        Text = labelText,
        TextColor3 = Color3.fromRGB(230, 230, 235),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, panel)

    local box = make("TextBox", {
        Position = UDim2.fromOffset(16, y + 27),
        Size = UDim2.fromOffset(350, 34),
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

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 49),
    Size = UDim2.fromOffset(350, 17),
    Font = Enum.Font.GothamBold,
    Text = "MOVEMENT SETTINGS",
    TextColor3 = Color3.fromRGB(255, 153, 74),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local speedBox = addControl("WALK SPEED", 72, DEFAULT_SPEED, MIN_SPEED, MAX_SPEED, function(value)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.WalkSpeed = value end
end)

local jumpBox = addControl("JUMP POWER", 146, DEFAULT_JUMP, MIN_JUMP, MAX_JUMP, function(value)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = value
    end
end)

local reset = make("TextButton", {
    Position = UDim2.fromOffset(16, 390),
    Size = UDim2.fromOffset(350, 32),
    BackgroundColor3 = Color3.fromRGB(178, 83, 25),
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
    BackgroundColor3 = Color3.fromRGB(24, 21, 18),
    Text = "A",
    TextColor3 = red,
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
make("UIStroke", {Color = red, Thickness = 2}, toggle)
make("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(38, 29, 22), Color3.fromRGB(13, 14, 17)),
    Rotation = 45
}, toggle)
local toggleTip = make("TextLabel", {
    BackgroundColor3 = Color3.fromRGB(18, 18, 21),
    BackgroundTransparency = 0.05,
    Position = UDim2.new(0, 74, 0.5, -13),
    Size = UDim2.fromOffset(112, 26),
    Font = Enum.Font.GothamBold,
    Text = "ABYSS CLIENT",
    TextColor3 = Color3.fromRGB(255, 157, 76),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Center,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, toggleTip)
make("UIStroke", {Color = Color3.fromRGB(112, 64, 34), Thickness = 1}, toggleTip)

local function setOpen(open)
    panel.Visible = open
    toggleTip.Visible = not open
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


-- ABYSS MOVEMENT EXTRAS // local-player controls for your own experience.
local extrasHeader = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 426),
    Size = UDim2.fromOffset(350, 18),
    Font = Enum.Font.GothamBold,
    Text = "EXTRA MOVEMENT",
    TextColor3 = red,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local noclipEnabled = false
local infiniteJumpEnabled = false
local dashEnabled = false
local sprintEnabled = false
local noclipOriginal = {}
local noclipConnection
local dashReady = true

local function extraButton(label, x, y, callback)
    local button = make("TextButton", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(170, 30),
        BackgroundColor3 = Color3.fromRGB(55, 39, 28),
        Text = label,
        TextColor3 = Color3.fromRGB(245, 245, 245),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, button)
    button.Activated:Connect(callback)
    return button
end

local function updateExtraButton(button, label, enabled)
    button.Text = label .. (enabled and "  [ON]" or "  [OFF]")
    button.BackgroundColor3 = enabled and Color3.fromRGB(145, 76, 29) or Color3.fromRGB(55, 39, 28)
end

local function setNoclip(enabled)
    noclipEnabled = enabled
    if not enabled then
        for part, original in pairs(noclipOriginal) do
            if part and part.Parent then part.CanCollide = original end
        end
        table.clear(noclipOriginal)
    end
end

noclipConnection = RunService.Stepped:Connect(function()
    if not noclipEnabled then return end
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if noclipOriginal[part] == nil then noclipOriginal[part] = part.CanCollide end
            part.CanCollide = false
        end
    end
end)

local noclipButton = extraButton("NOCLIP  [OFF]", 16, 448, function()
    setNoclip(not noclipEnabled)
    updateExtraButton(noclipButton, "NOCLIP", noclipEnabled)
end)

local infiniteJumpButton = extraButton("INFINITE JUMP  [OFF]", 196, 448, function()
    infiniteJumpEnabled = not infiniteJumpEnabled
    updateExtraButton(infiniteJumpButton, "INFINITE JUMP", infiniteJumpEnabled)
end)

local dashButton = extraButton("DASH  [Q]  [OFF]", 16, 486, function()
    dashEnabled = not dashEnabled
    updateExtraButton(dashButton, "DASH  [Q]", dashEnabled)
end)

local sprintButton = extraButton("SPRINT  [SHIFT]  [OFF]", 196, 486, function()
    sprintEnabled = not sprintEnabled
    updateExtraButton(sprintButton, "SPRINT  [SHIFT]", sprintEnabled)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = sprintEnabled and 24 or (tonumber(speedBox.Text) or DEFAULT_SPEED)
    end
end)

UserInputService.JumpRequest:Connect(function()
    if not infiniteJumpEnabled then return end
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        if sprintEnabled then
            local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid.WalkSpeed = 24 end
        end
    elseif input.KeyCode == Enum.KeyCode.Q and dashEnabled and dashReady then
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local camera = workspace.CurrentCamera
        if root and camera then
            dashReady = false
            local look = camera.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.01 then
                root.AssemblyLinearVelocity = flat.Unit * 82 + Vector3.new(0, math.max(root.AssemblyLinearVelocity.Y, 8), 0)
            end
            task.delay(1.1, function() dashReady = true end)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        if sprintEnabled then
            local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid.WalkSpeed = tonumber(speedBox.Text) or DEFAULT_SPEED end
        end
    end
end)

player.CharacterAdded:Connect(function()
    table.clear(noclipOriginal)
end)

-- THRAGG FLY // integrated into the main Abyss panel.
-- Automatically detects R6/R15 and adapts the flight pose.
local RunService = game:GetService("RunService")
local flySpeed = 75
local flying = false
local flyCharacter, flyHumanoid, flyRoot, flyAttachment, flyVelocity, flyOrientation
local flyRig = "Unknown"
local flyMotors = {}
local flyRenderConnection
local flyHeld = {W=false, A=false, S=false, D=false}

local flyTitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 230),
    Size = UDim2.new(1, -32, 0, 20),
    Font = Enum.Font.GothamBold,
    Text = "FLIGHT MODULE  //  " .. flyRig,
    TextColor3 = red,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local flyToggle = make("TextButton", {
    Position = UDim2.fromOffset(16, 255),
    Size = UDim2.new(1, -32, 0, 32),
    BackgroundColor3 = Color3.fromRGB(178, 83, 25),
    Text = "ENABLE THRAGG FLY  [F]",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, flyToggle)

local flySpeedLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 292),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "FLIGHT SPEED: 75",
    TextColor3 = Color3.fromRGB(225, 225, 230),
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local flySlower = make("TextButton", {
    Position = UDim2.fromOffset(16, 314),
    Size = UDim2.fromOffset(170, 27),
    BackgroundColor3 = Color3.fromRGB(35, 35, 39),
    Text = "- SLOWER",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, flySlower)

local flyFaster = make("TextButton", {
    Position = UDim2.fromOffset(196, 314),
    Size = UDim2.fromOffset(170, 27),
    BackgroundColor3 = Color3.fromRGB(35, 35, 39),
    Text = "+ FASTER",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, flyFaster)

local function collectFlyMotors()
    flyMotors = {}
    if not flyCharacter then return end
    for _, item in ipairs(flyCharacter:GetDescendants()) do
        if item:IsA("Motor6D") then flyMotors[item.Name] = item end
    end
end

local function poseJoint(name, transform)
    local motor = flyMotors[name]
    if motor and motor.Parent then motor.Transform = transform end
end

local function applyThraggPose()
    -- Calm "aura farmer" flight pose: arms held behind the torso,
    -- elbows slightly bent, chest upright, and a subtle idle sway.
    local sway = math.sin(os.clock() * 2.5) * math.rad(1.5)

    if flyRig == "R6" then
        poseJoint(
            "Right Shoulder",
            CFrame.Angles(math.rad(55) + sway, 0, math.rad(9))
        )
        poseJoint(
            "Left Shoulder",
            CFrame.Angles(math.rad(55) - sway, 0, math.rad(-9))
        )
        poseJoint("Right Hip", CFrame.Angles(math.rad(-4), 0, math.rad(2)))
        poseJoint("Left Hip", CFrame.Angles(math.rad(-4), 0, math.rad(-2)))
        poseJoint("Neck", CFrame.Angles(math.rad(-8), 0, 0))
    else
        poseJoint(
            "RightShoulder",
            CFrame.Angles(math.rad(50) + sway, 0, math.rad(8))
        )
        poseJoint(
            "LeftShoulder",
            CFrame.Angles(math.rad(50) - sway, 0, math.rad(-8))
        )
        poseJoint("RightElbow", CFrame.Angles(math.rad(-32), 0, 0))
        poseJoint("LeftElbow", CFrame.Angles(math.rad(-32), 0, 0))
        poseJoint("RightWrist", CFrame.Angles(math.rad(8), 0, 0))
        poseJoint("LeftWrist", CFrame.Angles(math.rad(8), 0, 0))
        poseJoint("RightHip", CFrame.Angles(math.rad(-3), 0, math.rad(2)))
        poseJoint("LeftHip", CFrame.Angles(math.rad(-3), 0, math.rad(-2)))
        poseJoint("Neck", CFrame.Angles(math.rad(-7), 0, 0))
    end
end

local function resetThraggPose()
    for _, motor in pairs(flyMotors) do
        if motor and motor.Parent then motor.Transform = CFrame.new() end
    end
end

local function stopThraggFly()
    flying = false
    flyToggle.Text = "ENABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(178, 83, 25)
    if flyRenderConnection then flyRenderConnection:Disconnect(); flyRenderConnection = nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyOrientation then flyOrientation:Destroy(); flyOrientation = nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment = nil end
    resetThraggPose()
    if flyHumanoid then
        flyHumanoid.PlatformStand = false
        flyHumanoid.AutoRotate = true
        flyHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function startThraggFly()
    if not flyCharacter or not flyHumanoid or not flyRoot or flyHumanoid.Health <= 0 then return end
    stopThraggFly()
    flying = true
    flyToggle.Text = "DISABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(190, 103, 32)
    flyHumanoid.AutoRotate = false
    flyHumanoid.PlatformStand = true

    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "AbyssThraggAttachment"
    flyAttachment.Parent = flyRoot

    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "AbyssThraggVelocity"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.MaxForce = math.huge
    flyVelocity.Parent = flyRoot

    flyOrientation = Instance.new("AlignOrientation")
    flyOrientation.Name = "AbyssThraggOrientation"
    flyOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    flyOrientation.Attachment0 = flyAttachment
    flyOrientation.Responsiveness = 18
    flyOrientation.MaxTorque = math.huge
    flyOrientation.Parent = flyRoot

    flyRenderConnection = RunService.RenderStepped:Connect(function()
        if not flying or not flyRoot or not flyRoot.Parent then return end
        applyThraggPose()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local direction = Vector3.zero
        if flyHeld.W then direction += camera.CFrame.LookVector end
        if flyHeld.S then direction -= camera.CFrame.LookVector end
        if flyHeld.D then direction += camera.CFrame.RightVector end
        if flyHeld.A then direction -= camera.CFrame.RightVector end
        if direction.Magnitude > 0 then direction = direction.Unit end
        local vertical = (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0)
            - (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
        flyVelocity.VectorVelocity = direction * flySpeed + Vector3.new(0, vertical * flySpeed, 0)
        local look = camera.CFrame.LookVector
        local flatLook = Vector3.new(look.X, math.max(-0.25, look.Y), look.Z)
        if flatLook.Magnitude > 0.01 then
            flyOrientation.CFrame = CFrame.lookAt(flyRoot.Position, flyRoot.Position + flatLook.Unit)
        end
    end)
end

local function bindFlyCharacter(char)
    if flying then stopThraggFly() end
    flyCharacter = char
    flyHumanoid = char:WaitForChild("Humanoid")
    flyRoot = char:WaitForChild("HumanoidRootPart")
    flyRig = flyHumanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
    flyTitle.Text = "FLIGHT MODULE  //  " .. flyRig .. " AUTO-DETECTED"
    collectFlyMotors()
    flyHumanoid.Died:Connect(stopThraggFly)
end

player.CharacterAdded:Connect(bindFlyCharacter)
if player.Character then task.spawn(bindFlyCharacter, player.Character) end

flyToggle.Activated:Connect(function()
    if flying then stopThraggFly() else startThraggFly() end
end)
flySlower.Activated:Connect(function()
    flySpeed = math.max(25, flySpeed - 10)
    flySpeedLabel.Text = "FLIGHT SPEED: " .. flySpeed
end)
flyFaster.Activated:Connect(function()
    flySpeed = math.min(150, flySpeed + 10)
    flySpeedLabel.Text = "FLIGHT SPEED: " .. flySpeed
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.W then flyHeld.W = true end
    if input.KeyCode == Enum.KeyCode.A then flyHeld.A = true end
    if input.KeyCode == Enum.KeyCode.S then flyHeld.S = true end
    if input.KeyCode == Enum.KeyCode.D then flyHeld.D = true end
    if input.KeyCode == Enum.KeyCode.F then
        if flying then stopThraggFly() else startThraggFly() end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then flyHeld.W = false end
    if input.KeyCode == Enum.KeyCode.A then flyHeld.A = false end
    if input.KeyCode == Enum.KeyCode.S then flyHeld.S = false end
    if input.KeyCode == Enum.KeyCode.D then flyHeld.D = false end
end)


-- ABYSS ADMIN // player tools (server-authoritative)
-- Requires ServerScriptService/AbyssAdminServer.server.lua from this repository.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local adminRemote = ReplicatedStorage:WaitForChild("AbyssAdminRequest", 10)

local adminHeader = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(390, 52),
    Size = UDim2.fromOffset(480, 24),
    Font = Enum.Font.GothamBlack,
    Text = "PLAYER CONTROL  //  ADMIN",
    TextColor3 = red,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local playerSearch = make("TextBox", {
    Position = UDim2.fromOffset(390, 82),
    Size = UDim2.fromOffset(480, 34),
    BackgroundColor3 = Color3.fromRGB(28, 29, 34),
    Text = "",
    PlaceholderText = "Search players...",
    TextColor3 = Color3.new(1,1,1),
    PlaceholderColor3 = Color3.fromRGB(140,140,145),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,6)}, playerSearch)

local playerList = make("ScrollingFrame", {
    Position = UDim2.fromOffset(390, 126),
    Size = UDim2.fromOffset(230, 350),
    BackgroundColor3 = Color3.fromRGB(21,22,26),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,7)}, playerList)
local listLayout = make("UIListLayout", {
    Padding = UDim.new(0,5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, playerList)
make("UIPadding", {
    PaddingTop = UDim.new(0,6),
    PaddingBottom = UDim.new(0,6),
    PaddingLeft = UDim.new(0,6),
    PaddingRight = UDim.new(0,6),
}, playerList)

local selectedPlayer = nil
local selectedLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(635, 126),
    Size = UDim2.fromOffset(235, 25),
    Font = Enum.Font.GothamBold,
    Text = "SELECTED: NONE",
    TextColor3 = Color3.fromRGB(255,175,105),
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local function adminButton(text, x, y, w, callback)
    local b = make("TextButton", {
        Position = UDim2.fromOffset(x,y),
        Size = UDim2.fromOffset(w,34),
        BackgroundColor3 = Color3.fromRGB(83,45,24),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0,6)}, b)
    b.Activated:Connect(callback)
    return b
end

local speedInput = make("TextBox", {
    Position = UDim2.fromOffset(635, 165),
    Size = UDim2.fromOffset(108, 32),
    BackgroundColor3 = Color3.fromRGB(28,29,34),
    Text = "16",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,5)}, speedInput)
local jumpInput = make("TextBox", {
    Position = UDim2.fromOffset(755, 165),
    Size = UDim2.fromOffset(115, 32),
    BackgroundColor3 = Color3.fromRGB(28,29,34),
    Text = "50",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,5)}, jumpInput)

local status = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(635, 470),
    Size = UDim2.fromOffset(235, 30),
    Font = Enum.Font.Gotham,
    Text = adminRemote and "ADMIN SERVER CONNECTED" or "SERVER SCRIPT MISSING",
    TextColor3 = adminRemote and Color3.fromRGB(125,220,150) or Color3.fromRGB(255,100,90),
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local function requestAdmin(action, target, value)
    if not adminRemote or not adminRemote:IsA("RemoteFunction") then
        status.Text = "Missing RemoteFunction. Install the server script."
        status.TextColor3 = Color3.fromRGB(255,100,90)
        return false
    end
    local ok, success, message = pcall(function()
        return adminRemote:InvokeServer(action, target, value)
    end)
    if not ok then
        status.Text = "Server request failed."
        status.TextColor3 = Color3.fromRGB(255,100,90)
        return false
    end
    status.Text = message or (success and "Action completed." or "Action denied.")
    status.TextColor3 = success and Color3.fromRGB(125,220,150) or Color3.fromRGB(255,100,90)
    return success
end

local function refreshPlayers()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local query = string.lower(playerSearch.Text)
    local order = 0
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and (query == "" or string.find(string.lower(target.Name), query, 1, true)
            or string.find(string.lower(target.DisplayName), query, 1, true)) then
            order += 1
            local row = make("TextButton", {
                Size = UDim2.new(1, -4, 0, 32),
                BackgroundColor3 = selectedPlayer == target and Color3.fromRGB(110,61,29) or Color3.fromRGB(34,35,40),
                Text = target.DisplayName .. "  @" .. target.Name,
                TextColor3 = Color3.fromRGB(240,240,240),
                Font = Enum.Font.GothamSemibold,
                TextSize = 10,
                TextTruncate = Enum.TextTruncate.AtEnd,
                BorderSizePixel = 0,
                LayoutOrder = order,
            }, playerList)
            make("UICorner", {CornerRadius = UDim.new(0,5)}, row)
            row.Activated:Connect(function()
                selectedPlayer = target
                selectedLabel.Text = "SELECTED: " .. target.Name
                refreshPlayers()
            end)
        end
    end
    if order == 0 then
        make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -8, 0, 32),
            Text = "No matching players",
            TextColor3 = Color3.fromRGB(145,145,150),
            Font = Enum.Font.Gotham,
            TextSize = 11,
        }, playerList)
    end
end

playerSearch:GetPropertyChangedSignal("Text"):Connect(refreshPlayers)
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function(leaving)
    if selectedPlayer == leaving then
        selectedPlayer = nil
        selectedLabel.Text = "SELECTED: NONE"
    end
    refreshPlayers()
end)

adminButton("SET SPEED", 635, 210, 112, function()
    if selectedPlayer then requestAdmin("setSpeed", selectedPlayer, tonumber(speedInput.Text)) end
end)
adminButton("SET JUMP", 758, 210, 112, function()
    if selectedPlayer then requestAdmin("setJump", selectedPlayer, tonumber(jumpInput.Text)) end
end)
adminButton("BRING PLAYER", 635, 252, 235, function()
    if selectedPlayer then requestAdmin("bring", selectedPlayer) end
end)
adminButton("GRAB / CARRY", 635, 294, 112, function()
    if selectedPlayer then requestAdmin("grab", selectedPlayer) end
end)
adminButton("RELEASE", 758, 294, 112, function()
    if selectedPlayer then requestAdmin("release", selectedPlayer) end
end)

local spectating = false
local previousCameraSubject = nil
adminButton("SPECTATE", 635, 336, 112, function()
    if not selectedPlayer or not selectedPlayer.Character then return end
    local targetHumanoid = selectedPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not targetHumanoid then return end
    local camera = workspace.CurrentCamera
    if not spectating then previousCameraSubject = camera.CameraSubject end
    camera.CameraSubject = targetHumanoid
    spectating = true
    status.Text = "Spectating " .. selectedPlayer.Name
    status.TextColor3 = Color3.fromRGB(125,220,150)
end)
adminButton("STOP SPECTATE", 758, 336, 112, function()
    local camera = workspace.CurrentCamera
    local ownHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    camera.CameraSubject = ownHumanoid or previousCameraSubject
    spectating = false
    status.Text = "Spectate stopped."
end)
adminButton("REFRESH PLAYERS", 635, 378, 235, refreshPlayers)

refreshPlayers()
