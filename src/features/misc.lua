-- nightfall :: misc + config persistence
local NF = getgenv().NF
local S, T, F, U, kit = NF.S, NF.T, NF.F, NF.util, NF.kit

local cfg = {
    antifk    = true,
    fullbright = false,
}

local feature = { cfg = cfg, name = "misc" }
local lighting_snapshot = nil

local function set_fullbright(on)
    if on then
        if not lighting_snapshot then
            local L = S.Lighting
            lighting_snapshot = {
                Brightness = L.Brightness,
                Ambient = L.Ambient,
                OutdoorAmbient = L.OutdoorAmbient,
                ClockTime = L.ClockTime,
                FogEnd = L.FogEnd,
            }
        end
        local L = S.Lighting
        L.Brightness = 2
        L.Ambient = Color3.fromRGB(178, 178, 178)
        L.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        L.ClockTime = 14
        L.FogEnd = 1e6
    elseif lighting_snapshot then
        local L = S.Lighting
        L.Brightness = lighting_snapshot.Brightness
        L.Ambient = lighting_snapshot.Ambient
        L.OutdoorAmbient = lighting_snapshot.OutdoorAmbient
        L.ClockTime = lighting_snapshot.ClockTime
        L.FogEnd = lighting_snapshot.FogEnd
        lighting_snapshot = nil
    end
end

function feature.restore()
    if lighting_snapshot then set_fullbright(false) end
end

local function collect()
    local out = {}
    for name, table_cfg in pairs(NF.cfg) do
        out[name] = {}
        for key, value in pairs(table_cfg) do
            if type(value) ~= "table" then out[name][key] = value end
        end
    end
    return out
end

local function restore(decoded)
    for name, table_cfg in pairs(decoded) do
        local target = NF.cfg[name]
        if target then
            for key, value in pairs(table_cfg) do
                if target[key] ~= nil then target[key] = value end
            end
        end
    end
end

-- page --------------------------------------------------------
NF.ui.tab("misc", NF.G.misc, "misc", "misc", "session utilities", function(page)
    kit.toggle(page, "anti afk", cfg.antifk, function(v) cfg.antifk = v end)

    kit.spacer(page, 2)
    kit.section(page, "render")
    kit.toggle(page, "fullbright", cfg.fullbright, function(v)
        cfg.fullbright = v
        set_fullbright(v)
    end)

    kit.spacer(page, 2)
    kit.section(page, "session")
    kit.button(page, "respawn character", function()
        local humanoid = S.lp.Character and S.lp.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
            NF.ui.notify("character reset", T.danger)
        end
    end)

    kit.button(page, "copy place id", function()
        if S.has_clipboard then
            local copy = setclipboard or toclipboard
            pcall(copy, tostring(game.PlaceId))
            NF.ui.notify("copied " .. tostring(game.PlaceId), T.good)
        else
            NF.ui.notify("place id " .. tostring(game.PlaceId))
        end
    end)

    kit.spacer(page, 2)
    kit.section(page, "config")
    kit.button(page, "save config", function()
        if not S.has_write then
            return NF.ui.notify("executor has no filesystem", T.danger)
        end
        local ok = pcall(writefile, "nightfall.json", S.HttpService:JSONEncode(collect()))
        NF.ui.notify(ok and "config saved" or "save failed", ok and T.good or T.danger)
    end)

    kit.button(page, "load config", function()
        if not S.has_write then
            return NF.ui.notify("executor has no filesystem", T.danger)
        end
        if typeof(isfile) == "function" and not isfile("nightfall.json") then
            return NF.ui.notify("no config on disk", T.danger)
        end
        local ok, raw = pcall(readfile, "nightfall.json")
        if not ok or not raw then
            return NF.ui.notify("read failed", T.danger)
        end
        local decoded = S.HttpService:JSONDecode(raw)
        restore(decoded)
        NF.ui.notify("config loaded · reopen tabs", T.good)
    end)

    kit.spacer(page, 2)
    kit.section(page, "build")
    kit.note(page, "nightfall " .. NF.version .. " · " .. tostring(#NF.modules) .. " modules")
end)

NF.cfg.misc = cfg
NF.features.misc = feature
