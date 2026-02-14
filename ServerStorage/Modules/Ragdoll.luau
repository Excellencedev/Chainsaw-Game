local ragdoll = {}

local timer = {}

local attachmentCFrames = {
    ["Neck"] = {CFrame.new(0, 1, 0, 0, -1, 0, 1, 0, -0, 0, 0, 1), CFrame.new(0, -0.5, 0, 0, -1, 0, 1, 0, -0, 0, 0, 1)},
    ["Left Shoulder"] = {CFrame.new(-1.3, 0.75, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1), CFrame.new(0.2, 0.75, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1)},
    ["Right Shoulder"] = {CFrame.new(1.3, 0.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1), CFrame.new(-0.2, 0.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)},
    ["Left Hip"] = {CFrame.new(-0.5, -1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1), CFrame.new(0, 1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1)},
    ["Right Hip"] = {CFrame.new(0.5, -1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1), CFrame.new(0, 1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1)}
}

local ragdollInstanceNames = {
    ["RagdollAttachment"] = true,
    ["RagdollConstraint"] = true,
    ["ColliderPart"] = true,
}

local function createColliderPart(part: BasePart)
    if not part then return end
    local rp = Instance.new("Part")
    rp.Name = "ColliderPart"
    rp.Size = part.Size/1.7
    rp.Massless = true	
    rp.CFrame = part.CFrame
    rp.Transparency = 1
    rp.CollisionGroup = "Ragdoll"

    local wc = Instance.new("WeldConstraint")
    wc.Part0 = rp
    wc.Part1 = part

    wc.Parent = rp
    rp.Parent = part
end

function replaceJoints(char)
    for _, motor: Motor6D in pairs(char:GetDescendants()) do
        if motor:IsA("Motor6D") then
            if not attachmentCFrames[motor.Name] then return end
            if char:GetAttribute('Denji') == true then
                if motor.Name == "Left Hip" or motor.Name == 'Right Hip' then
                    continue
                end
            end
            motor.Enabled = false;
            local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
            a0.CFrame = attachmentCFrames[motor.Name][1]
            a1.CFrame = attachmentCFrames[motor.Name][2]

            a0.Name = "RagdollAttachment"
            a1.Name = "RagdollAttachment"

            createColliderPart(motor.Part1)

            local b = Instance.new("BallSocketConstraint")
            b.Attachment0 = a0
            b.Attachment1 = a1
            b.Name = "RagdollConstraint"

            b.Radius = 0.15
            b.LimitsEnabled = true
            b.TwistLimitsEnabled = false
            b.MaxFrictionTorque = 0
            b.Restitution = 0
            b.UpperAngle = 90
            b.TwistLowerAngle = -45
            b.TwistUpperAngle = 45

            if motor.Name == "Neck" then
                b.TwistLimitsEnabled = true
                b.UpperAngle = 45
                b.TwistLowerAngle = -70
                b.TwistUpperAngle = 70
            end

            a0.Parent = motor.Part0
            a1.Parent = motor.Part1
            b.Parent = motor.Parent
        end
    end
    char.Humanoid.AutoRotate = false --> Disabling AutoRotate prevents the Character rotating in first person or Shift-Lock
end

function resetJoints(char, ignore)
    if char.Humanoid.Health <= 0 and not ignore then return end
    for _, instance in pairs(char:GetDescendants()) do
        if ragdollInstanceNames[instance.Name] then
            instance:Destroy()
        end

        if instance:IsA("Motor6D") then
            instance.Enabled = true;
        end
    end

    char.Humanoid.AutoRotate = true
end

function ragdoll.Setup(_,char)
    warn(char)
    if not char:GetAttribute('Ragdoll') then
        char:SetAttribute('Ragdoll',0)
    end
    char:GetAttributeChangedSignal('Ragdoll'):Connect(function()
        if char:GetAttribute('Ragdoll') > 0 then
            warn('Okay')
            ragdoll.Ragdoll(char,true,char:GetAttribute('Ragdoll'),true)
        elseif char:GetAttribute('Ragdoll') <= 0 then
            ragdoll.Ragdoll(char,false)
        end
    end)
end

function ragdoll.Ragdoll(char, bool, t, ignore)
    if bool and char:GetAttribute("Ragdoll") > 0 then 

        if char.Humanoid.Health > 0 then
            char.Humanoid.RequiresNeck = false
        end


        char.Humanoid.AutoRotate = false
        char.Humanoid.PlatformStand = true
        char.Humanoid:ChangeState(Enum.HumanoidStateType.Ragdoll)
        char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)

        replaceJoints(char)

        spawn(function()
            while char:GetAttribute("Ragdoll") > 0 do
                for _, track in pairs(char.Humanoid.Animator:GetPlayingAnimationTracks()) do
                    track:Stop()
                end
                for _, track in pairs(char.Humanoid:GetPlayingAnimationTracks()) do
                    track:Stop()
                end
                wait()
            end
        end)

        if t then
            task.spawn(function()
                timer[char] = t
                while wait(0.1) do
                    if timer[char] > 0 then
                        timer[char] -= 0.1
                        char:SetAttribute('Ragdoll',timer[char])
                    else
                        timer[char] = 0
                        ragdoll.Ragdoll(char, false)
                        char:SetAttribute('Ragdoll',0)
                        break
                    end

                end

            end)
        else
            char.Humanoid.PlatformStand = false
        end
    elseif not bool and char:GetAttribute("Ragdoll") <= 0  then



        char.Humanoid.RequiresNeck = true
        char:SetAttribute("Ragdoll", 0)
        char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)

        char.Humanoid.PlatformStand = false
        char.Humanoid.AutoRotate = true

        resetJoints(char, ignore)

        char.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        if not game.Players:GetPlayerFromCharacter(char) then
            char.HumanoidRootPart:SetNetworkOwner(nil)
        end
    end
end

return ragdoll
