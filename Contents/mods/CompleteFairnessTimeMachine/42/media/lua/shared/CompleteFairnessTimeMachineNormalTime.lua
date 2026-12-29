-- Reading, research, exercise, cooking and thawing take as long in real time as with
-- the server's own Day Length.

require "CompleteFairnessTimeMachine"
require "TimedActions/ISReadABook"
require "TimedActions/ISResearchRecipe"
require "TimedActions/ISFitnessAction"

-- 4: a day takes four times as long as set in Day Length.
local function getSlowdown()
    return 1 / CompleteFairnessTimeMachine.getCurrentSpeed()
end

---------------------------------------------------------------------------------------------------
-- Reading and research: the game takes the length from the day when they start.
---------------------------------------------------------------------------------------------------

local function useNormalDay(class)
    local getDuration = class.getDuration
    function class:getDuration()
        if getSlowdown() == 1 then return getDuration(self) end
        local time = getGameTime()
        local minutes = time:getMinutesPerDay()
        time:setMinutesPerDay(getSandboxOptions():getDayLengthMinutes())
        local duration = getDuration(self)
        time:setMinutesPerDay(minutes)
        return duration
    end
end

useNormalDay(ISReadABook)
useNormalDay(ISResearchRecipe)

---------------------------------------------------------------------------------------------------
-- Exercise: ends at a time of the game's clock, which moves here as needed.
---------------------------------------------------------------------------------------------------

local updateFitness = ISFitnessAction.update
function ISFitnessAction:update()
    local now = getGameTime():getCalender():getTimeInMillis()
    local elapsed = now - (self.normalTimeLast or now)
    self.normalTimeLast = now
    if elapsed > 0 then
        self.endMS = self.endMS - elapsed * (getSlowdown() - 1)
    end
    updateFitness(self)
end

---------------------------------------------------------------------------------------------------
-- Cooking: food cooks one step whenever the minute differs from its last one.
-- The server suppresses the steps of the slow clock and causes them at the
-- normal pace. The steps themselves stay the game's own, and so does its limit:
-- a server updates items, and so cooks a step, only every 5 real seconds.
---------------------------------------------------------------------------------------------------

local STEP_NOW = -1
-- Longer than any tick: the clock was changed, not running.
local JUMP_MINUTES = 30

local owedMinutes = 0
local lastHours

local function forEachItem(callback)
    local items = getCell():getProcessItems()
    for i = 0, items:size() - 1 do
        callback(items:get(i))
    end
end

local function suppressStep(item)
    if instanceof(item, "Food") and item:getLastCookMinute() ~= STEP_NOW then
        item:setLastCookMinute(getGameTime():getMinutes())
    end
end

local function causeStep(item)
    if instanceof(item, "Food") and item:getHeat() > 1.6 then
        item:setLastCookMinute(STEP_NOW)
    end
end

-- Moves the timers of ovens and microwaves on by normal minutes instead of
-- slow ones. The server and each client have their own.
local function adjustTimers(slowdown)
    local extraSeconds = 60 - 60 / slowdown
    local objects = getCell():getProcessIsoObjects()
    for i = 0, objects:size() - 1 do
        local stove = objects:get(i)
        if instanceof(stove, "IsoStove") and stove:Activated() and stove:getTimer() > 0 then
            local left = stove:getTimer() - stove:isRunningFor() - extraSeconds
            stove:setTimer(math.max(1, math.floor(left + 0.5)))
        end
    end
end

---------------------------------------------------------------------------------------------------
-- Thawing: whatever the game thaws by its slow clock, thaws that much more here.
-- Food that is still in a freezer without power follows the world's clock.
---------------------------------------------------------------------------------------------------

local function isThawing(food)
    if food:getFreezingTime() <= 0 or not food:isThawing() then return false end
    local container = food:getOutermostContainer()
    return not (container and container:isFreezer())
end

local function thawMore(food, before)
    local thawed = before - food:getFreezingTime()
    if thawed > 0 then
        food:setFreezingTime(food:getFreezingTime() - thawed * (getSlowdown() - 1))
    end
end

local function isLoaded(item)
    local container = item:getOutermostContainer()
    local owner = item:getWorldItem() or container and container:getParent()
    local square = owner and owner:getSquare()
    return square ~= nil and getCell():getGridSquare(square:getX(), square:getY(), square:getZ()) == square
end

-- Food -> its freezing time after the last look. The game stops updating some
-- food once it has the temperature of its container, so it is kept here.
local thawing = {}

local function updateThawing()
    local foods = {}
    local function collect(item)
        if instanceof(item, "Food") and isThawing(item) then foods[item] = true end
    end
    forEachItem(collect)
    local worldItems = getCell():getProcessWorldItems()
    for i = 0, worldItems:size() - 1 do collect(worldItems:get(i):getItem()) end
    for food in pairs(thawing) do
        if isLoaded(food) then foods[food] = true end
    end

    local before = thawing
    thawing = {}
    for food in pairs(foods) do
        if isThawing(food) then
            food:updateAge()
            if before[food] then thawMore(food, before[food]) end
        end
        if isThawing(food) then
            thawing[food] = food:getFreezingTime()
        else
            sendItemStats(food)
        end
    end
end

-- Clients are not told the freezing time. They work it out for the food that
-- the player looks at, when the inventory window calls this.
local function thawOnClient()
    local methods = __classmetatables[Food.class].__index
    local updateAge = methods.updateAge
    methods.updateAge = function(food, ...)
        if getSlowdown() == 1 or not isThawing(food) then return updateAge(food, ...) end
        local before = food:getFreezingTime()
        updateAge(food, ...)
        thawMore(food, before)
    end
end
Events.OnGameStart.Add(function()
    if isClient() then thawOnClient() end
end)

---------------------------------------------------------------------------------------------------
-- The clock for all of this
---------------------------------------------------------------------------------------------------

-- Comes after the clock moved and before the items are updated.
Events.EveryOneMinute.Add(function()
    if isServer() and getSlowdown() ~= 1 then forEachItem(suppressStep) end
end)

Events.OnTick.Add(function()
    if not isClient() and not isServer() then return end
    local hours = getGameTime():getWorldAgeHours()
    local minutes = (hours - (lastHours or hours)) * 60
    lastHours = hours
    local slowdown = getSlowdown()
    if slowdown == 1 then
        owedMinutes = 0
        thawing = {}
        return
    end
    if minutes <= 0 or minutes > JUMP_MINUTES then return end
    owedMinutes = owedMinutes + minutes * slowdown
    if owedMinutes < 1 then return end
    owedMinutes = owedMinutes - 1
    if isServer() then
        forEachItem(causeStep)
        updateThawing()
    end
    adjustTimers(slowdown)
end)
