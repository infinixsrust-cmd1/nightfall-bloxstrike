-- nightfall :: design tokens
-- palette reads as a night-street survey HUD: graphite ground,
-- hairline steel rules, one sodium accent for anything live.
local NF = getgenv().NF

NF.T = {
    void      = Color3.fromRGB(8, 10, 13),
    panel     = Color3.fromRGB(13, 16, 20),
    raised    = Color3.fromRGB(18, 22, 28),
    line      = Color3.fromRGB(31, 38, 47),
    line_soft = Color3.fromRGB(22, 27, 34),
    ink       = Color3.fromRGB(206, 216, 226),
    ink_dim   = Color3.fromRGB(105, 117, 129),
    ink_faint = Color3.fromRGB(64, 74, 85),
    sodium    = Color3.fromRGB(232, 212, 77),
    danger    = Color3.fromRGB(255, 92, 108),
    good      = Color3.fromRGB(118, 226, 158),
}

local function pick_font(name, fallback)
    local ok, f = pcall(function() return Enum.Font[name] end)
    if ok and f then return f end
    return fallback
end

NF.F = {
    sans = pick_font("BuilderSans",       Enum.Font.Gotham),
    med  = pick_font("BuilderSansMedium", Enum.Font.GothamMedium),
    bold = pick_font("BuilderSansBold",   Enum.Font.GothamBold),
    mono = pick_font("RobotoMono",        Enum.Font.Code),
}

NF.D = {
    win_w    = 620,
    win_h    = 432,
    header_h = 46,
    rail_w   = 70,
    footer_h = 26,
}

-- rail marks stay ascii: roblox fonts drop geometric unicode into tofu,
-- which left the whole tab rail invisible in game.
NF.G = {
    aim    = "ai",
    vis    = "vs",
    combat = "cb",
    move   = "mv",
    misc   = "ms",
    guard  = "gh",
    close  = "x",
}

NF.C = {
    team = Color3.fromRGB(108, 138, 165),
}
