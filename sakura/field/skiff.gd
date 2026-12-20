extends Node3D
## A shallow-draft, planked lake skiff. The parent transform is the mooring.
## Local X points to the bow and the loaded waterline is Y = 0.

const UP := Vector3.UP
const SIDE := Vector3.BACK
const SECTIONS := 30
const PLANKS := ["522f27","744330","8b5435","a26d41"]
var _hull := Node3D.new()
var _s := SurfaceTool.new()
var _paper := StandardMaterial3D.new()
var _glow := OmniLight3D.new()
var _oak := Color("7f4c33").srgb_to_linear()
var _cedar := Color("c28855").srgb_to_linear()
var _dark := Color("382129").srgb_to_linear()
var _rope := Color("d6aa72").srgb_to_linear()

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,shade:Color):
	var n := (c-a).cross(b-a).normalized()
	_s.set_normal(n)
	_s.set_color(shade)
	for p in [a,b,c,a,c,d]:
		_s.add_vertex(p)

func _timber(a:Vector3,b:Vector3,width:float,depth:float,shade:Color):
	var axis := (b-a).normalized()
	var edge := axis.cross(UP if absf(axis.y)<.98 else SIDE).normalized()
	var u := edge*width*.5
	var v := edge.cross(axis)*depth*.5
	_quad(a+v-u,a+v+u,b+v+u,b+v-u,shade)
	_quad(a-v+u,a-v-u,b-v-u,b-v+u,shade*.70)
	_quad(a-v-u,a+v-u,b+v-u,b-v-u,shade*.83)
	_quad(a+v+u,a-v+u,b-v+u,b+v+u,shade*.83)
	_quad(a+v-u,a-v-u,a-v+u,a+v+u,shade*.64)
	_quad(b+v+u,b-v+u,b-v-u,b+v-u,shade*.64)

func _pole(a:Vector3,b:Vector3,r:float,shade:Color):
	var axis := (b-a).normalized()
	var u := axis.cross(UP if absf(axis.y)<.98 else SIDE).normalized()*r
	var v := axis.cross(u)
	for j in 8:
		var phi := TAU*j/8.
		var n := u*cos(phi)+v*sin(phi)
		var m := u*cos(phi+PI*.25)+v*sin(phi+PI*.25)
		_quad(a+n,b+n,b+m,a+m,shade)

# The hull flares outward as it rises. The sculling end is wider and lower.
func _point(t:float,h:float,side:float) -> Vector3:
	var bow := pow(maxf(t,0.),2.6)
	var stern := pow(maxf(-t,0.),3.1)
	var beam := (.71-.675*bow-.483*stern)*(1.-.12*t*t)
	var x := t*(2.59+.31*h)
	var y := -.206+.62*h+(.39*bow+.225*stern)*(.55+.45*h)
	return Vector3(x,y,side*beam*(.60+.4*h))

func _shell():
	for i in SECTIONS:
		var a := -1.+2.*i/SECTIONS
		var b := -1.+2.*(i+1)/SECTIONS
		_quad(_point(a,0.,-1.),_point(a,0.,1.),_point(b,0.,1.),_point(b,0.,-1.),_dark)
		for side:float in [-1.,1.]:
			for j in 4:
				var lo := j*.25
				var hi := lo+.25
				var wood := Color(PLANKS[j]).srgb_to_linear()
				var p := _point(a,lo,side)
				var q := _point(b,lo,side)
				_quad(p,q,_point(b,hi,side),_point(a,hi,side),wood)
				_pole(p,q,.009,_dark)
			var u := _point(a,1.,side)
			var v := _point(b,1.,side)
			_timber(u,v,.102,.085,_dark)
			_timber(u+UP*.047,v+UP*.047,.088,.024,_cedar)
			_timber(_point(a,.82,side),_point(b,.82,side),.033,.027,_cedar)
		# Two short raised decks protect the ends from spray.
		if i<5 or i>=SECTIONS-5:
			var tint := _cedar*.84 if i%2 else _cedar
			_quad(_point(a,.94,-1.),_point(b,.94,-1.),_point(b,.94,1.),_point(a,.94,1.),tint)
			_timber(_point(a,.94,-1.),_point(a,.94,1.),.009,.013,_dark)
	for t:float in [-1.,1.]:
		_quad(_point(t,0.,-1.),_point(t,1.,-1.),_point(t,1.,1.),_point(t,0.,1.),_oak)
		_timber(_point(t,1.,-1.),_point(t,1.,1.),.094,.092,_dark)
		_timber(_point(t,0.,0.),_point(t,1.,0.)+UP*.09,.095,.103,_dark)
	for i in range(-3,4):
		var length := 1.96-.035*i*i
		_timber(Vector3(-length,.065,.135*i),Vector3(length,.065,.135*i),.126,.047,_oak if i%2 else _cedar*.58)
	for i in range(-3,4):
		for side:float in [-1.,1.]:
			_timber(_point(i*.2,.24,side*.88),_point(i*.2,.96,side*.93),.06,.057,_dark)
	for x:float in [-1.08,.16,1.26]:
		_timber(Vector3(x,.378,-.618),Vector3(x,.378,.618),.305,.068,_cedar*.8)
		for z:float in [-.52,.52]:
			_timber(Vector3(x,.097,z*.78),Vector3(x,.365,z),.072,.064,_oak)
			_pole(Vector3(x,.407,z),Vector3(x,.418,z),.014,_dark)

