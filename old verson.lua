--[[
    ABYSS // PERSONAL CONTROLS
    Roblox Studio LocalScript for YOUR OWN experience.
    Place in: StarterPlayer > StarterPlayerScripts
    This is a normal LocalScript; it does not use executors, HttpGet, or loadstring.

    Note: WalkSpeed and jump settings here are client-side convenience controls.
    For secure game-wide admin controls, validate requests on the server.
]]

-- Catch startup runtime errors and show them on-screen for Studio debugging.
local __ghostStartupOk, __ghostStartupError = xpcall(function()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local MIN_SPEED, MAX_SPEED = 8, 40
local MIN_JUMP, MAX_JUMP = 25, 100

local enhancements = {
    sprint = true,
    limbMotion = true,
    cameraEffects = true,
    stamina = 100,
    fov = 70,
}
local sprintExhausted = false

local oldGui = playerGui:FindFirstChild("AbyssPersonalControls")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AbyssPersonalControls"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local red = Color3.fromRGB(216, 224, 232) -- Ghost theme silver accent
local panel = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(1120, 700),
    Position = UDim2.new(0.5, -560, 0.5, -350),
    BackgroundColor3 = Color3.fromRGB(5, 5, 7),
    BorderSizePixel = 0,
    Visible = true,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
make("UIStroke", {Color = red, Thickness = 1.6, Transparency = 0.08}, panel)
local panelScale = make("UIScale", {Scale = 1}, panel)
local ghostUserScale = 1
local function updatePanelScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    panelScale.Scale = math.clamp(math.min(viewport.X / 1160, viewport.Y / 740), 0.32, 1) * ghostUserScale
end
local viewportConnection
local function bindViewportCamera(camera)
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end
    updatePanelScale()
    if camera then
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updatePanelScale)
    end
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportCamera)
bindViewportCamera(workspace.CurrentCamera)
make("UIGradient", {
    Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(76, 81, 88)),ColorSequenceKeypoint.new(0.18, Color3.fromRGB(34, 38, 44)),ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 20, 25))}),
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
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Color3.fromRGB(66, 71, 78),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, top)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 133, 140)),
        ColorSequenceKeypoint.new(0.16, Color3.fromRGB(70, 75, 82)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 47, 54))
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
    Size = UDim2.new(1, -350, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "G H O S T     /     PERSONAL CONTROL CENTER",
    TextColor3 = Color3.fromRGB(244, 247, 251),
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -42, 0, 9),
    BackgroundColor3 = Color3.fromRGB(55, 12, 20),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    BorderSizePixel = 0,
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, close)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -164, 0, 0),
    Size = UDim2.fromOffset(112, 48),
    Font = Enum.Font.GothamBold,
    Text = "●  READY",
    TextColor3 = Color3.fromRGB(255, 100, 110),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Right,
}, top)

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
    TextColor3 = Color3.fromRGB(255, 59, 78),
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
    BackgroundColor3 = Color3.fromRGB(229, 25, 45),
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
    BackgroundColor3 = Color3.fromRGB(9, 9, 13),
    Text = "◈",
    TextColor3 = Color3.fromRGB(226, 233, 241),
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
make("UIStroke", {Color = red, Thickness = 2}, toggle)
make("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(28, 10, 15), Color3.fromRGB(5, 5, 7)),
    Rotation = 45
}, toggle)
local toggleTip = make("TextLabel", {
    BackgroundColor3 = Color3.fromRGB(10, 9, 13),
    BackgroundTransparency = 0.05,
    Position = UDim2.new(0, 74, 0.5, -13),
    Size = UDim2.fromOffset(112, 26),
    Font = Enum.Font.GothamBold,
    Text = "GHOST INTERFACE",
    TextColor3 = Color3.fromRGB(221, 228, 237),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Center,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, toggleTip)
make("UIStroke", {Color = Color3.fromRGB(90, 20, 30), Thickness = 1}, toggleTip)

local function setOpen(open)
    gui.Enabled = true
    panel.Visible = open
    toggleTip.Visible = not open
end

-- Open the full interface on startup; the floating ◈ button can hide/show it later.
setOpen(true)

toggle.Activated:Connect(function()
    setOpen(not panel.Visible)
end)
close.Activated:Connect(function()
    setOpen(false)
end)

reset.Activated:Connect(function()
    speedBox.Text = tostring(DEFAULT_SPEED)
    jumpBox.Text = tostring(DEFAULT_JUMP)
    enhancements.stamina = 100
    sprintExhausted = false
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = DEFAULT_SPEED
        humanoid.UseJumpPower = true
        humanoid.JumpPower = DEFAULT_JUMP
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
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
        BackgroundColor3 = Color3.fromRGB(30, 14, 18),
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
    button.BackgroundColor3 = enabled and Color3.fromRGB(110, 11, 23) or Color3.fromRGB(30, 14, 18)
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
local flyHandling = "BALANCED"
local flyBoostMultiplier = 2.35
local flying = false
local flyCharacter, flyHumanoid, flyRoot, flyAttachment, flyVelocity, flyOrientation
local flyRig = "Unknown"
local flyMotors = {}
local flyRenderConnection
local flyHeld = {W=false, A=false, S=false, D=false}
local flyTouchUp, flyTouchDown, flyTouchBoost = false, false, false
local flyLean = 0
local flyBank = 0
local flyCurrentVelocity = Vector3.zero
local flyBoosting = false
local flySupersonic = false
local flyTrail
local flyTrailAttachments = {}
local lastBoomTime = 0
local normalFov = 70
-- Small, short-lived camera impulse for each sonic boom.
local boomShake = 0
local boomShakeClock = 0
RunService:BindToRenderStep("AbyssBoomCameraShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if boomShake <= 0 then return end
    boomShakeClock += dt
    local amount = boomShake
    local camera = workspace.CurrentCamera
    if camera then
        local t = boomShakeClock * 34
        local x = (math.noise(t, 1, 0) - 0.5) * 2 * amount
        local y = (math.noise(0, t, 2) - 0.5) * 2 * amount
        camera.CFrame = camera.CFrame * CFrame.new(x, y, 0)
            * CFrame.Angles(math.rad(y * 1.8), math.rad(x * 1.4), math.rad(x * 1.1))
    end
    boomShake = math.max(0, boomShake - dt * 2.8)
    if boomShake == 0 then boomShakeClock = 0 end
end)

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
    BackgroundColor3 = Color3.fromRGB(229, 25, 45),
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

local flyHandlingButton = make("TextButton", {
    Position = UDim2.fromOffset(16, 368),
    Size = UDim2.fromOffset(170, 29),
    BackgroundColor3 = Color3.fromRGB(30, 14, 18),
    Text = "HANDLING: BALANCED",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, flyHandlingButton)

local flyBoostButton = make("TextButton", {
    Position = UDim2.fromOffset(196, 368),
    Size = UDim2.fromOffset(170, 29),
    BackgroundColor3 = Color3.fromRGB(30, 14, 18),
    Text = "BOOST: 2.35X",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, flyBoostButton)

local flyHintLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 402),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "WASD MOVE  •  SPACE UP  •  LEFT CTRL DOWN  •  X BRAKE  •  SHIFT BOOST",
    TextColor3 = Color3.fromRGB(155, 165, 180),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local flySlower = make("TextButton", {
    Position = UDim2.fromOffset(16, 314),
    Size = UDim2.fromOffset(170, 27),
    BackgroundColor3 = Color3.fromRGB(22, 17, 21),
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
    BackgroundColor3 = Color3.fromRGB(22, 17, 21),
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
        -- Arms hang lower and fold inward so the hands sit around the waist.
        poseJoint("Right Shoulder",
            CFrame.Angles(math.rad(-18) + sway, math.rad(-32), math.rad(48)))
        poseJoint("Left Shoulder",
            CFrame.Angles(math.rad(-18) - sway, math.rad(32), math.rad(-48)))
        poseJoint("Right Hip", CFrame.Angles(math.rad(-8), 0, math.rad(2)))
        poseJoint("Left Hip", CFrame.Angles(math.rad(-8), 0, math.rad(-2)))
        poseJoint("RootJoint", CFrame.Angles(flyLean, 0, flyBank))
        poseJoint("Neck", CFrame.Angles(math.rad(-8) - flyLean * 0.12, 0, -flyBank * 0.2))
    else
        -- Elbows bend inward and forearms settle across the front of the waist.
        poseJoint("RightShoulder",
            CFrame.Angles(math.rad(-18) + sway, math.rad(-30), math.rad(42)))
        poseJoint("LeftShoulder",
            CFrame.Angles(math.rad(-18) - sway, math.rad(30), math.rad(-42)))
        poseJoint("RightElbow", CFrame.Angles(math.rad(-82), 0, math.rad(-10)))
        poseJoint("LeftElbow", CFrame.Angles(math.rad(-82), 0, math.rad(10)))
        poseJoint("RightWrist", CFrame.Angles(math.rad(16), 0, math.rad(-8)))
        poseJoint("LeftWrist", CFrame.Angles(math.rad(16), 0, math.rad(8)))
        poseJoint("RightHip", CFrame.Angles(math.rad(-7), 0, math.rad(2)))
        poseJoint("LeftHip", CFrame.Angles(math.rad(-7), 0, math.rad(-2)))
        poseJoint("Waist", CFrame.Angles(flyLean, 0, flyBank))
        poseJoint("Neck", CFrame.Angles(math.rad(-7) - flyLean * 0.12, 0, -flyBank * 0.2))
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
    if now - lastBoomTime < 0.26 then return end
    lastBoomTime = now
    boomShake = math.max(boomShake, 0.48)
    boomShakeClock = 0

    local TweenService = game:GetService("TweenService")
    local Debris = game:GetService("Debris")
    local origin = flyRoot.Position
    local travel = flyCurrentVelocity.Magnitude > 1 and flyCurrentVelocity.Unit or flyRoot.CFrame.LookVector
    local forward = CFrame.lookAt(origin, origin + travel)
    local white = Color3.fromRGB(250, 253, 255)
    local ice = Color3.fromRGB(211, 239, 255)
    local blue = Color3.fromRGB(132, 202, 255)

    local function visualPart(name, shape, size, color, transparency, frame, material)
        local part = Instance.new("Part")
        part.Name = name
        part.Shape = shape
        part.Material = material or Enum.Material.Neon
        part.Color = color
        part.Transparency = transparency
        part.Size = size
        part.CFrame = frame
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Parent = workspace
        return part
    end

    -- A crisp white flash gives the boom its unmistakable pressure-pop.
    local flash = visualPart("GhostSonicFlash", Enum.PartType.Ball,
        Vector3.new(2.5, 2.5, 2.5), white, 0.02, CFrame.new(origin))
    local flashLight = Instance.new("PointLight")
    flashLight.Color = white
    flashLight.Brightness = 8
    flashLight.Range = 26
    flashLight.Shadows = false
    flashLight.Parent = flash
    TweenService:Create(flash, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = Vector3.new(18, 18, 18), Transparency = 1
    }):Play()
    TweenService:Create(flashLight, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Brightness = 0, Range = 0
    }):Play()
    Debris:AddItem(flash, 0.27)

    -- Layered expanding white air shells create a bright, soft-edged pressure wave.
    local shellSpecs = {
        {size = 3, finish = 38, color = white, transparency = 0.48, duration = 0.42},
        {size = 2, finish = 30, color = ice, transparency = 0.62, duration = 0.52},
        {size = 1.5, finish = 46, color = blue, transparency = 0.78, duration = 0.58},
    }
    for index, spec in ipairs(shellSpecs) do
        local shell = visualPart("GhostPressureBloom", Enum.PartType.Ball,
            Vector3.new(spec.size, spec.size, spec.size), spec.color, spec.transparency, CFrame.new(origin))
        TweenService:Create(shell, TweenInfo.new(spec.duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = Vector3.new(spec.finish, spec.finish, spec.finish),
            Transparency = 1
        }):Play()
        Debris:AddItem(shell, spec.duration + 0.06)
    end

    -- Volumetric shock shell: several ellipsoids expand in the flight direction,
    -- so the pressure front reads as a 3D bubble rather than a flat plate.
    local shellFrame = forward * CFrame.Angles(0, math.rad(90), 0)
    local volumeSpecs = {
        {start = Vector3.new(2.2, 5.5, 5.5), finish = Vector3.new(9, 42, 42), color = white, alpha = 0.16, time = 0.38},
        {start = Vector3.new(1.4, 4.2, 4.2), finish = Vector3.new(6, 34, 34), color = ice, alpha = 0.28, time = 0.46},
        {start = Vector3.new(3.2, 3.2, 3.2), finish = Vector3.new(24, 24, 24), color = blue, alpha = 0.62, time = 0.52},
    }
    for _, spec in ipairs(volumeSpecs) do
        local volume = visualPart("GhostVolumetricShockwave", Enum.PartType.Ball,
            spec.start, spec.color, spec.alpha, shellFrame)
        TweenService:Create(volume, TweenInfo.new(spec.time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = spec.finish,
            Transparency = 1,
            CFrame = shellFrame * CFrame.new(0, 0, -5)
        }):Play()
        Debris:AddItem(volume, spec.time + 0.06)
    end

    -- 3D torus bands form a rounded, layered pressure edge around the bubble.
    for index = 1, 3 do
        local ringPart = visualPart("Ghost3DPressureBand", Enum.PartType.Ball,
            Vector3.new(1, 1, 1), index == 2 and blue or white,
            0.18 + index * 0.12,
            forward * CFrame.new(0, 0, -index * 0.7))
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.Torus
        mesh.Scale = Vector3.new(7 + index * 1.5, 7 + index * 1.5, 1.1)
        mesh.Parent = ringPart
        TweenService:Create(mesh, TweenInfo.new(0.42 + index * 0.045, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Scale = Vector3.new(21 + index * 5, 21 + index * 5, 2.4),
        }):Play()
        TweenService:Create(ringPart, TweenInfo.new(0.48 + index * 0.045, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Transparency = 1,
            CFrame = ringPart.CFrame * CFrame.new(0, 0, -3)
        }):Play()
        Debris:AddItem(ringPart, 0.58)
    end

    -- Short white pressure rays shoot outward, then dissolve cleanly.
    for index = 1, 16 do
        local angle = (math.pi * 2 / 16) * index
        local direction = forward.RightVector * math.cos(angle) + forward.UpVector * math.sin(angle)
        local startPos = origin + direction * 2.5
        local streak = visualPart("GhostPressureRay", Enum.PartType.Block,
            Vector3.new(0.055, 0.055, 2.8),
            index % 4 == 0 and ice or white,
            0.08,
            CFrame.lookAt(startPos, startPos + direction))
        TweenService:Create(streak, TweenInfo.new(0.27, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = Vector3.new(0.02, 0.02, 8),
            Transparency = 1,
            CFrame = CFrame.lookAt(origin + direction * 7, origin + direction * 15)
        }):Play()
        Debris:AddItem(streak, 0.34)
    end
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
    for key in pairs(flyHeld) do
        flyHeld[key] = false
    end
    flyTouchUp, flyTouchDown, flyTouchBoost = false, false, false
    setFlyTrail(false)
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = normalFov end
    flyToggle.Text = "ENABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(229, 25, 45)
    flyStatusLabel.Text = "STATUS: STANDBY"
    flyStatusLabel.TextColor3 = Color3.fromRGB(175, 180, 190)
    if flyRenderConnection then flyRenderConnection:Disconnect(); flyRenderConnection = nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyOrientation then flyOrientation:Destroy(); flyOrientation = nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment = nil end
    resetThraggPose()
    flyLean = 0
    flyBank = 0
    flySupersonic = false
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
    flyLean = 0
    flyBank = 0
    flySupersonic = false
    normalFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
    setFlyTrail(true)
    flyToggle.Text = "DISABLE THRAGG FLY  [F]"
    flyToggle.BackgroundColor3 = Color3.fromRGB(255, 59, 78)
    flyStatusLabel.Text = "STATUS: FLIGHT ACTIVE"
    flyStatusLabel.TextColor3 = Color3.fromRGB(255, 135, 145)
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
        local boostStarted = boostHeld and not flyBoosting
        if boostStarted then makeSonicBoom() end
        flyBoosting = boostHeld

        direction += Vector3.new(0, vertical, 0)
        if direction.Magnitude > 1 then direction = direction.Unit end
        local braking = UserInputService:IsKeyDown(Enum.KeyCode.X)
        local maxSpeed = flySpeed * (boostHeld and flyBoostMultiplier or 1)
        local desiredVelocity = braking and Vector3.zero or direction * maxSpeed

        -- Frame-rate-independent acceleration with a selectable handling profile.
        local moving = direction.Magnitude > 0.01
        local agile = flyHandling == "AGILE"
        local acceleration = braking and 32
            or (boostHeld and (agile and 15 or 9)
            or (moving and (agile and 20 or 13) or (agile and 25 or 17)))
        local alpha = 1 - math.exp(-acceleration * deltaTime)
        flyCurrentVelocity = flyCurrentVelocity:Lerp(desiredVelocity, alpha)
        flyVelocity.VectorVelocity = flyCurrentVelocity

        local currentSpeed = flyCurrentVelocity.Magnitude
        local nowSupersonic = currentSpeed >= flySpeed * 1.25 and boostHeld
        -- Keep firing while the player sustains supersonic boost, not just on entry.
        if nowSupersonic then makeSonicBoom() end
        flySupersonic = nowSupersonic
        local speedRatio = math.clamp(currentSpeed / math.max(flySpeed, 1), 0, flyBoostMultiplier)
        local targetFov = normalFov + (boostHeld and 24 or 0) + math.max(0, speedRatio - 1) * 7
        camera.FieldOfView += (targetFov - camera.FieldOfView) * (1 - math.exp(-7 * deltaTime))

        -- Keep the root upright and yaw-aligned; animate the torso for the forward lean.
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.01 then
            flyOrientation.CFrame = CFrame.lookAt(flyRoot.Position, flyRoot.Position + flatLook.Unit)
        end

        -- Pitch and bank follow the actual flight vector, not just the pressed keys.
        local localFlightDirection = flyRoot.CFrame:VectorToObjectSpace(direction)
        local forwardAmount = math.clamp(-localFlightDirection.Z, -1, 1)
        local sideAmount = math.clamp(localFlightDirection.X, -1, 1)
        local desiredLean = forwardAmount >= 0
            and -math.rad(34) * forwardAmount
            or math.rad(15) * -forwardAmount
        local desiredBank = -math.rad(19) * sideAmount
        local poseResponse = 1 - math.exp(-8.5 * deltaTime)
        flyLean += (desiredLean - flyLean) * poseResponse
        flyBank += (desiredBank - flyBank) * poseResponse
        local status = braking and "BRAKING" or (boostHeld and "BOOST ACTIVE" or (moving and "CRUISING" or "HOVERING"))
        flyStatusLabel.Text = string.format("STATUS: %s  //  %.0f STUDS/S", status, currentSpeed)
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

flyHandlingButton.Activated:Connect(function()
    flyHandling = flyHandling == "BALANCED" and "AGILE" or "BALANCED"
    flyHandlingButton.Text = "HANDLING: " .. flyHandling
    flyHandlingButton.BackgroundColor3 = flyHandling == "AGILE"
        and Color3.fromRGB(76, 48, 24) or Color3.fromRGB(30, 14, 18)
end)

flyBoostButton.Activated:Connect(function()
    flyBoostMultiplier = flyBoostMultiplier >= 2.8 and 1.8
        or (flyBoostMultiplier >= 2.3 and 2.8 or 2.35)
    flyBoostButton.Text = string.format("BOOST: %.2fX", flyBoostMultiplier)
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
    BackgroundColor3 = Color3.fromRGB(17,17,23),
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
    BackgroundColor3 = Color3.fromRGB(229,25,45),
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
    BackgroundColor3 = Color3.fromRGB(24,18,22),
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



-- ABYSS ESP // local visual aid for your own Roblox experience.
-- This does not create a player list or browser; it only marks characters in-world.
local espEnabled = false
local espObjects = {}
local addedPlayers = {}
local espShowDistance = true
local espShowHighlight = true
local ESP_MAX_DISTANCE = 600
local espRangeSteps = {250, 400, 600}
local espRangeIndex = 3
local espUpdateClock = 0

local espHeader = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 646),
    Size = UDim2.fromOffset(350, 18),
    Font = Enum.Font.GothamBlack,
    Text = "GHOST PLAYER ESP  //  LIVE STATUS",
    TextColor3 = red,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local function makeEspOption(text, x, y)
    local button = make("TextButton", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(170, 29),
        BackgroundColor3 = Color3.fromRGB(34, 42, 54),
        Text = text,
        TextColor3 = Color3.fromRGB(232, 239, 249),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
    make("UIStroke", {Color = Color3.fromRGB(110, 130, 155), Transparency = 0.55, Thickness = 1}, button)
    return button
end

local espToggle = makeEspOption("ESP  •  OFF", 16, 670)
local espDistanceButton = makeEspOption("DISTANCE  •  ON", 196, 670)
local espHighlightButton = makeEspOption("HIGHLIGHT  •  ON", 16, 706)
local espRangeButton = makeEspOption("RANGE  •  600", 196, 706)

local function setEspOption(button, label, enabled)
    button.Text = label .. (enabled and "  •  ON" or "  •  OFF")
    button.BackgroundColor3 = enabled and Color3.fromRGB(42, 76, 68) or Color3.fromRGB(34, 42, 54)
end

local function clearEsp(target)
    local objects = espObjects[target]
    if not objects then return end
    if objects.highlight then objects.highlight:Destroy() end
    if objects.bounds then objects.bounds:Destroy() end
    if objects.billboard then objects.billboard:Destroy() end
    espObjects[target] = nil
end

local function getEspColor(target)
    if addedPlayers[target] then
        return Color3.fromRGB(68, 220, 158)
    end
    if player.Team ~= nil and target.Team == player.Team then
        return Color3.fromRGB(92, 180, 255)
    end
    if target.Team ~= nil then
        return target.TeamColor.Color
    end
    return Color3.fromRGB(174, 190, 255)
end

local function addEsp(target)
    if target == player or not espEnabled or not target.Character then return end
    clearEsp(target)
    local character = target.Character
    local head = character:FindFirstChild("Head")
    if not head then return end

    local tint = getEspColor(target)
    local highlight = Instance.new("Highlight")
    highlight.Name = "GhostPlayerHighlight"
    highlight.Adornee = character
    -- Markers respect world geometry and do not show through walls.
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.FillColor = tint
    highlight.OutlineColor = tint:Lerp(Color3.new(1, 1, 1), 0.48)
    highlight.FillTransparency = 0.86
    highlight.OutlineTransparency = 0.12
    highlight.Enabled = espShowHighlight
    highlight.Parent = character

    local root = character:FindFirstChild("HumanoidRootPart")
    local bounds = nil
    if root then
        bounds = Instance.new("BoxHandleAdornment")
        bounds.Name = "GhostPlayerBounds"
        bounds.Adornee = root
        bounds.AlwaysOnTop = false
        bounds.ZIndex = 2
        bounds.Transparency = 0.28
        bounds.Color3 = tint
        local boundsCFrame, boundsSize = character:GetBoundingBox()
        bounds.CFrame = root.CFrame:ToObjectSpace(boundsCFrame)
        bounds.Size = boundsSize + Vector3.new(0.12, 0.12, 0.12)
        bounds.Parent = root
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "GhostPlayerCard"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(208, 58)
    billboard.StudsOffset = Vector3.new(0, 3.15, 0)
    billboard.AlwaysOnTop = false
    billboard.MaxDistance = ESP_MAX_DISTANCE
    billboard.LightInfluence = 0
    billboard.Parent = playerGui

    local card = Instance.new("Frame")
    card.Name = "Card"
    card.Size = UDim2.fromScale(1, 1)
    card.BackgroundColor3 = Color3.fromRGB(9, 13, 19)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
    card.Parent = billboard
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
    local stroke = Instance.new("UIStroke")
    stroke.Color = tint
    stroke.Transparency = 0.28
    stroke.Thickness = 1
    stroke.Parent = card

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.BackgroundTransparency = 1
    nameLabel.Position = UDim2.fromOffset(9, 4)
    nameLabel.Size = UDim2.new(1, -18, 0, 18)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = target.DisplayName
    nameLabel.TextColor3 = Color3.fromRGB(245, 248, 255)
    nameLabel.TextSize = 12
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.Parent = card

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "Info"
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.fromOffset(9, 22)
    infoLabel.Size = UDim2.new(1, -18, 0, 13)
    infoLabel.Font = Enum.Font.GothamMedium
    infoLabel.Text = "PLAYER"
    infoLabel.TextColor3 = Color3.fromRGB(180, 193, 211)
    infoLabel.TextSize = 10
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.Parent = card

    local healthTrack = Instance.new("Frame")
    healthTrack.Name = "HealthTrack"
    healthTrack.Position = UDim2.fromOffset(9, 43)
    healthTrack.Size = UDim2.new(1, -18, 0, 6)
    healthTrack.BackgroundColor3 = Color3.fromRGB(48, 51, 59)
    healthTrack.BorderSizePixel = 0
    healthTrack.Parent = card
    Instance.new("UICorner", healthTrack).CornerRadius = UDim.new(1, 0)
    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.Size = UDim2.fromScale(1, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(74, 205, 132)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthTrack
    Instance.new("UICorner", healthFill).CornerRadius = UDim.new(1, 0)

    espObjects[target] = {
        highlight = highlight, bounds = bounds, billboard = billboard, card = card,
        name = nameLabel, info = infoLabel, stroke = stroke,
        healthFill = healthFill, character = character,
    }
end

local function refreshEsp()
    if not espEnabled then
        for target in pairs(espObjects) do clearEsp(target) end
        return
    end
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local objects = espObjects[target]
            if not objects or objects.character ~= target.Character
                or not objects.billboard.Parent or not objects.highlight.Parent then
                addEsp(target)
            end
        end
    end
    for target in pairs(espObjects) do
        if not target.Parent or target == player then clearEsp(target) end
    end
end

espToggle.Activated:Connect(function()
    espEnabled = not espEnabled
    setEspOption(espToggle, "ESP", espEnabled)
    refreshEsp()
end)
espDistanceButton.Activated:Connect(function()
    espShowDistance = not espShowDistance
    setEspOption(espDistanceButton, "DISTANCE", espShowDistance)
end)
espHighlightButton.Activated:Connect(function()
    espShowHighlight = not espShowHighlight
    setEspOption(espHighlightButton, "HIGHLIGHT", espShowHighlight)
    for _, objects in pairs(espObjects) do
        objects.highlight.Enabled = espShowHighlight
    end
end)

espRangeButton.Activated:Connect(function()
    espRangeIndex = (espRangeIndex % #espRangeSteps) + 1
    ESP_MAX_DISTANCE = espRangeSteps[espRangeIndex]
    espRangeButton.Text = "RANGE  •  " .. tostring(ESP_MAX_DISTANCE)
end)

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(0.35)
        if espEnabled then addEsp(target) end
    end)
end)
Players.PlayerRemoving:Connect(function(target)
    clearEsp(target)
    addedPlayers[target] = nil
end)
for _, target in ipairs(Players:GetPlayers()) do
    if target ~= player then
        target.CharacterAdded:Connect(function()
            task.wait(0.35)
            if espEnabled then addEsp(target) end
        end)
    end
end

-- Throttled updates keep the name cards responsive without per-frame UI work.
RunService.Heartbeat:Connect(function(dt)
    if not espEnabled then return end
    espUpdateClock += dt
    if espUpdateClock < 0.1 then return end
    espUpdateClock = 0

    local localRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not localRoot then return end

    for target, objects in pairs(espObjects) do
        local character = target.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not objects.card.Parent then
            clearEsp(target)
        else
            local distance = (localRoot.Position - root.Position).Magnitude
            objects.billboard.Enabled = distance <= ESP_MAX_DISTANCE
            local tint = getEspColor(target)
            objects.highlight.FillColor = tint
            objects.highlight.OutlineColor = tint:Lerp(Color3.new(1, 1, 1), 0.48)
            objects.highlight.Enabled = espShowHighlight
            objects.stroke.Color = tint
            if objects.bounds and objects.bounds.Parent then
                objects.bounds.Color3 = tint
                local boxCFrame, boxSize = character:GetBoundingBox()
                objects.bounds.CFrame = root.CFrame:ToObjectSpace(boxCFrame)
                objects.bounds.Size = boxSize + Vector3.new(0.12, 0.12, 0.12)
            end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and objects.healthFill then
                local healthRatio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                objects.healthFill.Size = UDim2.new(healthRatio, 0, 1, 0)
                objects.healthFill.BackgroundColor3 =
                    healthRatio > 0.6 and Color3.fromRGB(74, 205, 132)
                    or (healthRatio > 0.3 and Color3.fromRGB(235, 183, 74) or Color3.fromRGB(220, 75, 82))
            end

            local addedMark = addedPlayers[target] and "  ★ ADDED" or ""
            local teamName = target.Team and target.Team.Name or "PLAYER"
            local distanceText = espShowDistance and string.format("  •  %d studs", math.floor(distance + 0.5)) or ""
            local healthText = humanoid and string.format("  •  %d/%d HP", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth)) or ""
            objects.name.Text = target.DisplayName .. addedMark
            objects.info.Text = teamName .. healthText .. distanceText
        end
    end
end)

-- SCROLLABLE CONTENT // mouse wheel, touch drag, and scrollbar.
-- Keep the title bar fixed while the controls below it scroll.
local scrollBody = make("ScrollingFrame", {
    Name = "ControlsScroll",
    Position = UDim2.fromOffset(112, 66),
    Size = UDim2.new(1, -122, 1, -74),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 7,
    ScrollBarImageColor3 = red,
    CanvasSize = UDim2.fromOffset(1100, 850),
    AutomaticCanvasSize = Enum.AutomaticSize.None,
    ScrollingDirection = Enum.ScrollingDirection.XY,
    Active = true,
}, panel)


make("UICorner", {CornerRadius = UDim.new(0, 9)}, scrollBody)
make("UIStroke", {Color = Color3.fromRGB(60, 25, 32), Thickness = 1, Transparency = 0.25}, scrollBody)

-- Consistent premium hover feedback for buttons and a cleaner input finish.
local TweenService = game:GetService("TweenService")
for _, item in ipairs(panel:GetDescendants()) do
    if item:IsA("TextButton") then
        if not item:FindFirstChildOfClass("UICorner") then
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, item)
        end
        local baseColor = Color3.fromRGB(65, 71, 80)
        item.AutoButtonColor = false
        item.MouseEnter:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), {
                BackgroundColor3 = Color3.fromRGB(117, 127, 139)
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
        make("UIStroke", {Color = Color3.fromRGB(65, 38, 45), Thickness = 1, Transparency = 0.55}, item)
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
        child.Position = UDim2.new(p.X.Scale, p.X.Offset + 180, p.Y.Scale, p.Y.Offset - 49)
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
            BackgroundColor3 = accent and Color3.fromRGB(110, 11, 23) or Color3.fromRGB(24, 26, 31),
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
    Position = UDim2.fromOffset(570, 8),
    Size = UDim2.fromOffset(510, 520),
    BackgroundColor3 = Color3.fromRGB(18, 19, 23),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, playerTools)
make("UIStroke", {Color = Color3.fromRGB(74, 25, 35), Transparency = 0.25, Thickness = 1}, playerTools)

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
    BackgroundColor3 = Color3.fromRGB(110, 11, 23),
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
                Size = UDim2.new(1, -4, 0, 46),
                BackgroundColor3 = Color3.fromRGB(25, 31, 41),
                Text = string.format("  %s  @%s  |  %s", target.DisplayName, target.Name, healthText),
                TextColor3 = Color3.fromRGB(240, 245, 252),
                TextSize = 11,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                AutoButtonColor = false,
            }, playerList)
            make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
            local addButton = make("TextButton", {
                Name = "AddPlayer",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -7, 0.5, 0),
                Size = UDim2.fromOffset(72, 30),
                BackgroundColor3 = addedPlayers[target] and Color3.fromRGB(28, 105, 77) or Color3.fromRGB(53, 65, 83),
                Text = addedPlayers[target] and "★ ADDED" or "+ ADD",
                TextColor3 = Color3.fromRGB(245, 250, 255),
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                BorderSizePixel = 0,
                AutoButtonColor = true,
            }, row)
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, addButton)
            row.Activated:Connect(function() spectatePlayer(target) end)
            addButton.Activated:Connect(function()
                addedPlayers[target] = not addedPlayers[target] or nil
                local isAdded = addedPlayers[target] == true
                addButton.Text = isAdded and "★ ADDED" or "+ ADD"
                addButton.BackgroundColor3 = isAdded and Color3.fromRGB(28, 105, 77) or Color3.fromRGB(53, 65, 83)
                playerCountLabel.Text = string.format("PLAYERS: %d   •   ADDED: %d", count, (function()
                    local total = 0
                    for _ in pairs(addedPlayers) do total += 1 end
                    return total
                end)())
                if espEnabled then refreshEsp() end
            end)

            if humanoid then
                humanoid.HealthChanged:Connect(function(health)
                    if row.Parent then
                        row.Text = string.format("  %s  @%s  |  %d HP",
                            target.DisplayName, target.Name, math.floor(health + 0.5))
                    end
                end)
            end
        end
    end

    local addedCount = 0
    for target in pairs(addedPlayers) do
        if not target.Parent then addedPlayers[target] = nil else addedCount += 1 end
    end
    playerCountLabel.Text = string.format("PLAYERS: %d   •   ADDED: %d   //   SELECT TO SPECTATE", count, addedCount)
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


