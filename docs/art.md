# 美术、动作与授权

## 斩中、收招与破境

小妖倒下时，伤口沿最后一击的方向裂开。飞溅落到地面上，先亮，随后发暗。走过新鲜的血迹，鞋底最多带出三步脚印，趟水便会洗掉。打开设置，能在「朱砂」「水墨」「关」之间切换。低动效下保留地面痕迹，去掉飞溅。

![竹林里横扫妖群后，斩痕沿不同的方向落地](press/v021-cinnabar.jpg)

上图是预设的群战校样。每次击倒从十二种笔触里取一种。`splatter.gd` 给出每滴的方向和落地时间，`cinnabar.gdshader` 按同一批坐标在地面显色。`impact_read.gd` 只读取已经发生的命中，暂停时飞溅和地面痕迹一起停下。箭头、危险区和拾取物留在血迹上方。

妖王的气血条先退到真实血量，金色余痕随后收拢。齐鸣结束时，最后一式的光带收回剑客手中。连斩每到五百，墨龙从数字旁探头，不穿过战场。

![听雪关的普通开局，白鹤正从剑客肩头振翅升起](press/v021-crane.jpg)

`ascension.gd` 在境界真的变化时放出一只丹顶鹤。身体、上臂和长翎分别绕肩、腕抬起，翅尖稍后跟上。续战时不会补播上一关的破境。仙鹤和收招光带不造成伤害。

## 四式的落笔

剑锋沿出剑方向推进，外缘留亮，弧线内侧保留深墨与飞白。长枪用红缨标出刺入方向，枪尖终止于实际截断点。掌劲从腕口推出，掌印先亮再退，气浪沿地面扩开。符纸跟踪当前落点，结算后才出现朱印。瞬步的残影跟到当前位置。画面暂停时，飘散的墨点和亮屑也停下。

`sword_ink.gd` 读取战斗时钟、出手方向和已经结算的事件。`ember.gd` 在四种画面配置下共用笔触图集。浓墨、亮锋、飞白各占四行，行号由本次出手的编号确定。同一道笔画在回锋期间沿用相同的笔毛分布。掌印、符纸和篆印来自 `authoring/` 里的三张手绘矢量稿，烘焙时加入旧金与朱砂的颗粒。

## 法宝与齐鸣

绝式的起手跟随施放时钟。即使场上命中过多，起手事件先被移出队列，当前法宝仍会在本轮出现。剑匣从匣口出锋，葫芦从瓶口喷火，双鱼沿各自的冷热轨迹游动，仙笔在已经走过的路线上落墨。相生、剑潮和伴随法宝在危险临近时减少旁枝。敌方的高亮范围留在最后一层。

飞行中的定海珠、山碑、斧刃与纸鹤在 `relic_flight.gd` 读取同一张十六向图集。斧刃折返时沿用出手时的转角，山碑离地时的底座与落地时的脚点一致。墨龙在 `ink_dragon.gd` 按逐步记录的轨迹铺开连续鳞带，头与双须随行进方向转身。

![竹海里，青风扇卷起地火，剑光从火弧下方掠过](press/v021-flame.jpg)

## 法宝从原件到图标

[万宝录](relics.md)里 54 张物品图共用 384 × 384 的透明底图。编号 42 到 53 沿用前一批法宝的灯位、镜头取景和材质。七星灯有七个独立灯盏，虎符的弓背与爪底包金分开塑形，镇海螺沿螺旋开口，锻剑砧的锤头、剑胚和砧面各有受光。旧物与新物并排缩进宝匣时，先认轮廓，再看点翠、玉和金属的分界。战斗特效用的限色零件单独制作，物品图保留边缘透明度和材质过渡。

![旧法宝与十二件新法宝两两对照](press/v021-relics.png)

从左到右每两件一对，左边是旧法宝，右边是本版新器。下方三档小样依次为 97、54、26 像素。对照图用来检查金属反光和轮廓，[金匣内的实际大小](press/v021-seek.png)还要连着卡框、品阶和招式一起看。

`art/icons/constellation.blend` 内有 12 个场景。要从头重建，使用 Blender 4.4.3 的独立后台进程。下列命令在仓库根目录运行，结果写入校样目录。可加 `--only 46 50` 单看虎符和海螺。正式图以每像素 48 次采样和 4 次反弹渲染，进背包前不用二次放大。

