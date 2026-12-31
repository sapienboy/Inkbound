extends SceneTree
## Export the optional, offline reference from the actual combat definitions.
## Usage from the repository root, after importing the game
## godot --headless --path kunlun --script ../authoring/wanbaolu.gd -- ../authoring/wanbaolu.html ../review/Wanbaolu.html
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or not args[1].to_lower().ends_with(".html") or args[0]==args[1]:
		push_error("Expected an HTML template and an output HTML path")
		quit(1)
		return
	var b=Battle.new(Land.new(),4)
	var k=b.kit
	var catalog={"relics":[],"trios":[],"links":[],"factors":k.LINK_FORCE,"duration":[b.joint_period(2),b.joint_period(3)]}
	for id in k.BARE:
		catalog.relics.append({"id":id,"name":k.NAMES[id],"short":k.SHORT[id],"spell":k.ACT[id],
			"act":k.USE[id],"role":k.ROLES[id],"second":k.SECOND[id],"third":k.LAST[id],
			"release":k.RELEASE[id],"cool":"%.2f"%b.relic_period(id),"group":k.Sets.of(id)})
	for idx in k.Sets.SETS.size():
		catalog.trios.append({"id":idx,"name":k.Sets.NAMES[idx],"members":k.Sets.SETS[idx],"tip":k.Sets.TIPS[idx]})
	for idx in k.Links.COUNT:
		catalog.links.append({"id":idx,"name":k.Links.TITLES[idx],"a":k.Links.FIRST[idx],"b":k.Links.OTHER[idx],
			"hint":k.Links.HINT[idx],"trigger":k.Links.QUICK[idx],"cd":"%.1f"%k.Links.GAPS[idx]})
	if catalog.relics.size()!=54 or catalog.links.size()!=16 or catalog.trios.size()!=18:
		push_error("Unexpected number of entries")
		quit(1)
		return
	var html=FileAccess.get_file_as_string(args[0])
	if not html.contains("/*DATA*/{}") or not html.contains("/*ART*/[]") or not html.contains("{{VERSION}}"):
		push_error("Missing reference template")
		quit(1)
		return
	var images=[]
	for id in k.BARE:
		var png=FileAccess.get_file_as_bytes("res://assets/gear/%d.png"%id)
		if png.size()<24 or png.decode_u32(0)!=0x474e5089:
			push_error("Bad gear icon "+str(id))
			quit(1)
			return
		images.append(Marshalls.raw_to_base64(png))
	var version=ProjectSettings.get_setting("application/config/version","")
	html=html.replace("{{VERSION}}",version)
	html=html.replace("/*DATA*/{}",JSON.stringify(catalog).replace("<","\\u003c"))
	html=html.replace("/*ART*/[]",JSON.stringify(images))
	var out=FileAccess.open(args[1],FileAccess.WRITE)
	if out==null:
		push_error("Cannot write "+args[1])
		quit(1)
		return
	out.store_string(html)
	var ok=out.get_error()==OK
	out.close()
	if ok:print("PASS wanbaolu ",version," ",catalog.relics.size()," ",catalog.trios.size()," ",catalog.links.size())
	quit(0 if ok else 1)
