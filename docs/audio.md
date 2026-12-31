# 声音制作与复测

## 声源

本作将战斗音效、场景环境和音乐分开。游戏启动、播放和切换曲目都在本机完成。

| 内容 | 来源 | 文件 |
| --- | --- | --- |
| 刀风、金属、布料、脚步、弓弦、木石等基础声部 | [Leonxlnx / Earshot](https://github.com/Leonxlnx/earshot/tree/613c86743cc912c1dbbbf7a8c54ac472184b5b05) 1.0.0，MIT 许可。固定种子生成，底层素材署名见该版目录与 [Earshot 声明](../kunlun/assets/Earshot-notices.txt) | `authoring/earshot_bank.py` |
| 武器音色、不同法宝的起手与收招 | 项目自制瞬态、滤波噪声、共振和音高包络，与上述声部混合 | `authoring/foley.py`、`authoring/vault_foley.py`、`authoring/pavilion_mix.py` |
| 前八种相生、剑印显现、拔剑、三种剑潮 | 以滤波噪声、短促冲击与不等距金属泛音分层合成，全部固定种子 | `authoring/accord_foley.py` |
| 6 位巡山王的入场、落招 | 原创合成，动作分层与起音按每一位的身体和武器设计 | `authoring/patrol_foley.py` |
| 星阵、灵兽、潮浪与锻器 | 原创常招和绝式各 12 条，另有 8 条相生。以翼振、蜂群、浪沫和锻击等声部合成 | `authoring/constellation_foley.py` |
| 切入、收招、破境和连斩 | 三种刀锋声轮换，另做多目标斩击、收招和破境音效，共 10 条 | `authoring/cleave_foley.py` |
| 206 条短音效 | 处理后的单声道 WAV，含 54 条绝式、36 条独立的法宝常招、16 条相生、16 条脚步、12 条妖王出场和其他动作声 | `kunlun/assets/sound/*.wav` |
| 6 条环境循环 | 山风、竹叶、风火、拍岸水声、檐雨和压低的高山风声 | `kunlun/assets/sound/places/d0.ogg` 至 `d5.ogg` |
| 3 首器乐配乐 | 用 Sound 为本作生成，整理起落、响度和循环点，按独立曲目使用。参考视频中的音乐、音轨及游戏素材均未放进工程 | `kunlun/assets/sound/score/` |

配乐中，`unseal` 约 53.33 秒，用于入山和较疏的妖潮。`rush` 为 56 秒，用于紧迫的追击。`ascend` 为 60 秒，用于妖王战。同一首曲子在各关复用。旧版通关录像选用连续的 `rush`。0.2 和 0.2.1 的短片只回放动作和界面音效，方便听清出招和命中。发布工程内是可直接使用的 Ogg Vorbis 文件。原始生成会话和私有下载链接不随包分发。

## 为什么要分声道

`foley.gd` 把连续击中合并，斩中盔甲、肉身和最后一击分别出声。武器划过和普通命中会避开连续重复采样。角色受伤、妖王蓄力、反击和百斩落印有专用播放位。装备增多时降低伴随音量，当前绝式仍保留起音。脚步按脚底地表选择两个交替采样。画面跳动取战斗时钟，音色变化使用独立随机数。

`score.gd` 在战斗中交叉淡入淡出，重击和危险提示会短时压低背景。音效开关同时控制动作和环境，音乐开关只控制三首曲目。失焦暂停声音，恢复时从原位继续。Windows 关闭场景前先停止播放并释放音频缓冲。

### 万法相生

0.2 使用 23 个短音效播放位。相生单独占用一个，同一时间戳只响最先触发的一招，下一次至少间隔 372 毫秒。另两路分别保留金剑出现与拔剑、连续剑势。人物受伤或危险警报响起时，附加音效会再降 2.48 dB。

焚风卷把风啸和两声炭火分开，冰魄惊雷在雷击后落下碎冰，御剑引雷沿剑身擦出短响，丹火焚瘴用两次湿爆。踏浪凝霜从水滴过渡到结冰，裂甲飞星带有铆钉落下的尾音，落花逐影用三次拂动，回音壁留下一次空腔共振。横江用长切，落星用砸地声，归宗让四面剑风收在同一个金属撞击点。

新增 13 个 WAV 均为 24 kHz、16 位单声道。独立重制后逐文件比对一致。每条约 261 至 652 毫秒，峰值在 −8.18 至 −4.88 dBFS，首尾采样均归零。用最大绝对幅度的 0.004 作门限，起音均在前 4 毫秒内。无窗口测试检查了声音导入、静音和声道抢占。未在作者的扬声器上试听。

### 巡山与落招

0.2.1 用第 24 个短音效播放位承接巡山王落招。入场声、落招声与警报分开，连续落招的同类音效合并，减少圈阵同时生效时的叠声。新增 12 个 24 kHz、16 位单声道音效，导入的 QOA 数据合计 75,428 字节。

`patrol_foley.gd` 在每关实际触发出场和落招，带入受伤、警报、连斩、相生、剑潮等同帧声部，按各自的音量和音高解码复核。十声部重叠的六组峰值均未超过 −4.3 dBFS。此项未混入音乐，未测实物扬声器。

### 四组新法宝

鹰翼先破风，虎啸从落地的低频起来。金蜂追刺带有连续振翅声，传毒时接上短促湿响。潮闸截羽后的三次拨弦与三支弩箭呼应。锻剑砧把锤头击中和金属余震分开，重剑追击时能听到第二道切风。

32 个新增文件均为 24 kHz、16 位单声道，合计 15.348 秒。时长 217 至 830 毫秒，峰值 −8.18 至 −4.88 dBFS，起音最迟 4.21 毫秒。重新生成后逐文件比对一致。同一帧里打中多个目标时，先合并同类声音，再按当时位置和招式调节音量。

### 刀锋与收招

单次斩中交替用三种刀锋声。一次扫倒一群时，集中响一次，收招、破境和连斩落印另走一路。这样既能听到斩中，也能听清身后的危险提示。

新增 10 条音效共 3.774 秒，导入后的 QOA 数据共 36,880 字节。解码后最迟 3.04 毫秒起音，尾音不高于 −64 dBFS。游戏最多同时用 26 个短音效播放位。`cut_mix.gd` 测了 15 组十二声部叠放，最高峰值 −2.1 dBFS。此项只测动作声。全库共 206 条短音效，原始时长合计 111.741 秒。

## 复现音效

单独重制 0.2.1 的 12 个巡山音效可用 `patrol_foley.py`。重制 32 个新法宝与相生音效可用 `constellation_foley.py`。两者都能用 `--out` 指定校样目录。0.2 的 13 个相生和剑潮音效由 `accord_foley.py` 生成。重制完整音效库还需 SciPy、SoundFile 和上表固定版本的 Earshot。按该版本的依赖清单准备本地环境，确保 `from earshot.make import make` 可导入。从仓库根目录执行下列命令，会重新写入短音效和场景循环。已有的配乐文件保持原样。

```powershell
python authoring/earshot_bank.py
python authoring/foley.py --out review/dry
python authoring/vault_foley.py --out review/dry
python authoring/pavilion_mix.py
python authoring/accord_foley.py
python authoring/patrol_foley.py
python authoring/constellation_foley.py
python authoring/cleave_foley.py
godot --headless --path kunlun --import
godot --headless --path kunlun --script res://tests/soundscape.gd
godot --headless --path kunlun --script res://tests/vault_audio.gd
godot --headless --path kunlun --script res://tests/patrol_foley.gd
godot --headless --path kunlun --script res://tests/cut_mix.gd
```

第一步生成 64 个基础片段并登记映射。中间文件在 `review/foley/` 和 `review/dry/`。需要完全重新合成时使用新的工作副本，已有片段会被复用。最后的检查表在 `review/foley/check.csv`，记录时长、峰值、均方根及起音位置。

## 0.1.1 听检

逐一检查短音效的重复数据、削波、首尾和导入循环模式。139 个 WAV 共约 80.4 秒，文件中最高采样峰值约为 −2.5 dBFS，首尾采样均归零。三首音乐与六条场景声都按循环导入。试听时另检查瞬步、打铁、枪尖、木桥脚步、连续开匣、首领断招、百斩和万宝齐鸣的层次。自动测试覆盖音乐切换、静音独立性、失焦和声道复用。音量结果是文件电平，不能代替不同耳机与手机外放的实听。
