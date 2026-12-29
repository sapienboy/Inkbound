"""Render dry foley for Inkbound. No model, download or network call.
Requires Leonxlnx/earshot 1.0.0, revision 613c86743cc912c1dbbbf7a8c54ac472184b5b05.
See docs/audio.md. Intermediate bounces stay outside the game.
"""
from pathlib import Path
from earshot.make import make
import json
import wave

ROOT=Path(__file__).resolve().parents[1]
DEST=ROOT/"review"/"foley"
DEST.mkdir(exist_ok=True, parents=True)
HITS="""sword/swing knife/swish sword/cut sword/draw clash/sword swish/blade shine/blade
whoosh/rope whoosh/plank whoosh/stick whoosh/low whoosh_fast/sleeve whoosh_fast/whip whoosh_big/thump
cloth/flag cloth/rustle cloth/tear punch/body arrow/hit bow/shot crossbow/shot whip/crack
gavel/strike ice/crack ice/cubes water/plop water/sizzle splash/plunge splash/small anvil/strike
chain/rattle metal/drop gong/hit thunder/crack thunder/roll fire/whoosh hit/wood hit/metal
break/rock impact/deep impact/punch pro_impact/short pro_whoosh_big/reverse
snake/rattle lion/roar gem/sparkle match/strike magic/cast water/drop
step/powder step/twigs step/puddle step/stone step/leaves step/snow step/gravel step/wood""".split()
BEDS="wind/mountain wind/trees wind/open rain/leaves waves/rocks rain/roof fire/small".split()
def render():
    output={}
    for n,sound in enumerate(HITS+BEDS):
        short=sound.replace('/','-')
        bed=sound in BEDS
        seed=12971+n*13
        out=DEST/(short+'.wav')
        try:
            if not out.exists():
                make(out=str(out),sound=sound,mono=True,seed=seed,dur=(8.53 if bed else None),bits=16)
            with wave.open(str(out)) as r:
                assert r.getnchannels()==1 and r.getsampwidth()==2
                length=r.getnframes()/r.getframerate()
            output[short]=[sound,seed,round(length,5)]
            print(n+1,short,round(length,2),flush=True)
        except Exception as e:
            print("FAILED",sound,str(e),flush=True)
    (DEST/"stems.json").write_text(json.dumps(output,indent=1),"utf8")
    assert len(output)==len(HITS)+len(BEDS)
if __name__=="__main__":render()
