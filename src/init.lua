--[[
    NIGHTFALL В· loader
    target: bloxstrike (place 114234929420007 В· universe 7633926880)

    usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/infinixsrust-cmd1/nightfall-bloxstrike/main/src/init.lua"))()

    the loader paints its own boot panel, so a dead load is visible
    on screen instead of buried in a console nobody opens.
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
    "features/guard.lua",
    "boot.lua",
}

local genv = (typeof(getgenv) == "function" and getgenv()) or _G

local function host_gui()
    local parent = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    if typeof(gethui) == "function" then
        local ok, folder = pcall(gethui)
        if ok and folder then parent = folder end
    end
    return parent
end

-- boot panel --------------------------------------------------
local boot = { lines = 0 }

local function boot_panel(text, color)
    pcall(function()
        if not boot.gui then
            local gui = Instance.new("ScreenGui")
            gui.Name = "nightfall_boot"
            gui.ResetOnSpawn = false
            gui.IgnoreGuiInset = true
            gui.DisplayOrder = 2147483647
            gui.Parent = host_gui()

            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 460, 0, 0)
            frame.AutomaticSize = Enum.AutomaticSize.Y
            frame.Position = UDim2.new(0.5, -230, 0, 18)
            frame.BackgroundColor3 = Color3.fromRGB(10, 13, 17)
            frame.BorderSizePixel = 0
            frame.Parent = gui

            local stroke = Instance.new("UIStroke")
            stroke.Color = Color3.fromRGB(232, 212, 77)
            stroke.Thickness = 1
            stroke.Parent = frame

            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 12)
            pad.PaddingRight = UDim.new(0, 12)
            pad.PaddingTop = UDim.new(0, 8)
            pad.PaddingBottom = UDim.new(0, 8)
            pad.Parent = frame

            local list = Instance.new("UIListLayout")
            list.Padding = UDim.new(0, 2)
            list.SortOrder = Enum.SortOrder.LayoutOrder
            list.Parent = frame

            boot.gui = gui
            boot.frame = frame
        end

        boot.lines = boot.lines + 1

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 13)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = color or Color3.fromRGB(150, 162, 175)
        label.TextSize = 12
        label.Font = Enum.Font.Code
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.LayoutOrder = boot.lines
        label.Parent = boot.frame
    end)
end

local function boot_close(delay)
    task.delay(delay or 0, function()
        pcall(function()
            if boot.gui then
                local tween = game:GetService("TweenService")
                tween:Create(boot.frame, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
                for _, child in ipairs(boot.frame:GetChildren()) do
                    if child:IsA("TextLabel") then
                        tween:Create(child, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
                    end
                end
                task.wait(0.4)
                boot.gui:Destroy()
                boot.gui = nil
            end
        end)
    end)
end

local function report(msg)
    boot_panel("FAIL  " .. tostring(msg), Color3.fromRGB(255, 120, 130))
    error("nightfall: " .. tostring(msg), 0)
end

-- clean slate -------------------------------------------------
pcall(function()
    local player_gui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    for _, name in ipairs({ "nightfall", "nightfall_error", "nightfall_boot" }) do
        for _, host in ipairs({ game:GetService("CoreGui"), player_gui }) do
            local found = host and host:FindFirstChild(name)
            if found then found:Destroy() end
        end
    end
end)

if genv.NF and genv.NF.destroy then
    pcall(genv.NF.destroy)
end

if BASE:find("__NF_") then
    report("repo tokens not set")
end

local NF = {
    version = "1.4.0",
    game = "bloxstrike",
    place = 114234929420007,
    base = BASE,
    modules = MODULES,
    features = {},
    ui = {},
    cfg = {},
}

genv.NF = NF

-- environment line so the first screenshot already answers questions
boot_panel("[nightfall " .. NF.version .. "]", NF and Color3.fromRGB(232, 212, 77))
boot_panel("executor  " .. tostring((typeof(identifyexecutor) == "function" and identifyexecutor()) or "unknown"))
boot_panel("drawing   " .. tostring(typeof(Drawing) ~= "nil") ..
    "   hooks " .. tostring(typeof(hookmetamethod) == "function") ..
    "   files " .. tostring(typeof(writefile) == "function"))

local function fetch(path)
    local ok, body = pcall(game.HttpGet, game, BASE .. path)
    if not ok or type(body) ~= "string" or #body == 0 then
        report("fetch failed -> " .. path)
    end
    return body
end

for _, path in ipairs(MODULES) do
    local body = fetch(path)
    boot_panel("ok    " .. path)

    local chunk, compile_err = loadstring(body, "nightfall:" .. path)
    if not chunk then
        report("compile failed -> " .. path .. " :: " .. tostring(compile_err))
    end

    local ok, run_err = pcall(chunk)
    if not ok then
        report("runtime failed -> " .. path .. " :: " .. tostring(run_err))
    end
end

if NF.ui.root and not NF.ui.root.Parent then
    NF.ui.root.Parent = host_gui()
end

boot_panel("ready   menu on Insert В· aim on E", Color3.fromRGB(118, 226, 158))
boot_close(4)

if NF.ui.notify then
    NF.ui.notify("nightfall " .. NF.version .. " В· " .. NF.game, NF.T.sodium)
end
