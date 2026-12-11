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
local RunService = game:GetService("RunService")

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
    Size = UDim2.fromOffset(940, 600),
    Position = UDim2.new(0.5, -470, 0.5, -300),
    BackgroundColor3 = Color3.fromRGB(13, 14, 17),
    BorderSizePixel = 0,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
make("UIStroke", {Color = red, Thickness = 1.6, Transparency = 0.08}, panel)
local panelScale = make("UIScale", {Scale = 1}, panel)
local function updatePanelScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    panelScale.Scale = math.clamp(math.min(viewport.X / 980, viewport.Y / 640), 0.38, 1)
end
updatePanelScale()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updatePanelScale)
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updatePanelScale)
end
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
    Text = "A B Y S S   //   PERSONAL CLIENT                                      v2.0",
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
    if input.KeyCode == Enum.KeyCode.Q and dashEnabled and dashReady then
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

player.CharacterAdded:Connect(function()
    table.clear(noclipOriginal)
end)

-- THRAGG FLY // integrated into the main Abyss panel.
-- Automatically detects R6/R15 and adapts the flight pose.
local flySpeed = 75
local flying = false
local flyCharacter, flyHumanoid, flyRoot, flyAttachment, flyVelocity, flyOrientation
local flyRig = "Unknown"
local flyMotors = {}
local flyRenderConnection
local flyHeld = {W=false, A=false, S=false, D=false}
local flyTouchUp, flyTouchDown, flyTouchBoost = false, false, false
local flyLean = 0
local flyCurrentVelocity = Vector3.zero
local flyBoosting = false
local flyTrail
local flyTrailAttachments = {}
local lastBoomTime = 0
local normalFov = 70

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

local flyStatusLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 342),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.GothamSemibold,
    Text = "STATUS: STANDBY",
    TextColor3 = Color3.fromRGB(175, 180, 190),
    TextSize = 10,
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
    -- Crossed-behind-back flight pose with a subtle idle sway.
    local sway = math.sin(os.clock() * 2.5) * math.rad(1.2)

    if flyRig == "R6" then
        -- Arms hang low and sweep slightly behind the torso.
        poseJoint("Right Shoulder",
            CFrame.Angles(math.rad(-44) + sway, math.rad(-18), math.rad(5)))
        poseJoint("Left Shoulder",
            CFrame.Angles(math.rad(-44) - sway, math.rad(18), math.rad(-5)))
        poseJoint("Right Hip", CFrame.Angles(math.rad(-4), 0, math.rad(2)))
        poseJoint("Left Hip", CFrame.Angles(math.rad(-4), 0, math.rad(-2)))
        poseJoint("RootJoint", CFrame.Angles(flyLean, 0, 0))
        poseJoint("Neck", CFrame.Angles(math.rad(-8), 0, 0))
    else
        -- Keep upper arms low and fold forearms back close to the body.
        poseJoint("RightShoulder",
            CFrame.Angles(math.rad(-42) + sway, math.rad(-18), math.rad(5)))
        poseJoint("LeftShoulder",
            CFrame.Angles(math.rad(-42) - sway, math.rad(18), math.rad(-5)))
        poseJoint("RightElbow", CFrame.Angles(math.rad(-48), 0, math.rad(-2)))
        poseJoint("LeftElbow", CFrame.Angles(math.rad(-48), 0, math.rad(2)))
        poseJoint("RightWrist", CFrame.Angles(math.rad(12), 0, math.rad(-6)))
        poseJoint("LeftWrist", CFrame.Angles(math.rad(12), 0, math.rad(6)))
        poseJoint("RightHip", CFrame.Angles(math.rad(-3), 0, math.rad(2)))
        poseJoint("LeftHip", CFrame.Angles(math.rad(-3), 0, math.rad(-2)))
        poseJoint("Waist", CFrame.Angles(flyLean, 0, 0))
        poseJoint("Neck", CFrame.Angles(math.rad(-7), 0, 0))
    end
end

local function resetThraggPose()
    for _, motor in pairs(flyMotors) do
        if motor and motor.Parent then motor.Transform = CFrame.new() end
    end
end

