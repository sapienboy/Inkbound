"""Shared sculpt vocabulary. Called within yao_build.py by Blender."""
from math import tau
from mathutils import Matrix
names=['','月刃兔','岩甲龟','双刀螳','鬼灯','竹叶青','结网蛛','夔鼓蟾','雪粉蛾',
       '破阵兕','引魂弓','老树精','白面狐','铁钳河伯','九尾明妃','衔烛苍龙',
       '负碑獬','枯井蛭','霜原貂','牵丝鹭','蜡傀','逐火蝠','鼓风狸','引蛾灯笼',
       '伏虎僧','昆吾剑匣','蜃楼蚌','丧门驭兽将','魇狼','烬羽','赤角','夜啼鸦后','吞月狼王','镇山君','叩山金猊','掠月风鸢','星罗判官',
       '冰棘猬','踏霜羊','穿林鼯','青笋魈','爆竹瓮','烬尾蜓','荷叶童','回波鲤','引雷蝎','铜铃枭','纸舞伶','食梦貘',
       '折梅刀客','擒风猿','烧山彘','垂帘海月','背雷夜叉','执镜傀','霜角白泽','翠羽明妃','吞炉饕餮','沉舟玄鼍','雷鼓夔牛','逆轮明王']
gold='E7AB5B';sun='FFDC88';moon='BBE9E7';ink='09141D';blue='2F6370';jade='40887E'
auburn='772020';flame='FF6827';chalk='FFF7DD';clay='895238';ash='4A3931'
bronze='CB804A';ochre='A76F41';slate='294757';pearl='CCE8DE';gray='687D84'
leaf='3F584B';moss='486653';iris='FF431F';ruby='C12026'
sides=[-1,1]
def species(k):
    global prefix
    prefix=f'y{k:02}_'
    line=(k-1)//4
    if k>=55:offset=(((k-55)%3-1)*9.,(.5-(k-55)//3)*9.,.0)
    elif k>=49:offset=(((k-49)%3-1)*6.,(.5-(k-49)//3)*6.,.0)
    elif k>=37:offset=(((k-37)%4-1.5)*4.5,(1-(k-37)//4)*4.5,.0)
    elif k>=34:offset=((k-35)*8.,.0,.0)
    elif k>=31:offset=((k-32)*11.,.0,.0)
    elif k>=28:offset=((k-29)*6.,.0,.0)
    elif k>=16: offset=(((k-16)%4-1.5)*6,(1-(k-16)//4)*6.,.0)
    elif k>=13: offset=((k-14)*10, -9.,.0)
    else: offset=(((k-1)%4-1.5)*6,(2-line)*5.,.0)
    group(f'{k:02} {names[k]}',offset)
    begin()
def piece(name,pivot=(0,0,0),parent='core'):
    ob=end(prefix+name,pivot,prefix+parent if name!='core' else None)
    ob['wild_part']=name
    begin()
    return ob
def oval(co,ext,c,n=12,m=7,axis=None):
    x,y,z=co
    u,w,h=(ext,ext,ext) if isinstance(ext,(float,int)) else ext
    rows=[]
    for j in range(m+1):
        a=pi*.998*(j/m-.5)
        row=[]
        for k in range(n):
            v=V((u*cos(a)*cos(tau*k/n),w*cos(a)*sin(tau*k/n),h*sin(a)))
            if axis is not None:v=axis@v
            row.append(v+V((x,y,z)))
        rows.append(row)
    sweep(rows,c)
def stroke(points,color,r=.025,n=6,res=2,ell=1):
    f=[(*pt,r) if len(pt)==3 else pt for pt in points]
    tube(spline(f,res) if res>1 else f,color,n,elliptic=ell)
def ring(center,w,h,r,c,plane='xy',n=24,start=0.,stop=tau):
    pts=[]
    for j in range(n+1):
        a=start+(stop-start)*j/n
        vector={'xy':(w*cos(a),h*sin(a),0),'xz':(w*cos(a),0,h*sin(a)),'yz':(0,w*cos(a),h*sin(a))}[plane]
        pts.append((*tuple(V(center)+V(vector)),r))
    tube(pts,c,6,caps=stop-start<tau-.01)
def skirt(layers,material,n=18):
    sweep([[(x+w*cos(j*tau/n),y+d*sin(j*tau/n),z)for j in range(n)]for x,y,z,w,d in layers],material)
def stripe(points,col,base=.023,n=7):
    stroke(points,col,base,n,2)
def brow_eye(center,width=.073,direction=1,gaze=.0):
    x,y,z=center; s=direction
    adjust=Matrix.Rotation(-.165,3,'Y')
    oval(center,(width*1.6,width*.78,width*.931),ink,12,5,adjust)
    oval((x+gaze,y+s*width*.42,z+.02*width),(width,width*.687,width*.57),iris,10,5,adjust)
    oval((x+width*.242,y+s*width*.928,z+width*.108),width*.313,sun,7,4)
def repeat_leg(side,path,c,n=8):
    tube(spline(mirror(path,side),3),c,n)
def pennon(points,col,edge,normal=(0,0,1),r=.381):
    plume(points,normal,col,edge,r)
def spike(p,q,r,c,base=.05,n=7):
    a,b=V(p),V(q)
    tube([(*tuple(a),r*.678),(*tuple(a.lerp(b,.185)),r),(*tuple(a.lerp(b,.694)),r*.47),(*tuple(b),r*base)],c,n)
def knot(p,r=.052):
    oval(p,(r*1.14,r*1.09,r*1.22),gold)
    ring(p,r*1.15,r*1.12,.0125,umber)
def tassel(p,size=1.,direction=-1,dy=0.):
    knot(p,size*.068)
    x,y,z=p
    for i in range(8):
        a=tau*i/8.;ux=cos(a);uy=sin(a)
        shape=[(x+.041*ux*size,y+.041*uy*size,z,.025*size)]
        for j in range(1,6):
            f=j/5.;dr=f*(.11+.028*uy)
            shape.append((x+(direction*dr+.041*ux+.048*ux*f)*size,
                          y+(.041*uy+.046*uy*f+f*dy)*size,
                          z-(.36+.081*ux)*f*size,(.031 if j<4 else .027 if j==4 else .003)*size))
        stroke(shape,[ruby,verm,blood,ember][i%4],n=5)
