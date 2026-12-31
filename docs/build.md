# 从工程到试玩版

## 打开工程

用 Godot 4.5.1 标准版导入 `kunlun/project.godot`，等首次资源导入完成后按 F5。高清版使用兼容渲染器和 60 Hz 物理步进。窗口独立绘制中间姿态，游戏不设渲染帧率上限，Windows 默认关闭垂直同步。浏览器调度、驱动和屏幕刷新率仍会影响实际表现。界面在 1600 × 900 的横向画布上布局，狭长的触屏和网页容器会旋转整幅画面并反算点击位置。模型、动作、地图、声音及字体子集都已入库。普通构建不依赖 Blender、在线接口或音源库。

| 模块 | 位置 |
| --- | --- |
| 键鼠、触摸、菜单、暂停、关间存档 | `game.gd`、`easy_play.gd`、`interface.gd`、`folio.gd`、`streak.gd`、`manual.gd`、`margin_notes.gd`、`waystone.gd` |
| 关卡时钟、妖潮、场地挑战、岔路 | `campaign.gd`、`journey.gd`、`field_trials.gd`、`blockade.gd`、`pilgrimage.gd`、`ridge.gd`、`tide.gd`、`patrol.gd`、`tempest.gd` |
| 妖兽、物理遮挡、命中与断招 | `encounter.gd`、`hunting_pack.gd`、`bestiary.gd`、`yao_pacts.gd`、`incursion.gd`、`valley.gd`、`duel.gd` |
| 兵招、法宝、合招、借势 | `blade.gd`、`combat.gd`、`loadout.gd`、`vault.gd`、`accord.gd`、`current.gd`、`lineage.gd`、`resonance.gd` |
| 镜头、角色朝向与特效 | `ink_view.gd`、`stage.gd`、`silk_actor.gd`、`yao_cast.gd`、`ember.gd`、`relic_fx.gd`、`weave_ink.gd`、`tide_ink.gd`、`threat_ink.gd`、`patrol_ink.gd`、`patrol_brush.gd`、`patrol_footprint.gd` |
| 声音 | `foley.gd`、`score.gd` |

上述脚本在 `kunlun/scripts/`。桌面设置、妖谱与最高纪录写入 `user://kunlun.cfg`。每次打过守关王、选完神通后，`waystone.gd` 在新关起点写入 `user://inkbound_gate_011.sav`。这份进度保留种子、随机数状态、法宝、心法和关口数值，另记录灵砂、已取驿台、未领宝匣和心法的候选、破阵次数、精英掉落位置和持有的灵宝。0.2 追加了相生、剑潮和金匣的统计。0.2.1 记录当前局的妖潮难度、巡山交手和斩杀次数。旧档按常规续战，原有 36 个妖谱编号保持不变，新条目从 37 开始。续战和同局重试沿用局内难度，山门上的偏好仅用于新局。加载旧档时从已有法宝重建相生，计数从零开始，不带入上一关的飞剑、地火和冰面。旧档保留等级和本级进度比例，按新等级表换算境界并重排后续掉匣时间。另开新局或结案会清除该局进度。需要做档案对照时，先复制用户目录。

新版关口存档用 `relic_slots` 记录法宝槽数，`seeking` 保存所寻法宝、剩余开匣数与发起关卡。旧存档缺少这两项时，把 42 件的阶数、施放次数和相生统计补齐。旧版用编号 42 表示空手，读取到齐鸣或绝式的空手标记时改为 54。新增的七星灯占用 42，不能把旧空手记成灯。原有法宝的编号保持不变，未完成的寻宝可以过关。

## 导出

使用 Python 3.10 以上版本、Godot 4.5.1 及同版 Web 与 Windows x86_64 导出模板。正式包在 Windows 上制作，优先使用控制台版 Godot。以下命令从仓库根目录执行。可以把 `godot` 换成引擎完整路径。

```powershell
python tools/build.py --godot godot
python tools/release_main.py
python authoring/check_package.py
```

