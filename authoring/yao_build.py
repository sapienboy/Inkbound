"""Author the 36 living ink figures, in Blender 4.4 (Z up, forward X).
Full rebuild: blender -b --factory-startup --python-exit-code 1 -P authoring/yao_build.py
Run once without args for menagerie.blend (1..15), then -- pacts for pacts.blend (16..27).
The -- native option builds the new wolf, raven and horned charger in native.blend (28..30).
Use -- wardens for the three ridge challengers in wardens.blend (34..36).
Use -- ancients for the raven, moon wolf and mountain lord in ancients.blend (31..33).
Bake each collection in Godot before producing the next binary export.
Use -- followed by ids for a scratch preview, or -- source to export edited original parts.
Partial bakes update review/ only. The Godot exporter reads that binary directly.
"""
from pathlib import Path
import sys
from array import array
import struct
import bpy
from math import atan2,sqrt
from mathutils import Vector as V

here=Path(__file__).resolve().parent
root=here.parent
outdir=root/'review'
outdir.mkdir(exist_ok=True)
exec(compile((here/'mesh_primitives.py').read_text('utf8'),'mesh_primitives.py','exec'))
for sheet in ('yao_common.py','yao_animals.py','yao_elites.py','yao_lords.py','yao_regions.py','yao_captains.py','yao_native.py','yao_ancients.py','yao_wardens.py'):
    filename=here/sheet
    if filename.exists():exec(compile(filename.read_text('utf8'),sheet,'exec'))

args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
pack=next((group_id for group_id in ('pacts','native','ancients','wardens') if group_id in args),'menagerie')
if pack in args:args.remove(pack)
ids={'menagerie':range(1,16),'pacts':range(16,28),'native':range(28,31),'ancients':range(31,34),'wardens':range(34,37)}[pack]
file=root/'art'/(pack+'.blend')
if 'source' in args:
    bpy.ops.wm.open_mainfile(filepath=str(file),load_ui=False,use_scripts=False)
else:
    for index in ([int(i) for i in args] if args else ids):
        species(index)
        globals()['model_'+str(index)]()
    if not args:
        bpy.context.preferences.filepaths.save_version=0
        scene.render.filepath='//render/'+pack+'.png'
        scene.render.use_stamp_filename=False
        bpy.ops.wm.save_as_mainfile(filepath=str(file),compress=True,relative_remap=False)

def vec(v):return v[0],v[2],-v[1]
def string(w,value):
    b=value.encode('utf8')
    w.write(struct.pack('<H',len(b))+b)
parts=[a for a in bpy.context.scene.objects if a.type=='MESH' and 'wild_part' in a]
parts.sort(key=lambda x:x['web_mesh'])
total=0
with (outdir/'yao.klm').open('wb') as w:
    w.write(b'YAO1'+struct.pack('<I',len(parts)))
    for item in parts:
        data=item.data
        data.calc_loop_triangles()
        attr=data.color_attributes.get('丹青')
        key=item['web_mesh']
        string(w,key)
        string(w,item.parent['web_mesh'] if item.parent else '')
        lookup={}
        verts,normals,tints,indices=[array(t) for t in 'fffI']
        norm=data.corner_normals
        for tri in data.loop_triangles:
            for corner in reversed(tri.loops):
                i=data.loops[corner].vertex_index
                rgb=tuple(attr.data[corner].color_srgb[:3]) if attr else (.7,.72,.675)
                N=vec(norm[corner].vector)
                pk=(i,*[round(s*127) for s in N],*[round(c*255) for c in rgb])
                if pk not in lookup:
                    lookup[pk]=len(lookup)
                    verts.extend(vec(data.vertices[i].co))
                    normals.extend(N)
                    tints.extend((*rgb,1.))
                indices.append(lookup[pk])
        w.write(struct.pack('<fffII',*vec(item['web_pivot']),len(lookup),len(indices)))
        for buf in [verts,normals,tints,indices]:w.write(buf.tobytes())
        total+=len(indices)//3
print('YAO',len(parts),'parts',total,'triangles')
