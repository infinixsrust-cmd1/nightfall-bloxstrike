--[[
    NIGHTFALL В· loader
    target: bloxstrike (place 114234929420007 В· universe 7633926880)

    usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/<owner>/<repo>/main/src/init.lua"))()

    every module below is fetched separately, so patches ship without
    touching the rest. publish.ps1 rewrites the two repo tokens.
--]]

local BASE = "https://raw.githubusercontent.com/infinixsrust-cmd1/nightfall-bloxstrike/main/src/"

local MODULES = {
    "core/services.lua",
    "core/theme.lua",
    "core/util.lua",
    "ui/kit.lua",
    "ui/window.lua",
    "features/aim.lua",
    "features/esp.lua",
    "features/combat.lua",
    "features/movement.lua",
    "features/misc.lua",
    "boot.lua",
}

local genv = (typeof(getgenv) == "function" and getgenv()) or _G

if genv.NF and genv.NF.destroy then
    pcall(genv.NF.destroy)
end

if BASE:find("infinixsrust-cmd1") then
    error("nightfall: repo tokens not set - run publish.ps1 first")
end

local NF = {
    version = "1.0.0",
    game = "bloxstrike",
    place = 114234929420007,
    base = BASE,
    modules = MODULES,
    features = {},
    ui = {},
    cfg = {},
}

genv.NF = NF

local function fetch(path)
    local ok, body = pcall(game.HttpGet, game, BASE .. path)
    if not ok or type(body) ~= "string" or #body == 0 then
        error("nightfall: fetch failed -> " .. path)
    end
    return body
end

for _, path in ipairs(MODULES) do
    local chunk, compile_err = loadstring(fetch(path), "nightfall:" .. path)
    if not chunk then
        error("nightfall: compile failed -> " .. path .. " :: " .. tostring(compile_err))
    end
    local ok, run_err = pcall(chunk)
    if not ok then
        error("nightfall: runtime failed -> " .. path .. " :: " .. tostring(run_err))
    end
end

if NF.ui.notify then
    NF.ui.notify("nightfall " .. NF.version .. " В· " .. NF.game, NF.T.sodium)
end
