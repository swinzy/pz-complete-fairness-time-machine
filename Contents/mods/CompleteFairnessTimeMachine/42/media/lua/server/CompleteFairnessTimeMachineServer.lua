-- The server decides how long a day is and tells the clients.
-- This folder is also loaded by clients and in single player.
if not isServer() then return end

require "CompleteFairnessTimeMachine"

local LEAVE_DELAY_MS = 60 * 1000
local RESEND_MS = 10 * 1000

local counter = CompleteFairnessTimeMachine.newCounter(LEAVE_DELAY_MS)
local lastMinutes, lastOnline, lastSent

-- The same rule as the game's own for fast forward.
local function isEveryoneAsleep(online)
    if not getServerOptions():getBoolean("SleepAllowed") then return false end
    local alive = 0
    for i = 0, online:size() - 1 do
        local player = online:get(i)
        if player:isAlive() then
            if not player:isAsleep() then return false end
            alive = alive + 1
        end
    end
    return alive > 0
end

local function getDayMinutes(online, players)
    local base = getSandboxOptions():getDayLengthMinutes()
    -- In fast forward the clock runs equally fast for every day length, but the
    -- game takes larger steps for longer days. The normal length avoids that.
    if isEveryoneAsleep(online) then return base end
    local options = SandboxVars.CompleteFairnessTimeMachine
    local speed = CompleteFairnessTimeMachine.calculateSpeed(players, options.FullSpeedPlayers, options.Curve, options.AllowFaster)
    return CompleteFairnessTimeMachine.calculateDayMinutes(base, speed)
end

-- Also runs while the game is paused because nobody is online.
local function onTick()
    local now = getTimestampMs()
    local online = getOnlinePlayers()
    local players = counter:update(online:size(), now)
    local minutes = getDayMinutes(online, players)

    -- Every time, because the game sets it back when sandbox options are applied.
    getGameTime():setMinutesPerDay(minutes)

    if minutes ~= lastMinutes then
        print(string.format("[CompleteFairnessTimeMachine] players: %d, minutes per day: %.1f", players, minutes))
    end
    -- Repeated, so that a client that was still loading gets it too.
    if minutes ~= lastMinutes or online:size() ~= lastOnline
        or now - lastSent >= RESEND_MS or now < lastSent then
        sendServerCommand("CompleteFairnessTimeMachine", "dayMinutes", { minutes = minutes })
        lastMinutes, lastOnline, lastSent = minutes, online:size(), now
    end
end

Events.OnServerStarted.Add(function()
    Events.OnTickEvenPaused.Add(onTick)
end)
