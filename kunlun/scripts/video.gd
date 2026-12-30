extends RefCounted
## One 16:9 field. All sizes below are physical render-target pixels.
const CANVAS=Vector2(1600,900)
const HD=Vector2i(2560,1440)
const BRUSH=Vector2(640,360)
const LIGHT=Vector2i(1600,900)
const SMALL=Vector2i(864,486)
var full=true
var light=false
var window_rect=Rect2i()
var available=false
var mobile=false
var screen=Vector2i.ZERO
var native_size=Vector2i.ZERO
var field_size=Vector2i.ZERO
var effect_size=Vector2i.ZERO
var adapter=""

static func target(extent:Vector2,limit:Vector2i)->Vector2i:
	var unit=clampi(roundi(minf(extent.x/16.,extent.y/9.)),1,limit.x/16)
	return Vector2i(16,9)*unit

func apply_size(size:Vector2,rotated:bool):
	screen=Vector2i(size)
	var layout=Vector2(size.y,size.x) if rotated else size
	native_size=target(layout,HD)
	field_size=target(layout,SMALL if mobile else LIGHT if light else HD)
	# Glyphs and danger indicators retain supersampling even with lighter scenery.
	effect_size=Vector2i(960,540) if mobile else HD

func initialize(window:Window,config:ConfigFile,testing:bool):
	adapter=RenderingServer.get_video_adapter_name().strip_edges()
	if not adapter:adapter="WebGL 2" if OS.has_feature("web") else "—"
	mobile=OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	if OS.has_feature("web") and DisplayServer.is_touchscreen_available() and maxi(window.size.x,window.size.y)<=1280:
		mobile=true
	available=not mobile and not OS.has_feature("web") and DisplayServer.get_name()!="headless"
	light=config.get_value("display","lighter_scene",false)
	full=config.get_value("display","fullscreen",true)
	if not available or testing:return
	# Respect an explicit command-line resolution and an embedded editor window.
	var switches=OS.get_cmdline_args()
	for flag in ["--windowed","-w","--resolution","--position","--fullscreen","-f","--maximized","-m","--wid","--script","-s"]:
		if flag in switches:return
	if OS.has_feature("editor") or "windowed" in OS.get_cmdline_user_args():return
	if full:
		window.mode=Window.MODE_FULLSCREEN
	else:
		place(window)

func place(window:Window):
	var area=DisplayServer.screen_get_usable_rect(window.current_screen)
	var box=window_rect
	if not box.has_area() or not area.encloses(box):
		var pixels=target(Vector2(area.size)*.857,Vector2i(1920,1080))
		box=Rect2i(area.get_center()-pixels/2,pixels)
	window.size=box.size
	window.position=box.position

static func is_full(window:Window)->bool:
	return window.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]

func toggle(window:Window):
	if not available:return
	full=not is_full(window)
	if full:
		if window.mode==Window.MODE_WINDOWED:
			window_rect=Rect2i(window.position,window.size)
		window.mode=Window.MODE_FULLSCREEN
	else:
		window.mode=Window.MODE_WINDOWED
		place(window)
