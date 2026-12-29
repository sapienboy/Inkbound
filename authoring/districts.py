"""Original props for the five districts beyond the snow gate.

Run Blender with --background --factory-startup --python authoring/districts.py,
then run Godot with --path kunlun --script res://tests/district_bake.gd.
For edits, save the updated .blend and append -- --rebake to the Blender command.
No sprite sheet or mesh under assets/mesh is rewritten by either step.
"""
from pathlib import Path
import sys
import math
from math import cos, sin, pi, tau
from array import array
import struct
import random

import bpy
from mathutils import Vector as V

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art" / "districts.blend"
TARGET = ROOT / "review" / "districts.klm"
TARGET.parent.mkdir(exist_ok=True)
sys.path.insert(0, str(ROOT / "authoring"))
import mesh_primitives as pen

coal, slate, granite, ash, pearl = "142530", "334852", "567077", "94A49A", "DFE4CF"
tile, shell, mist, blue = "223B49", "F2E7C4", "7FB4B7", "4E849C"
cedar, cedar_lit, bark = "713D28", "A95F32", "482725"
bronze, gold, bright = "89592F", "CE944F", "F0C067"
red, flame, silk = "AB3223", "CE4726", "E9CD94"
jade, moss, straw = "38605A", "5E7343", "B09756"
rng = random.Random(27142)
axes = (V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1)))
X, Y, Z = axes
jobs = []


def group(name, label):
    pen.group(label, (len(jobs) * 18 - 36, 0, 0))
    jobs.append(name)
    pen.begin()


def layer(label):
    obj = pen.end(jobs[-1] + "." + label)
    obj["district"] = jobs[-1]
    obj["revolving"] = label in ("竹筒与水板", "轮辐与轴")
    pen.begin()


def plank(c, dims, paint, basis=axes):
    rows = [[V(c) + sum((.5 * v * d * a for v, d, a in zip(basis, dims, (i, j, k))), V((0, 0, 0)))
             for i, j in ((-1,-1), (1,-1), (1,1), (-1,1))] for k in (-1,1)]
    pen.sweep(rows, paint)


def bar(a, b, r, paint, n=8):
    pen.tube([(*a, r), (*b, r)], paint, n)


def wood(knots, paint, n=8):
    pen.tube(pen.spline(knots, 3), paint, n)


def pillar(p, sections, paint, n=16, d=1):
    x, y, z = p
    pen.limb([(x, y, z+h, r, r*d) for h, r in reversed(sections)], paint, n)


def bead(p, r, paint, h=1):
    pillar(p, [(-r*h,.01), (-.64*r*h,.8*r), (0,r), (.64*r*h,.8*r), (r*h,.01)], paint, 10)


def rim(c, radius, tube, paint, u=X, v=Y, count=32, start=0., stop=tau):
    rows = []
    normal = u.cross(v).normalized()
    for j in range(count + 1):
        angle = start + (stop-start) * j/count
        radial = cos(angle)*u + sin(angle)*v
        rows.append([V(c) + radial*(radius + tube*cos(i*tau/8)) + normal*tube*sin(i*tau/8) for i in range(8)])
    pen.sweep(rows, paint, True, stop-start < tau-.01)


def strand(p, length, paint=red):
    pos = V(p)
    bar(pos, pos-Z*length*.47, .05, bronze, 5)
    bead(pos-Z*length*.33, .123, gold)
    bead(pos-Z*length*.452, .135, paint)
    for i in [-1,0,1]:
        tip = pos+V((.068*i+.18, -.05*i, -length + .1*i))
        bar(pos-Z*length*.436, tip, .059, paint if i else flame, 5)


