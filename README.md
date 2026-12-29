# Complete Fairness Time Machine

<p align="center">
  <a href="README.zh-CN.md">简体中文</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Complete Fairness Time Machine" width="240">
</p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3865636190"><img src="https://img.shields.io/badge/Steam_Workshop-Subscribe-2a475e?style=for-the-badge" alt="Steam Workshop: Subscribe"></a>
</p>

<h3 align="center">Survivors, we present: Complete Fairness Time Machine</h3>

## The fewer players are online, the slower the in-game time passes.

Your friends have jobs. You have a server. While they were at work, you lived through two winters, ate all the tinned food and named a cow after each of them. Is that fair? We held a meeting about it. It is not. Complete Fairness Time Machine slows the clock down whenever somebody is missing, so that nobody comes back to a world that has moved on without them. It cannot take you to the past. It can take you to the future, but only at the speed your friends have earned.

## Our rates

With the default settings and a Day Length of 90 minutes:

| Online | Speed | A day takes |
|---|---|---|
| 1 | 25% | 6 hours |
| 2 | 50% | 3 hours |
| 3 | 75% | 2 hours |
| 4 or more | 100% | 90 minutes |

## What you get

- **Longer days.** Some of us have asked for this for years.
- **Equal working hours.** Reading, researching recipes, exercise, cooking and thawing take as long in real time as ever, however many players are online. Being alone is neither a shortcut nor a punishment.
- **A longer shelf life.** Hunger, thirst, crops, food rot and fuel follow the clock, so they slow down too. Your lettuce has never been so relaxed.
- **Undisturbed nights.** While everyone sleeps, the fast forward is as fast as without the mod. We do not bill for sleep.
- **A minute of goodwill.** A player who joins counts at once. One who leaves counts for another minute, because a bad connection is not a resignation.

## What you do not get

- **A head start.** Playing alone at 3 AM no longer brings winter any sooner for everybody else.
- **Slower zombies.** They are not on our payroll.
- **Your youth back.** The machine has one direction. We have asked engineering.
- **Anything at all in single player.** Attendance there is always 100%. Well done.

## The small print

- For Build 42 (42.23.0 or newer). Multiplayer.
- The server and every player need the mod.
- Sandbox options: how many players make 100% (default 4), the curve (linear by default, or quadratic, cubic, exponential for stricter management), and whether more players may make time pass even faster than 100% (default no).
- A day always takes between 15 minutes and 24 hours. Requests for longer days have been forwarded to the planet.
- Freezing, and food in a freezer without power, follow the slow clock. Physics has declined to comment.
- English and Simplified Chinese.
- Other mods can read the current speed. The instructions are with the source code.

Take your time. We have made more of it.\
*Complete Fairness Time Machine. Nobody gets left behind. Not by the clock, anyway.*

It is a trade secret, but after careful consideration, we have decided to make this product open source. Get your very own Complete Fairness Time Machine source code here: [github.com/swinzy/pz-complete-fairness-time-machine](https://github.com/swinzy/pz-complete-fairness-time-machine). Licence: [MIT](LICENSE), except for the pictures: [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md). We have absolutely not been coerced by zombies.

---

## The curves

With x = players online / players for 100%:

- linear: x
- quadratic: x²
- cubic: x³
- exponential: each missing player halves the speed

## For other mods

`CompleteFairnessTimeMachine.getCurrentSpeed()` returns how fast the clock runs now, on the server and on clients: 1 is the server's own Day Length, 0.25 a quarter of that speed. Ask for it each time you need it, because it changes when players join, leave or sleep.

An action whose length comes from `getGameTime():getMinutesPerDay()` gets longer in real time when the clock is slow. To keep its normal length:

```lua
local speed = CompleteFairnessTimeMachine and CompleteFairnessTimeMachine.getCurrentSpeed() or 1
local normalMinutesPerDay = getGameTime():getMinutesPerDay() * speed
```

## Development

- `lua tests/run.lua` tests the rules alone.

---

- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865636190)
- Workshop ID: `3865636190`
- Mod ID: `CompleteFairnessTimeMachine`
