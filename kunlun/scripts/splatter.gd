extends RefCounted
## Shared coordinates for the swash, the droplets in flight and their
## individual landing points. X faces the cut. Y is the side of the blade.
const WIDTH=96
const HEIGHT=56
const ROWS=12
const SOURCE=Vector2(21.,28.)
const UNITS=23.
const ATLAS_FRAMES=Vector2i(3,4)
# Lateral bias, tip length, trailing droplet spread, belly width.
const BRUSHES=[
	Vector4( .18,1.04, .75,.98), Vector4(-.22,.86,1.12,1.36),
	Vector4(-.35,1.16,.86,.81), Vector4(.32,.93,1.21,.92),
	Vector4(-.19,1.23,.68,.68), Vector4(.11,.76,1.2,1.31),
	Vector4(.35,1.07,.95,1.08), Vector4(-.1,.96,.65,.78),
	Vector4(.07,.91,1.31,1.26),Vector4(-.28,.77,.96,1.15),
	Vector4(-.08,1.13,1.13,.74),Vector4(.12,1.27,.84,.95)]
const DOTS=[
	Vector2(2.27,.11),Vector2(1.35,-.47),Vector2(.71,.58),
	Vector2(1.81,.38),Vector2(.39,-.57),Vector2(1.04,.27),
	Vector2(-.28,.16),Vector2(1.76,-.32)]
static func tip(row:int,i:int)->Vector2:
	var shape:Vector4=BRUSHES[row]
	var point:Vector2=DOTS[i]
	var x=point.x*shape.y*(.916+.061*posmod(3*i+5*row,4))
	var side=point.y*shape.z+shape.x*(.55+point.x*.131)
	if row in [1,3,7,10]:side=shape.x-side
	return Vector2(x,side)

static func landing(row:int,i:int)->float:
	return .124+posmod(i*5+row*2,7)*.014+(.058 if i==0 or i==3 else .0)