`tools/build.py` 复制临时工程，从空缓存导入，完成 53 组测试后导出 Windows 与 Web，再生成离线 HTML。为防止 Godot 4.5.1 在 Windows 上批量导入时中断，工程设置为逐项导入资源。首次导入可能需要几分钟，该设置只影响编辑器。Windows 版在模板副本中嵌入图标和版本资源。Windows 压缩包另附 16 至 256 像素的七档图标及 UTF-16 编码的快捷方式脚本。完整解压后运行脚本，只在当前用户桌面创建快捷方式。[《入山须知》](windows.txt)随包写入版本号。验包时逐字核对。脚本会保留同名的其他快捷方式。模板目录可用 `--templates` 指定。输出在 `release/v0.2.1/dist/`，构建和测试日志在 `review/`。

`authoring/check_package.py` 只读取两个 ZIP 中的游戏数据，另建隔离目录，用 Godot 依次加载 Windows 的嵌入包和 Web 的 PCK。它核对 60 张妖谱头像、60 套动作的 15,440 个姿势区域、七卷 60 条释义、54 张 384 像素透明法宝图、18 组合招、16 种相生、主场景与 206 条短音效。如果命令行找不到 `godot`，先设 `$env:GODOT` 为引擎的完整路径。随后 `authoring/check_gates.gd` 让五关的守关王各剩一点气血，在追剑后验证神通选择、宝匣、寻宝目标和下关读档。普通与天劫各测一轮。Windows 包额外运行 `authoring/check_gate_input.gd`，经游戏输入与菜单检查手动和简易操作。浏览器使用实时骨架，网页包不含桌面无窗口运行专用的三张旧动作图。另用下方浏览器测试验证实际运行与交互。

Web ZIP 采用单线程模板。网页玩家使用实时剑客，Web 导出仅保留含瞬步和回身残影的剑客图集 `silk1.webp`。原有的三张备用图集留在工程里供无窗口和制作校样使用。部署时完整解压，保留相对路径和带内容摘要的文件名。原始引擎导出目录 `release/v0.2.1/web/` 仅作中间产物。发布使用的 ZIP 由 `authoring/assemble.py` 加入键盘焦点处理和压缩资源读取逻辑。服务器须直接返回包内的 `index.wasm.<内容摘要>.gz` 文件字节，解压交给网页加载器处理。离线 HTML 内嵌同一份游戏数据和运行库。两种网页版本都需要 WebGL 2 和 DecompressionStream。

纹理导入使用 Godot 的 WebP 压缩方法 4，无损压缩参数 68。物品栏保留 384 像素原图。导出时会创建临时工程并重新导入，避免沿用其他版本缓存。网页包将展开后的所有文件合计限制在 50,000,000 字节内。

## 高清版复测

`video.gd` 按显示区域计算战场与特效视口，`render_motion.gd` 负责插值，`duelist.gd` 在实时三维人物和场景之间传递姿势。日常复测可单独设置 `INKBOUND_BUILD_DIR`，以便保留上次构建。生成正式源码包和校验表时使用默认的 `release/v0.2.1/dist/`。

```powershell
$env:INKBOUND_BUILD_DIR = "$PWD/release/v0.2.1-HD"
python tools/build.py --godot godot
godot --headless --path kunlun --script res://tests/sight.gd -- long
godot --headless --path kunlun --script res://tests/hd_motion.gd
godot --headless --path kunlun --script res://tests/frontier.gd
godot --headless --path kunlun --script res://tests/growth.gd
godot --headless --path kunlun --script res://tests/ridge_trial.gd
godot --headless --path kunlun --script res://tests/ridge_fight.gd
godot --headless --path kunlun --script res://tests/ridge_journey.gd -- 4
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 refine
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 mix
godot --path kunlun --script res://tests/ridge_view.gd -- all
godot --path kunlun --script res://tests/gpu_ink.gd
godot --path kunlun --script res://tests/travel_gallery.gd
godot --path kunlun --script res://tests/land_contacts.gd -- walls
godot --path kunlun --script res://tests/hd_layout.gd -- window
godot --path kunlun --script res://tests/hd_pace.gd
python authoring/checkweb.py --hd
node authoring/hd.cjs
```

