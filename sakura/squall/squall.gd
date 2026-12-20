extends Node3D
## World-space petal currents. The gust changes both advection speed and density.
## All per-petal motion stays on the GPU, including height queries and wrapping.

const PETAL = preload("petal.gdshader")
const RING = preload("ripple.gdshader")
const LENS = preload("near.gdshader")
const LAKE := -7.5
const SIDE := 209
const EXTENT := 208.0
const NAMES := ["疏雨","繁樱","花海"]
var level := 1
var _batches: Array[MultiMesh] = []
var _steps: MultiMesh
var _stride := 0.
var _foot := 0
enum Kind { RAIN, STREAM, LIFT, WATER, LOCAL, VEIL, STEP, BOUGH }
var _rng := RandomNumberGenerator.new()
var _petal: ArrayMesh
var _fine: ArrayMesh
var _silk: ShaderMaterial
var _cove: MultiMeshInstance3D
var _air: ShaderMaterial
var _low:=false
var height_map: Texture2D
var _materials: Array[ShaderMaterial] = []
var _viewer: Camera3D
var _lens: MultiMeshInstance3D
var _local: MultiMeshInstance3D
var _wind := 0.0
var _fall := 0.0
var _suspension := 0.0
var floating := false
var _inset: Array[MultiMesh] = []
var _last := -1.0

