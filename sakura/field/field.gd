extends Node3D
## A bed of baby blue eyes. Each clump shares its flowering stems and
## orientation across detail levels, so the colours stay put when flying.

const STEP := .79
const TILE := 18
const SEED := 99871
const LEAF := 0.
const FLOWER := 1.
const FALLEN := 2.
const UP := Vector3.UP
var rng := RandomNumberGenerator.new()
var mat := ShaderMaterial.new()
var film_mesh: ArrayMesh
var near_mesh: ArrayMesh
var middle_mesh: ArrayMesh
var distant_mesh: ArrayMesh
var litter_mesh: ArrayMesh

# A five-lobed corolla with a translucent white throat, radial grooves,
# pollen and five darker spots. Packed as linear masks, shared by all colours.
func _petal_disk() -> ImageTexture:
	var size := 160
	var image := Image.create(size,size,false,Image.FORMAT_RGBA8)
	for j in size:
		for i in size:
			var p := (Vector2(i+.5,j+.5)/float(size)-Vector2(.5,.5))*2.
			var a := atan2(p.y,p.x)
			var r := p.length()
			var flute := cos(5.*a)
			var rim := .974-.19*pow((1.-flute)*.5,3.)+.013*sin(23.*a)
			var alpha := 1.-smoothstep(rim-.015,rim+.015,r)
			var throat := 1.-smoothstep(.12,.49,r+.056*cos(5.*a))
			var relief := .51+.15*r+.14*flute+.064*sin(10.*a+.67)
			relief -= .12*pow(absf(cos(22.5*a+.35*r)),15.)*(1.-r)
			relief -= .34*exp(-pow((r-.39)*15.,2.))*pow(maxf(.0,flute),9.)
			relief += .16*smoothstep(rim-.10,rim,r)
			var angle := fposmod(a+PI/5.,TAU/5.)-PI/5.
			var anther := Vector2(cos(angle),sin(angle))*r
			var pollen := 1.-smoothstep(.028,.056,anther.distance_to(Vector2(.16,.0)))
			pollen = maxf(pollen,1.-smoothstep(.048,.095,r))
			pollen = maxf(pollen,.73*(1.-smoothstep(.006,.019,absf(anther.y)))*(1.-smoothstep(.1,.16,r)))
			relief -= .22*exp(-pow((r-.14)*18.,2.))
			image.set_pixel(i,j,Color(throat,relief,pollen,alpha))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func _vert(s:SurfaceTool, p:Vector3, n:Vector3, tint:Color, uv:Vector2, kind:float, bend:float):
	s.set_normal(n)
	s.set_color(tint)
	s.set_uv(uv)
	s.set_uv2(Vector2(kind,bend))
	s.add_vertex(p)

func _blade(s:SurfaceTool, p:Vector3, q:Vector3, w:Vector3, base:Color, tip:Color, bend:float, base_bend:=.0):
	var n := (UP+(q-p).normalized()*.6).normalized()
	_vert(s,p-w,n,base,Vector2.ZERO,LEAF,base_bend)
	_vert(s,p+w,n,base,Vector2.ZERO,LEAF,base_bend)
	_vert(s,q,n,tip,Vector2.ZERO,LEAF,bend)