-- ABYSS LAUNCHER-STYLE SIDEBAR // fixed navigation for the main workspace.
local sidebar = make("Frame", {
    Name = "AbyssSidebar",
    Position = UDim2.fromOffset(8, 66),
    Size = UDim2.new(0, 92, 1, -74),
    BackgroundColor3 = Color3.fromRGB(9, 8, 12),
    BorderSizePixel = 0,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, sidebar)
make("UIStroke", {Color = Color3.fromRGB(42, 18, 25), Thickness = 1, Transparency = 0.08}, sidebar)

local logoMark = make("TextLabel", {
    Position = UDim2.fromOffset(27, 14),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = Color3.fromRGB(31, 8, 15),
    Text = "◈",
    TextColor3 = Color3.fromRGB(230, 236, 243),
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    BorderSizePixel = 0,
}, sidebar)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, logoMark)
make("UIStroke", {Color = Color3.fromRGB(229, 25, 45), Thickness = 1, Transparency = 0.25}, logoMark)

local sidebarBrand = make("TextLabel", {
    Name = "GhostBrand",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 59),
    Size = UDim2.new(1, 0, 0, 18),
    Font = Enum.Font.GothamBlack,
    Text = "G H O S T",
    TextColor3 = Color3.fromRGB(245, 248, 252),
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Center,
}, sidebar)
make("TextLabel", {
    Name = "GhostSubtitle",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 77),
    Size = UDim2.new(1, 0, 0, 12),
    Font = Enum.Font.Gotham,
    Text = "PERSONAL CONTROL",
    TextColor3 = Color3.fromRGB(153, 163, 176),
    TextSize = 7,
    TextXAlignment = Enum.TextXAlignment.Center,
}, sidebar)

make("Frame", {
    Position = UDim2.fromOffset(12, 80),
    Size = UDim2.new(1, -24, 0, 1),
    BackgroundColor3 = Color3.fromRGB(47, 22, 29),
    BorderSizePixel = 0,
}, sidebar)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 89),
    Size = UDim2.new(1, -28, 0, 18),
    Font = Enum.Font.GothamBold,
    Text = "MENU",
    TextColor3 = Color3.fromRGB(128, 112, 119),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)

local navButtons = {}
local activeNav = nil
local function addNavButton(label, sublabel, y, canvasX, canvasY)
    local button = make("TextButton", {
        Name = "Nav_" .. label:gsub("%s+", ""),
        Position = UDim2.fromOffset(8, y),
        Size = UDim2.new(1, -16, 0, 48),
        BackgroundColor3 = Color3.fromRGB(15, 12, 17),
        BackgroundTransparency = 1,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, button)
    local marker = make("Frame", {
        Position = UDim2.fromOffset(0, 9),
        Size = UDim2.fromOffset(3, 30),
        BackgroundColor3 = Color3.fromRGB(229, 25, 45),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, button)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 5),
        Size = UDim2.new(1, 0, 0, 36),
        Font = Enum.Font.GothamMedium,
        Text = ({MOVEMENT="⚙", FLIGHT="✧", VISUALS="◉", PLAYERS="♙", MUSIC="♫"})[label] or "•",
        TextColor3 = Color3.fromRGB(225, 232, 240),
        TextSize = 23,
        TextXAlignment = Enum.TextXAlignment.Center,
    }, button)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 31),
        Size = UDim2.new(1, 0, 0, 12),
        Font = Enum.Font.GothamBold,
        Text = ({MOVEMENT="MOVE", FLIGHT="FLY", VISUALS="VIEW", PLAYERS="USERS", MUSIC="AUDIO"})[label] or label,
        TextColor3 = Color3.fromRGB(125, 115, 120),
        TextSize = 7,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    local entry = {button = button, marker = marker, label = label}
    navButtons[#navButtons + 1] = entry
    return button
end

addNavButton("MOVEMENT", "Speed / jump / extras", 108, 0, 0)
addNavButton("FLIGHT", "Thragg flight module", 160, 0, 175)
addNavButton("VISUALS", "Camera / field of view", 212, 0, 470)
addNavButton("PLAYERS", "Live server browser", 264, 560, 0)
addNavButton("MUSIC", "Local audio player", 316, 560, 820)

make("Frame", {
    Position = UDim2.new(0, 12, 1, -68),
    Size = UDim2.new(1, -24, 0, 1),
    BackgroundColor3 = Color3.fromRGB(47, 22, 29),
    BorderSizePixel = 0,
}, sidebar)
local sessionDot = make("Frame", {
    Position = UDim2.new(0, 15, 1, -48),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Color3.fromRGB(61, 220, 132),
    BorderSizePixel = 0,
}, sidebar)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, sessionDot)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 29, 1, -54),
    Size = UDim2.new(1, -40, 0, 18),
    Font = Enum.Font.GothamBold,
    Text = "LOCAL SESSION",
    TextColor3 = Color3.fromRGB(190, 184, 188),
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 29, 1, -38),
    Size = UDim2.new(1, -40, 0, 14),
    Font = Enum.Font.Gotham,
    Text = "CLIENT READY",
    TextColor3 = Color3.fromRGB(112, 125, 116),
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)

-- Default active destination.
navButtons[1].button.BackgroundColor3 = Color3.fromRGB(132, 142, 154)
navButtons[1].button.BackgroundTransparency = 0.22
navButtons[1].marker.BackgroundTransparency = 0
activeNav = navButtons[1]


-- ABYSS CLIENT EXPANSION // local-only quality-of-life and character presentation.
-- This remains a single LocalScript. No server-only features are included: no admin actions on other players, persistence, remotes, or server commands. Player list and spectating are local camera/UI features only.
local clientEnhancements = make("Frame", {
    Name = "ClientEnhancements",
    Position = UDim2.fromOffset(570, 540),
    Size = UDim2.fromOffset(510, 244),
    BackgroundColor3 = Color3.fromRGB(15, 13, 18),
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, clientEnhancements)
make("UIStroke", {Color = Color3.fromRGB(74, 25, 35), Transparency = 0.2, Thickness = 1}, clientEnhancements)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 10),
    Size = UDim2.new(1, -32, 0, 22),
    Font = Enum.Font.GothamBlack,
    Text = "CLIENT ENHANCEMENTS",
    TextColor3 = red,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, clientEnhancements)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 34),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "LOCAL MOVEMENT / CAMERA / CHARACTER PRESENTATION",
    TextColor3 = Color3.fromRGB(155, 145, 151),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, clientEnhancements)

local enhancementButtons = {}

local function enhancementButton(key, label, x, y, width, callback)
    local b = make("TextButton", {
        Name = "Enhance_" .. key,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, 34),
        BackgroundColor3 = Color3.fromRGB(31, 14, 20),
        Text = label .. "  [OFF]",
        TextColor3 = Color3.fromRGB(245, 240, 242),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, clientEnhancements)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
    make("UIStroke", {Color = Color3.fromRGB(92, 27, 40), Transparency = 0.35, Thickness = 1}, b)
    enhancementButtons[key] = b
    b.Activated:Connect(callback)
    return b
end

local function setEnhancementButton(key, label, enabled)
    local b = enhancementButtons[key]
    if not b then return end
    b.Text = label .. (enabled and "  [ON]" or "  [OFF]")
    b.BackgroundColor3 = enabled and Color3.fromRGB(105, 13, 29) or Color3.fromRGB(31, 14, 20)
end

local staminaBack = make("Frame", {
    Position = UDim2.fromOffset(16, 128),
    Size = UDim2.fromOffset(478, 10),
    BackgroundColor3 = Color3.fromRGB(40, 35, 40),
    BorderSizePixel = 0,
}, clientEnhancements)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, staminaBack)
local staminaFill = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(229, 25, 45),
    BorderSizePixel = 0,
}, staminaBack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, staminaFill)
local staminaLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 141),
    Size = UDim2.fromOffset(230, 16),
    Font = Enum.Font.Gotham,
    Text = "STAMINA  100%",
    TextColor3 = Color3.fromRGB(185, 175, 181),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, clientEnhancements)
local sprintHintLabel = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 184),
    Size = UDim2.fromOffset(478, 16),
    Font = Enum.Font.GothamSemibold,
    Text = "HOLD RIGHT SHIFT TO SPRINT",
    TextColor3 = Color3.fromRGB(170, 155, 163),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, clientEnhancements)

enhancementButton("sprint", "SPRINT  [HOLD RSHIFT]", 16, 64, 230, function()
    enhancements.sprint = not enhancements.sprint
    setEnhancementButton("sprint", "SPRINT  [HOLD RSHIFT]", enhancements.sprint)
end)
setEnhancementButton("sprint", "SPRINT  [HOLD RSHIFT]", true)
enhancementButton("limbs", "PROCEDURAL LIMB MOTION", 264, 64, 230, function()
    enhancements.limbMotion = not enhancements.limbMotion
    setEnhancementButton("limbs", "PROCEDURAL LIMB MOTION", enhancements.limbMotion)
end)
enhancementButton("camera", "CAMERA MOTION", 16, 101, 230, function()
    enhancements.cameraEffects = not enhancements.cameraEffects
    setEnhancementButton("camera", "CAMERA MOTION", enhancements.cameraEffects)
end)

local fovReadout = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(264, 103),
    Size = UDim2.fromOffset(230, 22),
    Font = Enum.Font.GothamBold,
    Text = "FIELD OF VIEW  70°",
    TextColor3 = Color3.fromRGB(225, 215, 220),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Center,
}, clientEnhancements)

local fovDown = make("TextButton", {
    Position = UDim2.fromOffset(264, 151),
    Size = UDim2.fromOffset(108, 30),
    BackgroundColor3 = Color3.fromRGB(31, 14, 20),
    Text = "-  FOV",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, clientEnhancements)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, fovDown)
local fovUp = make("TextButton", {
    Position = UDim2.fromOffset(386, 151),
    Size = UDim2.fromOffset(108, 30),
    BackgroundColor3 = Color3.fromRGB(31, 14, 20),
    Text = "+  FOV",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, clientEnhancements)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, fovUp)

local function applyFov()
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = enhancements.fov
        fovReadout.Text = "FIELD OF VIEW  " .. tostring(enhancements.fov) .. "°"
    end
end
fovDown.Activated:Connect(function()
    enhancements.fov = math.clamp(enhancements.fov - 5, 50, 100)
    applyFov()
end)
fovUp.Activated:Connect(function()
    enhancements.fov = math.clamp(enhancements.fov + 5, 50, 100)
    applyFov()
end)

local rightShiftHeld = false
local function clearSprintInput()
    rightShiftHeld = false
    for key in pairs(flyHeld) do
        flyHeld[key] = false
    end
    flyTouchUp, flyTouchDown, flyTouchBoost = false, false, false
