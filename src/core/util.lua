-- nightfall :: primitives
local NF = getgenv().NF

local U = {}

function U.new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    if parent then obj.Parent = parent end
    return obj
end

function U.corner(parent, radius)
    return U.new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

function U.stroke(parent, color, thickness, transparency)
    return U.new("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

function U.padding(parent, l, t, r, b)
    return U.new("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
    }, parent)
end

function U.tween(obj, time, goal, style, dir)
    if not obj then return end
    NF.S.TweenService:Create(obj, TweenInfo.new(
        time or 0.14,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    ), goal):Play()
end

function U.clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

function U.next_order(parent)
    local n = 0
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("GuiObject") and child.LayoutOrder > n then
            n = child.LayoutOrder
        end
    end
    return n + 1
end

function U.fmt(v, decimals, unit)
    local text
    if decimals == 0 then
        text = tostring(math.floor(v))
    else
        text = string.format("%." .. decimals .. "f", v)
    end
    return text .. (unit or "")
end

NF.util = U