local function makeSonicBoom()
    if not flyRoot or not flyRoot.Parent then return end
    local now = os.clock()
    if now - lastBoomTime < 0.7 then return end
    lastBoomTime = now

    -- Layered white shockwave visuals only.
    local TweenService = game:GetService("TweenService")
    local Debris = game:GetService("Debris")
    local origin = flyRoot.Position
    local travel = flyCurrentVelocity.Magnitude > 1 and flyCurrentVelocity.Unit
        or flyRoot.CFrame.LookVector
    local shockCFrame = CFrame.lookAt(origin, origin + travel) * CFrame.Angles(0, math.rad(90), 0)
    for index = 1, 3 do
        local wave = Instance.new("Part")
        wave.Name = "AbyssSonicWave"
        wave.Shape = Enum.PartType.Cylinder
        wave.Material = Enum.Material.Neon
        wave.Color = Color3.fromRGB(245, 250, 255)
        wave.Transparency = 0.12 + (index * 0.1)
        wave.Anchored = true
        wave.CanCollide = false
        wave.CanTouch = false
        wave.CanQuery = false
        wave.CastShadow = false
        wave.Size = Vector3.new(0.16, 2.5, 2.5)
        wave.CFrame = shockCFrame
        wave.Parent = workspace
        TweenService:Create(wave,
            TweenInfo.new(0.34 + index * 0.045, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {Size = Vector3.new(0.12, 18 + index * 8, 18 + index * 8), Transparency = 1}
        ):Play()
        Debris:AddItem(wave, 0.52)
    end

    local flash = Instance.new("Part")
    flash.Name = "AbyssSonicFlash"
    flash.Shape = Enum.PartType.Ball
    flash.Material = Enum.Material.Neon
    flash.Color = Color3.fromRGB(248, 252, 255)
    flash.Transparency = 0.35
    flash.Anchored = true
    flash.CanCollide = false
    flash.CanTouch = false
    flash.CanQuery = false
    flash.CastShadow = false
    flash.Size = Vector3.new(2, 2, 2)
    flash.CFrame = CFrame.new(origin)
    flash.Parent = workspace
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(235, 245, 255)
    light.Brightness = 5
    light.Range = 18
    light.Parent = flash
    TweenService:Create(flash, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = Vector3.new(13, 13, 13), Transparency = 1}):Play()
    Debris:AddItem(flash, 0.25)
end

local function setFlyTrail(enabled)
    if enabled then
        if flyTrail or not flyRoot then return end
        local a0 = Instance.new("Attachment")
        a0.Name = "AbyssTrailTop"
        a0.Position = Vector3.new(0, 0.7, 0.5)
        a0.Parent = flyRoot
        local a1 = Instance.new("Attachment")
        a1.Name = "AbyssTrailBottom"
        a1.Position = Vector3.new(0, -0.7, 0.5)
        a1.Parent = flyRoot
        local trail = Instance.new("Trail")
        trail.Name = "AbyssFlightTrail"
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.Lifetime = 0.34
        trail.MinLength = 0.04
        trail.LightEmission = 1
        trail.FaceCamera = true
        trail.WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1.15),
            NumberSequenceKeypoint.new(1, 0)
        })
        trail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 225, 255))
        trail.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(1, 1)
        })
        trail.Parent = flyRoot
        flyTrail = trail
        flyTrailAttachments = {a0, a1}
    else
        if flyTrail then flyTrail:Destroy(); flyTrail = nil end
        for _, attachment in ipairs(flyTrailAttachments) do
            if attachment and attachment.Parent then attachment:Destroy() end
        end
        table.clear(flyTrailAttachments)
    end
end

