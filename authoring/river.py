"""A raised snow-clad Song-style bridge and a wayside shelter. Local X east, Y north."""
from pathlib import Path
import bpy,random,math,sys
from math import pi,sin,cos
D=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
rnd=random.Random(526)
def srgb_to_lin(v):return ((v+.055)/1.055)**2.4 if v>.04045 else v/12.92
def clear():
    global pts,faces,colors
    pts=[];faces=[];colors=[]
def face(arr,col):
    k=len(pts);pts.extend(arr);faces.append(list(range(k,k+len(arr))));colors.append(col)
def finish(name,offset=0.):
    scene=bpy.context.scene
    data=bpy.data.meshes.new(name);data.from_pydata(pts,[],faces);data.update()
    mats={}
    for c,p in zip(colors,data.polygons):
        if c not in mats:
            m=bpy.data.materials.new('雪霁 · '+c)
            m.diffuse_color=tuple(srgb_to_lin(v/255) for v in bytes.fromhex(c))+(1.,)
            mats[c]=len(data.materials);data.materials.append(m)
        p.material_index=mats[c]
    ob=bpy.data.objects.new(name,data)
    ob['web_mesh']=name;ob['web_pivot']=[0,0,0];ob.location.x=offset
    scene.collection.objects.link(ob)
    clear()
def z_at(y):return 1.38*max(0.,1-(y/6)**2)
def brick(x0,x1,y0,y1,z0,z1,top,side=None,sag=False):
    side=side or top
    a=[(x,y,z_at(y) if sag else 0.)for x,y in [(x0,y0),(x1,y0),(x1,y1),(x0,y1)]]
    low=[(x,y,z+z0) for x,y,z in a]
    up=[(x,y,z+z1) for x,y,z in a]
    face(up,top);face(low[::-1],side)
    for i in range(4):face([low[i-1],low[i],up[i],up[i-1]],side)
def cap(x,y,rings,col,n=8):
    prev=None
    for z,r in rings:
        p=[(x+r*cos((k+.5)*2*pi/n),y+r*sin((k+.5)*2*pi/n),z) for k in range(n)]
        if prev==None:face(p[::-1],col)
        else:
            for k in range(n):face([prev[k-1],prev[k],p[k],p[k-1]],col)
        prev=p
    face(prev,col)
white='E5E8DC';snow='CFD9D5';sill='56656B';wall='7E8983';dark='233340';rust='9D3F2E';gold='C28D4B'
clear()
for j in range(30):
    y=-6+j*.4
    brick(-3.52,3.52,y,y+.4,-.497,-.059,sill,dark,True)
    cuts=[-3.47]+[i*1.229+(j%2)*.591 for i in range(-2,3)]+[3.47]
    for x,b in zip(cuts,cuts[1:]):
        brick(x+.014,b-.017,y+.012,y+.383,-.071,.006,rnd.choice(['A1ABA5','A7B1AD','ADB6B0','B5BDB8','99A6A4']),wall,True)
    for s in [-1,1]:
        x=3.36*s
        for z0,z1,d,c in [(0.,.13,.276,wall),(.13,.19,.231,white),(.82,.94,.128,sill),(.94,1.011,.141,snow)]:
            brick(x-d,x+d,y,y+.4,z0,z1,c,sill,True)
        w=rnd.uniform(.088,.697)
        brick(min(s*3.23,s*(3.23-w)),max(s*3.23,s*(3.23-w)),y+.018,y+.4,.005,.024,snow,snow,True)
        if j%5:
            brick(x-.055,x+.055,y-.053,y+.053,.16,.834,wall,sill,True)
for j in range(7):
    y=j*2-6
    for x in [-3.36,3.36]:
        z=z_at(y)
        brick(x-.187,x+.187,y-.184,y+.184,z-.023,z+1.026,wall,sill)
        for h,r,c in [(.226,.23,wall),(.934,.216,dark),(1.023,.242,wall),(1.091,.243,white)]:
            brick(x-r,x+r,y-r,y+r,z+h,z+h+.069,c,c)
        cap(x,y,[(z+1.15,.071),(z+1.22,.178),(z+1.351,.102),(z+1.43,.024)],gold if j%2==0 else sill)
        if j in (0,6):
            cap(x,y,[(z+1.257,.112),(z+1.37,.161),(z+1.97,.147)],dark)
            cap(x,y,[(z+1.77,.17),(z+1.9,.238),(z+2.248,.234),(z+2.36,.169)],'FFC266')
            cap(x,y,[(z+2.32,.342),(z+2.421,.186),(z+2.526,.068)],dark)
            cap(x,y,[(z+2.393,.266),(z+2.441,.186),(z+2.56,.054)],white)
finish('bridge')
for i in range(6):
    a=(i+.5)*pi/3;x=2.03*cos(a);y=2.03*sin(a)
    cap(x,y,[(0,.294),(.391,.294),(.505,.169)],sill)
    cap(x,y,[(.492,.166),(.67,.137),(3.667,.141),(3.87,.234)],'712E2B')
    for h in [.66,3.46]:cap(x,y,[(h,.149),(h+.114,.15)],gold)
    for height,r in [(1.12,2.005),(3.178,2.04)]:
        if i in (1,4) and height<1.4:continue
        b=a+pi/3;dx,dy=cos(b)*r,sin(b)*r
        for j in range(15):
            q=j/14;cx=x+(dx-x)*q;cy=y+(dy-y)*q
            cap(cx,cy,[(height,.11),(height+.136,.11)],dark)
        for j in range(5):
            q=j/4;cx=x+(dx-x)*q;cy=y+(dy-y)*q
            cap(cx,cy,[(.26,.069),(height,.065)],sill if height<2 else '733126')
    for t,z,r in [(0.,0.,2.56),(.06,.114,2.69),(.172,.286,2.54)]:
        cap(0,0,[(z,r),(z+.118,r)],'808D93' if z<.1 else 'ACBAB7',6)
for k in range(6):
    a=(k+.5)*pi/3;b=a+pi/3
    def roof(u,v,dz):
        r=3.343*(1-v)+.123
        z=3.453+2.228*(v**2.12)+.48*abs(2*u-1)**3*(1-v)+dz
        return (r*((1-u)*cos(a)+u*cos(b)),r*((1-u)*sin(a)+u*sin(b)),z)
    for j in range(15):
        for i in range(19):
            f=i/19;g=(i+1)/19;v=j/15;w=(j+1)/15
            d=.029 if i%2 else 0.
            c=dark if j<2 else rnd.choice([sill,'405362','63757D']) if j<4 or i in (1,17) else rnd.choice([white,snow,'B4C0BF'])
            face([roof(f,v,d),roof(g,v,d),roof(g,w,.019),roof(f,w,.019)],c)
            face([roof(f,v,d),roof(f,v,-.131),roof(g,v,-.131),roof(g,v,d)],dark)
        px,py,pz=roof(.005,v,.05)
        cap(px,py,[(pz-.098,.156),(pz+.045,.151),(pz+.141,.062)],white if k%2 else gold)
    x,y,z=roof(.0,.111,-.01)
    cap(x,y,[(z-.797,.123),(z-.59,.22),(z-.326,.22),(z-.231,.106)],'E16930')
    for h in [-.791,-.306]:cap(x,y,[(z+h,.139),(z+h+.067,.139)],dark)
cap(0,0,[(5.61,.39),(5.848,.251),(5.94,.325),(6.284,.081),(6.41,.008)],gold)
finish('pavilion',9)
bpy.ops.wm.save_as_mainfile(filepath=str(D/'art'/'river.blend'),compress=True)
