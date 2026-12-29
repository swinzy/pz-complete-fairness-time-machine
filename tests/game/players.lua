-- Two real clients: joining, leaving, and an admin who applies sandbox options.
-- Usage: pz-dev test players.lua (needs a desktop, see the README of pz-dev)
local function minutes() return getGameTime():getMinutesPerDay() end
local function base() return getSandboxOptions():getDayLengthMinutes() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end
local function online(count) return getOnlinePlayers():size() == count end

return {
  clients = 2,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 4 players", wait = function() return online(1) and is(4 * base()) end },
    { on = "client1", name = "client1 has it", wait = function() return is(4 * base()) end },

    { on = "server", name = "client2 will be an admin",
      run = function() setDefaultRoleFor("defaultForNewUser", "admin") end },
    { on = "client2", name = "client2 joins", action = "start" },
    { on = "server", name = "2 of 4 players", timeout = 10,
      wait = function() return online(2) and is(2 * base()) end },
    { on = "client1", name = "client1 is faster", timeout = 5, wait = function() return is(2 * base()) end },
    { on = "client2", name = "client2 has it", timeout = 15, wait = function() return is(2 * base()) end },

    -- 30 minutes and quadratic: 2 of 4 players make it 4 times as long, 1 of 4 makes it 16 times.
    { on = "client2", name = "admin applies options",
      run = function()
        local options = getSandboxOptions()
        options:getOptionByName("DayLength"):setValue(2)
        options:getOptionByName("CompleteFairnessTimeMachine.Curve"):setValue(2)
        options:sendToServer()
      end },
    { on = "server", name = "server applies them", timeout = 10, wait = function() return is(120) end },
    { on = "client1", name = "client1 applies them", timeout = 10, wait = function() return is(120) end },
    { on = "client2", name = "client2 applies them", timeout = 10, wait = function() return is(120) end },

    { on = "client2", name = "client2 leaves", action = "stop" },
    { on = "server", name = "client2 still counts", timeout = 10,
      wait = function() return online(1) end,
      check = function(t)
        t.near(minutes(), 120, 0.01)
        return getTimestampMs()
      end },
    { on = "server", name = "slower after a minute", timeout = 80,
      wait = function() return is(480) end,
      check = function(t)
        local seconds = (getTimestampMs() - t.results["client2 still counts"]) / 1000
        t.ok(seconds >= 50, "slower after only " .. seconds .. " s")
        return seconds
      end },
    { on = "client1", name = "client1 is slower", timeout = 5, wait = function() return is(480) end },
  },
}
