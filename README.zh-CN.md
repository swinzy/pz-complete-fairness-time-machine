# 绝对公平时光机 | Complete Fairness Time Machine

<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Complete Fairness Time Machine" width="240">
</p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3865636190"><img src="https://img.shields.io/badge/Steam_%E5%88%9B%E6%84%8F%E5%B7%A5%E5%9D%8A-%E8%AE%A2%E9%98%85-2a475e?style=for-the-badge" alt="Steam 创意工坊: 订阅"></a>
</p>

<h3 align="center">各位幸存者，隆重推出：Complete Fairness Time Machine</h3>

## 在线的人越少，游戏里的时间过得越慢。

您的朋友要上班，而您有一台服务器。他们上班的时候，您已经熬过了两个冬天，吃光了所有罐头，还用他们的名字给每头牛起了名。这公平吗？我们专门开了个会，结论是不公平。只要有人不在，绝对公平时光机就会让时钟慢下来，免得谁一回来，发现世界早已丢下他往前跑了。它不能带您回到过去。它可以带您去未来，但速度取决于您有几个朋友在线。

## 收费标准

默认设置下，“一天长度”为 90 分钟时：

| 在线人数 | 速度 | 一天的长度 |
|---|---|---|
| 1 人 | 25% | 6 小时 |
| 2 人 | 50% | 3 小时 |
| 3 人 | 75% | 2 小时 |
| 4 人或更多 | 100% | 90 分钟 |

## 您将获得

- **更长的一天。** 这个需求，我们有些同事提了很多年。
- **同工同时。** 阅读、研究配方、锻炼、烹饪和解冻，不管多少人在线，花的现实时间都和平时一样。一个人玩，既不占便宜，也不吃亏。
- **更长的保质期。** 饥饿、口渴、农作物、食物腐烂和燃料消耗都跟着时钟走，所以也会一起变慢。您的生菜从来没有这么从容过。
- **不受打扰的夜晚。** 所有人都睡着时，快进的速度和没装模组时一样。睡觉不计费。
- **一分钟人情。** 玩家加入后立刻计入人数，离开后还会再算一分钟。掉线不等于离职。

## 您不会获得

- **抢跑的机会。** 您凌晨三点一个人玩，再也不会让大家的冬天提前到来。
- **更慢的丧尸。** 它们不归我们管。
- **逝去的青春。** 本机器只有一个方向。我们已经问过工程部了。
- **单人游戏里的任何效果。** 单人游戏的出勤率永远是 100%，请继续保持。

## 小字条款

- 适用于 Build 42（42.23.0 或更新）。多人游戏。
- 服务器和每个玩家都要装。
- 沙盒选项：多少人算 100%（默认 4）、曲线（默认线性，另有二次方、三次方和指数，供管理更严格的团队选用）、人更多时是否允许超过 100%（默认不允许）。
- 一天最短 15 分钟，最长 24 小时。想要更长的一天？您的意见已转交地球。
- 冷冻，以及断电冰柜里的食物，跟着变慢的时钟走。物理学对此不予置评。
- 支持英文和简体中文。
- 其他模组可以读取当前速度，说明书和源码放在一起。

慢慢来，时间我们给您备足了。\
*Complete Fairness Time Machine，不让任何人掉队，至少不会被时钟甩下。*

虽然是商业机密，不过经过我们的慎重考虑，我们决定开源本产品，您可以在这里拿到属于您的 Complete Fairness Time Machine 源码：[github.com/swinzy/pz-complete-fairness-time-machine](https://github.com/swinzy/pz-complete-fairness-time-machine)。许可证：[MIT](LICENSE)，图片除外，见 [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md)。我们绝对没有被僵尸胁迫。

---

## 各条曲线

x = 在线人数 / 算 100% 的人数：

- 线性：x
- 二次方：x²
- 三次方：x³
- 指数：每少一人，速度减半

## 给其他模组

`CompleteFairnessTimeMachine.getCurrentSpeed()` 返回时钟现在的速度，服务器和客户端都能用：1 表示服务器自己的“一天长度”，0.25 表示这个速度的四分之一。玩家加入、离开或睡觉时它会变，所以每次要用时都重新读取。

如果一个动作的时长是用 `getGameTime():getMinutesPerDay()` 算的，时钟变慢时它花的现实时间会变长。要保持正常时长：

```lua
local speed = CompleteFairnessTimeMachine and CompleteFairnessTimeMachine.getCurrentSpeed() or 1
local normalMinutesPerDay = getGameTime():getMinutesPerDay() * speed
```

## 开发

- `lua tests/run.lua` 只测试规则本身。

---

- [Steam 创意工坊](https://steamcommunity.com/sharedfiles/filedetails/?id=3865636190)
- 创意工坊 ID：`3865636190`
- 模组 ID：`CompleteFairnessTimeMachine`
