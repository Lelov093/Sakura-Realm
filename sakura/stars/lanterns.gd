## Keep the four route markers without the old halls or a second staircase.
extends "res://sakura/realm/shrine.gd"

func setup(land):
	pose=Transform3D.IDENTITY
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [10.4,19.8]:
		for side in [-1.,1.]:
			var x=land.path_x(z)+side*1.935
			# Clear the new round window from the original hill lens.
			if z<11. and side<0.:x-=1.59
			stone_lantern(Vector3(x,land.ground(x,z),z))
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://sakura/realm/joinery.gdshader")
	mat.set_shader_parameter("grain",land.grain)
	st.set_material(mat)
	st.index()
	var frame=MeshInstance3D.new()
	frame.mesh=st.commit()
	add_child(frame)
	st=null
	glass.albedo_color=Color("ffd597")
	glass.emission_enabled=true
	glass.emission=Color("ff9731")
	var windows=MultiMesh.new()
	windows.transform_format=MultiMesh.TRANSFORM_3D
	windows.mesh=BoxMesh.new()
	windows.instance_count=panes.size()
	for i in panes.size():windows.set_instance_transform(i,panes[i])
	var lit=MultiMeshInstance3D.new()
	lit.multimesh=windows
	lit.material_override=glass
	add_child(lit)
