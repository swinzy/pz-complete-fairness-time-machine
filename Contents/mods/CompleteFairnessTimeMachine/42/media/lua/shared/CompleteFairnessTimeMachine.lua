-- The rules, and what other mods can use. Only getCurrentSpeed needs the game.
CompleteFairnessTimeMachine = {}

CompleteFairnessTimeMachine.CURVE_LINEAR = 1
CompleteFairnessTimeMachine.CURVE_QUADRATIC = 2
CompleteFairnessTimeMachine.CURVE_CUBIC = 3
CompleteFairnessTimeMachine.CURVE_EXPONENTIAL = 4

-- For other mods: how fast the clock runs now. 1 is the speed that the server's
-- Day Length gives, 0.25 a quarter of it. The same on the server and on clients,
-- and always 1 in single player. Something that lasts `t` in real time because
-- of getMinutesPerDay() has its normal length with `t * getCurrentSpeed()`.
function CompleteFairnessTimeMachine.getCurrentSpeed()
    if not isClient() and not isServer() then return 1 end
    return getSandboxOptions():getDayLengthMinutes() / getGameTime():getMinutesPerDay()
end

-- The range of the game's normal Day Length settings.
local DAY_MINUTES_MIN = 15
local DAY_MINUTES_MAX = 24 * 60

function CompleteFairnessTimeMachine.calculateSpeed(players, fullSpeedPlayers, curve, allowFaster)
    if players > fullSpeedPlayers and not allowFaster then return 1 end
    if curve == CompleteFairnessTimeMachine.CURVE_EXPONENTIAL then return 2 ^ (players - fullSpeedPlayers) end
    local share = players / fullSpeedPlayers
    if curve == CompleteFairnessTimeMachine.CURVE_QUADRATIC then return share ^ 2 end
    if curve == CompleteFairnessTimeMachine.CURVE_CUBIC then return share ^ 3 end
    return share
end

-- The debug settings of Day Length are below the minimum: they stay reachable.
function CompleteFairnessTimeMachine.calculateDayMinutes(baseMinutes, speed)
    if speed <= 0 then return DAY_MINUTES_MAX end
    local shortest = math.min(DAY_MINUTES_MIN, baseMinutes)
    return math.max(shortest, math.min(DAY_MINUTES_MAX, baseMinutes / speed))
end

-- More players count at once, fewer only after `delay` ms, so that a bad
-- connection does not make the speed jump back and forth. The result is the
-- highest number of players that were online together during the delay.
function CompleteFairnessTimeMachine.newCounter(delay)
    local counter = { players = 0 }

    function counter:update(online, now)
        if online >= self.players then
            self.players = online
            self.fewerSince = nil
        -- The second test keeps this going if the system clock is set back.
        elseif not self.fewerSince or now < self.fewerSince then
            self.fewerSince = now
            self.highest = online
        else
            self.highest = math.max(self.highest, online)
            if now - self.fewerSince >= delay then
                self.players = self.highest
                self.fewerSince = nil
            end
        end
        return self.players
    end

    return counter
end
