extends Control
## One projection for the 3-D set, physical silhouettes and the separate pixel pass.
const Video=preload("res://scripts/video.gd")
const Stage=preload("res://scripts/stage.gd")
const Effects=preload("res://scripts/relic_fx.gd")
var stage=Stage.new()
var fx=Effects.new()
var alerts=preload("res://scripts/threat_ink.gd").new()
var lens=ShaderMaterial.new()
var landscape=SubViewport.new()
var art=SubViewport.new()
var paper=TextureRect.new()
var effects=TextureRect.new()
var focus=ShaderMaterial.new()
var reduced=false
var economy=false
var last_title=true

func fit(field:Vector2i,brush:Vector2i):
	if landscape.size!=field:landscape.size=field
	if art.size!=brush:
		art.size=brush
		art.canvas_transform=Transform2D.IDENTITY.scaled(Vector2(brush)/Video.BRUSH)
		fx.precision=brush.x/Video.BRUSH.x
	var supersampled=brush.x>maxf(get_viewport_rect().size.x,get_viewport_rect().size.y)
	effects.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR if supersampled else CanvasItem.TEXTURE_FILTER_NEAREST
	paper.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	lens.set_shader_parameter("sample_scale",field.x/1280.)
	landscape.render_target_update_mode=SubViewport.UPDATE_ONCE
	art.render_target_update_mode=SubViewport.UPDATE_ONCE

func setup(world,small=false,field:=Vector2i.ZERO,brush:=Vector2i.ZERO,live:bool=false):
	economy=small
	size=Vector2(1600,900)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	if field==Vector2i.ZERO:field=Video.target(get_viewport_rect().size,Video.SMALL if economy else Video.HD)
	if brush==Vector2i.ZERO:brush=Vector2i(960,540) if economy else Video.HD
	landscape.size=field
	landscape.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	landscape.name="Theatre"
	add_child(landscape)
	landscape.add_child(stage)
	stage.setup(world,live,small)
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.texture=landscape.get_texture()
	paper.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	paper.size=size
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.shader=preload("res://shaders/lens.gdshader")
	lens.set_shader_parameter("rice",Stage.STOCK)
	lens.set_shader_parameter("blur",.9)
	paper.material=lens
	add_child(paper)
	art.name="Vermilion"
	art.disable_3d=true
	art.size=Vector2i.ONE
	art.transparent_bg=true
	art.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(art)
	art.add_child(fx)
	effects.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	effects.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	effects.texture=art.get_texture()
	effects.size=size
	effects.mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus.shader=preload("res://shaders/front.gdshader")
	effects.material=focus
	add_child(effects)
	# Hostile lines stay crisp on the physical canvas even when the hero is masked.
	alerts.name="ThreatInk"
	alerts.scale=size/Video.BRUSH
	add_child(alerts)
	fit(field,brush)

func show_frame(game,menu_time:float,low:bool=false,outro:float=0.,alpha:float=1.):
	reduced=low
	var is_menu=game==null
	lens.set_shader_parameter("closeup",is_menu)
	lens.set_shader_parameter("impact",0. if low or is_menu else game.shake*.723)
	lens.set_shader_parameter("danger",0. if is_menu else game.red*1.873)
	stage.reduced=low
	stage.decor_mode=fx.effect_mode
	if is_menu:
		if stage.impact.owner_id:stage.impact.forget()
		stage.showcase(.63 if reduced else menu_time)
	else:
		stage.fight(game,reduced,outro,alpha)
	lens.set_shader_parameter("district",stage.climate.zone)
	lens.set_shader_parameter("arrival",stage.climate.fade)
	lens.set_shader_parameter("moment",stage.season_clock)
	lens.set_shader_parameter("travel",stage.eye)
	var haze=stage.climate.haze
	lens.set_shader_parameter("fog_color",Vector3(haze.r,haze.g,haze.b))
	lens.set_shader_parameter("calm",1. if low else .0)
	lens.set_shader_parameter("dusk",stage.dusk)
	focus.set_shader_parameter("show_actor",.0 if is_menu else 1.)
	if game:focus.set_shader_parameter("clear_at",stage.project(game.p,1.43+sin(game.ultimate/1.64*PI)*.472)/size)
	fx.set_frame(stage,game,reduced)
	alerts.precision=fx.precision
	alerts.decoration_mode=fx.effect_mode
	alerts.set_frame(stage,game,reduced)
	landscape.render_target_update_mode=SubViewport.UPDATE_ONCE
	art.render_target_update_mode=SubViewport.UPDATE_ONCE
	last_title=is_menu