def dais(w, d, h, snow=False):
    for j,(f,g) in enumerate(((1,.38),(.947,.72),(.904,1.))):
        z = g*h
        rad = w*f
        paint = [slate,granite,granite][j]
        pillar((0,0,0), [(z-h*.42,rad), (z-.108,rad*.993), (z,rad*.969)], paint, 12, d/w)
        for i in range(12):
            a = tau*(i+.5)/12.
            q = V((.965*rad*cos(a),.965*f*d*sin(a),z-h*.265))
            c = coal if j==0 else slate
            plank(q,(.088,.34,h*.301),c,(V((-sin(a),cos(a),0)),V((-cos(a),-sin(a),0)),Z))
    rim((0,0,h+.008),2.622,.051,bronze,count=24)
    for i in range(16):
        a=tau*i/16.
        q=V((w*.783*cos(a),d*.781*sin(a),h+.021))
        t=V((-sin(a),cos(a),0))
        r=V((cos(a),sin(a),0))
        bar(q-.289*t,q+.289*t,.05,slate,5)
        bar(q+.286*t,q+.289*t+r*.229,.051,slate,5)
        if i%2:bar(q-.286*t,q-.289*t+r*.229,.051,slate,5)
    for i in range(19):
        a = i*2.402
        r = rng.uniform(.28,.75)
        x, y = cos(a)*(w-.14), sin(a)*(d-.094)
        pillar((x,y,0), [(-.08,r), (.143,r*1.06), (.4*r+.16,r*.77), (r+.108,r*.466)], granite if i%2 else slate, 6)
        if snow:
            pillar((x,y,r+.06), [(.0,r*.5),(.097,r*.555),(.134,r*.352)], pearl, 7)


def column(x,y,z,h,r,paint):
    pillar((x,y,z),[(.0,r*1.42),(.396,r*1.452),(.552,r*1.145)],granite,8)
    pillar((x,y,z),[(.494,r*1.2),(.619,r),(h-.381,r*.872),(h,r)],paint,12)
    for level in [.64,1.07,h-1.152,h-.492]:
        pillar((x,y,z+level),[(.0,r*1.104),(.116,r*1.13),(.155,r)],bronze,12)
        rim((x,y,z+level+.163),r*1.058,.038,gold, count=15)


