extends RefCounted
## Shared map for rendering, navigation cues and terrain interactions. Map y
## increases northwards, matching valley.gd. The scanner is intentionally
## passive: the caller decides movement speed, hazards and passability.
enum { LAND, ROAD, SHALLOW, RIVER, GROVE, ALTAR, BRIDGE }
const MAPS=["pass","groves","ridge","ferry","temple","summit"]
const HALF=168.
const SCALE=4.
const SIZE=1344
const ARCH=Vector2(-.94,19.5)
const PATH="res://assets/seasons/routes/"
const DRY=Vector3(.0,.0,.502)
static var images={}
static var textures={}

func sheet(chapter:int)->Texture2D:
	var zone=posmod(chapter,6)
	if not textures.has(zone):
		textures[zone]=load(PATH+MAPS[zone]+".png")
	return textures[zone]

func data(chapter:int)->Image:
	var zone=posmod(chapter,6)
	if not images.has(zone):
		images[zone]=sheet(zone).get_image()
	return images[zone]

func sample_at(chapter:int,p:Vector2)->Vector3:
	var q=Vector2i(((p+Vector2.ONE*HALF)*SCALE).floor())
	if q.x<0 or q.y<0 or q.x>=SIZE or q.y>=SIZE:return DRY
	var c=data(chapter).get_pixelv(q)
	return Vector3(c.r,c.g,c.b)

func zone_at(chapter:int,p:Vector2)->int:
	var span=(p-ARCH).abs()
	if span.x<=3.44 and span.y<6.:return BRIDGE
	var m=sample_at(chapter,p)
	if m.x>=.67:return RIVER
	if m.x>=.5:return SHALLOW
	if m.z<.46:return ALTAR
	if m.y>=.5:return ROAD
	if m.z>.54:return GROVE
	return LAND
