-- nightfall :: visuals
-- chams carry the body, box carries the outline, plate carries identity.
-- box renders through Drawing when available and through a UIStroke frame
-- otherwise, so ESP lights up on any executor.
local NF = getgenv().NF
local S, T, F, U, kit, C = NF.S, NF.T, NF.F, NF.util, NF.kit, NF.C

local cfg = {
    enabled  = true,
    chams    = true,
    box      = true,
    name     = true,
    health   = true,
    distance = true,
    weapon   = false,
    tracer   = false,
    team     = false,
    killfx   = true,
}

local feature = { cfg = cfg, name = "visuals" }
local store = {}
local last_position = {}
local alive_cache = {}

local function clear(player)
    local entry = store[player]
    if not entry then return end
    for key, obj in pairs(entry) do
        if key ~= "_char" then
            if typeof(obj) == "Instance" then
                pcall(function() obj:Destroy() end)
            else
                pcall(function() obj.Remove(obj) end)
            end
        end
    end
    store[player] = nil
end

function feature.clear_all()
    for player in pairs(store) do clear(player) end
end

local function accent_for(player)
    if S.same_team(player, S.lp) then
        return C.team
    end
    return T.sodium
end

local function build(player)
    local character = player.Character
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return nil end

    local entry = { _char = character }

    local highlight = Instance.new("Highlight")
    highlight.Name = "nf_hl"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = accent_for(player)
    highlight.FillTransparency = 0.8
    highlight.OutlineColor = accent_for(player)
    highlight.OutlineTransparency = 0.2
    highlight.Parent = character
    entry.highlight = highlight

    local board = Instance.new("BillboardGui")
    board.Name = "nf_bb"
    board.Size = UDim2.fromOffset(150, 58)
    board.StudsOffset = Vector3.new(0, 2.6, 0)
    board.AlwaysOnTop = true
    board.LightInfluence = 0
    board.Adornee = root
    board.Parent = character
    entry.board = board

    local name_label = Instance.new("TextLabel")
    name_label.Size = UDim2.new(1, 0, 0, 14)
    name_label.BackgroundTransparency = 1
    name_label.Text = player.Name
    name_label.TextColor3 = accent_for(player)
    name_label.TextSize = 11
    name_label.Font = F.med
    name_label.TextStrokeTransparency = 0.35
    name_label.Parent = board
    entry.name = name_label

    local weapon_label = Instance.new("TextLabel")
    weapon_label.Size = UDim2.new(1, 0, 0, 12)
    weapon_label.Position = UDim2.new(0, 0, 0, 14)
    weapon_label.BackgroundTransparency = 1
    weapon_label.Text = ""
    weapon_label.TextColor3 = T.ink_dim
    weapon_label.TextSize = 10
    weapon_label.Font = F.mono
    weapon_label.TextStrokeTransparency = 0.5
    weapon_label.Parent = board
    entry.weapon = weapon_label

    local bar_bg = Instance.new("Frame")
    bar_bg.Size = UDim2.new(1, -40, 0, 3)
    bar_bg.Position = UDim2.new(0, 20, 0, 30)
    bar_bg.BackgroundColor3 = T.void
    bar_bg.BorderSizePixel = 0
    bar_bg.Parent = board
    local bar_corner_bg = Instance.new("UICorner")
    bar_corner_bg.CornerRadius = UDim.new(1, 0)
    bar_corner_bg.Parent = bar_bg
    entry.bar_bg = bar_bg

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 1, 0)
    bar.BackgroundColor3 = T.good
    bar.BorderSizePixel = 0
    bar.Parent = bar_bg
    local bar_corner = Instance.new("UICorner")
    bar_corner.CornerRadius = UDim.new(1, 0)
    bar_corner.Parent = bar
    entry.bar = bar

    local distance = Instance.new("TextLabel")
    distance.Size = UDim2.new(1, 0, 0, 12)
    distance.Position = UDim2.new(0, 0, 0, 36)
    distance.BackgroundTransparency = 1
    distance.Text = "--"
    distance.TextColor3 = T.ink_dim
    distance.TextSize = 10
    distance.Font = F.mono
    distance.TextStrokeTransparency = 0.5
    distance.Parent = board
    entry.distance = distance

    if S.has_drawing then
        local box = Drawing.new("Square")
        box.Thickness = 1
        box.Filled = false
        box.Transparency = 0.9
        box.Color = accent_for(player)
        box.Visible = false
        entry.box = box

        local tracer = Drawing.new("Line")
        tracer.Thickness = 1
        tracer.Transparency = 0.5
        tracer.Color = accent_for(player)
        tracer.Visible = false
        entry.tracer = tracer
    else
        local frame = Instance.new("Frame")
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.Visible = false
        frame.ZIndex = 4
        frame.Parent = NF.ui.root

        local outline = Instance.new("UIStroke")
        outline.Thickness = 1
        outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outline.Color = accent_for(player)
        outline.Parent = frame

        entry.box_ui = frame
        entry.box_stroke = outline
    end

    store[player] = entry
    return entry