def wheel():
    group("watermill", "竹涧 · 筒车")
    # Two rows of mortised timber straddle the stone flume and support the hub.
    for side in [-1,1]:
        plank((0,side*2.34,.375),(10.1,1.33,.731),slate)
        for i in range(-4,5):
            h=.771+rng.uniform(.19,.55)
            plank((i*1.117,side*2.29,h*.5),(1.079,1.59,h),granite if i%2 else ash)
            plank((i*1.117,side*2.334,h),(1.03,1.44,.107),moss if i%3 else granite)
        for i in [-1,1]:
            bar((i*3.037,side*2.08,1.),(0,side*2.08,4.94),.238,cedar,6)
            plank((i*2.94,side*2.081,1.241),(1.,1.28,.55),bark)
        plank((0,side*2.046,4.77),(1.69,1.176,.617),cedar)
        plank((0,side*2.046,5.042),(1.94,1.295,.185),bronze)
    for x in [-5.51,5.51]:
        for i in range(7):
            y=1.1*sin(i*2.1)
            p=V((x+rng.uniform(-.512,.26),y,.1))
            pillar(p, [(-.08,.823),(.412,.612),(.981 + .42*sin(i*2.219),.321)],slate if i%2 else granite,6)
    layer("砌渠与斜撑")
    hub = V((0,0,5.201))
    bar(hub-3.185*Y,hub+3.185*Y,.45,cedar,12)
    for side in [-1,1]:
        c=hub+side*1.076*Y
        rim(c,4.273,.215,bark,X,Z)
        rim(c,4.434,.148,cedar_lit,X,Z)
        rim(c,3.921,.112,bronze,X,Z)
        bar(c-.274*Y,c+.274*Y,.942,cedar_lit,14)
        rim(c+side*.28*Y,.77,.126,gold,X,Z,16)
        bar(hub+2.871*side*Y,hub+3.274*side*Y,.432,bronze,8)
        bar(hub+3.279*side*Y,hub+3.379*side*Y,.223,gold)
        for i in range(12):
            a=tau*i/12.+.123
            d=cos(a)*X+sin(a)*Z
            tang=sin(a)*X-cos(a)*Z
            plank(c+d*2.618,(.247,.343,4.158),cedar,(tang,Y,d))
            bar(c+d*3.969-.17*Y,c+d*3.969+.17*Y,.093,gold)
            plank(c+d*4.328,(.298,.514,.687),straw,(tang,Y,d))
    layer("轮辐与轴")
    for i in range(24):
        a=tau*i/24.+.123
        d=cos(a)*X+sin(a)*Z
        tang=sin(a)*X-cos(a)*Z
        p=hub+d*4.486
        plank(p,(.174,2.56,.756),cedar_lit if i%2==0 else cedar,(tang,Y,d))
        plank(p+d*.366,(.21,2.6,.096),gold,(tang,Y,d))
        if i%2==1:
            p=hub+d*4.276+tang*.287
            bar(p-Y*1.231,p+Y*1.231,.283,straw,9)
            for side in [-1,1]:
                q=p+Y*side*1.229
                bar(q,q+Y*side*.041,.236,bark)
                bar(q-Y*side*.174,q-Y*side*.073,.293,bronze)
    layer("竹筒与水板")
    # The elevated trough receives water tipped from the buckets.
    for x in [-5.422,-4.429]:
        column(x,1.52,.0,6.108,.205,cedar)
    plank((-3.69,1.624,6.02),(5.61,.966,.281),cedar)
    for s in [-1,1]:plank((-3.69,1.624+s*.431,6.238),(5.72,.11,.419),cedar_lit)
    for x in [-5.42,-4.429,-2.83]:
        plank((x,1.625,5.828),(.314,1.435,.276),bark)
        bar((x,1.51,5.69),(x+.42,1.51,6.16),.121,straw)
    for x in [-5.273,5.138]:
        for i in range(8):
            p=V((x+rng.uniform(-.46,.51),.68*sin(i*2.678),.351))
            q=p+V((sin(i*2.76),cos(i*2.05),1.69+.946*cos(i*4.53)))
            pen.plume([(*p,.061),(*p.lerp(q,.6),.278),(*q,.03)],(0,-1,.1),jade,moss)
    for i in range(17):
        x=-4.71+i*.597
        y=-3.141-.506*cos(i*1.141)
        p=V((x,y,.264+.167*sin(i*2.119)))
        bar(p-X*.403,p+X*.475,.088,blue)
        bar(p+.09*Z-X*.172,p+.09*Z+X*.253,.049,mist)
    layer("接水木枧")


def eaves(z, half, deep, rise):
    for sign in [-1,1]:
        for i in range(-22,22):
            rows = []
            for k in range(7):
                f=k/6.
                row=[]
                for j in [i,i+1]:
                    u=j/22.
                    x=half*u*(1.-.34*f)
                    y=sign*deep*(1.-f)
                    h=z+rise*f*f+.967*abs(u)**4*(1.-.693*f)
                    row.append((x,y,h))
                rows.append(row)
            pen.sweep(rows,tile if i%3 else slate,False,False)
            pen.tube([(*row[0],.061) for row in rows],slate if i%2 else granite,6)
            bead(rows[0][0],.096,bronze if i%3 else gold)
        lip=[(half*u,sign*deep,z+.967*abs(u)**4,.108) for u in [i/18. for i in range(-18,19)]]
        pen.tube(lip,cedar,8)
        for s in [-1,1]:
            tip=s*half
            wood([(tip*.642,0,z+rise,.189),(tip*.789,sign*deep*.423,z+rise*.55,.134),
                  (tip*.961,sign*deep*.937,z+.923,.163),(tip*1.068,sign*deep*1.07,z+1.69,.067)],granite)
            strand((tip*.981,sign*deep,z+.82),1.46)
    plank((0,0,z+rise),(1.35*half,.366,.298),tile)
    bar((-half*.696,0,z+rise+.169),(half*.696,0,z+rise+.169),.114,bronze)
    for sign in [-1,1]:
        x=half*.644*sign
        wood([(x,0,z+rise,.246),(x+.376*sign,0,z+rise+.53,.164),(x+.761*sign,0,z+rise+.79,.046)],bronze)
        bead((x,0,z+rise+.388),.18,gold)


