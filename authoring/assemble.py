"""Stage a relocatable Godot Web build and a separate single-file offline edition.
Both read exactly the same compiled pack and runtime. No deployment or credentials."""
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import hashlib,gzip,base64,json,re,os
D=Path(__file__).resolve().parents[1]
VERSION=re.search(r'^config/version="([0-9.]+)"', (D/'kunlun/project.godot').read_text('utf8'), re.M)[1]
R=Path(os.environ.get('INKBOUND_BUILD_DIR',D/'release'/('v'+VERSION))).resolve()
src=R/'web'
offline=R/'一念斩万妖.html'
def digest(b):return hashlib.sha256(b).hexdigest()[:14]
def write(p,b):
    out=p.with_suffix(p.suffix+'.tmp')
    out.write_bytes(b)
    out.replace(p)
data={p.name:p.read_bytes() for p in src.glob('index.*') if p.name!='index.html'}
html=(src/'index.html').read_text('utf8')
bundle={}
name={}
def put(raw,content):
    p=Path(raw)
    hashed=p.stem+'.'+digest(content)+p.suffix
    bundle[hashed]=content
    name[raw]=hashed
for raw,b in data.items():
    if raw not in ('index.js','index.png','index.wasm'):put(raw,b)
# Keep the exported executable identical in all editions. Ship the Web runtime
# deflated so the complete Toy bundle stays below its expanded-file budget.
wasm=gzip.compress(data['index.wasm'],compresslevel=8,mtime=0)
# The network asset is the gzip stream. Hash that stream immediately
# before its extension, like every other cacheable file in the Web pack.
put('index.wasm.gz',wasm)
name['index.wasm']='index.wasm'
js=data['index.js'].decode()
def replace_module(js,part,expression):
    old="return "+chr(96)+"${loadPath}"+part+chr(96)+";"
    assert js.count(old)==1,(part,js.count(old))
    return js.replace(old,'return '+expression+';')
modules=['.audio.worklet.js','.audio.position.worklet.js']
for ext in modules:js=replace_module(js,ext,json.dumps('./'+name['index'+ext]))
assert js.count('return fetch(file).then(')==1
js=js.replace('return fetch(file).then(','return prefetchInkbound(file).then(')
js="""async function prefetchInkbound(file){
 if(!String(file).endsWith('.wasm')) return fetch(file);
 const response=await fetch("""+json.dumps('./'+name['index.wasm.gz'])+""");
 if(!response.ok) return response;
 const bytes=new Uint8Array(await response.arrayBuffer());
 let body=bytes;
 if(bytes[0]===31&&bytes[1]===139){
    if(!window.DecompressionStream)throw new Error("请用支持 gzip 解压的新版浏览器。");
    body=new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
 }
 return new Response(body,{headers:{'Content-Type':'application/wasm'}});
}
"""+js
put('index.js',js.encode())
config_match=re.search(r'const GODOT_CONFIG = (.*?);',html)
config=json.loads(config_match.group(1))
config.update(mainPack=name['index.pck'],executable=Path(name['index.wasm']).stem)
config['fileSizes']={name[k]:len(data[k]) for k in ['index.wasm','index.pck']}
common=html.replace('lang="en"','lang="zh-CN"')
common=common.replace('Your browser does not support the canvas tag.','请使用支持 WebGL 2 的浏览器打开。').replace('Your browser does not support JavaScript.','请在浏览器中开启 JavaScript。')
common=common.replace('An unknown error occurred.','场景载入失败，请刷新后重试。').replace('Error\\nThe following features required to run Godot projects on the Web are missing:\\n','当前浏览器缺少以下功能，请使用支持 WebGL 2 的浏览器。\\n')
common=re.sub(r'<img id="status-splash".*?>','<div id="heading">一念斩万妖</div><span class="caption">正 在 入 山</span>',common)
common=common.replace('</style>',"""#status{background:radial-gradient(ellipse at 49% 136%,#36555b,#122631 63%,#0f1c27);visibility:visible}
#heading{font:clamp(29px,7vw,90px)/1.8 KaiTi,STKaiti,serif;color:#f9eed2;letter-spacing:.138em}
.caption{color:#dfbf82;font:clamp(14px,2.1vw,22px) KaiTi,serif;letter-spacing:.34em}
#status-progress{height:4px;width:min(55vw,460px);accent-color:#e7b56e;bottom:18%}
#canvas{width:100vw;height:100vh;touch-action:none}
</style>""")
icon=base64.b64encode((D/'kunlun'/'assets'/'seal.svg').read_bytes()).decode()
common=common.replace('<title>一念斩万妖</title>', '<title>一念斩万妖 · HD</title>')
common=common.replace('<title>','<meta name="application-name" content="Inkbound '+VERSION+'"><link rel="icon" href="data:image/svg+xml;base64,'+icon+'"><title>',1)
keyfocus=(D/'authoring'/'keyfocus.js').read_text('utf8')
assert '<script src="index.js"></script>' in common
common=common.replace('<script src="index.js"></script>','<script>'+keyfocus+'</script><script src="index.js"></script>')
def config_text(d):return 'const GODOT_CONFIG = '+json.dumps(d,separators=(',',':'))+';'
page=common.replace(config_match.group(0),config_text(config)).replace('src="index.js"','src="./'+name['index.js']+'"')
bundle['index.html']=page.encode('utf8')
assert sum(map(len,bundle.values()))<50000000 and len(bundle['index.html'])<1000000
temp=R/'Toy.new'
with ZipFile(temp,'w',ZIP_DEFLATED,compresslevel=8) as z:
    for file,contents in sorted(bundle.items()):z.writestr(file,contents)