end
UserInputService.InputBegan:Connect(function(input)
    -- Right Shift is also used by Roblox's default shift-lock controls.
    -- Do not reject it merely because the default control marked it processed.
    if input.KeyCode == Enum.KeyCode.RightShift and not UserInputService:GetFocusedTextBox() then
        rightShiftHeld = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        rightShiftHeld = false
    end
end)
UserInputService.WindowFocusReleased:Connect(clearSprintInput)

-- PROCEDURAL LOCOMOTION // polished local walk, sprint, jump and landing presentation.
-- Motor6D transforms are layered after the Animator each simulation frame; no uploaded assets required.
local gaitMotors = {}
local gaitCharacter
local gaitClock = 0
local gaitBlend = 0
local jumpBlend = 0
local landingPulse = 0
local previousHumanoidState = Enum.HumanoidStateType.Running
local cameraSway = 0
local cameraBob = 0

local function refreshGaitMotors(character)
    gaitCharacter = character
    table.clear(gaitMotors)
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("Motor6D") then gaitMotors[obj.Name] = obj end
    end
    gaitClock, gaitBlend, jumpBlend, landingPulse = 0, 0, 0, 0
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    previousHumanoidState = humanoid and humanoid:GetState() or Enum.HumanoidStateType.Running
end

local function getGaitMotor(r6Name, r15Name)
    return gaitMotors[r6Name] or gaitMotors[r15Name]
end

local function layerPose(motor, pose)
    if motor and motor.Parent then
        motor.Transform = motor.Transform * pose
    end
end

if player.Character then refreshGaitMotors(player.Character) end
player.CharacterAdded:Connect(function(character)
    refreshGaitMotors(character)
    enhancements.stamina = 100
end)

RunService.PreSimulation:Connect(function(dt)
    dt = math.min(dt, 1 / 20)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or gaitCharacter ~= character then return end

    local move = humanoid.MoveDirection
    local moveAmount = math.clamp(move.Magnitude, 0, 1)
    local moving = moveAmount > 0.08
    if enhancements.stamina <= 0 then
        enhancements.stamina = 0
        sprintExhausted = true
    elseif sprintExhausted and enhancements.stamina >= 20 then
        sprintExhausted = false
    end

    local wantsSprint = enhancements.sprint and (rightShiftHeld or UserInputService.TouchEnabled)
    local sprinting = wantsSprint and not sprintExhausted and moving
        and humanoid.Health > 0 and not flying
    local baseSpeed = tonumber(speedBox.Text) or DEFAULT_SPEED

    if sprinting then
        enhancements.stamina = math.max(0, enhancements.stamina - 24 * dt)
        if enhancements.stamina <= 0 then
            enhancements.stamina = 0
            sprintExhausted = true
        end
        humanoid.WalkSpeed = math.min(baseSpeed * 1.65, 60)
    else
        enhancements.stamina = math.min(100, enhancements.stamina + 16 * dt)
        humanoid.WalkSpeed = baseSpeed
    end
    staminaFill.Size = UDim2.new(enhancements.stamina / 100, 0, 1, 0)
    staminaLabel.Text = "STAMINA  " .. tostring(math.floor(enhancements.stamina + 0.5)) .. "%"
    if sprintExhausted then
        sprintHintLabel.Text = "SPRINT EXHAUSTED  //  RECOVER TO 20%"
        sprintHintLabel.TextColor3 = Color3.fromRGB(255, 105, 115)
    elseif not enhancements.sprint then
        sprintHintLabel.Text = "SPRINT DISABLED  //  ENABLE IT ABOVE"
        sprintHintLabel.TextColor3 = Color3.fromRGB(170, 155, 163)
    elseif UserInputService.TouchEnabled then
        sprintHintLabel.Text = "AUTO SPRINT  //  MOVE TO RUN"
        sprintHintLabel.TextColor3 = Color3.fromRGB(255, 110, 125)
    elseif rightShiftHeld and moving then
        sprintHintLabel.Text = "SPRINT ACTIVE  //  RIGHT SHIFT"
        sprintHintLabel.TextColor3 = Color3.fromRGB(255, 110, 125)
    else
        sprintHintLabel.Text = "HOLD RIGHT SHIFT TO SPRINT"
        sprintHintLabel.TextColor3 = Color3.fromRGB(170, 155, 163)
    end

    local state = humanoid:GetState()
    if previousHumanoidState ~= Enum.HumanoidStateType.Landed and state == Enum.HumanoidStateType.Landed then
        landingPulse = 1
    end
    previousHumanoidState = state
    local airborne = state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall
        or state == Enum.HumanoidStateType.FallingDown
    local gaitEnabled = enhancements.limbMotion and moving and not airborne and not flying
    gaitBlend += ((gaitEnabled and 1 or 0) - gaitBlend) * math.min(dt * 10, 1)
    jumpBlend += ((airborne and not flying and 1 or 0) - jumpBlend) * math.min(dt * 8, 1)
    landingPulse = math.max(0, landingPulse - dt * 3.2)

    local horizontalVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
    local speedRatio = math.clamp(horizontalVelocity.Magnitude / math.max(baseSpeed, 1), 0, 1.8)
    local sprintRatio = sprinting and 1 or 0
    local cycleRate = (sprinting and 13.8 or 8.8) * math.clamp(speedRatio, 0.45, 1.55)
    gaitClock += dt * cycleRate
    local phase = gaitClock
    local stride = math.sin(phase)
    local opposite = math.sin(phase + math.pi)
    local lift = math.max(0, math.cos(phase * 2))
    local walkSwing = math.rad(25 + sprintRatio * 13)
    local armR = stride * walkSwing * gaitBlend
    local armL = opposite * walkSwing * gaitBlend
    local legR = opposite * walkSwing * gaitBlend
    local legL = stride * walkSwing * gaitBlend

    -- Lean subtly into lateral movement and forward acceleration.
    local localMove = root.CFrame:VectorToObjectSpace(move)
    local sideLean = math.clamp(localMove.X, -1, 1) * math.rad(7) * gaitBlend
    local forwardLean = -math.clamp(localMove.Z, -1, 1) * math.rad(sprinting and 9 or 4) * gaitBlend
    local bobScale = (sprinting and 0.12 or 0.065) * moveAmount * gaitBlend
    local bobWave = math.abs(math.sin(phase * 2)) * bobScale

    local shoulderR = getGaitMotor("Right Shoulder", "RightShoulder")
    local shoulderL = getGaitMotor("Left Shoulder", "LeftShoulder")
    local hipR = getGaitMotor("Right Hip", "RightHip")
    local hipL = getGaitMotor("Left Hip", "LeftHip")
    local kneeR = gaitMotors.RightKnee
    local kneeL = gaitMotors.LeftKnee
    local ankleR = gaitMotors.RightAnkle
    local ankleL = gaitMotors.LeftAnkle
    local elbowR = gaitMotors.RightElbow
    local elbowL = gaitMotors.LeftElbow
    local waist = getGaitMotor("RootJoint", "Waist")
    local neck = gaitMotors.Neck

    if not flying then
        -- Natural counter-swing, slightly bent elbows, knee lift and ankle follow-through.
        layerPose(shoulderR, CFrame.Angles(armR - math.rad(8) * jumpBlend, 0, sideLean * 0.35))
        layerPose(shoulderL, CFrame.Angles(armL - math.rad(8) * jumpBlend, 0, sideLean * 0.35))
        layerPose(elbowR, CFrame.Angles(-math.rad(12) - math.abs(armR) * 0.18, 0, 0))
        layerPose(elbowL, CFrame.Angles(-math.rad(12) - math.abs(armL) * 0.18, 0, 0))
        layerPose(hipR, CFrame.Angles(legR - math.rad(25) * jumpBlend + landingPulse * math.rad(8), 0, 0))
        layerPose(hipL, CFrame.Angles(legL - math.rad(25) * jumpBlend + landingPulse * math.rad(8), 0, 0))
        layerPose(kneeR, CFrame.Angles(math.rad(28) * lift * gaitBlend + math.rad(38) * jumpBlend, 0, 0))
        layerPose(kneeL, CFrame.Angles(math.rad(28) * math.max(0, math.cos(phase * 2 + math.pi)) * gaitBlend + math.rad(38) * jumpBlend, 0, 0))
        layerPose(ankleR, CFrame.Angles(-math.rad(10) * lift * gaitBlend, 0, 0))
        layerPose(ankleL, CFrame.Angles(-math.rad(10) * math.max(0, math.cos(phase * 2 + math.pi)) * gaitBlend, 0, 0))
        layerPose(waist, CFrame.Angles(forwardLean - math.rad(3) * jumpBlend + landingPulse * math.rad(3), 0, sideLean))
        layerPose(neck, CFrame.Angles(-forwardLean * 0.35, 0, -sideLean * 0.25))
    end

    local camera = workspace.CurrentCamera
    if camera then
        if enhancements.cameraEffects and not flying then
            local targetBob = math.sin(phase * 2) * bobScale * 0.65
            cameraBob += (targetBob - cameraBob) * math.min(dt * 10, 1)
            local targetSway = math.sin(phase) * math.rad(0.45) * moveAmount
            cameraSway += (targetSway - cameraSway) * math.min(dt * 8, 1)
            humanoid.CameraOffset = Vector3.new(sideLean * 0.035, cameraBob, 0)
            camera.FieldOfView = enhancements.fov + (sprinting and 4 or 0) + (airborne and 2 or 0)
        else
            cameraBob += (0 - cameraBob) * math.min(dt * 10, 1)
            cameraSway += (0 - cameraSway) * math.min(dt * 8, 1)
            humanoid.CameraOffset = Vector3.zero
            camera.FieldOfView = enhancements.fov
        end
    end
end)


-- ABYSS MUSIC // local-only audio player. Use an audio asset you have permission to play.
local musicPanel = make("Frame", {
    Name = "MusicPlayer",
    Position = UDim2.fromOffset(570, 820),
    Size = UDim2.fromOffset(510, 224),
    BackgroundColor3 = Color3.fromRGB(15, 13, 18),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, musicPanel)
make("UIStroke", {Color = Color3.fromRGB(74, 25, 35), Transparency = 0.2, Thickness = 1}, musicPanel)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 12),
    Size = UDim2.new(1, -32, 0, 24),
    Font = Enum.Font.GothamBlack,
    Text = "GHOST AUDIO PLAYER",
    TextColor3 = red,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, musicPanel)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 39),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "PASTE A ROBLOX AUDIO ASSET ID  //  LOCAL PLAYBACK",
    TextColor3 = Color3.fromRGB(155, 145, 151),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, musicPanel)

local musicIdBox = make("TextBox", {
    Position = UDim2.fromOffset(16, 68),
    Size = UDim2.new(1, -32, 0, 36),
    BackgroundColor3 = Color3.fromRGB(31, 25, 31),
    BackgroundTransparency = 0.08,
    Text = "",
    PlaceholderText = "Audio asset ID (numbers only)",
    TextColor3 = Color3.fromRGB(250, 245, 247),
    PlaceholderColor3 = Color3.fromRGB(145, 132, 140),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, musicPanel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, musicIdBox)

local musicPlay = make("TextButton", {
    Position = UDim2.fromOffset(16, 116),
    Size = UDim2.fromOffset(150, 34),
    BackgroundColor3 = Color3.fromRGB(116, 15, 34),
    Text = "PLAY",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
}, musicPanel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, musicPlay)

local musicStop = make("TextButton", {
    Position = UDim2.fromOffset(176, 116),
    Size = UDim2.fromOffset(150, 34),
    BackgroundColor3 = Color3.fromRGB(35, 25, 31),
    Text = "STOP",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
}, musicPanel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, musicStop)

local musicLoop = false
local musicLoopButton = make("TextButton", {
    Position = UDim2.fromOffset(336, 116),
    Size = UDim2.fromOffset(158, 34),
    BackgroundColor3 = Color3.fromRGB(35, 25, 31),
    Text = "LOOP  [OFF]",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    BorderSizePixel = 0,
}, musicPanel)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, musicLoopButton)

local musicStatus = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(16, 160),
    Size = UDim2.new(1, -32, 0, 18),
    Font = Enum.Font.GothamSemibold,
    Text = "STATUS: READY",
    TextColor3 = Color3.fromRGB(175, 180, 190),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, musicPanel)

local musicSound = Instance.new("Sound")
musicSound.Name = "AbyssLocalMusic"
musicSound.Volume = 0.35
musicSound.Looped = false
musicSound.Parent = game:GetService("SoundService")

musicPlay.Activated:Connect(function()
    local id = musicIdBox.Text:match("%d+")
    if not id then
        musicStatus.Text = "STATUS: ENTER A VALID NUMERIC ASSET ID"
        musicStatus.TextColor3 = Color3.fromRGB(255, 110, 125)
        return
    end
    musicSound:Stop()
    musicSound.SoundId = "rbxassetid://" .. id
    musicSound.Looped = musicLoop
    musicSound.TimePosition = 0
    musicSound:Play()
    musicStatus.Text = "STATUS: REQUESTED PLAYBACK  //  CHECK AUDIO PERMISSIONS"
    musicStatus.TextColor3 = Color3.fromRGB(255, 135, 145)
end)

musicStop.Activated:Connect(function()
    musicSound:Stop()
    musicStatus.Text = "STATUS: STOPPED"
    musicStatus.TextColor3 = Color3.fromRGB(175, 180, 190)
end)

musicLoopButton.Activated:Connect(function()
    musicLoop = not musicLoop
    musicSound.Looped = musicLoop
    musicLoopButton.Text = musicLoop and "LOOP  [ON]" or "LOOP  [OFF]"
    musicLoopButton.BackgroundColor3 = musicLoop and Color3.fromRGB(105, 13, 29) or Color3.fromRGB(35, 25, 31)
end)

musicSound.Ended:Connect(function()
    if not musicLoop then
        musicStatus.Text = "STATUS: TRACK FINISHED"
        musicStatus.TextColor3 = Color3.fromRGB(175, 180, 190)
    end
end)

-- GHOST DASHBOARD // sculpted silver glass, graphite cards and soft bevels.
local ghost = {
    background = Color3.fromRGB(25, 28, 33),
    edge = Color3.fromRGB(112, 119, 128),
    edgeSoft = Color3.fromRGB(77, 84, 94),
    silver = Color3.fromRGB(220, 227, 235),
    text = Color3.fromRGB(239, 243, 248),
    muted = Color3.fromRGB(166, 175, 186),
    button = Color3.fromRGB(65, 71, 80),
}
local TweenService = game:GetService("TweenService")
panel.BackgroundColor3 = ghost.background
for _, item in ipairs(panel:GetChildren()) do
    if item:IsA("UIStroke") then item.Color = ghost.edge; item.Thickness = 2; item.Transparency = 0.08 end
    if item:IsA("UIGradient") then item.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(80,85,92)),ColorSequenceKeypoint.new(0.12,Color3.fromRGB(48,52,59)),ColorSequenceKeypoint.new(1,Color3.fromRGB(25,28,33))}) end
end
top.BackgroundColor3 = Color3.fromRGB(93, 98, 106)
for _, item in ipairs(top:GetChildren()) do
    if item:IsA("UIGradient") then item.Color = ColorSequence.new(Color3.fromRGB(129,135,143),Color3.fromRGB(55,60,68)) end
end
for _, item in ipairs(top:GetDescendants()) do
    if item:IsA("TextLabel") then item.TextColor3 = ghost.text
    elseif item:IsA("TextButton") then item.BackgroundColor3 = ghost.button; item.TextColor3 = ghost.text end
end
sidebar.BackgroundColor3 = Color3.fromRGB(73, 78, 86)
for _, item in ipairs(sidebar:GetChildren()) do
    if item:IsA("UIStroke") then item.Color = Color3.fromRGB(153,160,169); item.Transparency = 0.28
    elseif item:IsA("Frame") then item.BackgroundColor3 = Color3.fromRGB(150,158,168)
    elseif item:IsA("TextLabel") then item.TextColor3 = ghost.text end
end
logoMark.BackgroundColor3 = Color3.fromRGB(91,97,106)
logoMark.TextColor3 = ghost.text
for _, label in ipairs(sidebar:GetChildren()) do
    if label:IsA("TextLabel") and (label.Text == "GHOST" or label.Text == "INTERFACE") then label.Visible = false end
end
local sidebarBrand = make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(0,54), Size=UDim2.new(1,0,0,16), Font=Enum.Font.GothamBlack, Text="G H O S T", TextColor3=ghost.text, TextSize=10, TextXAlignment=Enum.TextXAlignment.Center}, sidebar)
local function ghostCornerStroke(parent, color, transparency, thickness)
    local stroke = parent:FindFirstChildOfClass("UIStroke")
    if not stroke then stroke = make("UIStroke", {}, parent) end
    stroke.Color=color; stroke.Transparency=transparency; stroke.Thickness=thickness
end
for _, item in ipairs(logoMark:GetChildren()) do if item:IsA("UIStroke") then item.Color = ghost.silver end end

for _, entry in ipairs(navButtons) do
    local b = entry.button
    b.BackgroundColor3 = Color3.fromRGB(88,94,103)
    for _, child in ipairs(b:GetChildren()) do
        if child:IsA("TextLabel") then child.TextColor3 = ghost.silver; child.Visible = true
        elseif child:IsA("Frame") then child.BackgroundColor3 = ghost.silver end
    end
    entry.marker.BackgroundColor3 = ghost.silver
    entry.marker.BackgroundTransparency = (activeNav == entry) and 0 or 1
    b.MouseEnter:Connect(function()
        if activeNav ~= entry then TweenService:Create(b,TweenInfo.new(0.14),{BackgroundTransparency=0.48}):Play() end
    end)
    b.MouseLeave:Connect(function()
        if activeNav ~= entry then TweenService:Create(b,TweenInfo.new(0.16),{BackgroundTransparency=1}):Play() end
    end)
end

for _, ui in ipairs(gui:GetDescendants()) do
    if ui:IsA("UIStroke") then
        ui.Color = ghost.edgeSoft; ui.Transparency = math.min(ui.Transparency,0.38)
    elseif ui:IsA("TextButton") then
        ui.BackgroundColor3 = ghost.button; ui.BackgroundTransparency = math.min(ui.BackgroundTransparency,0.18); ui.TextColor3 = ghost.text
    elseif ui:IsA("TextBox") then
        ui.BackgroundColor3 = Color3.fromRGB(35,39,46); ui.BackgroundTransparency = 0.08; ui.TextColor3 = ghost.text; ui.PlaceholderColor3 = ghost.muted
    elseif ui:IsA("TextLabel") then
        local c=ui.TextColor3
        if c.R>c.G*1.25 and c.R>c.B*1.2 then ui.TextColor3=ghost.silver end
    elseif ui:IsA("Frame") or ui:IsA("ScrollingFrame") then
        if ui.BackgroundTransparency<1 then ui.BackgroundColor3=Color3.fromRGB(43,48,56); ui.BackgroundTransparency=math.min(ui.BackgroundTransparency+0.06,0.22) end
    end
end
for _, card in ipairs({playerTools,clientEnhancements,musicPanel}) do
    card.BackgroundColor3=Color3.fromRGB(47,52,60); card.BackgroundTransparency=0.08
    for _, child in ipairs(card:GetChildren()) do
        if child:IsA("UIStroke") then child.Color=Color3.fromRGB(126,134,145); child.Transparency=0.24; child.Thickness=1.35 end
    end
end
musicIdBox.BackgroundColor3=Color3.fromRGB(33,38,45)
musicPlay.BackgroundColor3=ghost.silver; musicPlay.TextColor3=Color3.fromRGB(30,34,40)
musicStop.BackgroundColor3=ghost.button; musicLoopButton.BackgroundColor3=ghost.button
musicStatus.TextColor3=ghost.muted
musicLoopButton.Activated:Connect(function() musicLoopButton.BackgroundColor3=musicLoop and Color3.fromRGB(112,124,138) or ghost.button end)

-- Raised Ghost glass cards with restrained bevel-like edges.
for _, card in ipairs({panel, top, sidebar, playerTools, clientEnhancements, musicPanel}) do
    ghostCornerStroke(card, card == panel and Color3.fromRGB(153,160,169) or Color3.fromRGB(118,127,138), card == panel and 0.12 or 0.3, card == panel and 2 or 1.25)
end
for _, card in ipairs({playerTools, clientEnhancements, musicPanel}) do
    if not card:FindFirstChildOfClass("UIGradient") then
        make("UIGradient", {Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(66,72,81)),ColorSequenceKeypoint.new(1,Color3.fromRGB(36,41,48))}),Rotation=90}, card)
    end
end
for _, button in ipairs(gui:GetDescendants()) do
    if button:IsA("TextButton") and button.Name ~= "AbyssToggle" then
        if not button:FindFirstChildOfClass("UICorner") then make("UICorner",{CornerRadius=UDim.new(0,9)},button) end
        ghostCornerStroke(button, Color3.fromRGB(133,142,153), 0.58, 1)
    end
end


-- Keep the added workspace section reachable in the scroll canvas.
scrollBody.CanvasSize = UDim2.fromOffset(1100, 1500)


-- GHOST DASHBOARD LAYOUT // wide glass workspace inspired by the approved concept.
-- This is a presentation/layout pass; existing feature callbacks and state are preserved.
panel.Size = UDim2.fromOffset(1440, 820)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
-- Lock the menu scale once when the UI is created. Roblox's F11
-- fullscreen transition changes the viewport; recalculating UIScale there
-- can make the whole dashboard jump in size.
local function refreshGhostScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    panelScale.Scale = math.clamp(math.min(viewport.X / 1440, viewport.Y / 820), 0.32, 0.68)
end
updatePanelScale = function() end
refreshGhostScale()
if viewportConnection then
    viewportConnection:Disconnect()
    viewportConnection = nil
end

top.Size = UDim2.new(1, 0, 0, 68)
top.BackgroundColor3 = Color3.fromRGB(72, 78, 87)
sidebar.Position = UDim2.fromOffset(10, 82)
sidebar.Size = UDim2.new(0, 176, 1, -92)
sidebar.BackgroundColor3 = Color3.fromRGB(27, 31, 37)
logoMark.Position = UDim2.fromOffset(69, 16)
logoMark.Size = UDim2.fromOffset(38, 38)
sidebarBrand.Position = UDim2.fromOffset(0, 59)
sidebarBrand.Size = UDim2.new(1, 0, 0, 18)
sidebarBrand.Text = "A B Y S S"
sidebarBrand.TextSize = 11