![显示设置与实际适配器名称](press/hd-settings.png)

`gpu_ink.gd` 需要带图形输出的运行环境。它在独立的透明视口检查六境天气、静帧、前后时刻、七种命中及火焰效果，并确认资源回收后视口清空。该测试和 `travel_gallery.gd` 的校样写在 `review/hd/`。后者取自种子 4 的正常宝匣和探索奖励。`ridge_view.gd` 另用固定装备和攻击时刻检查同一位置在多种尺寸下的操作。

`hd_layout.gd` 保存两档画面、独立特效层和宽屏校样。`window` 选项还会切换全屏。`hd_pace.gd` 分别在初入山门和 54 件满阶法宝的压力场景中用真实时钟采样，只有后者直接布置敌群。菜单和录像不计入帧率。测试 2K 高帧演示时，沿用下方关口存档，以 `--fixed-fps 120 --resolution 2560x1440 --script res://tests/hd_reel.gd` 录制。

## 外环实战录制

`ridge_journey.gd` 从出生点沿外环步行，按当局掉落开匣和升阶，连续挑战三名精英。所有奖励和伤害都经实际战斗结算。`ridge_reel.gd` 用同一套操作略过路上的空镜，按每秒 120 帧采样，输出位置用绝对路径。录制时关闭测试实例的现场输入。种子 4 的路线在第二战与第三战之间经过一次巡山战。继续走到第三座金印，等巡山王退去后再应战。当前八段录制共 33.25 秒，保留最后一次齐鸣与三件灵宝的触发。

```powershell
godot --path kunlun --resolution 2560x1440 --fixed-fps 120 --script res://tests/ridge_reel.gd --write-movie "$PWD/review/ridge.avi"
```

## 复测

万妖压境试玩包可用独立输出目录。下例会在临时副本中导入资源并测试，保留原来的正式包。

```powershell
$env:INKBOUND_BUILD_DIR = "$PWD/release/v0.2.1-Trial"
python tools/build.py --godot godot
godot --headless --path kunlun --script res://tests/stored_rewards.gd
godot --headless --path kunlun --script res://tests/hover_guide.gd
godot --headless --path kunlun --script res://tests/incursion.gd
godot --headless --path kunlun --script res://tests/patrol_ink.gd
godot --headless --path kunlun --script res://tests/patrol_foley.gd
godot --headless --path kunlun --script res://tests/tempest.gd
godot --headless --path kunlun --script res://tests/hunt_rhythm.gd
godot --headless --path kunlun --script res://tests/resonance.gd
godot --headless --path kunlun --script res://tests/constellation.gd
godot --headless --path kunlun --script res://tests/constellation_ink.gd
godot --headless --path kunlun --script res://tests/seeking.gd
godot --headless --path kunlun --script res://tests/star_reactions.gd
godot --headless --path kunlun --script res://tests/star_reactions_ink.gd
godot --headless --path kunlun --script res://tests/tempo.gd
godot --headless --path kunlun --script res://tests/relic_range.gd -- --moving
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 opening bank
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 opening casual
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 opening circle collect
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 collect
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 refine
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4 mix
```

`stored_rewards.gd` 只在测试里提供两分钟护身，用于测量放着奖励不选时的升级间隔和操作。随后它通过退出按钮关闭测试进程。`hunt_rhythm.gd` 对照六种猎阵的站立、瞬步、眩晕和提前击杀，另核对境界招式、反弹击杀妖王和旧存档。移动靶输出在 `review/relic-moving.csv`，三种阶数各测近身、远处、围攻与纵列，固定同一档基础强度。整局测试的四种选宝偏好分别为首项、收新宝、优先升阶和凑相生。