def bell():
    group("bell_tower","栖霞 · 悬钟")
    dais(5.921,3.617,.93)
    for x in [-3.84,3.84]:
        for y in [-1.524,1.524]:
            column(x,y,.911,7.041,.404,red)
            for j in range(3):
                plank((x,y,6.796+.328*j), (1.21+.493*j,.812,.287),cedar if j%2 else bark)
                plank((x,y,6.947+.328*j), (1.252+.493*j,.844,.078),bronze)
            bar((x,y,5.27),(x*.452,y,7.376),.212,cedar,5)
        plank((x,0,7.63),(.605,5.543,.513),cedar)
    for y in [-1.58,0,1.58]:
        plank((0,y,7.447),(10.723,.517,.436),bark)
        plank((0,y,7.717),(10.912,.641,.171),cedar_lit)
    layer("朱柱与斗拱")
    eaves(7.931,5.861,2.613,1.835)
    layer("歇山顶")
    # Bell mouth, bronze bosses and a raised shoulder inscription band.
    p = (0,0,0)
    pillar(p,[(2.13,2.393),(2.54,2.195),(2.817,2.078),(5.112,1.904),
              (5.512,1.694),(5.889,1.08),(6.064,.517)],jade,24)
    for z,r,t in [(2.136,2.385,.157),(2.521,2.19,.104),(2.866,2.104,.072),
                  (3.999,2.034,.085),(4.176,2.023,.061),(5.243,1.848,.09),(5.579,1.584,.07),(5.967,.827,.09)]:
        rim((0,0,z),r,t,bronze if t<.088 else gold)
    for i in range(16):
        a=tau*i/16.
        d=cos(a)*X+sin(a)*Y
        if i%4==0:
            bar(d*2.111+2.783*Z,d*1.927+5.211*Z,.075,gold,6)
        else:
            for j in range(3):
                bead(d*(2.016-.059*j)+(4.397+j*.303)*Z,.109,bronze)
            if i%4==2:
                bead(d*2.047+3.434*Z,.334,bronze)
                bead(d*2.314+3.434*Z,.157,gold)
        for j in [-1,1]:
            a1=tau*(i+j*.503)/16.
            bar(d*2.124+2.791*Z,V((cos(a1),sin(a1),0))*2.284+2.392*Z,.05,gold,5)
    rim((0,0,6.334),.567,.177,bronze,X,Z,18)
    rim((0,0,6.965),.475,.113,gold,Y,Z,16)
    layer("蒲牢与钟身")
    # Horizontal wooden striker suspended from a pair of two-point slings.
    for sign in [-1,1]:
        x=sign*1.481
        for dx in [-.235,.235]:
            bar((x+dx,-2.278,7.79),(x,-2.76,3.543),.051,straw)
        rim((x,-2.76,3.382),.32,.063,bronze,Y,Z,12)
    bar((-2.797,-2.76,3.381),(2.797,-2.76,3.381),.296,cedar_lit,10)
    for sign in [-1,1]:
        bar((sign*2.485,-2.76,3.381),(sign*2.936,-2.76,3.381),.347,bark)
        rim((sign*2.633,-2.76,3.381),.352,.047,gold,Y,Z,12)
        for i in range(4):strand((sign*(3.379+.192*i),-2.,6.86),1.148+.17*(i%3))
    layer("木杵与绳索")


