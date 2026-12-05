--[[
    NIGHTFALL · loader
    target: bloxstrike (place 114234929420007 · universe 7633926880)

    usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/infinixsrust-cmd1/nightfall-bloxstrike/main/src/init.lua"))()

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

-- errors land on screen, not in a console nobody opens
local function report(msg)
    pcall(function()
        local services = game:GetService("CoreGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "nightfall_error"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 2147483647
        local ok = pcall(function() gui.Parent = gethui and gethui() or services end)
        if not ok then gui.Parent = services end

        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 560, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.Position = UDim2.new(0.5, -280, 0, 24)
        box.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
        box.BorderSizePixel = 0
        box.Parent = gui

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 92, 108)
        stroke.Thickness = 1
        stroke.Parent = box

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.PaddingTop = UDim.new(0, 10)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.Parent = box

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 0)
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.BackgroundTransparency = 1
        label.Text = "nightfall · " .. tostring(msg)
        label.TextColor3 = Color3.fromRGB(255, 150, 160)
        label.TextSize = 12
        label.Font = Enum.Font.Code
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.Parent = box
    end)
    error("nightfall: " .. tostring(msg), 0)
end

-- orphaned gui from an earlier build that never cleaned up
pcall(function()
    for _, name in ipairs({ "nightfall", "nightfall_error" }) do
        for _, host in ipairs({ game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui") }) do
            local found = host and host:FindFirstChild(name)
            if found then found:Destroy() end
        end
    end
end)

if genv.NF and genv.NF.destroy then
    pcall(genv.NF.destroy)
end

if BASE:find("__NF_") then
    report("repo tokens not set - run publish.ps1 first")
end

local NF = {
    version = "1.1.0",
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
        report("fetch failed -> " .. path)
    end
    return body
end

for _, path in ipairs(MODULES) do
    local body = fetch(path)

    local chunk, compile_err = loadstring(body, "nightfall:" .. path)
    if not chunk then
        report("compile failed -> " .. path .. "\n" .. tostring(compile_err))
    end

    local ok, run_err = pcall(chunk)
    if not ok then
        report("runtime failed -> " .. path .. "\n" .. tostring(run_err))
    end
end

if NF.ui.notify then
    NF.ui.notify("nightfall " .. NF.version .. " · " .. NF.game, NF.T.sodium)
end
