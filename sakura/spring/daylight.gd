extends Node
const SUN=Vector3(-.75,.79,-.78)
const AFTERNOON=Vector3(.526,.721,-.826)
var shadow=preload("shadow_field.gd").new()
var stage
var dust
var mist
var shafts=ShaderMaterial.new()
var grade=ShaderMaterial.new()
var relief=ShaderMaterial.new()
var direct=0.
var shaded=[]
var exposure=0.
var glow=0.
var screen
var beam
var light_pattern=SubViewport.new()

func bake_pattern():
	# Render once, before any consumer. No CPU readback. The scene still
	# samples the live canopy, surface depth and microshadows every frame.
	light_pattern.size=Vector2i(1536,1536)
	light_pattern.disable_3d=true
	light_pattern.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(light_pattern)
	var tile=ColorRect.new()
	tile.size=Vector2(light_pattern.size)
	tile.material=ShaderMaterial.new()
	tile.material.shader=preload("gaps.gdshader")
	light_pattern.add_child(tile)

func bind_light(mat:ShaderMaterial):
	shadow.bind_material(mat)

func setup(world):
	stage=world
	bake_pattern()
	var air=world.air
	var bed=world.field
	var flower=bed.mat.get_shader_parameter("flower")
	bed.mat.shader=preload("flowers.gdshader")
	bed.mat.set_shader_parameter("flower",flower)
	bed.mat.set_shader_parameter("grain",world.land.grain)
	bed.mat.set_shader_parameter("heads",bed.heads)
	world.land.upland.shader=preload("path.gdshader")
	world.land.ranges.shader=preload("peaks.gdshader")
	for m in [world.land.upland,world.land.ranges]:m.set_shader_parameter("grain",world.land.grain)
	var shore=ShaderMaterial.new()
	shore.shader=preload("shore.gdshader")
	shore.set_shader_parameter("grain",air.grain)
	world.land.get_node("Cedar foreshore").material_override=shore
	var tree=world.tree_model
	add_child(shadow)
	shadow.setup(tree)
	bind_light(world.land.upland)
	bind_light(bed.mat)
	for bark in [tree.heart,tree.bark]:
		bind_light(bark)
		bark.set_shader_parameter("cinema",true)
	relief.shader=preload("relief.gdshader")
	preload("../ancient/relief.gd").populate(tree,relief)
	world.spray.material.shader=preload("sprays.gdshader")
	world.spray.material.set_shader_parameter("cinema",true)
	var timber=world.shrine.get_node("Cypress and fired clay").mesh.surface_get_material(0)
	bind_light(timber)
	shaded=[tree.bark,tree.heart,tree.bloom,relief,world.spray.material,shore,world.land.ranges,world.land.upland,bed.mat,timber]
	var p=world.petals
	p._air.shader=preload("petal.gdshader")
	p._silk.shader=preload("silk.gdshader")
	p._lens.material_override.shader=preload("near.gdshader")
	p._lens.material_override.set_shader_parameter("film_lens",true)
	for mat in [p._air,p._silk,p._lens.material_override]:
		bind_light(mat)
		mat.set_shader_parameter("heights",p.height_map)
	shafts.shader=preload("sunlight.gdshader")
	bind_light(shafts)
	shafts.render_priority=80
	beam=MeshInstance3D.new()
	beam.mesh=QuadMesh.new()
	beam.mesh.size=Vector2(2.,2.)
	beam.material_override=shafts
	beam.extra_cull_margin=512.
	beam.layers=2
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.camera.add_child(beam)
	beam.position.z=-1.
	mote_group()
	for m in [shafts,dust,p._air,p._silk,p._lens.material_override]:
		m.set_shader_parameter("gaps",light_pattern.get_texture())
	world.breeze.connect_materials([bed.mat,tree.bark,tree.heart,tree.bloom,relief,world.spray.material,
			timber,world.shrine.lamp,p._air,p._silk,p._lens.material_override,dust])
	world.breeze.connect_materials(shadow.casters)
	if world.use_grade:
		var layer=CanvasLayer.new()
		layer.layer=0
		add_child(layer)
		screen=ColorRect.new()
		screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(screen)
		screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		grade.shader=preload("grade.gdshader")
		screen.material=grade
	print("Spring day | stems ",bed.heads.size()," tiles ",bed.beds.size()," petals ",world.petals.level)

