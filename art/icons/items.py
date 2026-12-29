"""Model and render the six relics. Blender 4.4.3, metres, Cycles studio lighting.
Use blender -b -t 12 --factory-startup -P items.py -- 0 1 2 3 4 5.
"""
import math,random,bpy,sys,os
from pathlib import Path
from mathutils import Matrix,Vector,Quaternion
from math import sin,cos,pi,sqrt,radians as deg
D=Path(__file__).resolve().parent
TAU=pi*2;V=Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
r=random.Random(79)
def rgb(c):
    return tuple(pow((int(c[i:i+2],16)/255+.055)/1.055,2.4) for i in [0,2,4])+(1.,)
def enamel(name,c,metal=.27,rough=.36,patina=None,grit=.17,light=.0):
    a=bpy.data.materials.new(name);a.diffuse_color=rgb(c);a.metallic=metal;a.roughness=rough;a.use_nodes=True
    N=a.node_tree.nodes;L=a.node_tree.links;bs=N.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=rgb(c)
    bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=rough
    if light>0:
        bs.inputs['Emission Color'].default_value=rgb(c)
        bs.inputs['Emission Strength'].default_value=light
    if patina:
        noise=N.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=6.6;noise.inputs['Detail'].default_value=5.2;noise.inputs['Roughness'].default_value=.624
        colors=N.new('ShaderNodeValToRGB');colors.color_ramp.elements[0].color=rgb(patina);colors.color_ramp.elements[0].position=.176
        colors.color_ramp.elements[1].color=rgb(c);colors.color_ramp.elements[1].position=.651
        L.new(noise.outputs['Fac'],colors.inputs[0]);L.new(colors.outputs[0],bs.inputs['Base Color'])
        if grit>0:
            detail=N.new('ShaderNodeTexNoise');detail.inputs['Scale'].default_value=90;detail.inputs['Detail'].default_value=3
            bump=N.new('ShaderNodeBump');bump.inputs['Strength'].default_value=grit;bump.inputs['Distance'].default_value=.008
            L.new(detail.outputs[0],bump.inputs['Height']);L.new(bump.outputs[0],bs.inputs['Normal'])
    return a
gold=enamel('流金','D69E50',.77,.281,'78421F')
bronze=enamel('古铜','B87A39',.86,.349,'3B4B42',.29)
bright=enamel('描金','FFC967',.68,.207,'BD7831',.06,.038)
dark=enamel('乌金','43302D',.69,.298,'141C22')
black=enamel('墨玉','192134',.6,.271,'0B1019')
jade=enamel('青玉','0B6469',.39,.278,'0D2132')
cyan=enamel('绿松石','11BCAF',.41,.238,'166970',.081,.091)
pearl=enamel('月白','E9F6EF',.55,.241,'AFC8D2',.08)
silver=enamel('剑脊','779DAE',.72,.221,'334C66',.087)
red=enamel('朱砂','B7261B',.21,.364,'671320')
crim=enamel('绯缨','EF4024',.07,.389,'6C0B13',.12,.05)
ember=enamel('朱釉','F64B0B',.19,.29,'99311A',.132,.053)
flame=enamel('焱','FF9519',.16,.27,'F34804',.05,.29)
lemon=enamel('焰心','FFD875',.08,.22,None,0,.486)
purple=enamel('紫玉','6442A7',.39,.242,'1E123A')
violet=enamel('紫霄','AE7BFF',.37,.211,'5E30A2',.072,.256)
bolt=enamel('闪光','F8E4FF',.41,.219,None,0,.621)
ice=enamel('玄冰','4BBEE3',.41,.201,'1D4087',.081,.086)
frost=enamel('凝霜','B9F5FA',.31,.223,'70BACD',.077,.143)
depth=enamel('寒潭','245484',.48,.229,'232A58',.064,.058)
sky=enamel('水月','73DFEB',.31,.249,'152D6F',.043,.141)
ALL=[];SC=[]
def start(num,title):
    global root,collection,sc
    sc=bpy.context.scene if num==0 else bpy.data.scenes.new(title)
    SC.append(sc);sc.name=str(num)+'  '+title
    collection=bpy.data.collections.new(sc.name+' · 器身')
    sc.collection.children.link(collection)
    root=bpy.data.objects.new(title,None);root.empty_display_type='CIRCLE';root.empty_display_size=.115
    collection.objects.link(root)