```powershell
blender -b --factory-startup --disable-autoexec -t 2 --python-exit-code 1 -P authoring/constellation_models.py -- --out review/stars --blend
godot --headless --path kunlun --script ../authoring/bake_constellation_actors.gd -- ../authoring/constellation_actors.svg ../review/stars/constellation_actors.png
```

`constellation.gd` 记录起手、截羽、扑击、落点和换目标的时机。`constellation_ink.gd` 从同一条记录取样，驱动鹰翼、虎爪、蜂翅、潮头和锻器。绝式与合招共用实际命中位置。箭被闸门拦下时，那一面会提前推浪，其余几面仍能挡箭。低动效保留接敌方向和触地瞬间。

![镇海螺在惊雷观推开浪环，靠近剑客的地面和敌人仍可见](press/v021-tide.png)

## 粒子与预警

`gpu_brush.gd` 在透明特效层里管理两组 `MultiMeshInstance2D`。天气的随机种子只建立一次，顶点着色器根据镜头、天气和战斗时钟安排雨雪、涟漪、飞叶和流萤。每个命中点与地火由独立实例承载，着色器计算碎屑的散射、飞行、下坠与褪色。低动效会关闭环境粒子。

剑痕和脚下的危险区与战斗共用坐标。金猊的波圈缺口、风鸢的去回两道弧、判官的棋线都从 `ridge.gd` 取得实际命中位置。预警盖在其他特效上，菜单和字形另用界面层。所有粒子使用战斗时钟，打开菜单就会停住。

六位巡山王和本地小妖的招式由 `patrol_ink.gd`、`patrol_footprint.gd` 和 `patrol_brush.gd` 绘制。先落的一招描实线，晚落的一招只留断笔，进入最后 0.21 秒才转亮。先落的冰棘退成余墨时，后一道横斩的边界才需要最醒目。环内、扇面外和柱后保留空白。切换特效密度只影响装饰。

施法者倒下后，已飞出的雷叉、水浪和劫雷仍会落下。它们仍须按原定时点预警和结算，绘制时不再索取已经退场的武器位置。对照落点时先用步行，再用瞬步，分别核对血量、护身、反斩、残留箭和伤害类型。

同一区域内大量妖兽同时受击时，`yao_cast.gd` 只调低妖身的闪白。场上不足 28 只，或身边 15 丈内同时后仰的不超过 5 只，强度不变。密度再增加时平滑收敛，保留单次击中的亮锋、击退、破甲、朱印和敌方警示。

## 战场的三个层次

场地在 Godot 正交相机下绘制。镜头从上方斜看，人物脚底随地形高度起落，桥栏、树干、石座和门柱采用实际碰撞。战场负责远近虚实、地面、光源和天气。高清版的剑客由原模型实时求解手腕、肩肘和脚底。独立的正交镜头按像素网格着色，再把人物放回战场。接地影读取鞋底位置。桌面特效在独立的 2560 × 1440 视口中按真实出招位置绘制，最后绘制预警和界面。

| 位置 | 内容 |
| --- | --- |
| `art/swordplay.blend` | 本版剑客。左右手、护臂、衣领、腰带、剑穗、斗笠、兵器与飘带分开编辑。 |
| `art/menagerie.blend`、`pacts.blend`、`native.blend`、`ancients.blend`、`wardens.blend` | 妖兽、六位妖王和外环三位守擂精英。烘焙方法及动作时点见[模型说明](actors.md)。 |
| `art/Inkbound.blend`、`sculpt.blend`、`river.blend`、`districts.blend` | 石桥、山门、雕像、亭阁、竹林、水车、舟船、钟楼和星盘等场景源件。 |
| `art/icons/items.blend`、`wonders.blend`、`vault.blend`、`stag.blend`、`constellation.blend` | 法宝及其战斗模型。物品栏图与出手动作分别烘焙。 |
| `kunlun/assets/yao/`、`swordplay/`、`gear/` | 透明图集、姿势索引、法宝动作和命中材质。 |
| `kunlun/assets/seasons/`、`pixels/` | 六境地面、树木、各地建筑、风物与地图。 |
| `kunlun/assets/court/` | 卷轴内画、28 幅心法与 15 幅神通。 |
| `kunlun/scripts/stage.gd`、`duelist.gd`、`silk_actor.gd`、`yao_cast.gd` | 摄影机、遮挡、朝向、脚底位置和动作衔接。 |
| `kunlun/scripts/ember.gd`、`relic_fx.gd`、`vault_marks.gd`、`ridge_art.gd` | 剑痕、旋风、花瓣、器物、命中与受击。 |
| `kunlun/scripts/gpu_brush.gd`、`kunlun/shaders/weather_ink.gdshader`、`strike_spray.gdshader` | 两组实例化粒子，分别绘制环境和碰撞碎屑。 |
| `kunlun/scripts/interface.gd`、`folio.gd`、`streak.gd` | 独立字形、翻页、连斩回弹、印章和结算。 |

