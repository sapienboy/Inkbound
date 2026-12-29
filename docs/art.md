# 美术、动作与授权

## 战场的三个层次

场地在 Godot 正交相机下绘制。镜头从上方斜看，人物脚底随地形高度起落，桥栏、树干、石座和门柱采用实际碰撞。战场负责远近虚实、地面、光源和天气。居中的剑客用逐帧角色图表现朝向和发力，接地影读取鞋底位置。特效在独立的 640 × 360 像素层按真实出招位置绘制，最后绘制预警和界面。

| 位置 | 内容 |
| --- | --- |
| `art/swordplay.blend` | 本版剑客。左右手、护臂、衣领、腰带、剑穗、斗笠、兵器与飘带分开编辑。 |
| `art/menagerie.blend`、`pacts.blend`、`native.blend`、`ancients.blend` | 妖兽和六位妖王。烘焙方法及动作时点见[模型说明](actors.md)。 |
| `art/Inkbound.blend`、`sculpt.blend`、`river.blend`、`districts.blend` | 石桥、山门、雕像、亭阁、竹林、水车、舟船、钟楼和星盘等场景源件。 |
| `art/icons/items.blend`、`wonders.blend`、`vault.blend`、`stag.blend` | 法宝及其战斗模型。物品栏图与出手动作分别烘焙。 |
| `kunlun/assets/yao/`、`swordplay/`、`gear/` | 透明图集、姿势索引、法宝动作和命中材质。 |
| `kunlun/assets/seasons/`、`pixels/` | 六境地面、树木、各地建筑、风物与地图。 |
| `kunlun/assets/court/` | 卷轴内画、28 幅心法与 15 幅神通。 |
| `kunlun/scripts/stage.gd`、`silk_actor.gd`、`yao_cast.gd` | 摄影机、遮挡、朝向、脚底位置和动作衔接。 |
| `kunlun/scripts/ember.gd`、`relic_fx.gd`、`vault_marks.gd` | 剑痕、旋风、花瓣、器物、命中与受击。 |
| `kunlun/scripts/interface.gd`、`folio.gd`、`streak.gd` | 独立字形、翻页、连斩回弹、印章和结算。 |

旧的 `hero.blend`、`spirits.blend` 等制作阶段文件留作查阅。发行时剔除旧角色的重复烘焙图。默认战场使用 1280 × 720 子视口，移动设备可使用 864 × 486。界面沿用 1600 × 900 的构图，缩放时保持文字独立。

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