local function stopThraggFly()
    flying = false
    flyBoosting = false
    flyCurrentVelocity = Vector3.zero
    setFlyTrail(false)
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = normalFov end
    flyToggle.Text = "ENABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(178, 83, 25)
    flyStatusLabel.Text = "STATUS: STANDBY"
    flyStatusLabel.TextColor3 = Color3.fromRGB(175, 180, 190)
    if flyRenderConnection then flyRenderConnection:Disconnect(); flyRenderConnection = nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyOrientation then flyOrientation:Destroy(); flyOrientation = nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment = nil end
    resetThraggPose()
    flyLean = 0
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
    flyCurrentVelocity = Vector3.zero
    normalFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
    setFlyTrail(true)
    flyToggle.Text = "DISABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(190, 103, 32)
    flyStatusLabel.Text = "STATUS: FLIGHT ACTIVE"
    flyStatusLabel.TextColor3 = Color3.fromRGB(255, 170, 90)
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
    flyOrientation.Responsiveness = 30
    flyOrientation.MaxTorque = math.huge
    flyOrientation.Parent = flyRoot

    -- PreSimulation applies the custom Motor6D pose after the default Animator update.
    flyRenderConnection = RunService.PreSimulation:Connect(function(deltaTime)
        if not flying or not flyRoot or not flyRoot.Parent then return end
        applyThraggPose()
        local camera = workspace.CurrentCamera
        if not camera then return end

        -- Camera-relative flight with independent vertical input and normalized diagonals.
        local look = camera.CFrame.LookVector
        local right = camera.CFrame.RightVector
        local direction = Vector3.zero
        if flyHeld.W then direction += look end
        if flyHeld.S then direction -= look end
        if flyHeld.D then direction += right end
        if flyHeld.A then direction -= right end

        local vertical = ((UserInputService:IsKeyDown(Enum.KeyCode.Space) or flyTouchUp) and 1 or 0)
            - ((UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or flyTouchDown) and 1 or 0)
        local boostHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
            or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) or flyTouchBoost
        if boostHeld and not flyBoosting then makeSonicBoom() end
        flyBoosting = boostHeld

        direction += Vector3.new(0, vertical, 0)
        if direction.Magnitude > 1 then direction = direction.Unit end
        local maxSpeed = flySpeed * (boostHeld and 2.35 or 1)
        local desiredVelocity = direction * maxSpeed

        -- Frame-rate-independent acceleration and firm braking.
        local moving = direction.Magnitude > 0.01
        local acceleration = boostHeld and 5.5 or (moving and 10 or 13)
        local alpha = 1 - math.exp(-acceleration * deltaTime)
        flyCurrentVelocity = flyCurrentVelocity:Lerp(desiredVelocity, alpha)
        flyVelocity.VectorVelocity = flyCurrentVelocity

        local currentSpeed = flyCurrentVelocity.Magnitude
        if currentSpeed >= flySpeed * 0.92 then makeSonicBoom() end
        local speedRatio = math.clamp(currentSpeed / math.max(flySpeed, 1), 0, 2.35)
        local targetFov = normalFov + (boostHeld and 24 or 0) + math.max(0, speedRatio - 1) * 7
        camera.FieldOfView += (targetFov - camera.FieldOfView) * (1 - math.exp(-7 * deltaTime))

        -- Keep the root upright and yaw-aligned; animate the torso for the forward lean.
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.01 then
            flyOrientation.CFrame = CFrame.lookAt(flyRoot.Position, flyRoot.Position + flatLook.Unit)
        end

        local leanTarget = (flyHeld.W and 1 or 0) - (flyHeld.S and 1 or 0)
        local desiredLean = leanTarget > 0 and math.rad(-32)
            or (leanTarget < 0 and math.rad(12) or 0)
        flyLean += (desiredLean - flyLean) * (1 - math.exp(-9 * deltaTime))
        local status = boostHeld and "BOOST ACTIVE" or (moving and "CRUISING" or "HOVERING")
        flyStatusLabel.Text = string.format("STATUS: %s  //  %.0f STUDS/S", status, currentSpeed)    end)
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




-- CAMERA OPTIONS // local-only visual settings.
local cameraHeader = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 535),
    Size = UDim2.fromOffset(350, 20),
    Font = Enum.Font.GothamBlack,
    Text = "CAMERA / VISUAL OPTIONS",
    TextColor3 = red,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local fovLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 562),
    Size = UDim2.fromOffset(145, 30),
    Font = Enum.Font.GothamSemibold,
    Text = "FIELD OF VIEW",
    TextColor3 = Color3.fromRGB(225,225,230),
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local fovBox = make("TextBox", {
    Position = UDim2.fromOffset(165, 560),
    Size = UDim2.fromOffset(90, 32),
    BackgroundColor3 = Color3.fromRGB(30,31,37),
    Text = tostring(math.floor((workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70)),
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,7)}, fovBox)

local applyFov = make("TextButton", {
    Position = UDim2.fromOffset(265, 560),
    Size = UDim2.fromOffset(100, 32),
    BackgroundColor3 = Color3.fromRGB(174,83,29),
    Text = "APPLY FOV",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,7)}, applyFov)