-- Convert the narrow icon rail into the wider icon-and-label navigation from the mockup.
for index, entry in ipairs(navButtons) do
    local button = entry.button
    button.Position = UDim2.fromOffset(8, 104 + (index - 1) * 56)
    button.Size = UDim2.new(1, -16, 0, 48)
    for _, child in ipairs(button:GetChildren()) do
        if child:IsA("TextLabel") then
            if child.TextSize >= 15 then
                child.Position = UDim2.fromOffset(12, 0)
                child.Size = UDim2.fromOffset(34, 48)
                child.TextSize = 20
                child.TextXAlignment = Enum.TextXAlignment.Center
            else
                child.Position = UDim2.fromOffset(52, 0)
                child.Size = UDim2.new(1, -58, 1, 0)
                child.TextSize = 10
                child.TextXAlignment = Enum.TextXAlignment.Left
                child.Text = entry.label
            end
        elseif child:IsA("Frame") and child.Name ~= "UIStroke" then
            child.Position = UDim2.fromOffset(0, 8)
            child.Size = UDim2.fromOffset(3, 32)
        end
    end
    button.BackgroundColor3 = Color3.fromRGB(57, 63, 72)
end
sidebarBrand.Visible = true

scrollBody.Position = UDim2.fromOffset(198, 82)
scrollBody.Size = UDim2.new(1, -210, 1, -92)
scrollBody.ScrollBarThickness = 5
scrollBody.ScrollBarImageColor3 = Color3.fromRGB(171, 181, 193)
scrollBody.CanvasSize = UDim2.fromOffset(1100, 1080)
scrollBody.ScrollingDirection = Enum.ScrollingDirection.Y

-- Balanced two-column dashboard: movement/flight on the left, live tools on the right.
playerTools.Position = UDim2.fromOffset(570, 8)
playerTools.Size = UDim2.fromOffset(510, 500)
musicPanel.Position = UDim2.fromOffset(570, 522)
musicPanel.Size = UDim2.fromOffset(510, 224)
clientEnhancements.Position = UDim2.fromOffset(570, 758)
clientEnhancements.Size = UDim2.fromOffset(510, 244)

-- Refined glass surfaces and legibility.
for _, card in ipairs({playerTools, musicPanel, clientEnhancements}) do
    card.BackgroundColor3 = Color3.fromRGB(34, 39, 47)
    card.BackgroundTransparency = 0.12
    local stroke = card:FindFirstChildOfClass("UIStroke")
    if stroke then
        stroke.Color = Color3.fromRGB(139, 149, 162)
        stroke.Transparency = 0.24
        stroke.Thickness = 1.35
    end
end
for _, item in ipairs(gui:GetDescendants()) do
    if item:IsA("TextLabel") then
        if item.Text ~= "" and item.TextColor3.R < 0.25 and item.TextColor3.G < 0.25 then
            item.TextColor3 = Color3.fromRGB(174, 183, 194)
        end
    elseif item:IsA("TextButton") and item.Name ~= "AbyssToggle" then
        item.AutoButtonColor = false
        item.BackgroundColor3 = Color3.fromRGB(65, 72, 82)
        item.TextColor3 = Color3.fromRGB(237, 242, 248)
    end
end
close.BackgroundColor3 = Color3.fromRGB(55, 61, 70)
close.TextColor3 = Color3.fromRGB(245, 248, 252)
toggle.BackgroundColor3 = Color3.fromRGB(27, 31, 37)
toggleTip.BackgroundColor3 = Color3.fromRGB(31, 36, 43)
toggleTip.TextColor3 = Color3.fromRGB(226, 233, 241)


-- GHOST SYSTEM MONITOR // live client diagnostics and safe camera quick actions.
local systemCard = make("Frame", {
    Name = "GhostSystemMonitor",
    Position = UDim2.fromOffset(570, 1010),
    Size = UDim2.fromOffset(510, 214),
    BackgroundColor3 = Color3.fromRGB(39, 45, 53),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, systemCard)
make("UIStroke", {Color = Color3.fromRGB(137, 148, 162), Transparency = 0.22, Thickness = 1.3}, systemCard)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 73, 83)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 39, 47)),
    }),
    Rotation = 90,
}, systemCard)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 12),
    Size = UDim2.new(1, -36, 0, 24),
    Font = Enum.Font.GothamBlack,
    Text = "GHOST SYSTEM MONITOR",
    TextColor3 = Color3.fromRGB(235, 240, 247),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, systemCard)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 37),
    Size = UDim2.new(1, -36, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "LIVE CLIENT TELEMETRY  •  LOCAL SESSION",
    TextColor3 = Color3.fromRGB(160, 171, 185),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, systemCard)

local monitorValues = {}
local monitorItems = {
    {"FPS", "—"}, {"PING", "—"}, {"PLAYERS", "—"},
    {"HEALTH", "—"}, {"RIG", "—"}, {"SESSION", "00:00"},
}
for index, item in ipairs(monitorItems) do
    local column = (index - 1) % 3
    local row = math.floor((index - 1) / 3)
    local x = 18 + column * 158
    local y = 66 + row * 54
    local tile = make("Frame", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(148, 46),
        BackgroundColor3 = Color3.fromRGB(27, 32, 39),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, systemCard)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, tile)
    make("UIStroke", {Color = Color3.fromRGB(103, 114, 128), Transparency = 0.58, Thickness = 1}, tile)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 5),
        Size = UDim2.new(1, -20, 0, 12),
        Font = Enum.Font.GothamBold,
        Text = item[1],
        TextColor3 = Color3.fromRGB(145, 158, 174),
        TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, tile)
    monitorValues[item[1]] = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 18),
        Size = UDim2.new(1, -20, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = item[2],
        TextColor3 = Color3.fromRGB(239, 243, 249),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, tile)
end

local resetCameraButton = make("TextButton", {
    Position = UDim2.fromOffset(18, 176),
    Size = UDim2.fromOffset(226, 27),
    BackgroundColor3 = Color3.fromRGB(83, 92, 105),
    Text = "RESET CAMERA FOV",
    TextColor3 = Color3.fromRGB(245, 248, 252),
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, systemCard)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, resetCameraButton)
resetCameraButton.Activated:Connect(function()
    enhancements.fov = 70
    applyFov()
end)

local refreshMonitorButton = make("TextButton", {
    Position = UDim2.fromOffset(256, 176),
    Size = UDim2.fromOffset(236, 27),
    BackgroundColor3 = Color3.fromRGB(58, 65, 75),
    Text = "REFRESH TELEMETRY",
    TextColor3 = Color3.fromRGB(235, 241, 248),
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, systemCard)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, refreshMonitorButton)

local monitorStartedAt = os.clock()
local monitorFrameCount = 0
local monitorElapsed = 0
local monitorFps = 0
local function refreshMonitor()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rig = humanoid and (humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15") or "—"
    local health = humanoid and math.floor(humanoid.Health + 0.5) .. " HP" or "—"
    local pingText = "—"
    local ok, ping = pcall(function() return player:GetNetworkPing() end)
    if ok and type(ping) == "number" then pingText = tostring(math.floor(ping * 1000 + 0.5)) .. " ms" end
    local elapsed = math.floor(os.clock() - monitorStartedAt)
    local minutes = math.floor(elapsed / 60)
    local seconds = elapsed % 60
    monitorValues.FPS.Text = tostring(monitorFps)
    monitorValues.PING.Text = pingText
    monitorValues.PLAYERS.Text = tostring(#game:GetService("Players"):GetPlayers())
    monitorValues.HEALTH.Text = health
    monitorValues.RIG.Text = rig
    monitorValues.SESSION.Text = string.format("%02d:%02d", minutes, seconds)
end

refreshMonitorButton.Activated:Connect(refreshMonitor)
local monitorConnection
monitorConnection = RunService.RenderStepped:Connect(function(deltaTime)
    monitorFrameCount += 1
    monitorElapsed += deltaTime
    if monitorElapsed >= 1 then
        monitorFps = math.floor(monitorFrameCount / monitorElapsed + 0.5)
        monitorFrameCount = 0
        monitorElapsed = 0
        refreshMonitor()
    end
end)

-- Add the monitor as a first-class Ghost sidebar destination.
local systemNav = make("TextButton", {
    Name = "Nav_SYSTEM",
    Position = UDim2.fromOffset(8, 384),
    Size = UDim2.new(1, -16, 0, 48),
    BackgroundColor3 = Color3.fromRGB(57, 63, 72),
    BackgroundTransparency = 1,
    Text = "",
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, sidebar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, systemNav)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.fromOffset(34, 48),
    Font = Enum.Font.GothamMedium,
    Text = "◫",
    TextColor3 = Color3.fromRGB(225, 232, 240),
    TextSize = 20,
}, systemNav)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(52, 0),
    Size = UDim2.new(1, -58, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "SYSTEM",
    TextColor3 = Color3.fromRGB(174, 183, 194),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, systemNav)
local systemMarker = make("Frame", {
    Position = UDim2.fromOffset(0, 8),
    Size = UDim2.fromOffset(3, 32),
    BackgroundColor3 = Color3.fromRGB(190, 201, 215),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, systemNav)
systemNav.Activated:Connect(function()
    for _, entry in ipairs(navButtons) do
        entry.button.BackgroundTransparency = 1
        entry.marker.BackgroundTransparency = 1
    end
    systemNav.BackgroundTransparency = 0.2
    systemMarker.BackgroundTransparency = 0
    scrollBody.CanvasPosition = Vector2.new(0, 1010)
end)
systemNav.MouseEnter:Connect(function()
    TweenService:Create(systemNav, TweenInfo.new(0.14), {BackgroundTransparency = 0.5}):Play()
end)
systemNav.MouseLeave:Connect(function()
    if scrollBody.CanvasPosition.Y < 980 then
        TweenService:Create(systemNav, TweenInfo.new(0.16), {BackgroundTransparency = 1}):Play()
    end
end)
scrollBody.CanvasSize = UDim2.fromOffset(1100, 1250)
refreshMonitor()


-- GHOST THEME STUDIO // theme presets and animated section transitions.
local themeCard = make("Frame", {
    Name = "GhostThemeStudio",
    Position = UDim2.fromOffset(570, 1240),
    Size = UDim2.fromOffset(510, 188),
    BackgroundColor3 = Color3.fromRGB(35, 40, 48),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, scrollBody)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, themeCard)
local themeStroke = make("UIStroke", {Color = Color3.fromRGB(137, 148, 162), Transparency = 0.22, Thickness = 1.3}, themeCard)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 13),
    Size = UDim2.new(1, -36, 0, 23),
    Font = Enum.Font.GothamBlack,
    Text = "GHOST THEME STUDIO",
    TextColor3 = Color3.fromRGB(239, 243, 249),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, themeCard)
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 37),
    Size = UDim2.new(1, -36, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "CHOOSE AN ACCENT + SURFACE PROFILE",
    TextColor3 = Color3.fromRGB(157, 169, 184),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, themeCard)

local ghostThemes = {
    {name="SILVER GHOST", accent=Color3.fromRGB(190, 204, 220), surface=Color3.fromRGB(37, 43, 52), edge=Color3.fromRGB(126, 143, 164)},
    {name="ABYSS CRIMSON", accent=Color3.fromRGB(235, 54, 76), surface=Color3.fromRGB(43, 31, 38), edge=Color3.fromRGB(150, 69, 83)},
    {name="ARCTIC BLUE", accent=Color3.fromRGB(72, 174, 255), surface=Color3.fromRGB(29, 41, 54), edge=Color3.fromRGB(74, 126, 169)},
    {name="TOXIC JADE", accent=Color3.fromRGB(73, 224, 164), surface=Color3.fromRGB(29, 45, 41), edge=Color3.fromRGB(72, 147, 119)},
}
local themeButtons = {}
local selectedTheme = 1
local function applyGhostTheme(index)
    selectedTheme = index
    local theme = ghostThemes[index]
    for _, button in ipairs(themeButtons) do
        local active = button:GetAttribute("ThemeIndex") == index
        button.BackgroundColor3 = active and theme.accent or Color3.fromRGB(27, 32, 39)
        button.BackgroundTransparency = active and 0.06 or 0.12
        button.TextColor3 = active and Color3.fromRGB(22, 27, 34) or Color3.fromRGB(221, 229, 239)
        local stroke = button:FindFirstChildOfClass("UIStroke")
        if stroke then
            stroke.Color = active and theme.accent or Color3.fromRGB(100, 113, 130)
            stroke.Transparency = active and 0.05 or 0.55
        end
    end
    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("UIStroke") then
            if object.Parent == themeCard then
                object.Color = theme.edge
            elseif object.Parent and object.Parent ~= panel and object.Parent ~= sidebar then
                object.Color = theme.edge
            end
        elseif object:IsA("TextButton") and object.Name ~= "AbyssToggle" and object.Parent ~= themeCard then
            if object.Name:match("^Nav_") then
                object.BackgroundColor3 = theme.surface
            elseif object.Parent and (object.Parent:IsA("Frame") or object.Parent:IsA("ScrollingFrame")) then
                object.BackgroundColor3 = theme.surface
            end
        end
    end
    for _, entry in ipairs(navButtons) do
        entry.marker.BackgroundColor3 = theme.accent
        if entry == activeNav then
            entry.button.BackgroundColor3 = theme.accent
            entry.button.BackgroundTransparency = 0.2
        end
    end
    systemMarker.BackgroundColor3 = theme.accent
    themeStroke.Color = theme.edge
    logoMark.BackgroundColor3 = theme.surface
    for _, child in ipairs(logoMark:GetChildren()) do
        if child:IsA("UIStroke") then child.Color = theme.accent end
    end
end

for index, theme in ipairs(ghostThemes) do
    local button = make("TextButton", {
        Name = "Theme_" .. index,
        Position = UDim2.fromOffset(18 + (index - 1) * 121, 76),
        Size = UDim2.fromOffset(112, 62),
        BackgroundColor3 = Color3.fromRGB(27, 32, 39),
        BackgroundTransparency = 0.12,
        Text = theme.name,
        TextColor3 = Color3.fromRGB(221, 229, 239),
        TextWrapped = true,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, themeCard)
    button:SetAttribute("ThemeIndex", index)
    make("UICorner", {CornerRadius = UDim.new(0, 9)}, button)
    make("UIStroke", {Color = theme.accent, Transparency = 0.42, Thickness = 1.2}, button)
    themeButtons[#themeButtons + 1] = button
    button.Activated:Connect(function() applyGhostTheme(index) end)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size=UDim2.fromOffset(114,64)}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size=UDim2.fromOffset(112,62)}):Play()
    end)
end
make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 148),
    Size = UDim2.new(1, -36, 0, 20),
    Font = Enum.Font.Gotham,
    Text = "Theme changes apply instantly for this session.",
    TextColor3 = Color3.fromRGB(151, 163, 178),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, themeCard)
applyGhostTheme(1)

-- Theme Studio navigation entry.
local themeNav = make("TextButton", {
    Name = "Nav_THEMES",
    Position = UDim2.fromOffset(8, 440),
    Size = UDim2.new(1, -16, 0, 48),
    BackgroundColor3 = Color3.fromRGB(37, 43, 52),
    BackgroundTransparency = 1,
    Text = "",
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, sidebar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, themeNav)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
    Size = UDim2.fromOffset(34, 48), Font = Enum.Font.GothamMedium,
    Text = "✦", TextColor3 = Color3.fromRGB(225, 232, 240), TextSize = 20,
}, themeNav)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(52, 0),
    Size = UDim2.new(1, -58, 1, 0), Font = Enum.Font.GothamBold,
    Text = "THEMES", TextColor3 = Color3.fromRGB(174, 183, 194),
    TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
}, themeNav)
local themeMarker = make("Frame", {
    Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 32),
    BackgroundColor3 = Color3.fromRGB(190, 204, 220),
    BackgroundTransparency = 1, BorderSizePixel = 0,
}, themeNav)

themeNav.MouseEnter:Connect(function()
    TweenService:Create(themeNav, TweenInfo.new(0.14), {BackgroundTransparency=0.5}):Play()
end)
themeNav.MouseLeave:Connect(function()
    if scrollBody.CanvasPosition.Y < 1200 then
        TweenService:Create(themeNav, TweenInfo.new(0.16), {BackgroundTransparency=1}):Play()
    end
end)

-- Smooth hover feedback for the close and floating launcher controls.
for _, control in ipairs({close, toggle}) do
    control.AutoButtonColor = false
    local original = control.BackgroundColor3
    control.MouseEnter:Connect(function()
        TweenService:Create(control, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = Color3.fromRGB(ghostThemes[selectedTheme].accent.R * 255, ghostThemes[selectedTheme].accent.G * 255, ghostThemes[selectedTheme].accent.B * 255)
        }):Play()
    end)
    control.MouseLeave:Connect(function()
        TweenService:Create(control, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3=original}):Play()
    end)
end
-- Give lower dashboard cards enough vertical canvas space to scroll fully into view.
scrollBody.CanvasSize = UDim2.fromOffset(1100, 2200)


-- Final readability pass: keep text crisp and comfortably readable at the chosen window size.
for _, item in ipairs(gui:GetDescendants()) do
    if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
        if item.TextSize > 0 then
            if item.TextSize <= 9 then
                item.TextSize = 12
            elseif item.TextSize <= 12 then
                item.TextSize = 14
            elseif item.TextSize <= 16 then
                item.TextSize = 17
            else
                item.TextSize = math.floor(item.TextSize * 1.08)
            end
        end
    end
end

-- GHOST QUALITY PASS // animated open/close, consistent navigation, and a clearer header.
local ghostTweenService = game:GetService("TweenService")
local ghostBaseScale = panelScale.Scale
local ghostOpenTween
local ghostOpenToken = 0

-- Compact header metadata to give the dashboard a launcher-style identity.
local headerMeta = make("TextLabel", {
    Name = "GhostHeaderMeta",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -390, 0, 0),
    Size = UDim2.fromOffset(112, 68),
    Font = Enum.Font.GothamBold,
    Text = "LOCAL SESSION",
    TextColor3 = Color3.fromRGB(177, 190, 207),
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Right,
}, top)
local headerDivider = make("Frame", {
    Name = "GhostHeaderDivider",
    Position = UDim2.new(1, -265, 0, 19),
    Size = UDim2.fromOffset(1, 30),
    BackgroundColor3 = Color3.fromRGB(155, 166, 181),
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
}, top)
local headerHint = make("TextLabel", {
    Name = "GhostHeaderHint",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -253, 0, 0),
    Size = UDim2.fromOffset(78, 68),
    Font = Enum.Font.GothamBold,
    Text = "CTRL  /  MENU",
    TextColor3 = Color3.fromRGB(177, 190, 207),
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Center,
}, top)

-- Use one navigation handler as the final authority so every tab highlights
-- consistently and its scroll destination cannot be overwritten by old callbacks.
local quickNav, quickMarker
local function setGhostNavigation(activeButton, activeMarker, canvasX, canvasY)
    for _, entry in ipairs(navButtons) do
        entry.button.BackgroundTransparency = 1
        entry.marker.BackgroundTransparency = 1
    end
    systemNav.BackgroundTransparency = 1
    systemMarker.BackgroundTransparency = 1
    themeNav.BackgroundTransparency = 1
    themeMarker.BackgroundTransparency = 1
    if quickNav then quickNav.BackgroundTransparency = 1 end
    if quickMarker then quickMarker.BackgroundTransparency = 1 end

    if activeButton then
        activeButton.BackgroundColor3 = ghostThemes[selectedTheme].surface
        activeButton.BackgroundTransparency = 0.12
    end
    if activeMarker then
        activeMarker.BackgroundColor3 = ghostThemes[selectedTheme].accent
        activeMarker.BackgroundTransparency = 0
    end
    ghostTweenService:Create(scrollBody, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        CanvasPosition = Vector2.new(canvasX, canvasY)
    }):Play()
end

local navDestinations = {
    MOVEMENT = {0, 0},
    FLIGHT = {0, 170},
    VISUALS = {0, 740},
    PLAYERS = {0, 0},
    MUSIC = {0, 522},
}
for _, entry in ipairs(navButtons) do
    entry.button.Activated:Connect(function()
        activeNav = entry
        local destination = navDestinations[entry.label] or {0, 0}
        setGhostNavigation(entry.button, entry.marker, destination[1], destination[2])
    end)
end
systemNav.Activated:Connect(function()
    setGhostNavigation(systemNav, systemMarker, 0, 1010)
end)
themeNav.Activated:Connect(function()
    setGhostNavigation(themeNav, themeMarker, 0, 1240)
end)


-- Smooth scale-in / scale-out without changing the responsive base size.
setOpen = function(open)
    ghostOpenToken += 1
    local token = ghostOpenToken
    if ghostOpenTween then
        ghostOpenTween:Cancel()
        ghostOpenTween = nil
    end

    toggleTip.Visible = not open
    if open then
        panel.Visible = true
        panelScale.Scale = ghostBaseScale * 0.94
        ghostOpenTween = ghostTweenService:Create(panelScale,
            TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {Scale = ghostBaseScale})
        ghostOpenTween:Play()
    else
        ghostOpenTween = ghostTweenService:Create(panelScale,
            TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {Scale = ghostBaseScale * 0.96})
        ghostOpenTween:Play()
        task.delay(0.14, function()
            if ghostOpenToken == token then
                panel.Visible = false
                panelScale.Scale = ghostBaseScale
            end
        end)
    end
end

-- Recompute the opening scale if the script's initial responsive setup changed it.
ghostBaseScale = panelScale.Scale

-- Final polish: premium monochrome Ghost styling with a restrained silver accent.
panel.BackgroundColor3 = Color3.fromRGB(9, 11, 15)
top.BackgroundColor3 = Color3.fromRGB(24, 28, 35)
sidebar.BackgroundColor3 = Color3.fromRGB(15, 18, 23)
for _, card in ipairs({playerTools, musicPanel, clientEnhancements, systemCard, themeCard}) do
    card.BackgroundColor3 = Color3.fromRGB(20, 24, 31)
    card.BackgroundTransparency = 0.03
    local stroke = card:FindFirstChildOfClass("UIStroke")
    if stroke then
        stroke.Color = ghostThemes[selectedTheme].edge
        stroke.Transparency = 0.22
        stroke.Thickness = 1.35
    end
