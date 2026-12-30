extends RefCounted
## Key poses in sculpt space. Root, chest YPR, right fist, blade YPR,
## left wrist and finger direction. Each hand is solved independently.
## Increasing yaw turns to the character's left. Positive pitch raises the tip.
const REST=[Vector3(.018,.0,.922),Vector3(-.612,-.043,.0),
	Vector3(.338,-.508,1.186),Vector3(.163,.066,.289),
	Vector3(.519,.218,1.341),Vector3(.012,.327,.927)]
const DRAW=[Vector3(-.077,-.018,.84),Vector3(-1.011,.073,.099),
	Vector3(.026,-.721,1.495),Vector3(-1.416,.472,.94),
	Vector3(.471,.436,1.301),Vector3(.46,.342,.806)]
const CUT=[Vector3(.142,.0,.798),Vector3(.104,-.227,-.116),
	Vector3(1.021,-.112,1.164),Vector3(.062,-.09,1.19),
	Vector3(.136,.434,1.262),Vector3(.623,.137,.38)]
const RECOVER=[Vector3(.162,.044,.764),Vector3(.521,-.189,-.131),
	Vector3(.583,.363,1.04),Vector3(1.503,-.307,1.012),
	Vector3(-.269,.597,1.41),Vector3(1.647,.456,.969)]
const BACK=[Vector3(.017,.041,.823),Vector3(.419,-.157,-.094),
	Vector3(.416,.339,.914),Vector3(1.381,-.353,1.131),
	Vector3(-.173,.532,1.408),Vector3(1.511,.313,.61)]
const COUNTER=[Vector3(.154,-.01,.851),Vector3(-.28,-.211,.094),
	Vector3(.943,-.221,1.251),Vector3(-.092,.231,1.386),
	Vector3(.238,.541,1.33),Vector3(.712,.169,.912)]
const RISE=[Vector3(.074,-.023,.901),Vector3(-.977,-.018,.164),
	Vector3(.341,-.746,1.531),Vector3(-1.376,.609,.758),
	Vector3(.497,.257,1.287),Vector3(.327,.177,.862)]
const HIGH=[Vector3(-.083,-.01,.88),Vector3(-.793,.192,.049),
	Vector3(.216,-.528,1.837),Vector3(-.951,1.203,.137),
	Vector3(.663,.174,1.214),Vector3(-.19,-.238,.913)]
const CHOP=[Vector3(.156,.0,.741),Vector3(-.174,-.294,-.086),
	Vector3(.967,-.234,1.233),Vector3(.052,-.062,.221),
	Vector3(.107,.503,1.058),Vector3(1.013,-.225,.742)]
const LOW=[Vector3(.194,.028,.649),Vector3(.28,-.337,-.141),
	Vector3(.837,.148,.751),Vector3(.582,-.36,.728),
	Vector3(-.259,.464,1.316),Vector3(2.361,.237,.212)]
const SPEAR=[Vector3(.02,.0,.898),Vector3(-.62,-.024,.016),
	Vector3(.027,-.331,1.061),Vector3(.286,.135,.178),
	Vector3.ZERO,Vector3.ZERO]
const COIL=[Vector3(-.139,.0,.792),Vector3(-.946,.092,.091),
	Vector3(-.43,-.389,.903),Vector3(.226,.15,.447),
	Vector3.ZERO,Vector3.ZERO]
const THRUST=[Vector3(.178,.0,.721),Vector3(-.448,-.258,-.084),
	Vector3(.554,-.279,1.073),Vector3(.092,-.012,.136),
	Vector3.ZERO,Vector3.ZERO]
const EXTEND=[Vector3(.219,.0,.694),Vector3(-.366,-.292,-.117),
	Vector3(.626,-.243,1.007),Vector3(.071,.013,.263),
	Vector3.ZERO,Vector3.ZERO]
const FOLD=[Vector3(-.122,-.034,.825),Vector3(-.932,.079,.123),
	Vector3(.071,-.426,1.048),Vector3(-.137,.28,-.852),
	Vector3(.731,.032,1.39),Vector3(.138,.086,.895)]
const PUSH=[Vector3(.168,.027,.748),Vector3(.284,-.222,-.128),
	Vector3(1.045,-.07,1.062),Vector3(.041,-.113,-.088),
	Vector3(.322,.316,.981),Vector3(.943,.413,.763)]
const STRIKE=[Vector3(.192,.048,.711),Vector3(.351,-.172,-.039),
	Vector3(1.077,-.018,1.152),Vector3(.034,-.041,.261),
	Vector3(.236,.254,.943),Vector3(1.176,.222,.54)]
const SIGN=[Vector3(-.041,.021,.91),Vector3(-.712,.118,.014),
	Vector3(.348,-.46,1.641),Vector3(-.972,-.251,-.351),
	Vector3(.489,.192,1.198),Vector3(-.215,.12,.959)]
const THROW=[Vector3(.089,.0,.857),Vector3(.041,-.175,-.083),
	Vector3(.939,-.157,1.305),Vector3(-.644,-.273,.377),
	Vector3(-.147,.553,1.29),Vector3(1.779,.266,.872)]
const SPREAD=[Vector3(.149,.012,.871),Vector3(.13,-.145,-.047),
	Vector3(.834,.179,1.17),Vector3(.44,-.656,.399),
	Vector3(-.254,.642,1.193),Vector3(2.116,.314,.697)]
const RITUAL=[Vector3(.0,.0,.964),Vector3(-.319,.119,.081),
	Vector3(.471,-.339,1.832),Vector3(-.376,1.396,.234),
	Vector3(.429,.473,1.467),Vector3(.311,1.042,.872)]