def ferry():
    group("junk","芙蓉 · 风帆")
    # Hull flares upward at bow and stern. Rails follow the same sheer.
    for s in [-1,1]:
        rows=[]
        for i in range(-10,11):
            u=i/10.
            h=abs(u)**3.9*(1.52 if i<0 else 1.025)
            w=.44+1.67*(1.-u*u)
            row=[(u*5.53,s*.474*w,.0+h*.74),(u*5.875,s*w,.879+h*.82),
                 (u*6.15,s*w*1.138,1.307+h),(u*6.65,s*w*1.196,1.87+h)]
            rows.append(row)
        pen.sweep(rows,lambda i,j:[bark,cedar,cedar_lit][i],False,False)
        for j in range(3):pen.tube([(*r[j+1],.078) for r in rows],gold if j==2 else bark)
        for i,row in enumerate(rows):
            if 1<i<19 and i%2==0:
                bar(row[1],row[-1],.085,bronze)
                bead(row[-1],.108,gold)
        if s>0:
            pen.sweep([[row[-1],(row[-1][0],-row[-1][1],row[-1][2])] for row in rows],cedar,False,False)
        plume=[(-5.871,s*.484,2.4,.26),(-6.277,s*.421,3.005,.295),(-6.579,s*.244,3.728,.17),(-6.545,s*.184,4.119,.039)]
        wood(plume,bronze)
    strand((-6.571,0,3.696),1.411)
    for x in [-3.472,3.511]:
        for y in [-2.403,2.403]:
            column(x,y,-.134,2.617,.22,bark)
            for i in range(3):rim((x,y,1.53+i*.161),.281,.079,straw)
    for x in [-4.1,-3.4,-2.7,-2.,-1.3,-.6,.1,.8,1.5]:
        y=2.13*(1.-(x/6.65)**2)+.25
        h=1.91+1.52*abs(x/6.65)**3.9
        bar((x,-y,h),(x,y,h),.047,bark,5)
    for j in range(18):
        s=1 if j%2 else -1
        x=sin(j*2.347)*5.781
        y=s*(3.233-1.194*(x/6.)**2+.653*cos(j*1.65))
        p=V((x,y,.168))
        bar(p-.52*X,p+.592*X,.064,mist)
        if j%3:
            bar(p-.268*X+.15*Y,p+.377*X+.15*Y,.049,pearl)
            pillar(p,[(0.,.638),(.059,.582)],jade,7)
        if j%4==0:
            pillar(p,[(.062,.061),(.391,.044)],moss,5)
            for i in range(6):
                a=i*tau/6.
                d=(X*cos(a)+Y*sin(a))
                pen.plume([(*(p+Z*.384),.055),(*(p+Z*.496+d*.241),.164),(*(p+Z*.711+d*.389),.021)],(0,0,1),flame,silk)
    layer("翘头船身与缆桩")
    mast=V((-.846,.0,.0))
    bar(mast+1.517*Z,mast+11.422*Z,.176,cedar_lit)
    for i in range(6):rim(mast+(2.482+i*1.68)*Z,.197,.057,bronze)
    for x in [-5.833,5.896]:
        bar(mast+10.881*Z,(x,0,2.572),.043,straw)
    # Battened fan-shaped sail. The camber and seams are baked from the mesh.
    spars=[(3.277,-2.94,2.696,.122),(4.813,-3.121,3.136,.189),(6.238,-3.116,3.412,.337),
           (7.469,-3.04,3.071,.696),(8.525,-2.761,2.48,1.096),(9.47,-2.174,1.58,1.401)]
    def sail(row, u, bellied):
        z,a,b,rise=row
        return V((a+(b-a)*u,-.286-.65*sin(u*pi)-bellied*.137,z+rise*u-.12*sin(u*pi)))
    for i,row in enumerate(spars):
        if i:
            base=spars[i-1]
            for j in range(10):
                u=j/10.
                v=u+.1
                lower=[sail(base,k,0) for k in (u,v)]
                upper=[sail(row,k,0) for k in (u,v)]
                mid=[a.lerp(b,.46)+V((.016,-.267,-.08)) for a,b in zip(lower,upper)]
                paint=red if i==1 and j in [0,4,9] else silk
                pen.sweep([lower,mid,upper],paint,False,False)
        pen.tube([(*sail(row,j/16.,0),.08) for j in range(-1,18)],bark)
        for s in [0.,1.]:bead(sail(row,s,0),.143,bronze)
    for u in [0.,1.]:pen.tube([(*sail(row,u,0),.058) for row in spars],cedar)
    layer("竹骨与风帆")
    # Curved enclosed awning, a small steering oar, two paper lanterns.
    for j in range(10):
        a=j*pi/10.
        b=(j+1)*pi/10.
        pen.face([(x,1.476*cos(k),1.877+1.892*sin(k)) for x,k in [(1.778,a),(4.769,a),(4.769,b),(1.778,b)]],straw if j%2 else bronze)
    for x in [1.778,2.021,3.1,4.505,4.769]:
        pen.tube([(x,1.491*cos(j*pi/12),1.877+1.925*sin(j*pi/12),.077) for j in range(13)],cedar)
    bar((4.382,.02,3.168),(6.541,-2.322,.219),.137,cedar)
    for x in [-4.418,4.401]:
        bar((x,-1.773,1.854),(x,-1.773,4.44),.079,cedar_lit)
        q=V((x,-1.785,3.804))
        bead(q,.401,flame,1.393)
        for s in [-1,1]:
            rim(q+Z*s*.431,.274,.087,gold)
        strand(q-Z*.506,.845)
    layer("篷舱与渔灯")


