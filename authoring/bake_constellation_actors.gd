extends SceneTree
## Godot 4.5.1. Bake only the articulated combat pieces from their original SVG.
## --headless --script ../authoring/bake_constellation_actors.gd --
## ../authoring/constellation_actors.svg assets/gear/constellation_actors.png
const INKS=[
	"0d1b27","1f3240","314050","5e6874","818f9a","a4b6bf","c1d2d6","dce8e5","fffbe3","fffefa",
	"4c2d25","653b2a","875032","9e603a","b97949","cf9460","dab083","ebc89b","f9d7a8","ffebc7",
	"662229","9f3925","c84f28","e9773b","ffaf5c","f6c860","ffe595","fff5c9","ffb498","ffe0d2",
	"0d3848","145767","217680","2c998f","2cbbb3","76c9b7","9af8de","c8fae5","477759","87aa73",
	"112e54","1c4870","336591","5198b5","6bb8cd","8bdfed","b1f6ff","d7f9ff"
]
var inks=PackedColorArray()
var swatch={}

func pigment(raw:Color)->Color:
	var key=(raw.r8>>2)*4096 + (raw.g8>>2)*64 + (raw.b8>>2)
	if swatch.has(key):return swatch[key]
	var sample=Color8((raw.r8&252)+2,(raw.g8&252)+2,(raw.b8&252)+2)
	var best=INF
	var shade=inks[0]
	for c in inks:
		var d=sample-c
		var error=2.0*d.r*d.r+3.0*d.g*d.g+1.6*d.b*d.b
		if error<best:
			shade=c
			best=error
	swatch[key]=shade
	return shade

func paint(image:Image):
	var h=image.get_height()
	var w=image.get_width()
	var src=image.duplicate()
	var grain=RandomNumberGenerator.new()
	grain.seed=52433
	var scumble={inks[31]:inks[1],inks[34]:inks[31],inks[22]:inks[13],inks[25]:inks[23],inks[45]:inks[43]}
	for y in range(1,h-1):
		for x in range(1,w-1):
			var raw=src.get_pixel(x,y)
			if raw.a>=.475:
				var c=pigment(raw)
				if scumble.has(c) and grain.randf()<.033:c=scumble[c]
				image.set_pixel(x,y,c)
			else:image.set_pixel(x,y,Color(0,0,0,0))

# Write a standard, palette-indexed PNG. The Godot image encoder emits RGBA
# even when the image only contains 48 pigments and one transparent slot.
func png_number(value:int)->PackedByteArray:
	return PackedByteArray([value>>24,(value>>16)&255,(value>>8)&255,value&255])

func png_chunk(file:FileAccess,title:String,data:PackedByteArray):
	var chunk=title.to_ascii_buffer()+data
	file.store_buffer(png_number(data.size()))
	file.store_buffer(chunk)
	var crc=0xffffffff
	for byte in chunk:
		crc^=byte
		for _i in 8:
			crc=(crc>>1)^(0xedb88320 if crc&1 else 0)
	file.store_buffer(png_number(crc^0xffffffff))

func store_sheet(image:Image,output:String)->bool:
	var w=image.get_width()
	var h=image.get_height()
	var palette=PackedByteArray([0,0,0])
	var lookup={0:0}
	for i in inks.size():
		var c=inks[i]
		palette.append_array(PackedByteArray([c.r8,c.g8,c.b8]))
		lookup[c.to_rgba32()]=i+1
	var scan=PackedByteArray()
	scan.resize((w+1)*h)
	for y in h:
		for x in w:
			scan[(w+1)*y+x+1]=lookup.get(image.get_pixel(x,y).to_rgba32(),0)
	var file=FileAccess.open(output,FileAccess.WRITE)
	if file==null:return false
	file.store_buffer(PackedByteArray([137,80,78,71,13,10,26,10]))
	png_chunk(file,"IHDR",png_number(w)+png_number(h)+PackedByteArray([8,3,0,0,0]))
	png_chunk(file,"PLTE",palette)
	png_chunk(file,"tRNS",PackedByteArray([0]))
	png_chunk(file,"IDAT",scan.compress(FileAccess.COMPRESSION_DEFLATE))
	png_chunk(file,"IEND",PackedByteArray())
	print(output," ",image.get_size()," ",file.get_position()," B")
	file.close()
	var check=Image.new()
	if check.load_png_from_buffer(FileAccess.get_file_as_bytes(output))!=OK:return false
	check.convert(Image.FORMAT_RGBA8)
	if check.get_data()==image.get_data():return true
	for y in h:
		for x in w:
			var a=image.get_pixel(x,y)
			var b=check.get_pixel(x,y)
			if a.a==0. and b.a==0.:continue
			if a!=b:
				print("ink error ",x," ",y," ",a.to_html()," ",b.to_html())
				return false
	return true

func actors(source:String,output:String)->bool:
	var image=Image.new()
	if image.load_svg_from_string(FileAccess.get_file_as_string(source),1.5)!=OK:return false
	if image.get_size()!=Vector2i(768,876):return false
	paint(image)
	return store_sheet(image,output)

func _initialize():
	for code in INKS:inks.append(Color(code))
	var args=OS.get_cmdline_user_args()
	if args.size()!=2:
		quit(1)
		return
	quit(0 if actors(args[0],args[1]) else 1)
