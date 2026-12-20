extends Node3D

const STEP := 0.56
const NX := 395
const NZ := 405
const OX := 197
const OZ := 142
const SEA := -7.5
var heights := PackedFloat32Array()
var upland := ShaderMaterial.new()
var ranges := ShaderMaterial.new()
var ground_layer: MeshInstance3D
var film_detail:=false
var cedar_material:=ShaderMaterial.new()
var grain: Texture2D
var coast := FastNoiseLite.new()

static func path_x(z:float) -> float:
	return 10.7 + 5.9*sin((z-6.)*.102) - 7.*smoothstep(48.,96.,z) + 2.*sin((z-6.)*.043)
static func path_distance(x:float,z:float) -> float:
	var span=absf(x-path_x(z))
	return span + maxf(0.,5.7-z) + maxf(0.,z-119.)

func terrain(x:float,z:float) -> float:
	var d=Vector2(x,z).length()
	var r=Vector2(x/102.,z/(138. if z>0. else 74.)).length()
	var w=coast.get_noise_2d(x,z)
	r+=smoothstep(.46,1.05,r)*(.062*w+.023*sin(x*.137+z*.064)+.032*cos(z*.243-.11*x))
	var hummocks=1.21*w+.29*cos(z*.16-x*.08)+.51*sin(x*.117+z*.073)
	var h= -2.58*smoothstep(.03,.57,r)-4.6*smoothstep(.29,1.03,r)-5.1*smoothstep(.86,1.1,r)
	var bank=3.96*smoothstep(65.,112.,z)*(1.-smoothstep(112.,133.,z))*(1.-smoothstep(.83,1.,r))
	return (h+bank+hummocks*(.46+.54*smoothstep(1.2,4.,path_distance(x,z))))*smoothstep(14.,34.,d)

func ground(x:float,z:float) -> float:
	var u=x/STEP+OX
	var v=z/STEP+OZ
	if u<0. or v<0. or u>=NX-1. or v>=NZ-1.:return -13.
	var i=int(u)+NX*int(v)
	var f=u-int(u)
	return lerpf(lerpf(heights[i],heights[i+1],f),lerpf(heights[i+NX],heights[i+NX+1],f),v-int(v))

func mesh_node(label_text:String,pts:PackedVector3Array,norm:PackedVector3Array,ix:PackedInt32Array,attr:PackedVector2Array,material:Material) -> MeshInstance3D:
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=pts
	data[Mesh.ARRAY_NORMAL]=norm
	data[Mesh.ARRAY_TEX_UV]=attr
	data[Mesh.ARRAY_INDEX]=ix
	var msh=ArrayMesh.new()
	msh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var out=MeshInstance3D.new()
	out.mesh=msh
	out.material_override=material
	out.name=label_text
	out.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(out)
	return out

func setup(texture:Texture2D):
	grain=texture
	coast.seed=58
	coast.frequency=.035
	coast.fractal_octaves=4
	var pts=PackedVector3Array()
	var norm=PackedVector3Array()
	var uv=PackedVector2Array()
	var ix=PackedInt32Array()
	for j in NZ:
		var z=(j-OZ)*STEP
		for i in NX:
			var x=(i-OX)*STEP
			var y=terrain(x,z)
			pts.append(Vector3(x,y,z))
			heights.append(y)
			uv.append(Vector2(path_distance(x,z),y-SEA))
			var k=j*NX+i
			if i and j and y>SEA-1.6:
				for n in [k-NX-1,k-NX,k,k-NX-1,k,k-1]:ix.append(n)
	for k in NX*NZ:
		norm.append(Vector3(heights[maxi(0,k-1)]-heights[mini(NX*NZ-1,k+1)],STEP*2.,heights[maxi(0,k-NX)]-heights[mini(NX*NZ-1,k+NX)]).normalized())
	upland.shader=preload("meadow.gdshader")
	upland.set_shader_parameter("grain",grain)
	ground_layer=mesh_node("Flower hill",pts,norm,ix,uv,upland)
	make_mountains()
	treeline()
	banks()

