"""Exercise the packaged Godot game with isolated Win32 window messages."""
from pathlib import Path
import re,os, time, tempfile, subprocess, ctypes as ct
from ctypes import wintypes as w
ROOT=Path(__file__).resolve().parents[1]
VERSION=re.search(r'^config/version="([0-9.]+)"', (ROOT/'kunlun/project.godot').read_text('utf8'), re.M)[1]
GAME=Path(os.environ.get("INKBOUND_BUILD_DIR",ROOT/"release"/('v'+VERSION))).resolve()/"一念斩万妖.exe"
dll=ct.windll.user32
dll.GetWindowThreadProcessId.argtypes=[w.HWND,ct.POINTER(w.DWORD)]
dll.PostMessageW.argtypes=[w.HWND,w.UINT,w.WPARAM,w.LPARAM]
tests=[(0x57,(0,1)),(0x41,(-1,0)),(0x53,(0,-1)),(0x44,(1,0)),(38,(0,1)),(37,(-1,0)),(40,(0,-1)),(39,(1,0))]
def run():
    with tempfile.TemporaryDirectory(dir=ROOT/'review') as folder:
        p=Path(folder)
        mask=0x08000000
        startup=subprocess.STARTUPINFO()
        startup.dwFlags=subprocess.STARTF_USESHOWWINDOW
        startup.wShowWindow=subprocess.SW_HIDE
        env=dict(os.environ,APPDATA=str(p),LOCALAPPDATA=str(p))
        args=[str(GAME),'--audio-driver','Dummy','--windowed','--position','-4100,-3100','--resolution','960x540','--log-file',str(p/'game.log'),'--script',str(ROOT/'kunlun/tests/window_keys.gd'),'--',str(p)]
        with subprocess.Popen(args,cwd=ROOT,creationflags=mask|subprocess.BELOW_NORMAL_PRIORITY_CLASS,startupinfo=startup,env=env) as game:
            try:
                target=p/'handle'
                end=time.monotonic()+90
                while game.poll() is None and not (target.exists() and target.stat().st_size) and time.monotonic()<end:time.sleep(.084)
                if not target.is_file():
                    print((p/'game.log').read_text('utf8',errors='replace')[-650:] if (p/'game.log').exists() else 'No probe log')
                    raise RuntimeError("The test window did not finish drawing")
                handle=int(target.read_text())
                def send(code,state):
                    check=w.DWORD()
                    dll.GetWindowThreadProcessId(handle,ct.byref(check))
                    assert check.value==game.pid and game.poll() is None
                    scan=dll.MapVirtualKeyW(code,0)
                    arg=(1|(scan<<16)|((1<<24) if code<41 else 0))|(0 if state else (3<<30))
                    assert dll.PostMessageW(handle,0x100 if state else 0x101,code,arg)
                time.sleep(.82)
                for code,_ in tests:
                    send(code,True)
                    time.sleep(.268)
                    send(code,False)
                    time.sleep(.15)
                game.wait(timeout=31)
                lines=(p/'motion.log').read_text('utf-8').splitlines()
                print("Window key samples",lines)
                if game.returncode!=0:print((p/'game.log').read_text('utf8')[-360:])
                assert len(lines)==len(tests) and game.returncode==0
                for row,(_,direction) in zip(lines,tests):
                    a,b,x,y,n=map(float,row.split())
                    assert (a,b)==direction and x*a+y*b>.18 and abs(y*a-x*b)<.01
                print("PASS packaged Win32 W A S D and arrows")
            finally:
                if game.poll() is None:
                    game.terminate()
                    game.wait(timeout=10)
if __name__=="__main__":run()
