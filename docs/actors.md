# 剑客与妖兽的模型、帧图和校样

试玩直接使用 `kunlun/assets/swordplay/` 和 `kunlun/assets/yao/`。改模型时先在副本中复焙。下表的编号是图集编号，关卡顺序以战斗脚本为准。

| Blender 源件 | 内容 | 每个朝向的动作 |
| --- | --- | --- |
| `art/swordplay.blend` | 白衣剑客、剑穗、红缨枪、剑诀、掌与符纸，33 个可编辑部件 | 战斗每向 192 帧，标题另有 100 帧 |
| `art/menagerie.blend` | 01–12 普通及精英妖兽，13 铁钳河伯、14 九尾明妃、15 衔烛苍龙 | 三王各 38 帧，含三组蓄势与出招 |
| `art/pacts.blend` | 16–27 地域妖兽，从负碑獬到丧门驭兽将 | 普通 17 帧，精英 21 帧 |
| `art/native.blend` | 28 魇狼、29 烬羽、30 赤角 | 分别 25、25、32 帧，赤角另有砸地动作 |
| `art/ancients.blend` | 31 夜啼鸦后、32 吞月狼王、33 镇山君 | 各 39 帧，含两组蓄势与出招及 4 帧转段 |
| `art/wardens.blend` | 34 叩山金猊、35 掠月风鸢、36 星罗判官 | 各 30 帧，9 个方向共 810 个姿势，按每米 27 像素烘焙 |
| `art/incursion.blend` | 37–48 六关的十二只小妖，92 个部件 | 各 23 帧，每米 21 格 |
| `art/captains.blend` | 49–54 折梅刀客、擒风猿、烧山彘、垂帘海月、背雷夜叉、执镜傀 | 各 28 帧，每米 23 格 |
| `art/patrol.blend` | 55–60 每关一位限时巡山王，76 个部件 | 各 49 帧，每米 20 格，含三套蓄势和出手、四帧暴怒 |

## 六关出场与识别

每关在原有妖群中加入两只本地小妖和一名精英。巡山王会在关内现身，守关王另在关底迎战。下表供制作者核对图像、出招顺序和反应时机。游戏里的妖谱只展开遇过的对手。

| 地区 | 小妖 | 精英 | 巡山王 | 守关王 | 一处辨认招法的机会 |
| --- | --- | --- | --- | --- | --- |
| 听雪关 | 冰棘猬、踏霜羊 | 折梅刀客 | 霜角白泽 | 夜啼鸦后 | 双角压低，两排冰刺之间留有落脚处。先穿中间，再让横斩。 |
| 青篁海 | 穿林鼯、青笋魈 | 擒风猿 | 翠羽明妃 | 铁钳河伯 | 孔雀开屏，收窄的一端在羽根。可以贴近转到背面，也能借石柱挡下飞羽。 |
| 栖霞岭 | 爆竹瓮、烬尾蜓 | 烧山彘 | 吞炉饕餮 | 吞月狼王 | 烧山彘亮出獠牙直冲，火坑在冲锋之后依次烧起来。侧闪后先别回头。 |
| 芙蓉渡 | 荷叶童、回波鲤 | 垂帘海月 | 沉舟玄鼍 | 九尾明妃 | 荷叶只伤外沿。玄鼍的双桨先后拍下，踩回上一道浪痕能让过下一道。 |
| 惊雷观 | 引雷蝎、铜铃枭 | 背雷夜叉 | 雷鼓夔牛 | 衔烛苍龙 | 鼓声向外铺开，第一响过后往内圈走。等角尖指过来，再往侧面闪。 |
| 不夜峰 | 纸舞伶、食梦貘 | 执镜傀 | 逆轮明王 | 镇山君 | 纸袖和法轮都能看上一刀的旧痕。沿旧痕穿过缝隙，留一次瞬步躲日轮。 |

![翠羽明妃开屏，羽路向外散开，亮边时出现反斩提示](press/v021-feathers.jpg)

上图是预设敌人、法宝和连斩数的演示对局。录制条件见[实测记录](qa.md)。

## 高清版实时剑客

`duelist.gd` 使用 `assets/swordplay/duelist.res` 中的 33 个模型部件。`render_motion.gd` 保留上一个战斗步的坐标，按渲染时刻采样剑客、妖兽、法宝和镜头。转向走最短弧，切换动作时先混合髋、躯干、手腕和鞋底目标，再解算肩肘、膝踝和握柄。法宝被动出手保留正在进行的主要动作。角色、衣摆与兵器共用一个时钟。

