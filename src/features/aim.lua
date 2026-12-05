-- nightfall :: aim
-- three separate mechanisms, one target resolver:
--   aimbot   rotates the camera (works everywhere, looks legit)
--   silent   rewrites the game's own ray direction when it fires
--   trigger  watches the crosshair and clicks for you
local NF = getgenv().NF
local S, T, F, U, kit = NF.S, NF.T, NF.F, NF.util, NF.kit

local cfg = {
    aim_enabled    = false,
    aim_hold       = true,
    aim_part       = "head",
    aim_fov        = 120,
    aim_smooth     = 14,
    aim_prediction = 0.14,
    aim_wall       = false,
    aim_team       = true,

    silent_enabled = false,
    silent_fov     = 180,
    silent_part    = "head",
    silent_chance  = 100,
    silent_wall    = false,
    silent_team    = true,

    trigger_enabled = false,
    trigger_delay   = 80,
    trigger_wall    = false,
    trigger_team    = true,
}

local feature = { cfg = cfg, name = "aim" }

local aim_ring, silent_ring
local aim_held = false
local aim_target, silent_target
local hooks_installed = false
local trigger_timer = 0

-- target resolution -------------------------------------------
local function part_of(character, kind)
    if not character then return nil end
    if kind == "head" then return character:FindFirstChild("Head") end
    if kind == "torso" then
        return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    end
    return character:FindFirstChild("HumanoidRootPart")
end