def censer():
    group("censer","惊雷 · 香鼎")
    dais(5.7,3.629,.89)
    for side in [-1,1]:
        for i in range(5):
            x=side*(4.226+.33*i)
            y=sin(i*3.67)*1.629
            h=2.73+sin(i*4.618)*1.63
            pillar((x,y,.27),[(0,.89),(.85,.87),(h,.692),(h+.331,.321)],slate if i%2 else granite,6)
        pole=V((side*4.526,1.032,0))
        column(*pole,.0+8.677,.19,cedar)
        bar(pole+8.45*Z-.776*X,pole+8.45*Z+.776*X,.1,gold)
        bead(pole+8.711*Z,.185,gold,1.92)
        rows=[]
        for i in range(10):
            h=8.376-i*.425
            c=pole+V((.441*sin(i*.486),-.25+.187*sin(.917*i),h))
            rows.append([c-.614*X,c+.614*X])
            if i>0 and i%3:
                bar(c-.294*X-.048*Y,c+.294*X-.048*Y+(i%2)*.17*Z,.06,red,5)
        pen.sweep(rows,silk,False,False)
        for j in [0,1]:
            pen.tube([(*r[j],.055) for r in rows],bronze)
            strand(rows[-1][j],1.094)
    layer("山阶与幡")
    for i in range(3):
        a=tau*i/3.+pi*.5
        rad=cos(a)*X+sin(a)*Y
        leg=[(rad*3.16+.946*Z,.56),(rad*2.836+1.26*Z,.598),
             (rad*2.15+2.372*Z,.313),(rad*2.539+3.141*Z,.502)]
        pen.tube([(*p,r) for p,r in leg],jade,9)
        bead(rad*3.167+1.093*Z,.469,bronze)
        rim(rad*2.882+1.523*Z,.474,.091,gold,count=12)
    pillar((0,0,0),[(2.198,1.26),(2.572,2.172),(3.584,2.981),(4.267,3.083),(4.976,2.89),
                     (5.194,3.126),(5.489,3.022),(5.492,2.676),(5.103,2.546)],jade,24)
    for z,r,t in [(2.503,2.141,.12),(3.087,2.722,.073),(3.632,3.005,.133),
                  (4.462,3.045,.088),(4.851,2.96,.097),(5.332,3.12,.155)]:
        rim((0,0,z),r,t,gold if t>.09 else bronze)
    for i in range(24):
        a=tau*i/24.
        rad=cos(a)*X+sin(a)*Y
        if i%2:
            bar(rad*3.077+3.707*Z,rad*3.077+4.374*Z,.067,gold,6)
            bead(rad*3.121+4.074*Z,.167,bronze)
        else:
            bead(rad*3.075+4.011*Z,.308,bronze)
            bead(rad*3.284+4.047*Z,.14,gold)
    for s in [-1.,1.]:
        for j in [-1.,1.]:
            hook=[(s*2.88,j*.39,4.41,.147),(s*3.726,j*.39,4.976,.234),(s*4.11,j*.39,6.766,.19),
                  (s*3.492,j*.39,7.44,.189),(s*2.794,j*.39,7.114,.239),(s*3.141,j*.39,6.469,.134),(s*3.435,j*.39,6.684,.059)]
            wood(hook,bronze if j>0 else gold)
        bar((s*3.78,-.586,5.316),(s*3.78,.586,5.316),.256,jade)
        bead((s*3.78,-.611,5.316),.22,gold)
        strand((s*3.842,-.4,5.227),1.592)
    layer("龙耳与鼎足")
    for sign in [-1,1]:
        for i in range(2):
            q=V((sign*(3.743+.664*i),-1.492+.594*i,1.721+.317*i))
            pillar(q,[(0,.454),(.112,.296),(1.65,.366),(1.973,.216)],granite,6)
            pillar(q+1.136*Z,[(0,.372),(.085,.412)],bronze,8)
    pillar((0,0,0),[(5.447,2.864),(5.617,2.993),(6.552,1.632),(6.711,.746)],slate,16)
    for i in range(12):
        a=tau*(i+.5)/12.
        rad=cos(a)*X+sin(a)*Y
        pen.tube([(*(rad*r+z*Z),.07) for r,z in [(2.935,5.588),(1.642,6.585),(.743,6.767)]],bronze)
        if i%3==0:
            bead(rad*2.718+5.783*Z,.253,gold,1.242)
    rim((0,0,6.633),1.37,.15,gold)
    # A tapering, three-pronged lightning finial.
    pillar((0,0,6.664),[(0,.699),(.363,.579),(.777,.227),(1.,.123)],bronze)
    bead((0,0,7.624),.558,blue)
    rim((0,0,7.637),.574,.095,gold)
    for s in [-1,1]:
        wood([(0,0,7.714,.092),(s*.74,0,8.19,.191),(s*1.242,0,8.861,.127),(s*.929,0,9.81,.041)],gold)
    pillar((0,0,7.827),[(0,.19),(1.216,.31),(2.914,.023)],mist,5)
    layer("雷纹鼎盖")


