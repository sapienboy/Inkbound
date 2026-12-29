"""The deer lifted out of the jade pendant, sculpted as a running animal.
blender -b --factory-startup -t 6 --python-exit-code 1 -P art/icons/stag_reel.py
Ten editable poses, eight headings. Ground contact is measured in world units.
"""
from pathlib import Path
D=Path(__file__).resolve().parent
exec(compile((D/'items.py').read_text('utf8'),'items.py','exec'))
out=D.parents[1]/'review'/'stag'
out.mkdir(parents=True,exist_ok=True)
snow=enamel('白鹿毛','F2EDD4',.01,.62,'91AEB5',.053)
cream=enamel('喉下白','FFF0C5',.01,.53,'B0B3A2',.08)
shade=enamel('水影','83B9BC',.13,.49,'2D6879',.108)
moccasin=enamel('蹄','463834',.06,.61,'231F1C')
velvet=enamel('角','B87A3A',.43,.376,'794628')
F=10
SIZE=3.741
HEIGHT=1.147
look=V((0,-1,.544)).normalized()
def limb(pt,length,r1,r2,knee):
    axis=length-pt
    d=max(.0001,axis.length)
    along=(r1*r1-r2*r2+d*d)*.5/d
    bend=sqrt(max(.0008,r1*r1-along*along))
    side=V((-axis.z,0,axis.x)).normalized()
    return pt+axis.normalized()*along+side*bend*knee

def hoof_phase(t,front,side):
    # Each hoof stays planted for 17% of a stride (1.256 units), then arcs
    # forward, with the two feet of each pair touching a fraction apart.
    contact=.0 if front else .432
    cycle=(t-contact-(.113 if side>0 else 0))%1.
    if cycle<.17:
        return (.628-7.388*cycle,.0)
    f=(cycle-.17)/.83
    sweep=-.628*cos(f*pi)-.137*sin(f*TAU)
    lift=.388*sin(f*pi)**1.2*(1.+.37*sin(f*TAU))
    return sweep,lift