# Four independent folded ridgelines, in world units so their parallax also works in flight.
func make_mountains():
	var n=FastNoiseLite.new()
	n.frequency=.0041
	n.seed=4317
	n.fractal_octaves=6
	n.fractal_gain=.53
	var pts=PackedVector3Array()
	var norm=PackedVector3Array()
	var uv=PackedVector2Array()
	var ix=PackedInt32Array()
	const SEG=1024
	const ROW=28
	for layer in 4:
		var first=pts.size()
		var scale=[.067,.095,.143,.177][layer]
		for i in SEG+1:
			var a=TAU*float(i)/SEG
			var dir=Vector2(cos(a),sin(a))
			var radius=[360.,505.,743.,995.][layer]
			var width=[140.,186.,205.,266.][layer]
			# Keep the near mountain foot behind the wooded shore, even below the waterline.
			if film_detail and layer==0:width=66.
			var peak=cos(5.*a+layer*4.92)*.32+.23*sin(11.*a+layer)*cos(2.*a-.3)+.13*sin(a*23.)
			var top=radius*(scale+.127*peak+.026*sin(2.*a+1.1))
			var craggy=0.
			for j in ROW:
				var u=float(j)/(ROW-1.)
				var p=dir*(radius+(u-1.)*width+peak*38.)
				var ridges=n.get_noise_2d(p.x,p.y)
				var rough=n.get_noise_2d(p.x*2.3+312.,p.y*2.3)
				var ribs=n.get_noise_2d(dir.x*radius*4.+u*21.,dir.y*radius*4.)
				craggy= (ridges*.5+.33*(1.-absf(rough))-.17+ribs*.086)*(.061+layer*.008)*radius
				var y=lerpf(-16.,top+craggy,pow(u,1.16))
				if layer==0:y+=u*(.49*sin(691.*a)+.56*sin(203.*a))
				var k=pts.size()
				pts.append(Vector3(p.x,y,p.y))
				uv.append(Vector2(float(layer),rough))
				if i and j:
					for v in [k-ROW-1,k-ROW,k,k-ROW-1,k,k-1]:ix.append(v)
		for i in SEG+1:
			for j in ROW:
				var k=first+i*ROW+j
				var tangent=pts[k+(ROW if i<SEG else 0)]-pts[k-(ROW if i else 0)]
				var radial=pts[k+(1 if j<ROW-1 else 0)]-pts[k-(1 if j else 0)]
				norm.append(tangent.cross(radial).normalized())
	ranges.shader=preload("peaks.gdshader")
	ranges.set_shader_parameter("grain",grain)
	mesh_node("Kasumi ranges",pts,norm,ix,uv,ranges)
	cedars()

func _cedar_profiles() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Two folded foliage planes per tree. Lean their top edges slightly apart.
	for j in 2:
		var axis := Basis(Vector3.UP, PI * 0.5 * j)
		for side in [-1.,1.]:
			for index in [0,1,2,0,2,3]:
				var x := 0.0 if index < 2 else float(side) * 0.5
				var y := 1.0 if (index == 1 or index == 2) else 0.0
				var offset := (0.25 * absf(x)) + y*.055
				var pt := axis * Vector3(x,y,offset)
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(0.5 + x,1.0 - y))
				st.add_vertex(pt)
	st.index()
	return st.commit()

func cedars():
	var rng=RandomNumberGenerator.new()
	rng.seed=451
	var trees=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=_cedar_profiles()
	var mat=cedar_material
	mat.shader=preload("cedar.gdshader")
	mat.set_shader_parameter("atlas",preload("res://sakura/trees/hillside.png"))
	trees.material_override=mat
	mm.instance_count=7600
	for i in mm.instance_count:
		var a=rng.randf()*TAU
		var r=251.+rng.randf_range(-9.,58.)+11.*sin(7.*a)
		if film_detail:r=256.+(r-275.)*.49+.64*sin(131.*a)
		var x=r*cos(a)
		var z=r*sin(a)
		var h=rng.randf_range(5.,10.)*(.9+.28*sin(a*6.)+.19*cos(a*17.))
		if film_detail:h*=.95+.17*coast.get_noise_2d(x,z)
		var p=Vector3(x,tree_floor(x,z)-h*.36-.57,z)
		var w=h*rng.randf_range(.35,.61)
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*PI).scaled_local(Vector3(w,h,w)),p))
		mm.set_instance_custom_data(i,Color(float(i%2),rng.randf(),rng.randf(),1.))
	trees.multimesh=mm
	trees.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trees)
	return trees

