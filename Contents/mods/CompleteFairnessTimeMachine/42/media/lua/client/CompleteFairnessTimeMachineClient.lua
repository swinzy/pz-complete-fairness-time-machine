-- Uses the day length that the server sends. In single player nothing is sent.
local minutes

Events.OnServerCommand.Add(function(module, command, args)
    if module == "CompleteFairnessTimeMachine" and command == "dayMinutes" then
        minutes = args.minutes
    end
end)

-- Every tick, because the game sets it back when the player joins and when
-- sandbox options are applied.
Events.OnTick.Add(function()
    if minutes and isClient() then
        getGameTime():setMinutesPerDay(minutes)
    end
end)
