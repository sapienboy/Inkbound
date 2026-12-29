"""Mix the combat soundbank from deterministic instrument stems and Earshot material.
Run earshot_bank.py once and both foley generators with --out review/dry first.
Private original score masters stay in review/score. Unneeded to mix foley.
"""
from pathlib import Path
from functools import lru_cache
import csv, sys, math, json
import numpy as np
from scipy import signal as sg
import soundfile as sf

ROOT=Path(__file__).resolve().parents[1]
REV=ROOT/'review'
ROOM=ROOT/'kunlun/assets/sound'
ROOM.mkdir(parents=True,exist_ok=True)
SR=24000
audit=[]

@lru_cache(maxsize=None)
def read(key):
    path=(REV/'dry' if key.startswith('=') else REV/'foley')/(key.lstrip('=')+'.wav')
    x,s=sf.read(path)
    if x.ndim>1:x=x.mean(1)
    if s!=SR:x=sg.resample_poly(x,SR//math.gcd(SR,s),s//math.gcd(SR,s))
    return x

def filter_band(x,lo,hi):
    return sg.sosfilt(sg.butter(2,[lo,hi],btype="bandpass",fs=SR,output="sos"),x)

def edge(x,thr=.024):
    nz=np.flatnonzero(abs(x)>abs(x).max()*thr)
    return x[max(0,nz[0]-55):] if len(nz) else x

def rate(x,v):
    if v==1:return x
    return np.interp(np.arange(0,len(x)-1,v),np.arange(len(x)),x)

def clip(key,pitch=1.,seek=0.,cut=1.2,bass=72.,hi=9850.,reverse=False):
    x=read(key)
    if reverse:x=x[::-1]
    if seek<0:
        x=x[max(0,np.argmax(abs(x))+round(SR*seek)):]
    else:
        x=edge(x)[int(seek*SR):]
    x=rate(x,pitch)[:round(SR*cut)]
    x=filter_band(x,bass,hi)
    # Retain the recording's attack. A short equal-power release keeps long rattles
    # from smearing the next swing.
    x=edge(x)
    m=min(len(x)//2,round(SR*min(.161,cut*.32)))
    x[-m:]*=np.cos(np.linspace(0,np.pi/2,m))**2
    x[:14]*=np.linspace(0,1,14)
    return x/max(.011,abs(x).max())

def layer(name,gain,delay=0.,pitch=1.,seek=0.,length=.54,lo=72.,hi=9480.,reverse=False):
    return round(SR*delay),clip(name,pitch,seek,length,lo,hi,reverse)*gain

def master(name,layers,peak=.59,soft=.66,echo=.0):
    out=np.zeros(max(i+len(x) for i,x in layers)+384)
    for i,x in layers:out[i:i+len(x)]+=x
    # Slightly diffuse close transients in a timber hall, leaving early silence
    # for the attack. Limit the presence band of dense repeated objects.
    if name.startswith(('impact','blade','spear','wing','gong','plate','charm')):
        out=sg.sosfilt(sg.butter(2,6410.,fs=SR,output='sos'),out)
        echo=max(.076,echo)
    if echo:
        wet=filter_band(out,236,5010)
        for t,v in [(1073,echo),(1961,-.55*echo),(2903,.32*echo)]:
            out[t:]+=wet[:-t]*v
    out=edge(out,.018)
    out-=np.mean(out)
    # Mild parallel saturation and maximum short-window loudness cap.
    out=np.tanh(out*soft)
    peak_rms=max(.001,max(np.sqrt(np.convolve(out**2,np.ones(576)/576,mode='same'))))
    out*=min(peak/max(abs(out)),peak*.276/peak_rms)
    out[:18]*=np.linspace(0,1,18)
    out[-360:]*=np.linspace(1,0,360)
    assert np.isfinite(out).all() and .068<len(out)/SR<3.
    sf.write(ROOM/(name+'.wav'),out,SR,subtype="PCM_16")
    audit.append([name,round(len(out)/SR,4),round(max(abs(out)),4),round(np.sqrt(np.mean(out*out)),4),round(np.flatnonzero(abs(out)>.01)[0]/SR*1000,3)])

# Each contact is recorded separately from the cast. Avoid the same click for
# skin, leather, armour, a parry and a lethal hit.
L=layer
def common():
    plans={
        'draw':[L('sword-swing',.89,pitch=1.14,seek=-.047,length=.215),L('shine-blade',.26,.036,1.46,0,.191)],
        'draw2':[L('knife-swish',1.,pitch=.88,seek=-.041,length=.236),L('cloth-rustle',.42,.009,.89,0,.17)],
        'draw3':[L('whoosh-stick',1.,pitch=1.12,seek=-.053,length=.263),L('sword-cut',.26,.052,1.19,0,.148)],
        'impact':[L('punch-body',.96,0.,1.134,-.007,.172),L('sword-cut',.64,.005,.917,-.006,.183,335,6106),L('hit-wood',.177,.023,.642,-.006,.14)],
        'impact2':[L('punch-body',.681,0.,.974,-.005,.191),L('arrow-hit',.27,0.,1.028,-.005,.118),L('sword-cut',.612,.005,1.02,-.008,.148,418,5330)],
        'impact3':[L('hit-wood',.47,0.,1.13,-.006,.118),L('sword-cut',.862,.012,.9,-.006,.146)],
        'plate':[L('clash-sword',.67,.0,.608,-.006,.317,259,4430),L('punch-body',.89,.003,.952,-.009,.184),L('anvil-strike',.345,.021,.876,-.01,.395,262,5600)],
        'finish':[L('sword-cut',.84,.0,.889,-.005,.247),L('impact-punch',.92,.007,.814,-.006,.231),L('cloth-tear',.38,.077,1.42,0,.25)],
        'fall':[L('cloth-tear',.87,.002,.872,-.022,.211),L('water-plop',.351,.032,.63,-.023,.186)],
        'damage':[L('impact-punch',.98,.0,.81,-.008,.264),L('cloth-tear',.78,.01,.92,-.006,.235),L('hit-metal',.64,.061,.72,0,.23)],
        'dash':[L('whoosh_fast-sleeve',1.,.0,1.281,-.035,.279),L('cloth-flag',.64,.012,1.179,-.017,.217),L('knife-swish',.35,.065,1.31,0,.13)],
        'block':[L('anvil-strike',.78,.0,1.327,-.004,.194),L('gavel-strike',.77,.0,.76,-.005,.151)],
        'wing':[L('cloth-flag',.867,.0,1.732,-.017,.117),L('cloth-flag',.463,.048,1.52,-.02,.14)],
        'blade':[L('swish-blade',.282,.0,.863,-.043,.225,362,4770),L('sword-swing',.847,.0,1.13,-.061,.266,128,6817),L('sword-draw',.499,.034,1.22,-.011,.195,341,5339)],
        'thunder':[L('thunder-crack',.84,.012,1.752,-.02,.36),L('ice-crack',.576,0.,1.52,-.006,.194)],
        'gift':[L('gem-sparkle',.582,.024,.836,-.032,.459,231,5181),L('metal-drop',.392,.0,1.083,-.009,.258,216,6481)],
        'quake':[L('break-rock',.956,0.,.918,-.011,.45),L('impact-deep',.65,.036,1.39,-.022,.476,54)],
        'crystal':[L('ice-crack',.83,.0,1.26,-.009,.296),L('ice-cubes',.5,.047,1.35,-.012,.275)],
        'fire':[L('fire-whoosh',.886,.0,1.37,-.048,.347),L('match-strike',.42,.0,1.3,-.015,.173)],
        'gong':[L('gong-hit',.711,.0,1.83,-.028,.464,96,7410),L('hit-wood',.44,.0,.749,0,.172)],
        'spear':[L('sword-draw',.568,.018,.714,-.037,.276,188,4870),L('whoosh-stick',.967,.0,1.276,-.053,.218,73,5220),L('bow-shot',.421,.034,.785,-.044,.203,69,3983)],
        'palm':[L('punch-body',.871,.017,.728,-.005,.247),L('whoosh-plank',.564,.0,1.42,-.043,.228)],
        'seal':[L('cloth-tear',.747,.0,1.442,-.01,.154),L('match-strike',.621,.047,1.081,0,.224)],
        'bow':[L('crossbow-shot',1.,.0,1.007,-.008,.235),L('bow-shot',.51,.039,1.21,0,.206)],
        'gem':[L('ice-cubes',.74,.023,1.605,0,.223),L('water-drop',.808,.0,1.047,-.009,.219)],
        'chop':[L('whoosh-plank',.796,.0,1.1,-.084,.293),L('impact-deep',.851,.079,1.3,-.017,.31)],
        'wind':[L('cloth-flag',.81,.0,1.63,-.029,.253),L('whoosh-rope',.58,.0,1.42,-.04,.297)],
        'seed':[L('water-plop',.731,.01,1.17,0,.241),L('match-strike',.61,.0,1.37,-.01,.214)],
        'chain':[L('chain-rattle',.96,.0,1.04,-.073,.306),L('whip-crack',.54,.122,1.25,-.015,.136)],
        'stone':[L('hit-wood',.76,.0,.873,-.005,.15),L('gavel-strike',.76,.058,1.38,-.003,.174)],
        'roar':[L('lion-roar',1.,.0,1.081,-.036,.536),L('water-sizzle',.45,.043,.67,0,.295)],
        'umbrella':[L('cloth-flag',.989,.0,.975,-.041,.322),L('arrow-hit',.6,.052,.83,-.012,.212)],
        'pulse':[L('gong-hit',.491,.0,2.196,-.052,.458),L('whoosh-low',.763,.0,1.827,-.08,.377)],
        'ui':[L('hit-wood',.917,.0,1.627,-.004,.111),L('cloth-rustle',.44,.017,1.051,0,.116)],
        'alarm':[L('whip-crack',.616,.0,.81,-.012,.149),L('clash-sword',1.,.065,1.285,-.003,.329)],
        'windup':[L('pro_whoosh_big-reverse',.78,.0,2.11,-.143,.192),L('sword-draw',.63,.097,1.581,-.03,.172)],
        'breakseal':[L('clash-sword',.891,.0,.924,-.007,.567),L('break-rock',1.,.024,1.17,-.012,.435),L('impact-deep',.816,.033,.825,-.039,.674,49)],
        'icepath':[L('ice-crack',1.,.0,.814,-.006,.472),L('ice-cubes',.62,.12,1.741,-.12,.399)],
        'bamboo':[L('whip-crack',.979,.0,.981,-.007,.26),L('step-twigs',.783,.083,.882,-.008,.298),L('step-twigs',.644,.158,1.343,0,.222)],
        'redmaple':[L('fire-whoosh',.893,0.,.964,-.02,.677),L('step-leaves',.729,.076,1.78,-.09,.415)],
        'stream':[L('splash-small',.92,.0,1.083,-.007,.416),L('thunder-crack',.822,.039,1.32,-.024,.524)],
        'stomp':[L('gavel-strike',.811,.0,.726,-.004,.201),L('break-rock',.858,.029,.88,-.053,.597)],
        'ripcut':[L('knife-swish',.871,.0,.721,-.03,.246),L('sword-cut',.697,.04,.832,-.012,.261)],
    }
    plans.update({
        'unfold':[L('cloth-rustle',.737,.0,.97,-.03,.366),L('cloth-flag',.488,.034,1.45,-.045,.209),L('hit-wood',.34,.088,.847,-.017,.143)],
        'stamp':[L('gavel-strike',.892,.012,.739,-.007,.224),L('cloth-rustle',.383,.0,.714,-.016,.26),L('metal-drop',.378,.048,.977,-.053,.286,237,4425)],
        'rebound':[L('whoosh-stick',.644,.0,.986,-.025,.256),L('impact-deep',.667,.026,1.184,-.014,.399,54),L('clash-sword',.478,.038,.417,-.006,.416,213,4710)],
        'sealburst':[L('sword-swing',.705,.0,.724,-.039,.361),L('impact-deep',.757,.035,.971,-.021,.458,50),L('anvil-strike',.493,.047,.769,-.012,.632,277,5263),L('cloth-tear',.296,.097,.816,-.032,.289)],
        'counteredge':[L('clash-sword',.502,.0,.628,-.008,.457,142,4740),L('punch-body',.853,.014,.729,-.004,.22),L('sword-cut',.688,.021,.757,-.015,.282,276,5782),L('swish-blade',.421,.047,.698,-.033,.344)],
    })
    for key,layers in plans.items():
        base={'draw2':'draw','draw3':'draw','impact2':'impact','impact3':'impact','block':'impact','finish':'impact','plate':'impact','breakseal':'crystal'}.get(key,key)
        if (REV/'dry'/(base+'.wav')).is_file():layers+=[L('='+base,.322 if key in ('spear','blade','plate','impact','impact3','crystal','wing') else .47,length=.384,hi=5710)]
        master(key,layers,.39 if key=='ui' else .75 if key in ('damage','breakseal','finish','alarm') else .58,echo=.134 if key in ('breakseal','icepath','gong') else .032)
    for key in "powder twigs puddle stone leaves snow gravel wood".split():
        for alt in [0,1]:
            master('foot_'+key+str(alt),[L('step-'+key,.92,0.,1.163 if alt else .94,-.019 if alt else -.035,.219,88,7083),
              L('cloth-rustle',.175,.018,1.4,.022*alt,.156)],peak=.38)

# Body, response, response delay in seconds, pitch relation to the dry source.
SIGNATURE=[
 ('sword-draw','sword-swing',.095,1.06),('thunder-roll','thunder-crack',.13,1.16),
 ('knife-swish','sword-cut',.083,.86),('gong-hit','chain-rattle',.117,1.56),
 ('fire-whoosh','match-strike',.112,.75),('ice-crack','ice-cubes',.173,.96),
 ('crossbow-shot','arrow-hit',.115,1.26),('water-drop','ice-cubes',.142,1.42),
 ('gavel-strike','break-rock',.196,.68),('whoosh-plank','impact-deep',.157,.85),
 ('cloth-flag','knife-swish',.102,1.59),('whoosh-rope','cloth-flag',.146,1.17),
 ('water-plop','fire-whoosh',.164,1.18),('chain-rattle','whip-crack',.14,.946),
 ('hit-wood','gavel-strike',.119,1.51),('lion-roar','splash-plunge',.181,.841),
 ('cloth-flag','crossbow-shot',.154,.73),('swish-blade','gong-hit',.173,1.56),
 ('sword-swing','clash-sword',.079,.92),('ice-crack','ice-cubes',.156,.824),
 ('metal-drop','fire-whoosh',.243,.773),('punch-body','impact-deep',.074,.885),
 ('hit-wood','crossbow-shot',.156,.945),('cloth-rustle','splash-small',.033,1.45),
 ('chain-rattle','metal-drop',.156,1.22),('cloth-tear','knife-swish',.094,1.13),
 ('water-sizzle','water-plop',.154,.657),('sword-draw','fire-whoosh',.079,1.427),
 ('whoosh-rope','clash-sword',.371,.8),('cloth-flag','wind-trees',.062,.694),
 ('step-powder','step-wood',.137,.878),('chain-rattle','anvil-strike',.038,.813),
 ('cloth-rustle','gem-sparkle',.285,1.325),('ice-cubes','pro_whoosh_big-reverse',.228,1.12),
 ('splash-small','water-sizzle',.284,1.25),('whoosh_fast-sleeve','punch-body',.091,1.064),
 ('step-twigs','whoosh-stick',.193,1.372),('step-gravel','whoosh_fast-whip',.032,1.276),
 ('cloth-flag','whoosh_fast-sleeve',.211,1.282),('hit-wood','break-rock',.083,.834),
 ('snake-rattle','knife-swish',.139,1.354),('anvil-strike','ice-crack',.078,1.127)]
REPRISES={
 0:[.166,.231],5:[.326],9:[.383],10:[.19,.25],12:[.273],14:[.229],18:[.226],
 19:[.465],20:[.454,.665],21:[.291,.508],22:[.345,.476],23:[.249],24:[.465],
 25:[.218],28:[.619],30:[.311,.481],34:[.515],35:[.206,.321,.436],36:[.386],
 37:[.095,.143],38:[.422],40:[.228],41:[.247,.416]}
def gear():
    assert len(SIGNATURE)==42
    for i,(first,body,dt,tone) in enumerate(SIGNATURE):
        if i>=18:
            key='charm'+str(i)
            master(key,[L('='+key,1.,length=.463),L(first,.717,0.,tone*1.16,-.018,.237,126),
                   L(body,.448,min(dt,.159),tone*1.177,-.009,.171,115)],peak=.461,echo=.032)
        key='ult'+str(i)
        layers=[L('='+key,.888,length=1.32),L(first,.731,0.,tone,-.026,.401,86),
                L(body,.913,dt,tone*.942,-.012,.481,68)]
        for j,delay in enumerate(REPRISES.get(i,[])):
            layers.append(L(body,.62-j*.094,delay,tone*(1.13-.087*j),-.016,.291))
        if i in [0,2,6,10,11,13,18,22,25,28,37,38,40]:
            layers.append(L('whoosh_fast-whip',.48,.026,1.19,-.042,.267))
        elif i in [1,4,8,9,15,19,20,21,26,31,35,39,41]:
            layers.append(L('pro_impact-short',.652,dt+.009,.864,-.017,.389,49))
        else:
            layers.append(L('gem-sparkle',.459,.047,.836,-.032,.521))
        master(key,layers,peak=.711,echo=.122)
    for i,(head,tail,pitch) in enumerate([('cloth-flag','lion-roar',1.39),
       ('lion-roar','thunder-roll',.657),('anvil-strike','break-rock',.694),
       ('chain-rattle','splash-plunge',.63),('knife-swish','snake-rattle',.873),
       ('thunder-roll','lion-roar',.786)]):
        master('lord'+str(i),[L(head,.932,0.,pitch,-.052,.77,56),
                L(tail,.883,.166,pitch*1.078,-.039,1.125,64), L('gong-hit',.528,.077,1.15,-.046,1.36)],.79,echo=.178)
    master('dispel',[L('hit-metal',.784,.0,1.235,-.006,.239),L('ice-cubes',.803,.017,1.539,-.037,.377),L('impact-deep',.748,.05,1.66,-.04,.327)],.637)
    master('rage',[L('thunder-crack',.686,.0,.923,-.008,.736),L('lion-roar',.758,.094,1.18,-.058,.799),L('gong-hit',.546,.055,.88,-.032,.917)],.748,echo=.171)
    master('vanish',[L('sword-cut',.86,.0,.737,-.006,.335),L('impact-deep',.823,.038,.91,-.018,.751),L('break-rock',.79,.071,.719,-.05,.856),L('whoosh-low',.698,.198,.95,-.092,.827)],.759,echo=.195)

def seam(x,d):
    # Introduce a tiny tail of room tone before the first downbeat.
    n=int(d*SR)
    t=np.linspace(0,np.pi*.5,n)**2
    w=np.sin(np.sqrt(t))**2
    overlap=x[:n]*w+x[-n:]*(1-w)
    return np.concatenate([overlap,x[n:-n]])

def room():
    out=ROOM/'places'
    out.mkdir(exist_ok=True)
    mixes=[('wind-mountain','wind-open',.216),('wind-trees','rain-leaves',.111),
           ('wind-open','fire-small',.349),('waves-rocks','wind-trees',.154),
           ('rain-roof','rain-leaves',.435),('wind-mountain','wind-trees',.811)]
    for i,(a,b,blend) in enumerate(mixes):
        x=read(a)
        y=read(b)
        x=x/max(abs(x))
        y=y/max(abs(y))
        x=x[:len(y)]+blend*y[:len(x)]
        if i==5:x=rate(np.roll(x,36541),.797)
        x=filter_band(x,107,5920)
        x=seam(x,.57)
        x*=min(.59/max(abs(x)),.101/np.sqrt(np.mean(x*x)))
        sf.write(out/('d'+str(i)+'.ogg'),x,SR,format='OGG',subtype='VORBIS')
    with (REV/'foley'/'check.csv').open('w',newline='',encoding='utf8') as dest:
        w=csv.writer(dest)
        w.writerow(['Sound','Duration','Peak','RMS','Attack_ms'])
        w.writerows(audit)
    print('Foley',len(audit),'peak',max(i[2] for i in audit),'max attack ms',max(i[4] for i in audit))
if __name__=="__main__":
    common()
    gear()
    room()