end
for _, entry in ipairs(navButtons) do
    entry.button.BackgroundColor3 = ghostThemes[selectedTheme].surface
    entry.button.BackgroundTransparency = (entry == activeNav) and 0.12 or 1
    entry.marker.BackgroundColor3 = ghostThemes[selectedTheme].accent
    entry.marker.BackgroundTransparency = (entry == activeNav) and 0 or 1
end
systemNav.BackgroundColor3 = ghostThemes[selectedTheme].surface
themeNav.BackgroundColor3 = ghostThemes[selectedTheme].surface
close.BackgroundColor3 = Color3.fromRGB(48, 54, 64)
close.TextColor3 = Color3.fromRGB(242, 246, 252)



-- GHOST COMMAND DECK // searchable actions, session presets and interface tuning.
do
    local deck = make("Frame", {
        Name = "GhostCommandDeck", Position = UDim2.fromOffset(570, 1450),
        Size = UDim2.fromOffset(510, 420), BackgroundColor3 = Color3.fromRGB(20, 24, 31),
        BackgroundTransparency = 0.03, BorderSizePixel = 0,
    }, scrollBody)
    make("UICorner", {CornerRadius = UDim.new(0, 12)}, deck)
    make("UIStroke", {Color = Color3.fromRGB(126, 143, 164), Transparency = 0.22, Thickness = 1.35}, deck)
    make("UIGradient", {Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(39, 46, 56)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 21, 28)),
    }), Rotation = 90}, deck)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 12),
        Size = UDim2.new(1, -36, 0, 23), Font = Enum.Font.GothamBlack,
        Text = "GHOST COMMAND DECK", TextColor3 = Color3.fromRGB(239, 243, 249),
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 36),
        Size = UDim2.new(1, -36, 0, 16), Font = Enum.Font.Gotham,
        Text = "QUICK ACTIONS  /  SESSION PRESETS  /  INTERFACE SCALE",
        TextColor3 = Color3.fromRGB(157, 169, 184), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    local search = make("TextBox", {
        Name = "CommandSearch", Position = UDim2.fromOffset(18, 60),
        Size = UDim2.new(1, -36, 0, 32), BackgroundColor3 = Color3.fromRGB(30, 36, 44),
        Text = "", PlaceholderText = "Search quick actions...",
        PlaceholderColor3 = Color3.fromRGB(142, 153, 168),
        TextColor3 = Color3.fromRGB(239, 243, 249), Font = Enum.Font.Gotham,
        TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
    }, deck)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, search)
    make("UIStroke", {Color = Color3.fromRGB(94, 109, 127), Transparency = 0.42, Thickness = 1}, search)
    local toast = make("TextLabel", {
        Name = "CommandToast", Position = UDim2.new(0, 18, 1, -32),
        Size = UDim2.new(1, -36, 0, 20), BackgroundTransparency = 1,
        Text = "READY  •  COMMAND DECK ONLINE", TextColor3 = Color3.fromRGB(168, 183, 201),
        Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    local toastToken = 0
    local function notify(message)
        toastToken += 1
        local token = toastToken
        toast.Text = "●  " .. message
        toast.TextTransparency = 0
        task.delay(2.4, function()
            if toast.Parent and toastToken == token then
                TweenService:Create(toast, TweenInfo.new(0.25), {TextTransparency = 0.45}):Play()
            end
        end)
    end
    local actionButtons = {}
    local function addDeckButton(name, x, y, width, callback)
        local button = make("TextButton", {
            Name = "Command_" .. name:gsub("%s+", ""),
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, 34),
            BackgroundColor3 = Color3.fromRGB(48, 56, 67), Text = name,
            TextColor3 = Color3.fromRGB(236, 242, 249), Font = Enum.Font.GothamBold,
            TextSize = 10, BorderSizePixel = 0, AutoButtonColor = false,
        }, deck)
        make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        make("UIStroke", {Color = Color3.fromRGB(117, 132, 151), Transparency = 0.55, Thickness = 1}, button)
        button.Activated:Connect(function() callback(); notify(name .. " COMPLETE") end)
        button.MouseEnter:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), {
                BackgroundColor3 = ghostThemes[selectedTheme].accent,
                TextColor3 = Color3.fromRGB(18, 23, 30),
            }):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.14), {
                BackgroundColor3 = ghostThemes[selectedTheme].surface,
                TextColor3 = Color3.fromRGB(236, 242, 249),
            }):Play()
        end)
        actionButtons[#actionButtons + 1] = button
    end
    addDeckButton("RESET FOV", 18, 102, 148, function()
        enhancements.fov = 70
        applyFov()
    end)
    addDeckButton("REFRESH STATS", 178, 102, 148, refreshMonitor)
    addDeckButton("OPEN THEMES", 338, 102, 154, function()
        setGhostNavigation(themeNav, themeMarker, 0, 1240)
    end)
    addDeckButton("RESET MOVEMENT", 18, 144, 148, function()
        speedBox.Text = tostring(DEFAULT_SPEED)
        jumpBox.Text = tostring(DEFAULT_JUMP)
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = DEFAULT_SPEED
            humanoid.UseJumpPower = true
            humanoid.JumpPower = DEFAULT_JUMP
        end
    end)
    addDeckButton("OPEN PLAYER LIST", 178, 144, 148, function()
        setGhostNavigation(navButtons[4].button, navButtons[4].marker, 0, 0)
    end)
    addDeckButton("CLOSE MENU", 338, 144, 154, function() setOpen(false) end)
    make("Frame", {
        Position = UDim2.fromOffset(18, 188), Size = UDim2.new(1, -36, 0, 1),
        BackgroundColor3 = Color3.fromRGB(93, 108, 127), BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
    }, deck)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 196),
        Size = UDim2.fromOffset(150, 18), Font = Enum.Font.GothamBold,
        Text = "SESSION PRESETS", TextColor3 = Color3.fromRGB(190, 202, 217),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    local profiles = {
        {name = "BALANCED", speed = 16, jump = 50, fov = 70},
        {name = "MOBILITY", speed = 24, jump = 65, fov = 80},
        {name = "CINEMATIC", speed = 16, jump = 50, fov = 60},
    }
    for index, profile in ipairs(profiles) do
        local button = make("TextButton", {
            Name = "Profile_" .. profile.name,
            Position = UDim2.fromOffset(18 + (index - 1) * 160, 216),
            Size = UDim2.fromOffset(152, 30), BackgroundColor3 = Color3.fromRGB(42, 49, 59),
            Text = profile.name, TextColor3 = Color3.fromRGB(226, 233, 242),
            Font = Enum.Font.GothamBold, TextSize = 9, BorderSizePixel = 0, AutoButtonColor = false,
        }, deck)
        make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        make("UIStroke", {Color = Color3.fromRGB(112, 128, 148), Transparency = 0.5, Thickness = 1}, button)
        button.Activated:Connect(function()
            speedBox.Text = tostring(profile.speed)
            jumpBox.Text = tostring(profile.jump)
            local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = profile.speed
                humanoid.UseJumpPower = true
                humanoid.JumpPower = profile.jump
            end
            enhancements.fov = profile.fov
            applyFov()
            notify(profile.name .. " PROFILE APPLIED")
        end)
    end
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 253),
        Size = UDim2.fromOffset(180, 18), Font = Enum.Font.GothamBold,
        Text = "INTERFACE SCALE", TextColor3 = Color3.fromRGB(190, 202, 217),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    local scaleValue = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(1, -130, 0, 253),
        Size = UDim2.fromOffset(64, 18), Font = Enum.Font.GothamBold,
        Text = string.format("%d%%", math.floor(panelScale.Scale * 100 + 0.5)),
        TextColor3 = Color3.fromRGB(230, 237, 246), TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, deck)
    local function changeScale(amount)
        ghostBaseScale = math.clamp(ghostBaseScale + amount, 0.32, 0.82)
        panelScale.Scale = ghostBaseScale
        scaleValue.Text = string.format("%d%%", math.floor(ghostBaseScale * 100 + 0.5))
        notify("INTERFACE SCALE UPDATED")
    end
    local smaller = make("TextButton", {
        Position = UDim2.new(1, -58, 0, 249), Size = UDim2.fromOffset(24, 25),
        BackgroundColor3 = Color3.fromRGB(48, 56, 67), Text = "−",
        TextColor3 = Color3.fromRGB(240, 244, 250), Font = Enum.Font.GothamBold,
        TextSize = 16, BorderSizePixel = 0,
    }, deck)
    local larger = make("TextButton", {
        Position = UDim2.new(1, -28, 0, 249), Size = UDim2.fromOffset(24, 25),
        BackgroundColor3 = Color3.fromRGB(48, 56, 67), Text = "+",
        TextColor3 = Color3.fromRGB(240, 244, 250), Font = Enum.Font.GothamBold,
        TextSize = 16, BorderSizePixel = 0,
    }, deck)
    for _, button in ipairs({smaller, larger}) do make("UICorner", {CornerRadius = UDim.new(0, 6)}, button) end
    smaller.Activated:Connect(function() changeScale(-0.04) end)
    larger.Activated:Connect(function() changeScale(0.04) end)
    -- Local command console: these commands only affect this player's client/session.
    toast.Position = UDim2.new(0, 18, 1, -28)
    local commandLabel = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 290),
        Size = UDim2.new(1, -36, 0, 18), Font = Enum.Font.GothamBold,
        Text = "LOCAL COMMAND CONSOLE", TextColor3 = Color3.fromRGB(190, 202, 217),
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, deck)
    local commandInput = make("TextBox", {
        Name = "LocalCommandInput", Position = UDim2.fromOffset(18, 314),
        Size = UDim2.new(1, -36, 0, 34), BackgroundColor3 = Color3.fromRGB(30, 36, 44),
        Text = "", PlaceholderText = "Type help, sit, coords, time day, fov 80...",
        PlaceholderColor3 = Color3.fromRGB(142, 153, 168),
        TextColor3 = Color3.fromRGB(239, 243, 249), Font = Enum.Font.Code,
        TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
    }, deck)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, commandInput)
    make("UIStroke", {Color = Color3.fromRGB(94, 109, 127), Transparency = 0.42, Thickness = 1}, commandInput)
    local commandHelp = make("TextLabel", {
        Name = "CommandHelp", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(18, 353), Size = UDim2.new(1, -36, 0, 34),
        Font = Enum.Font.Gotham, Text = "HELP  •  SIT / STAND / RESET / COORDS / TIME DAY|NIGHT / FOV 70 / SPEED 16 / JUMP 50",
        TextColor3 = Color3.fromRGB(157, 169, 184), TextSize = 9,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, deck)
    local coordsLabel
    local savedClock = game:GetService("Lighting").ClockTime
    local savedWaypoint
    local namedWaypoints = {}
    local savedZoom = player.CameraMaxZoomDistance
    local savedCameraMinZoom = player.CameraMinZoomDistance
    local savedCameraMode = player.CameraMode
    local lightingService = game:GetService("Lighting")
    local savedLighting = {
        Ambient = lightingService.Ambient,
        OutdoorAmbient = lightingService.OutdoorAmbient,
        Brightness = lightingService.Brightness,
        GlobalShadows = lightingService.GlobalShadows,
    }
    local fullbrightOn = false
    local perfOn = false
    local perfStates = {}
    local commandHistory = {}
    local historyIndex = 0
    local function setPerformance(enabled)
        perfOn = enabled
        local function applyEffect(item)
            if item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam")
                or item:IsA("Fire") or item:IsA("Smoke") or item:IsA("Sparkles") then
                if enabled then
                    if perfStates[item] == nil then perfStates[item] = item.Enabled end
                    item.Enabled = false
                elseif perfStates[item] ~= nil then
                    item.Enabled = perfStates[item]
                    perfStates[item] = nil
                end
            elseif item:IsA("BasePart") then
                if enabled then
                    if perfStates[item] == nil then perfStates[item] = item.CastShadow end
                    item.CastShadow = false
                elseif perfStates[item] ~= nil then
                    item.CastShadow = perfStates[item]
                    perfStates[item] = nil
                end
            end
        end
        for _, item in ipairs(workspace:GetDescendants()) do applyEffect(item) end
        notify(enabled and "LOCAL PERFORMANCE MODE ON" or "LOCAL PERFORMANCE MODE OFF")
    end
    workspace.DescendantAdded:Connect(function(item)
        if perfOn then
            task.defer(function()
                if item.Parent then
                    if item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam")
                        or item:IsA("Fire") or item:IsA("Smoke") or item:IsA("Sparkles") then
                        if perfStates[item] == nil then perfStates[item] = item.Enabled end
                        item.Enabled = false
                    elseif item:IsA("BasePart") then
                        if perfStates[item] == nil then perfStates[item] = item.CastShadow end
                        item.CastShadow = false
                    end
                end
            end)
        end
    end)
    local function runLocalCommand(raw)
        local parts = string.split(string.lower(raw), " ")
        local command = parts[1]
        local argument = parts[2]
        local value = tonumber(argument)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local lightingService = game:GetService("Lighting")
        if command == "" then return end
        if command == "help" then
            notify("HELP: status, waypoint save/go/list/delete, camera reset, time, fullbright, perf, coords, movement")
        elseif command == "sit" and humanoid then
            humanoid.Sit = true; notify("SIT ENABLED")
        elseif command == "stand" and humanoid then
            humanoid.Sit = false; notify("STAND ENABLED")
        elseif command == "reset" and humanoid then
            humanoid.Health = 0; notify("LOCAL CHARACTER RESET")
        elseif command == "coords" then
            if coordsLabel then
                coordsLabel:Destroy(); coordsLabel = nil; notify("COORDINATES HIDDEN")
            else
                coordsLabel = make("TextLabel", {
                    Name = "GhostCoordinates", AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -18, 0, 82), Size = UDim2.fromOffset(230, 28),
                    BackgroundColor3 = Color3.fromRGB(15, 18, 23), BackgroundTransparency = 0.12,
                    Text = "XYZ  --", TextColor3 = Color3.fromRGB(235, 241, 248),
                    Font = Enum.Font.Code, TextSize = 12, BorderSizePixel = 0,
                }, gui)
                make("UICorner", {CornerRadius = UDim.new(0, 7)}, coordsLabel)
                notify("COORDINATES VISIBLE")
            end
        elseif command == "time" and (argument == "day" or argument == "noon" or argument == "sunset" or argument == "night") then
            local times = {day = 14, noon = 12, sunset = 18, night = 0}
            lightingService.ClockTime = times[argument]
            notify("LOCAL LIGHTING TIME UPDATED")
        elseif command == "time" and argument == "reset" then
            lightingService.ClockTime = savedClock; notify("LOCAL TIME RESTORED")
        elseif command == "fullbright" and (argument == "on" or argument == "off") then
            fullbrightOn = argument == "on"
            if fullbrightOn then
                lightingService.Ambient = Color3.fromRGB(190, 190, 190)
                lightingService.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
                lightingService.Brightness = 3
                lightingService.GlobalShadows = false
            else
                lightingService.Ambient = savedLighting.Ambient
                lightingService.OutdoorAmbient = savedLighting.OutdoorAmbient
                lightingService.Brightness = savedLighting.Brightness
                lightingService.GlobalShadows = savedLighting.GlobalShadows
            end
            notify(fullbrightOn and "LOCAL FULLBRIGHT ON" or "ORIGINAL LIGHTING RESTORED")
        elseif command == "perf" and (argument == "on" or argument == "off") then
            setPerformance(argument == "on")
        elseif command == "fov" and argument == "reset" then
            enhancements.fov = 70; applyFov(); notify("FOV RESET")
        elseif command == "fov" and value then
            enhancements.fov = math.clamp(value, 40, 110); applyFov(); notify("FOV SET TO " .. enhancements.fov)
        elseif command == "speed" and argument == "reset" and humanoid then
            speedBox.Text = tostring(DEFAULT_SPEED); humanoid.WalkSpeed = DEFAULT_SPEED
            notify("WALK SPEED RESET")
        elseif command == "speed" and value and humanoid then
            local speed = math.clamp(value, 0, 50)
            speedBox.Text = tostring(speed); humanoid.WalkSpeed = speed; notify("LOCAL WALK SPEED UPDATED")
        elseif command == "jump" and argument == "reset" and humanoid then
            jumpBox.Text = tostring(DEFAULT_JUMP); humanoid.UseJumpPower = true
            humanoid.JumpPower = DEFAULT_JUMP; notify("JUMP POWER RESET")
        elseif command == "jump" and value and humanoid then
            local jump = math.clamp(value, 0, 100)
            jumpBox.Text = tostring(jump); humanoid.UseJumpPower = true
            humanoid.JumpPower = jump; notify("LOCAL JUMP POWER UPDATED")
        elseif command == "camera" and argument == "reset" then
            player.CameraMinZoomDistance = savedCameraMinZoom
            player.CameraMaxZoomDistance = savedZoom
            player.CameraMode = savedCameraMode
            local camera = workspace.CurrentCamera
            if camera then
                camera.CameraType = Enum.CameraType.Custom
                camera.FieldOfView = enhancements.fov
                if humanoid then camera.CameraSubject = humanoid end
            end
            notify("CAMERA SETTINGS RESTORED")
        elseif command == "zoom" and argument == "reset" then
            player.CameraMaxZoomDistance = savedZoom; notify("CAMERA ZOOM RESTORED")
        elseif command == "zoom" and value then
            player.CameraMaxZoomDistance = math.clamp(value, 8, 128)
            notify("CAMERA MAX ZOOM UPDATED")
        elseif command == "status" then
            local hp = humanoid and math.floor(humanoid.Health) or 0
            local maxHp = humanoid and math.floor(humanoid.MaxHealth) or 0
            local speedNow = humanoid and math.floor(humanoid.WalkSpeed) or 0
            local pos = root and root.Position or Vector3.zero
            notify(string.format("HP %d/%d  •  SPEED %d  •  XYZ %.0f %.0f %.0f", hp, maxHp, speedNow, pos.X, pos.Y, pos.Z))
        elseif command == "waypoint" and argument == "save" and parts[3] and root then
            local name = table.concat(parts, " ", 4)
            if name == "" then name = parts[3] end
            namedWaypoints[parts[3]] = root.CFrame
            notify("WAYPOINT SAVED: " .. parts[3])
        elseif command == "waypoint" and argument == "go" and parts[3] and namedWaypoints[parts[3]] and root then
            root.CFrame = namedWaypoints[parts[3]]
            notify("WAYPOINT LOADED: " .. parts[3])
        elseif command == "waypoint" and argument == "delete" and parts[3] then
            namedWaypoints[parts[3]] = nil
            notify("WAYPOINT DELETED: " .. parts[3])
        elseif command == "waypoint" and argument == "list" then
            local names = {}
            for name in pairs(namedWaypoints) do table.insert(names, name) end
            table.sort(names)
            notify(#names > 0 and ("WAYPOINTS: " .. table.concat(names, ", ")) or "NO SAVED WAYPOINTS")
        elseif command == "mark" and root then
            savedWaypoint = root.CFrame; notify("SESSION WAYPOINT SAVED")
        elseif command == "return" and root and savedWaypoint then
            root.CFrame = savedWaypoint; notify("RETURNED TO SESSION WAYPOINT")
        else
            notify("UNKNOWN COMMAND OR MISSING VALUE  •  TYPE HELP")
        end
    end
    commandInput.FocusLost:Connect(function(enterPressed)
        if not enterPressed then return end
        local raw = commandInput.Text
        if raw:gsub("%s+", "") == "" then return end
        table.insert(commandHistory, raw)
        if #commandHistory > 30 then table.remove(commandHistory, 1) end
        historyIndex = #commandHistory + 1
        runLocalCommand(raw)
        commandInput.Text = ""
    end)
    game:GetService("RunService").RenderStepped:Connect(function()
        if coordsLabel and coordsLabel.Parent then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local p = root.Position
                coordsLabel.Text = string.format("XYZ  %.1f  /  %.1f  /  %.1f", p.X, p.Y, p.Z)
            end
        end
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
        if processed or not panel.Visible or commandInput:IsFocused() then return end
        if input.KeyCode == Enum.KeyCode.Slash then
            commandInput:CaptureFocus()
        elseif input.KeyCode == Enum.KeyCode.Up and #commandHistory > 0 then
            historyIndex = math.max(1, historyIndex - 1)
            commandInput.Text = commandHistory[historyIndex]
            commandInput.CursorPosition = #commandInput.Text + 1
        elseif input.KeyCode == Enum.KeyCode.Down and #commandHistory > 0 then
            historyIndex = math.min(#commandHistory + 1, historyIndex + 1)
            commandInput.Text = commandHistory[historyIndex] or ""
            commandInput.CursorPosition = #commandInput.Text + 1
        end
    end)

    search:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(search.Text)
        for _, button in ipairs(actionButtons) do
            button.Visible = query == "" or string.find(string.lower(button.Text), query, 1, true) ~= nil
        end
    end)

    quickNav = make("TextButton", {
        Name = "Nav_COMMANDS", Position = UDim2.fromOffset(8, 496),
        Size = UDim2.new(1, -16, 0, 48), BackgroundColor3 = Color3.fromRGB(37, 43, 52),
        BackgroundTransparency = 1, Text = "", BorderSizePixel = 0, AutoButtonColor = false,
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, quickNav)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(34, 48), Font = Enum.Font.GothamMedium,
        Text = "⌘", TextColor3 = Color3.fromRGB(225, 232, 240), TextSize = 20,
    }, quickNav)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(52, 0),
        Size = UDim2.new(1, -58, 1, 0), Font = Enum.Font.GothamBold,
        Text = "COMMANDS", TextColor3 = Color3.fromRGB(174, 183, 194),
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, quickNav)
    quickMarker = make("Frame", {
        Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 32),
        BackgroundColor3 = Color3.fromRGB(190, 204, 220), BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, quickNav)
    quickNav.Activated:Connect(function() setGhostNavigation(quickNav, quickMarker, 0, 1450) end)
    quickNav.MouseEnter:Connect(function()
        if quickNav.BackgroundTransparency > 0.2 then
            TweenService:Create(quickNav, TweenInfo.new(0.14), {BackgroundTransparency = 0.5}):Play()
        end
    end)
    quickNav.MouseLeave:Connect(function()
        if quickMarker.BackgroundTransparency > 0.5 then
            TweenService:Create(quickNav, TweenInfo.new(0.16), {BackgroundTransparency = 1}):Play()
        end
    end)
    scrollBody.CanvasSize = UDim2.fromOffset(1100, 1910)