end

-- kill effect -------------------------------------------------
-- a ring blooms where the body dropped and the name lifts off it.
local function spawn_killfx(position, name)
    if not cfg.killfx or not position then return end

    if S.has_drawing then
        local ok, circle = pcall(function() return Drawing.new("Circle") end)
        local ok_text, label = pcall(function() return Drawing.new("Text") end)
        if not ok or not ok_text then return end

        circle.Thickness = 2
        circle.NumSides = 48
        circle.Filled = false
        circle.Color = T.sodium

        label.Text = "eliminated " .. name
        label.Size = 13
        label.Center = true
        label.Outline = true
        label.OutlineColor = T.void
        label.Color = T.sodium

        task.spawn(function()
            local life = 0.65
            local t = 0
            while t < life do
                local step = task.wait(0.016)
                t = t + step
                local pct = math.clamp(t / life, 0, 1)
                local alpha = 1 - pct
                local screen, on = S.camera:WorldToViewportPoint(position)
                pcall(function()
                    circle.Position = Vector2.new(screen.X, screen.Y)
                    circle.Radius = 10 + 78 * pct
                    circle.Transparency = alpha
                    circle.Visible = on
                    label.Position = Vector2.new(screen.X, screen.Y - 26 - 34 * pct)
                    label.Transparency = alpha
                    label.Visible = on
                end)
            end
            pcall(function() circle:Remove() end)
            pcall(function() label:Remove() end)
        end)
        return
    end

    local screen, on = S.camera:WorldToViewportPoint(position)
    if not on then return end

    local label = U.new("TextLabel", {
        Size = UDim2.fromOffset(160, 16),
        Position = UDim2.fromOffset(math.floor(screen.X - 80), math.floor(screen.Y - 30)),
        BackgroundTransparency = 1,
        Text = "eliminated " .. name,
        TextColor3 = T.sodium,
        TextSize = 12,
        Font = F.mono,
        ZIndex = 20,
    }, NF.ui.root)

    task.spawn(function()
        U.tween(label, 0.6, {
            Position = label.Position - UDim2.fromOffset(0, 34),
            TextTransparency = 1,
        })
        task.wait(0.7)
        label:Destroy()
    end)
end

local function update_box(entry, head, root, color)
    local top_point = head.Position + Vector3.new(0, 0.55, 0)
    local foot_point = root.Position - Vector3.new(0, 2.9, 0)
    local top = S.camera:WorldToViewportPoint(top_point)
    local bottom = S.camera:WorldToViewportPoint(foot_point)

    local valid = top.Z > 0 and bottom.Z > 0 and math.abs(bottom.Y - top.Y) >= 6
    local height = valid and math.abs(bottom.Y - top.Y) or 0
    local width = height * 0.52
    local x = top.X - width / 2

    if entry.box then
        entry.box.Visible = cfg.box and valid
        if valid then
            entry.box.Size = Vector2.new(width, height)
            entry.box.Position = Vector2.new(x, top.Y)
            entry.box.Color = color
        end
    end

    if entry.box_ui then
        entry.box_ui.Visible = cfg.box and valid
        if valid then
            entry.box_ui.Position = UDim2.fromOffset(math.floor(x), math.floor(top.Y))
            entry.box_ui.Size = UDim2.fromOffset(math.floor(width), math.floor(height))
            entry.box_stroke.Color = color
        end
    end
