-- One real client: the value on both sides, and the clock.
-- Usage: pz-dev test clock.lua (needs a desktop, see the README of pz-dev)
local CLOCK_MS = 20 * 1000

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
local function checkClock(t)
  t.near(t.data.gained / t.data.expected, 1, 0.15, "speed of the clock")
  return { gained = t.data.gained, expected = t.data.expected }
end

return {
  clients = 1,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 2 players", run = function() setPlayers(2) end,
      wait = function() return getOnlinePlayers():size() == 1 and is(2 * base()) end,
      check = function(t) t.near(CompleteFairnessTimeMachine.getCurrentSpeed(), 0.5, 0.001) end },
    { on = "client1", name = "client1 has it", wait = function() return is(2 * base()) end,
      check = function(t) t.near(CompleteFairnessTimeMachine.getCurrentSpeed(), 0.5, 0.001) end },
    { on = "server", name = "clock of the server", timeout = 40, wait = measure, check = checkClock },
    { on = "client1", name = "clock of client1", timeout = 40, wait = measure, check = checkClock },

    { on = "client1", name = "client1 set back by the game",
      run = function() getSandboxOptions():applySettings() return is(base()) end,
      wait = function() return is(2 * base()) end },

  },
}