func atmosphere(day:float,warm:float,night:float,sun:Vector3):
	ranges.set_shader_parameter("day",day)
	ranges.set_shader_parameter("warm",warm)
	ranges.set_shader_parameter("sun",sun)
	upland.set_shader_parameter("night",night)
	upland.set_shader_parameter("warm",warm)

func _place_rocks(m:Mesh,poses:Array,colors:Array=[],shadows=true):
	if poses.is_empty(): return
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=not colors.is_empty()
	mm.mesh=m
	mm.instance_count=poses.size()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i])
		if mm.use_colors: mm.set_instance_color(i,colors[i])
	var o=MultiMeshInstance3D.new()
	o.multimesh=mm
	add_child(o)
	if not shadows: o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

func _rock_mesh(id:int):
	var sph=SphereMesh.new()
	sph.rings=4
	sph.radial_segments=9
	sph.radius=1.
	sph.height=2.
	var arr=sph.get_mesh_arrays()
	var pts=arr[Mesh.ARRAY_VERTEX]
	for i in pts.size():
		var p:Vector3=pts[i]
		pts[i]=p*(1.+.125*sin(p.x*13.+p.y*6.+p.z*4.+id)+.075*cos(p.x*3.+p.z*3.+id))
	arr[Mesh.ARRAY_VERTEX]=pts
	var st=SurfaceTool.new()
	var a=ArrayMesh.new()
	a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	st.create_from(a,0)
	st.generate_normals()
	var m=st.commit()
	var pigment=ShaderMaterial.new()
	pigment.shader=preload("stone.gdshader")
	pigment.set_shader_parameter("grain",grain)
	pigment.set_shader_parameter("shrubs",id==6)
	m.surface_set_material(0,pigment)
	return m

# A continuous far shore supports each cedar trunk. Sparse rock shelves
# near the island rim break the water silhouette in the reflected view.
func banks():
	var rng=RandomNumberGenerator.new()
	rng.seed=2825
	for variant in 3:
		var mats=[]
		var colors=[]
		for j in 310:
			var a=rng.randf_range(0.,TAU)
			var dir=Vector2(cos(a)*102.,sin(a)*(138. if sin(a)>0. else 74.))
			var mi=.63
			var ma=1.14
			for k in 8:
				var u=(mi+ma)*.5
				var probe=dir*u
				if ground(probe.x,probe.y)>SEA:mi=u
				else:ma=u
			var q=dir*(mi+rng.randf_range(-.014,.021))
			var sc=(.06+.91*pow(rng.randf(),3.))*(.88+.4*sin(16.*a)+.4*cos(24.*a))
			var y=ground(q.x,q.y)
			if j<16:
				q=Vector2(11.+(1. if j%2 else -1.)*rng.randf_range(4.9,8.3),rng.randf_range(-165.,-161.))
				y=SEA-.06
				sc=.15+rng.randf()*.36
			var b=Basis(Vector3.UP,a+rng.randf()).scaled_local(Vector3(1.43,.76,.97)*sc)
			mats.append(Transform3D(b,Vector3(q.x,y,q.y)))
			colors.append(Color(.081,.087,.133).lerp(Color(.28,.21,.227),rng.randf()))
		_place_rocks(_rock_mesh(variant),mats,colors,false)

func tree_floor(x:float,z:float) -> float:
	var r=Vector2(x,z).length()
	var noise=coast.get_noise_2d(x,z)
	return SEA-3.2+smoothstep(218.,260.,r)*(4.8+noise*1.76)+smoothstep(244.,318.,r)*(6.+5.8*noise+3.*sin(atan2(z,x)*15.))

func treeline():
	var pts=PackedVector3Array()
	var norm=PackedVector3Array()
	var ix=PackedInt32Array()
	var uv=PackedVector2Array()
	for i in 769:
		var dir=Vector2(cos(TAU*i/768.),sin(TAU*i/768.))
		for row in 17:
			var p=dir*(206.+8.9*row)
			var y=tree_floor(p.x,p.y)
			var k=pts.size()
			pts.append(Vector3(p.x,y,p.y))
			norm.append(Vector3.UP)
			uv.append(Vector2.ZERO)
			if i and row:
				for v in [k-18,k-17,k,k-18,k,k-1]:ix.append(v)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("284061")
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=1.
	mat.emission_enabled=true
	mat.emission=Color("182744")
	mesh_node("Cedar foreshore",pts,norm,ix,uv,mat)