end

function feature.update()
    for _, player in ipairs(S.Players:GetPlayers()) do
        if player ~= S.lp then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local head = character and character:FindFirstChild("Head")
            local alive = humanoid and root and head and humanoid.Health > 0
            local team_ok = not cfg.team or not S.same_team(player, S.lp)

            -- deaths are tracked even with esp off, so the effect never depends
            -- on the boxes being on.
            if alive then
                last_position[player] = root.Position
            elseif alive_cache[player] and last_position[player] then
                spawn_killfx(last_position[player], player.Name)
            end
            alive_cache[player] = alive

            if cfg.enabled and alive and team_ok then
                local entry = store[player]
                if not entry or entry._char ~= character or not entry.highlight.Parent then
                    clear(player)
                    entry = build(player)
                end

                if entry then
                    local color = accent_for(player)
                    entry._last = root.Position

                    entry.highlight.Enabled = cfg.chams
                    entry.highlight.FillColor = color
                    entry.highlight.OutlineColor = color

                    entry.name.Visible = cfg.name
                    entry.weapon.Visible = cfg.weapon
                    entry.bar_bg.Visible = cfg.health
                    entry.distance.Visible = cfg.distance

                    if cfg.weapon then
                        local tool = character:FindFirstChildOfClass("Tool")
                        entry.weapon.Text = tool and tool.Name or "-"
                    end

                    local pct = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                    entry.bar.Size = UDim2.new(pct, 0, 1, 0)
                    entry.bar.BackgroundColor3 =
                        (pct > 0.6 and T.good) or (pct > 0.3 and T.sodium) or T.danger

                    if cfg.distance then
                        local meters = (S.camera.CFrame.Position - root.Position).Magnitude
                        entry.distance.Text = string.format("%d m", math.floor(meters))
                    end

                    update_box(entry, head, root, color)

                    if entry.tracer then
                        if cfg.tracer then
                            local screen, on_screen = S.camera:WorldToViewportPoint(root.Position)
                            local viewport = S.camera.ViewportSize
                            entry.tracer.From = Vector2.new(viewport.X / 2, viewport.Y)
                            entry.tracer.To = Vector2.new(screen.X, screen.Y)
                            entry.tracer.Color = color
                            entry.tracer.Visible = on_screen and screen.Z > 0
                        else
                            entry.tracer.Visible = false
                        end
                    end
                end
            else
                clear(player)
            end
        end
    end
end

function feature.count()
    local n = 0
    for _ in pairs(store) do n = n + 1 end
    return n
end

-- page --------------------------------------------------------
NF.ui.tab("vis", NF.G.vis, "visual", "visual", "chams · box · identity · kill effect", function(page)
    kit.toggle(page, "enable esp", cfg.enabled, function(v)
        cfg.enabled = v
        if not v then feature.clear_all() end
        NF.ui.notify(v and "esp online" or "esp offline", v and T.good or T.ink_dim)
    end)

    kit.spacer(page, 2)
    kit.section(page, "elements")

    kit.toggle(page, "chams", cfg.chams, function(v) cfg.chams = v end)
    kit.toggle(page, "box", cfg.box, function(v) cfg.box = v end)
    kit.toggle(page, "name", cfg.name, function(v) cfg.name = v end)
    kit.toggle(page, "health", cfg.health, function(v) cfg.health = v end)
    kit.toggle(page, "distance", cfg.distance, function(v) cfg.distance = v end)
    kit.toggle(page, "weapon", cfg.weapon, function(v) cfg.weapon = v end)
    kit.toggle(page, "tracer", cfg.tracer, function(v) cfg.tracer = v end)
    kit.toggle(page, "kill effect", cfg.killfx, function(v) cfg.killfx = v end)

    kit.spacer(page, 2)
    kit.section(page, "filters")
    kit.toggle(page, "include teammates", cfg.team, function(v) cfg.team = v end)

    if not S.has_drawing then
        kit.note(page, "no Drawing · box falls back to ui stroke")
    end
end)

NF.cfg.esp = cfg
NF.features.esp = feature
