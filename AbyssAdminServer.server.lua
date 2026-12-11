-- ABYSS ADMIN SERVER
-- Place this Script in ServerScriptService.
-- By default, only the experience's individual creator can use these tools.
-- For group-owned experiences, add your own UserIds to ADMIN_USER_IDS below.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ADMIN_USER_IDS = {
    -- [123456789] = true,
}

local function isAdmin(player)
    if ADMIN_USER_IDS[player.UserId] then return true end
    if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
        return true
    end
    if game.CreatorType == Enum.CreatorType.Group then
        local ok, rank = pcall(function()
            return player:GetRankInGroup(game.CreatorId)
        end)
        if ok and rank >= 255 then return true end
    end
    return false
end

local remote = ReplicatedStorage:FindFirstChild("AbyssAdminRequest")
if remote then remote:Destroy() end
remote = Instance.new("RemoteFunction")
remote.Name = "AbyssAdminRequest"
remote.Parent = ReplicatedStorage

local carriedByAdmin = {}
local carryWelds = {}

local function getCharacterParts(target)
    local character = target.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then return nil end
    return character, humanoid, root
end

local function releaseTarget(admin)
    local target = carriedByAdmin[admin]
    if not target then return false end
    local weld = carryWelds[admin]
    if weld then weld:Destroy() end
    carryWelds[admin] = nil
    carriedByAdmin[admin] = nil
    local _, humanoid, root = getCharacterParts(target)
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    if root then pcall(function() root:SetNetworkOwner(target) end) end
    return true
end

remote.OnServerInvoke = function(admin, action, target, value)
    if not isAdmin(admin) then
        return false, "Admin permission required."
    end
    if typeof(action) ~= "string" then return false, "Invalid action." end
    if action == "release" then
        return releaseTarget(admin), "Player released."
    end
    if typeof(target) ~= "Instance" or not target:IsA("Player") or target == admin
        or target.Parent ~= Players then
        return false, "Choose a valid player."
    end
    local character, humanoid, root = getCharacterParts(target)
    if not character then return false, "Target character is unavailable." end

    if action == "setSpeed" then
        local n = tonumber(value)
        if not n then return false, "Enter a valid speed." end
        humanoid.WalkSpeed = math.clamp(n, 0, 100)
        return true, "Set " .. target.Name .. "'s speed to " .. humanoid.WalkSpeed .. "."
    elseif action == "setJump" then
        local n = tonumber(value)
        if not n then return false, "Enter a valid jump power." end
        humanoid.UseJumpPower = true
        humanoid.JumpPower = math.clamp(n, 0, 150)
        return true, "Set " .. target.Name .. "'s jump power to " .. humanoid.JumpPower .. "."
    elseif action == "bring" then
        local _, _, adminRoot = getCharacterParts(admin)
        if not adminRoot then return false, "Your character is unavailable." end
        character:PivotTo(adminRoot.CFrame * CFrame.new(3, 0, 0))
        return true, "Brought " .. target.Name .. " to you."
    elseif action == "grab" then
        if carriedByAdmin[admin] then releaseTarget(admin) end
        for owner, held in pairs(carriedByAdmin) do
            if held == target then return false, "That player is already being carried." end
        end
        local _, _, adminRoot = getCharacterParts(admin)
        if not adminRoot then return false, "Your character is unavailable." end
        root.CFrame = adminRoot.CFrame * CFrame.new(0, 0, -3)
        humanoid.PlatformStand = true
        humanoid.AutoRotate = false
        local weld = Instance.new("WeldConstraint")
        weld.Name = "AbyssAdminCarry"
        weld.Part0 = adminRoot
        weld.Part1 = root
        weld.Parent = adminRoot
        carriedByAdmin[admin] = target
        carryWelds[admin] = weld
        pcall(function() root:SetNetworkOwner(nil) end)
        return true, "Carrying " .. target.Name .. ". Use RELEASE to let go."
    end
    return false, "Unknown admin action."
end

Players.PlayerRemoving:Connect(function(leaving)
    releaseTarget(leaving)
    for admin, target in pairs(carriedByAdmin) do
        if target == leaving then releaseTarget(admin) end
    end
end)
