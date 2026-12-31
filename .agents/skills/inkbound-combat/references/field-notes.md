# 战斗实测与对照

项目使用 Godot 4.5.1。下文的路径都从仓库根目录起算。先读 `docs/qa.md` 对应的版本，别把旧版渲染速度当作本次结果。

## 0.2.1 的巡山战与天劫

对照同一难度使用 `--baseline`，跨难度的结果交给 `recap.py` 并排读。旧样本没有的统计保留为空。天劫需加 `--tempest`。六关途中各有一次限时巡山，计时和法宝仍在走，本关试炼与守关进度会等它结束。守关胜利才开下一关。巡山超时只撤走该王的威胁，仍须躲开其他敌人的箭。

核对敌人覆盖时分别看遭遇数、巡山交手数和斩杀数。正常主路应见到新增的 24 种，三处山外挑战不用强求。校验直行、变向、提前打断与出招后击杀，尤其是劫雷第二道、破绽第一招、反弹击杀和追剑时的接触。触屏与鼠标都要能查到实战用语，不能用点开菜单替代悬停检查。

## 复现同一局

使用已导入的工程和控制台引擎。首次使用时可先运行 `godot --headless --path kunlun --import`。按需指定 `--godot` 或环境变量 GODOT。选非负整数种子。负数会让游戏随机开局，不能拿来做同档对照。下列命令在 PowerShell 中运行。

```powershell
$probe = ".agents/skills/inkbound-combat/scripts/rehearse.py"
python $probe opening --seeds 4 9 1 2 5 23 --label old
python $probe opening --seeds 4 9 1 2 5 23 --label new --baseline review/combat/old.json
python $probe rules
python $probe campaign --seeds 4 --styles first collect refine mix
python $probe campaign --seeds 4 --styles collect mix casual --tempest
python $probe range
python .agents/skills/inkbound-combat/scripts/recap.py review/combat/old.json review/combat/new.json
```

- `opening` 默认对比降低瞬步频率的地标路线，以及绕起点优先拿新宝的路线。只看前 120 秒。指定 `--styles bank` 验证不领任何宝匣或心法也能继续移动。这个打法可能阵亡，保留失败发生时间。
- `campaign` 以简易操作打六关。first 每次取首项，collect 优先收新法宝，refine 倾向升阶，mix 优先凑出新相生。各路线主动打开暂存奖励，不修改敌人或玩家生命。比较时保持种子和策略一致。战斗时钟、命中停顿、程序执行时间、真人时间是不同量。
- `range` 使用固定装备与移动靶。单看一个目标旁的伤害会低估穿透、聚怪、拦截。按靶型、阶数、常招和绝式比较。复测动靶要保留旧 CSV。
- `rules` 验证领取、猎阵、相生、节奏、存档和声音。测试场地可以预置目标和装备。正常通关样本不发测试奖励。先定位第一个异常，避免为通过测试减怪或改断言。

### 保留开局的失利记录

0.2.1 的种子 2 按圆圈原路走，在 118.67 秒被扑倒。按 `opening` 规则，这局检查失败，仍要记录实际受击和倒地时刻。可运行 `godot --headless --path kunlun --script res://tests/easy_run.gd -- 2 opening circle collect outward=117.95`。这次只在指定时刻朝外走一秒。去掉最后一个参数可重放原路线。若完整报告中的失败均为提前阵亡，`recap.py` 仍会列出存活数、倒地时间和对应日志，并返回非零状态。不要用改向对照替换原始样本。

## 读报告

每次运行把原始日志放在 `review/combat/标签/`，汇总写入同级的 `标签.json`。把一个或多个已完成的 JSON 传给 `scripts/recap.py`，可以直接生成中文对照表。若有失败先处理对应日志。换标签才能重跑。将上一次同条件的 JSON 传入 `--baseline`，逐个比较相同种子与打法。两版本间也保留原始候选和规则变化带来的差异，不把整局差值都归到单个数值上。

- `metrics` 记录各局结果，`minutes` 按完整分钟列出击杀、本分钟所受伤害、最低气血占比、已持有种数、满阶件数、无护盾且未瞬步的秒数和平均在场数。无盾时仍可能触发其他保护。短开局的 `won` 留空，查看 `survived_opening`。
- `counts` 和 `direct` 沿用 `lineage.gd` 里的顺序。伤害已包含在本局总账里。踏浪凝霜要看 `ice_contacts`，回音壁还要看 `cleared_feathers`。检查 `tide_kills` 占引剑期间全部击杀 `during_tides` 的比例，单列完美拔剑与总拔剑次数。
- 移动靶保留本次 CSV，JSON 分开列出不同阶数、靶型的常招秒伤与绝式总伤中位数。不做跨靶型总排名。测试替身原地绕行，不能代表穿墙、受击硬直或主动闪躲的实战表现。

## 追到结算处

- `kunlun/scripts/game.gd` 区分战斗输入、暂停、宝匣、心法和返回目标。关闭面板后不能自动切换到下一项。桌面与触屏都要检查。
- `loadout.gd` 管掉匣后的三选一、升阶和人物成长。改池子时查刷新回避、满阶去重、候选暂存、同组加成和第一件法宝的冷却。不要用多发宝匣掩盖法宝没有用途。
- `accord.gd` 是同组领招合击。`resonance.gd` 记录跨组相生和地形条件。检查从 `combat.gd`、`blade.gd`、`vault.gd` 进入的实际接触。反应不能递归产生自身。额外输出计入实际发动者，统计汇总时不能重复相加。
- `campaign.gd`、`journey.gd` 负责刷怪和妖王到场。`encounter.gd` 检查伤害、破甲和无敌。`hunting_pack.gd` 管猎阵。别把主动挑战区的战斗和场内威胁混一起。
- `waystone.gd` 在关口留档。验证从未领取、已看候选、旧版进度、过关后读档四种状态。不应恢复上个场地的残留攻击或改变下一次抽取。

## 看和听

在普通群、阵线交叠和妖王破招时分别观察。检查镜头跟随时碰撞位置、飘字遮挡、敌方红线末端、角色朝向和音画起点。重新检查清晰、华丽、精简、低动效和静音，重点看同一秒中多招并发。招式改动后在 1920 × 1080 和 2560 × 1440 两个实际画布核对，触屏检查横竖转换与取消。新增性能开销需分开报告 CPU 模拟、绘制和实际设备帧间隔。
