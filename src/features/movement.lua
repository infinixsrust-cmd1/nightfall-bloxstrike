-- nightfall :: movement
local NF = getgenv().NF
local S, T, F, U, kit = NF.S, NF.T, NF.F, NF.util, NF.kit

local cfg = {
    walk       = false,
    speed      = 32,
    jump       = false,
    jump_power = 60,
    infjump    = false,
    fly        = false,
    fly_speed  = 80,
    noclip     = false,
}

local feature = { cfg = cfg, name = "movement" }
local body, gyro, conn

local function stop_fly()
    if conn then conn:Disconnect(); conn = nil end
    if body then body:Destroy(); body = nil end
    if gyro then gyro:Destroy(); gyro = nil end
end

local function start_fly()
    stop_fly()
    local character = S.lp.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    body = Instance.new("BodyVelocity")
    body.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    body.Velocity = Vector3.zero
    body.Parent = root

    gyro = Instance.new("BodyGyro")
    gyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    gyro.P = 1500
    gyro.D = 60
    gyro.Parent = root

    conn = S.RunService.RenderStepped:Connect(function()
        if not body or not body.Parent then return end
        local look = S.camera.CFrame.LookVector
        local right = S.camera.CFrame.RightVector
        local move = Vector3.zero

        if S.UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + look end
        if S.UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - look end
        if S.UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
        if S.UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end
        if S.UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.yAxis end
        if S.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.yAxis end

        if move.Magnitude > 0 then move = move.Unit end
        local guard = NF.features.guard
        local ceiling = guard and guard.max_speed() or math.huge
        body.Velocity = move * math.min(cfg.fly_speed, ceiling)
        gyro.CFrame = S.camera.CFrame
    end)
end

function feature.update()
    local character = S.lp.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local guard = NF.features.guard
    local ceiling = guard and guard.max_speed() or math.huge

    if cfg.walk then
        local target_speed = math.min(cfg.speed, ceiling)
        if humanoid.WalkSpeed ~= target_speed then
            humanoid.WalkSpeed = target_speed
        end
    end

    if cfg.jump then
        humanoid.UseJumpPower = true
        if humanoid.JumpPower ~= cfg.jump_power then
            humanoid.JumpPower = cfg.jump_power
        end
    end

    if cfg.noclip then
        for _, item in ipairs(character:GetDescendants()) do
            if item:IsA("BasePart") and item.CanCollide then
                item.CanCollide = false
            end
        end
    end
end

function feature.stop()
    stop_fly()
end

-- page --------------------------------------------------------
NF.ui.tab("mov", NF.G.move, "movement", "movement", "locomotion overrides", function(page)
    kit.toggle(page, "walk speed", cfg.walk, function(v) cfg.walk = v end)
    kit.slider(page, "speed value", 16, 200, cfg.speed, 0, "", function(v) cfg.speed = v end)

    kit.spacer(page, 2)
    kit.section(page, "jump")
    kit.toggle(page, "jump power", cfg.jump, function(v) cfg.jump = v end)
    kit.slider(page, "power value", 50, 300, cfg.jump_power, 0, "", function(v) cfg.jump_power = v end)
    kit.toggle(page, "infinite jump", cfg.infjump, function(v) cfg.infjump = v end)

    kit.spacer(page, 2)
    kit.section(page, "flight")
    kit.toggle(page, "fly", cfg.fly, function(v)
        cfg.fly = v
        if v then
            start_fly()
            NF.ui.notify("flight engaged", T.sodium)
        else
            stop_fly()
            NF.ui.notify("flight released", T.ink_dim)
        end
    end)
    kit.slider(page, "fly speed", 20, 300, cfg.fly_speed, 0, "", function(v) cfg.fly_speed = v end)

    kit.spacer(page, 2)
    kit.section(page, "collision")
    kit.toggle(page, "noclip", cfg.noclip, function(v) cfg.noclip = v end)
end)

NF.cfg.movement = cfg
NF.features.movement = feature