local function visible(part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { S.lp.Character, part.Parent }
    local origin = S.camera.CFrame.Position
    local hit = workspace:Raycast(origin, part.Position - origin, params)
    return hit == nil
end

local function resolve(fov, part_name, wall_check, team_check)
    local center = Vector2.new(S.viewport.X / 2, S.viewport.Y / 2)
    local limit = fov / 2
    local best, best_score = nil, math.huge

    for _, player in ipairs(S.Players:GetPlayers()) do
        local character = player.Character
        if player ~= S.lp and character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local part = part_of(character, part_name)
            local team_ok = not team_check or not player.Team or player.Team ~= S.lp.Team

            if humanoid and part and humanoid.Health > 0 and team_ok then
                local screen, on_screen = S.camera:WorldToViewportPoint(part.Position)
                if on_screen and screen.Z > 0 then
                    local score = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if score <= limit and score < best_score then
                        if not wall_check or visible(part) then
                            best = { player = player, part = part, point = part.Position, screen = screen }
                            best_score = score
                        end
                    end
                end
            end
        end
    end

    return best
end

local function predicted_point(target)
    if not target or cfg.aim_prediction <= 0 then
        return target and target.point
    end
    return target.point + target.part.AssemblyLinearVelocity * cfg.aim_prediction
end

-- rings -------------------------------------------------------
local function ensure_rings()
    if not S.has_drawing then return end
    if not aim_ring then
        aim_ring = Drawing.new("Circle")
        aim_ring.Thickness = 1
        aim_ring.NumSides = 72
        aim_ring.Filled = false
        aim_ring.Transparency = 0.55
        aim_ring.Color = T.sodium
    end
    if not silent_ring then
        silent_ring = Drawing.new("Circle")
        silent_ring.Thickness = 1
        silent_ring.NumSides = 72
        silent_ring.Filled = false
        silent_ring.Transparency = 0.3
        silent_ring.Color = T.line
    end
end

local function update_rings()
    local center = Vector2.new(S.viewport.X / 2, S.viewport.Y / 2)

    if aim_ring then
        aim_ring.Position = center
        aim_ring.Radius = cfg.aim_fov / 2
        aim_ring.Visible = cfg.aim_enabled and not cfg.silent_enabled
    end

    if silent_ring then
        silent_ring.Position = center
        silent_ring.Radius = cfg.silent_fov / 2
        silent_ring.Visible = cfg.silent_enabled
    end
end

-- firing ------------------------------------------------------
local function click()
    if S.press and S.release then
        pcall(S.press)
        task.wait(math.random(12, 30) / 1000)
        pcall(S.release)
    elseif S.click then
        pcall(S.click)
    else
        pcall(function() S.VirtualUser:ClickButton1(Vector2.new()) end)
    end
end

local function crosshair_hit()
    local ray = S.camera:ScreenPointToRay(S.viewport.X / 2, S.viewport.Y / 2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { S.lp.Character }
    local result = workspace:Raycast(ray.Origin, ray.Direction * 800, params)
    if not result or not result.Instance then return nil end

    local model = result.Instance:FindFirstAncestorOfClass("Model")
    local player = model and S.Players:GetPlayerFromCharacter(model)
    if not player or player == S.lp then return nil end

    return player
end

-- silent hooks ------------------------------------------------
local function install_hooks()
    if hooks_installed or not S.has_hooks then return end

    local ok = pcall(function()
        local original
        original = S.hook_meta(game, "__namecall", function(self, ...)
            if not S.check_caller() then
                if cfg.silent_enabled and silent_target then
                    local method = S.get_method()
                    local point = predicted_point(silent_target)

                    if method == "Raycast" and self == workspace then
                        local origin, direction, params = ...
                        if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                            return original(self, origin, point - origin, params)
                        end
                    elseif method == "ScreenPointToRay" then
                        local screen = S.camera:WorldToViewportPoint(point)
                        return original(self, screen.X, screen.Y)
                    end
                end
            end
            return original(self, ...)
        end)
    end)

    hooks_installed = ok
end

-- runtime -----------------------------------------------------
function feature.update(dt)
    ensure_rings()
    update_rings()

    -- aimbot
    if cfg.aim_enabled and (not cfg.aim_hold or aim_held) then
        aim_target = resolve(cfg.aim_fov, cfg.aim_part, cfg.aim_wall, cfg.aim_team)
        if aim_target then
            local goal = CFrame.lookAt(S.camera.CFrame.Position, predicted_point(aim_target))
            local alpha = math.clamp(dt * (18 / math.max(cfg.aim_smooth, 1)), 0, 1)
            S.camera.CFrame = S.camera.CFrame:Lerp(goal, alpha)
        end
    else
        aim_target = nil
    end

    -- silent target cache
    if cfg.silent_enabled then
        silent_target = resolve(cfg.silent_fov, cfg.silent_part, cfg.silent_wall, cfg.silent_team)
        if silent_target and cfg.silent_chance < 100 then
            if math.random(100) > cfg.silent_chance then
                silent_target = nil
            end
        end
    else
        silent_target = nil
    end

    -- triggerbot
    if cfg.trigger_enabled then
        trigger_timer = trigger_timer + dt * 1000
        local victim = crosshair_hit()
        local team_ok = victim and (not cfg.trigger_team or not victim.Team or victim.Team ~= S.lp.Team)
        if victim and team_ok and trigger_timer >= cfg.trigger_delay then
            trigger_timer = 0
            task.spawn(click)
        end
    else
        trigger_timer = 0
    end
end

function feature.set_held(state)
    aim_held = state
end

function feature.target()
    return aim_target or silent_target
end

function feature.install()
    install_hooks()
end

function feature.destroy()
    if aim_ring then pcall(function() aim_ring:Remove() end); aim_ring = nil end
    if silent_ring then pcall(function() silent_ring:Remove() end); silent_ring = nil end
end

-- page --------------------------------------------------------
NF.ui.tab("aim", NF.G.aim, "aim", "aimbot", "camera lock · silent · trigger", function(page)
    kit.toggle(page, "enable aimbot", cfg.aim_enabled, function(v)
        cfg.aim_enabled = v
        NF.ui.notify(v and "aimbot armed" or "aimbot disarmed", v and T.sodium or T.ink_dim)
    end)

    kit.toggle(page, "hold key to aim", cfg.aim_hold, function(v) cfg.aim_hold = v end)
    kit.cycler(page, "hit part", { "head", "torso", "root" }, 1, function(v) cfg.aim_part = v end)
    kit.slider(page, "fov", 20, 400, cfg.aim_fov, 0, " px", function(v) cfg.aim_fov = v end)
    kit.slider(page, "smoothness", 1, 40, cfg.aim_smooth, 0, "", function(v) cfg.aim_smooth = v end)
    kit.slider(page, "prediction", 0, 0.4, cfg.aim_prediction, 2, " s", function(v) cfg.aim_prediction = v end)
    kit.toggle(page, "wall check", cfg.aim_wall, function(v) cfg.aim_wall = v end)
    kit.toggle(page, "team check", cfg.aim_team, function(v) cfg.aim_team = v end)

    kit.spacer(page, 4)
    kit.section(page, "silent aim")

    if not S.has_hooks then
        kit.note(page, "needs a level 7 executor · hookmetamethod missing")
    end

    kit.toggle(page, "enable silent aim", cfg.silent_enabled, function(v)
        cfg.silent_enabled = v
        if v then
            feature.install()
            NF.ui.notify(S.has_hooks and "silent online" or "silent needs lvl 7", S.has_hooks and T.sodium or T.danger)
        end
    end)

    kit.cycler(page, "silent part", { "head", "torso", "root" }, 1, function(v) cfg.silent_part = v end)
    kit.slider(page, "silent fov", 20, 600, cfg.silent_fov, 0, " px", function(v) cfg.silent_fov = v end)
    kit.slider(page, "hit chance", 0, 100, cfg.silent_chance, 0, "%", function(v) cfg.silent_chance = v end)
    kit.toggle(page, "silent wall check", cfg.silent_wall, function(v) cfg.silent_wall = v end)
    kit.toggle(page, "silent team check", cfg.silent_team, function(v) cfg.silent_team = v end)

    kit.spacer(page, 4)
    kit.section(page, "triggerbot")

    kit.toggle(page, "enable triggerbot", cfg.trigger_enabled, function(v)
        cfg.trigger_enabled = v
        NF.ui.notify(v and "trigger online" or "trigger offline", v and T.sodium or T.ink_dim)
    end)
    kit.slider(page, "reaction delay", 0, 400, cfg.trigger_delay, 0, " ms", function(v) cfg.trigger_delay = v end)
    kit.toggle(page, "trigger team check", cfg.trigger_team, function(v) cfg.trigger_team = v end)
end)

NF.cfg.aim = cfg
NF.features.aim = feature