end


-- GHOST AIM ASSIST // opt-in camera mechanic for this experience.
-- Default key: K. Uses each character's actual Head part (R6/R15/scaled rigs).
do
    local aimEnabled = false
    local aimPower = 100
    local aimRadius = 140
    local aimTarget = nil
    local aimFrame = make("Frame", {
        Name = "AimAssistPanel",
        Position = UDim2.fromOffset(570, 540),
        Size = UDim2.fromOffset(510, 224),
        BackgroundColor3 = Color3.fromRGB(18, 19, 23),
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
    }, scrollBody)
    make("UICorner", {CornerRadius = UDim.new(0, 9)}, aimFrame)
    make("UIStroke", {Color = Color3.fromRGB(74, 25, 35), Transparency = 0.2, Thickness = 1}, aimFrame)

    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 10),
        Size = UDim2.fromOffset(300, 24), Font = Enum.Font.GothamBlack,
        Text = "AIM ASSIST", TextColor3 = red, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, aimFrame)

    local aimToggle = make("TextButton", {
        Position = UDim2.new(1, -126, 0, 9), Size = UDim2.fromOffset(110, 28),
        BackgroundColor3 = Color3.fromRGB(55, 58, 65), Text = "OFF  [K]",
        TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
        TextSize = 10, BorderSizePixel = 0, AutoButtonColor = true,
    }, aimFrame)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, aimToggle)

    local aimStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 43),
        Size = UDim2.new(1, -32, 0, 18), Font = Enum.Font.Gotham,
        Text = "DISABLED  •  Press K to toggle",
        TextColor3 = Color3.fromRGB(170, 176, 186), TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, aimFrame)

    local function makeAimSlider(y, labelText, initial, maxValue, suffix, changed)
        local label = make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(16, y),
            Size = UDim2.fromOffset(250, 18), Font = Enum.Font.GothamBold,
            Text = labelText, TextColor3 = Color3.fromRGB(220, 224, 232),
            TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        }, aimFrame)
        local valueLabel = make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(1, -70, 0, y),
            Size = UDim2.fromOffset(54, 18), Font = Enum.Font.GothamBold,
            Text = tostring(initial) .. suffix, TextColor3 = red, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
        }, aimFrame)
        local track = make("TextButton", {
            Position = UDim2.fromOffset(16, y + 23), Size = UDim2.new(1, -32, 0, 9),
            BackgroundColor3 = Color3.fromRGB(49, 51, 58), Text = "",
            BorderSizePixel = 0, AutoButtonColor = false,
        }, aimFrame)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
        local fill = make("Frame", {
            Size = UDim2.new(initial / maxValue, 0, 1, 0),
            BackgroundColor3 = red, BorderSizePixel = 0,
        }, track)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
        local draggingSlider = false
        local function setFromX(x)
            local width = math.max(1, track.AbsoluteSize.X)
            local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
            local value = math.floor(alpha * maxValue + 0.5)
            fill.Size = UDim2.new(value / maxValue, 0, 1, 0)
            valueLabel.Text = tostring(value) .. suffix
            changed(value)
        end
        track.Activated:Connect(function()
            setFromX(UserInputService:GetMouseLocation().X)
        end)
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                setFromX(input.Position.X)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                setFromX(input.Position.X)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = false
            end
        end)
    end

    local function setAimEnabled(value)
        aimEnabled = value
        aimToggle.Text = aimEnabled and "ON  [K]" or "OFF  [K]"
        aimToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(110, 11, 23) or Color3.fromRGB(55, 58, 65)
        aimStatus.Text = aimEnabled and "ACTIVE  •  Nearest head inside radius" or "DISABLED  •  Press K to toggle"
        if not aimEnabled then aimTarget = nil end
    end
    aimToggle.Activated:Connect(function() setAimEnabled(not aimEnabled) end)

    makeAimSlider(73, "ASSIST POWER", aimPower, 100, "%", function(value)
        aimPower = value
    end)
    makeAimSlider(126, "LOCK RADIUS", aimRadius, 400, " px", function(value)
        aimRadius = math.max(10, value)
    end)

    local targetLabel = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 181),
        Size = UDim2.new(1, -32, 0, 18), Font = Enum.Font.Gotham,
        Text = "TARGET  •  NONE", TextColor3 = Color3.fromRGB(170, 176, 186),
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, aimFrame)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.K then
            setAimEnabled(not aimEnabled)
        end
    end)

    RunService.RenderStepped:Connect(function()
        if not aimEnabled then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local center = camera.ViewportSize / 2
        local bestHead, bestPlayer, bestDistance = nil, nil, aimRadius
        for _, candidate in ipairs(Players:GetPlayers()) do
            if candidate ~= player and (not player.Team or candidate.Team ~= player.Team) then
                local character = candidate.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local head = character and character:FindFirstChild("Head")
                if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                    local screenPoint, onScreen = camera:WorldToViewportPoint(head.Position)
                    if onScreen and screenPoint.Z > 0 then
                        local distance = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                        if distance < bestDistance then
                            bestDistance, bestHead, bestPlayer = distance, head, candidate
                        end
                    end
                end
            end
        end
        aimTarget = bestPlayer
        if bestHead and aimPower > 0 then
            local desired = CFrame.lookAt(camera.CFrame.Position, bestHead.Position)
            local alpha = aimPower >= 100 and 1 or math.clamp(aimPower / 100 * 0.35, 0, 0.35)
            camera.CFrame = camera.CFrame:Lerp(desired, alpha)
        end
        targetLabel.Text = "TARGET  •  " .. (bestPlayer and bestPlayer.DisplayName or "NONE")
    end)
end

-- GHOST SESSION HUD // local quality-of-life telemetry; no player tracking.
do
    local hudEnabled = true
    local showFps, showPing, showClock = true, true, true
    local frameCount, elapsed, currentFps = 0, 0, 0

    local hud = make("Frame", {
        Name = "GhostSessionHUD",
        AnchorPoint = Vector2.new(0, 0),
        -- Left side, safely below Roblox's top bar and core GUI.
        Position = UDim2.new(0, 14, 0, 82),
        Size = UDim2.fromOffset(224, 76),
        BackgroundColor3 = Color3.fromRGB(9, 11, 15),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = true,
    }, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, hud)
    make("UIStroke", {Color = Color3.fromRGB(133, 148, 166), Thickness = 1, Transparency = 0.3}, hud)
    make("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(34, 39, 47), Color3.fromRGB(10, 12, 16)),
        Rotation = 90,
    }, hud)

    local hudTitle = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 6),
        Size = UDim2.new(1, -20, 0, 16),
        Font = Enum.Font.GothamBlack,
        Text = "G H O S T  /  SESSION",
        TextColor3 = Color3.fromRGB(220, 228, 238),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hud)
    local hudText = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 25),
        Size = UDim2.new(1, -20, 0, 42),
        Font = Enum.Font.Code,
        Text = "FPS  --   PING  --\\n--:--:--",
        TextColor3 = Color3.fromRGB(191, 202, 216),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, hud)

    local utilityCard = make("Frame", {
        Name = "SessionUtilities",
        Position = UDim2.fromOffset(570, 1690),
        Size = UDim2.fromOffset(510, 252),
        BackgroundColor3 = Color3.fromRGB(17, 20, 25),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
    }, scrollBody)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, utilityCard)
    make("UIStroke", {Color = Color3.fromRGB(92, 105, 121), Thickness = 1, Transparency = 0.25}, utilityCard)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.new(1, -32, 0, 22),
        Font = Enum.Font.GothamBlack,
        Text = "SESSION HUD",
        TextColor3 = Color3.fromRGB(220, 228, 238),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, utilityCard)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 18),
        Font = Enum.Font.Gotham,
        Text = "Local performance readout  •  press F6 to hide/show",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, utilityCard)

    local function hudToggle(label, x, getter, setter)
        local button = make("TextButton", {
            Position = UDim2.fromOffset(x, 76),
            Size = UDim2.fromOffset(150, 34),
            BackgroundColor3 = Color3.fromRGB(43, 50, 60),
            Text = label .. "  [ON]",
            TextColor3 = Color3.fromRGB(241, 244, 248),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            BorderSizePixel = 0,
        }, utilityCard)
        make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        local function refresh()
            local enabled = getter()
            button.Text = label .. (enabled and "  [ON]" or "  [OFF]")
            button.BackgroundColor3 = enabled and Color3.fromRGB(73, 86, 101) or Color3.fromRGB(34, 37, 43)
        end
        button.Activated:Connect(function()
            setter(not getter())
            refresh()
        end)
        refresh()
    end

    hudToggle("FPS", 16, function() return showFps end, function(v) showFps = v end)
    hudToggle("PING", 180, function() return showPing end, function(v) showPing = v end)
    hudToggle("CLOCK", 344, function() return showClock end, function(v) showClock = v end)

    -- CENTER RETICLE // purely visual client-side aiming reference.
    local reticleEnabled = false
    local reticleSize = 12
    local reticle = make("Frame", {
        Name = "GhostCenterReticle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 200,
    }, gui)

    local reticleParts = {}
    local function addReticlePart(name, position, size)
        local part = make("Frame", {
            Name = name,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = position,
            Size = size,
            BackgroundColor3 = Color3.fromRGB(238, 242, 248),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            ZIndex = 201,
        }, reticle)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, part)
        table.insert(reticleParts, part)
    end

    local function rebuildReticle()
        for _, part in ipairs(reticleParts) do part:Destroy() end
        table.clear(reticleParts)
        local gap = math.max(3, math.floor(reticleSize * 0.32))
        local arm = math.max(5, math.floor(reticleSize * 0.65))
        addReticlePart("Top", UDim2.fromOffset(0, -(gap + arm / 2)), UDim2.fromOffset(2, arm))
        addReticlePart("Bottom", UDim2.fromOffset(0, gap + arm / 2), UDim2.fromOffset(2, arm))
        addReticlePart("Left", UDim2.fromOffset(-(gap + arm / 2), 0), UDim2.fromOffset(arm, 2))
        addReticlePart("Right", UDim2.fromOffset(gap + arm / 2, 0), UDim2.fromOffset(arm, 2))
        addReticlePart("Center", UDim2.fromOffset(0, 0), UDim2.fromOffset(3, 3))
    end
    rebuildReticle()

    local reticleButton = make("TextButton", {
        Position = UDim2.fromOffset(16, 174),
        Size = UDim2.fromOffset(220, 32),
        BackgroundColor3 = Color3.fromRGB(43, 50, 60),
        Text = "CENTER RETICLE  [OFF]",
        TextColor3 = Color3.fromRGB(241, 244, 248),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
    }, utilityCard)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, reticleButton)

    local sizeButton = make("TextButton", {
        Position = UDim2.fromOffset(246, 174),
        Size = UDim2.fromOffset(248, 32),
        BackgroundColor3 = Color3.fromRGB(43, 50, 60),
        Text = "RETICLE SIZE  [12]",
        TextColor3 = Color3.fromRGB(241, 244, 248),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        BorderSizePixel = 0,
    }, utilityCard)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, sizeButton)

    local function setReticleEnabled(value)
        reticleEnabled = value
        reticle.Visible = value
        reticleButton.Text = "CENTER RETICLE  [" .. (value and "ON" or "OFF") .. "]"
        reticleButton.BackgroundColor3 = value and Color3.fromRGB(73, 86, 101) or Color3.fromRGB(43, 50, 60)
    end
    reticleButton.Activated:Connect(function()
        setReticleEnabled(not reticleEnabled)
    end)
    sizeButton.Activated:Connect(function()
        reticleSize = reticleSize == 12 and 18 or (reticleSize == 18 and 24 or 12)
        rebuildReticle()
        sizeButton.Text = "RETICLE SIZE  [" .. tostring(reticleSize) .. "]"
    end)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 216),
        Size = UDim2.new(1, -32, 0, 24),
        Font = Enum.Font.Gotham,
        Text = "F6  •  HUD     |     V  •  Reticle     |     Local display only",
        TextColor3 = Color3.fromRGB(143, 153, 167),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, utilityCard)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.F6 then
            hudEnabled = not hudEnabled
            hud.Visible = hudEnabled
        elseif input.KeyCode == Enum.KeyCode.V then
            setReticleEnabled(not reticleEnabled)
        end
    end)

    RunService.RenderStepped:Connect(function(dt)
        frameCount += 1
        elapsed += dt
        if elapsed < 0.5 then return end
        currentFps = math.floor(frameCount / math.max(elapsed, 0.001) + 0.5)
        frameCount, elapsed = 0, 0

        local parts = {}
        if showFps then table.insert(parts, "FPS  " .. tostring(currentFps)) end
        if showPing then
            local pingMs = 0
            local ok, ping = pcall(function() return player:GetNetworkPing() end)
            if ok and type(ping) == "number" then pingMs = math.floor(ping * 1000 + 0.5) end
            table.insert(parts, "PING  " .. tostring(pingMs) .. " ms")
        end
        if showClock then table.insert(parts, os.date("%H:%M:%S")) end
        hudText.Text = #parts > 0 and table.concat(parts, "\\n") or "HUD METRICS OFF"
        hud.Visible = hudEnabled
    end)
end

