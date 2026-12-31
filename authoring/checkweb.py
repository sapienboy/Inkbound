from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile,ZIP_DEFLATED
import re,os,threading,subprocess,functools,sys
D=Path(__file__).resolve().parents[1]
VERSION=re.search(r'^config/version="([0-9.]+)"', (D/'kunlun/project.godot').read_text('utf8'), re.M)[1]
dist=Path(os.environ.get('INKBOUND_BUILD_DIR',D/'release'/('v'+VERSION))).resolve()
web=dist/'web'
(D/'review').mkdir(exist_ok=True)
archive=dist/'一念斩万妖-Toy.zip'
with TemporaryDirectory(dir=D/'review') as root:
    folder=Path(root)/'bilibili/toy/kunlun'
    folder.mkdir(parents=True)
    with ZipFile(archive) as z:
        assert not z.testzip()
        assert all('/' not in n and chr(92) not in n and '..' not in n for n in z.namelist())
        assert z.getinfo('index.html').file_size<1000000
        total=sum(f.file_size for f in z.infolist())
        assert total<=50000000
        z.extractall(folder)
        print('Toy',archive.stat().st_size,'expanded',total,flush=True)
    class Handler(SimpleHTTPRequestHandler):
        def log_message(self,*params):pass
    srv=ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Handler,directory=root))
    th=threading.Thread(target=srv.serve_forever,daemon=True)
    th.start()
    try:
        check='terms.cjs' if '--terms' in sys.argv else 'keys.cjs' if '--keys' in sys.argv else 'hd.cjs' if '--hd' in sys.argv else 'play.cjs'
        subprocess.run(['node',str(D/'authoring'/check)],cwd=D,env=dict(os.environ,URL='http://127.0.0.1:%d/bilibili/toy/kunlun/index.html'%srv.server_port),check=True)
    finally:
        srv.shutdown()
        srv.server_close()
        th.join()
