"""Blender 4.4.3 -> Godot 4.5.1. Meshes stay editable, without a JS runtime."""
import bpy,sys,math,struct
from pathlib import Path
from array import array
D=Path(__file__).resolve().parents[1]
records={}
for src in ('Inkbound','sculpt','spirits','hero','river','armory'):
    if not (D/'art'/(src+'.blend')).exists():continue
    bpy.ops.wm.open_mainfile(filepath=str(D/'art'/(src+'.blend')),load_ui=False)
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH' or 'web_pivot' not in ob:continue
        name=ob.get('web_mesh',ob.name)
        if src=='Inkbound' and name not in ('sword','king','fist-1','fist1','rock','reed','stele','relic','plum','gate','lamp','cliff'):continue
        parent=ob.parent.get('web_mesh',ob.parent.name) if ob.parent and ob.parent.type=='MESH' else ''
        me=ob.data
        me.calc_loop_triangles()
        def channel(x):
            return min(1,max(0,x*12.92 if x<=.0031308 else 1.055*x**(1/2.4)-.055))
        mat=[tuple(channel(v) for v in m.diffuse_color[:3]) for m in me.materials]
        if src=='sculpt':mat=[tuple(v/255 for v in bytes.fromhex(m.name.split()[-1])) for m in me.materials]
        attribute=me.color_attributes.get('ink') if src=='hero' else me.color_attributes.get('丹青')
        def vec(v): return v[0],v[2],-v[1]
        data,lookup,points,normals,colors,indices=bytearray(),{},array('f'),array('f'),array('f'),array('I')
        for tri in me.loop_triangles:
            for ix in reversed(tri.loops):
                vi=me.loops[ix].vertex_index
                xyz=vec(me.vertices[vi].co)
                norm=vec(me.corner_normals[ix].vector)
                if attribute:
                    col=tuple(attribute.data[ix if attribute.domain=='CORNER' else vi].color_srgb[:3])
                else:col=mat[tri.material_index]
                ident=(vi,*(round(a*127) for a in norm),*(round(a*255) for a in col))
                if ident not in lookup:
                    lookup[ident]=len(lookup)
                    points.extend(xyz);normals.extend(norm);colors.extend((*col,1.))
                indices.append(lookup[ident])
        for key in (name,parent):
            b=key.encode('utf8')
            data+=struct.pack('<H',len(b))+b
        data+=struct.pack('<fffII',*vec(ob['web_pivot']),len(lookup),len(indices)//3)
        for a in (points,normals,colors,indices):
            data+=a.tobytes()
        print(src,name,len(lookup),len(indices)//3,parent,flush=True)
        records[name]=data
if len(records)<38:raise ValueError(list(records))
with (D/'review'/'bake.klm').open('wb') as file:
    file.write(b'KLN1'+struct.pack('<I',len(records)))
    for b in records.values():file.write(b)
print(len(records),'mesh parts exported')
