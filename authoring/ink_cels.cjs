'use strict';
// Offline orthographic rasterizer for Blender YAO1 + Godot's joint transforms.
// No driver, external packages or display required. Reads triangles, never
// starts from another creature's illustration or a warped reference sprite.
const fs=require('fs'), zlib=require('zlib'), path=require('path'), assert=require('assert');
const [binary, folder, ...focus]=process.argv.slice(2);
assert(binary && folder,'node authoring/ink_cels.cjs parts.klm pose_directory [ids...]');
const target=file=>path.resolve(folder,file);
function readModel() {
  const data=fs.readFileSync(binary);
  let offset=4;
  assert.equal(data.toString('ascii',0,4),'YAO1');
  const u32=()=>{offset+=4;return data.readUInt32LE(offset-4)};
  function name(){
    const len=data.readUInt16LE(offset);
    offset+=2+len;
    return data.toString('utf8',offset-len,offset);
  }
  function array(n,t=Float32Array){
    const start=data.byteOffset+offset;
    offset+=4*n;
    return new t(data.buffer.slice(start,start+n*4));
  }
  const figures=new Map(), count=u32();
  for(let i=0;i<count;i++){
    const key=name();
    name(); // parent and pivot are baked into the world matrices
    array(3);
    const n=u32(), ix=u32(), id=+key.slice(1,3);
    const piece={key:key.slice(4),vertices:array(n*3),normals:array(n*3),
      colors:array(n*4),tri:array(ix,Uint32Array),project:new Float32Array(n*9)};
    if(!figures.has(id))figures.set(id,[]);
    assert(ix%3===0);
    figures.get(id).push(piece);
  }
  assert.equal(offset,data.length);
  return figures;
}
const ramp=[.069,.14,.227,.32,.421,.546,.658,.77,.895];
// Sample the same ink steps as the existing Compatibility-rendered sheets.
const tones=[0x060d1a,0x13202c,0x223440,0x374d56,0x516c73,0x728d8f,0x97afad,0xb8c9c1,0xe1e2cb,0xfffadc];
const ruby=[0x3d0e1a,0x811e24,0xce3124,0xff6330];
const ochre=[0x3e2824,0x6f442d,0xad6e3f,0xdeab5d,0xffda92];
const aqua=[0x75b2b8,0xb4e9db];
function smooth(a,b,x){let t=Math.max(0,Math.min(1,(x-a)/(b-a)));return t*t*(3-2*t)}
function shader(nx,ny,nz,r,g,b){
 let u=1/Math.sqrt(nx*nx+ny*ny+nz*nz+.0000001);
 let sun=(-.63*nx+.885*ny-.373*nz)*u/Math.sqrt(.63*.63+.885*.885+.373*.373);
 let light=Math.floor((sun+.19)*3+.17)*.073;
 let front=Math.abs((.49*ny+.871*nz)*u);
 let tone=.248*r+.65*g+.102*b;
 let paper=smooth(.619,.955,tone);
 let lum=(tone*(.912+light*.92)+light*.312+.084*paper+.365*smooth(.65,.945,1-front)*smooth(.24,.66,sun))*.94;
 if(r-g>.189&&g<.46){let s=lum+r*.42;return ruby[s<.37?0:s<.56?1:s<.737?2:3]}
 if(r-b>.139&&r>g&&g>b)return ochre[lum<.22?0:lum<.403?1:lum<.588?2:lum<.759?3:4];
 if(b-r>.178&&lum>.56)return aqua[lum<.69?0:1];
 for(let j=0;j<9;j++)if(lum<ramp[j])return tones[j];
 return tones[9];
}