func _circle(a:float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

# The closest flower bed gets curved corollas and real stamens for the 4K lens.
func _corolla(s:SurfaceTool,tip:Vector3,normal:Vector3,right:Vector3,axis:Vector3,r:float,tint:Color,bend:float):
	const SIDES=30
	var rings=[]
	for j in 4:
		var t:float=[.0,.28,.6,1.034][j]
		var ring=[]
		for k in SIDES:
			var a:=TAU*k/SIDES
			var d:=right*cos(a)+axis*sin(a)
			var fold:=cos(a*5.)
			var crown:=.28+.086*fold+.029*sin(3.*a)
			var pos:=tip+r*(t*d+normal*(.33*t+crown*t*t*.39))
			var n:=(normal-(.23+.4*t)*d+.15*t*sin(5.*a)*normal.cross(d)).normalized()
			ring.append([pos,n,Vector2(.5,.5)+Vector2(cos(a),sin(a))*(.5*t)])
		rings.append(ring)
	for j in 3:
		for k in SIDES:
			var after:=(k+1)%SIDES
			var corners=[rings[j][k],rings[j+1][k],rings[j+1][after],rings[j][after]]
			for id in ([0,1,2] if j==0 else [0,1,2,0,2,3]):
				var v=corners[id]
				_vert(s,v[0],v[1],tint,v[2],FLOWER,bend)
	for k in 5:
		var a:=TAU*k*.2
		var d:=right*cos(a)+axis*sin(a)
		var side:=normal.cross(d)
		var centre:=tip+r*(d*.155+normal*(.16+.04*cos(2.*a)))
		var root:=tip+r*d*.046
		var pollen:=Color(.97,.435,.031)
		var filament:=Color(.97,.864,.745)
		for point in [root-side*r*.009,root+side*r*.009,centre]:
			_vert(s,point,normal,filament,Vector2.ZERO,3.,bend)
		var equator:=[d,side,-d,-side]
		for pole in [-1.,1.]:
			for m in 4:
				for dir:Vector3 in [equator[m],equator[(m+1)%4],normal*pole]:
					_vert(s,centre+dir*r*.034,dir,pollen,Vector2.ZERO,3.,bend)

func _clump(close:bool, far_away:=false,portrait:=false) -> ArrayMesh:
	rng.seed = SEED
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := Color(.016,.048,.045)
	var sage := Color(.106,.294,.072)
	# A low skirt of narrow leaves behind the flower heads.
	for i in 44:
		var n := _circle(rng.randf()*TAU)
		var base := _circle(rng.randf()*TAU)*(.39*sqrt(rng.randf()))-UP*.048
		var w := n.cross(UP)*rng.randf_range(.009,.024)
		var tip := Color(.166,.49,.123).lerp(Color(.052,.238,.079),rng.randf())
		var h := rng.randf_range(.17,.48)
		var knee := base+n*(h*.21)+UP*h*.68
		var end := knee+n*h*.36+UP*h*.26
		if close:
			_blade(s,base,knee+w,w,dark,sage,h)
			_blade(s,knee,base-w,w,sage,dark,.0,h)
			_blade(s,knee,end,w,sage,tip,h*1.4,h)
		elif i<10 and not far_away:
			_blade(s,base,end,w*1.7,dark,tip,h*1.4)
	for i in 17:
		var n := _circle(i*2.39996+.22*rng.randf())
		var base := n*(.28*sqrt(fmod(i*.61803,1.)))-UP*.04
		var h := rng.randf_range(.30,.59)
		var tip := base+UP*h+n*rng.randf_range(.08,.20)
		var right := n.cross(UP)
		var radius := rng.randf_range(.072,.116)
		var tint := Color(rng.randf(),rng.randf(),rng.randf())
		var normal := (n*rng.randf_range(.38,1.46)+UP).normalized()
		var axis := normal.cross(right)
		var bend := h*1.65
		if far_away and i<4:
			_blade(s,base,tip,right*.18,dark,sage,bend)
		elif (close or i<10) and not far_away:
			_blade(s,base,tip,right*.009,dark,sage,bend)
		if close:
			_blade(s,base,tip,n*.007,dark,sage,bend)
			_blade(s,base,base+UP*(.53*h)-right*.134,n*.033,dark,sage,h)
			_blade(s,base,base+UP*(.69*h)+n*.197,right*.033,dark,sage,h)
			if portrait:
				_corolla(s,tip,normal,right,axis,radius,tint,bend)
				continue
			# Shallow faceted bowl. Local UVs span a unit disk.
			for j in 10:
				_vert(s,tip,normal,tint,Vector2(.5,.5),FLOWER,bend)
				for k in [j,j+1]:
					var a : float = TAU*(k+.5)/10.
					var d := right*cos(a)+axis*sin(a)
					var edge := tip+(d*1.062+normal*(.34+.06*sin(a*3.)))*radius
					_vert(s,edge,(normal-.5*d).normalized(),tint,Vector2(.5,.5)+Vector2(cos(a),sin(a))*.531,FLOWER,bend)
		elif i<(6 if far_away else 10):
			var span := 3.28 if far_away else 2.48
			for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var p : Vector3 = tip+normal*.22*radius+((uv.x-.5)*right+(uv.y-.5)*axis)*radius*span
				_vert(s,p,normal,tint,uv,FLOWER,bend)
	s.set_material(mat)
	s.index()
	return s.commit()

func _scattered_petals() -> ArrayMesh:
	rng.seed = 1554
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 29:
		var center := _circle(rng.randf()*TAU)*(.48*sqrt(rng.randf()))+UP*rng.randf_range(.011,.022)
		var dir := _circle(rng.randf()*TAU)*rng.randf_range(.025,.059)
		var cross := dir.cross(UP)
		var tint := Color(.75,.064,.26).lerp(Color(.94,.49,.62),rng.randf())
		for uv in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]:
			var p:Vector3=center+dir*uv.y+cross*.72*uv.x+UP*(.006+.005*uv.y)
			_vert(s,p,UP,tint.lerp(Color(.81,.13,.39),.19*(1.-uv.y)),uv,FALLEN,.0)
	s.set_material(mat)
	s.index()
	return s.commit()

