extends RefCounted

# Shallow, cupped, notched lobes with a basal blush. Custom UV.x is tissue
# radius, UV.y is distance from the petal's centre vein.
static func model()->ArrayMesh:
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for petal in 5:
		var angle=TAU*petal/5.
		var along=Vector3(cos(angle),sin(angle),.0)
		var side=Vector3(-along.y,along.x,0.)
		var p=[Vector3(.0,.0,-.085),Vector3(.44,-.27,.0),Vector3(.85,-.32,.18),Vector3(1.,-.145,.279),Vector3(.876,0,.197),Vector3(.982,.17,.256),Vector3(.806,.345,.149),Vector3(.389,.24,.0)]
		for j in 8:
			for v in [Vector3(.53,.0,-.039),p[(j+1)%8],p[j]]:
				s.set_uv(Vector2(v.x,v.y))
				s.set_normal((Vector3.BACK-along*v.x*.41-side*v.y*.87).normalized())
				s.add_vertex(along*v.x+side*v.y+Vector3.BACK*(v.z+.062*v.x*sin(1.8*petal)))
	s.index()
	return s.commit()

static func populate(tree,mat):
	var source=tree.find_child("Crown",true,false)
	var a=source.mesh.surface_get_arrays(0)
	var pts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var light:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=model()
	var rng=RandomNumberGenerator.new()
	rng.seed=14721
	var stride=3*maxi(1,roundi(ids.size()/3./32500.))
	mm.instance_count=ceili(float(ids.size())/stride)
	var count=0
	for k in range(0,ids.size(),stride):
		var i=ids[k]
		var b=pts[ids[k+1]]
		var c=pts[ids[k+2]]
		var base=pts[i]
		var site=base.lerp(b.lerp(c,.5),.65)
		var length_scale=clampf(base.distance_to(b),.56,2.9)
		if light[i].x<.28:continue
		var normal=(b-base).cross(c-base).normalized()
		var face=(normal+.53*Vector3.UP+Vector3(rng.randf()-.5,rng.randf()-.5,rng.randf()-.5)).normalized()
		if absf(face.y)>.999:continue
		var u=face.cross(Vector3.UP).normalized()
		var orient=Basis(u,face.cross(u),face).rotated(face,rng.randf()*TAU)
		var size=clampf(.092+.088*length_scale,.115,.302)*rng.randf_range(.8,1.29)
		mm.set_instance_transform(count,Transform3D(orient.scaled(Vector3.ONE*size),site+face*.082))
		mm.set_instance_custom_data(count,Color(light[i].x,light[i].y,rng.randf(),rng.randf()))
		count+=1
	mm.visible_instance_count=count
	var layer=MultiMeshInstance3D.new()
	layer.name="Spring flower relief"
	layer.layers=2 # Sub-pixel in the reflection
	layer.multimesh=mm
	layer.material_override=mat
	layer.extra_cull_margin=1.2
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	source.add_child(layer)
	print("Sakura relief ",count)
