-- One real client: exercise takes the normal time.
-- Usage: pz-dev test exercise.lua (needs a desktop, see the README of pz-dev)

local function minutes() return getGameTime():getMinutesPerDay() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end

return {
  clients = 1,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 4 players, short days",
      run = function() getSandboxOptions():getOptionByName("DayLength"):setValue(2) end,
      wait = function() return getOnlinePlayers():size() == 1 and is(120) end },
    -- The client needs the same base, as after an admin's Apply.
    { on = "client1", name = "client1 has it",
      run = function() getSandboxOptions():getOptionByName("DayLength"):setValue(2) end,
      wait = function() return is(120) end },
    -- 10 minutes of a day of 30 minutes are 12.5 s, 50 s with the slow day.
    { on = "client1", name = "exercises for the normal time", timeout = 90, exceptions = "fail",
      run = function(t)
        local data = FitnessExercises.exercisesType.squats
        t.data.action = ISFitnessAction:new(getPlayer(), "squats", 10, data, data.type)
        ISTimedActionQueue.add(t.data.action)
      end,
      wait = function(t)
        if not t.data.action.normalTimeLast then return false end
        t.data.start = t.data.start or getTimestampMs()
        return not ISTimedActionQueue.isPlayerDoingAction(getPlayer())
      end,
      check = function(t)
        local seconds = (getTimestampMs() - t.data.start) / 1000
        t.near(seconds, 12.5, 7)
        return seconds
      end },
  },
}
