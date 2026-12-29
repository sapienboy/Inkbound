"""Pigmented mesh primitives for the optional Blender workshop."""
import bpy,math,struct,base64,json,os,sys
from pathlib import Path
from math import sin,cos,pi
from mathutils import Vector as V
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
materials={};objs={};pivots={};asset={}
def material(col):
    if col not in materials:
        m=bpy.data.materials.new('矿色 · '+col)
        srgb=[int(col[i:i+2],16)/255 for i in (0,2,4)]
        m.diffuse_color=[f/12.92 if f<=.04045 else ((f+.055)/1.055)**2.4 for f in srgb]+[1]
        m.roughness=.76
        materials[col]=m
    return materials[col]
def group(name,pos):
    global C,offset
    C=bpy.data.collections.new(name);scene.collection.children.link(C);offset=V(pos)
def begin():
    global vs,polys,colors
    vs=[];polys=[];colors=[]
def face(points,col):
    n=len(vs);vs.extend(points);polys.append(tuple(range(n,len(vs))));colors.append(col)
def sweep(rows,col,closed=True,caps=True):
    n=len(rows[0]);base=len(vs)
    for row in rows:
        assert len(row)==n
        vs.extend(row)
    for j in range(len(rows)-1):
        for i in range(n if closed else n-1):
            a=base+j*n+i;b=base+j*n+(i+1)%n
            polys.append((a,b,b+n,a+n))
            colors.append(col(i,j) if callable(col) else col)
    if caps and closed:
        polys.append(tuple(reversed(range(base,base+n))))
        polys.append(tuple(range(len(vs)-n,len(vs))))
        colors.extend([col(0,0) if callable(col) else col,col(0,len(rows)-2) if callable(col) else col])
def tube(knots,col,n=6,caps=True,elliptic=1):
    pts=[V(row[:3]) for row in knots]
    u=(pts[-1]-pts[0]).orthogonal().normalized()
    rows=[]
    for j,p in enumerate(pts):
        t=(pts[min(j+1,len(pts)-1)]-pts[max(j-1,0)]).normalized()
        v=t.cross(u).normalized();u=v.cross(t).normalized()
        rows.append([p+knots[j][3]*(u*cos(i*2*pi/n)+v*(elliptic*sin(i*2*pi/n))) for i in range(n)])
    sweep(rows,col,caps=caps)
def body(sections,col,n=10):
    rows=[]
    for x,z,w,h in sections:
        rows.append([(x,w*cos(2*pi*i/n),z+h*sin(2*pi*i/n)) for i in range(n)])
    sweep(rows,col)
def limb(sections,col,n=7):
    rows=[]
    for x,y,z,w,h in reversed(sections):
        rows.append([(x+w*cos(2*pi*i/n),y+h*sin(2*pi*i/n),z) for i in range(n)])
    sweep(rows,col)
def spline(knots,n=2):
    vals=[V(row) for row in knots];out=[]
    for i in range(len(vals)-1):
        p=vals[max(0,i-1)];a,b=vals[i:i+2];q=vals[min(len(vals)-1,i+2)]
        for k in range(n):
            t=k/n
            u=(2*a+(b-p)*t+(2*p-5*a+4*b-q)*t*t+(-p+3*a-3*b+q)*t*t*t)*.5
            out.append((u.x,u.y,u.z,max(.00085,u.w)))
    out.append(tuple(vals[-1]))
    return out
def plume(sections,normal,col,col2=None,curve=.27):
    # Broad raised brush clumps. Local width orthogonal to the growth direction.
    if sections[-1][0]<-1.25 and sections[0][2]>.4:sections=spline(sections,2)
    P=[V(q[:3]) for q in sections]
    rows=[]
    for i,q in enumerate(P):
        tangent=(P[min(i+1,len(P)-1)]-P[max(0,i-1)]).normalized()
        width=tangent.cross(V(normal)).normalized()
        ridge=width.cross(tangent)
        w=sections[i][3]
        rows.append([q-width*w,q+ridge*w*curve,q+width*w])
    sweep(rows,lambda i,j:col if i==0 or not col2 else col2,False,False)
def wash(name,co,hexcolor):
    x,y,z=co;y=abs(y)
    old=tuple(bytes.fromhex(hexcolor))
    rice=(sin(y*43.173+5*x+z*29.25)*.048+cos(z*78.23+y*27.13+x*17.88)*.07+sin(z*11+y*4.4)*.05)
    val=1+rice
    if max(old)<140:
        val=1+rice*1.8
        if name=='tail':val*=1.22-.15*cos(x*4.)
        elif name=='hound':val*=.67+z*.448
        elif name.startswith('wing'):val*=1.119+.3*x
        elif name=='bird':val*=1.11+.23*x
    elif old[0]>old[1]*1.36:
        val*=.83+.147*cos(4*y)
    else:
        if name=='hound':val*=.76+.25*sin(x*7.34+3.287)**2
        else: val*=.855+.063*cos(y*5.87)
    return tuple(max(0,min(255,round(c*val))) for c in old)
def end(name,pivot=(0,0,0),parent=None):
    me=bpy.data.meshes.new(name)
    me.from_pydata([V(p)-V(pivot) for p in vs],[],polys)
    palette=list(dict.fromkeys(colors))
    for c in palette:me.materials.append(material(c))
    for p,c in zip(me.polygons,colors):
        p.material_index=palette.index(c)
        p.use_smooth=len(p.vertices)==4
    me.update();me.calc_loop_triangles()
    vcol=me.color_attributes.new(name="丹青",type="BYTE_COLOR",domain="CORNER")
    for f in me.polygons:
        for i in f.loop_indices:
            co=vs[me.loops[i].vertex_index]
            vcol.data[i].color_srgb=tuple(v/255 for v in wash(name,co,palette[f.material_index]))+(1.,)
    me.color_attributes.active_color=vcol
    ob=bpy.data.objects.new(name,me);C.objects.link(ob)
    ob['web_mesh']=name;ob['web_pivot']=pivot
    if parent:
        ob.parent=objs[parent];ob.location=V(pivot)-pivots[parent]
    else:ob.location=offset+V(pivot)
    objs[name]=ob;pivots[name]=V(pivot)
    print(name,len(me.loop_triangles))
    return ob
black='0E131B';jet='141F2A';coat='192936';coat2='243541';silk='354854';mist='526976';ice='91A4A6'
ivory='E4DFCC';bone='C9C8B4';frost='F3F1E1';stone='95A29C';brass='AE8548';umber='735338'
ember='F8451F';blood='A3271E';verm='D33927';smoke='4A393A'
def mirror(seq,s):
    return [(x,y*s,z,w) for x,y,z,w in seq]
