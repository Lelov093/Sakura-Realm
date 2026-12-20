extends Node3D
## One world-space petal, also visible in the planar mirror. Replay affects
## only its local clock. The rest of the lake never resets with the camera.
var stage
var start=-3.
var dock=preload("landing.gd").new()
const TOUCH=.9
const CENTRE=Vector3(13.031,-7.5,-163.18)
const LENGTH=.163
var lead:MeshInstance3D
var surface_points:PackedVector3Array
var impact:Vector2

func setup(world):
	stage=world
	add_child(dock)
	dock.setup(stage.land)
	var petals=stage.petals
	var wet=stage.air.wet
	petals.film_water()
	for m in petals._materials:
		if m.shader==petals.RING:
			m.set_shader_parameter("mirror_map",stage.air.reflection.get_texture())
			m.set_shader_parameter("heights",petals.height_map)
	lead=MeshInstance3D.new()
	lead.name="FirstTouch"
	lead.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lead.mesh=petals._fine
	surface_points=lead.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var mat=ShaderMaterial.new()
	mat.shader=preload("lead.gdshader")
	lead.material_override=mat
	add_child(lead)
	impact=Vector2(CENTRE.x,CENTRE.z)
	place(TOUCH)
	var low=lowest()
	impact=Vector2(lead.position.x+low.x,lead.position.z+low.z)
	wet.set_shader_parameter("impact",impact)
	wet.set_shader_parameter("cinema",true)

func lowest()->Vector3:
	var low=Vector3.UP
	for point in surface_points:
		var offset=lead.basis*point
		if offset.y<low.y:low=offset
	return low

func place(t:float):
	var age=t-TOUCH
	var scale_in=smoothstep(-.72,-.31,t)*(1.-smoothstep(7.1,8.6,t))
	var t0=t
	t=maxf(0.,t)
	var fall=maxf(0.,-age)
	var drift=maxf(0.,age)
	var opening=smoothstep(-.37,.13,age)
	var turn=.28+.66*sin(5.1*t+.22)*(1.-opening)+.63*opening+.23*drift
	var pitch=lerpf(-2.54+.34*sin(6.33*t+.12),-PI*.5,opening)
	pitch+=.105*exp(-drift*4.1)*sin(drift*17.)+.035*sin(4.*drift)
	var bank=(-.37-.44*exp(-4.*t))*(1.-opening)+.29*sin(7.5*t)*(1.-opening)+.12*exp(-drift*3.7)*sin(11.*drift)
	lead.basis=(Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,bank)).scaled(Vector3.ONE*LENGTH*scale_in)
	var delta=Vector3(-.284*fall+.057*pow(sin(4.35*fall),2.)+.056*drift,0.,.042*pow(sin(4.3*fall),2.)+.019*sin(2.8*drift))
	var height=fall*(.477+.074*sin(fall*6.1+.8))+.061*fall*fall
	height*=1.-.302*(1.-smoothstep(.24,.83,t0))
	var lift=-lowest().y+.00046*smoothstep(0.,.09,drift)+.00032*sin(11.*drift)
	lead.position=CENTRE+delta+Vector3.UP*(height+lift)
	var mat=lead.material_override
	mat.set_shader_parameter("soak",smoothstep(-.013,.24,age))
	mat.set_shader_parameter("sun",stage.air.light_dir)
	mat.set_shader_parameter("night",stage.air.night)
	stage.air.wet.set_shader_parameter("size_factor",scale_in)
	stage.air.wet.set_shader_parameter("age",age)
	stage.air.wet.set_shader_parameter("centre",Vector2(lead.position.x,lead.position.z))
	stage.air.wet.set_shader_parameter("turn",turn)
	stage.air.wet.set_shader_parameter("height",height)

func replay(now:float):
	start=now

func update():
	var air=stage.air
	var t=air.clock
	var hour=stage.hour
	var evening=smoothstep(16.38,17.38,hour)*(1.-smoothstep(17.38,18.34,hour))
	var shore=smoothstep(43.,115.,-stage.here.z)
	var amber=evening*shore
	var lamps=maxf(air.night,.67*evening)
	dock.animate(t,lamps)
	if amber>.001:
		stage.boat.animate(t,lamps)
		stage.shrine.animate(t,lamps)
	var active=stage.here.distance_squared_to(CENTRE)<75.*75.
	lead.visible=active
	if active:
		place(fposmod(t-start+.72,10.7)-.72)
	air.wet.set_shader_parameter("hero",active)
	air.wet.set_shader_parameter("evening",evening)
	air.wet.set_shader_parameter("economy",stage.low)
	air.wet.set_shader_parameter("gust",stage.gust)
	air.sky_mat.set_shader_parameter("evening",evening)
	stage.land.ranges.set_shader_parameter("evening",evening)
	stage.land.ranges.set_shader_parameter("blue_hour",air.night)
	var grove=stage.tree_model
	grove.bloom.set_shader_parameter("lake_view",Vector3(shore,amber,air.night))
	for bark in [grove.heart,grove.bark]:bark.set_shader_parameter("shore",shore)
	stage.land.get_node("Cedar foreshore").material_override.set_shader_parameter("sunset",evening)
	stage.land.cedar_material.set_shader_parameter("cinema",true)
	stage.land.cedar_material.set_shader_parameter("shore",shore)
	var mist=Vector3(.051,.126,.305).lerp(Vector3(.133,.085,.175),evening)
	stage.land.cedar_material.set_shader_parameter("mist",mist.lerp(Vector3(.008,.015,.067),air.night))
	air.wet.set_shader_parameter("shore_view",shore)
	air.light.directional_shadow_max_distance=93. if stage.low else lerpf(181.,94.,shore)
	if shore>.001:
		var env=air.env
		env.fog_density*=1.-shore*.48
		env.volumetric_fog_density*=1.-shore*.34
		env.glow_hdr_threshold+=.14*shore
		env.tonemap_exposure=lerpf(env.tonemap_exposure,.925-.057*evening,shore)
		env.ambient_light_color=env.ambient_light_color.lerp(Color("c3b9fb"),amber)
		env.ambient_light_energy=lerpf(env.ambient_light_energy,.57,amber)
		air.light.light_energy=lerpf(air.light.light_energy,1.47,amber)
		air.light.light_color=air.light.light_color.lerp(Color("ffcd9d"),amber)