func _paddle():
	var grip := Vector3(-.14,.77,-.25)
	var lock := Vector3(-1.23,.513,.665)
	var axis := (lock-grip).normalized()
	_pole(grip,lock+axis*.98,.034,_cedar)
	_pole(grip,grip+axis*.30,.039,_oak)
	_timber(lock+axis*.82,lock+axis*1.21,.108,.052,_oak)
	_timber(lock+axis*1.08,lock+axis*2.17,.205,.042,_cedar*.76)
	_timber(lock-UP*.09,lock+UP*.10,.066,.057,_dark)
	_pole(lock-axis*.09,lock+axis*.093,.052,_rope)
	# A coil of hemp on the aft deck.
	for i in 74:
		var a := i*.32
		var b := a+.32
		var center := Vector3(-2.13,.514,.0)
		var p := center+Vector3(cos(a),.002*i,sin(a))*(.074+.00194*i)
		var q := center+Vector3(cos(b),.002*(i+1),sin(b))*(.074+.00194*(i+1))
		_pole(p,q,.013,_rope)

func _lantern():
	var place := Vector3(1.94,.45,-.23)
	var top := place+UP*.99
	var c := top+SIDE*.32-UP*.285
	_pole(place,top+UP*.08,.03,_oak)
	_pole(top-SIDE*.07,top+SIDE*.413,.021,_dark)
	_pole(c+UP*.12,top+SIDE*.32,.008,_dark)
	for h:float in [-.164,.164]:
		_timber(c+UP*h-SIDE*.137,c+UP*h+SIDE*.137,.27,.042,_dark)
	for i in 8:
		var p := c+Vector3(cos(i*PI*.25),0,sin(i*PI*.25))*.126
		_pole(p-UP*.156,p+UP*.156,.007,_oak)
	var body := CylinderMesh.new()
	body.top_radius=.125
	body.bottom_radius=.125
	body.height=.302
	body.radial_segments=16
	_paper.albedo_color=Color("ffda97")
	_paper.emission_enabled=true
	_paper.emission=Color("ffaf44")
	body.material=_paper
	var lamp := MeshInstance3D.new()
	lamp.mesh=body
	lamp.position=c
	lamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hull.add_child(lamp)
	_glow.position=c
	_glow.omni_range=3.8
	_glow.light_color=Color("ffac51")
	_hull.add_child(_glow)

func setup():
	add_child(_hull)
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	_shell()
	_paddle()
	_lantern()
	var grain := StandardMaterial3D.new()
	grain.cull_mode=BaseMaterial3D.CULL_DISABLED
	grain.vertex_color_use_as_albedo=true
	grain.roughness=.84
	_s.set_material(grain)
	_s.index()
	var wood := MeshInstance3D.new()
	wood.mesh=_s.commit()
	_hull.add_child(wood)
	_s.clear()
	animate(.0,.0)

func animate(t:float,night:float):
	_hull.position.y=.035*sin(t*1.52)+.016*sin(t*2.04+.7)
	_hull.rotation=Vector3(.039*sin(t*1.43),.026*sin(t*.48),.013*sin(t*1.62+.43))
	_paper.emission_energy_multiplier=.095+night*3.8
	_glow.light_energy=night*2.35
	_glow.visible=night>.035
