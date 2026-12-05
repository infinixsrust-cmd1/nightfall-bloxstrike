-- nightfall :: component kit
-- every control is a row inside a list layout. nothing floats over the page,
-- so scrolling never clips a popup.
local NF = getgenv().NF
local S, T, F, U = NF.S, NF.T, NF.F, NF.util

local kit = {}
local active_slider = nil

local function row(parent, height)
    return U.new("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = T.raised,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = U.next_order(parent),
    }, parent)
end

local function row_label(parent, text, y, color, size, font)
    return U.new("TextLabel", {
        Size = UDim2.new(1, -80, 0, 14),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or T.ink,
        TextSize = size or 12,
        Font = font or F.med,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function hoverable(parent, hit)
    hit.MouseEnter:Connect(function() U.tween(parent, 0.12, { BackgroundTransparency = 0.94 }) end)
    hit.MouseLeave:Connect(function() U.tween(parent, 0.12, { BackgroundTransparency = 1 }) end)
end

function kit.section(parent, text)
    local holder = U.new("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = U.next_order(parent),
    }, parent)

    U.new("TextLabel", {
        Size = UDim2.fromOffset(150, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = T.ink_faint,
        TextSize = 10,
        Font = F.mono,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    U.new("Frame", {
        Size = UDim2.new(1, -158, 0, 1),
        Position = UDim2.fromOffset(158, 11),
        BackgroundColor3 = T.line_soft,
        BorderSizePixel = 0,
    }, holder)

    return holder
end

function kit.toggle(parent, text, default, changed)
    local holder = row(parent, 34)
    row_label(holder, text, 10)

    local track = U.new("Frame", {
        Size = UDim2.fromOffset(32, 16),
        Position = UDim2.new(1, -32, 0, 9),
        BackgroundColor3 = T.line,
        BorderSizePixel = 0,
    }, holder)
    U.corner(track, 8)

    local knob = U.new("Frame", {
        Size = UDim2.fromOffset(10, 10),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = T.ink_faint,
        BorderSizePixel = 0,
    }, track)
    U.corner(knob, 5)

    local hit = U.new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, holder)
    hoverable(holder, hit)

    local state = default and true or false

    local function render(anim)
        local track_color = state and T.sodium or T.line
        local knob_pos = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3)
        local knob_color = state and T.void or T.ink_faint
        if anim then
            U.tween(track, 0.16, { BackgroundColor3 = track_color })
            U.tween(knob, 0.16, { Position = knob_pos, BackgroundColor3 = knob_color })
        else
            track.BackgroundColor3 = track_color
            knob.Position = knob_pos
            knob.BackgroundColor3 = knob_color
        end
    end
    render(false)

    hit.MouseButton1Click:Connect(function()
        state = not state
        render(true)
        if changed then changed(state) end
    end)

    return {
        set = function(v)
            state = v and true or false
            render(true)
            if changed then changed(state) end
        end,
        get = function() return state end,
    }
end

function kit.slider(parent, text, min, max, default, decimals, unit, changed)
    local holder = row(parent, 44)
    row_label(holder, text, 4)

    local value_label = U.new("TextLabel", {
        Size = UDim2.fromOffset(80, 14),
        Position = UDim2.new(1, -80, 0, 4),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = T.sodium,
        TextSize = 11,
        Font = F.mono,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, holder)

    local track = U.new("Frame", {
        Size = UDim2.new(1, 0, 0, 3),
        Position = UDim2.fromOffset(0, 30),
        BackgroundColor3 = T.line,
        BorderSizePixel = 0,
    }, holder)
    U.corner(track, 2)

    local fill = U.new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.sodium,
        BorderSizePixel = 0,
    }, track)
    U.corner(fill, 2)

    local knob = U.new("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new(0, -4, 0.5, -4),
        BackgroundColor3 = T.ink,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, fill)
    U.corner(knob, 5)

    local hit = U.new("TextButton", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.fromOffset(0, 20),
        BackgroundTransparency = 1,
        Text = "",
    }, holder)

    local function apply(v, fire)
        local value = U.clamp(v, min, max)
        local pct = (value - min) / (max - min)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        value_label.Text = U.fmt(value, decimals, unit)
        if fire and changed then changed(value) end
        return value
    end

    local function from_pointer(abs_x)
        local rel = (abs_x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        apply(min + U.clamp(rel, 0, 1) * (max - min), true)
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            active_slider = from_pointer
            from_pointer(input.Position.X)
        end
    end)

    local value = apply(default, false)
    return { set = function(v) value = apply(v, true) end, get = function() return value end }
end

S.UserInputService.InputChanged:Connect(function(input)
    if active_slider and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        active_slider(input.Position.X)
    end
end)

S.UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        active_slider = nil
    end
end)

function kit.cycler(parent, text, options, index, changed)
    local holder = row(parent, 34)
    row_label(holder, text, 10)

    local box = U.new("Frame", {
        Size = UDim2.fromOffset(118, 22),
        Position = UDim2.new(1, -118, 0, 6),
        BackgroundColor3 = T.raised,
        BorderSizePixel = 0,
    }, holder)
    U.corner(box, 5)
    U.stroke(box, T.line, 1, 0)

    local left = U.new("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Text = "<",
        TextColor3 = T.ink_faint,
        TextSize = 12,
        Font = F.mono,
        AutoButtonColor = false,
    }, box)

    local right = U.new("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.new(1, -22, 0, 0),
        BackgroundTransparency = 1,
        Text = ">",
        TextColor3 = T.ink_faint,
        TextSize = 12,
        Font = F.mono,
        AutoButtonColor = false,
    }, box)

    local shown = U.new("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0),
        Position = UDim2.fromOffset(22, 0),
        BackgroundTransparency = 1,
        Text = options[index or 1] or "",
        TextColor3 = T.ink,
        TextSize = 10,
        Font = F.mono,
    }, box)

    local cursor = index or 1

    local function step(dir)
        cursor = ((cursor - 1 + dir) % #options) + 1
        shown.Text = options[cursor]
        if changed then changed(options[cursor], cursor) end
    end

    left.MouseButton1Click:Connect(function() step(-1) end)
    right.MouseButton1Click:Connect(function() step(1) end)

    return { get = function() return options[cursor], cursor end }
end

function kit.button(parent, text, changed)
    local holder = row(parent, 32)

    local btn = U.new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = T.raised,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = T.ink,
        TextSize = 11,
        Font = F.med,
        AutoButtonColor = false,
    }, holder)
    U.corner(btn, 5)
    U.stroke(btn, T.line, 1, 0)

    btn.MouseEnter:Connect(function()
        U.tween(btn, 0.12, { BackgroundColor3 = T.line, TextColor3 = T.sodium })
    end)
    btn.MouseLeave:Connect(function()
        U.tween(btn, 0.12, { BackgroundColor3 = T.raised, TextColor3 = T.ink })
    end)
    btn.MouseButton1Click:Connect(function()
        if changed then changed() end
    end)

    return btn
end

function kit.note(parent, text)
    return U.new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = T.ink_faint,
        TextSize = 9,
        Font = F.mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = U.next_order(parent),
    }, parent)
end

function kit.spacer(parent, height)
    return U.new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 4),
        BackgroundTransparency = 1,
        LayoutOrder = U.next_order(parent),
    }, parent)
end

NF.kit = kit
