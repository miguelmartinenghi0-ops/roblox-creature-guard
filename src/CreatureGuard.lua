-- Server ModuleScript. Planar movement for open arenas.
local Guard = {}

function Guard.step(state, gap, distance, radius, elapsed, limit)
    if state == "Chase" then
        if not distance then return "Reset" end
        if gap <= 3 then return "Caught" end
        if distance >= radius then return "Escaped" end
        if elapsed >= limit then return "Reset" end
    end
    return state
end

function Guard.start(config)
    local center = config.center
    local speed = config.speed or 11
    local radius = config.radius or 32
    local limit = config.limit or 15
    local cooldown = config.cooldown or 4
    assert(speed > 0 and radius > 10 and limit > 0 and cooldown > 0)
    local folder = Instance.new("Folder")
    folder.Name = config.name
    local function part(name, size, color, shape)
        local p = Instance.new("Part")
        p.Name, p.Size, p.Color = name, size, color
        p.Anchored, p.CanCollide = true, false
        p.Shape = shape or Enum.PartType.Block
        p.Material = Enum.Material.SmoothPlastic
        p.Parent = folder
        return p
    end
    local tint = config.color or Color3.fromRGB(66,210,166)
    local black = Color3.fromRGB(22,28,44)
    local egg = part("Egg", Vector3.new(2,2.8,2), Color3.fromRGB(255,215,95), Enum.PartType.Ball)
    egg.Position = center + Vector3.new(0,1.5,0)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText, prompt.ObjectText = "Take egg", config.name
    prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 5, false
    prompt.Parent = egg
    for i=1,36 do
        local marker = part("Exit", Vector3.new(2,0.2,0.45), tint)
        marker.Material = Enum.Material.Neon
        marker.CFrame = CFrame.new(center) * CFrame.Angles(0,i*math.pi/18,0) * CFrame.new(0,0.12,radius)
    end
    local body = part("Guardian",Vector3.new(3,2.5,3),tint)
    local limbs = {}
    for _,side in ipairs({-1,1}) do
        limbs[side] = {
            part("Eye",Vector3.new(.42,.55,.2),black),
            part("Ear",Vector3.new(.65,.85,.7),tint),
            part("Foot",Vector3.new(.8,.6,1.5),black)
        }
    end
    local home = center + Vector3.new(0,0,-9)
    local pos, phase, age, state, owner, character = home, 0, 0, "Idle"
    local function rootOf(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then return char:FindFirstChild("HumanoidRootPart") end
    end
    local function draw(direction)
        local moving = state == "Chase"
        local bob = math.sin(phase)*(moving and .21 or .09)
        local face = CFrame.lookAt(pos,pos+direction)
        body.CFrame = face*CFrame.new(0,1.85+bob,0)
        for side,items in pairs(limbs) do
            items[1].CFrame = body.CFrame*CFrame.new(side*.72,.2,-1.52)
            items[2].CFrame = body.CFrame*CFrame.new(side*1.1,1.5,0)
            local stride = moving and side*math.sin(phase) or 0
            items[3].CFrame = face*CFrame.new(side*.85,.32+math.max(0,stride)*.35,stride*.6)
        end
    end
    draw(Vector3.new(0,0,1))
    folder.Parent = workspace
    local trigger = prompt.Triggered:Connect(function(player)
        local root = rootOf(player.Character)
        if state ~= "Idle" or not root or (root.Position-egg.Position).Magnitude > 6 then return end
        owner, character, state, age = player, player.Character, "Chase", 0
        prompt.Enabled = false
    end)
    local heartbeat = game:GetService("RunService").Heartbeat:Connect(function(dt)
        age = age + dt
        phase = phase + dt*(state == "Chase" and 13 or 3)
        local direction = Vector3.new(0,0,1)
        if state == "Chase" then
            local root = owner.Parent and owner.Character == character and rootOf(character)
            local gap, distance
            if root and math.abs(root.Position.Y-center.Y) < 14 then
                local target = Vector3.new(root.Position.X,center.Y,root.Position.Z)
                local delta = target-pos
                if delta.Magnitude > .01 then
                    direction = delta.Unit
                    pos = pos + direction*math.min(speed*dt,delta.Magnitude)
                end
                egg.Position = root.Position + Vector3.new(0,3.8,0)
                distance = (target-center).Magnitude
                gap = (target-pos).Magnitude
            end
            local result = Guard.step(state, gap, distance, radius, age, limit)
            if result ~= "Chase" then
                local player = owner
                state, age, owner, character = "Cooldown", 0, nil, nil
                egg.Transparency = 1
                print(config.name,player.Name,result)
                if result == "Escaped" and config.reward then task.spawn(config.reward,player) end
            end
        elseif state == "Cooldown" and age >= cooldown then
            pos, state, age = home, "Idle", 0
            egg.Position = center + Vector3.new(0,1.5,0)
            egg.Transparency, prompt.Enabled = 0,true
        end
        draw(direction)
    end)
    return function()
        heartbeat:Disconnect()
        trigger:Disconnect()
        folder:Destroy()
    end
end
return Guard
