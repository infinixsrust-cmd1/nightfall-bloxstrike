-- nightfall :: runtime wiring
local NF = getgenv().NF
local S, T = NF.S, NF.T
local conns = {}

local function track(conn)
    table.insert(conns, conn)
    return conn
end

NF.ui.activate("aim")
NF.ui.set_status("live", T.good)
NF.features.aim.install()

-- keys --------------------------------------------------------
-- e must be read even when the game marks it processed, otherwise a
-- key the game also binds (interact) never reaches us.
track(S.UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightShift then
        NF.ui.win.Visible = not NF.ui.win.Visible
    elseif input.KeyCode == Enum.KeyCode.E then
        NF.features.aim.set_held(true)
    end
end))

track(S.UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then
        NF.features.aim.set_held(false)
    end
end))

track(S.UserInputService.JumpRequest:Connect(function()
    local movement = NF.features.movement
    if movement and movement.cfg.infjump then
        local humanoid = S.lp.Character and S.lp.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

S.lp.Idled:Connect(function()
    local misc = NF.features.misc
    if misc and misc.cfg.antifk then
        S.VirtualUser:CaptureController()
        S.VirtualUser:ClickButton2(Vector2.new())
    end
end)

if S.set_fps_cap then
    pcall(S.set_fps_cap, 240)
end

-- loops -------------------------------------------------------
local fps, frames, frame_acc = 0, 0, 0
local hud_acc = 0

track(S.RunService.RenderStepped:Connect(function(dt)
    frames = frames + 1
    frame_acc = frame_acc + dt
    if frame_acc >= 0.5 then
        fps = math.floor(frames / frame_acc)
        frames, frame_acc = 0, 0
    end

    NF.features.aim.update(dt)
    NF.features.esp.update()
    NF.features.combat.update(dt)
end))

track(S.RunService.Heartbeat:Connect(function(dt)
    NF.features.movement.update()

    hud_acc = hud_acc + dt
    if hud_acc >= 0.5 then
        hud_acc = 0
        local ping = 0
        local ok, value = pcall(function()
            return S.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(value) == "number" then ping = math.floor(value) end

        if NF.features.guard then NF.features.guard.panic() end

        local targets = NF.features.esp.count()
        if targets == 0 and NF.features.aim.target() then targets = 1 end

        NF.ui.set_footer(string.format("fps %d   ping %d   targets %d", fps, ping, targets))
    end
end))

-- lifecycle ---------------------------------------------------
function NF.destroy()
    for _, conn in ipairs(conns) do
        pcall(function() conn:Disconnect() end)
    end
    conns = {}

    pcall(function() NF.features.movement.stop() end)
    pcall(function() NF.features.esp.clear_all() end)
    pcall(function() NF.features.combat.restore() end)
    pcall(function() NF.features.misc.restore() end)
    pcall(function() NF.features.aim.destroy() end)
    pcall(function() NF.ui.root:Destroy() end)

    getgenv().NF = nil
end