const tilt=.478, up=Math.sqrt(1-tilt*tilt);
// Godot serialises the X, Y and Z basis columns followed by the origin.
// Normalisation uses the inverse-transpose for scaled, articulated parts.
function project(parts,poses,frame) {
  let left=Infinity,top=Infinity,right=-Infinity,bottom=-Infinity;
  let off=frame*parts.length*21;
  for (const part of parts) {
    const v=part.project, p=part.vertices, normal=part.normals, rgb=part.colors;
    const m=poses.subarray(off,off+21);
    off+=21;
    for(let i=0,k=0,r=0;i<p.length;i+=3,k+=9,r+=4){
      const x=p[i],y=p[i+1],z=p[i+2];
      const xx=x*m[0]+y*m[3]+z*m[6]+m[9];
      const yy=x*m[1]+y*m[4]+z*m[7]+m[10];
      const zz=x*m[2]+y*m[5]+z*m[8]+m[11];
      const sy=tilt*zz-up*yy;
      left=Math.min(left,xx); right=Math.max(right,xx);
      top=Math.min(top,sy); bottom=Math.max(bottom,sy);
      v[k]=xx; v[k+1]=sy; v[k+2]=tilt*yy+up*zz;
      for(let j=0;j<3;j++){
        v[k+3+j]=normal[i]*m[j+12]+normal[i+1]*m[j+15]+normal[i+2]*m[j+18];
        v[k+6+j]=rgb[r+j];
      }
    }
  }
  assert(Number.isFinite(left+top+right+bottom) && right-left>.01 && bottom-top>.01);
  return {left,top,right,bottom};
}
function render(parts,poses,frame,ppm,icon=false){
  const bounds=project(parts,poses,frame);
  if(icon) ppm=Math.min(102/(bounds.right-bounds.left),86/(bounds.bottom-bounds.top));
  const xmin=Math.floor(ppm*bounds.left)-4, ymin=Math.floor(ppm*bounds.top)-4;
  const w=Math.ceil(ppm*bounds.right)-xmin+4, h=Math.ceil(ppm*bounds.bottom)-ymin+4;
  const width=w*3,height=h*3;
  assert(w>4 && h>4 && w<450 && h<450);
  const depth=new Float32Array(width*height);
  depth.fill(-Infinity);
  const filter=new Uint32Array(width*height);
  for (const piece of parts) {
    const v=piece.project,t=piece.tri;
    for(let k=0;k<v.length;k+=9){
      v[k]=(v[k]*ppm-xmin)*3;
      v[k+1]=(v[k+1]*ppm-ymin)*3;
    }
   for(let j=0;j<t.length;j+=3){
      let c=t[j]*9,d=t[j+1]*9,e=t[j+2]*9;
      let ax=v[c],ay=v[c+1],bx=v[d],by=v[d+1],cx=v[e],cy=v[e+1];
      let px=bx-ax,py=by-ay,qx=cx-ax,qy=cy-ay;
      let det=px*qy-py*qx;
      if(Math.abs(det)<.00001)continue;
      let xlo=Math.floor(Math.min(ax,bx,cx)),xhi=Math.ceil(Math.max(ax,bx,cx));
      let ylo=Math.floor(Math.min(ay,by,cy)),yhi=Math.ceil(Math.max(ay,by,cy));
      for(let y=ylo;y<yhi;y++)for(let x=xlo;x<xhi;x++){
         let rx=x+.5-ax,ry=y+.5-ay;
         let vc=(rx*qy-ry*qx)/det,vd=(px*ry-py*rx)/det,ve=1-vc-vd;
         if(Math.min(vc,vd,ve)<0)continue;
         let i=x+width*y;
         let z=v[c+2]*ve+v[d+2]*vc+v[e+2]*vd;
         if(z<=depth[i])continue;
         depth[i]=z;
         filter[i]=shader(v[c+3]*ve+v[d+3]*vc+v[e+3]*vd,v[c+4]*ve+v[d+4]*vc+v[e+4]*vd,
                    v[c+5]*ve+v[d+5]*vc+v[e+5]*vd,v[c+6]*ve+v[d+6]*vc+v[e+6]*vd,
                    v[c+7]*ve+v[d+7]*vc+v[e+7]*vd,v[c+8]*ve+v[d+8]*vc+v[e+8]*vd);
      }
   }
 }
// A 3 x 3 vote selects a painted sample instead of blending new colours.
 let img=new Uint32Array(w*h);
 let pix=new Uint32Array(9);
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let n=0,sr=0,sg=0,sb=0;
    for(let j=0;j<3;j++)for(let a=0;a<3;a++){
       let color=filter[(y*3+j)*width+x*3+a];
       if(!color)continue;
       sr+=color>>16;sg+=color>>8&255;sb+=color&255;
       pix[n++]=color;
    }
    if(n<2)continue;
    sr/=n;sg/=n;sb/=n;
    let best=-255,colour=0;
    for(let i=0;i<n;i++){
       let c=pix[i],r=c>>16,g=c>>8&255,b=c&255;
       let score=255-Math.sqrt((sr-r)**2+(sg-g)**2+(sb-b)**2)+Math.max(0,r-g)*.33;
       if(score>best){colour=c;best=score}
    }
    img[y*w+x]=colour;
 }

  let x0=w,y0=h,x1=0,y1=0;
  const ink=new Uint32Array(img.length);
  const green=c=>c>>8&255;
  for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){
    const i=y*w+x;
    const l=img[i-1],r=img[i+1],u=img[i-w],b=img[i+w];
    let c=img[i];
    if(!c){
      if(!(l||r||u||b))continue;
      c=0x0b111c;
    }else{
      const ave=(green(l)+green(r)+green(u)+green(b))*.25;
      if(green(c)>92 && ave<48.45 && (c>>16)-(c&255)<30.6 &&
         Math.max(Math.abs(green(l)-green(r)),Math.abs(green(u)-green(b)))<35.19)c=tones[5];
      if(green(c)>186 && ave<123.68 && (!l||!u))c=tones[9];
    }
    ink[i]=c;
    x0=Math.min(x0,x);y0=Math.min(y0,y);
    x1=Math.max(x1,x);y1=Math.max(y1,y);
  }
  // Every region has exactly one transparent texel on each edge.
  assert(x0<=x1 && x0>0 && x1<w-1 && y0>0 && y1<h-1);
  x0--; y0--;
  const cw=x1-x0+2,ch=y1-y0+2;
  const pixels=new Uint32Array(cw*ch);
  for(let i=0;i<ch;i++){
    const loc=(y0+i)*w+x0;
    pixels.set(ink.subarray(loc,loc+cw),i*cw);
  }
  return {frame,pixels,w:cw,h:ch,left:xmin+x0,top:ymin+y0};
}
function chunk(key,data){
 let bytes=Buffer.alloc(12+data.length);
 bytes.writeUInt32BE(data.length);bytes.write(key,4);data.copy(bytes,8);
 let crc=-1;
 for(let i=4;i<bytes.length-4;i++){
   crc^=bytes[i];for(let k=0;k<8;k++)crc=crc&1?(crc>>>1)^0xedb88320:crc>>>1;
 }
 bytes.writeUInt32BE((~crc)>>>0,bytes.length-4);
 return bytes;
}