战斗镜头以每米 40 个像素格描绘剑客，标题用 144 格。桌面每格从 2 × 2 个视口采样点求覆盖。动态角色和影子采用同一落脚点。原版十六向帧图保留作残影、姿势校样和对照。

## 动作与命中时点

剑客的手位、剑尖朝向与重心见 `kunlun/scripts/swordplay_form.gd`。骨节、衣摆和脚底由同目录的 `swordplay_rig.gd` 求解。右手与剑柄同轴，左手随枪杆滑动。修改握法时一起检查枪杆两端、拇指、护腕和袖口。

逐帧图集的对照规格如下。

- 待机 12 帧，走 14 帧，跑 18 帧，左右转各 8 帧。脚步跟随实际路程。冲刺 9 帧，受击 6 帧，施法 16 帧。
- 霜华剑的横斩与回斩各 16 帧，重劈 20 帧。破阵枪 15 帧，撼山掌与追魂符各 17 帧。`kunlun/scripts/blade.gd` 将普通出手定在动作时长的 37.9%，每组三连的重击为 45.6%，按 60 Hz 逻辑步触发。`kunlun/scripts/silk_actor.gd` 据此延长蓄势。掷符时手指在出手点松开，符落到目标后另行结算。
- 战斗按 24 像素/米独立烘焙 16 向。标题用 96 像素/米、5 秒一轮的独立演武，低动效固定起手。舞台入口为 `stage.sprite("silk", position, angle, clip, phase)` 和 `stage.demonstrate(t, position, size)`。

01–36 的妖兽按 `kunlun/tests/yao_rig.gd` 的关节动作出图。检查 `run` 后的 `wind`、`act` 和 `hurt`，把首次命中对齐地面预警。16 种妖兽还需对准 `kunlun/tests/bake_yao.gd` 的 `SOCKETS`，如弓弦、鸟喙和龙口。05、10、13–15、27 各烘焙 16 向，其余烘焙 9 向并镜像补齐。`kunlun/scripts/yao_cast.gd` 按关卡加载首领图集，换关释放上一张。

## 复焙 37–60

这批角色共 217 个 Blender 分件。三组导出分别落在 `review/swarm/models/`。运行 `bake_incursion.gd` 时，`incursion_rig.gd` 从枢轴、父子关系及接地位置求出每帧的变换。发力点在 `authoring/yao_sockets.json` 中登记，保存的是 Blender 场内坐标。录入的关节名和朝向须与源件一致。

`authoring/ink_cels.cjs` 将三角面以正交投影绘制到深度缓冲，采用每格 3 × 3 采样、有限色阶和一格外墨线。缩略图从模型单独绘制。行走、蓄势、攻击和受击各自保留九个拍摄方向，运行时补齐镜像。全套新增 6,642 个姿势，含镜像共 11,808 帧。小妖和精英按当前关加载，妖王按当前战斗加载，退回山门释放。

在仓库根目录运行，需要 Python 3、Node.js、Blender 4.4 和 Godot 4.5.1。若程序不在 PATH，第一条命令可用 `--blender`、`--godot`、`--node` 分别指定程序。第一条只生成候选图。核对 `review/swarm/poses/proof_*.png` 的脚掌、翼展、握点、挥动方向和收势，再用第二条写入已检查过的 24 套图集、头像和索引。旧的 36 套索引保留。

```powershell
python authoring/bake_incursion.py
python authoring/bake_incursion.py --adopt
godot --headless --path kunlun --import
godot --headless --path kunlun --script res://tests/yao_atlas.gd
godot --headless --path kunlun --script res://tests/incursion.gd
godot --headless --path kunlun --script res://tests/patrol_ink.gd
```

校样时特效横向 640 个逻辑单位与实际渲染像素分开计算。发力点偏移为图集偏移乘角色缩放，再乘 `640 / (镜头宽度 × 图集密度)`。改变叠印位置后需复查左右镜像和镜头伸缩。检查冲锋时，试一次在红线即将收满时横穿演员身前，再试一次退到其十八丈以外，确保冲锋从原处发动。

## 复焙剑客与 01–36

