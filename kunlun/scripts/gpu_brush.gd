extends RefCounted
## All geometry belongs to the transparent effects viewport. Particle
## transforms are evaluated by the canvas vertex shaders. Clock uniforms
## follow the simulation, including hit stops, pause and restored games.
const Weather=preload("res://shaders/weather_ink.gdshader")
const Spray=preload("res://shaders/strike_spray.gdshader")
const SKY_COUNT=152
const QUADS=12
const MARKS=48
const COVER=AABB(Vector3(-156.,-124.,-2.),Vector3(952.,608.,4.))
var air:MultiMeshInstance2D
var sparks:MultiMeshInstance2D
var sky:ShaderMaterial
var fire:ShaderMaterial
var used:=0
var zone:=-1
var count:=-1
var tilt:=-1.
var projected:=0
var ready=false

func layer(parent:Node,key:String,order:int,shader:Shader,mesh:Mesh,total:int)->MultiMeshInstance2D:
	var node=MultiMeshInstance2D.new()
	node.name=key
	node.z_index=order
	node.material=ShaderMaterial.new()
	node.material.shader=shader
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_2D
	batch.use_custom_data=true
	batch.use_colors=true
	batch.mesh=mesh
	batch.instance_count=total
	batch.visible_instance_count=0
	batch.custom_aabb=COVER
	node.multimesh=batch
	parent.add_child(node)
	return node

func burst_mesh()->ArrayMesh:
	var vertices=PackedVector2Array()
	var uv=PackedVector2Array()
	var ids=PackedInt32Array()
	for i in QUADS:
		for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			uv.append(corner)
			vertices.append(corner*2.-Vector2.ONE+Vector2(4.*i,.0))
		var start=i*4
		ids.append_array(PackedInt32Array([start,start+1,start+2,start,start+2,start+3]))
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_INDEX]=ids
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

func setup(parent:Node):
	if ready:return
	var quad=QuadMesh.new()
	quad.size=Vector2(2.,2.)
	air=layer(parent,"Weather",-3,Weather,quad,SKY_COUNT)
	sparks=layer(parent,"Strikes",-2,Spray,burst_mesh(),MARKS)
	sky=air.material
	fire=sparks.material
	var rng=RandomNumberGenerator.new()
	rng.seed=942367
	for i in SKY_COUNT:
		var weight=rng.randf()
		var p=Vector2(rng.randf(),rng.randf())*Vector2(698.,408.)
		var phase=rng.randf()
		air.multimesh.set_instance_transform_2d(i,Transform2D.IDENTITY)
		air.multimesh.set_instance_custom_data(i,Color(p.x,p.y,weight,phase))
		air.multimesh.set_instance_color(i,Color(rng.randf(),rng.randf(),.0,1.))
	ready=true

func frame(f):
	if not ready:return
	var hill=f.view
	var index:int=hill.climate.zone
	var amount:int=[87,43,56,46,125,109][index] if f.b else 116
	if f.small:amount=0
	elif hill.get_viewport().size.x<1000:amount=floori(amount*.672)
	var extra:int=0 if amount==0 else ceili(amount/6.) if index==4 else ceili(amount/13.) if index==5 else 5 if index in [1,2] else 0
	if zone!=index or count!=amount:
		zone=index
		count=amount
		sky.set_shader_parameter("district",index)
		sky.set_shader_parameter("amount",amount)
		air.multimesh.visible_instance_count=amount+extra
	if tilt!=f.d:
		tilt=f.d
		fire.set_shader_parameter("slope",tilt)
	if amount>0:
		var at:Vector2=hill.eye
		var t:float=hill.season_clock
		var gust:=sin(.714*t)+.464*sin(t*1.419+.826)
		sky.set_shader_parameter("motion",Vector4(-at.x*f.pp,at.y*f.pp*f.d,t,gust))
		sky.set_shader_parameter("air",Vector2(f.d,hill.climate.light))

func begin():
	used=0
	projected=0

func add(at:Vector2,type:int,span:float,phase:float,angle:float,k:float,seed_value:int,n:int):
	if not ready or used>=MARKS or k<.03 or n<=0:return
	var batch:=sparks.multimesh
	var qty:=mini(QUADS,n)
	batch.set_instance_transform_2d(used,Transform2D(.0,at))
	batch.set_instance_custom_data(used,Color(float(type),span,phase,angle))
	batch.set_instance_color(used,Color(clampf(k,.0,1.),(seed_value&255)/255.,qty/float(QUADS),1.))
	projected+=qty
	used+=1

func finish():
	if ready and sparks.multimesh.visible_instance_count!=used:sparks.multimesh.visible_instance_count=used