func illuminate(hour,low):
	var air=stage.air
	exposure=smoothstep(6.54,9.36,hour)*(1.-smoothstep(16.14,17.45,hour))

	var dusk=clampf(air.night+.39*air.warm,0.,1.)
	for m in shaded:m.set_shader_parameter("dusk",dusk)
	air.sky_mat.set_shader_parameter("spring",exposure)
	var afternoon=smoothstep(10.12,15.45,hour)
	glow=exposure*(1.-.23*afternoon)
	for mat in [stage.tree_model.heart,stage.tree_model.bark,stage.tree_model.bloom,relief]:
		mat.set_shader_parameter("afternoon",afternoon*exposure)
	var key=SUN.normalized().slerp(AFTERNOON.normalized(),afternoon)
	key=key.slerp(Vector3(-1.05,.28,-.88).normalized(),1.-smoothstep(6.35,10.12,hour))
	key=key.slerp(Vector3(1.07,.32,-.90).normalized(),smoothstep(15.45,17.62,hour))
	var dir=air.light_dir.lerp(key,exposure).normalized()
	direct=smoothstep(.045,.36,dir.y)*smoothstep(6.,8.3,hour)*(1.-smoothstep(16.25,18.,hour))
	if exposure>.0:
		air.sun=dir
		air.light_dir=dir
		air.light.look_at(air.light.position-dir,Vector3.UP)
		air.light.light_color=air.light.light_color.lerp(Color("ffe6c6").lerp(Color("ffe1bb"),afternoon),exposure)
		air.light.light_energy=lerpf(air.light.light_energy,1.86-.15*afternoon,exposure)
		air.sky_mat.set_shader_parameter("sun",dir)
		air.wet.set_shader_parameter("sun",dir)
	var env=air.env
	env.ambient_light_energy=lerpf(env.ambient_light_energy,.59-.04*afternoon,exposure)
	env.ambient_light_color=env.ambient_light_color.lerp(Color("bbd4ff").lerp(Color("c3d6ff"),afternoon),exposure)
	env.fog_density=lerpf(env.fog_density,.000297,exposure)
	env.fog_light_color=env.fog_light_color.lerp(Color("81bdff"),exposure)
	env.volumetric_fog_density=lerpf(env.volumetric_fog_density,.000105,exposure)
	env.tonemap_exposure=.90+.12*exposure
	env.tonemap_white=5.55
	env.glow_intensity=lerpf(env.glow_intensity,.599-.13*afternoon,exposure)
	env.glow_hdr_threshold=.98
	env.glow_hdr_scale=1.47
	env.glow_bloom=.014-.01*exposure
	air.light.light_angular_distance=.32+.22*exposure
	var close=1.-smoothstep(34.,73.,stage.here.length())
	air.light.directional_shadow_split_1=lerpf(.21,.052,close)
	air.light.directional_shadow_split_2=lerpf(.45,.17,close)
	air.light.directional_shadow_split_3=lerpf(.74,.41,close)
	air.light.shadow_normal_bias=1.24
	air.light.shadow_blur=1.36
	mist.visible=not low and glow>.02
	beam.visible=not low and glow>.02
	shafts.set_shader_parameter("weight",glow)
	if screen:
		screen.visible=exposure>.001
		grade.set_shader_parameter("weight",exposure)

func update_layers():
	var air=stage.air
	shadow.update(air.clock,air.light_dir,stage.gust,direct,stage.low)
	dust.set_shader_parameter("wind_path",stage.petals._wind)
	relief.set_shader_parameter("clock",air.clock)
	relief.set_shader_parameter("gust",stage.gust)
	relief.set_shader_parameter("sun",air.light_dir)
	relief.set_shader_parameter("night",air.night)
	if exposure>.0:
		var m=stage.land.cedar_material
		m.set_shader_parameter("mist",Vector3(.09,.15,.26).lerp(Vector3(.035,.118,.386),exposure))

func mote_group():
	var rng=RandomNumberGenerator.new()
	rng.seed=84556
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_custom_data=true
	mesh.mesh=QuadMesh.new()
	mesh.mesh.size=Vector2(2.,2.)
	# Populate the lit pockets in the actual grove, independently of the lens.
	var groves=[
		[366,Vector3(-15.,17.,20.),Vector3(16.,11.,12.)],
		[216,Vector3(5.,7.,16.),Vector3(13.,6.,11.)],
		[154,Vector3(10.,2.72,12.6),Vector3(6.,2.54,6.)],
		[133,Vector3(9.2,1.39,25.3),Vector3(4.4,2.13,4.5)]]
	var count=0
	for grove in groves:count+=grove[0]
	mesh.instance_count=count
	var i=0
	for grove in groves:
		for k in grove[0]:
			var pos=grove[1]+grove[2]*Vector3(rng.randf(),rng.randf(),rng.randf())*2.-grove[2]
			mesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
			mesh.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
			i+=1
	var layer=MultiMeshInstance3D.new()
	layer.name="Sunlit pollen"
	layer.multimesh=mesh
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layer.extra_cull_margin=3.
	dust=ShaderMaterial.new()
	dust.shader=preload("pollen.gdshader")
	bind_light(dust)
	dust.render_priority=46
	layer.material_override=dust
	mist=layer
	add_child(layer)
