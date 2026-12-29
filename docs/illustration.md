# 山水卷底画记录

![卷轴内的留白山水](../kunlun/assets/court/landscape.png)

`kunlun/assets/court/landscape.png` 是为本作生成的一幅横向纸本山水。使用 OpenAI 图像生成工具，底画不带文字。画面上方用梅梢和远雁压住两角，下方给山寺、松树与云气留边。标题、卡片、印章、地图、法宝、字形和选框由 Godot 另绘，运行时各自取实际数据。战场单独建模和渲染。

## 生成提示

```text
Use case: illustration-story
Asset type: a premium original illustrated, subtle paper background for a horizontal Chinese xianxia pixel-art game's inventory, pause and map pages. A single 16:9 bleed illustration, landscape wide.
A completely open expanse of warm off-white ivory Xuan rice paper, restrained cool blue-grey aged sumi wash. There is NO interface, nothing to read. 85 percent uninterrupted blank negative space. Place very delicate tiny Song Chinese shanshui scenery along the bottom edge only. Two lower corners have finely constructed thin brush and crisp pixel-cluster cliffs, weathered pines and mountain temples suspended above winding banks of pale ink mist; a red-leafed maple on a single needle-like promontory far to the bottom right. Mountain edges only climb to 22 percent of picture height at the extreme sides. The center bottom is bright, sparse, with nearly invisible distant ridges behind the haze, a few thin broken gold lines of wind. At top left edge a thin branch of ink plum blossom with just 6 vermilion pixel petals reaches in as an asymmetrical accent. At top right edge a small distant chevron of four flying wild geese and quiet cloud strokes in desaturated blue grey. Keep all decorative elements very near the edges. The whole field behind the center and upper center is warm clean fibrous rice paper. Inspired by meticulous Chinese album painting translated to tasteful, crisp high-end HD-2D pixel art, patches of cold mineral blue and smoky ink, hand-placed square pixel clusters and stair-stepped one pixel linework, natural atmospheric depth, mature and painterly. Understated decorative stationery, beautifully detailed at close inspection. Extremely restricted color palette. No calligraphy, absolutely no text, stamps, logos, characters, panels, boxes, border, frame, fold or watermark. No gradients or big dark areas in the center.
```

底图只用于菜单。实机重点检查梅枝是否压住左上计数、底部山石是否妨碍选项、手机横屏三个说明框能否排下。计数使用独立墨条，文字所在区域保留浅底。