func setup(land, camera):
	_viewer = camera
	_rng.seed = 217041
	_petal = _petal_mesh()
	var map := Image.create(SIDE, SIDE, false, Image.FORMAT_RF)
	var lakes: Array[Vector3] = []
	var shoreline: Array[Vector3] = []
	for iz in SIDE:
		for ix in SIDE:
			var x := ix*2.0-EXTENT
			var z := iz*2.0-EXTENT
			var y: float = land.ground(x,z)
			map.set_pixel(ix,iz,Color(y,0,0))
			if y < LAKE-0.05:
				lakes.append(Vector3(x,LAKE+0.024,z))
				if y>LAKE-0.87:
					shoreline.append(lakes[-1])
	height_map = ImageTexture.create_from_image(map)
	_fine = _silk_mesh()
	_silk = _material(preload("silk.gdshader"))
	_silk.set_shader_parameter("heights",height_map)
	var air := _material(PETAL)
	_air = air
	air.set_shader_parameter("heights",height_map)
	# Multiple, unequal currents. A broad flow rises on the lee side of the hill.
	# Each entry gives source, displacement, initial sag and sideways curl in m.
	var lanes := [
		[1850,Vector3(-126,57,-21),Vector3(144,-18,13),-6.0,9.0,3.1],
		[1580,Vector3(-111,31,8), Vector3(118,-9,1),-8.8,-5.0,3.3],
		[1150,Vector3(-94,13,-23),Vector3(110,5,11),-7.1,10.0,2.25],
		[1620,Vector3(12,39,-13),Vector3(133,11,24),-19.0,-13.0,3.75],
		[1580,Vector3(21,27,22),Vector3(113,8,-6),-12.4,-8.0,2.45],
		[2140,Vector3(-14,13,-8),Vector3(122,16,-21),-11.8,5.5,2.9],
		[1440,Vector3(-3,10,-4),Vector3(89,13,-8),-9.3,5.8,1.42],
		[1090,Vector3(3,8,9),Vector3(58,14,-10),-10.1,-2.4,1.32],
		[790,Vector3(-28,6,14),Vector3(80,3,-5),-3.3,-6.0,1.13],
		[880,Vector3(4,9.4,12),Vector3(39,1.2,3),-7.7,2.5,.82],
		[770,Vector3(-5,13.2,16),Vector3(48,-4.6,-1),-8.55,-.8,.52],
		[1320,Vector3(-62,21,33),Vector3(109,-5,2),-11.5,8.0,2.55],
		[1230,Vector3(-45,5,49),Vector3(125,8,9),-6.8,-11.0,1.52],
		# Crown trails, low currents crossing the approach and the far shore.
		[1740,Vector3(-65,48,14),Vector3(165,13,19),-21.,8.,3.65],
		[1620,Vector3(-85,32,-54),Vector3(216,-21,-15),-14.,-11.,4.1],
		[1450,Vector3(-71,6,71),Vector3(126,8,4),-9.,15.,2.12],
		[1050,Vector3(-33,3,103),Vector3(104,4,13),-4.8,-7.,1.63],
		[1320,Vector3(-105,9,128),Vector3(140,-9,12),-5.8,-10.,2.9],
		[1850,Vector3(-146,2,-104),Vector3(235,4,34),-6.,14.,2.15],
		[1310,Vector3(-79,1,-137),Vector3(141,6,13),-7.2,17.,1.56],
		[870,Vector3(-45,-4,-155),Vector3(91,1,6),-2.4,4.,.92],
		[1270,Vector3(-23,3.1,21),Vector3(68,8,4),-5.2,-2.,.95],
		[1050,Vector3(5,4.5,18),Vector3(52,10,-6),-6.2,1.4,.69],
	]
	for l in lanes:
		var origin: Vector3 = l[1]
		var reach: Vector3 = l[2]
		var width: float = l[5]
		var m := _batch("Wind",_petal,roundi(l[0]*1.54),air,Kind.STREAM)
		# Include all seed offsets, lane curvature, arch and the gust wake.
		var padding=Vector3(5.+width*5.,9.+absf(l[3])+width*5.,9.+absf(l[4])+width*8.1)
		var limit=origin+reach
		m.multimesh.custom_aabb=AABB(origin.min(limit)-padding,reach.abs()+padding*2.)
		m.set_instance_shader_parameter("span",Vector4(reach.x,reach.y,reach.z,l[3]))
		m.set_instance_shader_parameter("curl",Vector2(l[4],_rng.randf()*TAU))
		for j in m.multimesh.instance_count:
			var spread := width*(0.12+pow(_rng.randf(),2.45)*1.55)
			_seed(m,j,origin+Vector3(_normal(),_normal(),_normal()*1.65)*spread)
	var rain := _batch("Crown",_petal,23400,air,Kind.RAIN)
	rain.multimesh.custom_aabb=AABB(Vector3(-63.,-6.,-43.),Vector3(135.,65.,91.))
	for i in rain.multimesh.instance_count:
		var a := _rng.randf()*TAU
		var r := sqrt(_rng.randf())
		var y := 38.0-14.0*r+_normal()*5.3
		_seed(rain,i,Vector3(-3.0+55.0*r*cos(a),maxf(y,12.0),37.0*r*sin(a)))
	var lift := _batch("Meadow",_petal,13200,air,Kind.LIFT)
	for j in lift.multimesh.instance_count:
		var x := _rng.randf_range(-96,88)
		var z := _rng.randf_range(-67,135) if j % 3 else _rng.randfn(7,11)
		_seed(lift,j,Vector3(x,0,z))
	# A slow, broad veil beyond the pathways, anchored in world coordinates.
	var veil := _batch("Haze",_petal,23500,air,Kind.VEIL)
	for j in veil.multimesh.instance_count:
		var x := _rng.randf_range(-204.,204.)
		var z := _rng.randf_range(-198.,194.)
		_seed(veil,j,Vector3(x,_rng.randf(),z))
	if not lakes.is_empty():
		_lake(lakes,shoreline,air)
	_local = _batch("Drift",_fine,1830,_silk,Kind.LOCAL)
	_lens = _batch("Defocus",_quad(),174,_material(LENS),-1)
	for m: MultiMeshInstance3D in [_local,_lens]:
		for i in m.multimesh.instance_count:
			_seed(m,i,Vector3(_rng.randf(),_rng.randf(),_rng.randf()))
	# Additional petals shed by the low southern limb. World-space rain stays
	# with the tree when the camera moves or is reflected in the lake.
	var shower:=_batch("Boughs",_petal,6200,air,Kind.BOUGH)
	for i in shower.multimesh.instance_count:
		_seed(shower,i,Vector3(_rng.randf_range(-23.,13.),_rng.randf_range(13.,25.),_rng.randf_range(-4.,18.)))
	shower.multimesh.custom_aabb=AABB(Vector3(-26.,-3.,-9.),Vector3(54.,33.,35.))
	var flurry:=_batch("Sprig",_fine,360,_silk,Kind.BOUGH)
	for i in flurry.multimesh.instance_count:
		_seed(flurry,i,Vector3(_rng.randf_range(-9.,-3.3),_rng.randf_range(4.,8.7),_rng.randf_range(7.,12.)))
	flurry.multimesh.custom_aabb=AABB(Vector3(-12.,-3.,4.),Vector3(24.,15.,12.))
	_inset = [_lens.multimesh,_local.multimesh,flurry.multimesh]
	_steps = _batch("Footfall",_fine,8*24,_silk,Kind.STEP).multimesh
	for i in _steps.instance_count:
		_steps.set_instance_transform(i,Transform3D.IDENTITY)
		_steps.set_instance_custom_data(i,Color(-9,0,0,0))
	set_density(level,false)
	animate(0.,0.,0.3,Vector3.UP)

func set_density(index:int,low:bool):
	level = index
	_low = low
	var ratio:float = [.34,.76,1.][level]*(.55 if low else 1.)
	for mm in _batches:
		# Keep the long currents, but cap the three nearest volumes independently.
		var scale := .6 if mm in _inset else .68
		mm.visible_instance_count = roundi(mm.instance_count*ratio*scale)

