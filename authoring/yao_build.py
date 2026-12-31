"""《一念斩万妖》妖兽模型。Blender 4.4.3，X 向前，Z 向上。

在仓库根目录读取 art/incursion.blend 中已编辑的部件并导出动作源件。
    blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P authoring/yao_build.py -- incursion source

把 incursion 换成 captains 或 patrol 即可分别导出精英和巡山妖王。
省略 source 会按造型脚本重建并覆盖对应的 art/<组名>.blend。
若只想检查几只造型，把组名和 source 换成编号列表，例如 -- 37 49 55。
单独指定编号只写预览数据，保留所有 .blend 文件。

01–36 的各组依次共用 review/yao.klm，逐组运行 kunlun/tests/bake_yao.gd。
37–60 的各组独立写入 review/swarm/models/<组名>.klm。发力点见
authoring/yao_sockets.json。先用 kunlun/tests/bake_incursion.gd 生成关节
动作，再用 authoring/ink_cels.cjs 把同一组模型和动作绘成像素图集。
"""
from pathlib import Path
import sys
from array import array
import struct
import bpy
from math import sqrt
from mathutils import Vector as V

here=Path(__file__).resolve().parent
root=here.parent
outdir=root/'review'
outdir.mkdir(exist_ok=True)
exec(compile((here/'mesh_primitives.py').read_text('utf8'),'mesh_primitives.py','exec'))
for sheet in ('yao_common.py','yao_animals.py','yao_elites.py','yao_lords.py',
              'yao_regions.py','yao_captains.py','yao_native.py','yao_ancients.py',
              'yao_wardens.py','yao_incursion.py','yao_incursion_elite.py','yao_incursion_patrol.py'):
    filename=here/sheet
    if filename.exists():exec(compile(filename.read_text('utf8'),sheet,'exec'))

args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
groups={'menagerie':range(1,16),'pacts':range(16,28),'native':range(28,31),'ancients':range(31,34),
        'wardens':range(34,37),'incursion':range(37,49),'captains':range(49,55),'patrol':range(55,61)}
pack=next((tag for tag in args if tag in groups),'menagerie')
if pack in args:args.remove(pack)
source=args==['source']
preview=bool(args) and not source
if preview and not all(i.isdecimal() and 0<int(i)<len(names) for i in args):
    raise ValueError('请选择一个模型组和可选的 source，或提供要预览的妖兽编号。')
ids=tuple(dict.fromkeys(map(int,args))) if preview else groups[pack]
target=outdir/'yao.klm'
if max(ids)>=37:
    outdir=outdir/'swarm'/'models'
    outdir.mkdir(parents=True,exist_ok=True)
    target=outdir/('preview.klm' if preview else pack+'.klm')
file=root/'art'/(pack+'.blend')
if source:
    bpy.ops.wm.open_mainfile(filepath=str(file),load_ui=False,use_scripts=False)
else:
    for index in ids:
        species(index)
        globals()['model_'+str(index)]()
    if not preview:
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
# Publish a complete KLM together. A reader can still use the last good
# export if an invalid part stops the current pass.
pending=target.with_suffix('.klm.tmp')
with pending.open('wb') as w:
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
pending.replace(target)
print('YAO',len(parts),'parts',total,'triangles',target.relative_to(root))
