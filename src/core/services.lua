-- nightfall :: services + environment shims
local NF = getgenv().NF

local S = {}

for _, name in ipairs({
    "Players", "RunService", "UserInputService", "TweenService",
    "Lighting", "HttpService", "VirtualUser", "Stats", "CoreGui",
}) do
    S[name] = game:GetService(name)
end

S.workspace = workspace
S.lp = S.Players.LocalPlayer
if not S.lp then
    repeat task.wait(0.1) until S.Players.LocalPlayer
    S.lp = S.Players.LocalPlayer
end

S.camera = workspace.CurrentCamera
S.viewport = S.camera.ViewportSize

-- executor surface -------------------------------------------
S.cloneref      = cloneref or function(o) return o end
S.gethui        = gethui or function() return game:GetService("CoreGui") end
S.protect       = protectgui or protect_gui or function() end
S.has_drawing   = (Drawing ~= nil)
S.has_write     = (typeof(writefile) == "function" and typeof(readfile) == "function")
S.has_clipboard = (typeof(setclipboard) == "function") or (typeof(toclipboard) == "function")
S.set_fps_cap   = setfpscap or set_fps_cap

-- namecall hooks: only usable on level 7+ executors
S.hook_meta     = hookmetamethod
S.get_method    = getnamecallmethod
S.check_caller  = checkcaller
S.has_hooks     = (typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function")

-- mouse injection: prefer low-level clicks, fall back to virtual user
S.click = mouse1click
S.press = mouse1press
S.release = mouse1release
S.has_click = (typeof(mouse1click) == "function")

-- relative cursor move, used by the mouse aim mode
S.mouse_move = mousemoverel
S.has_mouse_move = (typeof(mousemoverel) == "function")

-- keep camera handle live across respawns
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if workspace.CurrentCamera then
        S.camera = workspace.CurrentCamera
        S.viewport = S.camera.ViewportSize
    end
end)

NF.S = S

-- team resolution ---------------------------------------------
-- roblox team objects are rare in round based shooters; most games keep
-- the side on attributes or leaderstats. read every place it can live.
local TEAM_KEYS = { "Team", "TeamName", "TeamId", "team", "teamName", "TeamColor", "Side", "Faction" }

local function attribute_team(inst)
    if not inst then return nil end
    for _, key in ipairs(TEAM_KEYS) do
        local ok, value = pcall(function() return inst:GetAttribute(key) end)
        if ok and value ~= nil then
            return key .. ":" .. tostring(value)
        end
    end
    return nil
end

function S.team_of(player)
    if not player then return nil end

    local team = player.Team
    if team then return "team:" .. tostring(team.Name) end

    local from_player = attribute_team(player)
    if from_player then return from_player end

    local stats = player:FindFirstChild("leaderstats")
    if stats then
        for _, key in ipairs(TEAM_KEYS) do
            local value = stats:FindFirstChild(key)
            if value then return "ls:" .. key .. ":" .. tostring(value.Value) end
        end
    end

    local from_char = attribute_team(player.Character)
    if from_char then return from_char end

    return nil
end

function S.same_team(a, b)
    local ta, tb = S.team_of(a), S.team_of(b)
    if ta and tb then return ta == tb end
    return false
end
