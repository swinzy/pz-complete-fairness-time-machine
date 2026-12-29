# 绝对公平时光机 | Complete Fairness Time Machine

<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Complete Fairness Time Machine" width="240">
</p>

## 在线的人越少，游戏里的时间过得越慢。

《僵尸毁灭工程》多人服务器模组（Build 42，42.23.0 或更新），让世界不会丢下不在线的朋友自己往前跑。服务器和每个玩家都要安装。单人游戏里不起作用。

默认设置下，“一天长度”为 90 分钟时：

| 在线人数 | 速度 | 一天的长度 |
|---|---|---|
| 1 | 25% | 6 小时 |
| 2 | 50% | 3 小时 |
| 3 | 75% | 2 小时 |
| 4 人或更多 | 100% | 90 分钟 |

## 沙盒选项

- **多少人算 100%**（默认 4）：达到这个人数时，一天的长度就是“一天长度”里的设置。
- **曲线**（默认线性），x = 在线人数 / 算 100% 的人数：
  - 线性：x
  - 二次方：x²
  - 三次方：x³
  - 指数：每少一人，速度减半
- **允许超过 100%**（默认关闭）：人更多时，速度沿曲线继续加快。

一天最短 15 分钟，最长 24 小时。

## 须知

- 跟着时钟走的东西都会一起变慢：饥饿、口渴、农作物、食物腐烂、发电机和火堆的燃料消耗。
- 阅读、研究配方、锻炼、烹饪（包括烤箱和微波炉的定时器）和解冻不会变慢：它们花的现实时间，和按服务器自己的“一天长度”算时一样。所以时钟变慢时，它们占用的游戏内时间更少。
- 冷冻，以及断电冰柜里的食物，跟着变慢的时钟走。
- 玩家加入后立刻计入人数；离开后还会再算一分钟，免得网络不稳时速度变来变去。
- 所有人都睡着时，快进的速度和没装模组时一样。

## 给其他模组

`CompleteFairnessTimeMachine.getCurrentSpeed()` 返回时钟现在的速度，服务器和客户端都能用：1 表示服务器自己的“一天长度”，0.25 表示这个速度的四分之一。玩家加入、离开或睡觉时它会变，所以每次要用时都重新读取。

如果一个动作的时长是用 `getGameTime():getMinutesPerDay()` 算的，时钟变慢时它花的现实时间会变长。要保持正常时长：

```lua
local speed = CompleteFairnessTimeMachine and CompleteFairnessTimeMachine.getCurrentSpeed() or 1
local normalMinutesPerDay = getGameTime():getMinutesPerDay() * speed
```

## 开发

- `lua tests/run.lua` 只测试规则本身。
- `tests/game` 里是在真实游戏中运行的测试，配合 [pz-dev](https://github.com/swinzy/pzdev-cli) 使用。`server.lua` 不需要客户端，其他的需要桌面环境。

许可证：代码和文字用 [MIT](LICENSE)。logo、海报和图标不在其内，见 [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md)。