def mesh(label,points,faces,mat,smooth=True,bevel=0,parent=None):
    data=bpy.data.meshes.new(label)
    data.from_pydata(points,[],faces)
    if isinstance(mat,(list,tuple)):
        materials=list(dict.fromkeys(mat))
        for m in materials:data.materials.append(m)
        for f,m in zip(data.polygons,mat):f.material_index=materials.index(m)
    else:data.materials.append(mat)
    if smooth:
        for f in data.polygons:f.use_smooth=True
    data.update()
    ob=bpy.data.objects.new(label,data);collection.objects.link(ob);ob.parent=parent or root
    if bevel:
        b=ob.modifiers.new('抛光棱线','BEVEL');b.width=bevel;b.segments=3;b.limit_method='ANGLE';b.harden_normals=True
        norm=ob.modifiers.new('表面法线','WEIGHTED_NORMAL');norm.keep_sharp=True
    return ob
def loft(rr,c,name='饰面',cap=True,smooth=True,bevel=0,parent=None):
    n=len(rr[0]);F=[];P=[];C=[]
    for ring in rr:P.extend(ring)
    for j in range(len(rr)-1):
        for k in range(n):
            a=j*n+k;b=j*n+(k+1)%n;F.append([a,b,b+n,a+n])
            C.append(c(k,j) if callable(c) else c)
    if cap:
        F+=[list(reversed(range(n))),list(range(len(P)-n,len(P)))]
        C+=[C[0],C[-1]]
    return mesh(name,P,F,C,smooth,bevel,parent)
def stack(sections,c,n=36,name='器身',parent=None,smooth=True,cap=True):
    return loft([[(x+w*cos(i*TAU/n),y+d*sin(i*TAU/n),z)for i in range(n)] for x,y,z,w,d in sections],c,name,cap,smooth,0,parent)
def turn(rr,c,name='旋体',n=64,xy=(0,0),parent=None,cap=True):
    return stack([(xy[0],xy[1],z,w,w) for z,w in rr],c,n,name,parent,True,cap)
def box(p,size,c,bevel=.02,name='器座',parent=None):
    x,y,z=p;w,d,h=[q*.5 for q in size]
    return loft([[(x+w*a,y+d*b,z+h*v) for a,b in [(1,1),(-1,1),(-1,-1),(1,-1)]] for v in [-1,1]],c,name,True,False,bevel,parent)
def sample(pts,t):
    p=t*(len(pts)-1);i=min(len(pts)-2,max(0,int(p)));f=p-i
    x,y,a,b=pts[i],pts[i+1],pts[max(0,i-1)],pts[min(i+2,len(pts)-1)]
    return x+.5*f*(y-a+f*(2*a-5*x+4*y-b+f*(3*(x-y)+b-a)))
def curve(pts,rr,c,n=9,res=5,name='云纹',parent=None,cap=True):
    pts=list(map(V,pts));m=(len(pts)-1)*res;P=[sample(pts,i/m) for i in range(m+1)]
    if type(rr) in (int,float):rr=[rr]*len(pts)
    off=(P[1]-P[0]).orthogonal().normalized();rings=[]
    for i,p in enumerate(P):
        t=(P[min(m,i+1)]-P[max(0,i-1)]).normalized()
        if abs(off.dot(t))>.998:off=t.orthogonal().normalized()
        cr=t.cross(off).normalized();off=cr.cross(t).normalized();w=max(.0001,sample(rr,i/m))
        rings.append([tuple(p+w*(off*cos(k*TAU/n)+cr*sin(k*TAU/n))) for k in range(n)])
    return loft(rings,c,name,cap,True,0,parent)
def loop(p,w,d,r,c,angle0=0,angle1=TAU,flat=False,name='环',n=48,parent=None):
    x,y,z=p
    angles=[angle0+(angle1-angle0)*j/n for j in range(n+1)]
    pts=[(x+w*cos(a),y+d*sin(a),z) if flat else (x+w*cos(a),y,z+d*sin(a)) for a in angles]
    return curve(pts,r,c,9,1,name,parent,abs(angle0-angle1)<TAU-.01)
def gem(p,r,c,n=16,m=8,name='珠',parent=None):
    x,y,z=p
    w,d,h=(r,r,r) if type(r) in (int,float) else r
    return stack([(x,y,z+h*sin(a),w*cos(a),d*cos(a)) for a in [pi*.996*(k/m-.5) for k in range(m+1)]],c,n,name,parent)
def newpart(name,loc=(0,0,0),rot=(0,0,0),sz=1,parent=None):
    ob=bpy.data.objects.new(name,None);collection.objects.link(ob)
    ob.parent=parent or root;ob.location=loc;ob.rotation_euler=rot;ob.scale=(sz,)*3
    return ob
