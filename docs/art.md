# 美术、演示与授权

## 工程中有哪些原件

本作的角色、妖兽、法宝、建筑、地表像素纹理、特效和战斗音效为这个项目制作。建模、像素绘制与程序制作使用了 AI 辅助。游戏和宣传图使用本作实机资源。演示只保留游戏中的音效，无外部音乐或视频片段。

| 位置 | 用途 |
| --- | --- |
| `art/hero.blend` | 主角身体、四肢、衣摆、长发、飘带和长剑 |
| `art/spirits.blend`、`art/armory.blend` | 妖兽、兵器、手持符和妖王装饰 |
| `art/Inkbound.blend`、`art/sculpt.blend`、`art/river.blend` | 山门、剑、雕像、石桥、亭阁等模型 |
| `art/icons/items.blend`、`art/icons/wonders.blend` | 十八件法宝的独立造型、材质、相机和灯光 |
| `kunlun/assets/mesh/`、`kunlun/assets/sprites/` | 导入后的模型，以及角色和妖兽的十六方向透明图集 |
| `kunlun/assets/pixels/` | 雪路、石板、冰面、枝叶和建筑等像素素材 |
| `kunlun/scripts/stage.gd` | 正交镜头、角色落脚、投影、遮挡与分层布景 |
| `kunlun/scripts/ember.gd`、`kunlun/scripts/relic_fx.gd` | 640 × 360 像素特效层，读取战斗轨迹绘制命中和预警 |

常规试玩无需重烘焙。以下步骤会改写工程中的生成资源，建议在工作副本上操作。先创建 `review/` 和完成 Godot 导入，再从仓库根目录依次执行。

```powershell
blender --background --factory-startup --python-exit-code 1 --python authoring/to_godot.py
godot --headless --path kunlun --script res://tests/import_models.gd -- "$PWD/review/bake.klm"
godot --path kunlun --disable-vsync --script res://tests/bake_sprites.gd
godot --headless --path kunlun --script res://tests/cels.gd
godot --headless --path kunlun --import
```

模型以本地坐标、原点和父子关系保存。更改比例或握把时同时检查 `actor_rig.gd`、脚底高度、攻击起点和碰撞位置。像素场景生成器在 `kunlun/tests/pixel_land.gd`，雕像等模型转像素在 `kunlun/tests/icon_bake.gd`。重新生成时先运行前者，再导入，运行后者并再次导入。法宝图由 `art/icons/makeicons.py` 与 `art/icons/wonders.py` 在 Blender 后台渲染。音效制作脚本 `authoring/foley.py` 需要 NumPy。字体子集脚本使用 fontTools 和本地字体原版，普通构建直接使用仓库中的子集。

## 第三方许可

- Godot 4.5.1 引擎采用 MIT 许可。引擎与随附组件声明见 [Godot-notices.txt](../kunlun/assets/Godot-notices.txt)。
- 霞鹜文楷、马善政与志莽行书均按 SIL Open Font License 1.1 提供。工程中为改名后的子集。分别见 [霞鹜文楷](../kunlun/assets/type/OFL-Kai.txt)、[马善政](../kunlun/assets/type/OFL-Brush.txt)和[志莽行书](../kunlun/assets/type/OFL-Zhi.txt)。
- 上述许可适用于各自组件。仓库公开用于试玩和查看工程，本作其他代码和美术的使用权由相应权利人保留。
