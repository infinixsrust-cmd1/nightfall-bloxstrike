-- nightfall :: window shell, tab bar, pages, toast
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
    Position = UDim2.fromOffset(160, 130),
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
    Text = "N",
    TextColor3 = T.sodium,
    TextSize = 12,
    Font = F.bold,
}, mark)

U.new("TextLabel", {
    Size = UDim2.fromOffset(120, 16),
    Position = UDim2.fromOffset(48, 8),
    BackgroundTransparency = 1,
    Text = "nightfall",
    TextColor3 = T.ink,
    TextSize = 13,
    Font = F.bold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

U.new("TextLabel", {
    Size = UDim2.fromOffset(200, 12),
    Position = UDim2.fromOffset(48, 24),
    BackgroundTransparency = 1,
    Text = NF.game .. " · v" .. NF.version,
    TextColor3 = T.ink_faint,
    TextSize = 9,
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
    Size = UDim2.fromOffset(52, 12),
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
    Text = "x",
    TextColor3 = T.ink_dim,
    TextSize = 13,
    Font = F.mono,
    AutoButtonColor = false,
}, header)
U.corner(close_btn, 6)

-- tab bar -----------------------------------------------------
-- the vertical icon rail was unreadable on dark scenes, so tabs are now
-- a plain labelled strip. every tab is a wide text button.
local TABS_H = 34

local tab_bar = U.new("Frame", {
    Size = UDim2.new(1, 0, 0, TABS_H),
    Position = UDim2.fromOffset(0, D.header_h),
    BackgroundColor3 = T.void,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
}, win)

U.new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, tab_bar)

U.new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 2),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, tab_bar)
U.padding(tab_bar, 10, 0, 10, 0)

-- content -----------------------------------------------------
local content = U.new("Frame", {
    Size = UDim2.new(1, 0, 1, -(D.header_h + TABS_H + D.footer_h)),
    Position = UDim2.fromOffset(0, D.header_h + TABS_H),
    BackgroundColor3 = T.panel,
    BorderSizePixel = 0,
}, win)

local page_title = U.new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 20),
    Position = UDim2.fromOffset(20, 14),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = T.ink,
    TextSize = 14,
    Font = F.bold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local page_sub = U.new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 14),
    Position = UDim2.fromOffset(20, 34),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = T.ink_faint,
    TextSize = 10,
    Font = F.mono,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

U.new("Frame", {
    Size = UDim2.new(1, -40, 0, 1),
    Position = UDim2.fromOffset(20, 54),
    BackgroundColor3 = T.line_soft,
    BorderSizePixel = 0,
}, content)

local page_host = U.new("Frame", {
    Size = UDim2.new(1, 0, 1, -64),
    Position = UDim2.fromOffset(0, 64),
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
    Text = "insert · ui   e · aim",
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

    local label = string.upper(glyph or "") .. "  " .. caption
    local width = math.max(58, math.floor(#label * 6.2) + 22)

    local holder = U.new("Frame", {
        Size = UDim2.fromOffset(width, TABS_H - 8),
        BackgroundColor3 = T.raised,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = page_order,
    }, tab_bar)
    U.corner(holder, 5)

    local text = U.new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = T.ink_dim,
        TextSize = 10,
        Font = F.mono,
    }, holder)

    local underline = U.new("Frame", {
        Size = UDim2.new(1, -16, 0, 1),
        Position = UDim2.new(0, 8, 1, -3),
        BackgroundColor3 = T.sodium,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, holder)

    local hit = U.new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, holder)

    local page = {
        id = id, title = title, sub = subtitle, build = build,
        holder = holder, text = text, underline = underline,
    }
    pages[id] = page

    hit.MouseEnter:Connect(function()
        if active_id ~= id then
            U.tween(holder, 0.12, { BackgroundTransparency = 0.9 })
            U.tween(text, 0.12, { TextColor3 = T.ink })
        end
    end)
    hit.MouseLeave:Connect(function()
        if active_id ~= id then
            U.tween(holder, 0.12, { BackgroundTransparency = 1 })
            U.tween(text, 0.12, { TextColor3 = T.ink_dim })
        end
    end)
    hit.MouseButton1Click:Connect(function()
        ui.activate(id)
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
        U.tween(other.holder, 0.12, { BackgroundTransparency = on and 0.86 or 1 })
        U.tween(other.text, 0.12, { TextColor3 = on and T.sodium or T.ink_dim })
        U.tween(other.underline, 0.12, { BackgroundTransparency = on and 0 or 1 })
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
    U.tween(close_btn, 0.12, { BackgroundTransparency = 1, TextColor3 = T.ink_dim })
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
