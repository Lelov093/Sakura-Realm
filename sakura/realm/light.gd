extends Node3D

var sky_mat=ShaderMaterial.new()
var wet=ShaderMaterial.new()
var env=Environment.new()
var provide_environment:=true
var light=DirectionalLight3D.new()
var reflection:SubViewport
var mirror:Camera3D
var cam:Camera3D
var grain:Texture2D
var clock=0.
var night=0.
var sun:Vector3
var simple=false

const WATER=-7.5
var day:=1.
var warm:=0.
var light_dir:Vector3
var lake: MeshInstance3D
var frame:=0
var meteor_start:=-1.6
var festival_end:=15. # Includes one second to return to the roaming sky.
var star_start:=-100.
var pole:=Vector3.FORWARD
# Height, slope, curvature and bend point of each world-space sky path.
const LEAD_SPEED:=.386
const ARCS:=[
	# Clear the left ridge at the edge of the 16:9 hill view.
	Vector4(.287,.205,-.164,.04),
	# Sea glass: local slope ~14.4 degrees at the 5.30 s crossing.
	Vector4(.409,.218,-.060,.06),
	Vector4(-.111,.43,-.105,.4)
]
const TINTS:=[Color("72deff"),Color("83fbe0"),Color("ff91bf")]
var comet_lights:Array[DirectionalLight3D]=[]
var star_power:=0.
var star_x:=0.
var lead_direction:=Vector3.FORWARD
var veil:=0.
var sky_fill:=Vector3.ZERO # mint, rose, diffuse galaxy
# Leave the natural wake as the default, including film captures.
var show_galaxy:=false
var gradual_bloom:=false
var full_reflection:=false

func noise_img():
	var ch=[]
	for i in 3:
		var n=FastNoiseLite.new()
		n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.seed=11+i*71
		n.frequency=[.028,.066,.129][i]
		n.fractal_octaves=4
		n.fractal_gain=.51
		var im=n.get_seamless_image(256,256)
		im.convert(Image.FORMAT_L8)
		ch.append(im.get_data())
	var data=PackedByteArray()
	data.resize(3*256*256)
	for k in 65536:
		for c in 3:data[3*k+c]=ch[c][k]
	var result=Image.create_from_data(256,256,false,Image.FORMAT_RGB8,data)
	result.generate_mipmaps()
	return ImageTexture.create_from_image(result)

func colors(a,b,c,day:float,warm:float)->Color:
	return Color(a).lerp(Color(b),day).lerp(Color(c),warm)

func begin_starfall(direction:Vector3):
	pole=direction.normalized()
	sky_mat.set_shader_parameter("pole",pole)
	sky_mat.set_shader_parameter("show_galaxy",show_galaxy)
	festival_end=19. if show_galaxy and gradual_bloom else 15.
	sky_mat.set_shader_parameter("gradual_bloom",show_galaxy and gradual_bloom)
	sky_mat.set_shader_parameter("festival_end",festival_end)
	star_start=clock
	# Resume the ordinary meteor between passes once the trail is gone.
	meteor_start=clock+festival_end+5.

# x, nucleus brightness, wake brightness. Each wake lingers after its own head.
func passage(t:float,start:float,speed:float,exit:float,fade:float)->Vector3:
	var ignition=smoothstep(start,start+.58,t)
	return Vector3(.91-speed*maxf(t-start,0.),ignition*(1.-smoothstep(exit,exit+.62,t)),
		ignition*(1.-smoothstep(exit-.29,fade,t)))

func update_starfall():
	var t=clock-star_start
	var active=t>=0. and t<festival_end
	sky_mat.set_shader_parameter("festival",t if active else -1.)
	veil=night*(1.-smoothstep(16. if festival_end>16. else festival_end-1.,festival_end,t)) if active else 0.
	var crescendo=smoothstep(3.42,5.26,t)*(1.-smoothstep(5.68,6.67,t))
	star_power=night*smoothstep(1.55,3.42,t)*(1.-smoothstep(5.65,7.44,t))*(.86+.45*crescendo) if active else 0.
	if not active:
		star_x=0.
		sky_fill=Vector3.ZERO
		for lamp in comet_lights:lamp.visible=false
		return
	# Allow for travel from outside the frame. Ice enters through the top,
	# the other two through the right edge of the hill camera.
	# Stretch only the decay of the lead plume. Its orbit and nucleus keep real time.
	var slow=show_galaxy and gradual_bloom
	var lead=passage(t,1.48,LEAD_SPEED,6.02,10.08 if slow else 8.74)
	var ice=passage(t,1.68,.326,7.02,8.63)
	var rose=passage(t,3.79,.235,6.62,8.36)
	sky_mat.set_shader_parameter("lead",lead)
	sky_mat.set_shader_parameter("echo_lead",passage(t-.32,1.48,LEAD_SPEED,6.02,8.74))
	sky_mat.set_shader_parameter("ice",ice)
	sky_mat.set_shader_parameter("rose",rose)
	star_x=lead.x
	# Reflect the fading wake only once the star clouds are exposed.
	var sky_bounce=.55*smoothstep(5.85,8.83,t)*(1.-lead.z) if show_galaxy else 0.
	if slow:sky_bounce=.55*smoothstep(6.35,10.52,t)*(1.-.64*lead.z)
	var mint=ice.y*smoothstep(3.42,4.48,t)
	sky_fill=Vector3(mint,rose.y,sky_bounce)*veil
	var right=pole.cross(Vector3.UP).normalized()
	var up=right.cross(pole)
	var positions=Vector3(lead.x,ice.x,rose.x)
	var energy=Vector3(.30*star_power, .082*night*mint, .166*night*rose.y)
	for i in ARCS.size():
		var lamp=comet_lights[i]
		lamp.visible=energy[i]>.0001
		if not lamp.visible:continue
		var x:float=positions[i]
		var arc:Vector4=ARCS[i]
		var u=minf(x-arc.w,0.)
		var y=arc.x+arc.y*x+arc.z*u*u
		var incoming=(pole+right*x+up*maxf(-.035,y)).normalized()
		if i==0:lead_direction=incoming
		lamp.look_at(lamp.position-incoming,Vector3.UP)
		lamp.light_energy=energy[i]
	env.ambient_light_energy+=.032*star_power+.039*sky_fill.z
	env.glow_intensity+=.038*star_power