# Along the path a low row of shorter flowers closes the gaps under the
# taller stems. Use independent seeds so the existing meadow does not move.
func _verge(land):
	var plants:Array[Transform3D]=[]
	var tints:=PackedColorArray()
	var drifts:Array[Transform3D]=[]
	var blush:=PackedColorArray()
	rng.seed=90671
	for side in [-1.,1.]:
		for i in 142:
			var z:float=20.+i*.287+rng.randf_range(-.12,.12)
			var shore:float=1.32+.12*sin(z*1.72+side)+.07*sin(z*3.51)
			for band in 5:
				var w:float=shore+band*.49+rng.randf_range(-.14,.16)
				var x:float=land.path_x(z)+side*w
				var p=Vector3(x,land.ground(x,z),z)
				var scale:float=rng.randf_range(.39,.68)+.13*mini(2,band)
				var h:float=scale*(.52+.14*mini(2,band)+.16*cos(z*1.85-side))
				plants.append(Transform3D(Basis(UP,rng.randf()*TAU).scaled_local(Vector3(scale,h,scale)),p))
				tints.append(Color(.24+.23*sin(x*.32+z*.43),rng.randf_range(.58,1.),rng.randf_range(.88,1.23),1.))
			# Small flowers and fallen petals break up the bases of the taller plants.
			var toe:float=land.path_x(z)+side*(shore-.16+rng.randf_range(-.11,.13))
			var low=Vector3(toe,land.ground(toe,z)+.002,z)
			plants.append(Transform3D(Basis(UP,rng.randf()*TAU).scaled_local(Vector3(.32,.105,.32)),low))
			tints.append(Color(.33,rng.randf_range(.78,1.),1.1,1.))
			if rng.randf()<.72:
				var x:float=land.path_x(z)+side*(shore-rng.randf_range(.06,.42))
				var dx:float=land.ground(x+.16,z)-land.ground(x-.16,z)
				var dz:float=land.ground(x,z+.16)-land.ground(x,z-.16)
				var rot=Basis(Quaternion(UP,Vector3(-dx,.32,-dz).normalized()))*Basis(UP,rng.randf()*TAU)
				drifts.append(Transform3D(rot.scaled_local(Vector3.ONE*rng.randf_range(.57,.97)),Vector3(x,land.ground(x,z)+.003,z)))
				blush.append(Color(0.,0.,rng.randf_range(.68,1.),1.))
	_batch(near_mesh,plants,tints,0.,39.,true)
	_batch(litter_mesh,drifts,blush,0.,39.,true)