-- GHOST STUDIO UPGRADES // performance graph, camera presets, and UI customization.
do
    local studioY = 1960
    local function makeCard(name, title, y, height)
        local card = make("Frame", {
            Name = name,
            Position = UDim2.fromOffset(570, y),
            Size = UDim2.fromOffset(510, height),
            BackgroundColor3 = Color3.fromRGB(17, 20, 25),
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
        }, scrollBody)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
        make("UIStroke", {Color = Color3.fromRGB(92, 105, 121), Thickness = 1, Transparency = 0.25}, card)
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(16, 12),
            Size = UDim2.new(1, -32, 0, 22),
            Font = Enum.Font.GothamBlack,
            Text = title,
            TextColor3 = Color3.fromRGB(220, 228, 238),
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        return card
    end

    -- PERFORMANCE CENTER: rolling frame-time history and memory estimate.
    local perfCard = makeCard("GhostPerformanceCenter", "PERFORMANCE CENTER", studioY, 190)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 16),
        Font = Enum.Font.Gotham,
        Text = "LIVE FRAME RATE HISTORY  •  CLIENT MEMORY",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, perfCard)
    local graph = make("Frame", {
        Position = UDim2.fromOffset(16, 62),
        Size = UDim2.fromOffset(310, 82),
        BackgroundColor3 = Color3.fromRGB(10, 13, 17),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, perfCard)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, graph)
    local graphBars = {}
    for i = 1, 40 do
        graphBars[i] = make("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / 40, 1, 1, -5),
            Size = UDim2.new(1 / 40, -2, 0, 8),
            BackgroundColor3 = Color3.fromRGB(184, 198, 216),
            BorderSizePixel = 0,
        }, graph)
        make("UICorner", {CornerRadius = UDim.new(0, 2)}, graphBars[i])
    end
    local perfReadout = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(340, 65),
        Size = UDim2.fromOffset(154, 76),
        Font = Enum.Font.Code,
        Text = "FPS  --\nFRAME  -- ms\nMEM  -- MB",
        TextColor3 = Color3.fromRGB(211, 221, 234),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, perfCard)
    local perfHistory = {}
    local perfFrames, perfTime = 0, 0
    local perfLastUpdate = 0
    local StatsService = game:GetService("Stats")
    RunService.RenderStepped:Connect(function(dt)
        perfFrames += 1
        perfTime += dt
        if perfTime < 0.25 then return end
        local fps = math.floor(perfFrames / math.max(perfTime, 0.001) + 0.5)
        local frameMs = 1000 / math.max(fps, 1)
        perfFrames, perfTime = 0, 0
        table.insert(perfHistory, fps)
        if #perfHistory > 40 then table.remove(perfHistory, 1) end
        for i, bar in ipairs(graphBars) do
            local sample = perfHistory[i] or fps
            local height = math.clamp(sample / 120, 0.06, 1) * 70
            bar.Size = UDim2.new(1 / 40, -2, 0, height)
            bar.BackgroundColor3 = sample < 30 and Color3.fromRGB(214, 139, 145)
                or (sample < 50 and Color3.fromRGB(211, 190, 145) or Color3.fromRGB(184, 198, 216))
        end
        local memory = 0
        pcall(function() memory = StatsService:GetTotalMemoryUsageMb() end)
        perfReadout.Text = string.format("FPS  %d\nFRAME  %.1f ms\nMEM  %.0f MB", fps, frameMs, memory)
    end)

    -- CAMERA STUDIO: useful presets and a clean toggle for camera motion.
    local cameraCard = makeCard("GhostCameraStudio", "CAMERA STUDIO", studioY + 202, 142)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 16),
        Font = Enum.Font.Gotham,
        Text = "FIELD OF VIEW PRESETS  •  LOCAL CAMERA SETTINGS",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, cameraCard)
    local function studioButton(parent, label, x, y, width)
        local button = make("TextButton", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(width, 34),
            BackgroundColor3 = Color3.fromRGB(43, 50, 60),
            Text = label,
            TextColor3 = Color3.fromRGB(241, 244, 248),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            BorderSizePixel = 0,
        }, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        return button
    end
    for index, preset in ipairs({{"CINEMATIC", 60}, {"DEFAULT", 70}, {"WIDE", 85}, {"ULTRA", 95}}) do
        local button = studioButton(cameraCard, preset[1] .. "  " .. preset[2] .. "°", 16 + (index - 1) * 121, 66, 113)
        button.Activated:Connect(function()
            enhancements.fov = preset[2]
            applyFov()
        end)
    end
    local motionButton = studioButton(cameraCard, "CAMERA MOTION: ON", 16, 106, 478)
    local function refreshMotionButton()
        motionButton.Text = "CAMERA MOTION: " .. (enhancements.cameraEffects and "ON" or "OFF")
        motionButton.BackgroundColor3 = enhancements.cameraEffects and Color3.fromRGB(73, 86, 101) or Color3.fromRGB(34, 37, 43)
    end
    motionButton.Activated:Connect(function()
        enhancements.cameraEffects = not enhancements.cameraEffects
        refreshMotionButton()
    end)
    refreshMotionButton()

    -- FIVE NEW UTILITIES: lighting presets, waypoint pins, screenshot mode,
    -- accessibility, and quick character/camera actions.
    local function studioButton(parent, label, x, y, width)
        local button = make("TextButton", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(width, 32),
            BackgroundColor3 = Color3.fromRGB(43, 50, 60),
            Text = label,
            TextColor3 = Color3.fromRGB(241, 244, 248),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            BorderSizePixel = 0,
            AutoButtonColor = true,
        }, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        return button
    end

    -- 1) LOCAL LIGHTING PRESETS
    local Lighting = game:GetService("Lighting")
    local originalLighting = {
        ClockTime = Lighting.ClockTime,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
    }
    local lightingCard = makeCard("GhostLightingPresets", "WORLD LIGHTING PRESETS", studioY + 356, 104)
    local lightingStatus = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "LOCAL VIEW ONLY  •  DOES NOT CHANGE THE SERVER",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, lightingCard)
    local function lightingPreset(mode)
        if mode == "DAY" then
            Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 14, 2, true
            Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120), Color3.fromRGB(140, 140, 140)
        elseif mode == "NIGHT" then
            Lighting.ClockTime, Lighting.Brightness, Lighting.GlobalShadows = 0, 1, true
            Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(45, 48, 62), Color3.fromRGB(55, 58, 72)
        else
            for property, value in pairs(originalLighting) do Lighting[property] = value end
        end
        lightingStatus.Text = "ACTIVE PRESET  •  " .. mode .. "  •  LOCAL VIEW"
    end
    studioButton(lightingCard, "DAY", 16, 62, 145).Activated:Connect(function() lightingPreset("DAY") end)
    studioButton(lightingCard, "NIGHT", 174, 62, 145).Activated:Connect(function() lightingPreset("NIGHT") end)
    studioButton(lightingCard, "RESTORE", 332, 62, 162).Activated:Connect(function() lightingPreset("RESTORE") end)

    -- 2) PERSONAL WAYPOINT PINS (markers only; no player tracking or teleport).
    local waypointCard = makeCard("GhostWaypointPins", "PERSONAL WAYPOINT PINS", studioY + 472, 112)
    local waypointStatus = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "0 / 5 SAVED  •  MARK YOUR CURRENT LOCATION",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, waypointCard)
    local waypointFolder = Instance.new("Folder")
    waypointFolder.Name = "GhostLocalWaypoints"
    waypointFolder.Parent = workspace
    local waypoints = {}
    local function refreshWaypoints()
        waypointStatus.Text = tostring(#waypoints) .. " / 5 SAVED  •  LOCAL MAP MARKERS"
    end
    studioButton(waypointCard, "MARK LOCATION", 16, 64, 220).Activated:Connect(function()
        if #waypoints >= 5 then waypointStatus.Text = "LIMIT REACHED  •  CLEAR A PIN FIRST" return end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then waypointStatus.Text = "CHARACTER NOT READY" return end
        local index = #waypoints + 1
        local marker = Instance.new("Part")
        marker.Name = "Waypoint" .. index
        marker.Anchored, marker.CanCollide, marker.CanTouch, marker.CanQuery = true, false, false, false
        marker.Transparency = 1
        marker.Size = Vector3.new(1, 1, 1)
        marker.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
        marker.Parent = waypointFolder
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.fromOffset(150, 34)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.AlwaysOnTop = false
        billboard.Parent = marker
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundColor3 = Color3.fromRGB(15, 19, 25)
        label.BackgroundTransparency = 0.15
        label.TextColor3 = Color3.fromRGB(225, 234, 245)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.Text = "PIN " .. index
        label.Parent = billboard
        Instance.new("UICorner", label).CornerRadius = UDim.new(0, 6)
        table.insert(waypoints, marker)
        refreshWaypoints()
    end)
    studioButton(waypointCard, "CLEAR PINS", 250, 64, 244).Activated:Connect(function()
        for _, marker in ipairs(waypoints) do marker:Destroy() end
        table.clear(waypoints)
        refreshWaypoints()
    end)

    -- 3) SCREENSHOT MODE, toggleable even while the Ghost GUI is hidden.
    local screenshotCard = makeCard("GhostScreenshotMode", "SCREENSHOT MODE", studioY + 596, 100)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "HIDES GHOST UI FOR CLEAN SCREENSHOTS  •  F8 TO RESTORE",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, screenshotCard)
    local screenshotButton = studioButton(screenshotCard, "ENABLE SCREENSHOT MODE  [F8]", 16, 61, 478)
    local screenshotMode = false
    local function setScreenshotMode(enabled)
        screenshotMode = enabled
        gui.Enabled = not enabled
        screenshotButton.Text = enabled and "SCREENSHOT MODE ACTIVE  [F8 TO RESTORE]" or "ENABLE SCREENSHOT MODE  [F8]"
    end
    screenshotButton.Activated:Connect(function() setScreenshotMode(not screenshotMode) end)
    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.F8 then
            setScreenshotMode(not screenshotMode)
        end
    end)

    -- 4) ACCESSIBILITY / REDUCED MOTION.
    local accessCard = makeCard("GhostAccessibility", "ACCESSIBILITY", studioY + 708, 100)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "REDUCE CAMERA MOVEMENT EFFECTS",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, accessCard)
    local reducedMotion = false
    local reducedMotionButton = studioButton(accessCard, "REDUCED MOTION: OFF", 16, 61, 478)
    reducedMotionButton.Activated:Connect(function()
        reducedMotion = not reducedMotion
        enhancements.cameraEffects = not reducedMotion
        reducedMotionButton.Text = "REDUCED MOTION: " .. (reducedMotion and "ON" or "OFF")
        reducedMotionButton.BackgroundColor3 = reducedMotion and Color3.fromRGB(73, 86, 101) or Color3.fromRGB(43, 50, 60)
    end)

    -- 5) QUICK ACTIONS.
    local quickCard = makeCard("GhostQuickActions", "QUICK ACTIONS", studioY + 820, 100)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "RESET YOUR CAMERA OR RESPAWN YOUR CHARACTER",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, quickCard)
    studioButton(quickCard, "RESET CAMERA", 16, 61, 220).Activated:Connect(function()
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = 70
            camera.CameraType = Enum.CameraType.Custom
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid then camera.CameraSubject = humanoid end
        end
        enhancements.fov = 70
    end)
    studioButton(quickCard, "RESPAWN", 250, 61, 244).Activated:Connect(function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.Health = 0 end
    end)

    -- SHADER LAB: expanded client-side post-processing presets.
    local shaderCard = makeCard("GhostShaderLab", "SHADER LAB  //  VISUAL PROFILES", studioY + 932, 184)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "8 COLOR PROFILES  •  LOCAL POST-FX  •  CINEMATIC EFFECTS MAY LOWER FPS",
        TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, shaderCard)

    local shaderFolder = Lighting:FindFirstChild("GhostLocalPostFX")
    if shaderFolder then shaderFolder:Destroy() end
    shaderFolder = Instance.new("Folder")
    shaderFolder.Name = "GhostLocalPostFX"
    shaderFolder.Parent = Lighting

    local colorGrade = Instance.new("ColorCorrectionEffect")
    colorGrade.Name = "GhostColorGrade"
    colorGrade.Enabled = false
    colorGrade.Parent = shaderFolder

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "GhostBloom"
    bloom.Enabled = false
    bloom.Parent = shaderFolder

    local sunRays = Instance.new("SunRaysEffect")
    sunRays.Name = "GhostSunRays"
    sunRays.Enabled = false
    sunRays.Parent = shaderFolder

    local depthBlur = Instance.new("DepthOfFieldEffect")
    depthBlur.Name = "GhostDepthOfField"
    depthBlur.Enabled = false
    depthBlur.Parent = shaderFolder

    local shaderStatus = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 160),
        Size = UDim2.new(1, -32, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "PROFILE: OFF  •  LOCAL ONLY",
        TextColor3 = Color3.fromRGB(187, 199, 214),
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, shaderCard)

    local shaderProfiles = {
        CINEMATIC = {
            brightness = -0.025, contrast = 0.17, saturation = -0.06,
            tint = Color3.fromRGB(222, 232, 255),
            bloom = true, bloomIntensity = 0.28, bloomSize = 22, bloomThreshold = 1.2,
            rays = true, rayIntensity = 0.075, raySpread = 0.72,
            dof = true, far = 0.07, near = 0.02, focus = 42, radius = 22,
        },
        VIBRANT = {
            brightness = 0.015, contrast = 0.08, saturation = 0.32,
            tint = Color3.fromRGB(255, 248, 238),
            bloom = true, bloomIntensity = 0.16, bloomSize = 16, bloomThreshold = 1.35,
        },
        NOIR = {
            brightness = -0.015, contrast = 0.25, saturation = -1,
            tint = Color3.fromRGB(222, 228, 240),
        },
        DUSK = {
            brightness = -0.035, contrast = 0.19, saturation = 0.08,
            tint = Color3.fromRGB(190, 174, 230),
            bloom = true, bloomIntensity = 0.12, bloomSize = 18, bloomThreshold = 1.4,
        },
        ARCTIC = {
            brightness = 0.015, contrast = 0.12, saturation = -0.04,
            tint = Color3.fromRGB(190, 225, 255),
            bloom = true, bloomIntensity = 0.10, bloomSize = 14, bloomThreshold = 1.5,
        },
        SUNSET = {
            brightness = -0.01, contrast = 0.14, saturation = 0.18,
            tint = Color3.fromRGB(255, 205, 166),
            bloom = true, bloomIntensity = 0.20, bloomSize = 20, bloomThreshold = 1.25,
            rays = true, rayIntensity = 0.055, raySpread = 0.8,
        },
        DREAM = {
            brightness = 0.025, contrast = -0.04, saturation = 0.16,
            tint = Color3.fromRGB(230, 220, 255),
            bloom = true, bloomIntensity = 0.22, bloomSize = 28, bloomThreshold = 1.1,
            dof = true, far = 0.045, near = 0.015, focus = 55, radius = 30,
        },
    }

    local function setShaderPreset(preset)
        local profile = shaderProfiles[preset]
        local enabled = profile ~= nil
        colorGrade.Enabled = enabled
        bloom.Enabled = enabled and profile.bloom == true
        sunRays.Enabled = enabled and profile.rays == true
        depthBlur.Enabled = enabled and profile.dof == true

        if profile then
            colorGrade.Brightness = profile.brightness
            colorGrade.Contrast = profile.contrast
            colorGrade.Saturation = profile.saturation
            colorGrade.TintColor = profile.tint

            bloom.Intensity = profile.bloomIntensity or 0
            bloom.Size = profile.bloomSize or 16
            bloom.Threshold = profile.bloomThreshold or 1.5

            sunRays.Intensity = profile.rayIntensity or 0
            sunRays.Spread = profile.raySpread or 0.8

            depthBlur.FarIntensity = profile.far or 0
            depthBlur.NearIntensity = profile.near or 0
            depthBlur.FocusDistance = profile.focus or 50
            depthBlur.InFocusRadius = profile.radius or 24
        end

        shaderStatus.Text = "PROFILE: " .. preset .. "  •  " .. (enabled and "LOCAL ONLY" or "ALL EFFECTS OFF")
    end

    local profileButtons = {
        {"CINEMATIC", 16, 64}, {"VIBRANT", 137, 64}, {"NOIR", 258, 64}, {"DUSK", 379, 64},
        {"ARCTIC", 16, 103}, {"SUNSET", 137, 103}, {"DREAM", 258, 103}, {"OFF", 379, 103},
    }
    for _, entry in ipairs(profileButtons) do
        local name, x, y = entry[1], entry[2], entry[3]
        studioButton(shaderCard, name, x, y, 112).Activated:Connect(function()
            setShaderPreset(name)
        end)
    end

    -- GHOST EXPANSION PACK // extra local-only environment, camera, and recovery tools.
    -- These controls affect only this player's client view.
    local extraFogOriginal = {
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FogColor = Lighting.FogColor,
        ExposureCompensation = Lighting.ExposureCompensation,
    }

    local fogCard = makeCard("GhostFogLab", "FOG LAB  //  ENVIRONMENT TUNING", 3100, 126)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 15), Font = Enum.Font.Gotham,
        Text = "LOCAL ATMOSPHERE CONTROLS  •  RESTORE RETURNS YOUR ORIGINAL VALUES",
        TextColor3 = Color3.fromRGB(153, 164, 179), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, fogCard)
    local fogStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 103),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "PROFILE: ORIGINAL", TextColor3 = Color3.fromRGB(187, 199, 214),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, fogCard)
    studioButton(fogCard, "CLEAR FOG", 16, 63, 145).Activated:Connect(function()
        Lighting.FogStart, Lighting.FogEnd = 0, 100000
        Lighting.ExposureCompensation = 0
        fogStatus.Text = "PROFILE: CLEAR  •  LOCAL VIEW"
    end)
    studioButton(fogCard, "SOFT FOG", 174, 63, 145).Activated:Connect(function()
        Lighting.FogStart, Lighting.FogEnd = 40, 650
        Lighting.FogColor = Color3.fromRGB(155, 166, 181)
        Lighting.ExposureCompensation = 0
        fogStatus.Text = "PROFILE: SOFT  •  LOCAL VIEW"
    end)
    studioButton(fogCard, "RESTORE", 332, 63, 162).Activated:Connect(function()
        for property, value in pairs(extraFogOriginal) do Lighting[property] = value end
        fogStatus.Text = "PROFILE: ORIGINAL VALUES RESTORED"
    end)

    local cameraCard = makeCard("GhostCameraPresets", "CAMERA QUICK PRESETS", 3240, 126)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 15), Font = Enum.Font.Gotham,
        Text = "FIELD OF VIEW PRESETS  •  CLIENT CAMERA ONLY",
        TextColor3 = Color3.fromRGB(153, 164, 179), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, cameraCard)
    local cameraPresetStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 103),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "FOV: DEFAULT", TextColor3 = Color3.fromRGB(187, 199, 214),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, cameraCard)
    local function setGhostFov(value)
        local currentCamera = workspace.CurrentCamera
        if currentCamera then
            currentCamera.FieldOfView = value
            cameraPresetStatus.Text = "FOV: " .. tostring(value) .. "°"
        end
    end
    studioButton(cameraCard, "DEFAULT  70°", 16, 63, 145).Activated:Connect(function() setGhostFov(70) end)
    studioButton(cameraCard, "WIDE  85°", 174, 63, 145).Activated:Connect(function() setGhostFov(85) end)
    studioButton(cameraCard, "ULTRA  100°", 332, 63, 162).Activated:Connect(function() setGhostFov(100) end)

    local coordsCard = makeCard("GhostCoordinates", "COORDINATE HUD", 3380, 146)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 15), Font = Enum.Font.Gotham,
        Text = "OPTIONAL POSITION READOUT  •  VISIBLE ONLY TO YOU",
        TextColor3 = Color3.fromRGB(153, 164, 179), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, coordsCard)
    local coordsHud = make("TextLabel", {
        Name = "GhostCoordinatesHUD",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -28),
        Size = UDim2.fromOffset(250, 30),
        BackgroundColor3 = Color3.fromRGB(13, 17, 23),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Text = "X  --   Y  --   Z  --",
        TextColor3 = Color3.fromRGB(235, 241, 249),
        Font = Enum.Font.Code, TextSize = 12,
        Visible = false, ZIndex = 20,
    }, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, coordsHud)
    make("UIStroke", {Color = Color3.fromRGB(137, 153, 174), Transparency = 0.35}, coordsHud)
    local coordsEnabled = false
    local coordsConnection = RunService.RenderStepped:Connect(function()
        if not coordsEnabled then return end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local p = root.Position
            coordsHud.Text = string.format("X  %.1f    Y  %.1f    Z  %.1f", p.X, p.Y, p.Z)
        else
            coordsHud.Text = "POSITION UNAVAILABLE"
        end
    end)
    local coordsToggle = studioButton(coordsCard, "SHOW COORDINATES", 16, 65, 230)
    local coordsHide = studioButton(coordsCard, "HIDE HUD", 258, 65, 236)
    local function setCoordsVisible(enabled)
        coordsEnabled = enabled
        coordsHud.Visible = enabled
        coordsToggle.Text = enabled and "COORDINATES: ON" or "SHOW COORDINATES"
    end
    coordsToggle.Activated:Connect(function() setCoordsVisible(not coordsEnabled) end)
    coordsHide.Activated:Connect(function() setCoordsVisible(false) end)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 110),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "The readout can be moved by editing its Position in this LocalScript.",
        TextColor3 = Color3.fromRGB(153, 164, 179), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, coordsCard)

    local recoveryCard = makeCard("GhostRecoveryTools", "CHARACTER & CAMERA RECOVERY", 3540, 126)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 15), Font = Enum.Font.Gotham,
        Text = "LOCAL RECOVERY ACTIONS  •  DOES NOT AFFECT OTHER PLAYERS",
        TextColor3 = Color3.fromRGB(153, 164, 179), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, recoveryCard)
    local recoveryStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 103),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "READY", TextColor3 = Color3.fromRGB(187, 199, 214),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, recoveryCard)
    studioButton(recoveryCard, "STOP MOMENTUM", 16, 63, 145).Activated:Connect(function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            recoveryStatus.Text = "MOMENTUM CLEARED"
        else
            recoveryStatus.Text = "CHARACTER NOT READY"
        end
    end)
    studioButton(recoveryCard, "RESET CAMERA", 174, 63, 145).Activated:Connect(function()
        local currentCamera = workspace.CurrentCamera
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if currentCamera and humanoid then
            currentCamera.CameraType = Enum.CameraType.Custom
            currentCamera.CameraSubject = humanoid
            recoveryStatus.Text = "CAMERA RESTORED"
        else
            recoveryStatus.Text = "CAMERA OR CHARACTER NOT READY"
        end
    end)
    studioButton(recoveryCard, "STAND UP", 332, 63, 162).Activated:Connect(function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Sit = false
            humanoid.PlatformStand = false
            recoveryStatus.Text = "CHARACTER CONTROL RESTORED"
        else
            recoveryStatus.Text = "CHARACTER NOT READY"
        end
    end)


    -- GHOST FIELD KIT // 20 extra local-only quality-of-life features.
    local fieldHud = make("TextLabel", {
        Name = "GhostFieldHUD", AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.new(0, 18, 0, 116), Size = UDim2.fromOffset(250, 24),
        BackgroundColor3 = Color3.fromRGB(13, 17, 23), BackgroundTransparency = 0.14,
        BorderSizePixel = 0, Text = "", TextColor3 = Color3.fromRGB(235, 241, 249),
        Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false, ZIndex = 20,
    }, gui)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, fieldHud)
    make("UIStroke", {Color = Color3.fromRGB(137, 153, 174), Transparency = 0.4}, fieldHud)
    local fieldFlags = {clock = false, compass = false, speed = false, altitude = false}
    local fieldHudConnection = RunService.RenderStepped:Connect(function()
        if not (fieldFlags.clock or fieldFlags.compass or fieldFlags.speed or fieldFlags.altitude) then
            fieldHud.Visible = false
            return
        end
        local parts = {}
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local camera = workspace.CurrentCamera
        if fieldFlags.clock then table.insert(parts, os.date("%H:%M:%S")) end
        if fieldFlags.compass and camera then
            local look = camera.CFrame.LookVector
            local heading = (math.deg(math.atan2(-look.X, -look.Z)) + 360) % 360
            local directions = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
            local index = math.floor((heading + 22.5) / 45) % 8 + 1
            table.insert(parts, string.format("%s %03d°", directions[index], heading))
        end
        if root and fieldFlags.speed then
            table.insert(parts, string.format("%.1f studs/s", root.AssemblyLinearVelocity.Magnitude))
        end
        if root and fieldFlags.altitude then
            table.insert(parts, string.format("Y %.1f", root.Position.Y))
        end
        fieldHud.Text = "  " .. table.concat(parts, "   |   ")
        fieldHud.Size = UDim2.fromOffset(math.clamp(30 + #fieldHud.Text * 7, 190, 520), 24)
        fieldHud.Visible = #parts > 0
    end)

    local fieldHudCard = makeCard("GhostFieldHUDCard", "FIELD HUD  •  4 FEATURES", 3710, 132)
    local function fieldHudButton(label, key, x)
        local button = studioButton(fieldHudCard, label, x, 62, 112)
        button.Activated:Connect(function()
            fieldFlags[key] = not fieldFlags[key]
            button.Text = label .. (fieldFlags[key] and "  ON" or "  OFF")
        end)
    end
    fieldHudButton("CLOCK", "clock", 16)
    fieldHudButton("COMPASS", "compass", 137)
    fieldHudButton("SPEED", "speed", 258)
    fieldHudButton("ALTITUDE", "altitude", 379)

    local zoomCard = makeCard("GhostZoomCard", "CAMERA DISTANCE  •  4 FEATURES", 3850, 132)
    local zoomStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 103),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "CAMERA DISTANCE PRESETS", TextColor3 = Color3.fromRGB(187, 199, 214),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, zoomCard)
    local function setZoom(value, label)
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = value
        zoomStatus.Text = "MAX CAMERA DISTANCE: " .. label
    end
    studioButton(zoomCard, "CLOSE  12", 16, 62, 112).Activated:Connect(function() setZoom(12, "12") end)
    studioButton(zoomCard, "MEDIUM  24", 137, 62, 112).Activated:Connect(function() setZoom(24, "24") end)
    studioButton(zoomCard, "FAR  40", 258, 62, 112).Activated:Connect(function() setZoom(40, "40") end)
    studioButton(zoomCard, "DEFAULT", 379, 62, 115).Activated:Connect(function()
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 128
        zoomStatus.Text = "CAMERA DISTANCE RESTORED"
    end)

    local soundCard = makeCard("GhostSoundCard", "LOCAL AUDIO  •  2 FEATURES", 3990, 132)
    local SoundService = game:GetService("SoundService")
    local originalMasterVolume = SoundService.Volume
    local audioStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 103),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Gotham,
        Text = "MASTER VOLUME: " .. tostring(math.floor(originalMasterVolume * 100)) .. "%",
        TextColor3 = Color3.fromRGB(187, 199, 214), TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, soundCard)
    studioButton(soundCard, "MUTE LOCAL AUDIO", 16, 62, 230).Activated:Connect(function()
        SoundService.Volume = 0
        audioStatus.Text = "LOCAL AUDIO MUTED"
    end)
    studioButton(soundCard, "RESTORE AUDIO", 258, 62, 236).Activated:Connect(function()
        SoundService.Volume = originalMasterVolume
        audioStatus.Text = "MASTER VOLUME RESTORED"
    end)

    local visualCard = makeCard("GhostVisualCard", "VISUAL TUNING  •  4 FEATURES", 4130, 132)
    local originalBrightness = Lighting.Brightness
    local originalAmbient = Lighting.Ambient
    local originalOutdoorAmbient = Lighting.OutdoorAmbient
    local colorGrade = Instance.new("ColorCorrectionEffect")
    colorGrade.Name = "GhostFieldColorGrade"
    colorGrade.Brightness = 0.02
    colorGrade.Contrast = 0.12
    colorGrade.Saturation = 0.18
    colorGrade.Enabled = false
    colorGrade.Parent = Lighting
    local fieldBloom = Instance.new("BloomEffect")
    fieldBloom.Name = "GhostFieldBloom"
    fieldBloom.Intensity = 0.35
    fieldBloom.Size = 24
    fieldBloom.Threshold = 1.1
    fieldBloom.Enabled = false
    fieldBloom.Parent = Lighting
    local fieldRays = Instance.new("SunRaysEffect")
    fieldRays.Name = "GhostFieldSunRays"
    fieldRays.Intensity = 0.08
    fieldRays.Spread = 0.7
    fieldRays.Enabled = false
    fieldRays.Parent = Lighting
    local fieldAtmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    local originalAtmosphereEnabled = fieldAtmosphere and fieldAtmosphere.Parent == Lighting
    local atmosphereHidden = false
    studioButton(visualCard, "BRIGHTEN", 16, 62, 112).Activated:Connect(function()
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(145, 145, 155)
        Lighting.OutdoorAmbient = Color3.fromRGB(175, 175, 185)
    end)
    studioButton(visualCard, "COLOR POP", 137, 62, 112).Activated:Connect(function()
        colorGrade.Enabled = not colorGrade.Enabled
    end)
    studioButton(visualCard, "BLOOM", 258, 62, 112).Activated:Connect(function()
        fieldBloom.Enabled = not fieldBloom.Enabled
    end)
    studioButton(visualCard, "SUN RAYS", 379, 62, 115).Activated:Connect(function()
        fieldRays.Enabled = not fieldRays.Enabled
    end)

    local worldCard = makeCard("GhostWorldCard", "WORLD & CHARACTER VISIBILITY  •  4 FEATURES", 4270, 132)
    local visibilityCache = {}
    local particleCache = {}
    local function setAccessoryVisibility(hidden)
        local character = player.Character
        if not character then return end
        for _, item in ipairs(character:GetDescendants()) do
            if item:IsA("Accessory") then
                for _, part in ipairs(item:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if hidden then
                            if visibilityCache[part] == nil then visibilityCache[part] = part.LocalTransparencyModifier end
                            part.LocalTransparencyModifier = 1
                        elseif visibilityCache[part] ~= nil then
                            part.LocalTransparencyModifier = visibilityCache[part]
                            visibilityCache[part] = nil
                        end
                    end
                end
            end
        end
    end
    local function setParticleVisibility(hidden)
        for _, item in ipairs(workspace:GetDescendants()) do
            if item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam") then
                if hidden then
                    if particleCache[item] == nil then particleCache[item] = item.Enabled end
                    item.Enabled = false
                elseif particleCache[item] ~= nil then
                    item.Enabled = particleCache[item]
                    particleCache[item] = nil
                end
            end
        end
    end
    studioButton(worldCard, "HIDE ATMOSPHERE", 16, 62, 112).Activated:Connect(function()
        if fieldAtmosphere then
            atmosphereHidden = not atmosphereHidden
            if atmosphereHidden then
                fieldAtmosphere.Parent = nil
            else
                fieldAtmosphere.Parent = Lighting
            end
        end
    end)
    studioButton(worldCard, "RESTORE LIGHTING", 137, 62, 112).Activated:Connect(function()
        Lighting.Brightness = originalBrightness
        Lighting.Ambient = originalAmbient
        Lighting.OutdoorAmbient = originalOutdoorAmbient
        if fieldAtmosphere and not fieldAtmosphere.Parent then fieldAtmosphere.Parent = Lighting end
        atmosphereHidden = false
        colorGrade.Enabled = false
        fieldBloom.Enabled = false
        fieldRays.Enabled = false
    end)
    studioButton(worldCard, "HIDE ACCESSORIES", 258, 62, 112).Activated:Connect(function()
        setAccessoryVisibility(true)
    end)
    studioButton(worldCard, "RESTORE VISUALS", 379, 62, 115).Activated:Connect(function()
        setAccessoryVisibility(false)
        setParticleVisibility(false)
    end)

    -- Two additional particle controls complete the 20-feature set alongside the HUD,
    -- zoom, audio, visual and world actions above.
    local particleCard = makeCard("GhostParticleCard", "EFFECT VISIBILITY  •  2 FEATURES", 4410, 132)
    studioButton(particleCard, "HIDE PARTICLES", 16, 62, 230).Activated:Connect(function()
        setParticleVisibility(true)
    end)
    studioButton(particleCard, "RESTORE PARTICLES", 258, 62, 236).Activated:Connect(function()
        setParticleVisibility(false)
    end)


    -- GHOST GAMEPLAY TOOLKIT // session, practice, character and inventory utilities.
    local timerCard = makeCard("GhostPracticeTimer", "PRACTICE TIMER  •  4 CONTROLS", 4560, 150)
    local timerLabel = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 22), Font = Enum.Font.Code,
        Text = "00:00.0   •   READY", TextColor3 = Color3.fromRGB(235, 241, 249),
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
    }, timerCard)
    local timerRunning, timerStarted, timerElapsed, timerLaps = false, 0, 0, 0
    local lapTimes, lastLapAt, bestLap = {}, 0, nil
    local lapSummary = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 60),
        Size = UDim2.new(1, -32, 0, 14), Font = Enum.Font.Code,
        Text = "LAPS: NONE   •   BEST: --", TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, timerCard)
    local function refreshLapSummary()
        local recent = {}
        for i = math.max(1, #lapTimes - 2), #lapTimes do
            if lapTimes[i] then table.insert(recent, "L" .. i .. " " .. formatTimer(lapTimes[i])) end
        end
        lapSummary.Text = (#lapTimes == 0 and "LAPS: NONE" or table.concat(recent, "   •   "))
            .. "   •   BEST: " .. (bestLap and formatTimer(bestLap) or "--")
    end
    local function timerValue()
        return timerElapsed + (timerRunning and (os.clock() - timerStarted) or 0)
    end
    local function formatTimer(value)
        local minutes = math.floor(value / 60)
        local seconds = value % 60
        return string.format("%02d:%04.1f", minutes, seconds)
    end
    local timerStart = studioButton(timerCard, "START", 16, 76, 112)
    local timerPause = studioButton(timerCard, "PAUSE", 137, 76, 112)
    local timerReset = studioButton(timerCard, "RESET", 258, 76, 112)
    local timerLap = studioButton(timerCard, "LAP", 379, 76, 115)
    timerStart.Activated:Connect(function()
        if not timerRunning then timerStarted = os.clock(); timerRunning = true end
    end)
    timerPause.Activated:Connect(function()
        if timerRunning then timerElapsed = timerValue(); timerRunning = false end
    end)
    timerReset.Activated:Connect(function()
        timerRunning, timerStarted, timerElapsed, timerLaps = false, 0, 0, 0
        table.clear(lapTimes)
        lastLapAt, bestLap = 0, nil
        timerLabel.Text = "00:00.0   •   RESET"
        refreshLapSummary()
    end)
    timerLap.Activated:Connect(function()
        if not timerRunning and timerElapsed == 0 then
            timerLabel.Text = "START THE TIMER FIRST"
            return
        end
        local now = timerValue()
        local split = now - lastLapAt
        lastLapAt = now
        timerLaps += 1
        table.insert(lapTimes, split)
        bestLap = bestLap and math.min(bestLap, split) or split
        timerLabel.Text = formatTimer(now) .. "   •   LAP " .. timerLaps
        refreshLapSummary()
    end)
    local timerConnection = RunService.RenderStepped:Connect(function()
        if timerRunning then timerLabel.Text = formatTimer(timerValue()) .. "   •   RUNNING" end
    end)

    local statsCard = makeCard("GhostPracticeStats", "PERSONAL PRACTICE STATS  •  4 FEATURES", 4720, 150)
    local statsLabel = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 28), Font = Enum.Font.Code,
        Text = "JUMPS 0   •   DISTANCE 0   •   PEAK Y --",
        TextColor3 = Color3.fromRGB(213, 222, 235), TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, statsCard)
    local jumpCount, distanceTravelled, peakY, bestSpeed = 0, 0, nil, 0
    local previousPosition, statsCharacterConnection = nil, nil
    local statsSampleAccumulator = 0
    local function bindPracticeCharacter(character)
        if statsCharacterConnection then statsCharacterConnection:Disconnect() end
        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
        if humanoid then
            statsCharacterConnection = humanoid.StateChanged:Connect(function(_, newState)
                if newState == Enum.HumanoidStateType.Jumping then jumpCount += 1 end
            end)
        end
        local root = character:FindFirstChild("HumanoidRootPart")
        previousPosition = root and root.Position or nil
    end
    if player.Character then bindPracticeCharacter(player.Character) end
    local characterAddedConnection = player.CharacterAdded:Connect(bindPracticeCharacter)
    local statsConnection = RunService.Heartbeat:Connect(function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            if previousPosition then
                local delta = root.Position - previousPosition
                local horizontalDelta = Vector3.new(delta.X, 0, delta.Z).Magnitude
                -- Ignore large position discontinuities (respawns/teleports) in the practice odometer.
                if horizontalDelta <= 2.5 then distanceTravelled += horizontalDelta end
            end
            local horizontalSpeed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
            bestSpeed = math.max(bestSpeed, horizontalSpeed)
            previousPosition = root.Position
            peakY = peakY and math.max(peakY, root.Position.Y) or root.Position.Y
        end
        statsLabel.Text = string.format("JUMPS %d   •   DIST %.1f   •   PEAK %s   •   TOP SPEED %.1f",
            jumpCount, distanceTravelled, peakY and string.format("%.1f", peakY) or "--", bestSpeed)
    end)
    studioButton(statsCard, "RESET JUMP COUNT", 16, 88, 145).Activated:Connect(function() jumpCount = 0 end)
    studioButton(statsCard, "RESET DISTANCE", 174, 88, 145).Activated:Connect(function()
        distanceTravelled, previousPosition = 0, nil
    end)
    studioButton(statsCard, "RESET PEAK", 332, 88, 162).Activated:Connect(function()
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        peakY = root and root.Position.Y or nil
    end)
    local resetAllStats = studioButton(statsCard, "RESET ALL STATS", 16, 118, 478)
    resetAllStats.Activated:Connect(function()
        jumpCount, distanceTravelled, bestSpeed = 0, 0, 0
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        peakY, previousPosition = root and root.Position.Y or nil, root and root.Position or nil
    end)

    local characterCard = makeCard("GhostCharacterToolkit", "CHARACTER TOOLKIT  •  4 ACTIONS", 4880, 150)
    local characterStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 26), Font = Enum.Font.Gotham,
        Text = "STATUS: READY", TextColor3 = Color3.fromRGB(213, 222, 235),
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, characterCard)
    local function getOwnCharacter()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return character, humanoid, root
    end
    studioButton(characterCard, "TOGGLE SIT", 16, 82, 112).Activated:Connect(function()
        local _, humanoid = getOwnCharacter()
        if humanoid then humanoid.Sit = not humanoid.Sit; characterStatus.Text = humanoid.Sit and "STATUS: SITTING" or "STATUS: STANDING" end
    end)
    studioButton(characterCard, "CLEAR VELOCITY", 137, 82, 112).Activated:Connect(function()
        local _, _, root = getOwnCharacter()
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            characterStatus.Text = "STATUS: MOMENTUM CLEARED"
        end
    end)
    studioButton(characterCard, "REFRESH STATE", 258, 82, 112).Activated:Connect(function()
        local _, humanoid = getOwnCharacter()
        if humanoid then
            characterStatus.Text = "STATE: " .. tostring(humanoid:GetState()):gsub("Enum.HumanoidStateType%.", "")
        else
            characterStatus.Text = "STATUS: CHARACTER NOT READY"
        end
    end)
    studioButton(characterCard, "HEALTH CHECK", 379, 82, 115).Activated:Connect(function()
        local _, humanoid = getOwnCharacter()
        if humanoid then
            characterStatus.Text = string.format("HEALTH: %.0f / %.0f", humanoid.Health, humanoid.MaxHealth)
        else
            characterStatus.Text = "STATUS: CHARACTER NOT READY"
        end
    end)

    local inventoryCard = makeCard("GhostInventoryTools", "TOOLBELT MANAGER  •  4 FEATURES", 5040, 150)
    local inventoryStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 38),
        Size = UDim2.new(1, -32, 0, 26), Font = Enum.Font.Gotham,
        Text = "TOOLS: 0   •   EQUIPPED: NONE", TextColor3 = Color3.fromRGB(213, 222, 235),
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    }, inventoryCard)
    local function getTools()
        local character = player.Character
        local backpack = player:FindFirstChildOfClass("Backpack")
        local result = {}
        if backpack then
            for _, item in ipairs(backpack:GetChildren()) do
                if item:IsA("Tool") then table.insert(result, item) end
            end
        end
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Tool") then table.insert(result, item) end
            end
        end
        table.sort(result, function(a, b) return a.Name:lower() < b.Name:lower() end)
        return result
    end
    local function refreshInventory()
        local tools = getTools()
        local character = player.Character
        local equipped = "NONE"
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Tool") then equipped = item.Name; break end
            end
        end
        inventoryStatus.Text = "TOOLS: " .. #tools .. "   •   EQUIPPED: " .. equipped
        return tools
    end
    studioButton(inventoryCard, "REFRESH LIST", 16, 82, 112).Activated:Connect(refreshInventory)
    studioButton(inventoryCard, "EQUIP NEXT", 137, 82, 112).Activated:Connect(function()
        local tools = getTools()
        if #tools == 0 then inventoryStatus.Text = "NO TOOLS AVAILABLE"; return end
        local character = player.Character
        local currentIndex = 0
        for i, item in ipairs(tools) do if item.Parent == character then currentIndex = i end end
        local nextTool = tools[currentIndex % #tools + 1]
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:EquipTool(nextTool) end
        refreshInventory()
    end)
    studioButton(inventoryCard, "UNEQUIP ALL", 258, 82, 112).Activated:Connect(function()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:UnequipTools() end
        refreshInventory()
    end)
    studioButton(inventoryCard, "EQUIP FIRST", 379, 82, 115).Activated:Connect(function()
        local tools = getTools()
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid and tools[1] then humanoid:EquipTool(tools[1]) end
        refreshInventory()
    end)
    local inventoryConnections = {}
    local function watchInventory(container)
        if not container then return end
        table.insert(inventoryConnections, container.ChildAdded:Connect(function(item)
            if item:IsA("Tool") then task.defer(refreshInventory) end
        end))
        table.insert(inventoryConnections, container.ChildRemoved:Connect(function(item)
            if item:IsA("Tool") then task.defer(refreshInventory) end
        end))
    end
    local currentBackpack = player:FindFirstChildOfClass("Backpack")
    watchInventory(currentBackpack)
    watchInventory(player.Character)
    local backpackAddedConnection = player.ChildAdded:Connect(function(item)
        if item:IsA("Backpack") then
            currentBackpack = item
            watchInventory(item)
            refreshInventory()
        end
    end)
    local inventoryCharacterConnection = player.CharacterAdded:Connect(function(character)
        watchInventory(character)
        task.defer(refreshInventory)
    end)
    refreshInventory()

    local notesCard = makeCard("GhostSessionNotes", "SESSION NOTES  •  4 FEATURES", 5200, 184)
    local notesBox = make("TextBox", {
        Position = UDim2.fromOffset(16, 42), Size = UDim2.new(1, -32, 0, 62),
        BackgroundColor3 = Color3.fromRGB(18, 22, 29), BorderSizePixel = 0,
        ClearTextOnFocus = false, MultiLine = true, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(230, 236, 245),
        PlaceholderText = "Write a local session note...", Text = "",
    }, notesCard)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, notesBox)
    local notesStatus = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 151),
        Size = UDim2.new(1, -32, 0, 13), Font = Enum.Font.Gotham,
        Text = "NOTES STAY IN THIS SESSION", TextColor3 = Color3.fromRGB(153, 164, 179),
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    }, notesCard)
    local savedSessionNote = ""
    notesBox.MaxVisibleGraphemes = -1
    notesBox:GetPropertyChangedSignal("Text"):Connect(function()
        if #notesBox.Text > 3000 then notesBox.Text = string.sub(notesBox.Text, 1, 3000) end
        notesStatus.Text = "DRAFT  •  " .. #notesBox.Text .. " / 3000 CHARACTERS"
    end)
    notesBox.FocusLost:Connect(function()
        savedSessionNote = notesBox.Text
        notesStatus.Text = "AUTO-SAVED LOCALLY  •  " .. #savedSessionNote .. " CHARACTERS"
    end)
    studioButton(notesCard, "SAVE NOTE", 16, 112, 112).Activated:Connect(function()
        savedSessionNote = notesBox.Text
        notesStatus.Text = "NOTE SAVED LOCALLY  •  " .. #savedSessionNote .. " CHARACTERS"
    end)
    studioButton(notesCard, "LOAD SAVED", 137, 112, 112).Activated:Connect(function()
        notesBox.Text = savedSessionNote
        notesStatus.Text = "SAVED NOTE LOADED"
    end)
    studioButton(notesCard, "ADD TIME", 258, 112, 112).Activated:Connect(function()
        notesBox.Text ..= (notesBox.Text == "" and "" or "\n") .. os.date("[%H:%M:%S] ")
    end)
    studioButton(notesCard, "CLEAR NOTE", 379, 112, 115).Activated:Connect(function()
        notesBox.Text, savedSessionNote = "", ""
        notesStatus.Text = "SESSION NOTES CLEARED"
    end)

    gui.Destroying:Connect(function()
        if coordsConnection then coordsConnection:Disconnect() end
        if fieldHudConnection then fieldHudConnection:Disconnect() end
        if timerConnection then timerConnection:Disconnect() end
        if statsConnection then statsConnection:Disconnect() end
        if statsCharacterConnection then statsCharacterConnection:Disconnect() end
        if characterAddedConnection then characterAddedConnection:Disconnect() end
        if backpackAddedConnection then backpackAddedConnection:Disconnect() end
        if inventoryCharacterConnection then inventoryCharacterConnection:Disconnect() end
        for _, connection in ipairs(inventoryConnections) do
            if connection then connection:Disconnect() end
        end
        if colorGrade then colorGrade:Destroy() end
        if fieldBloom then fieldBloom:Destroy() end
        if fieldRays then fieldRays:Destroy() end
        SoundService.Volume = originalMasterVolume
        Lighting.Brightness = originalBrightness
        Lighting.Ambient = originalAmbient
        Lighting.OutdoorAmbient = originalOutdoorAmbient
        if fieldAtmosphere and not fieldAtmosphere.Parent then fieldAtmosphere.Parent = Lighting end
        for part, value in pairs(visibilityCache) do
            if part and part.Parent then part.LocalTransparencyModifier = value end
        end
        for item, value in pairs(particleCache) do
            if item and item.Parent then item.Enabled = value end
        end
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 128
        if shaderFolder and shaderFolder.Parent then shaderFolder:Destroy() end
        for property, value in pairs(extraFogOriginal) do
            pcall(function() Lighting[property] = value end)
        end
    end)

    scrollBody.CanvasSize = UDim2.fromOffset(1100, 5400)
