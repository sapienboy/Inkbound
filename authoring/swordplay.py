"""Re-tailor the original Inkbound hero and separate the joints for cel baking.

blender -b --factory-startup --python-exit-code 1 -P authoring/swordplay.py
Builds art/swordplay.blend and review/swordplay.klm. -- source exports the
retouched file directly. The sculpt and armoury masters stay untouched.
Use Godot 4.5.1 after either Blender command (all distances are in metres):
godot --path kunlun --disable-vsync --script res://tests/bake_swordplay.gd
godot --path kunlun --headless --import
godot --path kunlun --headless --script res://tests/swordplay_atlas.gd
godot --path kunlun --script res://tests/swordplay_review.gd
godot --path kunlun --script res://tests/swordplay_review.gd -- mobile low
"""
from pathlib import Path
import sys,math,struct
from array import array
from mathutils import Vector as V
import bpy

here=Path(__file__).resolve().parent
base=here.parent
work=base/'review'
work.mkdir(exist_ok=True)
file=base/'art'/'swordplay.blend'
source={}
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []

def read(name):
    bpy.ops.wm.open_mainfile(filepath=str(base/'art'/(name+'.blend')),load_ui=False,use_scripts=False)
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH' or 'web_pivot' not in ob:continue
        code=ob['web_mesh']
        if name=='armory' and code!='spear':continue
        mesh=ob.data
        pivot=V(ob['web_pivot'])
        attr=mesh.color_attributes['ink' if name=='hero' else '丹青']
        vertices=[v.co+pivot for v in mesh.vertices]
        corner=attr.domain=='CORNER'
        faces=[(list(p.vertices), p.use_smooth,
                [tuple(attr.data[i if corner else mesh.loops[i].vertex_index].color_srgb) for i in p.loop_indices])
               for p in mesh.polygons]
        source[code]=(pivot,vertices,faces)

def start():
    global paint,first,smoothed
    begin()
    paint=[]
    first=0
    smoothed=[]

def reuse(name,a=0,b=None,shape=None,colour=None):
    """Contiguous, disconnected islands from hero.blend. Check for version drift."""
    global first
    pivot,points,faces=source[name]
    if b is None:b=len(points)
    assert len(polys)==first and b<=len(points)
    off=len(vs)-a
    vs.extend([(shape(i,p.copy()) if shape else p.copy()) for i,p in enumerate(points[a:b],a)])
    for indices,smooth,palette in faces:
        if a<=indices[0]<b:
            assert min(indices)>=a and max(indices)<b,(name,a,b,indices)
            polys.append([i+off for i in indices])
            paint.extend([(*colour(i,points[i],c),1.) for i,c in zip(indices,palette)] if colour else palette)
            smoothed.append(smooth)
    first=len(polys)

def finish(name,pivot,parent=None):
    mesh=bpy.data.meshes.new(name)
    origin=V(pivot)
    mesh.from_pydata([V(v)-origin for v in vs],[],polys)
    mesh.materials.append(ink_mat)
    for i,face in enumerate(mesh.polygons):
        face.use_smooth=smoothed[i] if i<first else len(face.vertices)==4
    mesh.update()
    col=mesh.color_attributes.new(name='丹青',type='BYTE_COLOR',domain='CORNER')
    for i,p in enumerate(mesh.polygons):
        if i<first:
            for k in p.loop_indices:col.data[k].color_srgb=paint[k]
        else:
            rgb=tuple(u/255. for u in bytes.fromhex(colors[i-first]))+(1.,)
            for k in p.loop_indices:col.data[k].color_srgb=rgb
    mesh.color_attributes.active_color=col
    item=bpy.data.objects.new(name,mesh)
    C.objects.link(item)
    item['silk_joint']=name
    item['pivot']=list(pivot)
    if parent:
        item.parent=objs[parent]
        item.location=origin-pivots[parent]
    else:item.location=origin
    objs[name]=item
    pivots[name]=origin
    start()
    return item

def make():
    global ink_mat
    ink_mat=bpy.data.materials.new('雪信 · 霜绢与松烟')
    ink_mat.use_nodes=True
    nodes=ink_mat.node_tree
    color=nodes.nodes.new('ShaderNodeVertexColor')
    color.layer_name='丹青'
    color.location=(-365,300)
    surface=nodes.nodes['Principled BSDF']
    surface.inputs['Roughness'].default_value=.91
    nodes.links.new(color.outputs['Color'],surface.inputs['Base Color'])
    for section in ('tailor','sword','seal'):
        globals()['make_'+section]()
    # The editable master opens in the sword stance. Spare hand shapes and
    # weapons remain independent named meshes available for the cel bake.
    bpy.context.view_layer.update()
    for part in ('gripL','pinch','scroll','palm','spear'):
        objs[part].hide_set(True)
        objs[part].hide_render=True
    for area in bpy.context.screen.areas:
        if area.type!='VIEW_3D':continue
        region=area.spaces.active
        region.overlay.show_relationship_lines=False
        region.shading.color_type='VERTEX'
        region.region_3d.view_perspective='ORTHO'
        region.region_3d.view_rotation=V((-.586,1.,-.361)).to_track_quat('-Z','Y')
        region.region_3d.view_distance=3.85
        region.region_3d.view_location=(.07,.0,1.07)
    bpy.context.preferences.filepaths.save_version=0
    scene.render.filepath='//render/swordplay.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(file),compress=True,relative_remap=False)

def export():
    def xyz(v):return v[0],v[2],-v[1]
    def key(w,string):
        b=string.encode('utf8')
        w.write(struct.pack('<H',len(b))+b)
    parts=sorted([ob for ob in bpy.context.scene.objects if 'silk_joint' in ob],
                 key=lambda ob:ob['silk_joint'])
    tris=0
    with (work/'swordplay.klm').open('wb') as out:
        out.write(b'INK1'+struct.pack('<I',len(parts)))
        for ob in parts:
            key(out,ob['silk_joint'])
            mesh=ob.data
            mesh.calc_loop_triangles()
            attr=mesh.color_attributes['丹青']
            vert,normals,tints,indices=[array(t) for t in 'fffI']
            table={}
            normal=mesh.corner_normals
            for tri in mesh.loop_triangles:
                for k in reversed(tri.loops):
                    i=mesh.loops[k].vertex_index
                    col=tuple(attr.data[k].color_srgb[:3])
                    n=xyz(normal[k].vector)
                    entry=(i,*[round(v*127.) for v in n],*[round(v*255.) for v in col])
                    if entry not in table:
                        table[entry]=len(table)
                        vert.extend(xyz(mesh.vertices[i].co))
                        normals.extend(n)
                        tints.extend((*col,1.))
                    indices.append(table[entry])
            out.write(struct.pack('<fffII',*xyz(ob['pivot']),len(table),len(indices)))
            for block in (vert,normals,tints,indices):out.write(block.tobytes())
            tris+=len(indices)//3
    print('SILK',len(parts),'parts',tris,'triangles',flush=True)

if 'source' in args:
    bpy.ops.wm.open_mainfile(filepath=str(file),load_ui=False,use_scripts=False)
else:
    read('hero')
    read('armory')
    for code in ('mesh_primitives.py','yao_common.py','swordplay_cloth.py'):
        exec(compile((here/code).read_text('utf8'),code,'exec'))
    make()
export()
