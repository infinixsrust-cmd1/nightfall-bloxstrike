-- nightfall :: window shell, rail, pages, toast
local NF = getgenv().NF
local S, T, F, U, D, G = NF.S, NF.T, NF.F, NF.util, NF.D, NF.G

local ui = NF.ui

local root = U.new("ScreenGui", {
    Name = "nightfall",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 9001,
})

if not pcall(function() root.Parent = S.gethui() end) then
    pcall(function() root.Parent = S.lp:WaitForChild("PlayerGui") end)
end
pcall(S.protect, root)

local win = U.new("Frame", {
    Name = "window",
    Size = UDim2.fromOffset(D.win_w, D.win_h),
    Position = UDim2.new(0.5, -D.win_w / 2, 0.5, -D.win_h / 2),
    BackgroundColor3 = T.panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
}, root)
U.corner(win, 10)
U.stroke(win, T.line, 1, 0)

-- header ------------------------------------------------------
local header = U.new("Frame", {
    Size = UDim2.new(1, 0, 0, D.header_h),
    BackgroundColor3 = T.void,
    BorderSizePixel = 0,
}, win)
U.corner(header, 10)
U.new("Frame", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = T.void,
    BorderSizePixel = 0,
}, header)
U.new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, header)

local mark = U.new("Frame", {
    Size = UDim2.fromOffset(24, 24),
    Position = UDim2.fromOffset(14, 11),
    BackgroundColor3 = T.sodium,
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
}, header)
U.corner(mark, 6)
U.stroke(mark, T.sodium, 1, 0.35)
U.new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "◈",
    TextColor3 = T.sodium,
    TextSize = 12,
    Font = F.med,
}, mark)

