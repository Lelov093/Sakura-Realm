extends Node3D
## Scene-local accompaniment to the existing sky. No input or separate clock.
var stage
var lamps=preload("lanterns.gd").new()
var solo=MeshInstance3D.new()
var silk=ShaderMaterial.new()
var timber
var origin:Vector3
var prior_start=-200.
var prior_weight=-1.
var age=-1.
var weight=0.
var wake=0.

func setup(world):
	stage=world
	add_child(lamps)
	lamps.setup(world.land)
	timber=world.shrine.get_node("Cypress and fired clay").mesh.surface_get_material(0)
	solo.name="Afterglow petal"
	solo.mesh=world.petals._fine
	solo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	silk.shader=preload("petal.gdshader")
	solo.material_override=silk
	add_child(solo)
	# Original film mark, not a camera child. Free movement exposes parallax.
	var shot=stage.SHOTS[4]
	var eye=Vector3(shot[0].x,world.land.ground(shot[0].x,shot[0].z)+1.61,shot[0].z)
	origin=eye+Basis.looking_at(shot[1]-eye,Vector3.UP)*Vector3(-3.16,2.44,-4.92)

func update():
	var air=stage.air
	age=air.clock-air.star_start
	weight=air.veil if air.show_galaxy and air.gradual_bloom else 0.
	if prior_weight==0. and weight==0.:return
	wake=smoothstep(3.4,5.95,age)*(1.-smoothstep(6.1,8.48,age))*weight
	if prior_start!=air.star_start or prior_weight!=weight:
		prior_start=air.star_start
		prior_weight=weight
		for mat in stage.breeze.targets:
			mat.set_shader_parameter("festival_start",prior_start)
			mat.set_shader_parameter("festival_weight",weight)
		for mat in [stage.land.upland,stage.land.ranges,stage.air.sky_mat]:
			mat.set_shader_parameter("festival_weight",weight)
	# Stone housings stay in the world as their light fades.
	lamps.animate(air.clock,weight)
	for lantern in lamps.lights:
		lantern.visible=weight>.001
		lantern.light_energy*=weight
	solo.visible=weight>.001 and age>2. and age<15.55
	if weight<=0.:
		if stage.daylight.screen:stage.daylight.grade.set_shader_parameter("starlight",0.)
		return
	var cast=Vector3(air.star_x,air.star_power,air.veil)
	var relief=stage.daylight.relief
	timber.set_shader_parameter("star_cast",cast)
	relief.set_shader_parameter("star_cast",cast)
	for mat in [relief,stage.petals._air,stage.petals._silk,silk]:
		mat.set_shader_parameter("sky_fill",air.sky_fill)
	if solo.visible:fall()

func finish():
	if weight<=0.:return
	var air=stage.air
	var env=air.env
	env.ambient_light_energy=lerpf(env.ambient_light_energy,.96*env.ambient_light_energy+.026*wake,weight)
	env.ambient_light_color=env.ambient_light_color.lerp(Color("b7c9ff"),.13*wake)
	env.glow_intensity+=.075*weight-.062*wake
	env.tonemap_exposure=lerpf(env.tonemap_exposure,.92*(1.-.044*wake),weight)
	env.volumetric_fog_density*=1.-.20*weight
	env.fog_density*=1.-.09*weight
	if stage.daylight.screen:
		stage.daylight.screen.visible=true
		var flare=smoothstep(2.23,4.58,age)*(1.-smoothstep(5.57,5.88,age))
		var cam=stage.camera
		var pt=cam.global_position+air.lead_direction*100.
		var uv=Vector2.ZERO
		if flare>0. and not cam.is_position_behind(pt):
			uv=cam.unproject_position(pt)/cam.get_viewport().get_visible_rect().size
			flare*=1.-smoothstep(.43,.54,maxf(absf(uv.x-.5),absf(uv.y-.5))) # lens
		else:flare=0.
		stage.daylight.grade.set_shader_parameter("star_lens",Vector3(uv.x,uv.y,flare*weight))
		stage.daylight.grade.set_shader_parameter("starlight",weight)

func fall():
	var u=age-7.86
	var flutter=sin(2.39*u+.31*sin(1.48*u))
	var lift=exp(-pow((u-3.18)/.69,2.))
	var arc=.20*sin(1.6*u+.39)+.071*flutter
	var dx=.31*u+arc+.13*smoothstep(2.1,4.3,u)
	var dy=-.66*u+.119*sin(2.64*u)+.36*lift
	var dz=.16*sin(1.32*u)+.037*u
	solo.position=origin+Vector3(dx,dy,dz)
	solo.basis=(Basis(Vector3.BACK,.78*flutter-.67)*Basis(Vector3.UP,.89*sin(1.87*u)+.95*u)*Basis(Vector3.RIGHT,.44+.59*sin(1.67*u))).scaled(Vector3.ONE*.092*weight*smoothstep(2.,3.8,age)*(1.-smoothstep(14.25,15.55,age)))
	silk.set_shader_parameter("breath",flutter)
