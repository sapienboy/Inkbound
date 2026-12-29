extends SceneTree
## Run after import. Decode every real texture, check padding and layout,
## and prove that the region index names independent views of the same pose.
const Silk=preload("res://scripts/silk_actor.gd")
const CLIPS=["idle","walk","run","turnL","turnR","draw","back","break","dash","hurt","cast","spear","palm","seal","menu"]
var checked=0
var occupied=0
var source_bytes=0
var clips=[]

func check_page(p:Dictionary):
	var cols=int(p.dir)
	var rows=int(p.rows)
	var portrait=p.clips.has("menu")
	assert(cols==(1 if portrait else 16))
	var raw=FileAccess.get_file_as_bytes(p.sheet)
	var original=Image.new()
	var ok=original.load_webp_from_buffer(raw)
	assert(ok==OK)
	var img=load(p.sheet).get_image()
	assert(img.get_data()==original.get_data(),"Imported texture is not pixel-identical to "+str(p.sheet))
	assert(img.get_width()<=4096 and img.get_height()<=4096)
	source_bytes+=raw.size()
	occupied+=img.get_width()*img.get_height()
	var regions=Marshalls.base64_to_raw(p.regions)
	var feet=Marshalls.base64_to_raw(p.contacts)
	assert(regions.size()==rows*cols*12 and feet.size()==rows*8)
	var used={}
	for clip in p.clips:
		assert(clip in CLIPS and clip not in clips)
		clips.append(clip)
		var seq=p.clips[clip]
		var count=int(seq[1])
		assert(count>=5 and (not portrait or count>=80))
		for i in count:
			var row=int(seq[0])+i
			assert(row>=0 and row<rows and row not in used)
			used[row]=true
			var k=row*8
			assert(feet[k+3]>=128 and feet[k+7]>=128)
			if clip not in ["dash","run","turnL","turnR"]:
				assert(mini(feet[k+3],feet[k+7])==128,"Neither foot is grounded")
			var signatures={}
			for column in cols:
				var base=(row*cols+column)*12
				var rect=Rect2i(regions.decode_u16(base),regions.decode_u16(base+2),regions.decode_u16(base+4),regions.decode_u16(base+6))
				var relative=Vector2i(regions.decode_u16(base+8),regions.decode_u16(base+10))
				assert(Rect2i(Vector2i.ZERO,img.get_size()).encloses(rect))
				assert(relative.x<int(p.pivot[0]) and relative.y<int(p.pivot[1]))
				var cell=img.get_region(rect)
				assert(cell.get_used_rect()==Rect2i(Vector2i.ONE,rect.size-Vector2i(2,2)))
				signatures[hash(cell.get_data())]=true
				checked+=1
			assert(signatures.size()==cols,"Repeated heading in "+str([clip,row]))
	assert(used.size()==rows)

func _initialize():
	var pages=JSON.parse_string(FileAccess.get_file_as_string(Silk.INDEX))
	for label in pages:check_page(pages[label])
	assert(clips.size()==CLIPS.size())
	for clip in ["spear","palm","seal"]:
		var b={"wave_count":1,"pose":clip}
		assert(is_equal_approx(Silk.timing(b,.379),.379))
		b.wave_count=3
		assert(is_equal_approx(Silk.timing(b,.456),.379))
		assert(is_equal_approx(Silk.timing(b,1.),1.))
	var b={"motion":.178,"pose":"run","facing":.0,"travel":.0}
	assert(Silk.motion(b)=="walk")
	b.motion=.954
	assert(Silk.motion(b)=="run")
	b.travel=PI*.5
	assert(Silk.motion(b)=="turnL")
	b.travel=-PI*.5
	assert(Silk.motion(b)=="turnR")
	print("PASS ",checked," silk poses, ",clips.size()," sequences, ",source_bytes," lossless bytes, ",snapped(occupied*4./1048576.,.1)," MiB RGBA8")
	quit()
