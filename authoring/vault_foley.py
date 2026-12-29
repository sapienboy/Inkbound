"""Original nonmusical, deterministic combat Foley for the 24 vault items.

python authoring/vault_foley.py [--out PATH]
Output is dry, mono 24 kHz PCM, with room for recorded materials and the
game mixer. Normal calls are aligned to cast(); an ultimate's cue begins
seven simulation frames earlier, at the start of its animation.
"""
from pathlib import Path
from argparse import ArgumentParser
import wave
import numpy as np

RATE=24000
OUT=Path(__file__).resolve().parents[1]/'kunlun/assets/sound'
PI=np.pi

class Take:
    def __init__(self,slot,big):
        self.rng=np.random.default_rng(49334+slot*365+int(big))
        self.samples=np.zeros(int(RATE*2.2))
        self.last=0
        self.big=big

    def layer(self,at,life,attack,amplitude,low,high,grain=0.,muffle=0.):
        """An inharmonic mode or a continuously swept noise resonance."""
        n=round(RATE*life)
        t=np.arange(n)/RATE
        u=t/life
        hz=low*(high/low)**u
        attack=min(life*.83,max(.00054,attack))
        env=np.minimum(t/attack,1.)**1.26
        env*=np.exp(-5.417*np.maximum(0,t-attack)/(life-attack))
        env*=np.minimum((1.-u)*29.,1.)
        if grain:
            rng=self.rng.standard_normal(n)
            # Two damped poles, driven by fresh noise per layer.
            pole=2.*np.sin(PI*np.minimum(6200.,hz)/RATE)
            damp=min(.927,grain)
            signal=np.empty(n)
            position=velocity=0.
            for i in range(n):
                position+=pole[i]*velocity
                velocity+=pole[i]*(rng[i]-position-damp*velocity)
                signal[i]=.71*velocity+.29*position
            signal/=max(.001,2.13*np.std(signal))
        else:
            phase=np.cumsum(hz*(1.+muffle*np.sin(97.22*t)*np.exp(-t*29.)))*(2.*PI/RATE)
            signal=np.sin(phase)
        start=round(at*RATE)
        if start<0 or start+n>len(self.samples):raise RuntimeError((at,life))
        self.samples[start:start+n]+=signal*env*amplitude
        self.last=max(self.last,start+n)

    def air(self,t,d,f,end,gain,attack=.024):
        self.layer(t,d,attack,gain,f,end,.663)

    def tap(self,t,f,body=.7,decay=.133):
        self.air(t,.052,f*3.71,f*.48,body*.81,.0017)
        self.layer(t+.0014,decay,.002,body*.72,f,f*.353,0.,.057)
        self.layer(t+.001,decay*.61,.0018,body*.317,f*1.796,f*.946,0.,.092)

    def splinters(self,t,n,span,body,hard=True):
        for j in range(n):
            delay=float(self.rng.random())**1.386*span
            pitch=float(self.rng.uniform(1812.,4877.) if hard else self.rng.uniform(428.,1897.))
            gain=(1.-.593*delay/span)*body
            self.layer(t+delay,float(self.rng.uniform(.024,.095)),.00113,gain,pitch,pitch*.416,.376 if hard else .724)

    def metallic(self,t,f,body=.6,decay=.213):
        # Metal has a sharp crack and irregular, almost stationary partials.
        self.air(t,.057,f*2.372,f*.379,body,.0011)
        for ratio,weight in [(1.,.462),(1.823,.241),(2.572,.176),(3.968,.118)]:
            pitch=f*ratio
            self.layer(t,decay/(.661+.312*ratio),.0014,body*weight,pitch,pitch*.954,0.,.013)

    def stone(self,t,strength=1.):
        self.layer(t,.273,.008,.769*strength,173.,43.,0.,.105)
        self.layer(t,.246,.015,.926*strength,686.,91.,.754)
        self.splinters(t+.003,6,.097,.618*strength,False)

    def drip(self,t,count,span,gain=.55):
        for i in range(count):
            at=t+self.rng.random()**1.27*span
            hz=float(self.rng.uniform(387.,1612.))
            self.layer(at,.076,.0027,gain,hz,hz*2.446,.125)
            self.layer(at,.057,.0016,gain*.234,hz,hz*1.812,0.,.091)

    def finish(self,directory,name):
        src=self.samples[:self.last]
        src=np.tanh(src*.846)
        # DC blocker. The tail and attack are guaranteed to start and end at zero.
        low=np.convolve(np.pad(src,108,mode='constant'),np.ones(217)/217,'valid')
        src-=low
        src[:24]*=np.linspace(0.,1.,24)**1.3
        src[-216:]*=np.linspace(1.,0.,216)**2
        src*=(.57 if self.big else .39)/max(.021,float(abs(src).max()))
        pcm=np.rint(src*32766).astype('<i2')
        assert abs(pcm).max()<19000 and pcm[0]==pcm[-1]==0
        assert len(pcm)>RATE*.075 and (abs(pcm[:round(.047*RATE)])>64).any(),name
        with wave.open(str(directory/(name+'.wav')),'wb') as fp:
            fp.setnchannels(1)
            fp.setsampwidth(2)
            fp.setframerate(RATE)
            fp.writeframes(pcm.tobytes())

