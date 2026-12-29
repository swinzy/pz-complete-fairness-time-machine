-- A real server without clients: the settings, the clock and the repair.
-- Usage: pz-dev test server.lua
local function minutes() return getGameTime():getMinutesPerDay() end

return {
  clients = 0,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "options",
      check = function(t)
        t.equal(SandboxVars.CompleteFairnessTimeMachine.FullSpeedPlayers, 4)
        t.equal(SandboxVars.CompleteFairnessTimeMachine.Curve, 1)
        t.equal(SandboxVars.CompleteFairnessTimeMachine.AllowFaster, false)
        return { base = getSandboxOptions():getDayLengthMinutes(), minutes = minutes() }
      end },
    { on = "server", name = "nobody online", exceptions = "fail",
      wait = function() return minutes() == 1440 end },
    { on = "server", name = "set back by the game", exceptions = "fail",
      run = function() getSandboxOptions():applySettings() return minutes() end },
    { on = "server", name = "repaired", exceptions = "fail",
      wait = function() return minutes() == 1440 end,
      check = function(t)
        t.equal(t.results["set back by the game"], getSandboxOptions():getDayLengthMinutes())
      end },
  },
}
