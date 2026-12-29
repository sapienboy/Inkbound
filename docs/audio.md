# 声音制作与复测

## 声源

本作将战斗音效、场景环境和音乐分开。游戏启动、播放和切换曲目都在本机完成。

| 内容 | 来源 | 文件 |
| --- | --- | --- |
| 刀风、金属、布料、脚步、弓弦、木石等基础声部 | [Leonxlnx / Earshot](https://github.com/Leonxlnx/earshot/tree/613c86743cc912c1dbbbf7a8c54ac472184b5b05) 1.0.0，MIT 许可。固定种子生成，底层素材署名见该版目录与 [Earshot 声明](../kunlun/assets/Earshot-notices.txt) | `authoring/earshot_bank.py` |
| 武器音色、不同法宝的起手与收招 | 项目自制瞬态、滤波噪声、共振和音高包络，与上述声部混合 | `authoring/foley.py`、`authoring/vault_foley.py`、`authoring/pavilion_mix.py` |
| 139 条短音效 | 处理后的单声道 WAV，含 42 条绝式、24 条新增法宝常规招式、16 条脚步、6 条妖王出场和其他动作声 | `kunlun/assets/sound/*.wav` |
| 6 条环境循环 | 山风、竹叶、风火、拍岸水声、檐雨和压低的高山风声 | `kunlun/assets/sound/places/d0.ogg` 至 `d5.ogg` |
| 3 首器乐配乐 | 用 Sound 为本作生成，整理起落、响度和循环点，按独立曲目使用。参考视频中的音乐、音轨及游戏素材均未放进工程 | `kunlun/assets/sound/score/` |

配乐中，`unseal` 约 53.33 秒，用于入山和较疏的妖潮。`rush` 为 56 秒，用于紧迫的追击。`ascend` 为 60 秒，用于妖王战。同一首曲子在各关复用。视频选用连续的 `rush`，保留实机音效。发布工程内是可直接使用的 Ogg Vorbis 文件。原始生成会话和私有下载链接不随包分发。

## 为什么要分声道

`foley.gd` 把连续击中合并，斩中盔甲、肉身和最后一击分别出声。武器划过和普通命中会避开连续重复采样。角色受伤、妖王蓄力、反击和百斩落印有专用播放位。装备增多时降低伴随音量，当前绝式仍保留起音。脚步按脚底地表选择两个交替采样。画面跳动取战斗时钟，音色变化使用独立随机数。

`score.gd` 在战斗中交叉淡入淡出，重击和危险提示会短时压低背景。音效开关同时控制动作和环境，音乐开关只控制三首曲目。失焦暂停声音，恢复时从原位继续。Windows 关闭场景前先停止播放并释放音频缓冲。

## 复现音效

仅重制音效时需要 Python、NumPy、SciPy、SoundFile 和上表固定版本的 Earshot。按该版本的依赖清单准备本地环境，确保 `from earshot.make import make` 可导入。从仓库根目录执行下列命令，会重新写入短音效和场景循环。已有的配乐文件保持原样。

```powershell
python authoring/earshot_bank.py
python authoring/foley.py --out review/dry
python authoring/vault_foley.py --out review/dry
python authoring/pavilion_mix.py
godot --headless --path kunlun --import
godot --headless --path kunlun --script res://tests/soundscape.gd
godot --headless --path kunlun --script res://tests/vault_audio.gd
```

第一步生成 64 个基础片段并登记映射。中间文件在 `review/foley/` 和 `review/dry/`。需要完全重新合成时使用新的工作副本，已有片段会被复用。最后的检查表在 `review/foley/check.csv`，记录时长、峰值、均方根及起音位置。

## 0.1.1 听检

逐一检查短音效的重复数据、削波、首尾和导入循环模式。139 个 WAV 共约 80.4 秒，文件中最高采样峰值约为 −2.5 dBFS，首尾采样均归零。三首音乐与六条场景声都按循环导入。试听时另检查瞬步、打铁、枪尖、木桥脚步、连续开匣、首领断招、百斩和万宝齐鸣的层次。自动测试覆盖音乐切换、静音独立性、失焦和声道复用。音量结果是文件电平，不能代替不同耳机与手机外放的实听。
