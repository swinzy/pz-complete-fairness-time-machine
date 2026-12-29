-- One real client: reading takes the normal time, also when the speed changes.
-- Usage: pz-dev test reading.lua (needs a desktop, see the README of pz-dev)

local function minutes() return getGameTime():getMinutesPerDay() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end
local function setPlayers(count) SandboxVars.CompleteFairnessTimeMachine.FullSpeedPlayers = count end
local function book() return getPlayer():getInventory():getFirstTypeRecurse("Base.ComicBook") end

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
    { on = "server", name = "a comic for client1",
      run = function()
        local inventory = getOnlinePlayers():get(0):getInventory()
        sendAddItemToContainer(inventory, inventory:AddItem("Base.ComicBook"))
      end },
    { on = "client1", name = "starts to read",
      wait = function(t)
        if not book() then return false end
        if not t.data.action then
          t.data.action = ISReadABook:new(getPlayer(), book())
          ISTimedActionQueue.add(t.data.action)
        end
        return t.data.action.action and t.data.action:getJobDelta() > 0.1
      end,
      check = function(t)
        t.ok(is(120), "the slow day is back")
        return { start = getTimestampMs(), ticks = t.data.action.maxTime }
      end },
    { on = "client1", name = "research takes the normal time",
      check = function(t)
        -- 5 minutes: 150 ticks with a day of 30 minutes, 600 with one of 120, before traits.
        local ticks = ISResearchRecipe:new(getPlayer(), book()).maxTime
        t.near(ticks, 150, 80)
        return ticks
      end },
    { on = "server", name = "speed doubles", run = function() setPlayers(2) end,
      wait = function() return is(60) end },
    { on = "client1", name = "still reads", wait = function() return is(60) end,
      check = function(t) t.ok(ISTimedActionQueue.isPlayerDoingAction(getPlayer()), "reading stopped") end },
    -- 10 minutes of a day of 30 minutes are 12.5 s, 50 s with the slow day.
    { on = "client1", name = "finishes after the normal time", timeout = 90, exceptions = "fail",
      wait = function() return not ISTimedActionQueue.isPlayerDoingAction(getPlayer()) end,
      check = function(t)
        local seconds = (getTimestampMs() - t.results["starts to read"].start) / 1000
        t.near(seconds, 11.5, 5)
        return seconds
      end },
  },
}