在仓库根目录用 PowerShell 运行。实测 Blender 4.4.3 和 Godot 4.5.1 兼容渲染器。将两个程序加入 PATH，若已改名，替换前两行的可执行文件名。图形烘焙与实机截图需要显示设备。旧五组妖兽共用 `review/yao.klm`，导出一组后立即烘焙，再导出下一组。

```powershell
$Blender = (Get-Command blender.exe).Source
$Godot = (Get-Command Godot_v4.5.1-stable_win64_console.exe).Source
New-Item -ItemType Directory -Force -Path review | Out-Null
function Invoke-KunlunActorTool([string]$Exe, [string]$Options) {
    $p = Start-Process -FilePath $Exe -ArgumentList $Options -WindowStyle Hidden -Wait -PassThru `
        -RedirectStandardOutput review/actors.out -RedirectStandardError review/actors.err
    Get-Content -Path review/actors.out,review/actors.err -Encoding utf8
    if ($p.ExitCode -ne 0 -or (Select-String -Quiet -Path review/actors.err -Pattern 'ERROR:')) {
        throw $Options
    }
}
$Export = '--background --factory-startup --python-exit-code 1 --python'
$Draw = '--path kunlun --audio-driver Dummy --disable-vsync --script'
$Check = '--path kunlun --headless --script'
Invoke-KunlunActorTool $Godot '--path kunlun --headless --import'
Invoke-KunlunActorTool $Blender "$Export authoring/swordplay.py -- source"
Invoke-KunlunActorTool $Godot "$Check res://tests/pack_swordplay.gd"
Invoke-KunlunActorTool $Godot "$Check res://tests/hd_motion.gd"
Invoke-KunlunActorTool $Godot "$Draw res://tests/bake_swordplay.gd"
foreach ($Group in 'menagerie','pacts','native','ancients','wardens') {
    Invoke-KunlunActorTool $Blender "$Export authoring/yao_build.py -- source $Group"
    Invoke-KunlunActorTool $Godot "$Draw res://tests/bake_yao.gd"
}
Invoke-KunlunActorTool $Godot '--path kunlun --headless --import'
```

保留 `source` 会读取现有模型。只有要从造型脚本重建并覆盖对应的 `.blend` 时才去掉它。剑客造型脚本会读取原件 `art/hero.blend` 和 `art/armory.blend`。图集与 `kunlun/assets/swordplay/deck.json`、`kunlun/assets/yao/manifest.json` 一起更新。`review/` 只放中间文件和校样。

## 复核

沿用上面的 PowerShell 会话。

```powershell
foreach ($Test in 'swordplay_atlas','yao_atlas','menagerie','yao_pacts') {
    Invoke-KunlunActorTool $Godot "$Check res://tests/$Test.gd"
}
Invoke-KunlunActorTool $Godot "$Draw res://tests/swordplay_review.gd"
Invoke-KunlunActorTool $Godot "$Draw res://tests/swordplay_review.gd -- mobile low"
Invoke-KunlunActorTool $Godot "$Draw res://tests/yao_view.gd -- 13 14 15 after"
Invoke-KunlunActorTool $Godot "$Draw res://tests/yao_native.gd"
Invoke-KunlunActorTool $Godot "$Draw res://tests/yao_ancients.gd"
Invoke-KunlunActorTool $Godot "$Draw res://tests/yao_ancients.gd -- low"
```

- 剑客共 3,172 帧，其中战斗 3,072 帧。四张无损 WebP 与索引合计约 4.63 MB，展开 RGBA8 约 130 MiB。桌面 1600 × 900 与 844 × 475 低动效窗口各检查 14 组动作的 16 个朝向，演武分别显示 100 帧和 1 帧，冲刺残影分别为 4 道和 0 道。
- 0.2.1 共收录 60 种妖兽，实际打包 15,440 帧，计入镜像可显示 25,296 帧。早期 33 组的校样另存。查看 `review/yao-proof.png`、`review/ancients-new.png` 与 `review/ancients-low.png`，对照六王收招、转段和预警。未留存旧基线时，脚本会跳过跨版本轨迹比较。
- 早期五个源件的 72 个图集、缩略图和索引文件曾在本机逐字节复核。0.2.1 的三个新源件重新导出后，各自的模型数据与初次导出一致。不同显卡的光栅化结果可能略有差别。图集检查验证尺寸、透明边和索引。仍须查看 `review/silk-*.png` 的握柄、衣袖、脚底和剑尖，以及密集妖群中预警是否清晰。移动端窗口是桌面模拟，不能据此判断手机硬件帧率。