`constellation.gd` 和 `constellation_ink.gd` 覆盖新十二件的出手、合招、碰撞与绘制。`seeking.gd` 用 54 件法宝各配 12 个种子检查寻宝时限、换一批后保留已寻到的法宝，以及过关后恢复进度。`resonance.gd` 验证前八种相生的接触、错过、墙体阻挡和重复触发。`star_reactions.gd` 和 `star_reactions_ink.gd` 验证后八种相生与对应笔触。测试点有人为放置的高血量木桩。`tempo.gd` 按战斗时钟检查十二次拔剑机会、反斩、错过和地形遮挡，再检查金匣的「稍后再选」「换一批」和「指定升阶」。相生和剑潮的额外伤害已经归在法宝或兵招的总伤害下。

项目的[战斗策划 Skill](../.agents/skills/inkbound-combat/SKILL.md)带有[对照脚本](../.agents/skills/inkbound-combat/references/field-notes.md)。先在原工程执行一次导入，再从仓库根目录用 Python 3.10 以上运行 `python .agents/skills/inkbound-combat/scripts/rehearse.py --help`。规则、开局、整局和移动靶共用 `review/combat/` 目录，各次执行有独立的结果和测试档，不读玩家存档。

可用同一个种子对照两档妖潮。以下各局都从空手开始。报告里的结伴、借招、劫雷分别记录第二名精英到场、守关王发出借招、双雷锁定的次数。劫雷按一对算一次。更换测试标签可保留原有对照。

```powershell
python .agents/skills/inkbound-combat/scripts/rehearse.py campaign --seeds 4 --styles collect mix casual --label normal021
python .agents/skills/inkbound-combat/scripts/rehearse.py campaign --tempest --seeds 4 --styles collect mix casual --label tempest021
python .agents/skills/inkbound-combat/scripts/recap.py review/combat/normal021.json review/combat/tempest021.json
```

`opening` 跑前 120 秒，不加护身。`bank` 全程暂存宝匣和心法。`later` 在第 30 秒后开始领取。`casual` 走地标路线，每 19 步检查一次瞬步机会。`circle collect` 绕起点走，能收新宝就选新宝。将种子 4 换成 9、1、2、5、23 可重复对照。`OPENING` 依次报告种子、前两分钟等级、首次升级时刻、最短升级间隔、强制选宝或心法的次数。最后一项在完整六关中累计到结算。

```powershell
python tools/build.py --godot godot --test-only
python tools/build.py --godot godot --test-only --all-runs
godot --headless --path kunlun --script res://tests/easy_play.gd
godot --headless --path kunlun --script res://tests/easy_run.gd -- 4
godot --path kunlun --script res://tests/easy_view.gd
godot --path kunlun --script res://tests/interface.gd
godot --path kunlun --script res://tests/album.gd
godot --path kunlun --script res://tests/realtime.gd -- 9 2200 1920
godot --path kunlun --script res://tests/barrage.gd --disable-vsync -- 1920 nosave
```

种子 2 的两条开局命令可复核一次擦身而过。第一条沿原来的圆圈走，角色会在 118.67 秒被扑倒，检查按原规则返回 1。第二条仅在战斗时钟跨过 117.95 秒时朝圈外走一秒，之后恢复原控制。两次都从空手开始。该参数只由测试角色读取。

```powershell
godot --headless --path kunlun --script res://tests/easy_run.gd -- 2 opening circle collect
godot --headless --path kunlun --script res://tests/easy_run.gd -- 2 opening circle collect outward=117.95
```

- `--all-runs` 逐个跑 4、9、1、2、5、23 六个种子。它检查整局通关、七处地标、角色位置与每关新增敌人的首次出现时刻。每局的 `ENCOUNTERS` 按妖谱编号记录关卡和战斗秒数，关卡从零开始。无窗口的加速模拟不能用于估算真人用时。
- `interface.gd` 走实际交互入口，部分战斗用固定布置加快覆盖。`album.gd` 用固定选项和连斩数检查桌面、手机横屏和竖握旋转。核对控制台的报错和断言，再打开输出图检查字距、点击热区与构图。
- 在没有空闲显卡的机器上可先设置 `$env:INKBOUND_SOFTWARE_CHECK = "1"`，再运行网页或离线测试。`play.cjs` 根据实机画面中的红签判断首次收匣，检查从宝匣进入相生谱能否看到八个图章，返回后三件候选的名称是否一致，再检查暂存、从暂停页开匣、领宝后继续暂停和恢复战斗。桌面还会在战场直接按 K，再按回车收起。此时只在本机用 SwiftShader 核对界面及输入。软件渲染的速度不能代表显卡实测。
- `realtime.gd` 用正常游戏时钟操作完整流程。参数依次是种子、战斗秒数上限和画面宽度。脚本为读菜单预留时间，禁止覆盖玩家进度。`barrage.gd` 直接布置满阶法宝和密集妖群，记录每帧耗时。
- 对照战斗策略可运行 `godot --headless --path kunlun --script res://tests/duel_compare.gd -- 4 field`，把末尾换成 `auto` 或 `hold`。三种脚本分别比较主动借势、满气齐鸣和为妖王留气。