def armillary():
    group("astrolabe","不夜 · 浑天仪")
    dais(5.841,3.688,1.14,True)
    for i in range(23):
        a=tau*i/23.
        q=V((cos(a)*4.984,sin(a)*2.874,1.17))
        r=rng.uniform(.223,.485)
        pillar(q,[(-.07,r),(.035,r*.961),(.08,r*.461)],pearl,9)
    pillar((0,0,1.07),[(0,2.33),(.49,1.39),(.937,.828),(1.35,.683)],granite,10)
    rim((0,0,1.479),1.713,.153,bronze)
    for s in [-1,1]:
        a=s*4.037
        column(a,0,1.074,5.327,.409,granite)
        pillar((a,0,6.381),[(0,.853),(.244,.783),(.453,.193),(.686,.062)],gold,8)
        strand((a,-.55,6.673),1.941)
        for i in range(4):
            x=s*(4.56+.413*i)
            y=1.689*sin(5.47*i)
            h=2.15+1.124*cos(4.561*i)
            pillar((x,y,.374),[(0,.681),(.414,.629),(h,.446),(h+.61,.024)],mist if i%2 else blue,5)
    layer("霜台与支架")
    center=V((0,0,6.036))
    axis=(X*.414+Z*.904).normalized()
    bar(center-axis*4.714,center+axis*4.941,.087,bronze)
    for sign in [-1.,1.]:
        bead(center+axis*4.714*sign,.215,bright)
    bead(center,1.364,mist)
    rim(center,1.416,.084,gold,axis.cross(Y),Y)
    for s in [-1.,1.]:
        rim(center+.603*axis*s,1.201,.054,pearl,axis.cross(Y),Y)
    layer("星核")
    for j,(u,v,r,t) in enumerate([(X,Z,4.053,.203),(X,Y,4.251,.122),(axis,Y,3.817,.152),
                                   (axis.cross(Y),Y,3.366,.111),((X*.54-Y*.841).normalized(),Z,3.067,.126)]):
        rim(center,r,t,bronze if j%2==0 else slate,u,v,56)
        rim(center,r+.146,t*.348,gold if j%2 else bright,u,v,56)
        if j>2:continue
        for i in range(36):
            a=tau*i/36
            radial=cos(a)*u+sin(a)*v
            pos=center+radial*r
            if i%6==0:
                bead(pos,.225,gold)
                bead(pos+radial*.47,.118,pearl)
            else:bar(pos-radial*.309,pos+radial*.237,.042,bright if i%2 else bronze,5)
    for i in range(8):
        a=tau*i/8.+.28
        q=center+3.368*(cos(a)*axis.cross(Y)+sin(a)*Y)
        bead(q,.201+(i%3)*.073,bright if i%2 else pearl)
    layer("黄赤道游环")


