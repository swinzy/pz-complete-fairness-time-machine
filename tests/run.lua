-- Tests of the rules. Usage: lua tests/run.lua
local root = arg[0]:gsub("tests/run%.lua$", "")
dofile((root == "" and "./" or root) .. "Contents/mods/CompleteFairnessTimeMachine/42/media/lua/shared/CompleteFairnessTimeMachine.lua")
local T = CompleteFairnessTimeMachine

local count = 0
local function near(actual, expected, text)
    count = count + 1
    if math.abs(actual - expected) > 1e-9 then
        error(string.format("%s: expected %s, got %s", text, expected, actual), 2)
    end
end
local function day(players, full, curve, faster, base)
    return T.calculateDayMinutes(base or 90, T.calculateSpeed(players, full, curve, faster))
end

for players, minutes in pairs({ 360, 180, 120, 90, 90, 90 }) do
    near(day(players, 4, T.CURVE_LINEAR, false), minutes, "linear, players " .. players)
end
near(T.calculateSpeed(2, 4, T.CURVE_QUADRATIC, false), 1 / 4, "quadratic")
near(T.calculateSpeed(2, 4, T.CURVE_CUBIC, false), 1 / 8, "cubic")
near(T.calculateSpeed(2, 4, T.CURVE_EXPONENTIAL, false), 1 / 4, "exponential")
for curve = 1, 4 do
    near(T.calculateSpeed(4, 4, curve, true), 1, "full speed")
    near(T.calculateSpeed(9, 4, curve, false), 1, "not faster")
    near(day(0, 100, curve, false), 1440, "nobody online")
end
near(T.calculateSpeed(6, 4, T.CURVE_LINEAR, true), 1.5, "linear, faster")
near(T.calculateSpeed(6, 4, T.CURVE_EXPONENTIAL, true), 4, "exponential, faster")
near(day(1, 4, T.CURVE_CUBIC, false), 1440, "longest day")
near(day(10, 4, T.CURVE_EXPONENTIAL, true), 15, "shortest day")
near(day(4, 4, T.CURVE_LINEAR, false, 1), 1, "debug day length")
near(day(1, 4, T.CURVE_LINEAR, false, 1440), 1440, "base is the longest day")

local multiplayer, minutesPerDay = false, 360
function isClient() return multiplayer end
function isServer() return false end
function getGameTime() return { getMinutesPerDay = function() return minutesPerDay end } end
function getSandboxOptions() return { getDayLengthMinutes = function() return 90 end } end
near(T.getCurrentSpeed(), 1, "current speed in single player")
multiplayer = true
near(T.getCurrentSpeed(), 0.25, "current speed")

local c = T.newCounter(60)
near(c:update(0, 0), 0, "empty")
near(c:update(1, 1), 1, "first joins")
near(c:update(3, 2), 3, "joining counts at once")
near(c:update(2, 10), 3, "leaving waits")
near(c:update(2, 69), 3, "still waits")
near(c:update(3, 69.5), 3, "comes back")
near(c:update(2, 71), 3, "waits again from the start")
near(c:update(2, 130), 3, "not yet")
near(c:update(2, 131), 2, "gone")
near(c:update(0, 140), 2, "two leave")
near(c:update(1, 150), 2, "one comes back")
near(c:update(0, 160), 2, "and leaves")
near(c:update(0, 200), 1, "highest during the delay")
near(c:update(0, 201), 1, "last one waits")
near(c:update(0, 261), 0, "empty again")
near(c:update(5, 262), 5, "all join")
near(c:update(1, 300), 5, "leaving")
near(c:update(1, 100), 5, "clock set back")
near(c:update(1, 160), 1, "delay from the new time")

print(count .. " checks passed")