local resetFov = make("TextButton", {
    Position = UDim2.fromOffset(16, 602),
    Size = UDim2.fromOffset(349, 30),
    BackgroundColor3 = Color3.fromRGB(38,39,45),
    Text = "RESET CAMERA FOV",
    TextColor3 = Color3.fromRGB(235,235,240),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0,7)}, resetFov)

applyFov.Activated:Connect(function()
    local value = tonumber(fovBox.Text)
    if not value then
        fovBox.Text = "70"
        return
    end
    value = math.clamp(math.floor(value), 50, 100)
    fovBox.Text = tostring(value)
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = value end
end)

resetFov.Activated:Connect(function()
    fovBox.Text = "70"
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
end)


-- SCROLLABLE CONTENT // mouse wheel, touch drag, and scrollbar.
-- Keep the title bar fixed while the controls below it scroll.
local scrollBody = make("ScrollingFrame", {
    Name = "ControlsScroll",
    Position = UDim2.fromOffset(8, 49),
    Size = UDim2.new(1, -16, 1, -57),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 7,
    ScrollBarImageColor3 = red,
    CanvasSize = UDim2.fromOffset(0, 760),
    AutomaticCanvasSize = Enum.AutomaticSize.None,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    Active = true,
}, panel)


make("UICorner", {CornerRadius = UDim.new(0, 9)}, scrollBody)
make("UIStroke", {Color = Color3.fromRGB(74, 48, 33), Thickness = 1, Transparency = 0.25}, scrollBody)

-- Consistent premium hover feedback for buttons and a cleaner input finish.
local TweenService = game:GetService("TweenService")
for _, item in ipairs(panel:GetDescendants()) do
    if item:IsA("TextButton") then
        if not item:FindFirstChildOfClass("UICorner") then
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, item)
        end
        local baseColor = item.BackgroundColor3
        item.AutoButtonColor = false
        item.MouseEnter:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), {
                BackgroundColor3 = Color3.fromRGB(190, 91, 34)
            }):Play()
        end)
        item.MouseLeave:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.16), {
                BackgroundColor3 = baseColor
            }):Play()
        end)
    elseif item:IsA("TextBox") then
        if not item:FindFirstChildOfClass("UICorner") then
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, item)
        end
        make("UIStroke", {Color = Color3.fromRGB(76, 77, 86), Thickness = 1, Transparency = 0.55}, item)
    end
end


for _, child in ipairs(panel:GetChildren()) do
    if child ~= scrollBody
        and child ~= top
        and child.Name ~= "TopAccent"
        and not child:IsA("UICorner")
        and not child:IsA("UIStroke")
        and not child:IsA("UIGradient")
        and not child:IsA("UIScale") then
        local p = child.Position
        child.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset - 49)
        child.Parent = scrollBody
    end
end


-- MOBILE FLIGHT PAD // hold a direction to steer; release to stop.
if UserInputService.TouchEnabled then
    local touchPad = make("Frame", {
        Name = "AbyssFlightTouchPad",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -24),
        Size = UDim2.fromOffset(204, 164),
        BackgroundTransparency = 1,
    }, gui)

    local function touchButton(label, x, y, width, onDown, onUp, accent)
        local button = make("TextButton", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(width, 46),
            BackgroundColor3 = accent and Color3.fromRGB(139, 70, 29) or Color3.fromRGB(24, 26, 31),
            BackgroundTransparency = 0.1,
            Text = label,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0,
            AutoButtonColor = false,
        }, touchPad)
        make("UICorner", {CornerRadius = UDim.new(0, 8)}, button)
        make("UIStroke", {Color = red, Transparency = 0.25, Thickness = 1}, button)
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then onDown() end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then onUp() end
        end)
        return button
    end

    local mobileFlyToggle = touchButton("FLY", 6, 0, 58,
        function() end, function() end, true)
    mobileFlyToggle.Activated:Connect(function()
        if flying then stopThraggFly() else startThraggFly() end
    end)
    touchButton("W", 70, 0, 62, function() flyHeld.W = true end, function() flyHeld.W = false end, true)
    touchButton("A", 6, 54, 62, function() flyHeld.A = true end, function() flyHeld.A = false end)
    touchButton("S", 70, 54, 62, function() flyHeld.S = true end, function() flyHeld.S = false end)
    touchButton("D", 134, 54, 62, function() flyHeld.D = true end, function() flyHeld.D = false end)
    touchButton("UP", 6, 108, 62, function() flyTouchUp = true end, function() flyTouchUp = false end)
    touchButton("DOWN", 70, 108, 62, function() flyTouchDown = true end, function() flyTouchDown = false end)
    touchButton("BOOST", 134, 108, 62, function() flyTouchBoost = true end, function() flyTouchBoost = false end, true)