`easy_play.gd` 检查操作切换、出招条件和选宝按键。`easy_run.gd` 用简易操作走完六关，`easy_view.gd` 录下窗口、横屏和旋转触屏布局，保存到 `review/easy-ui/`。`interface.gd` 和 `realtime.gd` 保留手动操作对照。

导出后可复测打包版本。浏览器检查需要本地 Node.js、playwright-core、Chrome 兼容浏览器以及 Python Pillow。确保 Node 能在本地找到 playwright-core。Windows 测试在隔离的用户目录启动包内程序，等游戏画面就绪，再向该窗口发送 WASD 和四个方向键，核对移动方向和位移。Chrome 测试静音，默认用独显或集显。将 `INKBOUND_SOFTWARE_CHECK` 设为 `1` 可在本地使用软件渲染复测。

```powershell
python authoring/check_windows.py
python authoring/checkweb.py
python authoring/checkweb.py --keys
python authoring/checkweb.py --terms
$env:OFFLINE = '1'
node authoring/play.cjs
node authoring/keys.cjs
node authoring/terms.cjs
Remove-Item Env:OFFLINE
```

用 `--terms` 或 `terms.cjs` 分别从本地网页和离线 HTML 入山。桌面用鼠标依次指向合招、绝式、领招和寻宝，移开检查提示消失。从释义页用键盘翻页并返回，再从相生谱第二卷点进山君符，标记寻宝，来回检查选中位置。横屏触控用模拟点击打开暂停菜单的招式释义并换一条。脚本比较画布中的色块，需人工复看截图中文字、增伤与冷却。两轮分别使用独立的浏览器上下文。

### 同档试配

`authoring/relic_offers.gd` 单独抽取 768 个种子，每次开 48 匣，只取首项。逐匣统计三张里见过新法宝和真正收下新法宝的样本数。不计地标、神通和其他掉落。随后用相同的 96 个种子只开八匣，比较标记与未标记时的凑组情况。

`authoring/relic_journey.gd` 从空手起步，按优先顺序标记未得法宝、开匣收取并设为领招。0 至 3 依次对应七曜连珠、鹰扬虎啸、倒卷沧溟和一炉开山。第二个参数是种子。默认跑到本局结束，也可追加第三个参数缩短观察秒数。计时和强制退出只用于测试。结果中 `duo` 是收齐两件的时间，`first_pair` 是该组合首次显示合招的时间，`trio` 是持有第三件的时间。战斗秒数和命中停顿分开记录。连续齐鸣时，同一步内最后显示的一次合招才会计入 `pair_ticks`，总合招次数读 `all_pairs`。

```powershell
godot --headless --audio-driver Dummy --path kunlun --script "$PWD/authoring/relic_offers.gd"
godot --headless --audio-driver Dummy --path kunlun --script "$PWD/authoring/relic_stress.gd"
godot --headless --audio-driver Dummy --path kunlun --script "$PWD/authoring/relic_journey.gd" -- 0 4
```

`authoring/relic_stress.gd` 是另一项压力测试。它直接赋予全套法宝、设置耐打目标、护体、水面及来袭的飞羽，在同一场战斗内验证十六种相生。不得用此结果估计关卡掉率与通关难度。

## 制作离线万宝录

