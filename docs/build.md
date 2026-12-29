# 从工程到试玩版

## 直接运行

使用 Godot 4.5.1 标准版导入 `kunlun/project.godot`，资源导入完成后按 F5。工程使用兼容渲染器和 60 Hz 物理步进，菜单、指引与触控统一以 1600 × 900 排版。手机竖握时整体旋转画面并反算输入坐标。

`kunlun/scripts/game.gd` 负责输入和菜单。`encounter.gd` 处理妖群的移动、受伤和攻击，`journey.gd` 处理试炼与关卡。`loadout.gd` 保存本局法宝、领悟和破境选择。`blade.gd` 和 `combat.gd` 结算攻击，画面读取已算好的轨迹。碰撞查询与地形高度在 `valley.gd` 中共用。

## 本地构建

需要 Python 3.10 或更新版本、Godot 4.5.1 和对应版本的 Windows x86_64 与 Web 导出模板。Windows 推荐使用控制台版 Godot。将可执行文件放进 PATH，或用 `--godot` 指定完整路径。以下命令从仓库根目录执行。

```powershell
python tools/build.py --godot godot
python tools/release_main.py
```

构建脚本在 `review/` 下复制一份干净的工程，重新导入并运行自动测试。Windows 构建会在临时模板副本中写入本作的图标和版本资源。若模板不在 Godot 默认位置，传入 `--templates` 指向存放 `windows_release_x86_64.exe` 的目录。原引擎和原模板保持不变。其他系统使用默认 Windows 模板，正式版在 Windows 上导出。

可玩文件在 `release/dist/`，原始导出在 `release/web/`，构建与测试日志在 `review/`。Web 使用无多线程扩展的 Godot 模板，资源从网页所在子目录加载。单文件版嵌入同一份 WASM 与 PCK，需要浏览器支持 DecompressionStream。发布检查会比较两端 Godot 内部版本和离线资源字节，并校验首页链接。

## 测试

| 检查 | 运行方法 |
| --- | --- |
| 碰撞、飞羽、开匣、三阶法宝、绝式、反斩、三关及无尽 | `python tools/build.py --godot godot --test-only` |
| 再跑六个种子的整局路线 | 在上一行末尾加 `--all-runs` |
| 同种子站定、走位和主动反斩对照 | `godot --headless --path kunlun --script res://tests/roaming.gd -- 4` |
| 桌面和横竖触屏菜单 | `godot --path kunlun --script res://tests/interface.gd` |
| 后期两种分辨率的帧间隔 | `godot --path kunlun --script res://tests/pace.gd -- dense` |
| 十八件法宝的单放绝式取样 | `godot --path kunlun --script res://tests/motion.gd` |

直接运行 Godot 命令前请先完成首次导入并创建 `review/`。截图、录制和帧间隔测试需要图形设备。`combat.gd`、`edges.gd`、`flow.gd` 和 `interface.gd` 中的测试场景会指定靶子、法宝、能量或出场时间，便于隔离验证。完整路线用实际碰撞、行走和拾取规则。模拟时间没有计入真人阅读和选择用时。

可选的浏览器回归检查需要 Node.js、Chrome 与 `playwright-core`。在根目录安装测试依赖后运行以下命令。

```powershell
npm install --no-save --no-package-lock playwright-core
python authoring/checkweb.py
$env:OFFLINE='1'
node authoring/play.cjs
Remove-Item Env:OFFLINE
```

Web 检查将已打包文件解压到临时子目录并启动仅本机可访问的服务。浏览器模拟触摸和转向，结果不能代替手机硬件或平台在线验收。

## 录制与发布核对

```powershell
godot --path kunlun --resolution 1280x720 --fixed-fps 60 --write-movie ../review/cinema.avi --script res://tests/film.gd
```

录制脚本在正常种子之间切换并跳过部分行走时间，使用真实战斗、掉落和升级。输出视频可用 FFmpeg 转成 H.264 和 AAC。剪辑后将演示放到 `release/dist/Inkbound-v0.1-Gameplay.mp4`。在干净的 main 分支运行 `python tools/release_main.py --source`，会从当前提交创建源码 ZIP 和五份交付文件的 SHA-256 清单。推送后可用 `python tools/release_main.py --verify` 对照远端 main 与标签。脚本不上传文件，也不发布版本。