end


-- PLAYER BROWSER // spectate and basic live status for players in YOUR experience.
local playerTools = make("Frame", {
    Name = "PlayerBrowser",
    Position = UDim2.fromOffset(390, 8),
    Size = UDim2.fromOffset(510, 520),
    BackgroundColor3 = Color3.fromRGB(18, 19, 23),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, playerTools)
make("UIStroke", {Color = Color3.fromRGB(84, 57, 39), Transparency = 0.25, Thickness = 1}, playerTools)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 10),
    Size = UDim2.new(1, -32, 0, 24),
    Font = Enum.Font.GothamBlack,
    Text = "PLAYER BROWSER",
    TextColor3 = red,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, playerTools)

local playerCountLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 38),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "LOADING PLAYERS...",
    TextColor3 = Color3.fromRGB(180, 185, 195),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, playerTools)

local stopSpectateButton = make("TextButton", {
    Position = UDim2.fromOffset(16, 64),
    Size = UDim2.fromOffset(478, 32),
    BackgroundColor3 = Color3.fromRGB(116, 61, 28),
    Text = "STOP SPECTATING",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
}, playerTools)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, stopSpectateButton)

local playerList = make("ScrollingFrame", {
    Name = "PlayerList",
    Position = UDim2.fromOffset(16, 108),
    Size = UDim2.fromOffset(478, 390),
    BackgroundColor3 = Color3.fromRGB(11, 12, 15),
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = red,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, playerTools)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, playerList)
local playerListLayout = make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.Name,
}, playerList)
make("UIPadding", {
    PaddingTop = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
}, playerList)

local spectateTarget = nil
local function restoreLocalCamera()
    spectateTarget = nil
    local camera = workspace.CurrentCamera
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if camera and humanoid then camera.CameraSubject = humanoid end
end

local function spectatePlayer(target)
    if not target or target == player then return end
    local character = target.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    spectateTarget = target
    local camera = workspace.CurrentCamera
    if camera then camera.CameraSubject = humanoid end
end

stopSpectateButton.Activated:Connect(restoreLocalCamera)

local function refreshPlayerBrowser()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local count = 0
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            count += 1
            local character = target.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local healthText = humanoid and string.format("%d HP", math.floor(humanoid.Health + 0.5)) or "RESPAWNING"
            local row = make("TextButton", {
                Name = target.Name,
                Size = UDim2.new(1, -4, 0, 42),
                BackgroundColor3 = Color3.fromRGB(31, 32, 38),
                Text = string.format("  %s  @%s     |     %s     |     SPECTATE", target.DisplayName, target.Name, healthText),
                TextColor3 = Color3.fromRGB(240, 240, 245),
                TextSize = 10,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                AutoButtonColor = false,
            }, playerList)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            row.Activated:Connect(function() spectatePlayer(target) end)

            if humanoid then
                humanoid.HealthChanged:Connect(function(health)
                    if row.Parent then
                        row.Text = string.format("  %s  @%s     |     %d HP     |     SPECTATE",
                            target.DisplayName, target.Name, math.floor(health + 0.5))
                    end
                end)
            end
        end
    end

    playerCountLabel.Text = string.format("PLAYERS IN SERVER: %d  //  SELECT A PLAYER TO SPECTATE", count)
    if spectateTarget and (not spectateTarget.Parent or not spectateTarget.Character
        or not spectateTarget.Character:FindFirstChildOfClass("Humanoid")) then
        restoreLocalCamera()
    end
end

Players.PlayerAdded:Connect(function()
    task.defer(refreshPlayerBrowser)
end)
Players.PlayerRemoving:Connect(function(target)
    if target == spectateTarget then restoreLocalCamera() end
    task.defer(refreshPlayerBrowser)
end)
player.CharacterAdded:Connect(function()
    if not spectateTarget then task.defer(restoreLocalCamera) end
end)
refreshPlayerBrowser()
