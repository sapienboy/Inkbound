"""Render the actual 24 sculptures for the 640 x 360 combat viewport.
blender -b art/icons/vault.blend -t 8 --python-exit-code 1 -P art/icons/vault_reels.py
Optional indices may follow --. Per-part transformations are temporary.
Godot assembles the straight RGBA tiles with tests/vault_atlas.gd.
"""
import bpy, math, sys
from pathlib import Path
from mathutils import Matrix, Vector
D=Path(__file__).resolve().parents[2]
OUT=D/'review'/'vault-cels'
OUT.mkdir(parents=True,exist_ok=True)
selected=set(map(int,sys.argv[sys.argv.index('--')+1:])) if '--' in sys.argv else set(range(18,42))
# Frame an arc of approach and recoil in the local axes of the lens. Sided
# props have less rotation. The flight angle itself follows the real attack.
angles=[(22,-18),(-23,23),(36,12),(36,-17),(66,12),(-29,24),
        (32,19),(-26,14),(-30,24),(34,-17),(28,16),(-21,18),
        (22,-13),(43,19),(-26,15),(23,21),(24,18),(40,16),
        (-20,-18),(-39,20),(36,13),(-26,25),(34,-12),(36,41)]
for sc in sorted(bpy.data.scenes,key=lambda s:s['relic_index']):
    index=sc['relic_index']
    if index not in selected:continue
    bpy.context.window.scene=sc
    sc.view_layers[0].update()
    cam=sc.camera
    root=next(o for o in sc.objects if not o.parent and o.type=='EMPTY')
    sc.render.resolution_x=112
    sc.render.resolution_y=112
    sc.cycles.samples=9
    sc.cycles.max_bounces=2
    sc.view_settings.exposure=-.314
    sc.render.use_persistent_data=True
    original=root.matrix_basis.copy()
    lens=cam.matrix_basis.to_3x3()
    pivot=cam.matrix_basis@Vector((0,0,-10.))
    yaw,pitch=map(math.radians,angles[index-18])
    cam.data.ortho_scale*=1.173
    # Click the bevels, raise the tongues of flame, and let the wind play
    # through fur, horsehair, tassels and cloth as the object turns.
    meshes=[(o,o.matrix_basis.copy()) for o in sc.objects if o.type=='MESH']
    for f in range(12):
        t=math.tau*f/12
        rot=Matrix.Rotation(yaw*math.sin(t),3,lens.col[1])@Matrix.Rotation(pitch*math.cos(t),3,lens.col[0])
        if index in (27,41):rot=rot@Matrix.Rotation(math.sin(t)*.412,3,lens.col[2])
        root.matrix_basis=Matrix.Translation(pivot)@rot.to_4x4()@Matrix.Translation(-pivot)@original
        for i,(ob,home) in enumerate(meshes):
            if ob.name.startswith(('缨','丝绦','丝边','白麈丝')):
                # Bend only about the anchored root.
                root_point=ob.data.vertices[0].co
                turn=Matrix.Rotation(.109*math.sin(t+1.722),4,'Y')
                ob.matrix_basis=home@Matrix.Translation(root_point)@turn@Matrix.Translation(-root_point)
            elif ob.name.startswith('火芯'):
                ob.matrix_basis=home@Matrix.Diagonal((1.,1.,1.+.126*math.cos(2*t+i*.3),1.))
            elif ob.name.startswith('毒烟'):
                ob.matrix_basis=home@Matrix.Rotation(.646*math.sin(t),4,'Z')
            elif ob.name.startswith('甲片'):
                ob.matrix_basis=home@Matrix.Translation(Vector((0.,-.016*math.cos(t+i*.137),0.)))
        sc.render.filepath=str(OUT/(str(index)+'-'+str(f)+'.png'))
        bpy.ops.render.render(write_still=True,scene=sc.name)
    print("REEL",index,"complete",flush=True)
    sc.render.use_persistent_data=False
