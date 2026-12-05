-- nightfall :: ghost — anti-detection layer
-- every feature that touches the server has to look like a hand, not a script.
-- this module owns the timing, the jitter and the panic switch.
local NF = getgenv().NF
local S, T, F, U, kit = NF.S, NF.T, NF.F, NF.util, NF.kit

local cfg = {
    humanize   = true,   -- reaction delay, eased aim, micro drift
    react_min  = 90,     -- ms before the lock engages on a new target
    react_max  = 230,
    drift      = 3,      -- degrees of hand tremor at full engagement
    panic      = true,   -- drop everything when someone spectates you
    safe_move  = true,   -- clamp speed to a value the server will not flag
    safe_speed = 34,     -- studs/s ceiling in safe_move mode
}

local feature = { cfg = cfg, name = "guard" }

local clock = os.clock
local current_target = nil
local engage_at = 0
local drift_seed = math.random() * 100

function feature.watched()
    local subject = S.camera and S.camera.CameraSubject
    if not subject then return false end
    local humanoid = subject:IsA("Humanoid") and subject or nil
    if not humanoid then return false end
    local character = humanoid.Parent
    local player = character and S.Players:GetPlayerFromCharacter(character)
    return player ~= nil and player ~= S.lp
end

function feature.armed()
    if not cfg.humanize or not current_target then return 0 end
    local now = clock() * 1000
    if now < engage_at then return 0 end
    return 1
end

-- called by the aim module whenever it resolves a target
function feature.track(target)
    if not cfg.humanize then return end
    local player = target and target.player or nil
    if player ~= current_target then
        current_target = player
        engage_at = clock() * 1000 + math.random(cfg.react_min, cfg.react_max)
    end
end

-- eased tremor in radians, applied to the goal direction
function feature.offset(dt)
    if not cfg.humanize or cfg.drift <= 0 then return 0, 0 end
    local t = clock()
    local amp = math.rad(cfg.drift) * 0.5
    local yaw = math.sin(t * 3.1 + drift_seed) * amp
    local pitch = math.cos(t * 2.3 + drift_seed) * amp
    return yaw, pitch
end

function feature.max_speed()
    if not cfg.safe_move then return math.huge end
    return cfg.safe_speed
end

function feature.panic()
    if not cfg.panic then return end
    if not feature.watched() then return end

    for _, name in ipairs({ "aim", "esp", "combat" }) do
        local module = NF.features[name]
        if module and module.cfg then
            if module.cfg.aim_enabled ~= nil then module.cfg.aim_enabled = false end
            if module.cfg.silent_enabled ~= nil then module.cfg.silent_enabled = false end
            if module.cfg.trigger_enabled ~= nil then module.cfg.trigger_enabled = false end
            if module.cfg.enabled ~= nil then module.cfg.enabled = false end
            if module.cfg.norecoil ~= nil then module.cfg.norecoil = false end
            if module.cfg.hitbox ~= nil then module.cfg.hitbox = false end
        end
        if module and module.clear_all then pcall(module.clear_all) end
    end

    local movement = NF.features.movement
    if movement and movement.cfg then
        movement.cfg.fly = false
        movement.cfg.noclip = false
        movement.cfg.walk = false
        movement.cfg.infjump = false
        if movement.stop then pcall(movement.stop) end
    end
end

-- page --------------------------------------------------------
NF.ui.tab("ghost", NF.G.guard, "ghost", "ghost", "anti-detection · timing · panic", function(page)
    kit.note(page, "server sees inputs, not code")
    kit.spacer(page, 4)

    kit.section(page, "aim humanizer")
    kit.toggle(page, "humanize", cfg.humanize, function(v) cfg.humanize = v end)
    kit.slider(page, "reaction min", 0, 500, cfg.react_min, 0, " ms", function(v)
        cfg.react_min = v
        if cfg.react_max < v then cfg.react_max = v end
    end)
    kit.slider(page, "reaction max", 0, 800, cfg.react_max, 0, " ms", function(v)
        cfg.react_max = math.max(v, cfg.react_min)
    end)
    kit.slider(page, "hand drift", 0, 10, cfg.drift, 1, " deg", function(v) cfg.drift = v end)

    kit.spacer(page, 2)
    kit.section(page, "movement")
    kit.toggle(page, "safe speed ceiling", cfg.safe_move, function(v) cfg.safe_move = v end)
    kit.slider(page, "speed ceiling", 16, 120, cfg.safe_speed, 0, " studs", function(v) cfg.safe_speed = v end)
    kit.note(page, "server compares your speed against its own snapshot")

    kit.spacer(page, 2)
    kit.section(page, "panic")
    kit.toggle(page, "drop on spectate", cfg.panic, function(v) cfg.panic = v end)
    kit.button(page, "panic now", function()
        local saved = cfg.panic
        cfg.panic = true
        for _, name in ipairs({ "aim", "esp", "combat" }) do
            local module = NF.features[name]
            if module and module.cfg then
                if module.cfg.aim_enabled ~= nil then module.cfg.aim_enabled = false end
                if module.cfg.enabled ~= nil then module.cfg.enabled = false end
                if module.cfg.trigger_enabled ~= nil then module.cfg.trigger_enabled = false end
            end
            if module and module.clear_all then pcall(module.clear_all) end
        end
        cfg.panic = saved
        NF.ui.notify("everything dropped", T.danger)
    end)
end)

NF.cfg.guard = cfg
NF.features.guard = feature