function canvas(w,h,base=0) {
  const pixels=new Uint32Array(w*h);
  pixels.fill(base);
  return {pixels,w,h};
}
function paste(out,tile,x,y) {
  assert(x>=0 && y>=0 && x+tile.w<=out.w && y+tile.h<=out.h);
  for(let i=0;i<tile.h;i++)for(let j=0;j<tile.w;j++){
    const c=tile.pixels[i*tile.w+j];
    if(c)out.pixels[(y+i)*out.w+x+j]=c;
  }
}
function png(tile,name,scale=1){
  const w=tile.w*scale,h=tile.h*scale;
  const header=Buffer.alloc(13);
  header.writeUInt32BE(w); header.writeUInt32BE(h,4);
  header[8]=8; header[9]=3;
  const palette=new Map([[0,0]]);
  const rgb=Buffer.alloc((w+1)*h);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const c=tile.pixels[Math.floor(y/scale)*tile.w+Math.floor(x/scale)];
    if(!palette.has(c))palette.set(c,palette.size);
    rgb[y*(w+1)+x+1]=palette.get(c);
  }
  assert(palette.size<50);
  const plte=Buffer.from(Array.from(palette.keys()).flatMap(v=>[v>>16,v>>8&255,v&255]));
  const body=Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',header),
      chunk('PLTE',plte),chunk('tRNS',Buffer.from([0])),chunk('IDAT',zlib.deflateSync(rgb,{level:9})),chunk('IEND',Buffer.alloc(0))]);
  fs.writeFileSync(target(name),body);
  return body.length;
}
function pack(tiles,meta){
  // Offsets are measured from a single floor point shared by every pose.
  // Reuse exact duplicate frames e.g. a final hold, with no pose quantisation.
  const placed=[], shared=new Map();
  let left=0,top=0,bottom=0;
  for(const item of tiles){
    left=Math.max(left,-item.left,item.left+item.w);
    top=Math.max(top,-item.top);
    bottom=Math.max(bottom,item.top+item.h);
    const key=item.w+'_'+Buffer.from(item.pixels.buffer).toString('base64');
    if(!shared.has(key)){
      shared.set(key,item);
      placed.push(item);
    }
    item.cel=shared.get(key);
  }
  meta.foot=top;
  meta.w=2*left;
  meta.h=top+bottom;
  placed.sort((a,b)=>b.h-a.h||a.frame-b.frame);
  let best;
  for(let width=768;width<=4096;width+=32){
    let x=0,y=0,high=0,right=0;
    const slots=[];
    for(const item of placed){
      if(x+item.w>width){x=0;y+=high;high=0}
      slots.push([x,y]);
      x+=item.w;
      right=Math.max(right,x);
      high=Math.max(high,item.h);
    }
    const height=y+high;
    if(height<=4096 && (!best||right*height<best.area))
      best={slots,width:right,height,area:right*height};
  }
  if(!best)throw new Error('Atlas exceeds 4096 px');
  const sheet=canvas(best.width,best.height);
  for(let j=0;j<placed.length;j++){
    const at=best.slots[j], item=placed[j];
    paste(sheet,item,at[0],at[1]);
    item.xy=at;
  }
  const regions=Buffer.alloc(tiles.length*8);
  for(const item of tiles){
    const offset=item.frame*8, xy=item.cel.xy;
    regions.writeUInt16BE(xy[0],offset);
    regions.writeUInt16BE(xy[1],offset+2);
    [item.w,item.h,left+item.left,top+item.top].forEach((value,i)=>regions.writeUInt8(value,offset+4+i));
  }
  meta.regions=regions.toString('base64');
  return sheet;
}
// Original midtone washes from bake_yao.gd. The paper, shadows and
// vermilion tell remain constant even when the creature is cold or green.
const moss=[0x1b3337,0x354b46,0x586a58,0x829277,0xa8bba0];
const reed=[0x1f3539,0x325249,0x527262,0x79957e,0xaebe99];
const sea=[0x133142,0x1a4157,0x2e6378,0x548499,0x85b8ba];
const jade=[0x183644,0x214c51,0x276c65,0x4c9584,0x82bba3];
const washes={40:reed,43:moss,44:sea,52:sea,56:jade};
function bake(id,parts){
  tones.splice(2,5,...(washes[id]||[0x223440,0x374d56,0x516c73,0x728d8f,0x97afad]));
  const spec=JSON.parse(fs.readFileSync(target('pose_'+id+'.json'),'utf8'));
  assert.deepStrictEqual(parts.map(p=>p.key),spec.parts);
  const meta=spec.meta, frames=spec.rows*meta.dir;
  const poses=new Float32Array(fs.readFileSync(target('pose_'+id+'.bin')).buffer);
  assert.equal(poses.length,frames*parts.length*21);
  const tiles=[];
  for(let frame=0;frame<frames;frame++)tiles.push(render(parts,poses,frame,meta.density));
  const sheet=pack(tiles,meta);
  const size=png(sheet,'yao_'+id+'.png');
  const icon=canvas(112,96);
  const glyph=render(parts,poses,spec.icon,meta.density,true);
  paste(icon,glyph,Math.floor((112-glyph.w)*.5),Math.floor((96-glyph.h)*.5));
  png(icon,'icon_'+id+'.png');
  fs.writeFileSync(target('page_'+id+'.json'),JSON.stringify(meta));
  const names=['run','wind','act','hurt','wind2','act2','wind3','act3','flare'].filter(k=>k in meta.clips);
  const proof=canvas(meta.w*5,names.length*meta.h,0x97acb0);
  names.forEach((name,y)=>{
    const [row,n]=meta.clips[name];
    const frame=row+(name.startsWith('wind')?n-1:name==='flare'?Math.floor(n/2):1);
    for(let col=0;col<5;col++){
      const t=tiles[frame*meta.dir+col*2];
      paste(proof,t,meta.w*col+meta.w/2+t.left,meta.h*y+meta.foot+t.top);
    }
  });
  png(proof,'proof_'+id+'.png',2);
  console.log(id,meta.density+' px/m',frames,'poses',sheet.w+' x '+sheet.h,Math.round(size/1024)+' KiB',meta.w+' x '+meta.h);
}
for (const [id,parts] of readModel())if(!focus.length||focus.includes(String(id)))bake(id,parts);