func step(pos:Vector3,motion:Vector3,t:float):
	var distance := motion.length()
	if distance <= .001:return
	_stride += distance
	if _stride < .87:return
	_stride = fmod(_stride,.87)
	var forward := motion/distance
	var side := forward.cross(Vector3.UP)
	var toe := pos+forward*.84+side*(.16 if _foot%2 else -.16)
	for j in 24:
		var p := toe+side*_rng.randfn(0.,.13)+forward*_rng.randf_range(-.22,.12)
		var i := _foot*24+j
		_steps.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		_steps.set_instance_custom_data(i,Color(t,_rng.randf(),_rng.randf(),atan2(forward.z,forward.x)+_rng.randfn(0.,.48)))
	_foot = (_foot+1)%8

func _normal() -> float:
	return clampf(_rng.randfn(),-2.9,2.9)

func _material(shader:Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_materials.append(mat)
	return mat

func _batch(label_name:String,mesh:Mesh,count:int,mat:ShaderMaterial,kind:int) -> MultiMeshInstance3D:
	var inst := MultiMeshInstance3D.new()
	inst.name = label_name
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The lake reflects world-space air, never the observer's near-field or
	# the floating petals, tiny haze specks or footsteps (layer 2).
	if kind < 0 or kind in [Kind.LOCAL,Kind.WATER,Kind.VEIL,Kind.STEP]:
		inst.layers = 2
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	mm.custom_aabb = AABB(Vector3(-228,-16,-228),Vector3(456,114,456))
	if kind != Kind.STEP:_batches.append(mm)
	inst.multimesh = mm
	inst.material_override = mat
	add_child(inst)
	if kind >= 0:
		inst.set_instance_shader_parameter("kind",kind)
	return inst

func _seed(inst:MultiMeshInstance3D,id:int,origin:Vector3):
	var mm := inst.multimesh
	mm.set_instance_transform(id,Transform3D(Basis.IDENTITY,origin))
	mm.set_instance_custom_data(id,Color(_rng.randf(),_rng.randf(),_rng.randf(),_rng.randf()))

func _lake(cells:Array[Vector3],shoreline:Array[Vector3],air:ShaderMaterial):
	# Uneven accumulations in eddies. The first petal in each group creates a wake.
	var n := mini(1260,cells.size())
	var floats := _batch("Eddies",_petal,n*16,air,Kind.WATER)
	var rings := _batch("Ripples",_quad(),n,_material(RING),-1)
	for i in n:
		var coastal := i%4!=0 and not shoreline.is_empty()
		var source := shoreline if coastal else cells
		var p := source[_rng.randi_range(0,source.size()-1)]
		if not coastal:p += Vector3(_normal(),0,_normal())*0.68
		for j in 16:
			var d := Vector3(_normal(),0,_normal())*(0.071*j)
			_seed(floats,i*16+j,p+d)
		var lead := floats.multimesh.get_instance_custom_data(i*16)
		lead.a = -1.
		floats.multimesh.set_instance_custom_data(i*16,lead)
		rings.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		rings.multimesh.set_instance_custom_data(i,floats.multimesh.get_instance_custom_data(i*16))
	# Two banks of floating petals in the northern cove. The centre remains
	# open so you can see the reflection of the flowering tree.
	var cove := _batch("Still water",_petal,3320,air,Kind.WATER)
	_cove = cove
	cove.multimesh.custom_aabb = AABB(Vector3(-7,-8,-169),Vector3(35,5,20))
	var small_rings := _batch("Ripples",_quad(),40,rings.material_override,-1)
	_batches.erase(small_rings.multimesh)
	for j in 3280:
		var side := 1.0 if j%2 else -1.0
		var drift := absf(_normal())
		var x := 10.26+side*(4.18+drift*1.05)+_normal()*.56
		var z := -163.62+_normal()*.63+drift*1.12
		_seed(cove,j+40,Vector3(x,LAKE+.016+_rng.randf()*.015,z))
	for j in 40:
		var sign_x := 1.0 if j%2 else -1.0
		var pos := Vector3(10.34+sign_x*_rng.randf_range(1.3,3.76),LAKE+.022,-163.36+_rng.randf_range(.0,1.84))
		var rand_data := Color(_rng.randf(),_rng.randf_range(.62,1.),_rng.randf(),-1.)
		# Keep the live impact clear in the cove, disperse the smaller waves.
		if j%4!=0 or absf(pos.x-13.031)<.6:rand_data.a=.6
		for m: MultiMeshInstance3D in [cove,small_rings]:
			m.multimesh.set_instance_transform(j,Transform3D(Basis.IDENTITY,pos))
			m.multimesh.set_instance_custom_data(j,rand_data)

func film_water():
	# Use the same transforms, seeds, wind, and phase as the actual cove petals.
	var mat=_material(preload("meniscus.gdshader"))
	mat.set_shader_parameter("heights",height_map)
	var contact=_batch("Petal contact",_quad(),_cove.multimesh.instance_count,mat,Kind.WATER)
	contact.visibility_range_end=28.
	contact.multimesh.buffer=_cove.multimesh.buffer
	contact.multimesh.visible_instance_count=_cove.multimesh.visible_instance_count
	contact.multimesh.custom_aabb=_cove.multimesh.custom_aabb
	for m in _materials:
		if m.shader==RING:m.set_shader_parameter("cinema",true)
		if m==_silk or m==_air or m==mat:m.set_shader_parameter("cinema_water",true)

func _quad() -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(2,2)
	return q

# A softly folded blade. Concentric contours share the same cleft and
# taper to the heel. UVs preserve a stable central vein during tumbling.
func _silk_mesh() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(.5,.5))
	st.add_vertex(Vector3.ZERO)
	const EDGES=44
	for j in range(1,4):
		var r:=j/3.
		for i in EDGES:
			var a:=TAU*i/EDGES
			var x:=.313*sin(a)*(.94+.32*cos(a))*(1.+.033*sin(3.*a+.38))
			var cleft:=.119*exp(-pow(sin(a)*8.,2.))*maxf(0.,cos(a))
			var y:=.505*cos(a)-cleft+.012*sin(a*5.)
			var z:=r*r*(x*x*.91+.127*y*y+.024*sin(a*3.))+.018*r*absf(x)
			st.set_uv(Vector2(x*r+.5,y*r+.5))
			st.add_vertex(Vector3(x*r,y*r,z))
			var k:=1+(j-1)*EDGES+i
			var next:=1+(j-1)*EDGES+(i+1)%EDGES
			for idx in [k, next, 0 if j==1 else k-EDGES]:st.add_index(idx)
			if j>1:
				for idx in [next,next-EDGES,k-EDGES]:st.add_index(idx)
	return st.commit()