func _batch(mesh:ArrayMesh, poses:Array[Transform3D], paint:PackedColorArray, start:float, end:float, cast:=false):
	if poses.is_empty():return
	var mm := MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=poses.size()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i])
		mm.set_instance_custom_data(i,paint[i])
	var group := MultiMeshInstance3D.new()
	group.multimesh=mm
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.visibility_range_begin=start
	group.visibility_range_end=end
	group.extra_cull_margin=.36
	add_child(group)

func setup(land, _camera,film_detail:=false):
	mat.shader=preload("res://sakura/field/bloom.gdshader")
	mat.set_shader_parameter("flower",_petal_disk())
	if film_detail:film_mesh=_clump(true,false,true)
	near_mesh=_clump(true)
	middle_mesh=_clump(false)
	distant_mesh=_clump(false,true)
	litter_mesh=_scattered_petals()
	rng.seed = 206
	for iz in range(-6,10):
		for ix in range(-8,8):
			_tile(land,ix,iz)
	_verge(land)

func _tile(land, ix:int, iz:int):
	var stems:Array[Transform3D]=[]
	var tints:=PackedColorArray()
	var litter:Array[Transform3D]=[]
	var rose:=PackedColorArray()
	for j in TILE:
		for i in TILE:
			var x := (ix*TILE+i+rng.randf_range(.03,.97))*STEP
			var z := (iz*TILE+j+rng.randf_range(.03,.97))*STEP
			if absf(x)>103. or z< -76. or z>139.:continue
			if x>7.9 and x<15.1 and z>.95 and z<8.08:continue
			if Vector2(x+50.,z+39.).length()<3.37 or Vector2(x+34.,z+46.).length()<4.55:continue
			var y:float=land.ground(x,z)
			if y< -7.13:continue
			var path:float=absf(land.path_distance(x,z))
			var p := Vector3(x,y,z)
			var dist := Vector2(x,z).length()
			var spin:=rng.randf()*TAU
			if dist<4.5:continue
			if path>1.54+rng.randf_range(-.18,.17):
				var drift := sin(.29*x+.22*z)+sin(.51*z-.18*x)+sin(.42*x+.096*z)
				var band := sin(x*.139+z*.105)+sin(z*.17+.62*cos(x*.19))
				var size := rng.randf_range(.80,1.23)
				var height := size*(1.+.095*drift)*lerpf(.5,1.,smoothstep(1.42,2.67,path))
				var violet := smoothstep(.72,1.91,band*.89+.38*drift+rng.randf()*.41)
				var tint := Color(violet, rng.randf()*.63, rng.randf_range(.74,1.26)+.078*drift,0.)
				tint.a=(1.-smoothstep(15.,24.,path))*smoothstep(15.,22.,z)*(1.-smoothstep(60.,65.,z))
				stems.append(Transform3D(Basis(UP,spin).scaled_local(Vector3(size,height,size)),p))
				tints.append(tint)
			# Fit the petal carpet to the local slope so it can drift down the hill.
			if path<1.76 or (dist<43. and rng.randf()<.18):
				var dx:float=land.ground(x+.34,z)-land.ground(x-.34,z)
				var dz:float=land.ground(x,z+.34)-land.ground(x,z-.34)
				var rot:=Basis(Quaternion(UP,Vector3(-dx,.68,-dz).normalized()))*Basis(UP,spin)
				var scale:=rng.randf_range(.86,1.26)
				litter.append(Transform3D(rot.scaled_local(Vector3.ONE*scale),p))
				rose.append(Color(.0,.0,rng.randf_range(.8,1.13),1.-smoothstep(1.5,3.,path)))
	if film_mesh:_batch(film_mesh,stems,tints,0.,14.)
	_batch(near_mesh,stems,tints,14. if film_mesh else 0.,24.)
	_batch(middle_mesh,stems,tints,24.,78.)
	_batch(distant_mesh,stems,tints,78.,0.)
	_batch(litter_mesh,litter,rose,.0,46.)

func animate(t:float,night:float,gust:float,sun:Vector3):
	mat.set_shader_parameter("clock",t)
	mat.set_shader_parameter("night",night)
	mat.set_shader_parameter("gust",gust)
	mat.set_shader_parameter("sun",sun)