导入游戏并建立导出目录后，在仓库根目录运行。第一条命令读取正式战斗表、基础冷却与 54 张物品图，在同版发行目录生成单个 HTML。第二条用 Chrome 和 `playwright-core` 检查本地打开、原图、跨页、试配与查缺件，截图写入 `review/wanbaolu/`。

```powershell
godot --headless --audio-driver Dummy --path kunlun --script "$PWD/authoring/wanbaolu.gd" -- "$PWD/authoring/wanbaolu.html" "$PWD/release/v0.2.1/dist/Inkbound-v0.2.1-Wanbaolu.html"
node authoring/check_wanbaolu.cjs
```

万宝录单独分发，游戏单独运行，不需要这份文件。发布检查逐个还原嵌入的 PNG，核对与游戏图标一致，并检查版本、成员和模板。扩充法宝时同步核对游戏规则、释义、图鉴和试配结果。

## 录制和校验

四式的笔触和印纹已随工程提供。修改源稿后，可以在仓库根目录重新烘焙，再做一次导入。每个笔触带与图案在导出后的两端包内都有独立校验。

```powershell
godot --headless --path kunlun --script ../authoring/bake_sumi.gd
godot --headless --path kunlun --script ../authoring/bake_marks.gd
godot --headless --path kunlun --script ../authoring/bake_ink_dragon.gd
godot --headless --path kunlun --script ../authoring/paint_blood.gd
godot --headless --path kunlun --script ../authoring/bake_ascension.gd
godot --headless --path kunlun --import
godot --headless --path kunlun --script res://tests/sword_ink_review.gd
godot --headless --path kunlun --script res://tests/relic_ink_gestures.gd
godot --headless --path kunlun --script res://tests/vault_ink_rhythm.gd
```

### 玩家看到的文字

招式名保留仙侠味。说明先写怎么触发，再写结果。比如「玄潮闸挡下飞羽，连射 3 箭追击近敌」。收费的操作写明要花几粒灵砂、是否消耗宝匣。敌招先写危险在哪里，再说怎么躲。按钮用「继续上局」「换一批」这样的短句。游戏、随包说明和万宝录统一用「常招」「绝式」「领招」「合招」「相生」「齐鸣」。

改字后用 `python authoring/fonts.py --check` 检查正式字库。只需安装 fontTools，不需要原始字体。毛笔标题由正文楷体补字，仍应在实际卡面确认字形、基线和间距。再分别看普通匣、金匣、两件合招、满阶、缺件和已寻得时的提示。

核对战斗反馈和玩家说明时，从根目录运行下列命令。前三组分别检查飞溅落点与收招、导入后的音效混合、实际字体下的字宽和行数。最后一组检查鼠标悬停以及点击后的页面。

```powershell
godot --headless --path kunlun --script res://tests/ink_response.gd
godot --headless --path kunlun --script res://tests/cut_mix.gd
godot --headless --path kunlun --script res://tests/reader.gd
godot --headless --path kunlun --script res://tests/hover_guide.gd
```

### 常规通关录像

下列命令保留常规通关录像流程。0.2.1 的演示短片单独录制，展示巡山王与招式释义，录制条件见[实测记录](qa.md)。

先在 `review/` 导出脚本通关取得的五个关口，再从相同数据拍摄。片中的画面取自游戏，镜头之间跳过了部分路程。录像使用游戏内的一首连续配乐和实时音效。常规游戏按战斗节奏换曲。

```powershell
godot --headless --path kunlun --script res://tests/press_route.gd
godot --path kunlun --fixed-fps 60 --resolution 1280x720 --script res://tests/film.gd --write-movie "$PWD/review/Inkbound.avi"
```

将视频转为 H.264 和 AAC，保存为 `release/v0.2.1/dist/Inkbound-v0.2.1-Gameplay.mp4`。导出检查通过后，在干净的 main 上运行 `python tools/release_main.py --source` 生成完整源码包和校验文件。远端 main 与版本标签更新后，用 `python tools/release_main.py --verify` 再核对。上述脚本不会自行推送或发布。
