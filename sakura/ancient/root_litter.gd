extends MeshInstance3D
## Sample the finished wood mesh. Tiny fronds and fallen petals collect on
## the upward-facing shoulders of the roots, without a second collision mesh.

var rng:=RandomNumberGenerator.new()
var brush:=SurfaceTool.new()

func facet(a:Vector3,b:Vector3,c:Vector3,n:Vector3,tone:Color):
	brush.set_normal(n)
	brush.set_color(tone)
	for p in [a,b,c]:brush.add_vertex(p)

func frond(p:Vector3,n:Vector3,axis:Vector3,scale:float):
	var side:=axis.cross(n)
	var last:=p-n*.013
	for i in range(1,11):
		var t:=i*.1
		var stem:=p+scale*(n*(1.56*t-.98*t*t)+axis*(.16*t+.67*t*t))
		var green:=Color(.03,.063,.009).lerp(Color(.31,.4,.052),t*.82)
		var w:=side*.002
		facet(last-w,stem-w,stem+w,n,green)
		facet(stem+w,last+w,last-w,n,green)
		for hand in [-1.,1.]:
			var tip:Vector3=stem+scale*(side*hand*.213*sin(PI*pow(t,.68))+axis*.137+n*.051)
			var middle:=stem.lerp(tip,.46)+n*scale*.038
			var wing:=(axis+n*.41)*scale*.053*(1.2-.77*t)
			facet(stem,middle+wing,tip,n,green)
			facet(stem,tip,middle-wing,n,green*.83)
		last=stem

func fallen(p:Vector3,n:Vector3,axis:Vector3):
	var side:=axis.cross(n)
	var size:=rng.randf_range(.023,.054)
	var center:=p+n*.009
	var tone:=Color(.89,.18,.36).lerp(Color(1.,.68,.67),rng.randf())
	for sign_x in [-1.,1.]:
		var last:=center-axis*size
		for i in range(1,9):
			var a:=PI*(1.-i/8.)
			var edge:Vector3=center+size*(axis*(cos(a)-(.23 if i==8 else 0.))+side*(.6+.18*cos(a))*sign_x*sin(a)+n*(.08+.09*sin(a)))
			facet(center,last,edge,n,tone*(.68+i*.04))
			last=edge

func populate(trunk:MeshInstance3D):
	rng.seed=33982
	var data:=trunk.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	var growth:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in vertices.size():
		var p:=vertices[i]
		var n:=normals[i]
		if p.y<.08 or p.y>5.9 or n.y<.52 or rng.randf()>.17:continue
		var axis:=n.cross(Vector3.RIGHT).normalized().rotated(n,rng.randf()*TAU)
		if growth[i].y>.79 and rng.randf()<.27:
			for j in 4:frond(p,n,axis.rotated(n,1.63*j),rng.randf_range(.089,.234))
		elif growth[i].x<.51 or rng.randf()<.32:
			fallen(p,n,axis)
	brush.index()
	mesh=brush.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.82
	material_override=mat
	visibility_range_end=44.
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