def anatomy(f):
    start(f,'鹿行 · '+str(f+1).zfill(2))
    t=f/F
    wave=TAU*t
    body_lift=.081-.076*cos(wave*2-.487)
    shoulder=.891+body_lift-.054*cos(wave-.516)
    haunch=.9+body_lift+.045*cos(wave-.786)
    flank=.5*(shoulder+haunch)
    head=shoulder+.589+.039*sin(wave-.523)
    stride=.048*sin(wave)
    frame_points=[(-.843,0,haunch+.11),(-.694,0,haunch+.037),(-.438,0,haunch+.012),(-.133,0,flank+.026),(.124,0,flank-.012),(.412,0,shoulder+.036),(.592,0,shoulder+.053),(.694,0,shoulder+.004)]
    curve(frame_points,[.061,.196,.268,.239,.277,.286,.194,.044],snow,18,6,'脊背')
    curve([(-.332,.0,flank-.139),(.021,0,flank-.186),(.303,0,shoulder-.123),(.421,.0,shoulder-.117)],[.081,.118,.184,.162],cream,16,5,'肚腹')
    curve([(-.689,.0,haunch+.086),(-.884,.0,haunch+.147),(-1.007,.0,haunch+.236+.086*sin(wave))],[.113,.091,.005],cream,12,4,'短尾')
    curve([(.369,0,shoulder),(.517,.0,shoulder+.183),(.607+stride,.0,head-.21),(.714+stride,.0,head-.025)],[.216,.21,.126,.119],snow,16,7,'颈')
    curve([(.541,0,shoulder+.088),(.697,.0,shoulder+.212),(.76+stride,0,head-.041)],[.111,.079,.047],cream,14,5,'胸鬃')
    # Face is long with a small dark muzzle and an almond eye in the brow.
    curve([(.551+stride,0,head+.049),(.717+stride,0,head+.012),(.839+stride,0,head+.009),(1.034+stride,0,head-.067),(1.092+stride,0,head-.059)],[.082,.157,.127,.078,.067],snow,16,6,'鹿首')
    gem((1.098+stride,.0,head-.039),(.057,.077,.041),black,14,8,'鼻')
    for j in [-1,1]:
        gem((.846+stride,j*.109,head+.037),(.046,.037,.043),black,12,7,'眸')
        gem((.858+stride,j*.133,head+.053),.013,pearl,8,5,'目光')
        tip=(.366+stride,.234*j,head+.143+.024*cos(wave+j))
        curve([(.698+stride,.073*j,head+.058),(.514+stride,.141*j,head+.135),tip],[.061,.076,.002],snow,12,5,'耳')
        curve([(.621+stride,.134*j,head+.08),(.483+stride,.207*j,head+.14),tip],[.012,.037,.002],shade,9,4,'耳背')
        base=(.713+stride,j*.059,head+.11)
        yaw=.087*cos(wave+.038*j)
        antler=[base,(.617+stride,j*.113,head+.29),(.453+stride,j*.18,head+.387),(.306+stride,j*.252,head+.554),(.126+yaw,j*.28,head+.608),(.03+yaw,j*.301,head+.762)]
        curve(antler,[.045,.048,.039,.034,.023,.003],velvet,10,6,'鹿角')
        for k in [1,2,3]:
            loc=V(antler[k])
            axis=V((.04*(4-k),.053*j,.214+.021*k))
            curve([loc,loc+axis*.49+V((.051,.0,.0)),loc+axis],[.031,.024,.003],gold,9,6,'角枝')
        for k in range(4):
            x=-.666+.123*k
            gem((x,j*(.193+.032*sin(.768*k)),haunch+.094-.042*(k%2)),(.036,.033,.038),gold,10,6,'斑')
        # Upper, shin and pastern lengths stay independent of the hoof target.
        for front in [False,True]:
            y=j*(.124 if front else .149)
            x=.424 if front else -.513
            rest=shoulder if front else haunch
            walk,high=hoof_phase(t,front,j)
            swing=high/.432
            root_joint=V((x,y,rest+.033))
            socket=V((x+.089 if front else x+.104,y,rest-.129))
            ankle=V((x+walk-.078,y,.162+high))
            foot=V((x+walk,y,.049+high))
            ip=limb(socket,ankle,.424 if front else .478,.423 if front else .452,1 if front else -1)
            if front:
                socket.x-=.037+.164*swing
                ip.x+=.132*swing
            else:socket.x+=.136*swing
            dew=V((foot.x-.079,y,foot.z+.041))
            leg_color=snow if j<0 else shade
            curve([root_joint,socket,ip,ankle,dew,foot],[.166 if front else .182,.146 if front else .16,.054,.043,.038,.032],leg_color,12,4,'前肢' if front else '后肢')
            curve([ankle,ankle.lerp(foot,.49),foot],[.041,.033,.037],gold,10,4,'蹄环')
            toe=foot+V((.031,.0,-.018))
            gem(tuple(toe),(.064,.044,.041),moccasin,10,6,'蹄')
        # Traces of the red tassel bind the spirit to its pendant.
        trail=[(.644+stride,.123*j,head-.238),(.21,j*.239,shoulder+.264),(-.284,j*.306,haunch+.211+.071*sin(wave+j)),(-.723,j*.303,haunch+.304+.086*cos(wave+j)),(-1.146,j*.418,haunch+.201+.124*sin(wave*2+j))]
        ribbon(trail,[.03,.042,.063,.034,.002],crim if j<0 else jade,bright,'红绦',tilt=.06)
    loop((.602+stride,0,head-.208),.167,.159,.029,bright,flat=True)
    gem((.791+stride,0,head-.289),(.053,.077,.096),cyan,14,8,'翠玉')
    frame(f,(0,0,0),(0,-1,.544))
    sc.camera.location=look*10+V((0,0,HEIGHT))
    sc.camera.data.ortho_scale=SIZE
    sc.render.resolution_x=128
    sc.render.resolution_y=128
    sc.render.filepath='//../../review/stag/'+str(f)+'-0.png'
    sc.view_settings.exposure=-.719
    sc.cycles.samples=14
    sc.cycles.max_bounces=3

for i in range(F):anatomy(i)
bpy.context.window.scene=SC[0]
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'stag.blend'),compress=True,relative_remap=False)
for i,scene in enumerate(SC):
    bpy.context.window.scene=scene
    axis=next(o for o in scene.objects if o.type=='EMPTY' and not o.parent)
    scene.render.use_persistent_data=True
    for j in range(8):
        axis.rotation_euler=(0,0,TAU*j/8.)
        scene.render.filepath=str(out/(str(i)+'-'+str(j)+'.png'))
        bpy.ops.render.render(write_still=True,scene=scene.name)
    scene.render.use_persistent_data=False
