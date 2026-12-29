-- One real client: food cooks and an oven's timer runs in the normal time.
-- Usage: pz-dev test cooking.lua (needs a desktop, see the README of pz-dev)

local MEASURE_MS = 30 * 1000

local function minutes() return getGameTime():getMinutesPerDay() end
local function is(expected) return math.abs(minutes() - expected) < 0.01 end

local function findStove(x, y, z)
  local function at(sx, sy, sz)
    local square = getCell():getGridSquare(sx, sy, sz)
    if not square then return end
    for i = 0, square:getObjects():size() - 1 do
      local object = square:getObjects():get(i)
      if instanceof(object, "IsoStove") and object:getContainer() and not object:isMicrowave() then return object end
    end
  end
  if z then return at(x, y, z) end
  local player = getOnlinePlayers():get(0)
  local px, py = math.floor(player:getX()), math.floor(player:getY())
  for sx = px - 60, px + 60 do
    for sy = py - 60, py + 60 do
      local stove = at(sx, sy, 0) or at(sx, sy, 1)
      if stove and stove:getContainer():isPowered() then return stove end
    end
  end
end
local function getStove(t)
  local r = t.results["steak in an oven"]
  return findStove(r.x, r.y, r.z)
end
local function getSteak(t) return getStove(t):getContainer():getFirstTypeRecurse("Base.Steak") end

return {
  clients = 1,
  mods = { "../../Contents/mods/CompleteFairnessTimeMachine" },
  steps = {
    { on = "server", name = "1 of 4 players",
      wait = function() return getOnlinePlayers():size() == 1 and is(360) end },
    { on = "client1", name = "client1 has it", wait = function() return is(360) end },
    { on = "server", name = "steak in an oven",
      wait = function(t) t.data.stove = findStove() return t.data.stove end,
      check = function(t)
        local stove = t.data.stove
        local container = stove:getContainer()
        local steak = container:AddItem("Base.Steak")
        steak:setMinutesToCook(1000)
        steak:setMinutesToBurn(2000)
        sendAddItemToContainer(container, steak)
        stove:setMaxTemperature(200)
        stove:setTimer(0)
        if not stove:Activated() then stove:Toggle() end
        return { x = stove:getX(), y = stove:getY(), z = stove:getZ() }
      end },
    { on = "client1", name = "client1 goes there",
      run = function(t)
        local r, player = t.results["steak in an oven"], getPlayer()
        player:setX(r.x + 0.5) player:setY(r.y + 1.5) player:setZ(r.z)
        player:setLastX(r.x + 0.5) player:setLastY(r.y + 1.5) player:setLastZ(r.z)
      end,
      wait = function(t) return getStove(t) end },
    -- 4 minutes of a day of 90 minutes are 15 s, 60 s with the slow day.
    { on = "server", name = "timer for 4 minutes",
      run = function(t)
        local stove = getStove(t)
        stove:setTimer(240)
        stove:sync()
      end },
    { on = "client1", name = "client1 has the timer", timeout = 5,
      wait = function(t) local stove = getStove(t) return stove and stove:getTimer() > 0 end },
    { on = "server", name = "timer ends after the normal time", timeout = 70, exceptions = "fail",
      wait = function(t)
        t.data.start = t.data.start or getTimestampMs()
        return getStove(t):getTimer() <= 0
      end,
      check = function(t)
        local seconds = (getTimestampMs() - t.data.start) / 1000
        t.near(seconds, 15, 4)
        t.ok(getStove(t):Activated(), "an oven stays on")
        return seconds
      end },
    { on = "client1", name = "timer of client1 has ended too", timeout = 5,
      wait = function(t) return getStove(t):getTimer() <= 0 end },
    { on = "server", name = "hot", timeout = 60,
      wait = function(t) return getSteak(t):getHeat() > 2.95 end },
    -- One minute of a day of 90 minutes is 3.75 s, but the server updates items
    -- only every 5 s. With the slow day it would be 15 s.
    { on = "server", name = "cooks in the normal time", timeout = 50, exceptions = "fail",
      wait = function(t)
        local steak, now = getSteak(t), getTimestampMs()
        t.data.start = t.data.start or now
        t.data.cooked = t.data.cooked or steak:getCookingTime()
        t.data.elapsed = now - t.data.start
        return t.data.elapsed >= MEASURE_MS
      end,
      check = function(t)
        local steak = getSteak(t)
        local steps = (steak:getCookingTime() - t.data.cooked) / (steak:getHeat() / 1.5)
        t.near(steps, t.data.elapsed / 5000, 1.5)
        return steps
      end },
    { on = "server", name = "is done, not burnt",
      run = function(t)
        local steak = getSteak(t)
        steak:setMinutesToCook(steak:getCookingTime() + 1)
      end,
      timeout = 12, wait = function(t) return getSteak(t):isCooked() end,
      check = function(t) t.ok(not getSteak(t):isBurnt()) end },
  },
}
