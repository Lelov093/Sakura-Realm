extends Node
## Light-space occlusion for transmitted light and flecks. Native sun shadows
## still handle the opaque scene. All data stays on the GPU.
const CENTER=Vector3(3.,20.,0.)
const SPAN=132.
var source=SubViewport.new()
var soft=SubViewport.new()
var lens=Camera3D.new()
var quad=ColorRect.new()
var casters=[]
var receivers=[]
var previous_time=-1.
var previous_sun=Vector3.ZERO
var previous_power=-1.
var size_px=0
var submitted=-1

func setup(tree):
	soft.disable_3d=true
	soft.use_hdr_2d=true
	soft.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(soft)
	source.own_world_3d=true
	source.transparent_bg=true
	source.use_hdr_2d=true
	source.render_target_update_mode=SubViewport.UPDATE_DISABLED
	source.positional_shadow_atlas_size=0
	soft.add_child(source)
	source.add_child(lens)
	lens.set_orthogonal(SPAN,1.,264.)
	lens.environment=Environment.new()
	lens.environment.background_mode=Environment.BG_COLOR
	lens.environment.background_color=Color.BLACK
	quad.material=ShaderMaterial.new()
	quad.material.shader=preload("penumbra.gdshader")
	quad.material.set_shader_parameter("shadow_source",source.get_texture())
	soft.add_child(quad)
	for part in ["Crown","Heartwood","Scaffold","Twigs"]:
		var original=tree.find_child(part,true,false)
		var proxy=MeshInstance3D.new()
		proxy.mesh=original.mesh
		proxy.lod_bias=.85
		proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		source.add_child(proxy)
		proxy.global_transform=original.global_transform
		var mat=ShaderMaterial.new()
		mat.shader=preload("caster.gdshader")
		mat.set_shader_parameter("buds",tree.bloom.get_shader_parameter("buds"))
		mat.set_shader_parameter("blossom",part=="Crown")
		mat.set_shader_parameter("origin",CENTER)
		mat.set_shader_parameter("span",SPAN)
		proxy.material_override=mat
		casters.append(mat)

func bind_material(m):
	m.set_shader_parameter("canopy",soft.get_texture())
	m.set_shader_parameter("atlas_span",SPAN)
	m.set_shader_parameter("origin",CENTER)
	receivers.append(m)

func update(t:float,dir:Vector3,wind:float,power:float,low:bool):
	var target=384 if low else 704
	var resize=target!=size_px
	if resize:
		size_px=target
		soft.size=Vector2i(target,target)
		source.size=soft.size
		quad.size=Vector2(soft.size)
	var rotate=not dir.is_equal_approx(previous_sun)
	var refresh=rotate or resize or previous_time!=t or previous_power!=power
	# Explicitly retire the update request after presentation. Several
	# game steps may precede a draw, including the initial _ready step.
	if (not refresh or power<=.001) and submitted>=0 and Engine.get_frames_drawn()>submitted:
		source.render_target_update_mode=SubViewport.UPDATE_DISABLED
		soft.render_target_update_mode=SubViewport.UPDATE_DISABLED
		submitted=-1
	if not refresh:return
	var basis=Basis.looking_at(-dir,Vector3.UP)
	for m in receivers:
		m.set_shader_parameter("breeze",t)
		if power!=previous_power:m.set_shader_parameter("solar",power)
		if rotate:
			m.set_shader_parameter("sun",dir)
			m.set_shader_parameter("right_axis",basis.x)
			m.set_shader_parameter("up_axis",basis.y)
	if rotate:
		lens.transform=Transform3D(basis,CENTER+dir*SPAN)
		previous_sun=dir
	previous_time=t
	previous_power=power
	if power<=.001:return
	for m in casters:
		m.set_shader_parameter("sun",dir)
		m.set_shader_parameter("clock",t)
		m.set_shader_parameter("gust",wind)
	submitted=Engine.get_frames_drawn()
	source.render_target_update_mode=SubViewport.UPDATE_ONCE
	soft.render_target_update_mode=SubViewport.UPDATE_ONCE