def export_models():
    from collections import defaultdict
    records=defaultdict(list)
    for ob in bpy.context.scene.objects:
        if ob.type=="MESH" and "district" in ob:
            records[ob["district"]].append(ob)
    assert len(records)==5
    with TARGET.open('wb') as handle:
        handle.write(b"KLD2"+struct.pack("<I",len(records)))
        for label,parts in sorted(records.items()):
            origin=V((parts[0].get("origin_x",parts[0].location.x),0,0))
            vertices, normals, colors = array('f'),array('f'),array('f')
            rotating = 0
            for part in sorted(parts,key=lambda o: not o.get("revolving",False)):
                mesh=part.data
                mesh.calc_loop_triangles()
                attr=mesh.color_attributes.get("丹青")
                m=part.matrix_world
                transform=m.to_3x3().inverted().transposed()
                for tri in mesh.loop_triangles:
                    for ix in reversed(tri.loops):
                        point=m@mesh.vertices[mesh.loops[ix].vertex_index].co-origin
                        norm=(transform@mesh.corner_normals[ix].vector).normalized()
                        vertices.extend((point.x,point.z,-point.y))
                        normals.extend((norm.x,norm.z,-norm.y))
                        colors.extend(attr.data[ix].color_srgb)
                if part.get("revolving",False): rotating = len(vertices)//3
            key=label.encode('utf8')
            handle.write(struct.pack("<H",len(key))+key+struct.pack("<II",len(vertices)//3,rotating))
            for a in [vertices,normals,colors]:handle.write(a.tobytes())
            print(label,len(vertices)//9,"triangles",flush=True)


if "--rebake" in sys.argv:
    bpy.ops.wm.open_mainfile(filepath=str(SOURCE),load_ui=False)
else:
    wheel()
    bell()
    ferry()
    censer()
    armillary()
    bpy.context.view_layer.update()
    for ob in bpy.context.scene.objects:
        ob["origin_x"] = ob.location.x
    cam=bpy.data.cameras.new("图录 · 正交")
    cam.type='ORTHO'
    cam.ortho_scale = 97.
    camera=bpy.data.objects.new("图录相机",cam)
    bpy.context.scene.collection.objects.link(camera)
    camera.location=(0,-87.836,52.8)
    camera.rotation_euler=(math.acos(.478),0,0)
    bpy.context.scene.camera=camera
    light=bpy.data.lights.new("日照",'SUN')
    light.energy=3.45
    sun=bpy.data.objects.new("天光",light)
    bpy.context.scene.collection.objects.link(sun)
    sun.rotation_euler=(.664,-.438,.286)
    scene=bpy.context.scene
    scene.render.resolution_x=2400
    scene.render.resolution_y=520
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                space=area.spaces.active
                space.shading.color_type='MATERIAL'
                space.overlay.show_overlays=False
                space.region_3d.view_perspective='CAMERA'
    bpy.context.view_layer.update()
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE),compress=True)
export_models()
