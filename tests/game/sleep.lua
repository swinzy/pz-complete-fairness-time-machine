-- One real client: while everyone sleeps, the day has its normal length.
-- Usage: pz-dev test sleep.lua (needs a desktop, see the README of pz-dev)
local CLOCK_MS = 5 * 1000

local function minutes() return getGameTime():getMinutesPerDay() end
local function base() return getSandboxOptions():getDayLengthMinutes() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end
local function setPlayers(count) SandboxVars.CompleteFairnessTimeMachine.FullSpeedPlayers = count end

-- Hours that the clock gained in CLOCK_MS, against what the day length gives.
local function measure(t)
  local now, hours = getTimestampMs(), getGameTime():getWorldAgeHours()
  t.data.start = t.data.start or now
  t.data.hours = t.data.hours or hours
  if now - t.data.start < CLOCK_MS then return false end
  t.data.gained = hours - t.data.hours
  t.data.expected = (now - t.data.start) / 60000 / minutes() * 24
  return true
end
return {
  clients = 1,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 2 players", run = function() setPlayers(2) end,
      wait = function() return getOnlinePlayers():size() == 1 and is(2 * base()) end },
    { on = "client1", name = "client1 has it", wait = function() return is(2 * base()) end },
    { on = "server", name = "allow sleep",
      run = function() getServerOptions():getOptionByName("SleepAllowed"):setValue(true) end },
    -- The client sends its own state to the server, so it has to fall asleep itself.
    { on = "client1", name = "falls asleep",
      run = function()
        local player = getPlayer()
        player:getStats():set(CharacterStat.FATIGUE, 1)
        player:setForceWakeUpTime((getGameTime():getTimeOfDay() + 16) % 24)
        player:setAsleepTime(0)
        player:setAsleep(true)
      end,
      wait = function() return is(base()) end },
    -- The game's own fast forward: FastForwardMultiplier / 30 * the length of a day.
    { on = "server", name = "clock while asleep", timeout = 20,
      wait = function(t) return is(base()) and measure(t) end,
      check = function(t)
        local times = t.data.gained / t.data.expected
        local normal = getServerOptions():getOptionByName("FastForwardMultiplier"):getValue() * base() / 30
        t.ok(getOnlinePlayers():get(0):isAsleep(), "woke up too early")
        t.near(times, normal, normal * 0.2)
        return { times = times, normal = normal }
      end },
    { on = "client1", name = "still the normal day", check = function(t) t.near(minutes(), base(), 0.01) end },
    { on = "client1", name = "wakes up", run = function() getPlayer():setAsleep(false) end,
      wait = function() return is(2 * base()) end },
    { on = "server", name = "server is slow again", wait = function() return is(2 * base()) end },
  },
}
