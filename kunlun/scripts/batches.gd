extends RefCounted
## One Godot MultiMesh per material/animated sheet, no node churn during combat.
var bins={}
var meshes={}
var counts={}
func create(parent:Node,key:String,mesh:Mesh,material:Material,count:int,shadows:bool=true):
	var node=MultiMeshInstance3D.new()
	node.name="Set_"+key
	parent.add_child(node)
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.use_custom_data=true
	m.mesh=mesh
	m.instance_count=count
	m.visible_instance_count=0
	m.custom_aabb=AABB(Vector3(-112,-25,-112),Vector3(224,64,224))
	node.multimesh=m
	node.material_override=material
	if not shadows:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	meshes[key]=node
	bins[key]=m
	counts[key]=0

func begin():
	for k in counts: counts[k]=0
func place(key:String,pose:Transform3D,tint:Color=Color.WHITE):
	var mm:MultiMesh=bins[key]
	var n:int=counts[key]
	if n>=mm.instance_count:
		return
	mm.set_instance_transform(n,pose)
	mm.set_instance_color(n,Color.WHITE)
	mm.set_instance_custom_data(n,tint)
	counts[key]=n+1
func end():
	for k in counts:
		bins[k].visible_instance_count=counts[k]
		meshes[k].visible=counts[k]>0