U.new("TextLabel", {
    Size = UDim2.fromOffset(120, 16),
    Position = UDim2.fromOffset(48, 9),
    BackgroundTransparency = 1,
    Text = "nightfall",
    TextColor3 = T.ink,
    TextSize = 13,
    Font = F.bold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

U.new("Frame", {
    Size = UDim2.fromOffset(1, 12),
    Position = UDim2.fromOffset(50, 27),
    BackgroundColor3 = T.line,
    BorderSizePixel = 0,
}, header)

U.new("TextLabel", {
    Size = UDim2.fromOffset(180, 14),
    Position = UDim2.fromOffset(56, 26),
    BackgroundTransparency = 1,
    Text = "bloxstrike · v" .. NF.version,
    TextColor3 = T.ink_faint,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local status_dot = U.new("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.new(1, -104, 0, 20),
    BackgroundColor3 = T.good,
    BorderSizePixel = 0,
}, header)
U.corner(status_dot, 3)

local status_text = U.new("TextLabel", {
    Size = UDim2.fromOffset(62, 12),
    Position = UDim2.new(1, -92, 0, 17),
    BackgroundTransparency = 1,
    Text = "ready",
    TextColor3 = T.ink_dim,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local close_btn = U.new("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -38, 0, 10),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = G.close,
    TextColor3 = T.ink_faint,
    TextSize = 12,
    Font = F.sans,
    AutoButtonColor = false,
}, header)
U.corner(close_btn, 6)

-- rail --------------------------------------------------------
local rail = U.new("Frame", {
    Size = UDim2.new(0, D.rail_w, 1, -(D.header_h + D.footer_h)),
    Position = UDim2.fromOffset(0, D.header_h),
    BackgroundColor3 = T.void,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, win)

U.new("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, rail)

U.new("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, rail)
U.padding(rail, 0, 12, 0, 0)

-- content -----------------------------------------------------
local content = U.new("Frame", {
    Size = UDim2.new(1, -D.rail_w, 1, -(D.header_h + D.footer_h)),
    Position = UDim2.fromOffset(D.rail_w, D.header_h),
    BackgroundColor3 = T.panel,
    BorderSizePixel = 0,
}, win)

local page_title = U.new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 20),
    Position = UDim2.fromOffset(20, 16),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = T.ink,
    TextSize = 14,
    Font = F.bold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local page_sub = U.new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 14),
    Position = UDim2.fromOffset(20, 36),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = T.ink_faint,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

U.new("Frame", {
    Size = UDim2.new(1, -40, 0, 1),
    Position = UDim2.fromOffset(20, 58),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, content)

local page_host = U.new("Frame", {
    Size = UDim2.new(1, 0, 1, -70),
    Position = UDim2.fromOffset(0, 70),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, content)

-- footer ------------------------------------------------------
local footer = U.new("Frame", {
    Size = UDim2.new(1, 0, 0, D.footer_h),
    Position = UDim2.new(0, 0, 1, -D.footer_h),
    BackgroundColor3 = T.void,
    BorderSizePixel = 0,
}, win)

U.new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, footer)

local footer_left = U.new("TextLabel", {
    Size = UDim2.new(0.6, -20, 1, 0),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Text = "fps --   ping --   targets 0",
    TextColor3 = T.ink_faint,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Left,
}, footer)

U.new("TextLabel", {
    Size = UDim2.new(0.4, -20, 1, 0),
    Position = UDim2.new(0.6, 0, 0, 0),
    BackgroundTransparency = 1,
    Text = "insert · ui   rmb · aim",
    TextColor3 = T.ink_faint,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Right,
}, footer)

-- pages -------------------------------------------------------
local pages = {}
local page_order = 0
local active_id = nil

function ui.tab(id, glyph, caption, title, subtitle, build)
    page_order = page_order + 1

    local holder = U.new("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = page_order,
    }, rail)

    local accent = U.new("Frame", {
        Size = UDim2.new(0, 2, 0, 24),
        Position = UDim2.new(0, 0, 0, 16),
        BackgroundColor3 = T.sodium,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, holder)
    U.corner(accent, 1)

    local icon = U.new("TextLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(0.5, -12, 0, 10),
        BackgroundTransparency = 1,
        Text = glyph,
        TextColor3 = T.ink_faint,
        TextSize = 16,
        Font = F.sans,
    }, holder)

    local cap = U.new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 0, 34),
        BackgroundTransparency = 1,
        Text = caption,
        TextColor3 = T.ink_faint,
        TextSize = 9,
        Font = F.mono,
    }, holder)

    local hit = U.new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, holder)

    local page = {
        id = id, title = title, sub = subtitle, build = build,
        holder = holder, accent = accent, icon = icon, cap = cap,
    }
    pages[id] = page

    hit.MouseEnter:Connect(function()
        if active_id ~= id then
            U.tween(holder, 0.12, { BackgroundTransparency = 0.9 })
            U.tween(icon, 0.12, { TextColor3 = T.ink_dim })
        end
    end)
    hit.MouseLeave:Connect(function()
        if active_id ~= id then
            U.tween(holder, 0.12, { BackgroundTransparency = 1 })
            U.tween(icon, 0.12, { TextColor3 = T.ink_faint })
        end
    end)
    hit.MouseButton1Click:Connect(function()
        if active_id ~= id then
            ui.activate(id)
        end
    end)

    return page
end

function ui.activate(id)
    local page = pages[id]
    if not page then return end

    if not page.scroller then
        page.scroller = U.new("ScrollingFrame", {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.fromOffset(20, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = T.line,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, page_host)
        U.new("UIListLayout", {
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page.scroller)
        page.build(page.scroller)
    end

    active_id = id
    page_title.Text = page.title
    page_sub.Text = page.sub

    for other_id, other in pairs(pages) do
        local on = other_id == id
        if other.scroller then other.scroller.Visible = on end
        U.tween(other.holder, 0.12, { BackgroundTransparency = on and 0.88 or 1 })
        U.tween(other.accent, 0.12, { BackgroundTransparency = on and 0 or 1 })
        U.tween(other.icon, 0.12, { TextColor3 = on and T.sodium or T.ink_faint })
        U.tween(other.cap, 0.12, { TextColor3 = on and T.ink_dim or T.ink_faint })
    end
end

function ui.set_footer(text)
    footer_left.Text = text
end

function ui.set_status(text, color)
    status_text.Text = text
    if color then status_dot.BackgroundColor3 = color end
end

-- drag --------------------------------------------------------
local dragging, drag_start, drag_origin = false, nil, nil

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        drag_start = input.Position
        drag_origin = win.Position
        U.tween(header, 0.1, { BackgroundColor3 = Color3.fromRGB(16, 20, 25) })
    end
end)

S.UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        U.tween(header, 0.14, { BackgroundColor3 = T.void })
    end
end)

S.UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - drag_start
        win.Position = UDim2.new(
            drag_origin.X.Scale, drag_origin.X.Offset + delta.X,
            drag_origin.Y.Scale, drag_origin.Y.Offset + delta.Y
        )
    end
end)

close_btn.MouseEnter:Connect(function()
    U.tween(close_btn, 0.12, { BackgroundColor3 = T.danger, BackgroundTransparency = 0.85, TextColor3 = T.danger })
end)
close_btn.MouseLeave:Connect(function()
    U.tween(close_btn, 0.12, { BackgroundTransparency = 1, TextColor3 = T.ink_faint })
end)
close_btn.MouseButton1Click:Connect(function()
    win.Visible = false
end)

-- toast -------------------------------------------------------
local toasts = {}

function ui.notify(text, tone)
    local frame = U.new("Frame", {
        Size = UDim2.fromOffset(228, 34),
        Position = UDim2.new(1, -244, 1, -40),
        BackgroundColor3 = T.raised,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, root)
    U.corner(frame, 6)
    U.stroke(frame, T.line, 1, 0)

    local accent = U.new("Frame", {
        Size = UDim2.fromOffset(2, 18),
        Position = UDim2.fromOffset(0, 8),
        BackgroundColor3 = tone or T.sodium,
        BorderSizePixel = 0,
        ZIndex = 51,
    }, frame)
    U.corner(accent, 1)

    U.new("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = T.ink,
        TextSize = 11,
        Font = F.mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 51,
    }, frame)

    table.insert(toasts, 1, frame)
    for index, toast in ipairs(toasts) do
        U.tween(toast, 0.16, { Position = UDim2.new(1, -244, 1, -44 - (index - 1) * 40) })
    end

    task.delay(2.8, function()
        U.tween(frame, 0.2, { BackgroundTransparency = 1, Position = frame.Position + UDim2.fromOffset(24, 0) })
        U.tween(accent, 0.2, { BackgroundTransparency = 1 })
        for _, child in ipairs(frame:GetDescendants()) do
            if child:IsA("TextLabel") then
                U.tween(child, 0.2, { TextTransparency = 1 })
            end
        end
        task.wait(0.25)
        frame:Destroy()
        for index, toast in ipairs(toasts) do
            if toast == frame then table.remove(toasts, index) break end
        end
    end)
end

ui.root = root
ui.win = win
ui.header = header