const RECOIL=[Vector3(-.107,.047,.781),Vector3(-.952,.302,.293),
	Vector3(.117,-.664,.964),Vector3(-.627,-.31,.829),
	Vector3(.453,.033,1.266),Vector3(-.324,.817,.937)]
const LUNGE=[Vector3(.191,-.032,.68),Vector3(-.194,-.593,.112),
	Vector3(.019,-.531,.865),Vector3(-2.926,-.157,.615),
	Vector3(1.007,.146,1.017),Vector3(.074,-.118,.995)]
const LAND=[Vector3(.183,.0,.681),Vector3(-.41,-.381,.038),
	Vector3(.182,-.614,.872),Vector3(-1.446,-.218,.741),
	Vector3(.716,.244,1.051),Vector3(.123,.156,.721)]

# An uninterrupted close performance. These keys use their own viewing angle,
# blade height and cadence. Keep the boots planted through preparation.
const SALUTE=[Vector3(.034,.0,.882),Vector3(-.867,-.043,.019),
	Vector3(.159,-.584,1.379),Vector3(.364,.267,.268),
	Vector3(.601,.253,1.503),Vector3(.152,.297,1.079)]
const WATCH=[Vector3(.03,.0,.906),Vector3(-.752,-.023,.0),
	Vector3(.282,-.581,1.251),Vector3(.251,-.09,.291),
	Vector3(.551,.063,1.447),Vector3(.143,.586,.944)]
const LIFT=[Vector3(-.05,-.01,.923),Vector3(-.521,.047,.101),
	Vector3(.349,-.658,1.447),Vector3(.235,.757,.37),
	Vector3(.732,.357,1.214),Vector3(.03,.218,1.151)]
const SWEEP=[Vector3(.104,.029,.772),Vector3(-.036,-.188,-.087),
	Vector3(.661,-.269,1.275),Vector3(.897,-.117,.451),
	Vector3(.199,.669,1.059),Vector3(1.033,-.116,.926)]
const FOLLOW=[Vector3(.133,.018,.748),Vector3(.362,-.227,-.127),
	Vector3(.697,.164,1.037),Vector3(1.529,-.347,.743),
	Vector3(-.217,.683,1.106),Vector3(1.874,-.026,.845)]
const CIRCLE=[Vector3(.059,.03,.801),Vector3(.019,-.148,-.039),
	Vector3(.641,.043,1.111),Vector3(1.177,-.452,.601),
	Vector3(.239,.583,1.362),Vector3(1.066,.372,.813)]
const SETTLE=[Vector3(.061,.0,.845),Vector3(-.607,-.093,-.063),
	Vector3(.471,-.472,1.075),Vector3(.418,-.393,.212),
	Vector3(.583,.33,1.267),Vector3(.047,.062,.956)]

const SEQUENCES={
	"draw":[[.0,.203,.395,.665,1.],[REST,DRAW,CUT,RECOVER,REST]],
	"back":[[.0,.209,.395,.657,1.],[REST,BACK,COUNTER,RISE,REST]],
	"break":[[.0,.146,.328,.465,.619,.736,1.],[REST,DRAW,HIGH,CHOP,LOW,LOW,REST]],
	"spear":[[.0,.219,.389,.513,.704,1.],[SPEAR,COIL,THRUST,EXTEND,THRUST,SPEAR]],
	"palm":[[.0,.241,.395,.508,.679,1.],[REST,FOLD,PUSH,STRIKE,STRIKE,REST]],
	"seal":[[.0,.221,.39,.583,1.],[REST,SIGN,THROW,SPREAD,REST]],
	"cast":[[.0,.184,.427,.633,.824,1.],[REST,FOLD,RITUAL,RITUAL,LIFT,REST]],
	"dash":[[.0,.218,.604,1.],[LAND,LUNGE,LUNGE,LAND]],
	"hurt":[[.0,.356,1.],[REST,RECOIL,REST]],
	"menu":[[.0,.158,.327,.422,.498,.559,.612,.683,.774,.886,1.],
		[SALUTE,SALUTE,WATCH,WATCH,LIFT,SWEEP,FOLLOW,CIRCLE,SETTLE,WATCH,SALUTE]],
}

# Use continuous tangents at the key poses. Zero a tangent at each peak and
# during a hold, so the sword cannot move backward while a strike accelerates.
static func velocity(prev:Vector3,next:Vector3):
	var d=Vector3.ZERO
	for j in 3:
		if prev[j]*next[j]>.0:d[j]=2.*prev[j]*next[j]/(prev[j]+next[j])
	return d

static func sample(mode:String,f:float):
	if mode not in SEQUENCES:return REST.duplicate()
	var clock=SEQUENCES[mode][0]
	var poses=SEQUENCES[mode][1]
	var i=0
	while i<clock.size()-2 and clock[i+1]<f:i+=1
	var gap=clock[i+1]-clock[i]
	var u=clampf((f-clock[i])/gap,.0,1.)
	var pose=[]
	for k in 6:
		var a=poses[i][k]
		var b=poses[i+1][k]
		var secant=(b-a)/gap
		var da=Vector3.ZERO
		var db=Vector3.ZERO
		if i>0:da=velocity((a-poses[i-1][k])/(clock[i]-clock[i-1]),secant)
		if i+2<clock.size():db=velocity(secant,(poses[i+2][k]-b)/(clock[i+2]-clock[i+1]))
		pose.append(a.lerp(b,u*u*(3.-2.*u))+gap*u*(1.-u)*((1.-u)*da-u*db))
	return pose