func setup(camera):
	cam=camera
	grain=noise_img()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky_mat.shader=preload("heavens.gdshader")
	env.sky.sky_material=sky_mat
	env.sky.radiance_size=Sky.RADIANCE_SIZE_256
	env.sky.process_mode=Sky.PROCESS_MODE_REALTIME
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_sky_contribution=0.
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.glow_enabled=true
	env.ssao_enabled=true
	env.ssao_radius=1.17
	env.ssao_intensity=2.7
	env.ssao_light_affect=.51
	env.fog_enabled=true
	env.fog_depth_end=450.
	env.fog_aerial_perspective=.06
	env.fog_sun_scatter=.15
	if provide_environment:
		var outside=WorldEnvironment.new()
		outside.environment=env
		add_child(outside)
	light.shadow_enabled=true
	light.light_angular_distance=.0
	add_child(light)
	light.rotation_order=EULER_ORDER_YXZ
	sky_mat.set_shader_parameter("lead_speed",LEAD_SPEED)
	for i in ARCS.size():
		sky_mat.set_shader_parameter("arc%d"%i,ARCS[i])
		var lamp=DirectionalLight3D.new()
		lamp.name="CometLight%d"%i
		lamp.light_color=TINTS[i]
		lamp.shadow_enabled=false
		lamp.visible=false
		lamp.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(lamp)
		comet_lights.append(lamp)
	sky_mat.set_shader_parameter("noise_tex",grain)
	var n=FastNoiseLite.new()
	n.seed=77
	n.frequency=.065
	n.fractal_octaves=4
	n.fractal_gain=.53
	var cells=n.get_seamless_image_3d(96,96,96)
	var volume=ImageTexture3D.new()
	volume.create(cells[0].get_format(),96,96,96,false,cells)
	sky_mat.set_shader_parameter("volume",volume)
	cam.far=1480.
	cam.near=.12
	env.fog_density=.00121
	env.fog_sky_affect=.0
	env.volumetric_fog_enabled=true
	env.volumetric_fog_density=.00074
	env.volumetric_fog_length=63.
	env.volumetric_fog_albedo=Color("ffe0f4")
	env.volumetric_fog_ambient_inject=.08
	env.volumetric_fog_anisotropy=.68
	env.volumetric_fog_sky_affect=.34
	env.volumetric_fog_temporal_reprojection_enabled=false
	light.light_volumetric_fog_energy=2.58
	env.glow_intensity=.59
	env.glow_bloom=.014
	env.tonemap_exposure=.90
	env.tonemap_white=5.16
	light.directional_shadow_max_distance=181.
	light.directional_shadow_blend_splits=true
	light.shadow_blur=1.65
	light.shadow_normal_bias=1.86
	light.shadow_bias=.045
	reflection=SubViewport.new()
	reflection.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	reflection.world_3d=get_viewport().world_3d
	reflection.positional_shadow_atlas_size=0
	reflection.use_hdr_2d=true
	add_child(reflection)
	mirror=Camera3D.new()
	mirror.cull_mask=1
	reflection.add_child(mirror)
	mirror.current=true
	wet.shader=preload("lake.gdshader")
	wet.set_shader_parameter("reflection_map",reflection.get_texture())
	wet.set_shader_parameter("grain",grain)
	lake=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(1200.,1200.)
	lake.mesh=plane
	lake.position.y=WATER
	lake.layers=2
	lake.material_override=wet
	lake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lake)
	update_cam()