旧的 `hero.blend`、`spirits.blend` 等制作阶段文件留作查阅。发行时剔除旧角色的重复烘焙图。桌面战场按窗口内的 16∶9 画面匹配分辨率，最高 2560 × 1440。「流畅」把场景上限调到 1600 × 900，桌面特效保持 2K。移动设备的场景上限为 864 × 486，特效为 960 × 540。界面沿用 1600 × 900 的构图，桌面字体以双倍精度光栅化。

## 颜色与动作

雪松和石阶以冷灰、青墨为主，朱红留给剑客的飘带、实质危险和落印，金色强调奖励与关键命中。以少量主色维持层次。光照、笔触、字体边缘和透明过渡会产生中间色，未对整帧做硬性色数截断。

剑客有 16 个战斗方向。远处直取用枪，近身横斩用剑，掌心蓄力后推开围敌，符纸离手时沿瞄准方向追敌。地图中的竹叶、积雪、红枫、荷塘水鸟、檐雨和云上飞剑随地点改变。低动效时抑制画面震动、闪光和角色残影，保留危险范围。

## 心法和神通

![四排心法的原始透明图集](../kunlun/assets/court/insights.png)

![三排破境神通](../kunlun/assets/court/boons.png)

每格 128 × 128。底稿用曲线和多边形逐笔定义，画面内部加入少量固定种子的颜料颗粒。每幅小画只表达一种动作。飞霜把符与枪尖一起封进冰晶，挽澜是断羽转向，神行用两道错开的枪尖表现回刺。重新烘焙会改写图集，请在工作副本运行。

```powershell
godot --headless --path kunlun --script res://tests/paint_court.gd
godot --headless --path kunlun --script res://tests/paint_boons.gd
godot --headless --path kunlun --import
godot --headless --path kunlun --script res://tests/court.gd
godot --path kunlun --script res://tests/album.gd
```

绘制命令追加 `-- proof` 时只在 `review/` 写校样。检查图集时对照 `loadout.gd` 的名称与 `campaign.gd` 的神通顺序，再看第一关的选择页、三行说明、竖握旋转与被选中的卡。角色与妖兽的动作由 Blender 源件和 Godot 烘焙脚本生成。宣传截图和发行视频均来自本作实机。

## 资源来源

游戏制作使用了 AI 辅助。卷轴底画由 OpenAI 图像生成工具按本项目的独立构图制作，见[底画记录](illustration.md)。音乐使用 Sound 制作，基础音效使用 Earshot 和自制声音，见[音乐和音效说明](audio.md)。参考视频只用于研究画风、节奏和技术处理，未嵌入其画面和声音。

- Godot 4.5.1 引擎采用 MIT 许可。随附组件声明见 [Godot-notices.txt](../kunlun/assets/Godot-notices.txt)。
- Earshot 的 MIT 许可及来源见 [Earshot-notices.txt](../kunlun/assets/Earshot-notices.txt)。
- 霞鹜文楷、马善政与志莽行书按 SIL Open Font License 1.1 提供。工程中使用改名后的子集。分别见[霞鹜文楷](../kunlun/assets/type/OFL-Kai.txt)、[马善政](../kunlun/assets/type/OFL-Brush.txt)和[志莽行书](../kunlun/assets/type/OFL-Zhi.txt)。
- 以上许可适用于对应组件。仓库用于试玩和查看工程，其他代码与美术的使用权由相应权利人保留。