toy=R/'一念斩万妖-Toy.zip'
temp.replace(toy)
with ZipFile(toy) as z:
    assert not z.testzip()
    assert z.read(name['index.pck'])==data['index.pck']
    assert gzip.decompress(z.read(name['index.wasm.gz']))==data['index.wasm']
print('Toy',toy.stat().st_size,'expanded',sum(map(len,bundle.values())),'entry',len(bundle['index.html']))
# No requests or server are required for local playback. Use the same loader path
# as Godot's generated script, giving it streaming Responses for the two local files.
embedded_js=data['index.js'].decode().replace('if("serviceWorker"in navigator','if(location.protocol!=="file:"&&"serviceWorker"in navigator')
for ext in modules:
    source=data['index'+ext].decode()
    embedded_js=replace_module(embedded_js,ext,json.dumps("data:application/javascript;base64,"+base64.b64encode(source.encode()).decode()))
assert embedded_js.count('return fetch(file).then(')==1
embedded_js=embedded_js.replace('return fetch(file).then(','return kunlunStream(file).then(')
compressed={k:base64.b64encode(gzip.compress(data[k],compresslevel=7,mtime=0)).decode() for k in ('index.wasm','index.pck')}
bridge="""const kunlunBundle="""+json.dumps(compressed,separators=(',',':'))+""";
async function kunlunStream(asset){
 const key=String(asset).split('/').pop(),payload=kunlunBundle[key];
 if(!payload)throw new Error("缺少离线资源 "+key);
 const parts=[];
 for(let offset=0;offset<payload.length;offset+=65536){
    const bin=atob(payload.slice(offset,offset+65536));
    const piece=new Uint8Array(bin.length);
    for(let j=0;j<bin.length;j++)piece[j]=bin.charCodeAt(j);
    parts.push(piece);
 }
 if(!window.DecompressionStream)throw new Error("请使用支持 DecompressionStream 的新版 Chrome 或 Edge。");
 const r=new Blob(parts).stream().pipeThrough(new DecompressionStream('gzip'));
 return new Response(r,{headers:{'Content-Type':key.endsWith('.wasm')?'application/wasm':'application/octet-stream'}});
}
"""
assert '</script' not in embedded_js.lower()
offline_html=common.replace('<script src="index.js"></script>', '<script>'+bridge+embedded_js+'\n</script>')
write(offline,offline_html.encode('utf8'))
print("Offline",offline.stat().st_size)
