# 剑客与妖兽的模型、帧图和校样

试玩直接使用 `kunlun/assets/swordplay/` 和 `kunlun/assets/yao/`。改模型时先在副本中复焙。下表的编号是图集编号，关卡顺序以战斗脚本为准。

| Blender 源件 | 内容 | 每个朝向的动作 |
| --- | --- | --- |
| `art/swordplay.blend` | 白衣剑客、剑穗、红缨枪、剑诀、掌与符纸，33 个可编辑部件 | 战斗每向 192 帧，标题另有 100 帧 |
| `art/menagerie.blend` | 01–12 普通及精英妖兽，13 铁钳河伯、14 九尾明妃、15 衔烛苍龙 | 三王各 38 帧，含三组蓄势与出招 |
| `art/pacts.blend` | 16–27 地域妖兽，从负碑獬到丧门驭兽将 | 普通 17 帧，精英 21 帧 |
| `art/native.blend` | 28 魇狼、29 烬羽、30 赤角 | 分别 25、25、32 帧，赤角另有砸地动作 |
| `art/ancients.blend` | 31 夜啼鸦后、32 吞月狼王、33 镇山君 | 各 39 帧，含两组蓄势与出招及 4 帧转段 |

## 动作与命中时点

剑客的手位、剑尖朝向与重心见 `kunlun/tests/swordplay_form.gd`。骨节、衣摆和脚底由同目录的 `swordplay_rig.gd` 求解。右手与剑柄同轴，左手随枪杆滑动。修改握法时一起检查枪杆两端、拇指、护腕和袖口。

- 待机 12 帧，走 14 帧，跑 18 帧，左右转各 8 帧。脚步跟随实际路程。冲刺 9 帧，受击 6 帧，施法 16 帧。
- 霜华剑的横斩与回斩各 16 帧，重劈 20 帧。破阵枪 15 帧，撼山掌与追魂符各 17 帧。`kunlun/scripts/blade.gd` 将普通出手定在动作时长的 37.9%，每组三连的重击为 45.6%，按 60 Hz 逻辑步触发。`kunlun/scripts/silk_actor.gd` 据此延长蓄势。掷符时手指在出手点松开，符落到目标后另行结算。
- 战斗按 24 像素/米独立烘焙 16 向。标题用 96 像素/米、5 秒一轮的独立演武，低动效固定起手。舞台入口为 `stage.sprite("silk", position, angle, clip, phase)` 和 `stage.demonstrate(t, position, size)`。

妖兽按 `kunlun/tests/yao_rig.gd` 的关节动作出图。检查 `run` 后的 `wind`、`act` 和 `hurt`，把首次命中对齐地面预警。16 种妖兽还需对准 `kunlun/tests/bake_yao.gd` 的 `SOCKETS`，如弓弦、鸟喙和龙口。05、10、13–15、27 各烘焙 16 向，其余烘焙 9 向并镜像补齐。`kunlun/scripts/yao_cast.gd` 按关卡加载首领图集，换关释放上一张。

## 从交付源件复焙

在仓库根目录用 PowerShell 运行。实测 Blender 4.4.3 和 Godot 4.5.1 兼容渲染器。将两个程序加入 PATH，若已改名，替换前两行的可执行文件名。图形烘焙与实机截图需要显示设备。每组妖兽共用 `review/yao.klm`，导出一组后立即烘焙，再导出下一组。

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
Invoke-KunlunActorTool $Godot "$Draw res://tests/bake_swordplay.gd"
foreach ($Group in 'menagerie','pacts','native','ancients') {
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
- 妖兽 33 组，实际打包 7,988 帧，计入镜像可显示 12,048 帧。查看 `review/yao-proof.png`、`review/ancients-new.png` 与 `review/ancients-low.png`，对照六王收招、转段和预警。未留存旧基线时，脚本会跳过跨版本轨迹比较。
- 本机用五个源件复焙，72 个图集、缩略图和索引文件与仓库版本逐字节相同。不同显卡的光栅化结果可能略有差别。图集检查验证尺寸、透明边和索引。仍须查看 `review/silk-*.png` 的握柄、衣袖、脚底和剑尖，以及密集妖群中预警是否清晰。移动端窗口是桌面模拟，不能据此判断手机硬件帧率。