def design(index,big):
    b=Take(index,big)
    hit=7./60. if big else 0.
    if big:
        # Short material-specific intake. A long volley may switch after .25s,
        # so every item has its own signature in the first .1s as well.
        if index in (18,22,24,28,31,39):
            b.metallic(0.,[763.,548.,1331.,1721.,366.,827.][(18,22,24,28,31,39).index(index)],.673,.186)
        elif index in (20,21,25,29,35,36):
            b.tap(0.,[227.,147.,683.,257.,384.,822.][(20,21,25,29,35,36).index(index)],.732)
        elif index in (19,27,30,33,34,41):
            b.splinters(0.,9,.078,.491)
            b.air(0.,.176,1471.+index*39,397.,.473,.011)
        else:
            b.air(0.,.244,384.+index*3.,1787.+index*31,.916,.033)
    if index==18: # hooked polearm: air split, bronze socket, haft rebound
        for j in range(3 if big else 1):
            t=hit+.147*j
            b.air(t,.137,3521.,342.,.958,.019)
            b.tap(t+.076,169.,.728)
            b.metallic(t+.079,1392.,.52,.19)
    elif index==19: # brittle crown, thrust, collision
        b.air(hit,.199,4711.,1462.,.871,.021)
        b.splinters(hit,8,.122,.582)
        b.metallic(hit+.151,1902.,.415,.211)
        if big:
            b.air(hit+.219,.286,425.,2327.,.832,.097)
            b.splinters(hit+.456,24,.194,.91)
            b.stone(hit+.466,.67)
    elif index==20: # trapped cinders, venting flames
        b.air(hit,.321,404.,1398.,1.334,.031)
        b.splinters(hit+.011,11,.166,.401,False)
        for j in range(3 if big else 1):
            t=hit+.239+j*.211
            b.air(t,.241,1862.,171.,1.386,.018)
            b.layer(t,.196,.007,.674,132.,43.,0.,.084)
    elif index==21: # hide and loose lacing
        b.air(hit,.147,1412.,139.,.845,.012)
        for j in range(5 if big else 1):
            t=hit+.074+.217*j
            b.tap(t,137.,.947 if j!=4 else 1.252,.231)
            b.layer(t+.002,.276,.003,.64,96.,71.,0.,.163)
            b.splinters(t+.022,3,.029,.239,False)
    elif index==22: # cocking pawls, string snap
        for t in [0.,.031,.069]:b.tap(hit+t,586.,.61,.068)
        for j in range(3 if big else 1):
            t=hit+.153+.088*j
            b.layer(t,.133,.002,.945,2527.,176.,.314)
            b.metallic(t+.011,614.,.596,.138)
            b.air(t,.198,4927.,772.,.866,.038)
    elif index==23: # soaked bristle and dry paper
        for j in range(3 if big else 1):
            t=hit+.277*j
            b.air(t,.251,731.,3219.,.786,.044)
            b.air(t+.059,.149,4331.,631.,.832,.042)
            b.splinters(t+.029,11,.128,.317,False)
            b.drip(t+.147,3,.046,.388)
    elif index==24: # chain unwinds, barb catches, water folds over
        for j in range(6):
            b.metallic(hit+.024*j,932.+j*57,.343,.086)
        b.tap(hit+.155,193.,.984)
        b.air(hit+.101,.229,1732.,267.,.827)
        if big:
            b.drip(hit+.214,18,.218,.29)
            b.air(hit+.367,.318,462.,3519.,1.49,.1)
            b.tap(hit+.462,164.,.808,.228)
    elif index==25: # loose bamboo lots, then a mark cleaves
        b.splinters(hit,15,.078,.679,False)
        b.tap(hit,643.37,.527,.085)
        for j in range(5 if big else 1):
            t=hit+.094+.124*j
            b.tap(t,791.,.785,.108)
            b.air(t,.093,3842.,276.,.782,.008)
    elif index==26: # acidic bubbles and a distant bronze rim
        b.metallic(hit,432.,.479,.235)
        b.drip(hit+.009,11,.214)
        b.air(hit+.03,.194,1331.,3943.,.787,.039)
        if big:
            b.drip(hit+.191,20,.412,.731)
            b.air(hit+.175,.541,984.,337.,1.167,.102)
    elif index==27: # solar lens, progressively intensifying sizzle
        b.air(hit,.174,352.,5574.,.984,.028)
        b.metallic(hit+.074,1368.,.437,.211)
        for j in range(5 if big else 1):
            t=hit+.079+.166*j
            b.layer(t,.227,.029,.787+.082*j,3526.,941.,.437)
            b.splinters(t,4,.122,.431)
    elif index==28: # paired crescent shears
        b.air(hit,.269,2694.,374.,1.091,.026)
        b.air(hit+.032,.227,733.,2483.,.907,.061)
        if big:
            b.air(hit+.139,.321,476.,3287.,1.297,.18)
            b.tap(hit+.368,179.,.931)
            b.metallic(hit+.371,1533.,.798,.29)
            b.metallic(hit+.619,1384.,.613,.217)
        else:b.metallic(hit+.146,1781.,.462,.177)
    elif index==29: # silk banner, low filtered gust and fading vapour
        b.air(hit,.256,264.,993.,1.136,.034)
        b.tap(hit+.063,218.,.496,.156)
        for j in range(7 if big else 2):
            b.layer(hit+.057+.062*j,.252,.036,.897,647.+j*57.,173.,.21)
        if big:b.air(hit+.147,.621,774.,86.,1.141,.151)

    elif index==30: # jointed hoof strikes and powdered snow
        for t in ([0.,.056,.254,.319,.559,.603] if big else [0.,.059,.196]):
            b.tap(hit+t,301.,.928,.125)
            b.splinters(hit+t+.011,5,.042,.427)
        b.air(hit+.034,.208,1973.,446.,.833,.064)
        if big:b.air(hit+.218,.511,2437.,174.,.853,.12)
    elif index==31: # lacquered plates locking and deep shell impact
        for t in ([0.,.031,.076,.117] if big else [0.,.062]):
            b.metallic(hit+t,476.,.602,.174)
            b.tap(hit+t+.016,293.,.712,.093)
        b.stone(hit+.054,.853)
        if big:
            b.air(hit+.128,.447,163.,452.,.961,.082)
            b.layer(hit+.142,.512,.017,.339,171.,145.,.182)
    elif index==32: # rattan catch and soft silk petals
        b.tap(hit,529.,.56,.089)
        b.air(hit+.012,.261,3981.,813.,.864,.07)
        b.splinters(hit+.029,12,.134,.321)
        if big:
            for j in range(6):
                t=hit+.278+j*.064
                b.layer(t,.112,.008,.555,2734.,591.,.548)
                b.metallic(t,1638.,.23,.171)
    elif index==33: # granular falling sand and a backward tick
        b.metallic(hit,1596.,.613,.236)
        b.splinters(hit,27,.253,.329)
        b.air(hit,.247,6256.,1941.,.691,.019)
        if big:
            b.layer(hit+.079,.488,.301,.826,436.,4561.,.741)
            b.layer(hit+.582,.307,.216,.776,237.,1774.,.361)
            b.splinters(hit+.406,23,.28,.276)
    elif index==34: # ice scrape, boiling plume, opposing splashes
        b.drip(hit,9,.127,.789)
        b.air(hit,.262,3174.,642.,.878,.034)
        if big:
            b.splinters(hit+.27,11,.134,.649)
            b.air(hit+.184,.337,451.,2245.,.892,.074)
            b.air(hit+.507,.376,4327.,751.,1.314,.034)
            b.drip(hit+.503,11,.171,.655)
    elif index==35: # ceramic rattle, pour, knuckles and palm
        b.metallic(hit,577.,.484,.109)
        b.drip(hit,7,.075,.576)
        for j in range(6 if big else 1):
            t=hit+.089+.115*j
            b.air(t-.069,.127,2231.,282.,.984,.026)
            b.tap(t,183.+31.*(j%2),1.061)
            if j==5:b.stone(t,.77)
    elif index==36: # hollow stalks split and slivers take flight
        for j in range(3 if big else 1):
            t=hit+.193*j
            b.tap(t,477.,.683,.142)
            b.layer(t+.013,.187,.003,.614,1262.,801.,.127)
            b.splinters(t+.008,8,.123,.96,False)
            b.air(t+.026,.204,982.,3684.,.674,.045)
    elif index==37: # leather foot plant, asymmetric slicing afterwind
        b.tap(hit,157.,.958,.127)
        b.splinters(hit+.027,4,.049,.54,False)
        for j in range(6 if big else 1):
            t=hit+.032*j
            b.air(t,.222,2814.+j*219.,239.,.734,.024)
        if big:b.air(hit+.138,.389,160.,1521.,.86,.094)
    elif index==38: # horsehair sweep and a thin metallic deflection
        for j in range(3 if big else 1):
            t=hit+.211*j
            b.layer(t,.271,.039,1.07,4892.,722.,.826)
            b.air(t+.018,.164,1668.,5778.,.594,.047)
            b.splinters(t+.019,11,.124,.286)
            b.metallic(t+.09,1973.,.232,.127)
    elif index==39: # successive stone seals with displaced gravel
        for j in range(6 if big else 2):
            t=hit+.083*j
            b.stone(t,.456+.092*j)
            b.tap(t+.006,691.-44*j,.552,.076)
        if big:b.layer(hit+.365,.389,.032,.668,101.,51.,.336)
    elif index==40: # lacquer click followed by four differently weighted shadows
        b.tap(hit,868.,.712,.074)
        b.air(hit+.021,.177,886.,3524.,.776,.052)
        b.air(hit+.104,.191,3963.,249.,1.134,.028)
        if big:
            b.metallic(hit+.135,1053.,.579,.168)
            b.tap(hit+.221,417.,.89,.09)
            b.stone(hit+.313,.78)
            b.layer(hit+.381,.341,.055,1.16,1311.,421.,.244)
    elif index==41: # needle spin, then metal, wood, water, ember, earth
        b.metallic(hit,798.,.422,.197)
        b.layer(hit+.016,.231,.041,.761,2947.,531.,.472)
        b.tap(hit+.078,477.,.711,.168)
        if big:
            b.splinters(hit+.224,5,.067,.991,False)
            b.drip(hit+.388,7,.104,.764)
            b.air(hit+.556,.232,3726.,425.,.91)
            b.stone(hit+.751,.958)
    return b

def main(directory):
    directory.mkdir(parents=True,exist_ok=True)
    lengths=[]
    for index in range(18,42):
        for strong,prefix in [(False,'charm'),(True,'ult')]:
            take=design(index,strong)
            take.finish(directory,prefix+str(index))
            lengths.append(take.last/RATE)
    print('Original dry combat layers',len(lengths),'duration range',min(lengths),max(lengths))
if __name__=='__main__':
    parser=ArgumentParser()
    parser.add_argument('--out',type=Path,default=OUT)
    main(parser.parse_args().out)