end

-- GHOST GLOBAL UI POLISH // consistent styling, responsive feedback, and safe tween handling.
do
    local TweenService = game:GetService("TweenService")
    local idleStroke = Color3.fromRGB(82, 91, 104)
    local hoverStroke = Color3.fromRGB(205, 216, 230)
    local pressStroke = Color3.fromRGB(235, 241, 250)
    local idleText = Color3.fromRGB(238, 241, 246)
    local activeTweens = setmetatable({}, {__mode = "k"})

    local function playTween(object, info, properties)
        local previous = activeTweens[object]
        if previous then
            previous:Cancel()
        end
        local tween = TweenService:Create(object, info, properties)
        activeTweens[object] = tween
        tween:Play()
        return tween
    end

    local function polishButton(button)
        if not button:IsA("TextButton") and not button:IsA("ImageButton") then return end
        if button:GetAttribute("GhostPolished") then return end
        button:SetAttribute("GhostPolished", true)
        button.AutoButtonColor = false

        if button:IsA("TextButton") then
            button.TextColor3 = idleText
            button.TextWrapped = true
            button.TextTruncate = Enum.TextTruncate.AtEnd
        end

        if not button:FindFirstChildOfClass("UICorner") then
            make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
        end

        local stroke = button:FindFirstChild("GhostHoverStroke")
        if not stroke then
            stroke = make("UIStroke", {
                Name = "GhostHoverStroke",
                Color = idleStroke,
                Thickness = 1,
                Transparency = 0.48,
            }, button)
        end

        local pressScale = button:FindFirstChild("GhostPressScale")
        if not pressScale then
            pressScale = make("UIScale", {Name = "GhostPressScale", Scale = 1}, button)
        end

        local baseColor = button.BackgroundColor3
        local hovering = false
        local pressed = false

        local function setHover(enabled)
            hovering = enabled
            if pressed then return end
            playTween(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = enabled and baseColor:Lerp(Color3.fromRGB(185, 195, 208), 0.13) or baseColor
            })
            playTween(stroke, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Color = enabled and hoverStroke or idleStroke,
                Transparency = enabled and 0.08 or 0.48,
                Thickness = enabled and 1.35 or 1,
            })
        end

        local function setPressed(enabled)
            pressed = enabled
            playTween(pressScale, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Scale = enabled and 0.965 or 1
            })
            if enabled then
                playTween(stroke, TweenInfo.new(0.09), {
                    Color = pressStroke,
                    Transparency = 0,
                    Thickness = 1.6,
                })
            else
                setHover(hovering)
            end
        end

        button.MouseEnter:Connect(function() setHover(true) end)
        button.MouseLeave:Connect(function()
            setPressed(false)
            setHover(false)
        end)
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                setPressed(true)
            end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                setPressed(false)
            end
        end)
    end

    local function polishCard(item)
        if not item:IsA("Frame") or not string.find(item.Name, "Card") then return end
        if item:GetAttribute("GhostCardPolished") then return end
        item:SetAttribute("GhostCardPolished", true)
        if not item:FindFirstChildOfClass("UICorner") then
            make("UICorner", {CornerRadius = UDim.new(0, 9)}, item)
        end
        if not item:FindFirstChild("GhostCardStroke") then
            make("UIStroke", {
                Name = "GhostCardStroke",
                Color = Color3.fromRGB(91, 101, 116),
                Thickness = 1,
                Transparency = 0.72,
            }, item)
        end
    end

    for _, item in ipairs(gui:GetDescendants()) do
        polishButton(item)
        polishCard(item)
    end

    gui.DescendantAdded:Connect(function(item)
        task.defer(function()
            if not item.Parent and item ~= gui then return end
            polishButton(item)
            polishCard(item)
        end)
    end)
end
end, function(err)
    local message = tostring(err)
    local ok, trace = pcall(function()
        return debug.traceback(message, 2)
    end)
    return ok and trace or message
end)

if not __ghostStartupOk then
    warn("[GHOST STARTUP ERROR]\n" .. tostring(__ghostStartupError))
    pcall(function()
        local PlayersService = game:GetService("Players")
        local localPlayer = PlayersService.LocalPlayer
        local guiParent = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
        if not guiParent then return end

        local errorGui = Instance.new("ScreenGui")
        errorGui.Name = "GhostStartupError"
        errorGui.ResetOnSpawn = false
        errorGui.DisplayOrder = 10000
        errorGui.Parent = guiParent

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0.8, 0, 0, 300)
        frame.Position = UDim2.new(0.1, 0, 0.5, -150)
        frame.BackgroundColor3 = Color3.fromRGB(18, 10, 13)
        frame.BorderSizePixel = 0
        frame.Parent = errorGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -24, 0, 36)
        title.Position = UDim2.fromOffset(12, 8)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.Text = "GHOST STARTUP FAILED — COPY THIS ERROR"
        title.TextColor3 = Color3.fromRGB(255, 120, 130)
        title.TextSize = 14
        title.TextWrapped = true
        title.Parent = frame

        local details = Instance.new("TextBox")
        details.Size = UDim2.new(1, -24, 1, -58)
        details.Position = UDim2.fromOffset(12, 48)
        details.BackgroundColor3 = Color3.fromRGB(30, 24, 28)
        details.BorderSizePixel = 0
        details.ClearTextOnFocus = false
        details.MultiLine = true
        details.TextEditable = false
        details.TextWrapped = true
        details.TextXAlignment = Enum.TextXAlignment.Left
        details.TextYAlignment = Enum.TextYAlignment.Top
        details.Font = Enum.Font.Code
        details.TextSize = 12
        details.TextColor3 = Color3.fromRGB(245, 235, 238)
        details.Text = tostring(__ghostStartupError)
        details.Parent = frame
    end)
end