def ribbon(P,ws,c,trim=bright,name='丝绦',parent=None,n=36,tilt=.3):
    P=list(map(V,P))
    pts=[sample(P,k/n) for k in range(n+1)]
    rr=[]
    for i,p in enumerate(pts):
        t=(pts[min(i+1,n)]-pts[max(i-1,0)]).normalized()
        axis=(V((0,-1,0)).cross(t).normalized()+V((0,.21*sin(i*.25)+tilt,0))).normalized()
        norm=t.cross(axis).normalized()
        w=sample(ws,i/n)
        rr.append([tuple(p+axis*w*u+norm*w*v) for u,v in [(-1,-.086),(0,-.204),(1,-.086),(1,.086),(0,.204),(-1,.086)]])
    loft(rr,c,name,True,True,0,parent)
    if trim:curve([row[2] for row in rr],[max(.001,.061*sample(ws,i/n)) for i in range(n+1)],trim,5,1,'丝边',parent)
def tassel(pts,c=crim,size=1.,n=17,parent=None):
    p=V(pts[0]);rseed=random.Random(len(pts)*78+n)
    gem(p,(.087*size,.083*size,.094*size),gold,parent=parent)
    for j in range(n):
        A=TAU*j/n;w=size*(.063+.072*(j%3)/3)
        q=[]
        for k,u in enumerate(pts):
            t=k/(len(pts)-1);q.append(V(u)+V((cos(A)*w*(.389+.561*t),sin(A)*w*.72,rseed.uniform(-.097,.079)*t)))
        curve(q,[.021*size*(1-.81*(k/(len(pts)-1))**2) for k in range(len(pts))],c if j%4 else red,5,3,'缨',parent)
    gem(pts[1],(.092*size,.09*size,.068*size),bronze,parent=parent)
def frame(num,pose=(0,0,0),look=(.443,-1,.34)):
    root.rotation_euler=tuple(map(deg,pose))
    stage=bpy.data.collections.new(sc.name+' · 摄影棚');sc.collection.children.link(stage)
    world=bpy.data.worlds.new('柔光');world.use_nodes=True
    w=world.node_tree.nodes.get('Background');w.inputs['Color'].default_value=(.428,.479,.537,1);w.inputs['Strength'].default_value=.469
    sc.world=world
    sc.render.engine='CYCLES'
    sc.cycles.samples=16;sc.cycles.use_denoising=True;sc.cycles.max_bounces=4
    sc.render.resolution_percentage=100;sc.render.resolution_x=sc.render.resolution_y=384
    sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.film_transparent=True;sc.render.image_settings.color_depth='8'
    sc.render.image_settings.compression=68;sc.render.filepath=str(D.parents[1]/'kunlun'/'assets'/'gear'/(str(num)+'.png'))
    sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast';sc.view_settings.exposure=.08
    def lamp(label,pos,c,power,x,y):
        light=bpy.data.lights.new(label,'AREA');light.energy=power;light.shape='RECTANGLE';light.size=x;light.size_y=y
        light.color=c
        ob=bpy.data.objects.new(label,light);stage.objects.link(ob)
        ob.location=pos;ob.rotation_euler=(-V(pos)).to_track_quat('-Z','Y').to_euler()
    lamp('晨光',(-3.5,-4.6,5.6),(1,.855,.686),651,3.15,2.47)
    lamp('冰光',(3.1,-2.44,1.22),(.545,.758,1.),315,1.29,3.6)
    lamp('轮廓',(1.673,1.803,3.53),(1,.87,.653),675,2.44,2.39)
    lamp('窗光',(-2.,.22,.07),(.69,.819,1),156,1.,3.85)
    lamp('回光',(-.79,-1.63,-2.52),(1,.517,.265),69,2.,2.)
    data=bpy.data.cameras.new('独幅');data.type='ORTHO'
    cam=bpy.data.objects.new('相机',data);stage.objects.link(cam);sc.camera=cam
    direct=V(look).normalized();quat=(-direct).to_track_quat('-Z','Y')
    cam.rotation_euler=quat.to_euler()
    sc.view_layers[0].update()
    pts=[quat.inverted()@(o.matrix_world@v.co) for o in collection.objects if o.type=='MESH' for v in o.data.vertices]
    pos=V((0,0,0));length=.0
    for j in range(3):
        a,b=min(v[j] for v in pts),max(v[j] for v in pts)
        pos[j]=(a+b)*.5
        if j<2:length=max(b-a,length)
    data.ortho_scale=length/.905
    cam.location=(quat@pos)+direct*10
    sc['relic_index']=num
    print(sc.name,len(pts),round(length,3))
