-- nightfall :: diagnostic
-- prints every stage so a dead load names itself.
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

local function say(...)
    print("[nf]", ...)
end

say("executor", tostring(identifyexecutor and identifyexecutor() or "unknown"))
say("HttpGet", typeof(game.HttpGet), "loadstring", typeof(loadstring))
say("gethui", typeof(gethui), "Drawing", typeof(Drawing), "hookmetamethod", typeof(hookmetamethod))
say("writefile", typeof(writefile), "protectgui", typeof(protectgui))

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
genv.NF = { version = "debug", modules = MODULES, features = {}, ui = {}, cfg = {} }

local failed = false

for _, path in ipairs(MODULES) do
    local ok, body = pcall(game.HttpGet, game, BASE .. path)
    if not ok or type(body) ~= "string" or #body == 0 then
        say("FETCH FAIL", path, tostring(body))
        failed = true
        break
    end
    say("fetch", path, #body .. "b")

    local chunk, compile_err = loadstring(body, "nightfall:" .. path)
    if not chunk then
        say("COMPILE FAIL", path, tostring(compile_err))
        failed = true
        break
    end

    local ran, run_err = pcall(chunk)
    if not ran then
        say("RUNTIME FAIL", path, tostring(run_err))
        failed = true
        break
    end
    say("run", path, "ok")
end

if not failed then
    local ui = genv.NF.ui
    say("loaded", genv.NF.version)
    say("root", tostring(ui.root), "parent", tostring(ui.root and ui.root.Parent))
    say("window", tostring(ui.win), "visible", tostring(ui.win and ui.win.Visible))
    say("screen", tostring(ui.win and ui.win.AbsoluteSize), tostring(ui.win and ui.win.AbsolutePosition))
else
    say("stopped early - send this line")
end
