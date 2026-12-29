-- One real client: food thaws in the normal time, on both sides.
-- Usage: pz-dev test thawing.lua (needs a desktop, see the README of pz-dev)

local function minutes() return getGameTime():getMinutesPerDay() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end

local MEASURE_MS = 40 * 1000
-- Thawing takes 90 minutes of the game's clock.
local NORMAL_PER_MS = 100 / (90 * 60000 * 90 / 1440)

local function getFood(player, name) return player:getInventory():getFirstTypeRecurse("Base." .. name) end
local function look(player)
  local steak, icecream = getFood(player, "Steak"), getFood(player, "Icecream")
  if isClient() then steak:updateAge() icecream:updateAge() end
  return { time = getTimestampMs(), steak = steak:getFreezingTime(), icecream = icecream:getFreezingTime() }
end
local function compare(t, first, last)
  local expected = (last.time - first.time) * NORMAL_PER_MS
  t.near(first.steak - last.steak, expected, expected * 0.3, "steak")
  t.near(first.icecream - last.icecream, expected, expected * 0.3, "ice cream")
end

return {
  clients = 1,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 4 players",
      wait = function() return getOnlinePlayers():size() == 1 and is(360) end },
    { on = "client1", name = "client1 has it", wait = function() return is(360) end },
    { on = "server", name = "frozen food for client1",
      run = function()
        local inventory = getOnlinePlayers():get(0):getInventory()
        for _, name in ipairs({ "Steak", "Icecream" }) do
          local food = inventory:AddItem("Base." .. name)
          food:setCanBeFrozen(true)
          food:setFreezingTime(100)
          food:updateAge()
          sendAddItemToContainer(inventory, food)
        end
      end },
    -- The first look of the mod is not counted yet.
    { on = "client1", name = "client1 has the food", timeout = 20,
      wait = function(t)
        if not getFood(getPlayer(), "Icecream") then return false end
        t.data.start = t.data.start or getTimestampMs()
        return getTimestampMs() - t.data.start > 6000
      end,
      check = function(t)
        t.ok(getFood(getPlayer(), "Steak"):isFrozen())
        return look(getPlayer())
      end },
    { on = "server", name = "first look", run = function() return look(getOnlinePlayers():get(0)) end },
    { on = "server", name = "thaws in the normal time", timeout = 60, exceptions = "fail",
      wait = function(t) return getTimestampMs() - t.results["first look"].time > MEASURE_MS end,
      check = function(t)
        local last = look(getOnlinePlayers():get(0))
        compare(t, t.results["first look"], last)
        return last
      end },
    { on = "client1", name = "client1 sees the same", exceptions = "fail",
      check = function(t)
        local last = look(getPlayer())
        compare(t, t.results["client1 has the food"], last)
        t.near(last.steak, t.results["thaws in the normal time"].steak, 4, "both sides")
        return last
      end },
    { on = "server", name = "nearly thawed", timeout = 20, exceptions = "fail",
      run = function() getFood(getOnlinePlayers():get(0), "Steak"):setFreezingTime(1) end,
      wait = function() return not getFood(getOnlinePlayers():get(0), "Steak"):isFrozen() end },
    { on = "client1", name = "thawed for client1 too", wait = function() return not getFood(getPlayer(), "Steak"):isFrozen() end },
  },
}
