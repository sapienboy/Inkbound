extends RefCounted
## The collider and contact shadow belong to the original prop. Only the
## painted surface, its bounds and the anchor pixel change with the season.
const BASE="res://assets/pixels/"
const ART="res://assets/seasons/"
const SURFACES={
	"relic":["relic","cane_relic","ridge_relic","port_relic","shrine_relic","astral_relic"],
	"lamp":["lamp","cane_lamp","ridge_lamp","port_lamp","shrine_lamp","astral_lamp"],
	"stele":["stele","cane_stele","ridge_stele","port_stele","shrine_stele","astral_stele"],
	"post":["post","cane_post","ridge_post","port_post","shrine_post","astral_post"],
	"beam":["beam","cane_beam","ridge_beam","port_beam","shrine_beam","astral_beam"],
	"lintel":["lintel","cane_lintel","ridge_lintel","port_lintel","shrine_lintel","astral_lintel"],
	"pavilion":["pavilion","cane_pavilion","ridge_pavilion","port_pavilion","shrine_pavilion","astral_pavilion"],
	"deity":["deity","watermill","bell_tower","junk","censer","astrolabe"],
	"cedar":["cedar","bamboo","ginkgo","willow","wind_pine","ice_pine"],
	"plum":["plum","bamboo_wind","maple","willow_arch","cypress","hoarfrost"],
	"canopy":["canopy","bamboo","maple","willow","wind_pine","hoarfrost"],
	"rock":["rock","mossy","shale","flagstone","flint","drift"],
	"outcrop":["rock","karst","red_cliff","lotus_bank","basalt","serac"],
	"reed":["reed","bracken","miscanthus","rush","rush","icebuds"],
	"flower":["reed","bracken","miscanthus","lilies","rush","icebuds"],
}
var pictures={}
var sheets={}
var faces={}
var meshes={}
var washes={}

func setup():
	var first=JSON.parse_string(FileAccess.get_file_as_string(BASE+"pieces.json"))
	var seasonal=JSON.parse_string(FileAccess.get_file_as_string(ART+"flora.json"))
	seasonal.merge(JSON.parse_string(FileAccess.get_file_as_string(ART+"monuments.json")))
	seasonal.merge(JSON.parse_string(FileAccess.get_file_as_string(ART+"buildings.json")))
	for key in first:
		if key in ["ground","deck","water","snow"]:continue
		faces[key]=first[key]
		sheets[key]=first[key]
		pictures[key]=load(BASE+key+".png")
	for key in seasonal:
		sheets[key]=seasonal[key]
		pictures[key]=load(ART+key+".png")
	for key in SURFACES:
		faces[key]=first[SURFACES[key][0]]
		for name in SURFACES[key]:assert(pictures.has(name))

func install(key:String,mat:ShaderMaterial,mesh:QuadMesh,wash:ShaderMaterial=null):
	if wash:washes[key]=wash
	meshes[key]=mesh
	var first=SURFACES[key][0] if SURFACES.has(key) else key
	swap(key,first,mat)

func season(zone:int,sprites:Dictionary):
	for key in SURFACES:
		swap(key,SURFACES[key][zone],sprites[key])

func swap(key:String,name:String,mat:ShaderMaterial):
	var data=sheets[name]
	faces[key]=data
	var size=Vector2(data[0],data[1])
	meshes[key].size=size/20.
	for ink in [mat,washes.get(key)]:
		if ink==null:continue
		ink.set_shader_parameter("turning",name=="watermill")
		ink.set_shader_parameter("grid",size)
		ink.set_shader_parameter("art",pictures[name])

func variant(kind:String,zone:int,p:Vector2,a:float,s:float)->String:
	if zone==0:return kind
	# Coordinates stay stable when leaving and re-entering a section.
	var cluster=sin(a*2.453+p.y*1.04-p.x*.28)
	if kind=="rock" and ((s>1.23 and cluster>-.485) or cluster>.733):
		return "outcrop"
	if kind=="reed" and zone==3 and cluster>.422:
		return "flower"
	if kind=="cedar" and cluster<-.256:
		return "plum"
	return kind
