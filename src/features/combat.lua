-- nightfall :: combat
-- recoil here is camera drift, so the counter is camera drift too:
-- anything the mouse did not ask for gets pulled back out.
local NF = getgenv().NF
local S, T, F, U, kit = NF.S, NF.T, NF.F, NF.util, NF.kit

local cfg = {
    norecoil   = false,
    recoil     = 70,
    hitbox     = false,
    hitbox_size = 1.6,
}

local feature = { cfg = cfg, name = "combat" }

local last_cframe = nil
local original_sizes = {}

local function pitch_yaw(cf)
    local look = cf.LookVector
    local pitch = math.asin(math.clamp(look.Y, -1, 1))
    local yaw = math.atan2(-look.X, -look.Z)
    return pitch, yaw
end

local function apply_recoil(dt)
    local now = S.camera.CFrame
    if not last_cframe then
        last_cframe = now
        return
    end

    if cfg.norecoil then
        local mouse = S.UserInputService:GetMouseDelta()
        local prev_pitch = pitch_yaw(last_cframe)
        local now_pitch, now_yaw = pitch_yaw(now)
        local drift = now_pitch - prev_pitch

        -- mouse motion scaled to radians; anything above it is weapon kick
        local user_pitch = -mouse.Y * 0.0022
        local kick = drift - user_pitch

        if math.abs(kick) > 0.0012 and math.abs(mouse.Y) < 3 then
            local strength = math.clamp(cfg.recoil / 100, 0, 1)
            local target_pitch = now_pitch - kick * strength
            S.camera.CFrame = CFrame.fromEulerAnglesYXZ(target_pitch, now_yaw, 0) + now.Position
        end
    end

    last_cframe = S.camera.CFrame
end

local function restore_hitboxes()
    for part, size in pairs(original_sizes) do
        if part and part.Parent then
            pcall(function() part.Size = size end)
        end
    end
    original_sizes = {}
end

local function apply_hitboxes()
    if not cfg.hitbox then
        if next(original_sizes) then restore_hitboxes() end
        return
    end

    for _, player in ipairs(S.Players:GetPlayers()) do
        if player ~= S.lp and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head and head:IsA("BasePart") then
                if not original_sizes[head] then
                    original_sizes[head] = head.Size
                end
                local base = original_sizes[head]
                local target = base * cfg.hitbox_size
                if (head.Size - target).Magnitude > 0.01 then
                    head.Size = target
                    head.Massless = true
                end
            end
        end
    end
end

function feature.update(dt)
    if S.camera then
        apply_recoil(dt)
    end
    apply_hitboxes()
end

function feature.restore()
    restore_hitboxes()
end

NF.ui.tab("combat", NF.G.combat, "combat", "combat", "recoil · hitbox", function(page)
    kit.toggle(page, "no recoil", cfg.norecoil, function(v)
        cfg.norecoil = v
        if not v then last_cframe = nil end
    end)
    kit.slider(page, "compensation", 0, 100, cfg.recoil, 0, "%", function(v) cfg.recoil = v end)

    kit.spacer(page, 2)
    kit.section(page, "hitbox")

    kit.toggle(page, "hitbox expander", cfg.hitbox, function(v)
        cfg.hitbox = v
        if not v then restore_hitboxes() end
    end)
    kit.slider(page, "head scale", 100, 300, math.floor(cfg.hitbox_size * 100), 0, "%", function(v)
        cfg.hitbox_size = v / 100
    end)

    kit.note(page, "client-sided resize · resets on toggle off")
end)

NF.cfg.combat = cfg
NF.features.combat = feature