func _petal_mesh() -> ArrayMesh:
	# Cupped, notched outer lip, tapered base, convex central fold.
	var rim := [Vector2(0,-0.52),Vector2(.18,-.32),Vector2(.29,-.08),
		Vector2(.31,.19),Vector2(.23,.39),Vector2(.08,.49),Vector2(0,.38),
		Vector2(-.11,.49),Vector2(-.26,.37),Vector2(-.31,.13),
		Vector2(-.27,-.13),Vector2(-.16,-.36)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rim.size():
		for p: Vector2 in [Vector2.ZERO,rim[i],rim[(i+1)%rim.size()]]:
			st.set_uv(p+Vector2(.5,.5))
			st.add_vertex(Vector3(p.x,p.y,.41*absf(p.x)+.31*p.y*p.y+.09*p.x))
	st.index()
	return st.commit()

func starlight(cast:Vector3):
	for mat in [_air,_silk,_lens.material_override]:mat.set_shader_parameter("star_cast",cast)

func animate(t:float,night:float,gust:float,sun:Vector3):
	# Integrate the wind so changing gust strength never jumps the simulation.
	if _last >= 0.0:
		# Integrate all changing rates. Switching the drift never resets a petal.
		var dt:=maxf(t-_last,0.)
		var target:float=(1.-smoothstep(.39,.94,gust)) if floating else 0.
		_suspension=lerpf(_suspension,target,1.-exp(-dt*1.8))
		_wind += dt*(.29+.825*gust)*(1.-.54*_suspension)
		_fall += dt*(.66-.46*_suspension)
	_last = t
	var params := Vector4(t,_wind,night,gust)
	for mat in _materials:
		mat.set_shader_parameter("weather",params)
		mat.set_shader_parameter("sun",sun)
	for petals in [_air,_silk]:
		petals.set_shader_parameter("fall_clock",_fall)
	_lens.material_override.set_shader_parameter("fall_clock",_fall)
	# Use the full rim geometry only when close enough to read the floating petals.
	if _cove:
		var close:=not _low and _viewer.global_position.distance_squared_to(Vector3(10,-7.5,-163))<24.*24.
		var model:=_fine if close else _petal
		if _cove.multimesh.mesh!=model:
			_cove.multimesh.mesh=model
			_cove.material_override=_silk if close else _air
	# Camera detail layers are toroidal particle volumes in world space.
	for m: MultiMeshInstance3D in [_lens,_local]:
		m.multimesh.custom_aabb = AABB(_viewer.global_position-Vector3.ONE*18.0,Vector3.ONE*36.0)
