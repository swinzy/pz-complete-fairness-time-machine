# Complete Fairness Time Machine

<p align="center">
  <a href="README.zh-CN.md">简体中文</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Complete Fairness Time Machine" width="240">
</p>

## The fewer players are online, the slower the in-game time passes.

A Project Zomboid mod for multiplayer servers (Build 42, 42.23.0 or newer), so that the world does not run ahead of friends who are away. The server and every player need it. In single player it does nothing.

With the default settings and a Day Length of 90 minutes:

| Online | Speed | A day takes |
|---|---|---|
| 1 | 25% | 6 hours |
| 2 | 50% | 3 hours |
| 3 | 75% | 2 hours |
| 4 or more | 100% | 90 minutes |

## Sandbox options

- **Players for 100% speed** (default 4): with this many players, a day takes as long as set in Day Length.
- **Curve** (default linear), with x = players online / players for 100%:
  - linear: x
  - quadratic: x²
  - cubic: x³
  - exponential: each missing player halves the speed
- **Allow more than 100%** (default off): the curve goes on when more players are online.

A day always takes between 15 minutes and 24 hours.

## Good to know

- Everything that follows the clock slows down too: hunger, thirst, crops, food rot, fuel of generators and fires.
- Reading, researching recipes, exercise, cooking (with the timers of ovens and microwaves) and thawing do not: they take as long in real time as with the server's own Day Length. So they take less in-game time while the clock is slow.
- Freezing, and food in a freezer without power, follow the slow clock.
- A player who joins counts at once. One who leaves counts for another minute, so that a bad connection does not change the speed.
- While everyone sleeps, the game's fast forward is as fast as without the mod.

## For other mods

`CompleteFairnessTimeMachine.getCurrentSpeed()` returns how fast the clock runs now, on the server and on clients: 1 is the server's own Day Length, 0.25 a quarter of that speed. Ask for it each time you need it, because it changes when players join, leave or sleep.

An action whose length comes from `getGameTime():getMinutesPerDay()` gets longer in real time when the clock is slow. To keep its normal length:

```lua
local speed = CompleteFairnessTimeMachine and CompleteFairnessTimeMachine.getCurrentSpeed() or 1
local normalMinutesPerDay = getGameTime():getMinutesPerDay() * speed
```

## Development

- `lua tests/run.lua` tests the rules alone.
- `tests/game` holds tests in the real game for [pz-dev](https://github.com/swinzy/pzdev-cli). `server.lua` needs no client, the others need a desktop.

Licence: [MIT](LICENSE) for the code and the texts. The logo, poster and icon are not: see [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md).