func update_cam():
	var sz=get_viewport().size
	var desired=sz if full_reflection else Vector2i(Vector2(sz)*(.32 if simple else 8./15.))
	if reflection.size!=desired:reflection.size=desired
	mirror.fov=cam.fov
	mirror.near=cam.near
	mirror.far=cam.far
	var tf=cam.global_transform
	tf.origin.y=WATER*2.-tf.origin.y
	tf.basis.x.y*=-1.
	tf.basis.y.x*=-1.
	tf.basis.y.z*=-1.
	tf.basis.z.y*=-1.
	mirror.global_transform=tf
	frame+=1
	# Skip a costly second draw when the eye is below the crest, facing up the hill.
	var p=cam.position
	var front=-cam.global_basis.z
	var close=1.-smoothstep(22.,68.,p.length())
	env.volumetric_fog_density=lerpf(.00011,.0029,close)*day
	# The far bank takes up only a narrow band of sky behind the hill. Blend
	# continuously back to the real planar view on the approach to the shore.
	var radius=Vector2(p.x/102.,p.z/(138. if p.z>0. else 74.)).length()
	var facing=-Vector2(front.x,front.z).dot(Vector2(p.x,p.z).normalized())
	var shore=smoothstep(.62,.805,radius)
	var look_away=1.-smoothstep(.25,.71,facing)
	var near_shore=maxf(shore,look_away*smoothstep(.43,.71,radius))
	var above=smoothstep(21.,43.,p.y)
	var facing_sky=smoothstep(.72,.98,front.y)
	var reflect=1. if full_reflection else maxf(above,near_shore)*(1.-facing_sky)
	if p.z>14. and absf(p.x)<32. and facing>.65 and p.y<6. and radius<.91:
		var crest=(1.-smoothstep(23.,32.,absf(p.x)))*(1.-smoothstep(3.,6.,p.y))
		crest*=smoothstep(.65,.78,facing)*smoothstep(-.21,-.12,front.y)*(1.-smoothstep(.85,.91,radius))
		reflect*=1.-crest if not full_reflection else 1.
	if reflect<.001:reflect=0.
	wet.set_shader_parameter("mirror_weight",reflect)
	mirror.cull_mask=1 if simple else (5 if full_reflection else 9)
	reflection.render_target_update_mode=SubViewport.UPDATE_ALWAYS if reflect>0. else SubViewport.UPDATE_DISABLED

func change_time(hour:float,delta:float):
	clock+=delta
	var a=(hour-6.)*PI/12.
	var h=sin(a)
	sun=Vector3(-cos(a)*.361,h*1.38,-.92+1.29*h).normalized()
	var moon=Vector3(.57*cos(a),-h*.56,.83).normalized()
	day=smoothstep(-.174,.276,h)
	warm=exp(-pow((h-.103)/.222,2.))*(.81 if hour<12. else .98)
	night=1.-smoothstep(-.137,.145,h)
	# Keep the astronomical sky vectors. The illumination shared by
	# foliage, water and petals must not flip at the horizon. A horizontal
	# arc avoids the zero vector between the nearly opposed sun and moon.
	light_dir=sun if h>=0. else moon
	if absf(h)<.143:
		var v=smoothstep(-.143,.143,h)
		var bearing=lerp_angle(atan2(moon.x,moon.z),atan2(sun.x,sun.z),v)
		var altitude=lerpf(moon.y,sun.y,v)+.39*v*(1.-v)
		var flat=sqrt(maxf(0.,1.-altitude*altitude))
		light_dir=Vector3(flat*sin(bearing),altitude,flat*cos(bearing))
	var ray=light_dir
	ray.y=maxf(.086,ray.y)
	light.look_at(light.position-ray,Vector3.UP)
	light.light_color=colors("a4b9ff","fff1df","ffad7e",day,warm)
	light.light_energy=(1.28*pow(h,.37) if h>0. else .32*sqrt(-h))
	light.light_energy*=smoothstep(.0,.086,absf(h))
	env.ambient_light_color=colors("879eff","d2deff","d8bdfc",day,warm)
	env.ambient_light_energy=lerpf(.23,.56,day)
	env.fog_light_color=colors("424ba6","91befb","ffc4db",day,warm)
	env.fog_light_energy=lerpf(.206,.68,day)+warm*.1
	env.fog_density=.00065+.000153*warm+.00048*(1.-smoothstep(6.35,8.6,hour))*day
	env.fog_sun_scatter=.073
	for k in ["day","night","warm","sun"]:sky_mat.set_shader_parameter(k,get(k))
	sky_mat.set_shader_parameter("moon",moon)
	sky_mat.set_shader_parameter("pulse",clock)
	sky_mat.set_shader_parameter("meteor_time",clock-meteor_start)
	env.glow_intensity=.59
	update_starfall()
	wet.set_shader_parameter("clock",clock)
	wet.set_shader_parameter("sun",light_dir)
	wet.set_shader_parameter("night",night)
	wet.set_shader_parameter("warm",warm)
	wet.set_shader_parameter("reflection_color",colors("697cef","bcdfff","ffc198",day,warm).srgb_to_linear())
