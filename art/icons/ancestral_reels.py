"""Run Blender in background on items.blend, then wonders.blend.
Reopen the physical relics as a small moving object, independent of the icon.
No geometry changes are saved to the original studios.
"""
import bpy, sys, math
from pathlib import Path
from mathutils import Matrix, Vector
out=Path(__file__).resolve().parents[2]/'review'/'master-poses'
out.mkdir(exist_ok=True,parents=True)
degrees=[(19,-11),(47,-16),(-29,13),(38,9),(26,28),(34,-5),
         (21,-19),(52,-29),(-27,-22),(23,14),(-37,17),(24,-11),
         (49,13),(-39,-17),(42,-29),(-19,24),(39,-19),(23,-16)]
picked=set(map(int,sys.argv[sys.argv.index('--')+1:])) if '--' in sys.argv else set(range(18))
for sc in bpy.data.scenes:
    if not sc.camera or not sc.name.split()[0].isdigit():continue
    id=int(sc.name.split()[0])
    if id not in picked:continue
    bpy.context.window.scene=sc
    sc.view_layers[0].update()
    root=next(o for o in sc.objects if not o.parent and o.type=='EMPTY')
    home=root.matrix_basis.copy()
    cam=sc.camera
    eye=cam.matrix_world
    lens=eye.to_3x3()
    mid=eye.translation+eye.to_quaternion() @ Vector((0,0,-(eye.translation-root.matrix_world.translation).length))
    local=Matrix.Translation(mid)
    sub=[(ob,ob.matrix_basis.copy()) for ob in sc.objects if ob.parent and ob.type=='EMPTY']
    # Per-part windup and recovery, applied before the whole relic tips.
    def pose(j):
        t=math.tau*j/16
        lift=math.sin(t)
        recoil=(1-math.cos(t))*.5
        yaw,pitch=[math.radians(v) for v in degrees[id]]
        roll=.123*math.sin(2*t)
        if id in (5,7,16):roll+=t
        if id in (11,9,10,6,17):roll+=.431*math.sin(t)
        a=Matrix.Rotation(yaw*lift,4,lens.col[1]) @ Matrix.Rotation(pitch*recoil,4,lens.col[0]) @ Matrix.Rotation(roll,4,lens.col[2])
        root.matrix_basis=local@a@local.inverted()@home
        for i,(ob,base) in enumerate(sub):
            s=1 if base.translation.x>=0 else -1
            if ob.name.startswith(('飞剑','羽箭','霜棱')):ob.matrix_basis=base@Matrix.Translation((0,0,.341*math.sin(t+i*1.443)))
            if ob.name.startswith('雁翎'):ob.matrix_basis=base@Matrix.Rotation(.282*lift*s,4,'Y')
            if ob.name.startswith('扇骨'):ob.matrix_basis=Matrix.Rotation(-recoil*ob.rotation_euler.y*.46,4,'Y')@base
            if ob.name.startswith('红莲瓣'):ob.matrix_basis=base@Matrix.Rotation(.229*lift,4,'X')
            if ob.name.startswith('月轨'):ob.matrix_basis=base@Matrix.Rotation(t,4,'Y')
            if ob.name.startswith('墨笔'):ob.matrix_basis=Matrix.Translation((.29*lift,.0,.182*math.sin(2*t)))@base
        sc.view_layers[0].update()
    cam.data.ortho_scale*=1.373 if id==1 else 1.25 if id in (0,2,5,6,7,10,11,16,17) else 1.161
    sc.render.resolution_x=sc.render.resolution_y=112
    sc.render.resolution_percentage=100
    sc.render.film_transparent=True
    sc.render.image_settings.file_format='PNG'
    sc.render.image_settings.color_mode='RGBA'
    sc.render.image_settings.color_depth='8'
    sc.cycles.samples=9
    sc.cycles.max_bounces=2
    sc.render.use_persistent_data=True
    sc.view_settings.exposure-=.192
    for f in range(16):
        pose(f)
        sc.render.filepath=str(out/f"{id}-{f}.png")
        bpy.ops.render.render(write_still=True,scene=sc.name)
    sc.render.use_persistent_data=False
    print('POSES',id,flush=True)
